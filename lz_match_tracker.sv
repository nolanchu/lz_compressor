// ============================================================================
// lz_match_tracker.sv  (FIFO history, NO RLE, with 2 safe pipeline cuts)
//
// Pipeline cuts (intended to be behavior-safe):
//   1) ST_START_SEARCH: registers first_byte_match_vec (and effective hist_len)
//      so the huge "start search" cone doesn't sit on the RTM mux into
//      candidates/search_offset.
//
//   2) 1-deep SEARCH compare queue:
//      - enqueue byte B: latch eq_vec_q[j] = (history[j] == B) (j<hist_count_at_start)
//        and kill_byte_q=B
//      - next cycle: consume eq_vec_q to filter candidates and decide survive/die
//
// CRITICAL FIX preserved:
//   If history is FULL and a pending history write is in-flight (do_hist_write=1),
//   the FIFO shifts at the upcoming edge. first_byte_match_vec and hist_len snapshot
//   must be computed in the *effective post-write* ordering.
//
// CHANGE REQUESTED (removes barrel shift):
//   Replace start-index candidate mask + variable barrel shift with an "absolute"
//   compare-position mask that shifts by EXACTLY 1 each surviving byte.
//
//   - active_candidates[j] now means: there exists a candidate start i such that
//       j = i + search_offset
//     i.e., j is the history index being compared *this cycle* for that candidate.
//
//   - Filtering becomes: survive_abs = active_candidates & eq_vec_q (no barrel shift)
//   - Advancing becomes: active_candidates <= (survive_abs << 1)
//     (fixed 1-bit shift per byte; no variable shift network)
//
//   Sentinel bit:
//     active_candidates is widened to [HIST_SIZE:0] so candidates can "walk off"
//     the end of history into bit index == hist_len. This preserves the original
//     behavior where a match can end because there is no further history byte,
//     and the *next input byte* becomes the killer (or EOS finalizes).
//
// NOTE: This disables overlap/RLE entirely.
// ============================================================================

module lz_match_tracker
    import lz_pkg::*;
#(
    parameter int HIST_SIZE = CAM_SIZE
)(
    input  logic clk,
    input  logic rst_n,

    // Input stream
    input  logic                       in_valid,
    output logic                       in_ready,
    input  logic [CHAR_BITS-1:0]       in_data,
    input  logic                       in_last,

    // Output to encoder
    output logic                       out_valid,
    input  logic                       out_ready,
    output logic                       out_is_match,
    output logic [CHAR_BITS-1:0]       out_literal,
    output logic [CAM_ADDR_BITS-1:0]   out_addr,
    output logic [MATCH_LEN_BITS-1:0]  out_len,
    output logic                       out_last,

    // History write interface (mirrors internal writes)
    output logic                       hist_wr_valid,
    output logic [CHAR_BITS-1:0]       hist_wr_data
);

    localparam int MIN_MATCH    = lz_pkg::MIN_MATCH_LEN;
    localparam int MAX_MATCH    = lz_pkg::MAX_MATCH_LEN;
    // Overlap/RLE is disabled, so a committed match can never exceed the
    // searchable history depth. Keep enough bytes to mirror the full match
    // back into history without unnecessarily inflating the pending buffer.
    localparam int PENDING_SIZE = HIST_SIZE;

    // ========================================================================
    // FIFO History: history[0]=oldest, history[hist_count-1]=newest
    // ========================================================================
    logic [CHAR_BITS-1:0] history [HIST_SIZE];
    logic [$clog2(HIST_SIZE+1)-1:0] hist_count;

    // Saved at search start (effective post-write length)
    logic [$clog2(HIST_SIZE+1)-1:0] hist_count_at_start;

    // History write control (registered pulse)
    logic do_hist_write;
    logic [CHAR_BITS-1:0] hist_write_byte;

    assign hist_wr_valid = do_hist_write;
    assign hist_wr_data  = hist_write_byte;

    integer hw;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hist_count <= '0;
        end else if (do_hist_write) begin
            if (hist_count < HIST_SIZE) begin
                history[hist_count] <= hist_write_byte;
                hist_count          <= hist_count + 1'b1;
            end else begin
                for (hw = 0; hw < HIST_SIZE-1; hw = hw + 1)
                    history[hw] <= history[hw+1];
                history[HIST_SIZE-1] <= hist_write_byte;
                // stays full
            end
        end
    end

    // ========================================================================
    // CRITICAL FIX HELPERS: effective history AFTER the pending write that will
    // occur at the end of the CURRENT cycle (when do_hist_write=1).
    // ========================================================================
    function automatic logic [CHAR_BITS-1:0] eff_history_byte(input int idx);
        if (!do_hist_write) begin
            eff_history_byte = history[idx];
        end else if (hist_count < HIST_SIZE) begin
            if (idx < int'(hist_count)) eff_history_byte = history[idx];
            else                        eff_history_byte = hist_write_byte; // idx == hist_count
        end else begin
            if (idx < HIST_SIZE-1) eff_history_byte = history[idx+1];
            else                   eff_history_byte = hist_write_byte;       // idx == HIST_SIZE-1
        end
    endfunction

    function automatic int eff_hist_len();
        if (!do_hist_write) begin
            eff_hist_len = int'(hist_count);
        end else begin
            if (hist_count < HIST_SIZE) eff_hist_len = int'(hist_count) + 1;
            else                        eff_hist_len = HIST_SIZE;
        end
    endfunction

    // ========================================================================
    // State machine
    // ========================================================================
    typedef enum logic [2:0] {
        ST_IDLE,
        ST_START_SEARCH,  // pipeline cut: register start candidates/len
        ST_SEARCH,
        ST_EMIT_MATCH,
        ST_EMIT_LIT,
        ST_WRITE_HIST
    } state_t;

    state_t state;

    // ========================================================================
    // Search / match regs
    //
    // IMPORTANT: active_candidates is now an "absolute compare-position mask"
    //            with an extra sentinel bit [HIST_SIZE].
    //
    // For current search_offset S:
    //   active_candidates[j] == 1  <=>  candidate start i = j - S is alive and
    //                                   we compare history[j] against the byte.
    //
    // The sentinel bit at j==hist_len is allowed (no history byte there), so
    // candidates can remain "alive" when they have exhausted history, enabling
    // correct match emission when the next input byte arrives (killer) or EOS.
    // ========================================================================
    logic [HIST_SIZE:0]             active_candidates; // widened by 1
    logic [$clog2(MAX_MATCH+1)-1:0] search_offset;     // matched length so far (starts at 1)
    logic [CAM_ADDR_BITS-1:0]       match_addr;
    logic [MATCH_LEN_BITS-1:0]      match_count;

    logic [CHAR_BITS-1:0]              pending_buf [PENDING_SIZE];
    logic [$clog2(PENDING_SIZE+1)-1:0] pending_count;

    logic [MATCH_LEN_BITS-1:0]         hist_flush_idx;
    logic [$clog2(PENDING_SIZE+1)-1:0] emit_idx;

    logic [CHAR_BITS-1:0] replay_buf [3];
    logic [1:0]           replay_count;
    logic [1:0]           replay_idx;

    logic eos_pending;

    // ========================================================================
    // Process byte (from replay or input)
    // ========================================================================
    logic [CHAR_BITS-1:0] process_byte;
    logic process_valid;
    logic process_is_last;
    logic from_replay;

    always_comb begin
        if (replay_idx < replay_count) begin
            process_byte    = replay_buf[replay_idx];
            process_valid   = 1'b1;
            process_is_last = eos_pending && (replay_idx + 1 >= replay_count);
            from_replay     = 1'b1;
        end else begin
            process_byte    = in_data;
            process_valid   = in_valid;
            process_is_last = in_last;
            from_replay     = 1'b0;
        end
    end

    // ========================================================================
    // First-byte match vector (IDLE) in effective post-write index space
    // start-index space: bit i means history[i] matches first byte
    // ========================================================================
    logic [HIST_SIZE-1:0] first_byte_match_vec;
    integer mi;
    always_comb begin
        first_byte_match_vec = '0;
        if (state == ST_IDLE && process_valid) begin
            automatic int hlen;
            hlen = eff_hist_len();
            for (mi = 0; mi < HIST_SIZE; mi = mi + 1) begin
                if (mi < hlen)
                    first_byte_match_vec[mi] = (eff_history_byte(mi) == process_byte);
                else
                    first_byte_match_vec[mi] = 1'b0;
            end
        end
    end

    // ========================================================================
    // ST_START_SEARCH pipeline regs
    // start_candidates_q remains start-index space (HIST_SIZE bits)
    // ========================================================================
    logic [HIST_SIZE-1:0]           start_candidates_q;
    logic [$clog2(HIST_SIZE+1)-1:0] start_hist_len_q;

    // ========================================================================
    // SEARCH compare queue regs (1-deep)
    //   eq_vec_q[j] = (history[j] == kill_byte_q) for j < hist_count_at_start else 0
    // ========================================================================
    logic [HIST_SIZE-1:0] eq_vec_q;
    logic [CHAR_BITS-1:0] kill_byte_q;
    logic                 pipe_valid_q;

    // eq_vec for the byte we might enqueue this cycle (SEARCH only)
    logic [HIST_SIZE-1:0] eq_vec_d;
    integer ej;
    always_comb begin
        eq_vec_d = '0;
        if (state == ST_SEARCH && process_valid) begin
            for (ej = 0; ej < HIST_SIZE; ej = ej + 1) begin
                if (ej < int'(hist_count_at_start))
                    eq_vec_d[ej] = (history[ej] == process_byte);
                else
                    eq_vec_d[ej] = 1'b0;
            end
        end
    end

    // Stage-B combinational consume (only meaningful if pipe_valid_q=1)
    logic [HIST_SIZE:0] survive_abs_b;        // widened (MSB always 0 due to eq extension)
    logic               has_surviving_b;
    logic               has_any_active_b;

    logic [CAM_ADDR_BITS-1:0] lowest_active_b;    // lowest start index among active BEFORE compare
    logic [CAM_ADDR_BITS-1:0] lowest_survivor_b;  // lowest start index among survivors AFTER compare

    // Helper: compute lowest start index from an absolute-position mask
    // (mask bits represent j positions; start i = j - search_offset)
    integer fj;
    always_comb begin
        // default
        survive_abs_b    = '0;
        has_surviving_b  = 1'b0;
        has_any_active_b = 1'b0;
        lowest_active_b  = '0;
        lowest_survivor_b= '0;

        // Pre-compute "any active" from the abs mask (includes sentinel bit)
        if (state == ST_SEARCH) begin
            has_any_active_b = (|active_candidates);
        end

        // Lowest active start index from active_candidates (includes sentinel)
        if (state == ST_SEARCH) begin
            int unsigned lowest_j;
            lowest_j = 0;
            for (fj = HIST_SIZE; fj >= 0; fj = fj - 1) begin
                if (active_candidates[fj]) lowest_j = fj;
            end
            // Convert to start index: i = j - search_offset
            begin
                int unsigned s;
                int unsigned i_val;
                s = int'(search_offset);
                i_val = lowest_j - s;
                lowest_active_b = i_val[CAM_ADDR_BITS-1:0];
            end
        end

        if (state == ST_SEARCH && pipe_valid_q) begin
            // Zero-extend eq_vec_q to include sentinel MSB=0
            logic [HIST_SIZE:0] eq_ext;
            eq_ext = {1'b0, eq_vec_q};

            // Filter: compare directly at absolute positions (no barrel shift)
            survive_abs_b   = active_candidates & eq_ext;
            has_surviving_b = |survive_abs_b;

            // Lowest survivor start index from survive_abs_b
            begin
                int unsigned lowest_j_s;
                lowest_j_s = 0;
                for (fj = HIST_SIZE; fj >= 0; fj = fj - 1) begin
                    if (survive_abs_b[fj]) lowest_j_s = fj;
                end
                begin
                    int unsigned s;
                    int unsigned i_val;
                    s = int'(search_offset);
                    i_val = lowest_j_s - s;
                    lowest_survivor_b = i_val[CAM_ADDR_BITS-1:0];
                end
            end
        end
    end

    // Enqueue gating: never run past a killing byte
    logic search_enq_ok;
    always_comb begin
        if (state != ST_SEARCH) begin
            search_enq_ok = 1'b0;
        end else if (!pipe_valid_q) begin
            search_enq_ok = 1'b1;
        end else begin
            search_enq_ok = has_surviving_b; // if queued byte dies, stop consuming new bytes
        end
    end

    // ========================================================================
    // in_ready
    // ========================================================================
    always_comb begin
        in_ready = 1'b0;
        if (replay_idx >= replay_count) begin
            case (state)
                ST_IDLE:         in_ready = 1'b1;
                ST_START_SEARCH: in_ready = 1'b0;        // 1-cycle bubble
                ST_SEARCH:       in_ready = search_enq_ok;
                default:         in_ready = 1'b0;
            endcase
        end
    end

    // ========================================================================
    // Output logic
    // ========================================================================
    always_comb begin
        out_valid    = 1'b0;
        out_is_match = 1'b0;
        out_literal  = '0;
        out_addr     = '0;
        out_len      = '0;
        out_last     = 1'b0;

        case (state)
            ST_EMIT_MATCH: begin
                out_valid    = 1'b1;
                out_is_match = 1'b1;
                out_addr     = match_addr;
                out_len      = match_count;
                out_last     = eos_pending && (replay_idx >= replay_count);
            end
            ST_EMIT_LIT: begin
                out_valid    = 1'b1;
                out_is_match = 1'b0;
                out_literal  = pending_buf[emit_idx];
                out_last     = eos_pending && (emit_idx + 1 >= pending_count) && (replay_idx >= replay_count);
            end
            default: ;
        endcase
    end

    // ========================================================================
    // Main sequential
    // ========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state               <= ST_IDLE;
            active_candidates   <= '0;
            search_offset       <= '0;
            match_addr          <= '0;
            match_count         <= '0;
            hist_count_at_start <= '0;

            pending_count       <= '0;
            hist_flush_idx      <= '0;
            emit_idx            <= '0;

            replay_count        <= '0;
            replay_idx          <= '0;

            eos_pending         <= 1'b0;

            do_hist_write       <= 1'b0;
            hist_write_byte     <= '0;

            start_candidates_q  <= '0;
            start_hist_len_q    <= '0;

            eq_vec_q            <= '0;
            kill_byte_q         <= '0;
            pipe_valid_q        <= 1'b0;
        end else begin
            // default each cycle
            do_hist_write <= 1'b0;

            // default: no queued compare unless we explicitly enqueue below
            if (state != ST_SEARCH)
                pipe_valid_q <= 1'b0;
            else
                pipe_valid_q <= 1'b0;

            case (state)
                // ============================================================
                ST_IDLE: begin
                    if (process_valid) begin
                        if (process_is_last) eos_pending <= 1'b1;

                        // first byte always goes into pending
                        pending_buf[0] <= process_byte;
                        pending_count  <= 1;

                        if (from_replay)
                            replay_idx <= replay_idx + 1'b1;

                        if (|first_byte_match_vec) begin
                            // Register start-search info
                            start_candidates_q <= first_byte_match_vec;

                            begin
                                int hlen_eff;
                                hlen_eff = eff_hist_len();
                                start_hist_len_q <= $unsigned(hlen_eff);
                            end

                            state <= ST_START_SEARCH;
                        end else begin
                            emit_idx <= 0;
                            state    <= ST_EMIT_LIT;
                        end
                    end
                end

                // ============================================================
                ST_START_SEARCH: begin
                    // search_offset=1 means we will compare the SECOND byte at j=i+1.
                    // Build abs-position mask by shifting start-index mask left by 1.
                    active_candidates <= ({1'b0, start_candidates_q} << 1);
                    hist_count_at_start <= start_hist_len_q;
                    search_offset     <= 1;

                    pipe_valid_q      <= 1'b0;
                    state <= ST_SEARCH;
                end

                // ============================================================
                ST_SEARCH: begin
                    // 1) Consume queued compare (if any)
                    if (pipe_valid_q) begin
                        if (has_surviving_b) begin
                            // Survivors advance by +1 absolute position for next byte
                            active_candidates <= (survive_abs_b << 1);
                            search_offset     <= search_offset + 1'b1;

                            // If EOS and no new byte to consume, finalize match here
                            if (eos_pending && !process_valid) begin
                                if ((search_offset + 1) >= MIN_MATCH) begin
                                    match_addr     <= lowest_survivor_b;
                                    match_count    <= search_offset + 1; // include this last matched byte
                                    replay_count   <= 0;
                                    replay_idx     <= 0;
                                    hist_flush_idx <= '0;
                                    state          <= ST_EMIT_MATCH;
                                end else begin
                                    emit_idx     <= 0;
                                    replay_count <= 0;
                                    replay_idx   <= 0;
                                    state        <= ST_EMIT_LIT;
                                end
                            end
                        end else begin
                            // queued byte (kill_byte_q) killed all candidates
                            if (search_offset >= MIN_MATCH && has_any_active_b) begin
                                match_addr    <= lowest_active_b;
                                match_count   <= search_offset;

                                // replay killing byte
                                replay_buf[0] <= kill_byte_q;
                                replay_count  <= 1;
                                replay_idx    <= 0;

                                // exclude killer from history flush
                                pending_count  <= search_offset;
                                hist_flush_idx <= '0;

                                state <= ST_EMIT_MATCH;
                            end else begin
                                // too short: emit first literal, replay rest + killer
                                emit_idx <= 0;

                                unique case (search_offset)
                                    1: begin
                                        replay_buf[0] <= kill_byte_q;
                                        replay_count  <= 1;
                                    end
                                    2: begin
                                        replay_buf[0] <= pending_buf[1];
                                        replay_buf[1] <= kill_byte_q;
                                        replay_count  <= 2;
                                    end
                                    3: begin
                                        replay_buf[0] <= pending_buf[1];
                                        replay_buf[1] <= pending_buf[2];
                                        replay_buf[2] <= kill_byte_q;
                                        replay_count  <= 3;
                                    end
                                    default: begin
                                        replay_buf[0] <= pending_buf[1];
                                        replay_buf[1] <= pending_buf[2];
                                        replay_buf[2] <= pending_buf[3];
                                        replay_count  <= 3;
                                    end
                                endcase

                                replay_idx    <= 0;
                                pending_count <= 1;
                                state         <= ST_EMIT_LIT;
                            end
                        end
                    end

                    // 2) Enqueue next byte for comparison (only if allowed)
                    if (process_valid && search_enq_ok && (state == ST_SEARCH)) begin
                        if (process_is_last) eos_pending <= 1'b1;

                        // append to pending
                        if (pending_count < PENDING_SIZE) begin
                            pending_buf[pending_count] <= process_byte;
                            pending_count              <= pending_count + 1'b1;
                        end

                        if (from_replay)
                            replay_idx <= replay_idx + 1'b1;

                        eq_vec_q     <= eq_vec_d;
                        kill_byte_q  <= process_byte;
                        pipe_valid_q <= 1'b1;
                    end

                    // 3) EOS with nothing queued and nothing to consume
                    if (eos_pending && !process_valid && !pipe_valid_q && (state == ST_SEARCH)) begin
                        if (search_offset >= MIN_MATCH && (|active_candidates)) begin
                            match_addr     <= lowest_active_b;
                            match_count    <= search_offset;
                            replay_count   <= 0;
                            replay_idx     <= 0;
                            hist_flush_idx <= '0;
                            state          <= ST_EMIT_MATCH;
                        end else begin
                            emit_idx     <= 0;
                            replay_count <= 0;
                            replay_idx   <= 0;
                            state        <= ST_EMIT_LIT;
                        end
                    end
                end

                // ============================================================
                ST_EMIT_MATCH: begin
                    if (out_valid && out_ready) begin
                        hist_flush_idx <= '0;
                        state <= ST_WRITE_HIST;
                    end
                end

                // ============================================================
                ST_WRITE_HIST: begin
                    if (hist_flush_idx < match_count) begin
                        do_hist_write   <= 1'b1;
                        hist_write_byte <= pending_buf[hist_flush_idx];
                        hist_flush_idx  <= hist_flush_idx + 1'b1;
                    end else begin
                        pending_count     <= 0;
                        active_candidates <= '0;
                        search_offset     <= 0;
                        state             <= ST_IDLE;
                    end
                end

                // ============================================================
                ST_EMIT_LIT: begin
                    if (out_valid && out_ready) begin
                        do_hist_write   <= 1'b1;
                        hist_write_byte <= pending_buf[emit_idx];

                        if (emit_idx + 1 >= pending_count) begin
                            pending_count     <= 0;
                            active_candidates <= '0;
                            search_offset     <= 0;
                            if (eos_pending && replay_count == 0)
                                eos_pending <= 1'b0;
                            state <= ST_IDLE;
                        end else begin
                            emit_idx <= emit_idx + 1'b1;
                        end
                    end
                end

                default: state <= ST_IDLE;
            endcase
        end
    end

endmodule
