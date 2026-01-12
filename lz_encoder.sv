// ============================================================================
// lz_encoder.sv - Encode literals and matches into byte stream
//
// Clean state machine:
//   - ST_IDLE: accept input, no output
//   - Other states: output bytes, no input accepted
//
// Input command:
//   - is_match=0: emit literal (data = literal byte)
//   - is_match=1: emit match encoding (addr, len fields)
// ============================================================================
module lz_encoder 
    import lz_pkg::*;
(
    input  logic                      clk,
    input  logic                      rst_n,
    // Input command
    input  logic                      in_valid,
    output logic                      in_ready,
    input  logic                      is_match,
    input  logic [CHAR_BITS-1:0]      literal,
    input  logic [CAM_ADDR_BITS-1:0]  match_addr,
    input  logic [MATCH_LEN_BITS-1:0] match_len,
    // Output byte stream
    output logic                      out_valid,
    input  logic                      out_ready,
    output logic [CHAR_BITS-1:0]      out_data
);
    typedef enum logic [2:0] {
        ST_IDLE,
        ST_LITERAL,         // Output literal byte
        ST_LITERAL_ESC,     // Output second escape byte
        ST_MATCH_HDR0,      // Output escape char
        ST_MATCH_HDR1,      // Output header byte 1
        ST_MATCH_HDR2,      // Output header byte 2
        ST_MATCH_CONT       // Output continuation bytes
    } state_t;
    
    state_t state;
    
    // Stored command
    logic [CHAR_BITS-1:0]      lit_r;
    logic [CAM_ADDR_BITS-1:0]  addr_r;
    logic [MATCH_LEN_BITS-1:0] len_r;
    logic [MATCH_LEN_BITS-1:0] cont_remaining;
    
    // Computed values
    logic [LENGTH_FIELD_BITS-1:0] len_field;
    logic needs_cont;
    logic [CHAR_BITS-1:0] hdr1, hdr2;

    // Length field: (match_len - MIN_MATCH_LEN), capped at MAX_LENGTH_FIELD
    wire [MATCH_LEN_BITS-1:0] base_len = len_r - MIN_MATCH_LEN;
    assign len_field = (base_len >= MAX_LENGTH_FIELD) ?
                       MAX_LENGTH_FIELD[LENGTH_FIELD_BITS-1:0] :
                       base_len[LENGTH_FIELD_BITS-1:0];
    assign needs_cont = (base_len >= MAX_LENGTH_FIELD);

    // Header byte construction (parameterized for different CAM sizes)
    // Requires MIN_ENCODING_CHARS=3 (CAM_ADDR_BITS >= 7)
    // Format: [escape:8][confirm:1][addr:CAM_ADDR_BITS][len:LENGTH_FIELD_BITS]
    // Byte 0: ESCAPE_CHAR
    // Byte 1: [confirm:1][addr_top:7]
    // Byte 2: [addr_bottom:(CAM_ADDR_BITS-7)][len_field:LENGTH_FIELD_BITS]
    localparam int ADDR_BITS_IN_HDR2 = CAM_ADDR_BITS - 7;

    assign hdr1 = {CONFIRM_BIT, addr_r[CAM_ADDR_BITS-1 -: 7]};

    // hdr2: bottom address bits (if any) concatenated with length field
    generate
        if (ADDR_BITS_IN_HDR2 > 0) begin : gen_hdr2_with_addr
            assign hdr2 = {addr_r[ADDR_BITS_IN_HDR2-1:0], len_field};
        end else begin : gen_hdr2_len_only
            assign hdr2 = len_field[CHAR_BITS-1:0];
        end
    endgenerate
    
    // Simple ready/valid: ready only in IDLE, valid only in output states
    assign in_ready  = (state == ST_IDLE);
    assign out_valid = (state != ST_IDLE);
    
    // Output data mux
    always_comb begin
        case (state)
            ST_LITERAL:     out_data = lit_r;
            ST_LITERAL_ESC: out_data = ESCAPE_CHAR;
            ST_MATCH_HDR0:  out_data = ESCAPE_CHAR;
            ST_MATCH_HDR1:  out_data = hdr1;
            ST_MATCH_HDR2:  out_data = hdr2;
            ST_MATCH_CONT:  out_data = (cont_remaining >= EXTRA_LEN_PER_BYTE) ?
                                       EXTRA_LEN_PER_BYTE[CHAR_BITS-1:0] :
                                       cont_remaining[CHAR_BITS-1:0];
            default:        out_data = '0;
        endcase
    end
    
    // State machine
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= ST_IDLE;
            lit_r <= '0;
            addr_r <= '0;
            len_r <= '0;
            cont_remaining <= '0;
        end else begin
            case (state)
                ST_IDLE: begin
                    if (in_valid) begin
                        if (!is_match) begin
                            // Literal command
                            lit_r <= literal;
                            state <= ST_LITERAL;
                        end else begin
                            // Match command
                            addr_r <= match_addr;
                            len_r <= match_len;
                            state <= ST_MATCH_HDR0;
                        end
                    end
                end
                
                ST_LITERAL: begin
                    if (out_ready) begin
                        if (lit_r == ESCAPE_CHAR) begin
                            state <= ST_LITERAL_ESC;
                        end else begin
                            state <= ST_IDLE;
                        end
                    end
                end
                
                ST_LITERAL_ESC: begin
                    if (out_ready) state <= ST_IDLE;
                end
                
                ST_MATCH_HDR0: begin
                    if (out_ready) state <= ST_MATCH_HDR1;
                end
                
                ST_MATCH_HDR1: begin
                    if (out_ready) state <= ST_MATCH_HDR2;
                end
                
                ST_MATCH_HDR2: begin
                    if (out_ready) begin
                        if (needs_cont) begin
                            // remaining = match_len - (MIN_MATCH + MAX_LENGTH_FIELD)
                            cont_remaining <= len_r - (MIN_MATCH_LEN + MAX_LENGTH_FIELD);
                            state <= ST_MATCH_CONT;
                        end else begin
                            state <= ST_IDLE;
                        end
                    end
                end
                
                ST_MATCH_CONT: begin
                    if (out_ready) begin
                        if (cont_remaining >= EXTRA_LEN_PER_BYTE) begin
                            cont_remaining <= cont_remaining - EXTRA_LEN_PER_BYTE;
                        end else begin
                            state <= ST_IDLE;
                        end
                    end
                end
                
                default: state <= ST_IDLE;
            endcase
        end
    end
endmodule
