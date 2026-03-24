# LZ SystemVerilog Project

This directory is the active compressor/decompressor work area.

Current working assumptions:
- `lz_pkg.sv` and `chisel_decompressor/configFiles/lz.csv` are on the `small` config (`CAM_SIZE=128`).
- The generated decompressor in [`LZDecompressor.v`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/LZDecompressor.v) is the active `4-byte in / 4-byte out` version.
- The timing focus is the full compressor -> adapter -> decompressor path at 300 MHz.

## Active Flow

### 1. Regenerate after config changes
```bash
./switch_config.sh small --regen-decomp
```

### 2. Compressor-only correctness
```bash
./compile_and_validate.sh
python3 validate.py --sv-dir . --work-dir /tmp/lz_full --page-size 4096 --num-pages 16
python3 validate.py --sv-dir . --work-dir /tmp/lz_file --page-size 4096 --num-pages 16 --data-file dacapo_avrora_rand1k
```

### 3. End-to-end correctness with the Chisel decompressor
```bash
vcs -full64 -sverilog -timescale=1ns/1ps \
    -f filelist_chisel_e2e.f \
    -top lz_e2e_chisel_tb \
    -o simv_chisel_e2e \
    +lint=all

./simv_chisel_e2e +pattern=1 +size=4096
./simv_chisel_e2e +pattern=4 +size=4096
./simv_chisel_e2e +pattern=5 +size=4096
./simv_chisel_e2e +input=dacapo_avrora_rand1k +size=4096
```

### 4. Timing
```bash
cd quartus_timing
./run_timing.sh full --top=e2e
./run_timing.sh report
quartus_sta lz_timing --report_script=critical_paths.tcl
```

## Files That Matter

- [`lz_compressor.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_compressor.sv): active compressor top
- [`lz_match_tracker.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_match_tracker.sv): active match tracker
- [`LZDecompressor.v`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/LZDecompressor.v): generated `4x4` decompressor
- [`lz_decomp_adapter.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_decomp_adapter.sv): compressor-byte-stream to decompressor bundle adapter
- [`lz_decompressor_wrapper.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_decompressor_wrapper.sv): wrapper around the generated Verilog
- [`lz_e2e_chisel_tb.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/lz_e2e_chisel_tb.sv): active end-to-end testbench
- [`validate.py`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/validate.py): compressor output checked against the Python decoder
- [`quartus_timing/lz_e2e_top.sv`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/quartus_timing/lz_e2e_top.sv): active Quartus timing top
- [`VERIFICATION_CHECKLIST.md`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/VERIFICATION_CHECKLIST.md): remote command batches for VCS and Quartus

## Notes

- The decompressor is no longer the older `8-byte` interface. Any doc or integration that still assumes `io_in_bits_4..7` or `io_out_bits_4..7` is stale.
- The broader CMMU integration currently lives under [`hardware_test_design/common/CMMU`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU).
