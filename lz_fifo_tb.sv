// ============================================================================
// lz_fifo_tb.sv - Thorough testbench for FIFO
// ============================================================================
module lz_fifo_tb;
    parameter int DEPTH = 4;  // Small for easy testing
    parameter int WIDTH = 8;

    logic clk = 0;
    logic rst_n;
    logic wr_valid, wr_ready;
    logic [WIDTH-1:0] wr_data;
    logic rd_valid, rd_ready;
    logic [WIDTH-1:0] rd_data;
    logic [$clog2(DEPTH+1)-1:0] count;

    always #5 clk = ~clk;

    lz_fifo #(.DEPTH(DEPTH), .WIDTH(WIDTH)) dut (.*);

    int errors = 0;
    int old_count;  // Declared at module scope to avoid VCS issues

    task automatic check(logic cond, string msg);
        if (!cond) begin
            $display("FAIL: %s", msg);
            errors++;
        end
    endtask

    initial begin
        $display("=== FIFO Testbench (DEPTH=%0d) ===", DEPTH);

        // Reset
        rst_n    = 0;
        wr_valid = 0;
        rd_ready = 0;
        wr_data  = 0;
        repeat(3) @(posedge clk);
        rst_n = 1;
        @(posedge clk);
        #1;  // Let reset settle

        // --------------------------------------------------------------------
        // Test 1: Empty after reset
        // --------------------------------------------------------------------
        $display("\nTest 1: Empty after reset");
        check(count == 0, "count should be 0");
        check(rd_valid == 0, "rd_valid should be 0 (empty)");
        check(wr_ready == 1, "wr_ready should be 1 (not full)");

        // --------------------------------------------------------------------
        // Test 2: Write single item
        // --------------------------------------------------------------------
        $display("\nTest 2: Write single item");
        @(posedge clk);
        wr_valid <= 1; wr_data <= 8'hAA;
        @(posedge clk);
        wr_valid <= 0;
        @(posedge clk);
        #1;  // Let settle
        check(count == 1, "count should be 1");
        check(rd_valid == 1, "rd_valid should be 1");
        check(rd_data == 8'hAA, "rd_data should be 0xAA");

        // --------------------------------------------------------------------
        // Test 3: Read single item
        // --------------------------------------------------------------------
        $display("\nTest 3: Read single item");
        @(posedge clk);
        rd_ready <= 1;
        @(posedge clk);
        rd_ready <= 0;
        @(posedge clk);
        #1;
        check(count == 0, "count should be 0");
        check(rd_valid == 0, "rd_valid should be 0");

        // --------------------------------------------------------------------
        // Test 4: Fill completely
        // --------------------------------------------------------------------
        $display("\nTest 4: Fill FIFO completely");
        for (int i = 0; i < DEPTH; i++) begin
            @(posedge clk);
            wr_valid <= 1; wr_data <= 8'h10 + i;
        end
        @(posedge clk);
        wr_valid <= 0;
        @(posedge clk);
        #1;
        check(count == DEPTH, $sformatf("count should be %0d", DEPTH));
        check(wr_ready == 0, "wr_ready should be 0 (full)");
        check(rd_valid == 1, "rd_valid should be 1");
        $display("  FIFO full, count=%0d, rd_data=0x%02X", count, rd_data);

        // --------------------------------------------------------------------
        // Test 5: Read all items in order (FIFO property)
        // --------------------------------------------------------------------
        $display("\nTest 5: Read all items - verify FIFO ordering");
        for (int i = 0; i < DEPTH; i++) begin
            #1;  // Let any pending NBAs settle before checking
            check(rd_data == 8'h10 + i, $sformatf("item %0d should be 0x%02X", i, 8'h10+i));
            $display("  Read: 0x%02X (expected 0x%02X)", rd_data, 8'h10+i);
            @(posedge clk);
            rd_ready <= 1;
            @(posedge clk);
            rd_ready <= 0;
        end
        #1;
        check(count == 0, "should be empty");
        check(rd_valid == 0, "rd_valid should be 0");

        // --------------------------------------------------------------------
        // Test 6: Simultaneous read/write
        // --------------------------------------------------------------------
        $display("\nTest 6: Simultaneous read/write");
        // First write some data
        @(posedge clk);
        wr_valid <= 1; wr_data <= 8'hCC;
        @(posedge clk);
        wr_data <= 8'hDD;
        @(posedge clk);
        wr_valid <= 0;
        @(posedge clk);
        #1;
        check(count == 2, "should have 2 items");

        // Now do simultaneous read and write
        @(posedge clk);
        wr_valid <= 1; wr_data <= 8'hEE;
        rd_ready <= 1;
        @(posedge clk);
        wr_valid <= 0; rd_ready <= 0;
        @(posedge clk);
        #1;
        check(count == 2, "count should still be 2 after simultaneous r/w");
        check(rd_data == 8'hDD, "head should now be 0xDD");

        // --------------------------------------------------------------------
        // Test 7: Write when full should be ignored (but allowed with read)
        // --------------------------------------------------------------------
        $display("\nTest 7: Write when full is ignored");
        // First, drain the FIFO
        while (rd_valid) begin
            @(posedge clk);
            rd_ready <= 1;
        end
        @(posedge clk);
        rd_ready <= 0;
        @(posedge clk);
        #1;
        
        // Fill it
        for (int i = 0; i < DEPTH; i++) begin
            @(posedge clk);
            wr_valid <= 1; wr_data <= 8'hFF;
        end
        @(posedge clk);
        wr_valid <= 0;
        @(posedge clk);
        #1;

        old_count = count;

        // Try to write when full (without read)
        @(posedge clk);
        wr_valid <= 1; wr_data <= 8'h00;
        @(posedge clk);
        wr_valid <= 0;
        @(posedge clk);
        #1;
        check(count == old_count, "count should not change when full");

        // --------------------------------------------------------------------
        // Test 8: Reset clears FIFO
        // --------------------------------------------------------------------
        $display("\nTest 8: Reset clears FIFO");
        @(posedge clk); rst_n <= 0;
        @(posedge clk); rst_n <= 1;
        @(posedge clk);
        #1;
        check(count == 0, "count should be 0 after reset");
        check(rd_valid == 0, "should be empty after reset");

        // --------------------------------------------------------------------
        // Results
        // --------------------------------------------------------------------
        $display("\n=== Results ===");
        if (errors == 0) $display("ALL TESTS PASSED");
        else $display("FAILED: %0d errors", errors);
        $finish;
    end

    initial begin
        #50000;
        $display("TIMEOUT");
        $finish;
    end
endmodule
