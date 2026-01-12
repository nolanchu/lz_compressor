// ============================================================================
// lz_file_tb.sv - File-based testbench for end-to-end validation
//
// Reads raw input from INPUT_FILE, compresses, writes to OUTPUT_FILE
// Use with Python validation script for round-trip testing
//
// Usage: ./simv +INPUT_FILE=input.bin +OUTPUT_FILE=output.bin
// ============================================================================
module lz_file_tb;
    import lz_pkg::*;
    
    localparam int HIST_SIZE = CAM_SIZE;
    localparam int FIFO_DEPTH = 32;
    localparam int TIMEOUT = 10000000;  // 10M cycles
    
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
        .HIST_SIZE(HIST_SIZE),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (.*);
    
    // File handles and paths
    int fd_in, fd_out;
    string input_file, output_file;
    int input_size;
    int output_size;
    
    // Input data storage
    logic [7:0] input_data [];
    int input_idx;
    
    // Statistics
    int cycle_count;
    
    initial begin
        // Get file paths from plusargs
        if (!$value$plusargs("INPUT_FILE=%s", input_file)) begin
            input_file = "input.bin";
        end
        if (!$value$plusargs("OUTPUT_FILE=%s", output_file)) begin
            output_file = "output.bin";
        end
        
        // Open input file
        fd_in = $fopen(input_file, "rb");
        if (fd_in == 0) begin
            $display("ERROR: Cannot open input file: %s", input_file);
            $finish;
        end
        
        // Get file size by reading through
        input_size = 0;
        while (!$feof(fd_in)) begin
            int c;
            c = $fgetc(fd_in);
            if (c != -1) input_size++;
        end
        $fclose(fd_in);
        
        if (input_size == 0) begin
            $display("ERROR: Input file is empty");
            $finish;
        end
        
        $display("Input file: %s (%0d bytes)", input_file, input_size);
        
        // Read input data into array
        input_data = new[input_size];
        fd_in = $fopen(input_file, "rb");
        for (int i = 0; i < input_size; i++) begin
            input_data[i] = $fgetc(fd_in);
        end
        $fclose(fd_in);
        
        // Open output file
        fd_out = $fopen(output_file, "wb");
        if (fd_out == 0) begin
            $display("ERROR: Cannot open output file: %s", output_file);
            $finish;
        end
        
        // Reset
        rst_n = 0;
        in_valid = 0;
        in_data = 0;
        in_last = 0;
        out_ready = 1;
        input_idx = 0;
        output_size = 0;
        cycle_count = 0;
        
        repeat(5) @(posedge clk);
        rst_n = 1;
        @(posedge clk);
        
        $display("Starting compression...");
        
        // Drive input and collect output
        fork
            // Input driver
            begin
                while (input_idx < input_size) begin
                    @(posedge clk);
                    #1;
                    if (in_ready) begin
                        in_valid <= 1;
                        in_data <= input_data[input_idx];
                        in_last <= (input_idx == input_size - 1);
                        input_idx++;
                        if (input_idx % 1000 == 0) 
                            $display("  Input progress: %0d / %0d bytes", input_idx, input_size);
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
                        $fwrite(fd_out, "%c", out_data);
                        output_size++;
                        if (out_last) begin
                            $display("  Received out_last after %0d output bytes", output_size);
                            break;
                        end
                    end
                    cycle_count++;
                    if (cycle_count > TIMEOUT) begin
                        $display("ERROR: Timeout after %0d cycles", cycle_count);
                        break;
                    end
                end
            end
        join
        
        $fclose(fd_out);
        
        // Report statistics
        $display("");
        $display("=== Compression Complete ===");
        $display("Input:  %0d bytes", input_size);
        $display("Output: %0d bytes", output_size);
        if (input_size > 0) begin
            real ratio;
            ratio = real'(output_size) / real'(input_size);
            $display("Ratio:  %.3f", ratio);
        end
        $display("Cycles: %0d", cycle_count);
        $display("Output file: %s", output_file);
        
        $finish;
    end
    
    // Watchdog
    initial begin
        #(TIMEOUT * 10);
        $display("ERROR: Global timeout");
        $finish;
    end
endmodule
