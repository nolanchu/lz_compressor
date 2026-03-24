// ============================================================================
// lz_e2e_top.sv - Top-level for end-to-end timing analysis
//
// This connects compressor -> adapter -> decompressor for full pipeline
// timing analysis. Use this as TOP_LEVEL_ENTITY to analyze the complete path.
// ============================================================================
module lz_e2e_top
    import lz_pkg::*;
(
    input  logic       clk,
    input  logic       rst_n,

    // Compressor input (from host)
    input  logic       in_valid,
    output logic       in_ready,
    input  logic [7:0] in_data,
    input  logic       in_last,

    // Decompressor output (to host)
    output logic [2:0] out_valid,  // Count of valid bytes (0-4)
    input  logic [2:0] out_ready,
    output logic [7:0] out_data [4],
    output logic       out_finished
);

    // Internal signals: compressor -> adapter
    logic       comp_out_valid;
    logic       comp_out_ready;
    logic [7:0] comp_out_data;
    logic       comp_out_last;

    // Internal signals: adapter -> decompressor
    logic [2:0] adapt_out_valid;
    logic [2:0] adapt_out_ready;
    logic [7:0] adapt_out_bits [4];
    logic       adapt_out_finished;

    // Internal signals: decompressor output
    logic [2:0] decomp_out_valid;
    logic [2:0] decomp_out_ready;
    logic [7:0] decomp_out_bits [4];
    logic       decomp_out_finished;

    // Compressor
    lz_compressor u_compressor (
        .clk       (clk),
        .rst_n     (rst_n),
        .in_valid  (in_valid),
        .in_ready  (in_ready),
        .in_data   (in_data),
        .in_last   (in_last),
        .out_valid (comp_out_valid),
        .out_ready (comp_out_ready),
        .out_data  (comp_out_data),
        .out_last  (comp_out_last)
    );

    // Adapter (byte stream -> multi-byte for decompressor)
    lz_decomp_adapter #(
        .DECOMP_CHARS_IN(4)
    ) u_adapter (
        .clk               (clk),
        .rst_n             (rst_n),
        .comp_out_valid    (comp_out_valid),
        .comp_out_ready    (comp_out_ready),
        .comp_out_data     (comp_out_data),
        .comp_out_last     (comp_out_last),
        .decomp_in_valid   (adapt_out_valid),
        .decomp_in_ready   (adapt_out_ready),
        .decomp_in_bits    (adapt_out_bits),
        .decomp_in_finished(adapt_out_finished)
    );

    // Decompressor wrapper
    lz_decompressor_wrapper #(
        .CHARS_IN  (4),
        .CHARS_OUT (4)
    ) u_decompressor (
        .clk          (clk),
        .rst_n        (rst_n),
        .in_valid     (adapt_out_valid),
        .in_ready     (adapt_out_ready),
        .in_bits      (adapt_out_bits),
        .in_finished  (adapt_out_finished),
        .out_valid    (decomp_out_valid),
        .out_ready    (out_ready),
        .out_bits     (decomp_out_bits),
        .out_finished (decomp_out_finished)
    );

    // Output assignments
    assign out_valid    = decomp_out_valid;
    assign out_data     = decomp_out_bits;
    assign out_finished = decomp_out_finished;

endmodule
