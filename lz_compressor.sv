// ============================================================================
// lz_compressor.sv - Top-level LZ compressor
//
// Simple architecture:
//   Input → Match Tracker → Encoder → Output FIFO → Output
//
// Uses simple handshaking throughout. No complex pipelining.
// ============================================================================
module lz_compressor
    import lz_pkg::*;
#(
    parameter int HIST_SIZE = CAM_SIZE,
    parameter int FIFO_DEPTH = 16
)(
    input  logic                 clk,
    input  logic                 rst_n,
    // Input stream
    input  logic                 in_valid,
    output logic                 in_ready,
    input  logic [CHAR_BITS-1:0] in_data,
    input  logic                 in_last,
    // Output stream
    output logic                 out_valid,
    input  logic                 out_ready,
    output logic [CHAR_BITS-1:0] out_data,
    output logic                 out_last
);
    // ========================================================================
    // Match Tracker → Encoder interface
    // ========================================================================
    logic mt_out_valid, mt_out_ready;
    logic mt_out_is_match;
    logic [CHAR_BITS-1:0] mt_out_literal;
    logic [CAM_ADDR_BITS-1:0] mt_out_addr;
    logic [MATCH_LEN_BITS-1:0] mt_out_len;
    logic mt_out_last;
    
    // History write (for debugging visibility)
    logic hist_wr_valid;
    logic [CHAR_BITS-1:0] hist_wr_data;
    
    // ========================================================================
    // Encoder → FIFO interface
    // ========================================================================
    logic enc_out_valid, enc_out_ready;
    logic [CHAR_BITS-1:0] enc_out_data;
    
    // ========================================================================
    // Track last command for output last signal
    // ========================================================================
    logic last_cmd_seen;
    logic last_byte_pending;
    
    // ========================================================================
    // Match Tracker
    // ========================================================================
    lz_match_tracker #(.HIST_SIZE(HIST_SIZE)) u_tracker (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .in_last(in_last),
        .out_valid(mt_out_valid),
        .out_ready(mt_out_ready),
        .out_is_match(mt_out_is_match),
        .out_literal(mt_out_literal),
        .out_addr(mt_out_addr),
        .out_len(mt_out_len),
        .out_last(mt_out_last),
        .hist_wr_valid(hist_wr_valid),
        .hist_wr_data(hist_wr_data)
    );
    
    // ========================================================================
    // Encoder
    // ========================================================================
    lz_encoder u_encoder (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(mt_out_valid),
        .in_ready(mt_out_ready),
        .is_match(mt_out_is_match),
        .literal(mt_out_literal),
        .match_addr(mt_out_addr),
        .match_len(mt_out_len),
        .out_valid(enc_out_valid),
        .out_ready(enc_out_ready),
        .out_data(enc_out_data)
    );
    
    // ========================================================================
    // Track last command
    // When encoder accepts a command with last=1, mark it
    // Then track when that command's bytes are all output
    // ========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            last_cmd_seen <= 1'b0;
        end else begin
            if (mt_out_valid && mt_out_ready && mt_out_last) begin
                last_cmd_seen <= 1'b1;
            end
        end
    end
    
    // ========================================================================
    // Output FIFO with last tracking
    // We need to track which byte is the last one.
    // Simple approach: use a separate FIFO for the last flags
    // ========================================================================
    logic fifo_wr_ready;
    logic fifo_rd_valid;
    logic [CHAR_BITS-1:0] fifo_rd_data;
    logic [$clog2(FIFO_DEPTH+1)-1:0] fifo_count;
    
    // Main data FIFO
    lz_fifo #(.DEPTH(FIFO_DEPTH), .WIDTH(CHAR_BITS)) u_fifo (
        .clk(clk),
        .rst_n(rst_n),
        .wr_valid(enc_out_valid),
        .wr_data(enc_out_data),
        .wr_ready(fifo_wr_ready),
        .rd_valid(fifo_rd_valid),
        .rd_data(fifo_rd_data),
        .rd_ready(out_ready),
        .count(fifo_count)
    );
    
    assign enc_out_ready = fifo_wr_ready;
    
    // Output
    assign out_valid = fifo_rd_valid;
    assign out_data = fifo_rd_data;
    
    // Last signal: assert when we've seen the last command AND 
    // encoder is idle AND FIFO has only 1 byte left
    // This is approximate - a more precise solution would tag each byte
    assign out_last = last_cmd_seen && fifo_rd_valid && (fifo_count == 1) && 
                      !enc_out_valid;

endmodule
