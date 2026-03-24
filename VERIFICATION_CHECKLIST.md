# Verification Checklist

This file is the command sheet for the remote VCS and Quartus machines.

Important:
- `cmmu_cxl` and `lz_systemverilog_project` are separate git repos in the current workspace layout.
- Pull both before running anything.

## 1. Sync State

```bash
cd /path/to/cmmu_cxl
git status --short
git pull
git rev-parse --short HEAD

git -C lz_systemverilog_project status --short
git -C lz_systemverilog_project pull
git -C lz_systemverilog_project rev-parse --short HEAD
```

## 2. VCS Machine: Regenerate The Active Small Decompressor

```bash
cd /path/to/cmmu_cxl/lz_systemverilog_project
./switch_config.sh small --regen-decomp
sed -n '1,20p' LZDecompressor.v
```

Expected:
- `lz_pkg.sv` shows `CAM_SIZE = 128`
- `lz.csv` shows `decompressorCharsIn,4` and `decompressorCharsOut,4`
- `LZDecompressor.v` starts with `io_in_valid[2:0]` and `io_out_valid[2:0]`

## 3. VCS Machine: Compressor-Only Correctness

```bash
cd /path/to/cmmu_cxl/lz_systemverilog_project
vcs -full64 -sverilog -timescale=1ns/1ps \
    -f filelist.f lz_file_tb.sv \
    -top lz_file_tb \
    -o simv \
    -q

python3 validate.py --quick --sv-dir . --work-dir /tmp/lz_quick
python3 validate.py --sv-dir . --work-dir /tmp/lz_full --page-size 4096 --num-pages 16
python3 validate.py --sv-dir . --work-dir /tmp/lz_file --page-size 4096 --num-pages 16 --data-file dacapo_avrora_rand1k
```

Paste back:
- the `Results:` line
- any failing test names
- the throughput summary

## 4. VCS Machine: End-to-End Compressor -> Decompressor Correctness

```bash
cd /path/to/cmmu_cxl/lz_systemverilog_project
vcs -full64 -sverilog -timescale=1ns/1ps \
    -f filelist_chisel_e2e.f \
    -top lz_e2e_chisel_tb \
    -o simv_chisel_e2e \
    +lint=all

./simv_chisel_e2e +pattern=1 +size=4096
./simv_chisel_e2e +pattern=2 +size=4096
./simv_chisel_e2e +pattern=3 +size=4096
./simv_chisel_e2e +pattern=4 +size=4096
./simv_chisel_e2e +pattern=5 +size=4096
./simv_chisel_e2e +pattern=6 +size=4096
./simv_chisel_e2e +input=dacapo_avrora_rand1k +size=4096
```

Paste back:
- whether each run prints `PASS`
- any mismatch byte index
- any VCS width or lint warnings

## 5. Quartus Machine: Local LZ Timing Top

```bash
cd /path/to/cmmu_cxl/lz_systemverilog_project
./switch_config.sh small

cd quartus_timing
./run_timing.sh clean
./run_timing.sh full --top=e2e
./run_timing.sh report
quartus_sta lz_timing --report_script=critical_paths.tcl
```

Paste back:
- the `Fmax Summary`
- the worst setup slack
- the first 2-3 critical paths

## 6. Quartus Machine: CMMU Integration Smoke Check

This is the first check that Kevin's broader tree still elaborates after the `4-byte` decompressor swap.

```bash
cd /path/to/cmmu_cxl/hardware_test_design
quartus_syn --read_settings_files=on --write_settings_files=off cxltyp3_memexp_ddr4_top
```

Paste back:
- whether `quartus_syn` succeeds
- any width mismatch, missing pin, or duplicate module errors

## 7. Quartus Machine: Full CMMU Compile If The Smoke Check Passes

```bash
cd /path/to/cmmu_cxl/hardware_test_design
quartus_fit --read_settings_files=on --write_settings_files=off cxltyp3_memexp_ddr4_top
quartus_sta cxltyp3_memexp_ddr4_top
```

Paste back:
- worst setup slack
- the failing endpoint names if timing does not meet target

## 8. Files To Watch During Integration

- [`hardware_test_design/common/CMMU/rtl/CMMU_decompressor.sv`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU/rtl/CMMU_decompressor.sv)
- [`hardware_test_design/common/CMMU/codec/LZDecompressor_small.v`](/Users/nolanchu/Documents/cmmu_cxl/hardware_test_design/common/CMMU/codec/LZDecompressor_small.v)
- [`lz_systemverilog_project/LZDecompressor.v`](/Users/nolanchu/Documents/cmmu_cxl/lz_systemverilog_project/LZDecompressor.v)
