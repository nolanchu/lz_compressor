// ============================================================================
// lz_e2e_chisel_tb.sv - End-to-end testbench: SV compressor + Chisel decompressor
//
// This testbench verifies that the SystemVerilog compressor produces output
// that the Chisel decompressor can correctly decompress back to the original.
//
// Test flow:
// 1. Read input data from file (or generate patterns)
// 2. Feed through SV compressor
// 3. Adapter converts single-byte to multi-byte interface
// 4. Chisel decompressor decodes back to original
// 5. Collector stores output
// 6. Compare output with original input
// ============================================================================
module lz_e2e_chisel_tb;
    import lz_pkg::*;

    // ========================================================================
    // Parameters
    // ========================================================================
    parameter int MAX_INPUT_BYTES  = 4096000;
    parameter int MAX_OUTPUT_BYTES = 4096000;
    parameter int DECOMP_CHARS_IN  = 8;
    parameter int DECOMP_CHARS_OUT = 8;

    localparam int IN_CNT_W  = $clog2(DECOMP_CHARS_IN+1);
    localparam int OUT_CNT_W = $clog2(DECOMP_CHARS_OUT+1);
    localparam int RA_W      = $clog2(MAX_OUTPUT_BYTES);

    // Clock period
    parameter real CLK_PERIOD = 10.0;

    // ========================================================================
    // Test control
    // ========================================================================
    string input_file  = "";
    string output_file = "";
    int    test_size   = 256;
    int    test_pattern = 0;  // 0=file, 1=zeros, 2=sequential, 3=random, 4=repeating

    // ========================================================================
    // Clock and reset
    // ========================================================================
    logic clk   = 1'b0;
    logic rst_n = 1'b0;

    always #(CLK_PERIOD/2.0) clk = ~clk;

    // ========================================================================
    // Test data storage
    // ========================================================================
    logic [7:0] input_data [0:MAX_INPUT_BYTES-1];
    int         input_length;

    // ========================================================================
    // Compressor interface
    // ========================================================================
    logic                 comp_in_valid;
    logic                 comp_in_ready;
    logic [CHAR_BITS-1:0] comp_in_data;
    logic                 comp_in_last;

    logic                 comp_out_valid;
    logic                 comp_out_ready;
    logic [CHAR_BITS-1:0] comp_out_data;
    logic                 comp_out_last;

    // ========================================================================
    // Adapter to decompressor interface
    // ========================================================================
    logic [IN_CNT_W-1:0]  decomp_in_valid;
    logic [IN_CNT_W-1:0]  decomp_in_ready;
    logic [CHAR_BITS-1:0] decomp_in_bits [0:DECOMP_CHARS_IN-1];
    logic                 decomp_in_finished;

    // ========================================================================
    // Decompressor to collector interface
    // ========================================================================
    logic [OUT_CNT_W-1:0]  decomp_out_valid;
    logic [OUT_CNT_W-1:0]  decomp_out_ready;
    logic [CHAR_BITS-1:0]  decomp_out_bits [0:DECOMP_CHARS_OUT-1];
    logic                  decomp_out_finished;

    // ========================================================================
    // Collector status
    // ========================================================================
    logic                 collector_done;
    logic [$clog2(MAX_OUTPUT_BYTES+1)-1:0] output_byte_count;
    logic [RA_W-1:0]       read_addr;
    logic [CHAR_BITS-1:0]  read_data;

    // ========================================================================
    // Instantiate SV compressor
    // ========================================================================
    lz_compressor #(
        .HIST_SIZE(CAM_SIZE),
        .FIFO_DEPTH(16)
    ) u_compressor (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(comp_in_valid),
        .in_ready(comp_in_ready),
        .in_data(comp_in_data),
        .in_last(comp_in_last),
        .out_valid(comp_out_valid),
        .out_ready(comp_out_ready),
        .out_data(comp_out_data),
        .out_last(comp_out_last)
    );

    // ========================================================================
    // Instantiate adapter
    // ========================================================================
    lz_decomp_adapter #(
        .DECOMP_CHARS_IN(DECOMP_CHARS_IN)
    ) u_adapter (
        .clk(clk),
        .rst_n(rst_n),
        .comp_out_valid(comp_out_valid),
        .comp_out_ready(comp_out_ready),
        .comp_out_data(comp_out_data),
        .comp_out_last(comp_out_last),
        .decomp_in_valid(decomp_in_valid),
        .decomp_in_ready(decomp_in_ready),
        .decomp_in_bits(decomp_in_bits),
        .decomp_in_finished(decomp_in_finished)
    );

    // ========================================================================
    // Instantiate Chisel decompressor wrapper
    // ========================================================================
    lz_decompressor_wrapper #(
        .CHARS_IN(DECOMP_CHARS_IN),
        .CHARS_OUT(DECOMP_CHARS_OUT)
    ) u_decomp_wrapper (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(decomp_in_valid),
        .in_ready(decomp_in_ready),
        .in_bits(decomp_in_bits),
        .in_finished(decomp_in_finished),
        .out_valid(decomp_out_valid),
        .out_ready(decomp_out_ready),
        .out_bits(decomp_out_bits),
        .out_finished(decomp_out_finished)
    );

    // ========================================================================
    // Instantiate output collector
    // ========================================================================
    lz_decomp_output_collector #(
        .DECOMP_CHARS_OUT(DECOMP_CHARS_OUT),
        .MAX_OUTPUT_BYTES(MAX_OUTPUT_BYTES)
    ) u_collector (
        .clk(clk),
        .rst_n(rst_n),
        .decomp_out_valid(decomp_out_valid),
        .decomp_out_ready(decomp_out_ready),
        .decomp_out_bits(decomp_out_bits),
        .decomp_out_finished(decomp_out_finished),
        .done(collector_done),
        .output_byte_count(output_byte_count),
        .read_addr(read_addr),
        .read_data(read_data)
    );

    // ========================================================================
    // Input driver (patched)
    //   - Drive comp_in_* combinationally from input_idx
    //   - Only update input_idx/input_done on real handshake
    //   - Avoid 1-cycle skew between index and data/last
    // ========================================================================
    int  input_idx;
    logic input_done;

    // Combinational drive of input signals
    assign comp_in_valid = rst_n && !input_done;
    assign comp_in_data  = input_data[input_idx];
    assign comp_in_last  = (input_idx == (input_length - 1));

    // Index update on handshake
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            input_idx  <= 0;
            input_done <= 1'b0;
        end else begin
            if (!input_done && comp_in_ready) begin
                if (input_idx == (input_length - 1)) begin
                    input_done <= 1'b1;
                end else begin
                    input_idx <= input_idx + 1;
                end
            end
        end
    end

    // ========================================================================
    // Test patterns
    // ========================================================================
    task automatic generate_test_pattern(int pattern, int size);
        case (pattern)
            1: begin // zeros
                for (int i = 0; i < size; i++) input_data[i] = 8'h00;
            end
            2: begin // sequential
                for (int i = 0; i < size; i++) input_data[i] = i[7:0];
            end
            3: begin // random
                for (int i = 0; i < size; i++) input_data[i] = 8'($urandom_range(0, 255));
            end
            4: begin // repeating ABCD
                for (int i = 0; i < size; i++) begin
                    case (i % 4)
                        0: input_data[i] = 8'h41; // A
                        1: input_data[i] = 8'h42; // B
                        2: input_data[i] = 8'h43; // C
                        3: input_data[i] = 8'h44; // D
                    endcase
                end
            end
            5: begin // escape character heavy
                for (int i = 0; i < size; i++) begin
                    if (i % 3 == 0) input_data[i] = ESCAPE_CHAR;
                    else            input_data[i] = 8'($urandom_range(0, 255));
                end
            end
            6: begin // text-like
                for (int i = 0; i < size; i++) begin
                    int r;
                    // Mix of letters, spaces, common patterns
                    r = $urandom_range(0, 100);
                    if (r < 20)      input_data[i] = 8'h20; // space
                    else if (r < 70) input_data[i] = 8'(8'h61 + $urandom_range(0, 25)); // a-z
                    else             input_data[i] = 8'(8'h41 + $urandom_range(0, 25)); // A-Z
                end
            end
            default: begin // zeros (fallback)
                for (int i = 0; i < size; i++) input_data[i] = 8'h00;
            end
        endcase
        input_length = size;
    endtask

    task automatic load_input_file(string filename);
        int fd;
        int byte_val;
        int i;

        fd = $fopen(filename, "rb");
        if (fd == 0) begin
            $display("ERROR: Could not open input file: %s", filename);
            $finish;
        end

        i = 0;
        while (!$feof(fd) && i < MAX_INPUT_BYTES) begin
            byte_val = $fgetc(fd);
            if (byte_val >= 0) begin
                input_data[i] = byte_val[7:0];
                i++;
            end
        end
        input_length = i;
        $fclose(fd);
        $display("Loaded %0d bytes from %s", input_length, filename);
    endtask

    task automatic save_output_file(string filename, int count);
        int fd;
        fd = $fopen(filename, "wb");
        if (fd == 0) begin
            $display("ERROR: Could not open output file: %s", filename);
            return;
        end
        for (int i = 0; i < count; i++) begin
            read_addr = RA_W'(i);
            #1; // Wait for read
            $fwrite(fd, "%c", read_data);
        end
        $fclose(fd);
        $display("Saved %0d bytes to %s", count, filename);
    endtask

    // ========================================================================
    // Verification
    // ========================================================================
    task automatic verify_output();
        int errors;
        int out_cnt;
        int cmp_cnt;
        logic [7:0] expected, actual;

        errors  = 0;
        out_cnt = int'(output_byte_count);

        if (out_cnt != input_length) begin
            $display("ERROR: Length mismatch! Input: %0d, Output: %0d",
                     input_length, out_cnt);
            errors++;
        end

        cmp_cnt = (out_cnt < input_length) ? out_cnt : input_length;

        for (int i = 0; i < cmp_cnt; i++) begin
            read_addr = RA_W'(i);
            #1;
            expected = input_data[i];
            actual   = read_data;
            if (expected !== actual) begin
                if (errors < 10) begin
                    $display("ERROR at byte %0d: expected 0x%02X, got 0x%02X",
                             i, expected, actual);
                end
                errors++;
            end
        end

        if (errors == 0) begin
            $display("PASS: All %0d bytes match!", input_length);
        end else begin
            $display("FAIL: %0d errors found", errors);
        end
    endtask

    // ========================================================================
    // Main test sequence
    // ========================================================================
    initial begin
        // Parse plusargs
        if ($value$plusargs("input=%s", input_file)) begin
            test_pattern = 0;
        end
        void'($value$plusargs("output=%s", output_file));
        void'($value$plusargs("pattern=%d", test_pattern));
        void'($value$plusargs("size=%d", test_size));

        $display("========================================");
        $display("LZ E2E Test: SV Compressor + Chisel Decompressor");
        $display("========================================");

        // Load or generate test data FIRST (so input_length is valid before release of reset)
        if (input_file != "") begin
            load_input_file(input_file);
        end else begin
            $display("Using test pattern %0d with size %0d", test_pattern, test_size);
            generate_test_pattern(test_pattern, test_size);
        end
        $display("Input length: %0d bytes", input_length);

        // Reset sequencing
        rst_n = 1'b0;
        repeat(10) @(posedge clk);

        // Deassert reset away from posedge to avoid race with always_ff blocks
        @(negedge clk);
        rst_n = 1'b1;

        repeat(5) @(posedge clk);
        
        // Wait for completion with timeout
        fork
            begin
                wait(collector_done);
                $display("Decompression complete!");
            end
            begin
                repeat(input_length * 100 + 10000) @(posedge clk);
                $display("ERROR: Timeout waiting for completion!");
            end
        join_any
        disable fork;

        repeat(100) @(posedge clk);

        // Verify output
        $display("Output length: %0d bytes", int'(output_byte_count));
        verify_output();

        // Save output if requested
        if (output_file != "") begin
            save_output_file(output_file, int'(output_byte_count));
        end

        $display("========================================");
        $finish;
    end

    // ========================================================================
    // Debug monitoring - trace compressed bytes and decompressed output
    // ========================================================================
    int comp_out_byte_num = 0;
    int decomp_out_byte_num = 0;
    int comp_in_byte_num = 0;

    // Monitor compressor INPUT - what bytes are being fed in
    always @(posedge clk) begin
        if (rst_n && comp_in_valid && comp_in_ready) begin
            if ($test$plusargs("debug") && comp_in_byte_num < 50) begin
                $display("[COMP IN]  byte %0d: 0x%02X ('%c') %s",
                         comp_in_byte_num, comp_in_data,
                         (comp_in_data >= 32 && comp_in_data < 127) ? comp_in_data : 8'h3F,
                         comp_in_last ? "(LAST)" : "");
            end
            comp_in_byte_num <= comp_in_byte_num + 1;
        end
    end

    // Monitor compressor output
    always @(posedge clk) begin
        if (rst_n && comp_out_valid && comp_out_ready) begin
            if ($test$plusargs("debug") && comp_out_byte_num < 50) begin
                $display("[COMP OUT] byte %0d: 0x%02X ('%c') %s",
                         comp_out_byte_num, comp_out_data,
                         (comp_out_data >= 32 && comp_out_data < 127) ? comp_out_data : 8'h3F,
                         comp_out_last ? "(LAST)" : "");
            end
            comp_out_byte_num <= comp_out_byte_num + 1;
        end
    end

    // Monitor match tracker → encoder interface (internal compressor signals)
    // Access internal signals through hierarchy
    always @(posedge clk) begin
        if (rst_n && $test$plusargs("debug")) begin
            if (u_compressor.mt_out_valid && u_compressor.mt_out_ready) begin
                if (u_compressor.mt_out_is_match) begin
                    $display("[MT→ENC]   MATCH addr=%0d len=%0d %s",
                             u_compressor.mt_out_addr,
                             u_compressor.mt_out_len,
                             u_compressor.mt_out_last ? "(LAST)" : "");
                end else begin
                    $display("[MT→ENC]   LITERAL 0x%02X ('%c') %s",
                             u_compressor.mt_out_literal,
                             (u_compressor.mt_out_literal >= 32 && u_compressor.mt_out_literal < 127) ?
                                 u_compressor.mt_out_literal : 8'h3F,
                             u_compressor.mt_out_last ? "(LAST)" : "");
                end
            end
        end
    end

    // Trace match tracker state machine for deep debugging
    always @(posedge clk) begin
        if (rst_n && $test$plusargs("debug_mt")) begin
            $display("[MT STATE] state=%0d in_valid=%b in_ready=%b in_data=0x%02X replay_idx=%0d replay_cnt=%0d",
                     u_compressor.u_tracker.state,
                     comp_in_valid,
                     u_compressor.u_tracker.in_ready,
                     comp_in_data,
                     u_compressor.u_tracker.replay_idx,
                     u_compressor.u_tracker.replay_count);
        end
    end

    // Monitor decompressor output
    always @(posedge clk) begin
        if (rst_n && decomp_out_valid > 0 && decomp_out_ready > 0) begin
            automatic int transfer_count = (decomp_out_valid < decomp_out_ready) ?
                                           int'(decomp_out_valid) : int'(decomp_out_ready);
            if ($test$plusargs("debug") && decomp_out_byte_num < 50) begin
                $write("[DECOMP OUT] bytes %0d-%0d: ",
                       decomp_out_byte_num, decomp_out_byte_num + transfer_count - 1);
                for (int i = 0; i < transfer_count; i++) begin
                    $write("0x%02X ", decomp_out_bits[i]);
                end
                $display("%s", decomp_out_finished ? "(FINISHED)" : "");
            end
            decomp_out_byte_num <= decomp_out_byte_num + transfer_count;
        end
    end

    // Monitor adapter state
    always @(posedge clk) begin
        if (rst_n && $test$plusargs("debug_adapter")) begin
            if (decomp_in_valid > 0 || decomp_in_ready > 0) begin
                $write("[ADAPTER] valid=%0d ready=%0d finished=%b bits: ",
                       decomp_in_valid, decomp_in_ready, decomp_in_finished);
                for (int i = 0; i < int'(decomp_in_valid); i++) begin
                    $write("0x%02X ", decomp_in_bits[i]);
                end
                $display("");
            end
        end
    end

    // ========================================================================
    // Waveform dump
    // ========================================================================
    initial begin
        if ($test$plusargs("waves")) begin
            $dumpfile("lz_e2e_chisel.vcd");
            $dumpvars(0, lz_e2e_chisel_tb);
        end
    end

endmodule
