// ============================================================================
// lz_encoder_tb.sv - Thorough testbench for encoder
// ============================================================================
module lz_encoder_tb;
    import lz_pkg::*;
    
    logic clk = 0;
    logic rst_n;
    
    logic in_valid, in_ready;
    logic is_match;
    logic [CHAR_BITS-1:0] literal;
    logic [CAM_ADDR_BITS-1:0] match_addr;
    logic [MATCH_LEN_BITS-1:0] match_len;
    
    logic out_valid, out_ready;
    logic [CHAR_BITS-1:0] out_data;
    
    always #5 clk = ~clk;
    
    lz_encoder dut (.*);
    
    int errors = 0;
    logic [CHAR_BITS-1:0] output_bytes [$];
    
    task automatic check(logic cond, string msg);
        if (!cond) begin $display("FAIL: %s", msg); errors++; end
    endtask
    
    // Reset DUT
    task automatic do_reset();
        rst_n = 0;
        in_valid = 0;
        is_match = 0;
        literal = 0;
        match_addr = 0;
        match_len = 0;
        out_ready = 1;
        repeat(3) @(posedge clk);
        rst_n = 1;
        @(posedge clk);
        #1;
    endtask
    
    // Send literal and collect all output bytes
    task automatic send_literal(logic [CHAR_BITS-1:0] lit);
        output_bytes.delete();
        
        // Wait for ready
        while (!in_ready) @(posedge clk);
        
        // Send command
        @(posedge clk);
        in_valid <= 1;
        is_match <= 0;
        literal <= lit;
        
        // Wait for acceptance
        @(posedge clk);
        in_valid <= 0;
        #1;  // Let DUT state update before checking in_ready
        
        // Collect output until idle again
        while (!in_ready) begin
            if (out_valid && out_ready) begin
                output_bytes.push_back(out_data);
            end
            @(posedge clk);
            #1;
        end
    endtask
    
    // Send match and collect all output bytes
    task automatic send_match(logic [CAM_ADDR_BITS-1:0] addr, logic [MATCH_LEN_BITS-1:0] len);
        output_bytes.delete();
        
        // Wait for ready
        while (!in_ready) @(posedge clk);
        
        // Send command
        @(posedge clk);
        in_valid <= 1;
        is_match <= 1;
        match_addr <= addr;
        match_len <= len;
        
        // Wait for acceptance
        @(posedge clk);
        in_valid <= 0;
        #1;  // Let DUT state update before checking in_ready
        
        // Collect output until idle again
        while (!in_ready) begin
            if (out_valid && out_ready) begin
                output_bytes.push_back(out_data);
            end
            @(posedge clk);
            #1;
        end
    endtask
    
    task automatic print_output();
        $write("  Output (%0d bytes): ", output_bytes.size());
        foreach (output_bytes[i]) $write("0x%02X ", output_bytes[i]);
        $write("\n");
    endtask
    
    task automatic check_output(logic [CHAR_BITS-1:0] expected [$], string msg);
        if (output_bytes.size() != expected.size()) begin
            $display("FAIL: %s - size mismatch (got %0d, expected %0d)",
                     msg, output_bytes.size(), expected.size());
            errors++;
            return;
        end
        foreach (expected[i]) begin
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
        $display("=== Encoder Testbench ===");
        $display("Parameters: CAM_ADDR_BITS=%0d, LENGTH_FIELD_BITS=%0d, MAX_LENGTH_FIELD=%0d",
                 CAM_ADDR_BITS, LENGTH_FIELD_BITS, MAX_LENGTH_FIELD);
        $display("ESCAPE=0x%02X, CONFIRM=%b", ESCAPE_CHAR, CONFIRM_BIT);
        
        do_reset();
        
        // ====================================================================
        // Test 1: Simple literal (non-escape)
        // ====================================================================
        $display("\nTest 1: Literal 'A' (0x41)");
        send_literal(8'h41);
        print_output();
        check_output('{8'h41}, "single literal");
        
        // ====================================================================
        // Test 2: Escape literal (doubled)
        // ====================================================================
        $display("\nTest 2: Literal 'g' (0x67) - escape char");
        send_literal(8'h67);
        print_output();
        check_output('{8'h67, 8'h67}, "escape doubled");
        
        // ====================================================================
        // Test 3: Match addr=0, len=4
        // Header: [0x67][0x80][0x00]
        // ====================================================================
        $display("\nTest 3: Match addr=0, len=4");
        send_match(0, 4);
        print_output();
        check_output('{8'h67, 8'h80, 8'h00}, "match addr=0 len=4");
        
        // ====================================================================
        // Test 4: Match addr=0, len=10
        // len_field = 10-4 = 6
        // Header: [0x67][0x80][0x06]
        // ====================================================================
        $display("\nTest 4: Match addr=0, len=10");
        send_match(0, 10);
        print_output();
        check_output('{8'h67, 8'h80, 8'h06}, "match addr=0 len=10");
        
        // ====================================================================
        // Test 5: Match addr=500, len=4
        // addr=500 = 0b0111110100 (10 bits)
        // Byte1 = [confirm=1][addr9:3=0111110] = 0b1_0111110 = 0xBE
        // Byte2 = [addr2:0=100][len=00000] = 0b100_00000 = 0x80
        // ====================================================================
        $display("\nTest 5: Match addr=500, len=4");
        send_match(500, 4);
        print_output();
        check_output('{8'h67, 8'hBE, 8'h80}, "match addr=500 len=4");
        
        // ====================================================================
        // Test 6: Match with length field = 30
        // len=34: base_len = 30, len_field = 30, no continuation
        // ====================================================================
        $display("\nTest 6: Match addr=0, len=34 (no continuation)");
        send_match(0, 34);
        print_output();
        check_output('{8'h67, 8'h80, 8'h1E}, "match len=34 no cont");  // 30 = 0x1E
        
        // ====================================================================
        // Test 7: Match needing continuation
        // len=40: base_len = 36 > 31, so len_field = 31
        // remaining = 40 - (4 + 31) = 5
        // Header: [0x67][0x80][0x1F] + cont [0x05]
        // ====================================================================
        $display("\nTest 7: Match addr=0, len=40 (with continuation)");
        send_match(0, 40);
        print_output();
        check_output('{8'h67, 8'h80, 8'h1F, 8'h05}, "match len=40 with cont");
        
        // ====================================================================
        // Test 8: Very long match (multiple continuation bytes)
        // len = 300
        // remaining after header = 300 - 35 = 265
        // 265 > 255: emit 0xFF, remaining = 10
        // 10 <= 255: emit 0x0A
        // ====================================================================
        $display("\nTest 8: Match addr=0, len=300 (multiple continuations)");
        send_match(0, 300);
        print_output();
        check_output('{8'h67, 8'h80, 8'h1F, 8'hFF, 8'h0A}, "match len=300");
        
        // ====================================================================
        // Test 9: Multiple commands in sequence
        // ====================================================================
        $display("\nTest 9: Sequence - literal A, literal g, match");
        send_literal(8'h41);
        check(output_bytes.size() == 1 && output_bytes[0] == 8'h41, "seq literal A");
        
        send_literal(8'h67);
        check(output_bytes.size() == 2 && output_bytes[0] == 8'h67, "seq literal g doubled");
        
        send_match(100, 5);
        check(output_bytes.size() == 3 && output_bytes[0] == 8'h67, "seq match");
        $display("PASS: sequence test");
        
        // ====================================================================
        // Results
        // ====================================================================
        $display("\n=== Results ===");
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("FAILED: %0d errors", errors);
        $finish;
    end
    
    initial begin #100000; $display("TIMEOUT"); $finish; end
endmodule
