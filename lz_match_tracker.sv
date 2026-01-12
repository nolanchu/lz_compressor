// ============================================================================
// lz_match_tracker.sv
//
// FIFO-history match tracker with:
//   • NO variable barrel-shift (timing-friendly)
//   • Limited overlap/RLE over the most-recent RLE_WIN bytes (works even before
//     the main history is full), implemented with an independent recent-byte
//     shift register.
//
// Key ideas:
//   1) Long (non-RLE) candidates are tracked in ABSOLUTE compare-position space:
//        long_abs_mask[j] == 1  <=> candidate start i = j - search_offset is alive
//      Filtering is just AND with eq_vec (no shifting), then we advance with
//      a fixed <<1 each byte.
//      Includes a sentinel bit [HIST_SIZE] so candidates can "walk off" the end
//      and die on the next byte (correct killer-byte behavior).
//
//   2) Limited RLE candidates are tracked ONLY for the last K bytes of history,
//      where K = min(RLE_WIN, hist_len_at_start). These are indexed by k = distance
//      from newest: k=0 (newest start), k=K-1 (oldest in window).
//      Period is plen = k+1, and we keep phase = (search_offset mod plen) per k.
//      Compare uses recent_hist[k - phase] (no big muxes, no variable base).
//
//   3) One-deep SEARCH compare queue (same as your timing-closed version):
//        enqueue byte B -> eq_vec_q (history[j]==B) for j<hist_count_at_start
//        next cycle consume eq_vec_q to decide survive/die, and to gate in_ready.
//      This prevents "running past the killer byte".
//
// CRITICAL FIX preserved:
//   If do_hist_write is in-flight while in ST_IDLE, the FIFO will update at the
//   upcoming edge. first-byte match + hist_len snapshot are computed in the
//   effective post-write ordering (eff_history_byte / eff_hist_len).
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
    localparam int PENDING_SIZE = 64; // assumed >= MAX_MATCH

    localparam int RLE_WIN_RAW = (lz_pkg::RLE_MAX_PERIOD < 1) ? 1 : lz_pkg::RLE_MAX_PERIOD;
    localparam int RLE_WIN     = (RLE_WIN_RAW > HIST_SIZE) ? HIST_SIZE : RLE_WIN_RAW;
    localparam int RLE_PHASE_BITS = (RLE_WIN <= 1) ? 1 : $clog2(RLE_WIN);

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
    // Recent-byte shift register (independent of history indexing)
    // recent_hist[0] = newest, recent_hist[1] = 1 byte ago, etc.
    // Only updated when a history write actually commits (do_hist_write at edge).
    // ========================================================================
    logic [CHAR_BITS-1:0] recent_hist [RLE_WIN];
    logic [$clog2(RLE_WIN+1)-1:0] recent_count;

    integer rr;
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            recent_count <= '0;
        end else if (do_hist_write) begin
            // shift older
            for (rr = RLE_WIN-1; rr > 0; rr = rr - 1)
                recent_hist[rr] <= recent_hist[rr-1];
            recent_hist[0] <= hist_write_byte;

            if (recent_count < RLE_WIN[$clog2(RLE_WIN+1)-1:0])
                recent_count <= recent_count + 1'b1;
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
    // States
    // ========================================================================
    typedef enum logic [2:0] {
        ST_IDLE,
        ST_START_SEARCH,
        ST_SEARCH,
        ST_EMIT_MATCH,
        ST_EMIT_LIT,
        ST_WRITE_HIST
    } state_t;

    state_t state;

    // ========================================================================
    // Search/match regs
    // ========================================================================
    // Long candidates in absolute compare-position space, with sentinel bit
    logic [HIST_SIZE:0] long_abs_mask;

    // Limited RLE candidates indexed by k = distance from newest (0..rle_count_at_start-1)
    logic [RLE_WIN-1:0]          rle_active;
    logic [RLE_PHASE_BITS-1:0]   rle_phase [RLE_WIN];
    logic [$clog2(RLE_WIN+1)-1:0] rle_count_at_start; // K = min(RLE_WIN, hist_len_at_start)
    logic [$clog2(HIST_SIZE+1)-1:0] end_idx_at_start; // = hist_len_at_start - 1

    logic [$clog2(MAX_MATCH+1)-1:0] search_offset;   // matched length so far (starts at 1)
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
    // Current byte to process (from input or replay)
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
    // First-byte match vector (start indices) in effective post-write space
    // ========================================================================
    logic [HIST_SIZE-1:0] first_byte_match_vec;
    integer mi;
    always_comb begin
        first_byte_match_vec = '0;
        if (state == ST_IDLE && process_valid) begin
            int hlen;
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

    // ========================================================================
    // Stage-B combinational consume of queued compare
    // ========================================================================
    logic [HIST_SIZE:0] eq_ext;
    logic [HIST_SIZE:0] long_survive;
    logic               long_survive_any;

    logic [RLE_WIN-1:0] recent_eq;
    logic [RLE_WIN-1:0] rle_survive;
    logic               rle_survive_any;

    logic has_surviving_b;
    logic has_any_active_b;

    logic [CAM_ADDR_BITS-1:0] lowest_active_b;
    logic [CAM_ADDR_BITS-1:0] lowest_survivor_b;

    integer fj;
    always_comb begin
        // defaults
        eq_ext           = {1'b0, eq_vec_q};
        long_survive     = '0;
        long_survive_any = 1'b0;

        recent_eq        = '0;
        rle_survive      = '0;
        rle_survive_any  = 1'b0;

        has_surviving_b  = 1'b0;
        has_any_active_b = 1'b0;

        lowest_active_b   = '0;
        lowest_survivor_b = '0;

        // Precompute recent_eq against kill_byte_q
        for (int d = 0; d < RLE_WIN; d++) begin
            if (pipe_valid_q && (d < int'(rle_count_at_start)))
                recent_eq[d] = (recent_hist[d] == kill_byte_q);
            else
                recent_eq[d] = 1'b0;
        end

        // Any active pre-compare
        has_any_active_b = (|long_abs_mask) | (|rle_active);

        // Lowest active (pre-compare) across long + rle
        begin
            logic have_long, have_rle;
            int unsigned long_j, long_i;
            int rle_k_max;
            int unsigned rle_i;

            have_long = 1'b0;
            have_rle  = 1'b0;

            // lowest j set in long_abs_mask (scan high->low so last hit is lowest index)
            long_j = 0;
            for (fj = HIST_SIZE; fj >= 0; fj = fj - 1) begin
                if (long_abs_mask[fj]) begin
                    long_j = fj;
                    have_long = 1'b1;
                end
            end
            if (have_long) long_i = long_j - int'(search_offset);
            else           long_i = 0;

            // largest k active => lowest i = end - k
            rle_k_max = -1;
            for (int k = 0; k < RLE_WIN; k++) begin
                if (k < int'(rle_count_at_start) && rle_active[k]) begin
                    rle_k_max = k;
                    have_rle = 1'b1;
                end
            end
            if (have_rle) rle_i = int'(end_idx_at_start) - rle_k_max;
            else          rle_i = 0;

            if (have_long && have_rle)
                lowest_active_b = (long_i <= rle_i) ? long_i[CAM_ADDR_BITS-1:0] : rle_i[CAM_ADDR_BITS-1:0];
            else if (have_long)
                lowest_active_b = long_i[CAM_ADDR_BITS-1:0];
            else if (have_rle)
                lowest_active_b = rle_i[CAM_ADDR_BITS-1:0];
            else
                lowest_active_b = '0;
        end

        if (state == ST_SEARCH && pipe_valid_q) begin
            // ---- long candidates (no-RLE): survive = abs_mask & eq_ext (MSB eq is 0)
            long_survive     = long_abs_mask & eq_ext;
            long_survive_any = |long_survive;

            // ---- rle candidates (wrap) within recent window
            for (int k = 0; k < RLE_WIN; k++) begin
                if (k < int'(rle_count_at_start) && rle_active[k]) begin
                    int plen;
                    int phase;
                    int d;

                    plen  = k + 1;                 // period = k+1
                    phase = int'(rle_phase[k]);    // 0..plen-1
                    d     = k - phase;             // distance-from-newest index

                    if (d >= 0 && d < int'(rle_count_at_start))
                        rle_survive[k] = recent_eq[d];
                    else
                        rle_survive[k] = 1'b0;
                end else begin
                    rle_survive[k] = 1'b0;
                end
            end
            rle_survive_any = |rle_survive;

            has_surviving_b = long_survive_any | rle_survive_any;

            // Lowest survivor (post-compare) across long_survive + rle_survive
            begin
                logic have_long_s, have_rle_s;
                int unsigned long_j_s, long_i_s;
                int rle_k_s;
                int unsigned rle_i_s;

                have_long_s = 1'b0;
                have_rle_s  = 1'b0;

                long_j_s = 0;
                for (fj = HIST_SIZE; fj >= 0; fj = fj - 1) begin
                    if (long_survive[fj]) begin
                        long_j_s = fj;
                        have_long_s = 1'b1;
                    end
                end
                if (have_long_s) long_i_s = long_j_s - int'(search_offset);
                else             long_i_s = 0;

                rle_k_s = -1;
                for (int k = 0; k < RLE_WIN; k++) begin
                    if (k < int'(rle_count_at_start) && rle_survive[k]) begin
                        rle_k_s = k;
                        have_rle_s = 1'b1;
                    end
                end
                if (have_rle_s) rle_i_s = int'(end_idx_at_start) - rle_k_s;
                else            rle_i_s = 0;

                if (have_long_s && have_rle_s)
                    lowest_survivor_b = (long_i_s <= rle_i_s) ? long_i_s[CAM_ADDR_BITS-1:0] : rle_i_s[CAM_ADDR_BITS-1:0];
                else if (have_long_s)
                    lowest_survivor_b = long_i_s[CAM_ADDR_BITS-1:0];
                else if (have_rle_s)
                    lowest_survivor_b = rle_i_s[CAM_ADDR_BITS-1:0];
                else
                    lowest_survivor_b = '0;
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
            search_enq_ok = has_surviving_b;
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
                ST_START_SEARCH: in_ready = 1'b0;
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

            long_abs_mask       <= '0;
            rle_active          <= '0;
            for (int k = 0; k < RLE_WIN; k++) rle_phase[k] <= '0;
            rle_count_at_start  <= '0;
            end_idx_at_start    <= '0;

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
            do_hist_write <= 1'b0;

            // default: no queued compare unless we explicitly enqueue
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
                    // Snapshot history length for SEARCH
                    hist_count_at_start <= start_hist_len_q;
                    search_offset       <= 1;
                    pipe_valid_q        <= 1'b0;

                    // Compute rle_count_at_start = min(RLE_WIN, hist_len)
                    begin
                        int hlen;
                        int kcount;
                        hlen = int'(start_hist_len_q);
                        kcount = (hlen < RLE_WIN) ? hlen : RLE_WIN;
                        rle_count_at_start <= $unsigned(kcount);
                        end_idx_at_start   <= (hlen > 0) ? $unsigned(hlen - 1) : '0;

                        // Init limited RLE candidates by distance-from-newest k:
                        // start index i = end - k
                        for (int k = 0; k < RLE_WIN; k++) begin
                            if (k < kcount) begin
                                int i;
                                i = (hlen - 1) - k;
                                rle_active[k] <= start_candidates_q[i];

                                // phase = 1 mod (k+1) since search_offset starts at 1
                                if ((k + 1) <= 1) rle_phase[k] <= '0;
                                else              rle_phase[k] <= logic'(1);
                            end else begin
                                rle_active[k] <= 1'b0;
                                rle_phase[k]  <= '0;
                            end
                        end

                        // Init long abs mask for offset=1: j = i+1
                        // Exclude the RLE-window starts from long mask (only up to 32 clears)
                        begin
                            logic [HIST_SIZE:0] abs_init;
                            abs_init = ({1'b0, start_candidates_q} << 1);

                            // Quartus requires constant loop bounds: loop over RLE_WIN and guard with kcount
                            for (int k = 0; k < RLE_WIN; k++) begin
                                if (k < kcount) begin
                                    int j;
                                    j = hlen - k; // j = (i+1) = (hlen-1-k)+1
                                    if (j >= 0 && j <= HIST_SIZE)
                                        abs_init[j] = 1'b0;
                                end
                            end

                            long_abs_mask <= abs_init;
                        end
                    end

                    state <= ST_SEARCH;
                end

                // ============================================================
                ST_SEARCH: begin
                    // 1) Consume queued compare (if any)
                    if (pipe_valid_q) begin
                        if (has_surviving_b) begin
                            // Advance long candidates by 1 absolute position
                            long_abs_mask <= (long_survive << 1);

                            // Advance RLE candidates: keep survivors + update phase
                            for (int k = 0; k < RLE_WIN; k++) begin
                                if (k < int'(rle_count_at_start)) begin
                                    if (rle_survive[k]) begin
                                        int plen;
                                        plen = k + 1;
                                        rle_active[k] <= 1'b1;

                                        if (plen <= 1) begin
                                            rle_phase[k] <= '0;
                                        end else if (int'(rle_phase[k]) + 1 >= plen) begin
                                            rle_phase[k] <= '0;
                                        end else begin
                                            rle_phase[k] <= rle_phase[k] + 1'b1;
                                        end
                                    end else begin
                                        rle_active[k] <= 1'b0;
                                        // phase don't-care when inactive
                                    end
                                end else begin
                                    rle_active[k] <= 1'b0;
                                end
                            end

                            search_offset <= search_offset + 1'b1;

                            // If EOS and no new byte to consume, finalize match here
                            if (eos_pending && !process_valid) begin
                                if ((search_offset + 1) >= MIN_MATCH) begin
                                    match_addr     <= lowest_survivor_b;
                                    match_count    <= search_offset + 1;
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
                            // queued byte killed all candidates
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
                        if (search_offset >= MIN_MATCH && ((|long_abs_mask) || (|rle_active))) begin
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
                        long_abs_mask     <= '0;
                        rle_active        <= '0;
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
                            pending_count <= 0;
                            long_abs_mask <= '0;
                            rle_active    <= '0;
                            search_offset <= 0;
                            if (eos_pending && replay_count == 0) begin
                                eos_pending <= 1'b0;
                            end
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
