module LZDecompressor(
  input        clock,
  input        reset,
  input  [3:0] io_in_valid, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [3:0] io_in_ready, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_0, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_1, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_2, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_3, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_4, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_5, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_6, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_7, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input        io_in_finished, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [3:0] io_out_valid, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [3:0] io_out_ready, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_0, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_1, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_2, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_3, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_4, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_5, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_6, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_7, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output       io_out_finished // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
);
`ifdef RANDOMIZE_MEM_INIT
  reg [31:0] _RAND_0;
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  reg [31:0] _RAND_1;
  reg [31:0] _RAND_2;
  reg [31:0] _RAND_3;
  reg [31:0] _RAND_4;
  reg [31:0] _RAND_5;
  reg [31:0] _RAND_6;
`endif // RANDOMIZE_REG_INIT
  reg [7:0] camBuffer [0:255]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_0_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_0_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_0_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_1_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_1_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_1_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_2_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_2_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_2_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_3_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_3_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_3_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_4_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_4_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_4_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_5_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_5_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_5_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_6_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_6_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_6_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_io_out_bits_7_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_7_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_io_out_bits_7_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_1_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_1_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_1_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_1_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_2_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_2_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_2_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_2_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_3_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_3_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_3_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_3_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_4_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_4_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_4_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_4_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_5_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_5_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_5_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_5_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_6_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_6_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_6_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_6_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_7_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire [7:0] camBuffer_MPORT_7_addr; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_7_mask; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  wire  camBuffer_MPORT_7_en; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  reg [7:0] camIndex; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 25:25]
  reg [7:0] histCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 30:27]
  wire [3:0] newHistoryCount = io_out_valid < io_out_ready ? io_out_valid : io_out_ready; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 33:38]
  wire [7:0] _GEN_412 = {{4'd0}, newHistoryCount}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 36:44]
  wire [7:0] _camIndex_T_1 = camIndex + _GEN_412; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 36:44]
  wire [8:0] sum = histCount + _GEN_412; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 42:25]
  wire [8:0] _histCount_T_1 = sum > 9'h80 ? 9'h80 : sum; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 43:21]
  wire [8:0] _GEN_0 = newHistoryCount != 4'h0 ? _histCount_T_1 : {{1'd0}, histCount}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 41:33 43:15 30:27]
  wire [8:0] _T_2 = {{1'd0}, camIndex}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 52:21]
  reg [8:0] matchLength; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 60:26]
  reg [6:0] matchAddress; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 62:26]
  reg  matchContinue; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 63:26]
  reg [1:0] state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 69:22]
  wire  _T_33 = 2'h0 == state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  wire  _T_37 = io_in_bits_1 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 78:23]
  wire  _T_38 = io_in_bits_0 != 8'h67 | _T_37; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 77:61]
  wire  isesc_0 = io_in_bits_0 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 81:38]
  wire  isesc_2 = io_in_bits_2 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 81:38]
  wire  isesc_3 = io_in_bits_3 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 81:38]
  wire  isesc_4 = io_in_bits_4 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 81:38]
  wire  isesc_5 = io_in_bits_5 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 81:38]
  wire  isesc_6 = io_in_bits_6 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 81:38]
  wire  isesc_7 = io_in_bits_7 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 81:38]
  wire [1:0] _pops_T = isesc_0 + _T_37; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _pops_T_2 = _T_37 + isesc_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _GEN_414 = {{1'd0}, isesc_0}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_4 = _GEN_414 + _pops_T_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _pops_T_8 = isesc_2 + isesc_3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_10 = _pops_T + _pops_T_8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _pops_T_14 = isesc_3 + isesc_4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _GEN_415 = {{1'd0}, isesc_2}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_16 = _GEN_415 + _pops_T_14; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_18 = _pops_T + _pops_T_16[1:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _pops_T_24 = isesc_4 + isesc_5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _GEN_417 = {{1'd0}, isesc_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_26 = _GEN_417 + _pops_T_24; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_28 = _pops_T_4[1:0] + _pops_T_26[1:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _pops_T_36 = isesc_5 + isesc_6; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_38 = _pops_T_14 + _pops_T_36; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _GEN_419 = {{1'd0}, _pops_T_4[1:0]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [3:0] _pops_T_40 = _GEN_419 + _pops_T_38; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [1:0] _pops_T_50 = isesc_6 + isesc_7; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [2:0] _pops_T_52 = _pops_T_24 + _pops_T_50; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire [3:0] pops_8 = _pops_T_10 + _pops_T_52; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 85:29]
  wire  _litcount_T_4 = 4'h0 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:59]
  wire  _litcount_T_5 = isesc_0 & (~_T_37 | 4'h1 == io_in_valid) | 4'h0 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire  _litcount_T_11 = _T_37 & (~isesc_2 | 4'h2 == io_in_valid) | 4'h1 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire  _litcount_T_17 = isesc_2 & (~isesc_3 | 4'h3 == io_in_valid) | 4'h2 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire  _litcount_T_23 = isesc_3 & (~isesc_4 | 4'h4 == io_in_valid) | 4'h3 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire  _litcount_T_29 = isesc_4 & (~isesc_5 | 4'h5 == io_in_valid) | 4'h4 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire  _litcount_T_35 = isesc_5 & (~isesc_6 | 4'h6 == io_in_valid) | 4'h5 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire  _litcount_T_41 = isesc_6 & (~isesc_7 | 4'h7 == io_in_valid) | 4'h6 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire  _litcount_T_47 = isesc_7 | 4'h7 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 97:52]
  wire [3:0] pops_1 = {{3'd0}, isesc_0}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:{39,39}]
  wire  _litcount_T_51 = ~pops_1[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 99:25]
  wire [3:0] pops_2 = {{2'd0}, _pops_T}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:{39,39}]
  wire  _litcount_T_53 = ~pops_2[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 99:25]
  wire [3:0] pops_3 = {{2'd0}, _pops_T_4[1:0]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:{39,39}]
  wire  _litcount_T_55 = ~pops_3[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 99:25]
  wire [3:0] pops_4 = {{1'd0}, _pops_T_10}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:{39,39}]
  wire  _litcount_T_57 = ~pops_4[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 99:25]
  wire [3:0] pops_5 = {{1'd0}, _pops_T_18}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:{39,39}]
  wire  _litcount_T_59 = ~pops_5[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 99:25]
  wire [3:0] pops_6 = {{1'd0}, _pops_T_28}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:{39,39}]
  wire  _litcount_T_61 = ~pops_6[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 99:25]
  wire [3:0] pops_7 = {{1'd0}, _pops_T_40[2:0]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:{39,39}]
  wire  _litcount_T_63 = ~pops_7[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 99:25]
  wire  _litcount_T_67 = _litcount_T_11 & _litcount_T_51; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 100:35]
  wire  _litcount_T_68 = _litcount_T_17 & _litcount_T_53; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 100:35]
  wire  _litcount_T_69 = _litcount_T_23 & _litcount_T_55; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 100:35]
  wire  _litcount_T_70 = _litcount_T_29 & _litcount_T_57; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 100:35]
  wire  _litcount_T_71 = _litcount_T_35 & _litcount_T_59; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 100:35]
  wire  _litcount_T_72 = _litcount_T_41 & _litcount_T_61; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 100:35]
  wire  _litcount_T_73 = _litcount_T_47 & _litcount_T_63; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 100:35]
  wire [3:0] _litcount_T_74 = _litcount_T_73 ? 4'h7 : 4'h8; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _litcount_T_75 = _litcount_T_72 ? 4'h6 : _litcount_T_74; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _litcount_T_76 = _litcount_T_71 ? 4'h5 : _litcount_T_75; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _litcount_T_77 = _litcount_T_70 ? 4'h4 : _litcount_T_76; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _litcount_T_78 = _litcount_T_69 ? 4'h3 : _litcount_T_77; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _litcount_T_79 = _litcount_T_68 ? 4'h2 : _litcount_T_78; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] _litcount_T_80 = _litcount_T_67 ? 4'h1 : _litcount_T_79; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [3:0] litcount = _litcount_T_5 ? 4'h0 : _litcount_T_80; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [2:0] _T_51 = 3'h1 - pops_1[3:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _GEN_50 = 3'h0 == _T_51 ? 4'h1 : 4'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_51 = 3'h1 == _T_51 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_52 = 3'h2 == _T_51 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_53 = 3'h3 == _T_51 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_54 = 3'h4 == _T_51 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_55 = 3'h5 == _T_51 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_56 = 3'h6 == _T_51 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_57 = 3'h7 == _T_51 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_420 = {{1'd0}, _T_51}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_58 = 4'h8 == _GEN_420 ? 4'h1 : 4'h9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [2:0] _T_53 = 3'h2 - pops_2[3:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _GEN_59 = 3'h0 == _T_53 ? 4'h2 : _GEN_50; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_60 = 3'h1 == _T_53 ? 4'h2 : _GEN_51; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_61 = 3'h2 == _T_53 ? 4'h2 : _GEN_52; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_62 = 3'h3 == _T_53 ? 4'h2 : _GEN_53; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_63 = 3'h4 == _T_53 ? 4'h2 : _GEN_54; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_64 = 3'h5 == _T_53 ? 4'h2 : _GEN_55; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_65 = 3'h6 == _T_53 ? 4'h2 : _GEN_56; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_66 = 3'h7 == _T_53 ? 4'h2 : _GEN_57; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_421 = {{1'd0}, _T_53}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_67 = 4'h8 == _GEN_421 ? 4'h2 : _GEN_58; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [2:0] _T_55 = 3'h3 - pops_3[3:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _GEN_68 = 3'h0 == _T_55 ? 4'h3 : _GEN_59; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_69 = 3'h1 == _T_55 ? 4'h3 : _GEN_60; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_70 = 3'h2 == _T_55 ? 4'h3 : _GEN_61; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_71 = 3'h3 == _T_55 ? 4'h3 : _GEN_62; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_72 = 3'h4 == _T_55 ? 4'h3 : _GEN_63; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_73 = 3'h5 == _T_55 ? 4'h3 : _GEN_64; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_74 = 3'h6 == _T_55 ? 4'h3 : _GEN_65; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_75 = 3'h7 == _T_55 ? 4'h3 : _GEN_66; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_422 = {{1'd0}, _T_55}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_76 = 4'h8 == _GEN_422 ? 4'h3 : _GEN_67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [2:0] _T_57 = 3'h4 - pops_4[3:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _GEN_77 = 3'h0 == _T_57 ? 4'h4 : _GEN_68; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_78 = 3'h1 == _T_57 ? 4'h4 : _GEN_69; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_79 = 3'h2 == _T_57 ? 4'h4 : _GEN_70; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_80 = 3'h3 == _T_57 ? 4'h4 : _GEN_71; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_81 = 3'h4 == _T_57 ? 4'h4 : _GEN_72; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_82 = 3'h5 == _T_57 ? 4'h4 : _GEN_73; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_83 = 3'h6 == _T_57 ? 4'h4 : _GEN_74; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_84 = 3'h7 == _T_57 ? 4'h4 : _GEN_75; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_423 = {{1'd0}, _T_57}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_85 = 4'h8 == _GEN_423 ? 4'h4 : _GEN_76; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [2:0] _T_59 = 3'h5 - pops_5[3:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _GEN_86 = 3'h0 == _T_59 ? 4'h5 : _GEN_77; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_87 = 3'h1 == _T_59 ? 4'h5 : _GEN_78; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_88 = 3'h2 == _T_59 ? 4'h5 : _GEN_79; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_89 = 3'h3 == _T_59 ? 4'h5 : _GEN_80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_90 = 3'h4 == _T_59 ? 4'h5 : _GEN_81; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_91 = 3'h5 == _T_59 ? 4'h5 : _GEN_82; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_92 = 3'h6 == _T_59 ? 4'h5 : _GEN_83; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_93 = 3'h7 == _T_59 ? 4'h5 : _GEN_84; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_424 = {{1'd0}, _T_59}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_94 = 4'h8 == _GEN_424 ? 4'h5 : _GEN_85; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [2:0] _T_61 = 3'h6 - pops_6[3:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _GEN_95 = 3'h0 == _T_61 ? 4'h6 : _GEN_86; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_96 = 3'h1 == _T_61 ? 4'h6 : _GEN_87; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_97 = 3'h2 == _T_61 ? 4'h6 : _GEN_88; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_98 = 3'h3 == _T_61 ? 4'h6 : _GEN_89; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_99 = 3'h4 == _T_61 ? 4'h6 : _GEN_90; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_100 = 3'h5 == _T_61 ? 4'h6 : _GEN_91; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_101 = 3'h6 == _T_61 ? 4'h6 : _GEN_92; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_102 = 3'h7 == _T_61 ? 4'h6 : _GEN_93; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_425 = {{1'd0}, _T_61}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_103 = 4'h8 == _GEN_425 ? 4'h6 : _GEN_94; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [2:0] _T_63 = 3'h7 - pops_7[3:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _GEN_104 = 3'h0 == _T_63 ? 4'h7 : _GEN_95; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_105 = 3'h1 == _T_63 ? 4'h7 : _GEN_96; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_106 = 3'h2 == _T_63 ? 4'h7 : _GEN_97; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_107 = 3'h3 == _T_63 ? 4'h7 : _GEN_98; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_108 = 3'h4 == _T_63 ? 4'h7 : _GEN_99; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_109 = 3'h5 == _T_63 ? 4'h7 : _GEN_100; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_110 = 3'h6 == _T_63 ? 4'h7 : _GEN_101; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_111 = 3'h7 == _T_63 ? 4'h7 : _GEN_102; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_426 = {{1'd0}, _T_63}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_112 = 4'h8 == _GEN_426 ? 4'h7 : _GEN_103; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] _GEN_427 = {{1'd0}, pops_8[3:1]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] _T_65 = 4'h8 - _GEN_427; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:57]
  wire [3:0] out_to_in_index_0 = 4'h0 == _T_65 ? 4'h8 : _GEN_104; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_1 = 4'h1 == _T_65 ? 4'h8 : _GEN_105; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_2 = 4'h2 == _T_65 ? 4'h8 : _GEN_106; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_3 = 4'h3 == _T_65 ? 4'h8 : _GEN_107; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_4 = 4'h4 == _T_65 ? 4'h8 : _GEN_108; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_5 = 4'h5 == _T_65 ? 4'h8 : _GEN_109; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_6 = 4'h6 == _T_65 ? 4'h8 : _GEN_110; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_7 = 4'h7 == _T_65 ? 4'h8 : _GEN_111; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [3:0] out_to_in_index_8 = 4'h8 == _T_65 ? 4'h8 : _GEN_112; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:{62,62}]
  wire [7:0] _GEN_123 = 3'h1 == out_to_in_index_0[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_124 = 3'h2 == out_to_in_index_0[2:0] ? io_in_bits_2 : _GEN_123; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_125 = 3'h3 == out_to_in_index_0[2:0] ? io_in_bits_3 : _GEN_124; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_126 = 3'h4 == out_to_in_index_0[2:0] ? io_in_bits_4 : _GEN_125; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_127 = 3'h5 == out_to_in_index_0[2:0] ? io_in_bits_5 : _GEN_126; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_128 = 3'h6 == out_to_in_index_0[2:0] ? io_in_bits_6 : _GEN_127; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_129 = 3'h7 == out_to_in_index_0[2:0] ? io_in_bits_7 : _GEN_128; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_131 = 3'h1 == out_to_in_index_1[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_132 = 3'h2 == out_to_in_index_1[2:0] ? io_in_bits_2 : _GEN_131; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_133 = 3'h3 == out_to_in_index_1[2:0] ? io_in_bits_3 : _GEN_132; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_134 = 3'h4 == out_to_in_index_1[2:0] ? io_in_bits_4 : _GEN_133; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_135 = 3'h5 == out_to_in_index_1[2:0] ? io_in_bits_5 : _GEN_134; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_136 = 3'h6 == out_to_in_index_1[2:0] ? io_in_bits_6 : _GEN_135; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_137 = 3'h7 == out_to_in_index_1[2:0] ? io_in_bits_7 : _GEN_136; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_139 = 3'h1 == out_to_in_index_2[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_140 = 3'h2 == out_to_in_index_2[2:0] ? io_in_bits_2 : _GEN_139; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_141 = 3'h3 == out_to_in_index_2[2:0] ? io_in_bits_3 : _GEN_140; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_142 = 3'h4 == out_to_in_index_2[2:0] ? io_in_bits_4 : _GEN_141; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_143 = 3'h5 == out_to_in_index_2[2:0] ? io_in_bits_5 : _GEN_142; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_144 = 3'h6 == out_to_in_index_2[2:0] ? io_in_bits_6 : _GEN_143; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_145 = 3'h7 == out_to_in_index_2[2:0] ? io_in_bits_7 : _GEN_144; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_147 = 3'h1 == out_to_in_index_3[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_148 = 3'h2 == out_to_in_index_3[2:0] ? io_in_bits_2 : _GEN_147; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_149 = 3'h3 == out_to_in_index_3[2:0] ? io_in_bits_3 : _GEN_148; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_150 = 3'h4 == out_to_in_index_3[2:0] ? io_in_bits_4 : _GEN_149; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_151 = 3'h5 == out_to_in_index_3[2:0] ? io_in_bits_5 : _GEN_150; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_152 = 3'h6 == out_to_in_index_3[2:0] ? io_in_bits_6 : _GEN_151; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_153 = 3'h7 == out_to_in_index_3[2:0] ? io_in_bits_7 : _GEN_152; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_155 = 3'h1 == out_to_in_index_4[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_156 = 3'h2 == out_to_in_index_4[2:0] ? io_in_bits_2 : _GEN_155; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_157 = 3'h3 == out_to_in_index_4[2:0] ? io_in_bits_3 : _GEN_156; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_158 = 3'h4 == out_to_in_index_4[2:0] ? io_in_bits_4 : _GEN_157; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_159 = 3'h5 == out_to_in_index_4[2:0] ? io_in_bits_5 : _GEN_158; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_160 = 3'h6 == out_to_in_index_4[2:0] ? io_in_bits_6 : _GEN_159; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_161 = 3'h7 == out_to_in_index_4[2:0] ? io_in_bits_7 : _GEN_160; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_163 = 3'h1 == out_to_in_index_5[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_164 = 3'h2 == out_to_in_index_5[2:0] ? io_in_bits_2 : _GEN_163; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_165 = 3'h3 == out_to_in_index_5[2:0] ? io_in_bits_3 : _GEN_164; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_166 = 3'h4 == out_to_in_index_5[2:0] ? io_in_bits_4 : _GEN_165; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_167 = 3'h5 == out_to_in_index_5[2:0] ? io_in_bits_5 : _GEN_166; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_168 = 3'h6 == out_to_in_index_5[2:0] ? io_in_bits_6 : _GEN_167; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_169 = 3'h7 == out_to_in_index_5[2:0] ? io_in_bits_7 : _GEN_168; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_171 = 3'h1 == out_to_in_index_6[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_172 = 3'h2 == out_to_in_index_6[2:0] ? io_in_bits_2 : _GEN_171; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_173 = 3'h3 == out_to_in_index_6[2:0] ? io_in_bits_3 : _GEN_172; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_174 = 3'h4 == out_to_in_index_6[2:0] ? io_in_bits_4 : _GEN_173; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_175 = 3'h5 == out_to_in_index_6[2:0] ? io_in_bits_5 : _GEN_174; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_176 = 3'h6 == out_to_in_index_6[2:0] ? io_in_bits_6 : _GEN_175; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_177 = 3'h7 == out_to_in_index_6[2:0] ? io_in_bits_7 : _GEN_176; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_179 = 3'h1 == out_to_in_index_7[2:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_180 = 3'h2 == out_to_in_index_7[2:0] ? io_in_bits_2 : _GEN_179; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_181 = 3'h3 == out_to_in_index_7[2:0] ? io_in_bits_3 : _GEN_180; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_182 = 3'h4 == out_to_in_index_7[2:0] ? io_in_bits_4 : _GEN_181; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_183 = 3'h5 == out_to_in_index_7[2:0] ? io_in_bits_5 : _GEN_182; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_184 = 3'h6 == out_to_in_index_7[2:0] ? io_in_bits_6 : _GEN_183; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [7:0] _GEN_185 = 3'h7 == out_to_in_index_7[2:0] ? io_in_bits_7 : _GEN_184; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 112:{39,39}]
  wire [3:0] _GEN_187 = 4'h1 == io_out_ready ? out_to_in_index_1 : out_to_in_index_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _GEN_188 = 4'h2 == io_out_ready ? out_to_in_index_2 : _GEN_187; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _GEN_189 = 4'h3 == io_out_ready ? out_to_in_index_3 : _GEN_188; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _GEN_190 = 4'h4 == io_out_ready ? out_to_in_index_4 : _GEN_189; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _GEN_191 = 4'h5 == io_out_ready ? out_to_in_index_5 : _GEN_190; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _GEN_192 = 4'h6 == io_out_ready ? out_to_in_index_6 : _GEN_191; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _GEN_193 = 4'h7 == io_out_ready ? out_to_in_index_7 : _GEN_192; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _GEN_194 = 4'h8 == io_out_ready ? out_to_in_index_8 : _GEN_193; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:{57,57}]
  wire [3:0] _io_in_ready_T_1 = _GEN_194 < litcount ? _GEN_194 : litcount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:57]
  wire [3:0] _GEN_196 = 4'h1 == litcount ? pops_1 : 4'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_197 = 4'h2 == litcount ? pops_2 : _GEN_196; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_198 = 4'h3 == litcount ? pops_3 : _GEN_197; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_199 = 4'h4 == litcount ? pops_4 : _GEN_198; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_200 = 4'h5 == litcount ? pops_5 : _GEN_199; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_201 = 4'h6 == litcount ? pops_6 : _GEN_200; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_202 = 4'h7 == litcount ? pops_7 : _GEN_201; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_203 = 4'h8 == litcount ? pops_8 : _GEN_202; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:{53,53}]
  wire [3:0] _GEN_428 = {{1'd0}, _GEN_203[3:1]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:35]
  wire [3:0] _io_out_valid_T_2 = litcount - _GEN_428; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:35]
  wire [3:0] _io_out_valid_T_4 = _io_out_valid_T_2 < 4'h8 ? _io_out_valid_T_2 : 4'h8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:60]
  wire  _io_out_finished_T_5 = _io_out_valid_T_2 <= 4'h8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 120:46]
  wire [23:0] allInputCharacters = {io_in_bits_0,io_in_bits_1,io_in_bits_2}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 137:21]
  wire [6:0] rawAddr = allInputCharacters[14:8]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 140:41]
  wire [7:0] _shift_T_2 = 8'h80 - histCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 148:72]
  wire [7:0] shift = histCount < 8'h80 ? _shift_T_2 : 8'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 148:24]
  wire [7:0] _GEN_430 = {{1'd0}, rawAddr}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 149:34]
  wire [8:0] _matchAddress_T = _GEN_430 + shift; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 149:34]
  wire [8:0] _matchLength_T_1 = 8'h4 + allInputCharacters[7:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 151:50]
  wire  _matchContinue_T_1 = &allInputCharacters[7:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 156:14]
  wire [1:0] _GEN_204 = io_in_valid < 4'h3 ? 2'h0 : 2'h3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:59 124:21 158:21]
  wire  _GEN_206 = io_in_valid < 4'h3 & io_in_finished; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:59 126:25 18:19]
  wire [1:0] _GEN_207 = io_in_valid < 4'h3 ? state : 2'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:59 133:15 69:22]
  wire [8:0] _GEN_209 = io_in_valid < 4'h3 ? matchLength : _matchLength_T_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:59 151:21 60:26]
  wire [3:0] _GEN_219 = _T_38 ? _io_in_ready_T_1 : {{2'd0}, _GEN_204}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 115:21 78:53]
  wire [3:0] _GEN_220 = _T_38 ? _io_out_valid_T_4 : 4'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 116:22 78:53]
  wire  _GEN_221 = _T_38 ? io_in_finished & litcount == io_in_valid & _io_out_finished_T_5 : _GEN_206; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 119:25 78:53]
  wire [8:0] _GEN_224 = _T_38 ? matchLength : _GEN_209; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 60:26 78:53]
  wire  _GEN_226 = io_in_finished & io_in_valid == 4'h0 | _GEN_221; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 73:51 74:25]
  wire [3:0] _GEN_236 = io_in_finished & io_in_valid == 4'h0 ? 4'h0 : _GEN_219; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 15:15 73:51]
  wire [3:0] _GEN_237 = io_in_finished & io_in_valid == 4'h0 ? 4'h0 : _GEN_220; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 16:16 73:51]
  wire [8:0] _GEN_239 = io_in_finished & io_in_valid == 4'h0 ? matchLength : _GEN_224; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 60:26 73:51]
  wire  _T_67 = 2'h1 == state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  wire [7:0] _GEN_431 = {{1'd0}, matchAddress}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:37]
  wire [8:0] _bufIdx_T = _GEN_431 + camIndex; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:37]
  wire [9:0] bufIdx = _bufIdx_T + 9'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [7:0] _GEN_244 = camBuffer_io_out_bits_0_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30]
  wire  _T_69 = matchAddress < 7'h7f; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:27]
  wire [9:0] bufIdx_1 = _bufIdx_T + 9'h81; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [7:0] _GEN_248 = matchAddress < 7'h7f ? camBuffer_io_out_bits_1_MPORT_data : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30 179:32]
  wire  _T_70 = matchAddress < 7'h7e; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:27]
  wire [9:0] bufIdx_2 = _bufIdx_T + 9'h82; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [6:0] _io_out_bits_2_T_3 = matchAddress + 7'h2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 180:61]
  wire [7:0] _GEN_435 = {{1'd0}, _io_out_bits_2_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _io_out_bits_2_T_5 = _GEN_435 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _GEN_250 = _io_out_bits_2_T_5[0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_254 = matchAddress < 7'h7e ? camBuffer_io_out_bits_2_MPORT_data : _GEN_250; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30 179:32]
  wire  _T_71 = matchAddress < 7'h7d; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:27]
  wire [9:0] bufIdx_3 = _bufIdx_T + 9'h83; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [6:0] _io_out_bits_3_T_3 = matchAddress + 7'h3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 180:61]
  wire [7:0] _GEN_437 = {{1'd0}, _io_out_bits_3_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _io_out_bits_3_T_5 = _GEN_437 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _GEN_256 = 2'h1 == _io_out_bits_3_T_5[1:0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_257 = 2'h2 == _io_out_bits_3_T_5[1:0] ? io_out_bits_2 : _GEN_256; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_261 = matchAddress < 7'h7d ? camBuffer_io_out_bits_3_MPORT_data : _GEN_257; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30 179:32]
  wire  _T_72 = matchAddress < 7'h7c; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:27]
  wire [9:0] bufIdx_4 = _bufIdx_T + 9'h84; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [6:0] _io_out_bits_4_T_3 = matchAddress + 7'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 180:61]
  wire [7:0] _GEN_439 = {{1'd0}, _io_out_bits_4_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _io_out_bits_4_T_5 = _GEN_439 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _GEN_263 = 2'h1 == _io_out_bits_4_T_5[1:0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_264 = 2'h2 == _io_out_bits_4_T_5[1:0] ? io_out_bits_2 : _GEN_263; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_265 = 2'h3 == _io_out_bits_4_T_5[1:0] ? io_out_bits_3 : _GEN_264; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_269 = matchAddress < 7'h7c ? camBuffer_io_out_bits_4_MPORT_data : _GEN_265; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30 179:32]
  wire  _T_73 = matchAddress < 7'h7b; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:27]
  wire [9:0] bufIdx_5 = _bufIdx_T + 9'h85; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [6:0] _io_out_bits_5_T_3 = matchAddress + 7'h5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 180:61]
  wire [7:0] _GEN_441 = {{1'd0}, _io_out_bits_5_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _io_out_bits_5_T_5 = _GEN_441 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _GEN_271 = 3'h1 == _io_out_bits_5_T_5[2:0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_272 = 3'h2 == _io_out_bits_5_T_5[2:0] ? io_out_bits_2 : _GEN_271; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_273 = 3'h3 == _io_out_bits_5_T_5[2:0] ? io_out_bits_3 : _GEN_272; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_274 = 3'h4 == _io_out_bits_5_T_5[2:0] ? io_out_bits_4 : _GEN_273; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_278 = matchAddress < 7'h7b ? camBuffer_io_out_bits_5_MPORT_data : _GEN_274; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30 179:32]
  wire  _T_74 = matchAddress < 7'h7a; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:27]
  wire [9:0] bufIdx_6 = _bufIdx_T + 9'h86; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [6:0] _io_out_bits_6_T_3 = matchAddress + 7'h6; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 180:61]
  wire [7:0] _GEN_443 = {{1'd0}, _io_out_bits_6_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _io_out_bits_6_T_5 = _GEN_443 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _GEN_280 = 3'h1 == _io_out_bits_6_T_5[2:0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_281 = 3'h2 == _io_out_bits_6_T_5[2:0] ? io_out_bits_2 : _GEN_280; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_282 = 3'h3 == _io_out_bits_6_T_5[2:0] ? io_out_bits_3 : _GEN_281; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_283 = 3'h4 == _io_out_bits_6_T_5[2:0] ? io_out_bits_4 : _GEN_282; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_284 = 3'h5 == _io_out_bits_6_T_5[2:0] ? io_out_bits_5 : _GEN_283; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_288 = matchAddress < 7'h7a ? camBuffer_io_out_bits_6_MPORT_data : _GEN_284; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30 179:32]
  wire  _T_75 = matchAddress < 7'h79; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:27]
  wire [9:0] bufIdx_7 = _bufIdx_T + 9'h87; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 169:49]
  wire [6:0] _io_out_bits_7_T_3 = matchAddress + 7'h7; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 180:61]
  wire [7:0] _GEN_445 = {{1'd0}, _io_out_bits_7_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _io_out_bits_7_T_5 = _GEN_445 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 181:25]
  wire [7:0] _GEN_290 = 3'h1 == _io_out_bits_7_T_5[2:0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_291 = 3'h2 == _io_out_bits_7_T_5[2:0] ? io_out_bits_2 : _GEN_290; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_292 = 3'h3 == _io_out_bits_7_T_5[2:0] ? io_out_bits_3 : _GEN_291; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_293 = 3'h4 == _io_out_bits_7_T_5[2:0] ? io_out_bits_4 : _GEN_292; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_294 = 3'h5 == _io_out_bits_7_T_5[2:0] ? io_out_bits_5 : _GEN_293; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_295 = 3'h6 == _io_out_bits_7_T_5[2:0] ? io_out_bits_6 : _GEN_294; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:{32,32}]
  wire [7:0] _GEN_299 = matchAddress < 7'h79 ? camBuffer_io_out_bits_7_MPORT_data : _GEN_295; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 168:63 171:30 179:32]
  wire [9:0] whole = matchLength + 9'hff; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 200:35]
  wire [9:0] _io_out_valid_T_6 = whole < 10'h8 ? whole : 10'h8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 225:35]
  wire [9:0] _GEN_446 = {{6'd0}, io_out_ready}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:29]
  wire [9:0] _matchLength_T_3 = whole - _GEN_446; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 235:34]
  wire [9:0] _GEN_305 = _GEN_446 < whole ? _matchLength_T_3 : 10'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:38 235:25]
  wire [9:0] whole_1 = {{1'd0}, matchLength}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 200:35]
  wire [9:0] _GEN_448 = {{2'd0}, io_in_bits_0}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 206:36]
  wire [10:0] outvalid = whole_1 + _GEN_448; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 206:36]
  wire [10:0] _io_out_valid_T_8 = outvalid < 11'h8 ? outvalid : 11'h8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 207:40]
  wire [10:0] _GEN_449 = {{7'd0}, io_out_ready}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 209:39]
  wire [10:0] _matchLength_T_5 = outvalid - _GEN_449; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 209:39]
  wire [1:0] _GEN_308 = _GEN_449 >= outvalid ? 2'h0 : 2'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 211:46 214:23]
  wire  _io_out_finished_T_7 = io_in_valid == 4'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 219:29]
  wire  _io_out_finished_T_8 = io_in_finished & _io_out_finished_T_7; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 218:49]
  wire  _io_out_finished_T_9 = outvalid <= 11'h8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 220:26]
  wire  _io_out_finished_T_10 = _io_out_finished_T_8 & _io_out_finished_T_9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 219:47]
  wire [10:0] _GEN_311 = ~(&io_in_bits_0) ? _io_out_valid_T_8 : {{1'd0}, _io_out_valid_T_6}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 203:43 207:28]
  wire [10:0] _GEN_313 = ~(&io_in_bits_0) ? _matchLength_T_5 : {{1'd0}, _GEN_305}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 203:43]
  wire  _GEN_314 = ~(&io_in_bits_0) ? 1'h0 : 1'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 203:43]
  wire [1:0] _GEN_315 = ~(&io_in_bits_0) ? _GEN_308 : 2'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 203:43]
  wire  _GEN_316 = ~(&io_in_bits_0) & _io_out_finished_T_10; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 18:19 203:43 218:31]
  wire [9:0] _io_out_valid_T_10 = whole_1 < 10'h8 ? whole_1 : 10'h8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 225:35]
  wire [10:0] _GEN_317 = _litcount_T_4 ? {{1'd0}, _io_out_valid_T_10} : _GEN_311; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 222:68 225:26]
  wire [10:0] _GEN_318 = _litcount_T_4 ? 11'h0 : _GEN_313; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 222:68 226:25]
  wire  _GEN_319 = _litcount_T_4 | _GEN_314; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 222:68 227:27]
  wire [1:0] _GEN_320 = _litcount_T_4 ? 2'h1 : _GEN_315; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 222:68 228:19]
  wire [9:0] _matchLength_T_7 = whole_1 - _GEN_446; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 235:34]
  wire  _GEN_321 = _GEN_446 < whole_1 ? 1'h0 : 1'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:38 234:25]
  wire [10:0] _GEN_322 = _GEN_446 < whole_1 ? {{1'd0}, _matchLength_T_7} : _GEN_318; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:38 235:25]
  wire  _GEN_323 = _GEN_446 < whole_1 | _GEN_319; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:38 236:27]
  wire [1:0] _GEN_324 = _GEN_446 < whole_1 ? 2'h1 : _GEN_320; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:38 237:19]
  wire [8:0] _io_out_valid_T_12 = matchLength < 9'h8 ? matchLength : 9'h8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 242:37]
  wire [8:0] _GEN_453 = {{5'd0}, io_out_ready}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 244:36]
  wire [8:0] _matchLength_T_9 = matchLength - _GEN_453; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 244:36]
  wire [1:0] _GEN_325 = _GEN_453 >= matchLength ? 2'h0 : state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 245:43 246:17 69:22]
  wire [10:0] _GEN_328 = matchContinue ? _GEN_317 : {{2'd0}, _io_out_valid_T_12}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 184:27 242:22]
  wire [10:0] _GEN_329 = matchContinue ? _GEN_322 : {{2'd0}, _matchLength_T_9}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 184:27]
  wire  _GEN_332 = matchContinue & _GEN_321; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 184:27 243:21]
  wire  _GEN_333 = matchContinue & _GEN_316; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 18:19 184:27]
  wire  _GEN_341 = 2'h1 == state & _T_69; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 23:22]
  wire  _GEN_345 = 2'h1 == state & _T_70; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 23:22]
  wire  _GEN_349 = 2'h1 == state & _T_71; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 23:22]
  wire  _GEN_353 = 2'h1 == state & _T_72; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 23:22]
  wire  _GEN_357 = 2'h1 == state & _T_73; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 23:22]
  wire  _GEN_361 = 2'h1 == state & _T_74; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 23:22]
  wire  _GEN_365 = 2'h1 == state & _T_75; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 23:22]
  wire [10:0] _GEN_367 = 2'h1 == state ? _GEN_328 : 11'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 16:16 71:17]
  wire [10:0] _GEN_368 = 2'h1 == state ? _GEN_329 : {{2'd0}, matchLength}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17 60:26]
  wire  _GEN_371 = 2'h1 == state & _GEN_332; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 15:15 71:17]
  wire  _GEN_372 = 2'h1 == state ? _GEN_333 : 2'h2 == state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  wire [10:0] _GEN_384 = 2'h0 == state ? {{7'd0}, _GEN_237} : _GEN_367; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  wire [10:0] _GEN_386 = 2'h0 == state ? {{2'd0}, _GEN_239} : _GEN_368; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  wire [8:0] _GEN_455 = reset ? 9'h0 : _GEN_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 30:{27,27}]
  assign camBuffer_io_out_bits_0_MPORT_en = _T_33 ? 1'h0 : _T_67;
  assign camBuffer_io_out_bits_0_MPORT_addr = bufIdx[7:0];
  assign camBuffer_io_out_bits_0_MPORT_data = camBuffer[camBuffer_io_out_bits_0_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_1_MPORT_en = _T_33 ? 1'h0 : _GEN_341;
  assign camBuffer_io_out_bits_1_MPORT_addr = bufIdx_1[7:0];
  assign camBuffer_io_out_bits_1_MPORT_data = camBuffer[camBuffer_io_out_bits_1_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_2_MPORT_en = _T_33 ? 1'h0 : _GEN_345;
  assign camBuffer_io_out_bits_2_MPORT_addr = bufIdx_2[7:0];
  assign camBuffer_io_out_bits_2_MPORT_data = camBuffer[camBuffer_io_out_bits_2_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_3_MPORT_en = _T_33 ? 1'h0 : _GEN_349;
  assign camBuffer_io_out_bits_3_MPORT_addr = bufIdx_3[7:0];
  assign camBuffer_io_out_bits_3_MPORT_data = camBuffer[camBuffer_io_out_bits_3_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_4_MPORT_en = _T_33 ? 1'h0 : _GEN_353;
  assign camBuffer_io_out_bits_4_MPORT_addr = bufIdx_4[7:0];
  assign camBuffer_io_out_bits_4_MPORT_data = camBuffer[camBuffer_io_out_bits_4_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_5_MPORT_en = _T_33 ? 1'h0 : _GEN_357;
  assign camBuffer_io_out_bits_5_MPORT_addr = bufIdx_5[7:0];
  assign camBuffer_io_out_bits_5_MPORT_data = camBuffer[camBuffer_io_out_bits_5_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_6_MPORT_en = _T_33 ? 1'h0 : _GEN_361;
  assign camBuffer_io_out_bits_6_MPORT_addr = bufIdx_6[7:0];
  assign camBuffer_io_out_bits_6_MPORT_data = camBuffer[camBuffer_io_out_bits_6_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_7_MPORT_en = _T_33 ? 1'h0 : _GEN_365;
  assign camBuffer_io_out_bits_7_MPORT_addr = bufIdx_7[7:0];
  assign camBuffer_io_out_bits_7_MPORT_data = camBuffer[camBuffer_io_out_bits_7_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_MPORT_data = io_out_bits_0;
  assign camBuffer_MPORT_addr = _T_2[7:0];
  assign camBuffer_MPORT_mask = 1'h1;
  assign camBuffer_MPORT_en = 4'h0 < newHistoryCount;
  assign camBuffer_MPORT_1_data = io_out_bits_1;
  assign camBuffer_MPORT_1_addr = camIndex + 8'h1;
  assign camBuffer_MPORT_1_mask = 1'h1;
  assign camBuffer_MPORT_1_en = 4'h1 < newHistoryCount;
  assign camBuffer_MPORT_2_data = io_out_bits_2;
  assign camBuffer_MPORT_2_addr = camIndex + 8'h2;
  assign camBuffer_MPORT_2_mask = 1'h1;
  assign camBuffer_MPORT_2_en = 4'h2 < newHistoryCount;
  assign camBuffer_MPORT_3_data = io_out_bits_3;
  assign camBuffer_MPORT_3_addr = camIndex + 8'h3;
  assign camBuffer_MPORT_3_mask = 1'h1;
  assign camBuffer_MPORT_3_en = 4'h3 < newHistoryCount;
  assign camBuffer_MPORT_4_data = io_out_bits_4;
  assign camBuffer_MPORT_4_addr = camIndex + 8'h4;
  assign camBuffer_MPORT_4_mask = 1'h1;
  assign camBuffer_MPORT_4_en = 4'h4 < newHistoryCount;
  assign camBuffer_MPORT_5_data = io_out_bits_5;
  assign camBuffer_MPORT_5_addr = camIndex + 8'h5;
  assign camBuffer_MPORT_5_mask = 1'h1;
  assign camBuffer_MPORT_5_en = 4'h5 < newHistoryCount;
  assign camBuffer_MPORT_6_data = io_out_bits_6;
  assign camBuffer_MPORT_6_addr = camIndex + 8'h6;
  assign camBuffer_MPORT_6_mask = 1'h1;
  assign camBuffer_MPORT_6_en = 4'h6 < newHistoryCount;
  assign camBuffer_MPORT_7_data = io_out_bits_7;
  assign camBuffer_MPORT_7_addr = camIndex + 8'h7;
  assign camBuffer_MPORT_7_mask = 1'h1;
  assign camBuffer_MPORT_7_en = 4'h7 < newHistoryCount;
  assign io_in_ready = 2'h0 == state ? _GEN_236 : {{3'd0}, _GEN_371}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_valid = _GEN_384[3:0];
  assign io_out_bits_0 = 2'h0 == state ? _GEN_129 : _GEN_244; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_bits_1 = 2'h0 == state ? _GEN_137 : _GEN_248; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_bits_2 = 2'h0 == state ? _GEN_145 : _GEN_254; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_bits_3 = 2'h0 == state ? _GEN_153 : _GEN_261; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_bits_4 = 2'h0 == state ? _GEN_161 : _GEN_269; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_bits_5 = 2'h0 == state ? _GEN_169 : _GEN_278; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_bits_6 = 2'h0 == state ? _GEN_177 : _GEN_288; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_bits_7 = 2'h0 == state ? _GEN_185 : _GEN_299; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  assign io_out_finished = 2'h0 == state ? _GEN_226 : _GEN_372; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
  always @(posedge clock) begin
    if (camBuffer_MPORT_en & camBuffer_MPORT_mask) begin
      camBuffer[camBuffer_MPORT_addr] <= camBuffer_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (camBuffer_MPORT_1_en & camBuffer_MPORT_1_mask) begin
      camBuffer[camBuffer_MPORT_1_addr] <= camBuffer_MPORT_1_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (camBuffer_MPORT_2_en & camBuffer_MPORT_2_mask) begin
      camBuffer[camBuffer_MPORT_2_addr] <= camBuffer_MPORT_2_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (camBuffer_MPORT_3_en & camBuffer_MPORT_3_mask) begin
      camBuffer[camBuffer_MPORT_3_addr] <= camBuffer_MPORT_3_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (camBuffer_MPORT_4_en & camBuffer_MPORT_4_mask) begin
      camBuffer[camBuffer_MPORT_4_addr] <= camBuffer_MPORT_4_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (camBuffer_MPORT_5_en & camBuffer_MPORT_5_mask) begin
      camBuffer[camBuffer_MPORT_5_addr] <= camBuffer_MPORT_5_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (camBuffer_MPORT_6_en & camBuffer_MPORT_6_mask) begin
      camBuffer[camBuffer_MPORT_6_addr] <= camBuffer_MPORT_6_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (camBuffer_MPORT_7_en & camBuffer_MPORT_7_mask) begin
      camBuffer[camBuffer_MPORT_7_addr] <= camBuffer_MPORT_7_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
    end
    if (reset) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 25:25]
      camIndex <= 8'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 25:25]
    end else begin
      camIndex <= _camIndex_T_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 35:12]
    end
    histCount <= _GEN_455[7:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 30:{27,27}]
    matchLength <= _GEN_386[8:0];
    if (2'h0 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
      if (!(io_in_finished & io_in_valid == 4'h0)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 73:51]
        if (!(_T_38)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 78:53]
          if (!(io_in_valid < 4'h3)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:59]
            matchAddress <= _matchAddress_T[6:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 149:22]
          end
        end
      end
    end
    if (2'h0 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
      if (!(io_in_finished & io_in_valid == 4'h0)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 73:51]
        if (!(_T_38)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 78:53]
          if (!(io_in_valid < 4'h3)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:59]
            matchContinue <= _matchContinue_T_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 154:23]
          end
        end
      end
    end else if (2'h1 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
      if (matchContinue) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 184:27]
        matchContinue <= _GEN_323;
      end
    end
    if (reset) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 69:22]
      state <= 2'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 69:22]
    end else if (2'h0 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
      if (io_in_finished & io_in_valid == 4'h0) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 73:51]
        state <= 2'h2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 75:15]
      end else if (!(_T_38)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 78:53]
        state <= _GEN_207;
      end
    end else if (2'h1 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:17]
      if (matchContinue) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 184:27]
        state <= _GEN_324;
      end else begin
        state <= _GEN_325;
      end
    end
  end
// Register and memory initialization
`ifdef RANDOMIZE_GARBAGE_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_INVALID_ASSIGN
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_REG_INIT
`define RANDOMIZE
`endif
`ifdef RANDOMIZE_MEM_INIT
`define RANDOMIZE
`endif
`ifndef RANDOM
`define RANDOM $random
`endif
`ifdef RANDOMIZE_MEM_INIT
  integer initvar;
`endif
`ifndef SYNTHESIS
`ifdef FIRRTL_BEFORE_INITIAL
`FIRRTL_BEFORE_INITIAL
`endif
initial begin
  `ifdef RANDOMIZE
    `ifdef INIT_RANDOM
      `INIT_RANDOM
    `endif
    `ifndef VERILATOR
      `ifdef RANDOMIZE_DELAY
        #`RANDOMIZE_DELAY begin end
      `else
        #0.002 begin end
      `endif
    `endif
`ifdef RANDOMIZE_MEM_INIT
  _RAND_0 = {1{`RANDOM}};
  for (initvar = 0; initvar < 256; initvar = initvar+1)
    camBuffer[initvar] = _RAND_0[7:0];
`endif // RANDOMIZE_MEM_INIT
`ifdef RANDOMIZE_REG_INIT
  _RAND_1 = {1{`RANDOM}};
  camIndex = _RAND_1[7:0];
  _RAND_2 = {1{`RANDOM}};
  histCount = _RAND_2[7:0];
  _RAND_3 = {1{`RANDOM}};
  matchLength = _RAND_3[8:0];
  _RAND_4 = {1{`RANDOM}};
  matchAddress = _RAND_4[6:0];
  _RAND_5 = {1{`RANDOM}};
  matchContinue = _RAND_5[0:0];
  _RAND_6 = {1{`RANDOM}};
  state = _RAND_6[1:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
