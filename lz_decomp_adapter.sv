// ============================================================================
// lz_decomp_adapter.sv - Adapter between SV compressor and Chisel decompressor
//
// The SV compressor outputs one byte at a time with simple valid/ready.
// The Chisel decompressor expects:
//   - io_in_valid: number of valid input elements (0 to CHARS_IN)
//   - io_in_ready: number of elements it can accept (0 to CHARS_IN)
//   - io_in_bits_N: the actual data bytes (N = 0 to CHARS_IN-1)
//   - io_in_finished: asserted when input stream is complete
//
// This adapter buffers bytes from the compressor and presents them to the
// decompressor in the expected multi-byte format.
//
// IMPORTANT: The Chisel decompressor samples inputs on clock edge. The adapter
// must present stable values BEFORE the clock edge for them to be captured.
// ============================================================================
module lz_decomp_adapter
    import lz_pkg::*;
#(
    parameter int DECOMP_CHARS_IN = 8   // Must match decompressorCharsIn
)(
    input  logic                 clk,
    input  logic                 rst_n,

    // From SV compressor (single byte interface)
    input  logic                 comp_out_valid,
    output logic                 comp_out_ready,
    input  logic [CHAR_BITS-1:0] comp_out_data,
    input  logic                 comp_out_last,

    // To Chisel decompressor (multi-byte interface)
    output logic [$clog2(DECOMP_CHARS_IN+1)-1:0] decomp_in_valid,
    input  logic [$clog2(DECOMP_CHARS_IN+1)-1:0] decomp_in_ready,
    output logic [CHAR_BITS-1:0] decomp_in_bits [0:DECOMP_CHARS_IN-1],
    output logic                 decomp_in_finished
);

    localparam int COUNT_W = $clog2(DECOMP_CHARS_IN+1);

    // ========================================================================
    // Internal buffer - use two separate arrays to avoid shift conflicts
    // ========================================================================
    logic [CHAR_BITS-1:0] buffer [0:DECOMP_CHARS_IN-1];
    logic [COUNT_W-1:0]   buffer_count;
    logic                 seen_last;

    // ========================================================================
    // Combinational: compute how many bytes are consumed this cycle
    // ========================================================================
    logic [COUNT_W-1:0] bytes_consumed;
    assign bytes_consumed = (decomp_in_ready < buffer_count) ? decomp_in_ready : buffer_count;

    // ========================================================================
    // Combinational: compute if we can accept a new byte
    // After consumption, we have (buffer_count - bytes_consumed) bytes remaining.
    // We can accept if remaining < DECOMP_CHARS_IN.
    // ========================================================================
    logic [COUNT_W-1:0] remaining_after_consume;
    assign remaining_after_consume = buffer_count - bytes_consumed;

    logic can_accept_new;
    assign can_accept_new = (remaining_after_consume < DECOMP_CHARS_IN[COUNT_W-1:0]) && !seen_last;

    assign comp_out_ready = can_accept_new;

    // ========================================================================
    // Compute next buffer state combinationally
    // ========================================================================
    logic [CHAR_BITS-1:0] next_buffer [0:DECOMP_CHARS_IN-1];
    logic [COUNT_W-1:0]   next_buffer_count;
    logic                 next_seen_last;

    always_comb begin
        int bc;
        int nc;

        bc = int'(bytes_consumed);

        // Start by shifting: move buffer[bc..] to buffer[0..]
        for (int i = 0; i < DECOMP_CHARS_IN; i++) begin
            if ((i + bc) < DECOMP_CHARS_IN) begin
                next_buffer[i] = buffer[i + bc];
            end else begin
                next_buffer[i] = '0;
            end
        end

        // New count after shift
        nc = int'(buffer_count) - bc;

        // If we can accept and there's a new byte, add it
        if (comp_out_valid && can_accept_new) begin
            next_buffer[nc] = comp_out_data;
            nc = nc + 1;
        end

        next_buffer_count = COUNT_W'(nc);

        // Update seen_last
        if (seen_last) begin
            next_seen_last = 1'b1;
        end else if (comp_out_valid && can_accept_new && comp_out_last) begin
            next_seen_last = 1'b1;
        end else begin
            next_seen_last = 1'b0;
        end
    end

    // ========================================================================
    // Register the buffer state
    // ========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            buffer_count <= '0;
            seen_last    <= 1'b0;
            for (int i = 0; i < DECOMP_CHARS_IN; i++) begin
                buffer[i] <= '0;
            end
        end else begin
            buffer_count <= next_buffer_count;
            seen_last    <= next_seen_last;
            for (int i = 0; i < DECOMP_CHARS_IN; i++) begin
                buffer[i] <= next_buffer[i];
            end
        end
    end

    // ========================================================================
    // Output to decompressor - directly from registered buffer
    // ========================================================================
    assign decomp_in_valid = buffer_count;

    // Finished when we've seen the last byte AND buffer is empty
    // Important: only assert finished when buffer_count is 0, meaning all
    // data has been consumed by the decompressor
    assign decomp_in_finished = seen_last && (buffer_count == '0);

    // Connect buffer to output bits
    always_comb begin
        for (int i = 0; i < DECOMP_CHARS_IN; i++) begin
            decomp_in_bits[i] = buffer[i];
        end
    end

endmodule
