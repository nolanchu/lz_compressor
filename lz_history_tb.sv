// ============================================================================
// lz_history_tb.sv - Thorough testbench for history buffer
// ============================================================================
module lz_history_tb;
    parameter int DEPTH = 8;
    parameter int WIDTH = 8;
    
    logic clk = 0;
    logic rst_n;
    logic wr_valid;
    logic [WIDTH-1:0] wr_data;
    logic [WIDTH-1:0] rd_data [DEPTH];
    logic [$clog2(DEPTH+1)-1:0] valid_count;
    
    always #5 clk = ~clk;
    
    lz_history #(.DEPTH(DEPTH), .WIDTH(WIDTH)) dut (.*);
    
    int errors = 0;
    
    // Helper: write one byte (with settling delay for NBA)
    task automatic write(logic [WIDTH-1:0] data);
        @(posedge clk);
        wr_valid <= 1;
        wr_data <= data;
        @(posedge clk);  // Write happens on this edge
        wr_valid <= 0;
        #1;  // Let NBA assignments settle before returning
    endtask
    
    // Helper: check rd_data[idx] == expected
    task automatic check(int idx, logic [WIDTH-1:0] expected, string msg);
        if (rd_data[idx] !== expected) begin
            $display("FAIL: %s - rd_data[%0d]=0x%02X, expected 0x%02X", 
                     msg, idx, rd_data[idx], expected);
            errors++;
        end
    endtask
    
    // Helper: check valid_count
    task automatic check_count(int expected, string msg);
        if (valid_count !== expected) begin
            $display("FAIL: %s - valid_count=%0d, expected %0d", msg, valid_count, expected);
            errors++;
        end
    endtask
    
    // Helper: print buffer state
    task automatic print_state();
        $write("  valid_count=%0d, rd_data=[", valid_count);
        for (int i = 0; i < DEPTH; i++) begin
            if (i < valid_count) $write("%c", rd_data[i]);
            else $write("-");
        end
        $display("]");
    endtask
    
    initial begin
        $display("=== History Buffer Testbench ===");
        $display("DEPTH=%0d, WIDTH=%0d", DEPTH, WIDTH);
        
        // Reset
        rst_n = 0;
        wr_valid = 0;
        wr_data = 0;
        repeat(3) @(posedge clk);
        rst_n = 1;
        @(posedge clk);
        #1;  // Let NBA settle
        
        // --------------------------------------------------------------------
        // Test 1: Empty after reset
        // --------------------------------------------------------------------
        $display("\nTest 1: Empty after reset");
        check_count(0, "after reset");
        
        // --------------------------------------------------------------------
        // Test 2: Write single byte
        // --------------------------------------------------------------------
        $display("\nTest 2: Write single byte 'A'");
        write(8'h41);
        print_state();
        check_count(1, "after 1 write");
        check(0, 8'h41, "first byte");
        
        // --------------------------------------------------------------------
        // Test 3: Write sequence, verify ordering
        // --------------------------------------------------------------------
        $display("\nTest 3: Write B, C, D - verify oldest=A, newest=D");
        write(8'h42);  // B
        write(8'h43);  // C
        write(8'h44);  // D
        print_state();
        check_count(4, "after 4 writes");
        check(0, 8'h41, "oldest=A");
        check(1, 8'h42, "B");
        check(2, 8'h43, "C");
        check(3, 8'h44, "newest=D");
        
        // --------------------------------------------------------------------
        // Test 4: Fill buffer completely
        // --------------------------------------------------------------------
        $display("\nTest 4: Fill buffer (write E,F,G,H)");
        write(8'h45);  // E
        write(8'h46);  // F
        write(8'h47);  // G
        write(8'h48);  // H
        print_state();
        check_count(DEPTH, "buffer full");
        check(0, 8'h41, "oldest=A");
        check(7, 8'h48, "newest=H");
        
        // --------------------------------------------------------------------
        // Test 5: Wrap around - oldest bytes evicted
        // --------------------------------------------------------------------
        $display("\nTest 5: Wrap around (write I,J) - A,B evicted");
        write(8'h49);  // I
        write(8'h4A);  // J
        print_state();
        check_count(DEPTH, "still full");
        check(0, 8'h43, "oldest now=C");  // A,B evicted
        check(7, 8'h4A, "newest=J");
        
        // Verify full sequence: C D E F G H I J
        check(0, 8'h43, "C");
        check(1, 8'h44, "D");
        check(2, 8'h45, "E");
        check(3, 8'h46, "F");
        check(4, 8'h47, "G");
        check(5, 8'h48, "H");
        check(6, 8'h49, "I");
        check(7, 8'h4A, "J");
        
        // --------------------------------------------------------------------
        // Test 6: Multiple wrap cycles
        // --------------------------------------------------------------------
        $display("\nTest 6: Multiple wrap cycles (write K through R)");
        for (int i = 0; i < 8; i++) write(8'h4B + i);  // K L M N O P Q R
        print_state();
        check(0, 8'h4B, "oldest=K");
        check(7, 8'h52, "newest=R");
        
        // --------------------------------------------------------------------
        // Test 7: Reset clears everything
        // --------------------------------------------------------------------
        $display("\nTest 7: Reset clears buffer");
        @(posedge clk); rst_n <= 0;
        @(posedge clk); rst_n <= 1;
        @(posedge clk);
        #1;  // Let NBA settle
        check_count(0, "after reset");
        
        // --------------------------------------------------------------------
        // Test 8: Write after reset works
        // --------------------------------------------------------------------
        $display("\nTest 8: Write after reset");
        write(8'h58);  // X
        write(8'h59);  // Y
        write(8'h5A);  // Z
        print_state();
        check_count(3, "3 bytes");
        check(0, 8'h58, "X");
        check(1, 8'h59, "Y");
        check(2, 8'h5A, "Z");
        
        // --------------------------------------------------------------------
        // Results
        // --------------------------------------------------------------------
        $display("\n=== Results ===");
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("FAILED: %0d errors", errors);
        $finish;
    end
    
    initial begin #10000; $display("TIMEOUT"); $finish; end
endmodule
