// ============================================================================
// lz_compressor_tb.sv - Top-level testbench
// ============================================================================
module lz_compressor_tb;
    import lz_pkg::*;

    localparam int TEST_HIST_SIZE = CAM_SIZE;  // Use CAM_SIZE from lz_pkg
    localparam int FIFO_DEPTH = 16;
    
    logic clk = 0;
    logic rst_n;
    
    logic in_valid, in_ready;
    logic [CHAR_BITS-1:0] in_data;
    logic in_last;
    
    logic out_valid, out_ready;
    logic [CHAR_BITS-1:0] out_data;
    logic out_last;
    
    always #5 clk = ~clk;
    
    lz_compressor #(
        .HIST_SIZE(TEST_HIST_SIZE),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (.*);
    
    int errors = 0;
    logic [CHAR_BITS-1:0] output_bytes [$];
    
    task automatic check(logic cond, string msg);
        if (!cond) begin $display("FAIL: %s", msg); errors++; end
    endtask
    
    task automatic do_reset();
        output_bytes.delete();
        rst_n = 0;
        in_valid = 0;
        in_data = 0;
        in_last = 0;
        out_ready = 1;
        repeat(3) @(posedge clk);
        rst_n = 1;
        @(posedge clk);
        #1;
    endtask
    
    // Compress input and collect output
    task automatic compress(logic [CHAR_BITS-1:0] data [], int timeout = 50000);
        int idx;
        int wait_cycles;
        output_bytes.delete();
        idx = 0;
        wait_cycles = 0;
        
        fork : COMPRESS_FORK
            // Input driver
            begin
                while (idx < data.size()) begin
                    @(posedge clk);
                    #1;
                    if (in_ready) begin
                        in_valid <= 1;
                        in_data <= data[idx];
                        in_last <= (idx == data.size() - 1);
                        idx++;
                    end
                    wait_cycles++;
                    if (wait_cycles > timeout) begin
                        $display("ERROR: Input timeout at idx=%0d", idx);
                        disable COMPRESS_FORK;
                    end
                end
                @(posedge clk);
                in_valid <= 0;
                in_last <= 0;
            end
            
            // Output collector
            begin
                forever begin
                    @(posedge clk);
                    #1;
                    if (out_valid && out_ready) begin
                        output_bytes.push_back(out_data);
                        wait_cycles = 0;
                        if (out_last) break;
                    end else begin
                        wait_cycles++;
                        if (wait_cycles > timeout) begin
                            $display("ERROR: Output timeout");
                            disable COMPRESS_FORK;
                        end
                    end
                end
            end
        join
        
        repeat(10) @(posedge clk);
    endtask
    
    task automatic print_output();
        int i;
        $write("  Output (%0d bytes): ", output_bytes.size());
        for (i = 0; i < output_bytes.size(); i++) begin
            $write("%02X ", output_bytes[i]);
            if ((i+1) % 16 == 0 && i+1 < output_bytes.size()) $write("\n                      ");
        end
        $write("\n");
    endtask
    
    task automatic check_output(logic [CHAR_BITS-1:0] expected [$], string msg);
        int i;
        if (output_bytes.size() != expected.size()) begin
            $display("FAIL: %s - size mismatch (got %0d, expected %0d)",
                     msg, output_bytes.size(), expected.size());
            errors++;
            return;
        end
        for (i = 0; i < expected.size(); i++) begin
            if (output_bytes[i] !== expected[i]) begin
                $display("FAIL: %s - byte %0d mismatch (got 0x%02X, expected 0x%02X)",
                         msg, i, output_bytes[i], expected[i]);
                errors++;
                return;
            end
        end
        $display("PASS: %s", msg);
    endtask
    
    initial begin
        int i;
        logic [CHAR_BITS-1:0] long_data [];
        
        $display("=== LZ Compressor Top-Level Testbench ===");
        
        // ====================================================================
        // Test 1: All unique - no compression
        // ====================================================================
        $display("\nTest 1: ABCDEFGH - all literals");
        do_reset();
        compress('{8'h41, 8'h42, 8'h43, 8'h44, 8'h45, 8'h46, 8'h47, 8'h48});
        print_output();
        check_output('{8'h41, 8'h42, 8'h43, 8'h44, 8'h45, 8'h46, 8'h47, 8'h48},
                     "all literals");
        
        // ====================================================================
        // Test 2: ABCDABCD - 4 literals + match encoding
        // Match header: addr=0, len=4 -> [0x67][0x80][0x00]
        // ====================================================================
        $display("\nTest 2: ABCDABCD");
        do_reset();
        compress('{8'h41, 8'h42, 8'h43, 8'h44, 8'h41, 8'h42, 8'h43, 8'h44});
        print_output();
        check_output('{8'h41, 8'h42, 8'h43, 8'h44, 8'h67, 8'h80, 8'h00},
                     "ABCDABCD compression");
        
        // ====================================================================
        // Test 3: RLE - AAAAAAAA
        // A + match(addr=0, len=7) -> [A][0x67][0x80][0x03]
        // ====================================================================
        $display("\nTest 3: AAAAAAAA - RLE");
        do_reset();
        compress('{8'h41, 8'h41, 8'h41, 8'h41, 8'h41, 8'h41, 8'h41, 8'h41});
        print_output();
        check_output('{8'h41, 8'h67, 8'h80, 8'h03}, "RLE compression");
        
        // ====================================================================
        // Test 4: Escape character - 'gg'
        // First 'g': literal -> [0x67][0x67]
        // Second 'g': matches at addr=0, count=1, then EOS
        // count=1 < MIN_MATCH, so emit as literal -> [0x67][0x67]
        // Total: 4 bytes
        // ====================================================================
        $display("\nTest 4: 'gg' - escape characters");
        do_reset();
        compress('{8'h67, 8'h67});
        print_output();
        check_output('{8'h67, 8'h67, 8'h67, 8'h67}, "escape doubling");
        
        // ====================================================================
        // Test 5: Failed speculation - ABCABX
        // ====================================================================
        $display("\nTest 5: ABCABX - failed speculation");
        do_reset();
        compress('{8'h41, 8'h42, 8'h43, 8'h41, 8'h42, 8'h58});
        print_output();
        check_output('{8'h41, 8'h42, 8'h43, 8'h41, 8'h42, 8'h58},
                     "failed speculation - all literals");
        
        // ====================================================================
        // Test 6: hello hello hello
        // ====================================================================
        $display("\nTest 6: 'hello hello hello'");
        do_reset();
        compress('{8'h68, 8'h65, 8'h6c, 8'h6c, 8'h6f, 8'h20,  // "hello "
                   8'h68, 8'h65, 8'h6c, 8'h6c, 8'h6f, 8'h20,  // "hello "
                   8'h68, 8'h65, 8'h6c, 8'h6c, 8'h6f});       // "hello"
        print_output();
        $display("  (compression ratio check - input 17 bytes)");
        
        // ====================================================================
        // Test 7: Long repeated pattern
        // ====================================================================
        $display("\nTest 7: Long repeated pattern");
        do_reset();
        long_data = new[100];
        for (i = 0; i < 100; i++) long_data[i] = (i % 2) ? 8'h59 : 8'h58;
        compress(long_data);
        print_output();
        $display("  Input: 100 bytes, Output: %0d bytes, Ratio: %.2f",
                 output_bytes.size(), real'(output_bytes.size()) / 100.0);
        
        // ====================================================================
        // Results
        // ====================================================================
        $display("\n=== Results ===");
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("FAILED: %0d errors", errors);
        $finish;
    end
    
    initial begin #1000000; $display("TIMEOUT"); $finish; end
endmodule
