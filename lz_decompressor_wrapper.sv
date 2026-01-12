// ============================================================================
// lz_decompressor_wrapper.sv - Wrapper for Chisel-generated LZDecompressor
//
// This wrapper provides a cleaner interface to the Chisel-generated Verilog.
// The Chisel module uses flattened signal names (io_in_bits_0, etc.) and
// this wrapper groups them into arrays for easier instantiation.
//
// The Chisel-generated module is named "LZDecompressor" and uses:
//   - clock, reset (active-high reset from Chisel)
//   - io_in_valid, io_in_ready: multi-element valid/ready (count of elements)
//   - io_in_bits_N: individual input bytes
//   - io_in_finished: end of input stream
//   - io_out_valid, io_out_ready: multi-element valid/ready
//   - io_out_bits_N: individual output bytes
//   - io_out_finished: end of output stream
// ============================================================================
module lz_decompressor_wrapper
    import lz_pkg::*;
#(
    parameter int CHARS_IN = 8,    // decompressorCharsIn
    parameter int CHARS_OUT = 8    // decompressorCharsOut
)(
    input  logic                 clk,
    input  logic                 rst_n,

    // Input interface (from adapter)
    input  logic [$clog2(CHARS_IN+1)-1:0]  in_valid,
    output logic [$clog2(CHARS_IN+1)-1:0]  in_ready,
    input  logic [CHAR_BITS-1:0]           in_bits [CHARS_IN],
    input  logic                           in_finished,

    // Output interface (to collector)
    output logic [$clog2(CHARS_OUT+1)-1:0] out_valid,
    input  logic [$clog2(CHARS_OUT+1)-1:0] out_ready,
    output logic [CHAR_BITS-1:0]           out_bits [CHARS_OUT],
    output logic                           out_finished
);
    // Convert active-low reset to active-high for Chisel
    wire reset = ~rst_n;

    // Internal wires for flattened interface
    wire [CHAR_BITS-1:0] io_in_bits_0, io_in_bits_1, io_in_bits_2, io_in_bits_3;
    wire [CHAR_BITS-1:0] io_in_bits_4, io_in_bits_5, io_in_bits_6, io_in_bits_7;
    wire [CHAR_BITS-1:0] io_out_bits_0, io_out_bits_1, io_out_bits_2, io_out_bits_3;
    wire [CHAR_BITS-1:0] io_out_bits_4, io_out_bits_5, io_out_bits_6, io_out_bits_7;

    // Map array inputs to individual signals
    assign io_in_bits_0 = in_bits[0];
    assign io_in_bits_1 = in_bits[1];
    assign io_in_bits_2 = in_bits[2];
    assign io_in_bits_3 = in_bits[3];
    assign io_in_bits_4 = in_bits[4];
    assign io_in_bits_5 = in_bits[5];
    assign io_in_bits_6 = in_bits[6];
    assign io_in_bits_7 = in_bits[7];

    // Map individual output signals to array
    assign out_bits[0] = io_out_bits_0;
    assign out_bits[1] = io_out_bits_1;
    assign out_bits[2] = io_out_bits_2;
    assign out_bits[3] = io_out_bits_3;
    assign out_bits[4] = io_out_bits_4;
    assign out_bits[5] = io_out_bits_5;
    assign out_bits[6] = io_out_bits_6;
    assign out_bits[7] = io_out_bits_7;

    // Instantiate the Chisel-generated decompressor
    LZDecompressor u_decomp (
        .clock          (clk),
        .reset          (reset),

        .io_in_valid    (in_valid),
        .io_in_ready    (in_ready),
        .io_in_bits_0   (io_in_bits_0),
        .io_in_bits_1   (io_in_bits_1),
        .io_in_bits_2   (io_in_bits_2),
        .io_in_bits_3   (io_in_bits_3),
        .io_in_bits_4   (io_in_bits_4),
        .io_in_bits_5   (io_in_bits_5),
        .io_in_bits_6   (io_in_bits_6),
        .io_in_bits_7   (io_in_bits_7),
        .io_in_finished (in_finished),

        .io_out_valid   (out_valid),
        .io_out_ready   (out_ready),
        .io_out_bits_0  (io_out_bits_0),
        .io_out_bits_1  (io_out_bits_1),
        .io_out_bits_2  (io_out_bits_2),
        .io_out_bits_3  (io_out_bits_3),
        .io_out_bits_4  (io_out_bits_4),
        .io_out_bits_5  (io_out_bits_5),
        .io_out_bits_6  (io_out_bits_6),
        .io_out_bits_7  (io_out_bits_7),
        .io_out_finished(out_finished)
    );

endmodule
