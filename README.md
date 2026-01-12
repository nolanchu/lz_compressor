# LZ Compressor - SystemVerilog Implementation

Hardware LZ compressor with timing-optimized match tracker and Chisel-based decompressor.

## Quick Start

### Compile and Test
```bash
# Compile with VCS
vcs -full64 -sverilog -timescale=1ns/1ps -f filelist.f lz_file_tb.sv -top lz_file_tb -o simv

# Run validation (generated patterns)
python3 validate.py --num-pages 10

# Run with real benchmark data
python3 validate.py --data-file dacapo_avrora_rand1k --num-pages 100

# Quick test
python3 validate.py --quick
```

### Configuration Modes

Three configurations optimize for compile time vs compression quality:

| Config | CAM_SIZE |
|--------|----------|
| **small** | 128 | 
| **medium** | 256 |
| **large** | 1016 |

Switch configs:
```bash
./switch_config.sh small  
./switch_config.sh medium 
./switch_config.sh large  
```

### End-to-End Testing with Decompressor

The project includes a Chisel-based decompressor that works with the SystemVerilog compressor:

```bash
# Run end-to-end compressor→decompressor test
./run_chisel_e2e_test.sh

# Regenerate decompressor Verilog (after config changes)
cd chisel_decompressor
./generate_verilog.sh ../configs/lz_medium.csv

# Or use switch_config with auto-regeneration
./switch_config.sh medium --regen-decomp
```

**Note**: After changing configs (small/medium/large), regenerate the decompressor to ensure parameter alignment between compressor and decompressor.

### Timing Analysis

Quartus timing analysis for end-to-end design (compressor + decompressor):

```bash
cd quartus_timing
./run_timing.sh full      # Full synthesis and timing
./run_timing.sh report    # View timing summary
```

The Quartus project uses `lz_e2e_top` as the top-level module, which integrates compressor → adapter → decompressor.

## Architecture

```
Input → Match Tracker → Encoder → FIFO → Output
            ↓
        History Buffer
```

## Core Files

| File | Description |
|------|-------------|
| `lz_pkg.sv` | Parameters (edit configs/ instead for presets) |
| `lz_match_tracker.sv` | CAM-like match finding with RLE support |
| `lz_encoder.sv` | Match/literal encoding with escape handling |
| `lz_compressor.sv` | Top-level compressor integration |
| `LZDecompressor.v` | Chisel-generated decompressor |
| `lz_e2e_top.sv` | E2E top-level (in quartus_timing/) |

## Encoding Format

**3-byte header** (for CAM_SIZE=1016):
```
Byte 0: ESCAPE_CHAR (0x67)
Byte 1: [confirm:1][addr[9:3]:7]
Byte 2: [addr[2:0]:3][length[4:0]:5]
```

Length continuation: If length field = 31, continuation bytes follow (0xFF = add 255).

## Test Data Patterns

Validation script tests various compression scenarios:

| Pattern | Expected Compression |
|---------|---------------------|
| zeros/ones | Excellent (~0.002) |
| sequential | None (~1.0) |
| random | Minimal (~1.001) |
| pattern_ABCD | Good (~0.005) |
| text_like | Moderate (~0.49) |

## Parameters (lz_pkg.sv)

Main configurable parameters:
- `CAM_SIZE`: History window size (128/256/1016)
- `MIN_MATCH_LEN`: Minimum match length (4)
- `MAX_MATCH_LEN`: Maximum match length (4095)
- `RLE_MAX_PERIOD`: Max period for RLE detection (32)
- `ESCAPE_CHAR`: Escape character (0x67 = 'g')

**Note**: When modifying parameters, update both `lz_pkg.sv` and the corresponding Chisel config CSV file, then regenerate the decompressor.
