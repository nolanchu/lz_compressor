module LZDecompressor(
  input        clock,
  input        reset,
  input  [2:0] io_in_valid, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [2:0] io_in_ready, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_0, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_1, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_2, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [7:0] io_in_bits_3, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input        io_in_finished, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [2:0] io_out_valid, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  input  [2:0] io_out_ready, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_0, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_1, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_2, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
  output [7:0] io_out_bits_3, // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 10:14]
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
  reg [31:0] _RAND_7;
  reg [31:0] _RAND_8;
  reg [31:0] _RAND_9;
  reg [31:0] _RAND_10;
  reg [31:0] _RAND_11;
  reg [31:0] _RAND_12;
  reg [31:0] _RAND_13;
  reg [31:0] _RAND_14;
  reg [31:0] _RAND_15;
  reg [31:0] _RAND_16;
  reg [31:0] _RAND_17;
  reg [31:0] _RAND_18;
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
  reg [7:0] camIndex; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 25:25]
  reg [7:0] histCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 30:27]
  wire [2:0] newHistoryCount = io_out_valid < io_out_ready ? io_out_valid : io_out_ready; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 33:38]
  wire [7:0] _GEN_202 = {{5'd0}, newHistoryCount}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 35:44]
  wire [7:0] _camIndex_T_1 = camIndex + _GEN_202; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 35:44]
  wire [8:0] sum = histCount + _GEN_202; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 41:25]
  wire [8:0] _histCount_T_1 = sum > 9'h80 ? 9'h80 : sum; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 42:21]
  wire [8:0] _GEN_0 = newHistoryCount != 3'h0 ? _histCount_T_1 : {{1'd0}, histCount}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 40:33 42:15 30:27]
  reg [7:0] camWriteAddr_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 47:25]
  reg [7:0] camWriteAddr_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 47:25]
  reg [7:0] camWriteAddr_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 47:25]
  reg [7:0] camWriteAddr_3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 47:25]
  reg [7:0] camWriteData_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 48:25]
  reg [7:0] camWriteData_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 48:25]
  reg [7:0] camWriteData_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 48:25]
  reg [7:0] camWriteData_3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 48:25]
  reg  camWriteEn_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 49:23]
  reg  camWriteEn_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 49:23]
  reg  camWriteEn_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 49:23]
  reg  camWriteEn_3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 49:23]
  wire [8:0] _camWriteAddr_0_T = {{1'd0}, camIndex}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 56:19]
  reg [8:0] matchLength; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:24]
  reg [6:0] matchAddress; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 73:25]
  reg  matchContinue; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 74:26]
  reg [1:0] state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 82:22]
  wire  _T_1 = 2'h0 == state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  wire  _T_5 = io_in_bits_1 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 90:25]
  wire  _T_6 = io_in_bits_0 != 8'h67 | _T_5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 89:61]
  wire  isesc_0 = io_in_bits_0 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 92:38]
  wire  isesc_2 = io_in_bits_2 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 92:38]
  wire  isesc_3 = io_in_bits_3 == 8'h67; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 92:38]
  wire [1:0] _pops_T = isesc_0 + _T_5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 96:29]
  wire [1:0] _pops_T_2 = _T_5 + isesc_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 96:29]
  wire [1:0] _GEN_204 = {{1'd0}, isesc_0}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 96:29]
  wire [2:0] _pops_T_4 = _GEN_204 + _pops_T_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 96:29]
  wire [1:0] _pops_T_8 = isesc_2 + isesc_3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 96:29]
  wire [2:0] pops_4 = _pops_T + _pops_T_8; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 96:29]
  wire  _litcount_T_4 = 3'h0 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 108:17]
  wire  _litcount_T_5 = isesc_0 & (~_T_5 | 3'h1 == io_in_valid) | _litcount_T_4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 107:75]
  wire  _litcount_T_11 = _T_5 & (~isesc_2 | 3'h2 == io_in_valid) | 3'h1 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 107:75]
  wire  _litcount_T_17 = isesc_2 & (~isesc_3 | 3'h3 == io_in_valid) | 3'h2 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 107:75]
  wire  _litcount_T_23 = isesc_3 | 3'h3 == io_in_valid; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 107:75]
  wire [2:0] pops_1 = {{2'd0}, isesc_0}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 95:{39,39}]
  wire  _litcount_T_27 = ~pops_1[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 109:25]
  wire [2:0] pops_2 = {{1'd0}, _pops_T}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 95:{39,39}]
  wire  _litcount_T_29 = ~pops_2[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 109:25]
  wire [2:0] pops_3 = {{1'd0}, _pops_T_4[1:0]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 95:{39,39}]
  wire  _litcount_T_31 = ~pops_3[0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 109:25]
  wire  _litcount_T_35 = _litcount_T_11 & _litcount_T_27; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 110:33]
  wire  _litcount_T_36 = _litcount_T_17 & _litcount_T_29; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 110:33]
  wire  _litcount_T_37 = _litcount_T_23 & _litcount_T_31; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 110:33]
  wire [2:0] _litcount_T_38 = _litcount_T_37 ? 3'h3 : 3'h4; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [2:0] _litcount_T_39 = _litcount_T_36 ? 3'h2 : _litcount_T_38; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [2:0] _litcount_T_40 = _litcount_T_35 ? 3'h1 : _litcount_T_39; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [2:0] litcount = _litcount_T_5 ? 3'h0 : _litcount_T_40; // @[src/main/scala/chisel3/util/Mux.scala 50:70]
  wire [1:0] _T_15 = 2'h1 - pops_1[2:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:55]
  wire [2:0] _GEN_26 = 2'h0 == _T_15 ? 3'h1 : 3'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_27 = 2'h1 == _T_15 ? 3'h1 : 3'h5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_28 = 2'h2 == _T_15 ? 3'h1 : 3'h5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_29 = 2'h3 == _T_15 ? 3'h1 : 3'h5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_205 = {{1'd0}, _T_15}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_30 = 3'h4 == _GEN_205 ? 3'h1 : 3'h5; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [1:0] _T_17 = 2'h2 - pops_2[2:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:55]
  wire [2:0] _GEN_31 = 2'h0 == _T_17 ? 3'h2 : _GEN_26; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_32 = 2'h1 == _T_17 ? 3'h2 : _GEN_27; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_33 = 2'h2 == _T_17 ? 3'h2 : _GEN_28; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_34 = 2'h3 == _T_17 ? 3'h2 : _GEN_29; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_206 = {{1'd0}, _T_17}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_35 = 3'h4 == _GEN_206 ? 3'h2 : _GEN_30; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [1:0] _T_19 = 2'h3 - pops_3[2:1]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:55]
  wire [2:0] _GEN_36 = 2'h0 == _T_19 ? 3'h3 : _GEN_31; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_37 = 2'h1 == _T_19 ? 3'h3 : _GEN_32; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_38 = 2'h2 == _T_19 ? 3'h3 : _GEN_33; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_39 = 2'h3 == _T_19 ? 3'h3 : _GEN_34; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_207 = {{1'd0}, _T_19}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_40 = 3'h4 == _GEN_207 ? 3'h3 : _GEN_35; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] _GEN_208 = {{1'd0}, pops_4[2:1]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:55]
  wire [2:0] _T_21 = 3'h4 - _GEN_208; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:55]
  wire [2:0] out_to_in_index_0 = 3'h0 == _T_21 ? 3'h4 : _GEN_36; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] out_to_in_index_1 = 3'h1 == _T_21 ? 3'h4 : _GEN_37; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] out_to_in_index_2 = 3'h2 == _T_21 ? 3'h4 : _GEN_38; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] out_to_in_index_3 = 3'h3 == _T_21 ? 3'h4 : _GEN_39; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [2:0] out_to_in_index_4 = 3'h4 == _T_21 ? 3'h4 : _GEN_40; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 118:{60,60}]
  wire [7:0] _GEN_47 = 2'h1 == out_to_in_index_0[1:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_48 = 2'h2 == out_to_in_index_0[1:0] ? io_in_bits_2 : _GEN_47; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_49 = 2'h3 == out_to_in_index_0[1:0] ? io_in_bits_3 : _GEN_48; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_51 = 2'h1 == out_to_in_index_1[1:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_52 = 2'h2 == out_to_in_index_1[1:0] ? io_in_bits_2 : _GEN_51; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_53 = 2'h3 == out_to_in_index_1[1:0] ? io_in_bits_3 : _GEN_52; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_55 = 2'h1 == out_to_in_index_2[1:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_56 = 2'h2 == out_to_in_index_2[1:0] ? io_in_bits_2 : _GEN_55; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_57 = 2'h3 == out_to_in_index_2[1:0] ? io_in_bits_3 : _GEN_56; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_59 = 2'h1 == out_to_in_index_3[1:0] ? io_in_bits_1 : io_in_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_60 = 2'h2 == out_to_in_index_3[1:0] ? io_in_bits_2 : _GEN_59; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [7:0] _GEN_61 = 2'h3 == out_to_in_index_3[1:0] ? io_in_bits_3 : _GEN_60; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 122:{37,37}]
  wire [2:0] _GEN_63 = 3'h1 == io_out_ready ? out_to_in_index_1 : out_to_in_index_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 125:{57,57}]
  wire [2:0] _GEN_64 = 3'h2 == io_out_ready ? out_to_in_index_2 : _GEN_63; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 125:{57,57}]
  wire [2:0] _GEN_65 = 3'h3 == io_out_ready ? out_to_in_index_3 : _GEN_64; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 125:{57,57}]
  wire [2:0] _GEN_66 = 3'h4 == io_out_ready ? out_to_in_index_4 : _GEN_65; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 125:{57,57}]
  wire [2:0] _io_in_ready_T_1 = _GEN_66 < litcount ? _GEN_66 : litcount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 125:57]
  wire [2:0] _GEN_68 = 3'h1 == litcount ? pops_1 : 3'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:{53,53}]
  wire [2:0] _GEN_69 = 3'h2 == litcount ? pops_2 : _GEN_68; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:{53,53}]
  wire [2:0] _GEN_70 = 3'h3 == litcount ? pops_3 : _GEN_69; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:{53,53}]
  wire [2:0] _GEN_71 = 3'h4 == litcount ? pops_4 : _GEN_70; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:{53,53}]
  wire [2:0] _GEN_209 = {{1'd0}, _GEN_71[2:1]}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:35]
  wire [2:0] _io_out_valid_T_2 = litcount - _GEN_209; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:35]
  wire [2:0] _io_out_valid_T_4 = _io_out_valid_T_2 < 3'h4 ? _io_out_valid_T_2 : 3'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:60]
  wire  _io_out_finished_T_5 = _io_out_valid_T_2 <= 3'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 130:46]
  wire [23:0] allInputCharacters = {io_in_bits_0,io_in_bits_1,io_in_bits_2}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 146:21]
  wire [6:0] rawAddr = allInputCharacters[14:8]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 149:41]
  wire [7:0] _shift_T_2 = 8'h80 - histCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 157:72]
  wire [7:0] shift = histCount < 8'h80 ? _shift_T_2 : 8'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 157:24]
  wire [7:0] _GEN_211 = {{1'd0}, rawAddr}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 158:34]
  wire [8:0] _matchAddress_T = _GEN_211 + shift; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 158:34]
  wire [8:0] _matchLength_T_1 = 8'h4 + allInputCharacters[7:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 160:50]
  wire  _matchContinue_T_1 = &allInputCharacters[7:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 165:14]
  wire [1:0] _GEN_72 = io_in_valid < 3'h3 ? 2'h0 : 2'h3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 132:59 134:21 167:21]
  wire  _GEN_74 = io_in_valid < 3'h3 & io_in_finished; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 132:59 136:25 18:19]
  wire [1:0] _GEN_75 = io_in_valid < 3'h3 ? state : 2'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 132:59 142:15 82:22]
  wire [8:0] _GEN_77 = io_in_valid < 3'h3 ? matchLength : _matchLength_T_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 132:59 160:21 71:24]
  wire [2:0] _GEN_83 = _T_6 ? _io_in_ready_T_1 : {{1'd0}, _GEN_72}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 125:21 90:55]
  wire [2:0] _GEN_84 = _T_6 ? _io_out_valid_T_4 : 3'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 126:22 90:55]
  wire  _GEN_85 = _T_6 ? io_in_finished & litcount == io_in_valid & _io_out_finished_T_5 : _GEN_74; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 129:25 90:55]
  wire [8:0] _GEN_88 = _T_6 ? matchLength : _GEN_77; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:24 90:55]
  wire  _GEN_90 = io_in_finished & io_in_valid == 3'h0 | _GEN_85; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 86:51 87:25]
  wire [2:0] _GEN_96 = io_in_finished & io_in_valid == 3'h0 ? 3'h0 : _GEN_83; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 15:15 86:51]
  wire [2:0] _GEN_97 = io_in_finished & io_in_valid == 3'h0 ? 3'h0 : _GEN_84; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 16:16 86:51]
  wire [8:0] _GEN_99 = io_in_finished & io_in_valid == 3'h0 ? matchLength : _GEN_88; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 71:24 86:51]
  wire  _T_23 = 2'h1 == state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  wire [7:0] _GEN_212 = {{1'd0}, matchAddress}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:37]
  wire [8:0] _bufIdx_T = _GEN_212 + camIndex; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:37]
  wire [9:0] bufIdx = _bufIdx_T + 9'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:49]
  wire [7:0] _GEN_104 = camBuffer_io_out_bits_0_MPORT_data; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 178:63 181:30]
  wire  _T_25 = matchAddress < 7'h7f; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 178:27]
  wire [9:0] bufIdx_1 = _bufIdx_T + 9'h81; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:49]
  wire [7:0] _GEN_108 = matchAddress < 7'h7f ? camBuffer_io_out_bits_1_MPORT_data : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 178:63 181:30 188:32]
  wire  _T_26 = matchAddress < 7'h7e; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 178:27]
  wire [9:0] bufIdx_2 = _bufIdx_T + 9'h82; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:49]
  wire [6:0] _io_out_bits_2_T_3 = matchAddress + 7'h2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 189:61]
  wire [7:0] _GEN_216 = {{1'd0}, _io_out_bits_2_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 190:25]
  wire [7:0] _io_out_bits_2_T_5 = _GEN_216 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 190:25]
  wire [7:0] _GEN_110 = _io_out_bits_2_T_5[0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 188:{32,32}]
  wire [7:0] _GEN_114 = matchAddress < 7'h7e ? camBuffer_io_out_bits_2_MPORT_data : _GEN_110; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 178:63 181:30 188:32]
  wire  _T_27 = matchAddress < 7'h7d; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 178:27]
  wire [9:0] bufIdx_3 = _bufIdx_T + 9'h83; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 179:49]
  wire [6:0] _io_out_bits_3_T_3 = matchAddress + 7'h3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 189:61]
  wire [7:0] _GEN_218 = {{1'd0}, _io_out_bits_3_T_3}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 190:25]
  wire [7:0] _io_out_bits_3_T_5 = _GEN_218 - 8'h80; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 190:25]
  wire [7:0] _GEN_116 = 2'h1 == _io_out_bits_3_T_5[1:0] ? io_out_bits_1 : io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 188:{32,32}]
  wire [7:0] _GEN_117 = 2'h2 == _io_out_bits_3_T_5[1:0] ? io_out_bits_2 : _GEN_116; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 188:{32,32}]
  wire [7:0] _GEN_121 = matchAddress < 7'h7d ? camBuffer_io_out_bits_3_MPORT_data : _GEN_117; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 178:63 181:30 188:32]
  wire [9:0] whole = matchLength + 9'hff; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 209:35]
  wire [9:0] _io_out_valid_T_6 = whole < 10'h4 ? whole : 10'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 234:35]
  wire [9:0] _GEN_219 = {{7'd0}, io_out_ready}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 240:29]
  wire [9:0] _matchLength_T_3 = whole - _GEN_219; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 244:34]
  wire [9:0] _GEN_127 = _GEN_219 < whole ? _matchLength_T_3 : 10'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 240:38 244:25]
  wire [9:0] whole_1 = {{1'd0}, matchLength}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 209:35]
  wire [9:0] _GEN_221 = {{2'd0}, io_in_bits_0}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 215:34]
  wire [10:0] outvalid = whole_1 + _GEN_221; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 215:34]
  wire [10:0] _io_out_valid_T_8 = outvalid < 11'h4 ? outvalid : 11'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 216:38]
  wire [10:0] _GEN_222 = {{8'd0}, io_out_ready}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 218:37]
  wire [10:0] _matchLength_T_5 = outvalid - _GEN_222; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 218:37]
  wire [1:0] _GEN_130 = _GEN_222 >= outvalid ? 2'h0 : 2'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 220:44 223:21]
  wire  _io_out_finished_T_7 = io_in_valid == 3'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 228:27]
  wire  _io_out_finished_T_8 = io_in_finished & _io_out_finished_T_7; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 227:47]
  wire  _io_out_finished_T_9 = outvalid <= 11'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 229:24]
  wire  _io_out_finished_T_10 = _io_out_finished_T_8 & _io_out_finished_T_9; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 228:45]
  wire [10:0] _GEN_133 = ~(&io_in_bits_0) ? _io_out_valid_T_8 : {{1'd0}, _io_out_valid_T_6}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 212:41 216:26]
  wire [10:0] _GEN_135 = ~(&io_in_bits_0) ? _matchLength_T_5 : {{1'd0}, _GEN_127}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 212:41]
  wire  _GEN_136 = ~(&io_in_bits_0) ? 1'h0 : 1'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 212:41]
  wire [1:0] _GEN_137 = ~(&io_in_bits_0) ? _GEN_130 : 2'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 212:41]
  wire  _GEN_138 = ~(&io_in_bits_0) & _io_out_finished_T_10; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 18:19 212:41 227:29]
  wire [9:0] _io_out_valid_T_10 = whole_1 < 10'h4 ? whole_1 : 10'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 234:35]
  wire [10:0] _GEN_139 = _litcount_T_4 ? {{1'd0}, _io_out_valid_T_10} : _GEN_133; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:68 234:26]
  wire [10:0] _GEN_140 = _litcount_T_4 ? 11'h0 : _GEN_135; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:68 235:25]
  wire  _GEN_141 = _litcount_T_4 | _GEN_136; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:68 236:27]
  wire [1:0] _GEN_142 = _litcount_T_4 ? 2'h1 : _GEN_137; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 231:68 237:19]
  wire [9:0] _matchLength_T_7 = whole_1 - _GEN_219; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 244:34]
  wire  _GEN_143 = _GEN_219 < whole_1 ? 1'h0 : 1'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 240:38 243:25]
  wire [10:0] _GEN_144 = _GEN_219 < whole_1 ? {{1'd0}, _matchLength_T_7} : _GEN_140; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 240:38 244:25]
  wire  _GEN_145 = _GEN_219 < whole_1 | _GEN_141; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 240:38 245:27]
  wire [1:0] _GEN_146 = _GEN_219 < whole_1 ? 2'h1 : _GEN_142; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 240:38 246:19]
  wire [8:0] _io_out_valid_T_12 = matchLength < 9'h4 ? matchLength : 9'h4; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 251:37]
  wire [8:0] _GEN_226 = {{6'd0}, io_out_ready}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 253:36]
  wire [8:0] _matchLength_T_9 = matchLength - _GEN_226; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 253:36]
  wire [1:0] _GEN_147 = _GEN_226 >= matchLength ? 2'h0 : state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 254:43 255:17 82:22]
  wire [10:0] _GEN_150 = matchContinue ? _GEN_139 : {{2'd0}, _io_out_valid_T_12}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 193:27 251:22]
  wire [10:0] _GEN_151 = matchContinue ? _GEN_144 : {{2'd0}, _matchLength_T_9}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 193:27]
  wire  _GEN_154 = matchContinue & _GEN_143; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 193:27 252:21]
  wire  _GEN_155 = matchContinue & _GEN_138; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 18:19 193:27]
  wire  _GEN_163 = 2'h1 == state & _T_25; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17 23:22]
  wire  _GEN_167 = 2'h1 == state & _T_26; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17 23:22]
  wire  _GEN_171 = 2'h1 == state & _T_27; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17 23:22]
  wire [10:0] _GEN_173 = 2'h1 == state ? _GEN_150 : 11'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 16:16 84:17]
  wire [10:0] _GEN_174 = 2'h1 == state ? _GEN_151 : {{2'd0}, matchLength}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17 71:24]
  wire  _GEN_177 = 2'h1 == state & _GEN_154; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 15:15 84:17]
  wire  _GEN_178 = 2'h1 == state ? _GEN_155 : 2'h2 == state; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  wire [10:0] _GEN_186 = 2'h0 == state ? {{8'd0}, _GEN_97} : _GEN_173; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  wire [10:0] _GEN_188 = 2'h0 == state ? {{2'd0}, _GEN_99} : _GEN_174; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  wire [8:0] _GEN_228 = reset ? 9'h0 : _GEN_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 30:{27,27}]
  assign camBuffer_io_out_bits_0_MPORT_en = _T_1 ? 1'h0 : _T_23;
  assign camBuffer_io_out_bits_0_MPORT_addr = bufIdx[7:0];
  assign camBuffer_io_out_bits_0_MPORT_data = camBuffer[camBuffer_io_out_bits_0_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_1_MPORT_en = _T_1 ? 1'h0 : _GEN_163;
  assign camBuffer_io_out_bits_1_MPORT_addr = bufIdx_1[7:0];
  assign camBuffer_io_out_bits_1_MPORT_data = camBuffer[camBuffer_io_out_bits_1_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_2_MPORT_en = _T_1 ? 1'h0 : _GEN_167;
  assign camBuffer_io_out_bits_2_MPORT_addr = bufIdx_2[7:0];
  assign camBuffer_io_out_bits_2_MPORT_data = camBuffer[camBuffer_io_out_bits_2_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_io_out_bits_3_MPORT_en = _T_1 ? 1'h0 : _GEN_171;
  assign camBuffer_io_out_bits_3_MPORT_addr = bufIdx_3[7:0];
  assign camBuffer_io_out_bits_3_MPORT_data = camBuffer[camBuffer_io_out_bits_3_MPORT_addr]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 23:22]
  assign camBuffer_MPORT_data = camWriteData_0;
  assign camBuffer_MPORT_addr = camWriteAddr_0;
  assign camBuffer_MPORT_mask = 1'h1;
  assign camBuffer_MPORT_en = camWriteEn_0;
  assign camBuffer_MPORT_1_data = camWriteData_1;
  assign camBuffer_MPORT_1_addr = camWriteAddr_1;
  assign camBuffer_MPORT_1_mask = 1'h1;
  assign camBuffer_MPORT_1_en = camWriteEn_1;
  assign camBuffer_MPORT_2_data = camWriteData_2;
  assign camBuffer_MPORT_2_addr = camWriteAddr_2;
  assign camBuffer_MPORT_2_mask = 1'h1;
  assign camBuffer_MPORT_2_en = camWriteEn_2;
  assign camBuffer_MPORT_3_data = camWriteData_3;
  assign camBuffer_MPORT_3_addr = camWriteAddr_3;
  assign camBuffer_MPORT_3_mask = 1'h1;
  assign camBuffer_MPORT_3_en = camWriteEn_3;
  assign io_in_ready = 2'h0 == state ? _GEN_96 : {{2'd0}, _GEN_177}; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  assign io_out_valid = _GEN_186[2:0];
  assign io_out_bits_0 = 2'h0 == state ? _GEN_49 : _GEN_104; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  assign io_out_bits_1 = 2'h0 == state ? _GEN_53 : _GEN_108; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  assign io_out_bits_2 = 2'h0 == state ? _GEN_57 : _GEN_114; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  assign io_out_bits_3 = 2'h0 == state ? _GEN_61 : _GEN_121; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
  assign io_out_finished = 2'h0 == state ? _GEN_90 : _GEN_178; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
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
    if (reset) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 25:25]
      camIndex <= 8'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 25:25]
    end else begin
      camIndex <= _camIndex_T_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 34:12]
    end
    histCount <= _GEN_228[7:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 30:{27,27}]
    camWriteAddr_0 <= _camWriteAddr_0_T[7:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 56:19]
    camWriteAddr_1 <= camIndex + 8'h1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 56:19]
    camWriteAddr_2 <= camIndex + 8'h2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 56:19]
    camWriteAddr_3 <= camIndex + 8'h3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 56:19]
    camWriteData_0 <= io_out_bits_0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 60:25]
    camWriteData_1 <= io_out_bits_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 60:25]
    camWriteData_2 <= io_out_bits_2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 60:25]
    camWriteData_3 <= io_out_bits_3; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 60:25]
    camWriteEn_0 <= 3'h0 < newHistoryCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 53:34]
    camWriteEn_1 <= 3'h1 < newHistoryCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 53:34]
    camWriteEn_2 <= 3'h2 < newHistoryCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 53:34]
    camWriteEn_3 <= 3'h3 < newHistoryCount; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 53:34]
    matchLength <= _GEN_188[8:0];
    if (2'h0 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
      if (!(io_in_finished & io_in_valid == 3'h0)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 86:51]
        if (!(_T_6)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 90:55]
          if (!(io_in_valid < 3'h3)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 132:59]
            matchAddress <= _matchAddress_T[6:0]; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 158:22]
          end
        end
      end
    end
    if (2'h0 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
      if (!(io_in_finished & io_in_valid == 3'h0)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 86:51]
        if (!(_T_6)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 90:55]
          if (!(io_in_valid < 3'h3)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 132:59]
            matchContinue <= _matchContinue_T_1; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 163:23]
          end
        end
      end
    end else if (2'h1 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
      if (matchContinue) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 193:27]
        matchContinue <= _GEN_145;
      end
    end
    if (reset) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 82:22]
      state <= 2'h0; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 82:22]
    end else if (2'h0 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
      if (io_in_finished & io_in_valid == 3'h0) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 86:51]
        state <= 2'h2; // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 88:15]
      end else if (!(_T_6)) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 90:55]
        state <= _GEN_75;
      end
    end else if (2'h1 == state) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 84:17]
      if (matchContinue) begin // @[src/main/scala/edu/vt/cs/hardware_compressor/lz/LZDecompressor.scala 193:27]
        state <= _GEN_146;
      end else begin
        state <= _GEN_147;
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
  camWriteAddr_0 = _RAND_3[7:0];
  _RAND_4 = {1{`RANDOM}};
  camWriteAddr_1 = _RAND_4[7:0];
  _RAND_5 = {1{`RANDOM}};
  camWriteAddr_2 = _RAND_5[7:0];
  _RAND_6 = {1{`RANDOM}};
  camWriteAddr_3 = _RAND_6[7:0];
  _RAND_7 = {1{`RANDOM}};
  camWriteData_0 = _RAND_7[7:0];
  _RAND_8 = {1{`RANDOM}};
  camWriteData_1 = _RAND_8[7:0];
  _RAND_9 = {1{`RANDOM}};
  camWriteData_2 = _RAND_9[7:0];
  _RAND_10 = {1{`RANDOM}};
  camWriteData_3 = _RAND_10[7:0];
  _RAND_11 = {1{`RANDOM}};
  camWriteEn_0 = _RAND_11[0:0];
  _RAND_12 = {1{`RANDOM}};
  camWriteEn_1 = _RAND_12[0:0];
  _RAND_13 = {1{`RANDOM}};
  camWriteEn_2 = _RAND_13[0:0];
  _RAND_14 = {1{`RANDOM}};
  camWriteEn_3 = _RAND_14[0:0];
  _RAND_15 = {1{`RANDOM}};
  matchLength = _RAND_15[8:0];
  _RAND_16 = {1{`RANDOM}};
  matchAddress = _RAND_16[6:0];
  _RAND_17 = {1{`RANDOM}};
  matchContinue = _RAND_17[0:0];
  _RAND_18 = {1{`RANDOM}};
  state = _RAND_18[1:0];
`endif // RANDOMIZE_REG_INIT
  `endif // RANDOMIZE
end // initial
`ifdef FIRRTL_AFTER_INITIAL
`FIRRTL_AFTER_INITIAL
`endif
`endif // SYNTHESIS
endmodule
