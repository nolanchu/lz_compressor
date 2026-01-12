// ============================================================================
// lz_fifo.sv - Simple synchronous FIFO
//
// Interface (producer side):
//   - wr_valid: write request
//   - wr_data:  data to write
//   - wr_ready: FIFO can accept data (not full, or a read frees space)
//
// Interface (consumer side):
//   - rd_valid: FIFO has data available (not empty)
//   - rd_data:  data at head of FIFO
//   - rd_ready: consumer accepts data
//
// Behavior:
//   - Write occurs when wr_valid && wr_ready
//   - Read occurs when rd_valid && rd_ready
//   - Simultaneous read/write supported (including when full)
// ============================================================================
module lz_fifo #(
    parameter int DEPTH = 16,
    parameter int WIDTH = 8
)(
    input  logic             clk,
    input  logic             rst_n,
    // Write port
    input  logic             wr_valid,
    input  logic [WIDTH-1:0] wr_data,
    output logic             wr_ready,
    // Read port
    output logic             rd_valid,
    output logic [WIDTH-1:0] rd_data,
    input  logic             rd_ready,
    // Status
    output logic [$clog2(DEPTH+1)-1:0] count
);
    localparam int PTR_BITS = $clog2(DEPTH);
    
    logic [WIDTH-1:0] buffer [DEPTH];
    logic [PTR_BITS-1:0] wr_ptr, rd_ptr;
    logic [$clog2(DEPTH+1)-1:0] cnt;
    
    wire do_read;
    wire do_write;
    
    assign rd_valid = (cnt > 0);
    assign do_read  = rd_valid && rd_ready;
    
    // Allow write if not full OR if a read is happening this cycle (frees space)
    assign wr_ready = (cnt < DEPTH) || do_read;
    assign do_write = wr_valid && wr_ready;
    
    // Avoid X on rd_data when empty
    assign rd_data  = rd_valid ? buffer[rd_ptr] : '0;
    
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
            rd_ptr <= '0;
            cnt    <= '0;
        end else begin
            if (do_write) begin
                buffer[wr_ptr] <= wr_data;
                wr_ptr <= (wr_ptr == DEPTH-1) ? '0 : (wr_ptr + 1);
            end
            if (do_read) begin
                rd_ptr <= (rd_ptr == DEPTH-1) ? '0 : (rd_ptr + 1);
            end
            // Update count
            case ({do_write, do_read})
                2'b10: cnt <= cnt + 1;
                2'b01: cnt <= cnt - 1;
                default: ; // no change (including simultaneous r/w)
            endcase
        end
    end
    
    assign count = cnt;
endmodule
