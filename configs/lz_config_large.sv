// ============================================================================
// lz_config_large.sv - Large/default config for full compression
// CAM_SIZE=1016: Full history window, best compression
// Use for: Production, final timing verification
// ============================================================================
package lz_pkg;
    // Configurable - LARGE (matches original)
    parameter int CAM_SIZE       = 1016;  // Full 1016-entry history
    parameter int CHAR_BITS      = 8;
    parameter int MIN_MATCH_LEN  = 4;
    parameter int MAX_MATCH_LEN  = 4095;
    parameter int RLE_MAX_PERIOD = 32;    // Max period for RLE overlap detection
    parameter logic [CHAR_BITS-1:0] ESCAPE_CHAR = 8'h67;

    // Derived (do not modify)
    parameter int CAM_ADDR_BITS      = $clog2(CAM_SIZE);
    parameter int MIN_ENCODING_CHARS = ((CHAR_BITS + 1 + CAM_ADDR_BITS) / CHAR_BITS) + 1;
    parameter int MIN_ENCODING_BITS  = MIN_ENCODING_CHARS * CHAR_BITS;
    parameter int LENGTH_FIELD_BITS  = MIN_ENCODING_BITS - CHAR_BITS - 1 - CAM_ADDR_BITS;
    parameter int MAX_LENGTH_FIELD   = (1 << LENGTH_FIELD_BITS) - 1;
    parameter int EXTRA_LEN_PER_BYTE = (1 << CHAR_BITS) - 1;
    parameter int MAX_CHARS_IN_MIN_ENC = MIN_MATCH_LEN + MAX_LENGTH_FIELD - 1;
    parameter int MATCH_LEN_BITS     = $clog2(MAX_MATCH_LEN + 1);
    parameter logic CONFIRM_BIT      = ~ESCAPE_CHAR[CHAR_BITS-1];
endpackage
