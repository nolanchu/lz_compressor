# Chisel Decompressor Integration

This project now uses the `4-byte in / 4-byte out` Chisel decompressor.

## Active Interface

```systemverilog
input  logic [2:0] io_in_valid;
output logic [2:0] io_in_ready;
input  logic [7:0] io_in_bits_0;
input  logic [7:0] io_in_bits_1;
input  logic [7:0] io_in_bits_2;
input  logic [7:0] io_in_bits_3;
input  logic       io_in_finished;

output logic [2:0] io_out_valid;
input  logic [2:0] io_out_ready;
output logic [7:0] io_out_bits_0;
output logic [7:0] io_out_bits_1;
output logic [7:0] io_out_bits_2;
output logic [7:0] io_out_bits_3;
output logic       io_out_finished;
```

## Local SV Integration

The active end-to-end path is:

1. [`lz_compressor.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_compressor.sv)
2. [`lz_decomp_adapter.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_decomp_adapter.sv)
3. [`lz_decompressor_wrapper.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_decompressor_wrapper.sv)
4. [`lz_decomp_output_collector.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_decomp_output_collector.sv)
5. [`lz_e2e_chisel_tb.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_e2e_chisel_tb.sv)

## Kevin / CMMU Integration

The current CMMU-side integration points are:

- [`hardware_test_design/common/CMMU/codec/LZDecompressor_small.v`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU/codec/LZDecompressor_small.v)
- [`hardware_test_design/common/CMMU/rtl/CMMU_decompressor.sv`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU/rtl/CMMU_decompressor.sv)
- [`hardware_test_design/common/CMMU/decomp_input_aligner.sv`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU/decomp_input_aligner.sv)
- [`hardware_test_design/common/CMMU/decomp_output_collector.sv`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU/decomp_output_collector.sv)

The CMMU helpers still expose wider byte-count/data ports. The adaptation is handled in [`hardware_test_design/common/CMMU/rtl/CMMU_decompressor.sv`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU/rtl/CMMU_decompressor.sv) by:

- clamping helper counts to the new `0..4` decompressor interface
- zero-extending the decompressor output back into the existing collector path
- delaying `io_in_finished` until the final narrowed beat

## Verification

Use [`VERIFICATION_CHECKLIST.md`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/VERIFICATION_CHECKLIST.md) for the exact remote command batches.
