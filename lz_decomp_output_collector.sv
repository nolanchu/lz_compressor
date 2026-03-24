// ============================================================================
// lz_decomp_output_collector.sv - Collects output from Chisel decompressor
//
// The Chisel decompressor outputs:
//   - io_out_valid: number of valid output bytes (0 to CHARS_OUT)
//   - io_out_ready: number of bytes receiver can accept (0 to CHARS_OUT)
//   - io_out_bits_N: the actual decompressed bytes
//   - io_out_finished: asserted when decompression is complete
//
// This module collects the output and provides a simple single-byte interface
// for the testbench to read.
// ============================================================================
module lz_decomp_output_collector
    import lz_pkg::*;
#(
    parameter int DECOMP_CHARS_OUT = 4,   // Must match decompressorCharsOut
    parameter int MAX_OUTPUT_BYTES = 4096000
)(
    input  logic                 clk,
    input  logic                 rst_n,

    // From Chisel decompressor (multi-byte interface)
    input  logic [$clog2(DECOMP_CHARS_OUT+1)-1:0] decomp_out_valid,
    output logic [$clog2(DECOMP_CHARS_OUT+1)-1:0] decomp_out_ready,
    input  logic [CHAR_BITS-1:0] decomp_out_bits [0:DECOMP_CHARS_OUT-1],
    input  logic                 decomp_out_finished,

    // Status outputs
    output logic                 done,
    output logic [$clog2(MAX_OUTPUT_BYTES+1)-1:0] output_byte_count,

    // Memory interface to read collected bytes
    input  logic [$clog2(MAX_OUTPUT_BYTES)-1:0] read_addr,
    output logic [CHAR_BITS-1:0] read_data
);

    localparam int OUT_CNT_W = $clog2(DECOMP_CHARS_OUT+1);
    localparam int WP_W      = $clog2(MAX_OUTPUT_BYTES+1);

    // ========================================================================
    // Output storage
    // ========================================================================
    logic [CHAR_BITS-1:0] output_mem [0:MAX_OUTPUT_BYTES-1];
    logic [WP_W-1:0]      write_ptr;

    // Always ready to accept all available bytes (up to remaining capacity)
    logic [OUT_CNT_W-1:0] can_accept;

    always_comb begin
        int unsigned remaining_i;
        int unsigned can_accept_i;

        // remaining space in bytes
        if (int'(write_ptr) >= MAX_OUTPUT_BYTES) begin
            remaining_i = 0;
        end else begin
            remaining_i = MAX_OUTPUT_BYTES - int'(write_ptr);
        end

        // can accept up to DECOMP_CHARS_OUT, but no more than remaining_i
        if (remaining_i > DECOMP_CHARS_OUT) begin
            can_accept_i = DECOMP_CHARS_OUT;
        end else begin
            can_accept_i = remaining_i;
        end

        can_accept = OUT_CNT_W'(can_accept_i);
    end

    assign decomp_out_ready = can_accept;

    // ========================================================================
    // Collect output bytes
    // ========================================================================
    wire [OUT_CNT_W-1:0] bytes_to_store =
        (decomp_out_valid < decomp_out_ready) ? decomp_out_valid : decomp_out_ready;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            write_ptr <= '0;
            done      <= 1'b0;
        end else begin
            // Store incoming bytes
            for (int i = 0; i < DECOMP_CHARS_OUT; i++) begin
                if (i < int'(bytes_to_store)) begin
                    output_mem[int'(write_ptr) + i] <= decomp_out_bits[i];
                end
            end

            write_ptr <= write_ptr + WP_W'(bytes_to_store);

            // Track completion
            if (decomp_out_finished) begin
                done <= 1'b1;
            end
        end
    end

    assign output_byte_count = write_ptr;

    // Read interface
    assign read_data = output_mem[read_addr];

endmodule
