// ============================================================================
// lz_history.sv - Circular history buffer with parallel read
//
// Interface:
//   - wr_valid: write enable (write wr_data to buffer)
//   - wr_data:  byte to write
//   - rd_data:  parallel output of all valid history bytes
//               rd_data[0] = oldest byte, rd_data[valid_count-1] = newest
//   - valid_count: number of valid bytes in buffer (0 to DEPTH)
//
// Behavior:
//   - On reset: buffer empty, valid_count = 0
//   - On wr_valid: write byte, increment valid_count (up to DEPTH)
//   - Circular: when full, oldest byte is overwritten
// ============================================================================
module lz_history #(
    parameter int DEPTH = 8,
    parameter int WIDTH = 8
)(
    input  logic                       clk,
    input  logic                       rst_n,
    input  logic                       wr_valid,
    input  logic [WIDTH-1:0]           wr_data,
    output logic [WIDTH-1:0]           rd_data [DEPTH],
    output logic [$clog2(DEPTH+1)-1:0] valid_count
);
    // Storage
    logic [WIDTH-1:0] buffer [DEPTH];
    logic [$clog2(DEPTH)-1:0]   wr_ptr;
    logic [$clog2(DEPTH+1)-1:0] count;
    
    // ------------------------------------------------------------------------
    // Write logic
    // ------------------------------------------------------------------------
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= '0;
            count  <= '0;
        end else if (wr_valid) begin
            buffer[wr_ptr] <= wr_data;
            wr_ptr <= (wr_ptr == DEPTH-1) ? '0 : (wr_ptr + 1);
            if (count < DEPTH)
                count <= count + 1;
        end
    end
    
    assign valid_count = count;
    
    // ------------------------------------------------------------------------
    // Parallel read: remap physical to logical ordering
    // Logical[0] = oldest, Logical[count-1] = newest
    //
    // VCS workaround: avoid "for (int i=...)" + inner "int base/phys" decls,
    // which can trigger "Illegal reference to automatic variable" in some builds.
    // ------------------------------------------------------------------------
    integer i;
    integer base;
    integer phys;
    
    always_comb begin
        // Default outputs
        for (i = 0; i < DEPTH; i = i + 1)
            rd_data[i] = '0;
        
        // Compute base once:
        // - if full, oldest is at wr_ptr (next write position)
        // - if not full, oldest is at 0
        base = (count == DEPTH) ? int'(wr_ptr) : 0;
        
        // Fill valid entries in logical order
        for (i = 0; i < DEPTH; i = i + 1) begin
            if (i < int'(count)) begin
                // phys = (base + i) % DEPTH, but avoid '%' for tool friendliness
                phys = base + i;
                if (phys >= DEPTH)
                    phys = phys - DEPTH;  // safe since base+i < 2*DEPTH
                rd_data[i] = buffer[phys];
            end
        end
    end
endmodule
