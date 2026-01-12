// ============================================================================
// lz_match_tracker_tb.sv - Testbench for match tracker
// ============================================================================
module lz_match_tracker_tb;
    import lz_pkg::*;
    
    localparam int TEST_HIST_SIZE = 32;
    
    logic clk = 0;
    logic rst_n;
    
    logic in_valid, in_ready;
    logic [CHAR_BITS-1:0] in_data;
    logic in_last;
    
    logic out_valid, out_ready;
    logic out_is_match;
    logic [CHAR_BITS-1:0] out_literal;
    logic [CAM_ADDR_BITS-1:0] out_addr;
    logic [MATCH_LEN_BITS-1:0] out_len;
    logic out_last;
    
    logic hist_wr_valid;
    logic [CHAR_BITS-1:0] hist_wr_data;
    
    always #5 clk = ~clk;
    
    lz_match_tracker #(.HIST_SIZE(TEST_HIST_SIZE)) dut (.*);
    
    int errors = 0;
    
    typedef struct {
        logic is_match;
        logic [CHAR_BITS-1:0] literal;
        logic [CAM_ADDR_BITS-1:0] addr;
        logic [MATCH_LEN_BITS-1:0] len;
        logic last;
    } cmd_t;
    
    cmd_t commands [$];
    
    task automatic check(logic cond, string msg);
        if (!cond) begin $display("FAIL: %s", msg); errors++; end
    endtask
    
    task automatic do_reset();
        commands.delete();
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
    
    // Send stream with timeout protection
    task automatic send_stream(logic [CHAR_BITS-1:0] data [], int timeout = 2000);
        int idx;
        int wait_cycles;
        commands.delete();
        idx = 0;
        wait_cycles = 0;
        
        // Drive input and collect output concurrently
        fork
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
                end
                // Deassert after last byte accepted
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
                        cmd_t cmd;
                        cmd.is_match = out_is_match;
                        cmd.literal = out_literal;
                        cmd.addr = out_addr;
                        cmd.len = out_len;
                        cmd.last = out_last;
                        commands.push_back(cmd);
                        wait_cycles = 0;
                        if (out_last) break;
                    end else begin
                        wait_cycles++;
                        if (wait_cycles > timeout) begin
                            $display("ERROR: Timeout waiting for output");
                            break;
                        end
                    end
                end
            end
        join
        
        repeat(5) @(posedge clk);
    endtask
    
    task automatic print_commands();
        int i;
        $display("  Commands (%0d):", commands.size());
        for (i = 0; i < commands.size(); i++) begin
            if (commands[i].is_match)
                $display("    [%0d] MATCH addr=%0d len=%0d %s", 
                         i, commands[i].addr, commands[i].len, 
                         commands[i].last ? "(LAST)" : "");
            else
                $display("    [%0d] LITERAL 0x%02X '%c' %s", 
                         i, commands[i].literal, 
                         (commands[i].literal >= 32 && commands[i].literal < 127) ? 
                          commands[i].literal : 8'h3F,
                         commands[i].last ? "(LAST)" : "");
        end
    endtask
    
    task automatic verify_commands(cmd_t expected [$], string test_name);
        int i;
        if (commands.size() != expected.size()) begin
            $display("FAIL: %s - command count mismatch (got %0d, expected %0d)",
                     test_name, commands.size(), expected.size());
            errors++;
            return;
        end
        
        for (i = 0; i < expected.size(); i++) begin
            if (commands[i].is_match != expected[i].is_match) begin
                $display("FAIL: %s - cmd[%0d] type mismatch", test_name, i);
                errors++;
                return;
            end
            if (commands[i].is_match) begin
                if (commands[i].addr != expected[i].addr || 
                    commands[i].len != expected[i].len) begin
                    $display("FAIL: %s - cmd[%0d] match mismatch (addr=%0d/%0d, len=%0d/%0d)",
                             test_name, i, commands[i].addr, expected[i].addr,
                             commands[i].len, expected[i].len);
                    errors++;
                    return;
                end
            end else begin
                if (commands[i].literal != expected[i].literal) begin
                    $display("FAIL: %s - cmd[%0d] literal mismatch (0x%02X/0x%02X)",
                             test_name, i, commands[i].literal, expected[i].literal);
                    errors++;
                    return;
                end
            end
        end
        $display("PASS: %s", test_name);
    endtask
    
    function automatic cmd_t lit_cmd(logic [CHAR_BITS-1:0] val);
        cmd_t c;
        c.is_match = 0;
        c.literal = val;
        c.addr = 0;
        c.len = 0;
        c.last = 0;
        return c;
    endfunction
    
    function automatic cmd_t match_cmd(int addr, int len);
        cmd_t c;
        c.is_match = 1;
        c.literal = 0;
        c.addr = addr[CAM_ADDR_BITS-1:0];
        c.len = len[MATCH_LEN_BITS-1:0];
        c.last = 0;
        return c;
    endfunction
    
    initial begin
        $display("=== Match Tracker Testbench ===");
        $display("HIST_SIZE=%0d, MIN_MATCH=%0d", TEST_HIST_SIZE, MIN_MATCH_LEN);
        
        // ====================================================================
        // Test 1: All unique - all literals
        // ====================================================================
        $display("\nTest 1: ABCD - all literals");
        do_reset();
        send_stream('{8'h41, 8'h42, 8'h43, 8'h44});
        print_commands();
        
        begin
            cmd_t exp [$];
            exp.push_back(lit_cmd(8'h41));
            exp.push_back(lit_cmd(8'h42));
            exp.push_back(lit_cmd(8'h43));
            exp.push_back(lit_cmd(8'h44));
            verify_commands(exp, "all literals");
        end
        
        // ====================================================================
        // Test 2: ABCDABCD - 4 literals + match
        // ====================================================================
        $display("\nTest 2: ABCDABCD - 4 literals + match");
        do_reset();
        send_stream('{8'h41, 8'h42, 8'h43, 8'h44, 8'h41, 8'h42, 8'h43, 8'h44});
        print_commands();
        
        begin
            cmd_t exp [$];
            exp.push_back(lit_cmd(8'h41));
            exp.push_back(lit_cmd(8'h42));
            exp.push_back(lit_cmd(8'h43));
            exp.push_back(lit_cmd(8'h44));
            exp.push_back(match_cmd(0, 4));
            verify_commands(exp, "ABCDABCD");
        end
        
        // ====================================================================
        // Test 3: RLE - AAAAAAAA
        // First A is literal, then 7 more As match at addr 0
        // ====================================================================
        $display("\nTest 3: AAAAAAAA - RLE");
        do_reset();
        send_stream('{8'h41, 8'h41, 8'h41, 8'h41, 8'h41, 8'h41, 8'h41, 8'h41});
        print_commands();
        
        begin
            cmd_t exp [$];
            exp.push_back(lit_cmd(8'h41));
            exp.push_back(match_cmd(0, 7));
            verify_commands(exp, "RLE");
        end
        
        // ====================================================================
        // Test 4: Failed speculation - ABCABX
        // AB starts matching ABC but breaks at X (2 < MIN_MATCH=4)
        // ====================================================================
        $display("\nTest 4: ABCABX - failed speculation");
        do_reset();
        send_stream('{8'h41, 8'h42, 8'h43, 8'h41, 8'h42, 8'h58});
        print_commands();
        
        begin
            cmd_t exp [$];
            exp.push_back(lit_cmd(8'h41));  // A
            exp.push_back(lit_cmd(8'h42));  // B
            exp.push_back(lit_cmd(8'h43));  // C
            exp.push_back(lit_cmd(8'h41));  // A (from spec buf)
            exp.push_back(lit_cmd(8'h42));  // B (from spec buf)
            exp.push_back(lit_cmd(8'h58));  // X (from spec buf)
            verify_commands(exp, "failed speculation");
        end
        
        // ====================================================================
        // Test 5: Single byte
        // ====================================================================
        $display("\nTest 5: Single byte A");
        do_reset();
        send_stream('{8'h41});
        print_commands();
        
        begin
            cmd_t exp [$];
            exp.push_back(lit_cmd(8'h41));
            verify_commands(exp, "single byte");
        end
        
        // ====================================================================
        // Test 6: ABCDEFABCDEF - 6-byte match
        // ====================================================================
        $display("\nTest 6: ABCDEFABCDEF - 6-byte match");
        do_reset();
        send_stream('{8'h41, 8'h42, 8'h43, 8'h44, 8'h45, 8'h46,
                      8'h41, 8'h42, 8'h43, 8'h44, 8'h45, 8'h46});
        print_commands();
        
        begin
            cmd_t exp [$];
            int i;
            for (i = 0; i < 6; i++) exp.push_back(lit_cmd(8'h41 + i));
            exp.push_back(match_cmd(0, 6));
            verify_commands(exp, "6-byte match");
        end
        
        // ====================================================================
        // Test 7: ABCDABCDE - match + trailing literal
        // ====================================================================
        $display("\nTest 7: ABCDABCDE - match + trailing literal");
        do_reset();
        send_stream('{8'h41, 8'h42, 8'h43, 8'h44, 8'h41, 8'h42, 8'h43, 8'h44, 8'h45});
        print_commands();
        
        begin
            cmd_t exp [$];
            exp.push_back(lit_cmd(8'h41));
            exp.push_back(lit_cmd(8'h42));
            exp.push_back(lit_cmd(8'h43));
            exp.push_back(lit_cmd(8'h44));
            exp.push_back(match_cmd(0, 4));
            exp.push_back(lit_cmd(8'h45));  // E breaks the match
            verify_commands(exp, "match + trailing");
        end
        
        // ====================================================================
        // Results
        // ====================================================================
        $display("\n=== Results ===");
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("FAILED: %0d errors", errors);
        $finish;
    end
    
    initial begin #500000; $display("TIMEOUT"); $finish; end
endmodule
