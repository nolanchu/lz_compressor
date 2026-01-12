// ============================================================================
// lz_config_small.sv - Small config for quick compile/test
// CAM_SIZE=128: ~8x smaller parallel matching logic, fast compile
// Use for: Quick functional verification, fast iteration
// ============================================================================
package lz_pkg;
    // Configurable - SMALL
    // CAM_SIZE must be >= 128 to keep MIN_ENCODING_CHARS=3 (same format as decompressor)
    parameter int CAM_SIZE       = 128;   // 128-entry history (vs 1016)
    parameter int CHAR_BITS      = 8;
    parameter int MIN_MATCH_LEN  = 4;
    parameter int MAX_MATCH_LEN  = 4095;
    parameter int RLE_MAX_PERIOD = 32;    // Max period for RLE overlap detection
    parameter logic [CHAR_BITS-1:0] ESCAPE_CHAR = 8'h67;

    // Derived (do not modify)
    parameter int CAM_ADDR_BITS      = $clog2(CAM_SIZE);  // 7 for 128
    parameter int MIN_ENCODING_CHARS = ((CHAR_BITS + 1 + CAM_ADDR_BITS) / CHAR_BITS) + 1;  // 3
    parameter int MIN_ENCODING_BITS  = MIN_ENCODING_CHARS * CHAR_BITS;  // 24
    parameter int LENGTH_FIELD_BITS  = MIN_ENCODING_BITS - CHAR_BITS - 1 - CAM_ADDR_BITS;  // 8
    parameter int MAX_LENGTH_FIELD   = (1 << LENGTH_FIELD_BITS) - 1;  // 255
    parameter int EXTRA_LEN_PER_BYTE = (1 << CHAR_BITS) - 1;
    parameter int MAX_CHARS_IN_MIN_ENC = MIN_MATCH_LEN + MAX_LENGTH_FIELD - 1;
    parameter int MATCH_LEN_BITS     = $clog2(MAX_MATCH_LEN + 1);
    parameter logic CONFIRM_BIT      = ~ESCAPE_CHAR[CHAR_BITS-1];
endpackage
