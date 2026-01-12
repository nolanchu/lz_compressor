# Chisel Decompressor Integration

This document describes how to verify the SystemVerilog LZ compressor against the Chisel LZ decompressor.

## Overview

The test flow is:
1. **Input data** → **SV Compressor** → **Adapter** → **Chisel Decompressor** → **Output collector** → **Verification**

The adapter converts between the single-byte interface of the SV compressor and the multi-byte interface expected by the Chisel decompressor.

## Prerequisites

### For Chisel Verilog Generation
- **Java JDK 8+** - Required for Scala/sbt
- **sbt** (Scala Build Tool) - Compiles Chisel to Verilog

Installation:
```bash
# macOS
brew install openjdk sbt

# Ubuntu/Debian
sudo apt-get install default-jdk
echo "deb https://repo.scala-sbt.org/scalasbt/debian all main" | sudo tee /etc/apt/sources.list.d/sbt.list
curl -sL "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x2EE0EA64E40A89B84B2DF73499E82A75642AC823" | sudo apt-key add
sudo apt-get update && sudo apt-get install sbt
```

### For Simulation
- **VCS** - Synopsys VCS simulator (or modify scripts for your simulator)

## Quick Start

### Step 1: Generate Verilog from Chisel

```bash
cd chisel_decompressor
./generate_verilog.sh
```

This will:
- Compile the Chisel source code
- Generate `LZDecompressor.v` in the parent directory
- Print the configuration parameters for verification

Expected output:
```
==========================================
Generating Verilog from Chisel
==========================================
Running sbt to generate Verilog...

camBufSize = 1024
camCharsIn = 11
camCharsPerCycle = 8
camLookahead = 3
camSize = 1016
characterBits = 8
...

==========================================
Verilog generation complete!
Generated file: .../LZDecompressor.v
==========================================
```

### Step 2: Run End-to-End Test

```bash
cd ..  # Back to project root
./run_chisel_e2e_test.sh --pattern 4 --size 1024
```

Test pattern options:
- `1` - All zeros (high compression)
- `2` - Sequential bytes 0-255 repeating
- `3` - Random bytes
- `4` - Repeating "ABCD" pattern (good for testing back-references)
- `5` - Escape character heavy (tests literal escaping)
- `6` - Text-like content (letters and spaces)

### Step 3: Test with Real Data

```bash
# Test with the avrora benchmark data
./run_chisel_e2e_test.sh --input dacapo_avrora_rand1k --size 4096

# Test with custom file and save output
./run_chisel_e2e_test.sh --input mydata.bin --output decompressed.bin
```

## File Structure

```
lz_systemverilog_project/
├── chisel_decompressor/           # Chisel project
│   ├── build.sbt                  # sbt build configuration
│   ├── project/
│   │   ├── build.properties       # sbt version
│   │   └── plugins.sbt            # sbt plugins
│   ├── configFiles/
│   │   └── lz.csv                 # LZ parameters (must match SV!)
│   ├── generate_verilog.sh        # Script to generate Verilog
│   └── src/main/scala/
│       └── edu/vt/cs/hardware_compressor/
│           ├── GenVerilog.scala   # Verilog generator
│           ├── lz/
│           │   ├── Parameters.scala      # LZ parameters
│           │   └── LZDecompressor.scala  # Chisel decompressor
│           └── util/
│               ├── StreamBundle.scala    # Multi-byte stream interface
│               └── WidthOps.scala        # Bit-width utilities
│
├── LZDecompressor.v               # Generated Verilog (after Step 1)
├── lz_decomp_adapter.sv           # Single→multi byte adapter
├── lz_decompressor_wrapper.sv     # Wrapper for Chisel module
├── lz_decomp_output_collector.sv  # Output collection
├── lz_e2e_chisel_tb.sv            # End-to-end testbench
├── filelist_chisel_e2e.f          # Filelist for VCS
├── run_chisel_e2e_test.sh         # Test runner script
└── CHISEL_INTEGRATION.md          # This file
```

## Parameter Matching

**Critical**: The SV and Chisel parameters must match!

| Parameter | SV (lz_pkg.sv) | Chisel (lz.csv) |
|-----------|----------------|-----------------|
| CAM Size | `CAM_SIZE = 1016` | `camSize,1016` |
| Character Bits | `CHAR_BITS = 8` | `characterBits,8` |
| Min Match Length | `MIN_MATCH_LEN = 4` | `minCharsToEncode,4` |
| Max Match Length | `MAX_MATCH_LEN = 4095` | `maxCharsToEncode,4095` |
| Escape Character | `ESCAPE_CHAR = 8'h67` | `escapeCharacter,103` |

The derived parameters are computed identically in both implementations.

## Interface Details

### SV Compressor Output
```systemverilog
output logic                 out_valid,  // Single byte valid
input  logic                 out_ready,  // Ready to accept
output logic [7:0]           out_data,   // Single byte
output logic                 out_last    // Last byte in stream
```

### Chisel Decompressor Input (after adapter)
```systemverilog
input  logic [3:0] io_in_valid,      // Count of valid bytes (0-8)
output logic [3:0] io_in_ready,      // Count of bytes accepted
input  logic [7:0] io_in_bits_0,     // Byte 0
input  logic [7:0] io_in_bits_1,     // Byte 1
...
input  logic [7:0] io_in_bits_7,     // Byte 7
input  logic       io_in_finished    // End of compressed stream
```

### Chisel Decompressor Output
```systemverilog
output logic [3:0] io_out_valid,     // Count of valid bytes (0-8)
input  logic [3:0] io_out_ready,     // Count of bytes we can accept
output logic [7:0] io_out_bits_0,    // Decompressed byte 0
...
output logic [7:0] io_out_bits_7,    // Decompressed byte 7
output logic       io_out_finished   // End of decompressed stream
```

## Troubleshooting

### "LZDecompressor.v not found"
Run `./generate_verilog.sh` in the `chisel_decompressor` directory first.

### sbt download errors
sbt downloads dependencies on first run. Ensure you have internet access and try again.

### Verification failures
1. Check that parameters match between SV and Chisel
2. Enable waveforms: `./run_chisel_e2e_test.sh --pattern 4 --size 64 --waves`
3. View with: `gtkwave lz_e2e_chisel.vcd`

### Timeout errors
Increase the timeout in `lz_e2e_chisel_tb.sv` if testing very large inputs.

## Manual Compilation (without scripts)

```bash
# Generate Verilog
cd chisel_decompressor
sbt "runMain edu.vt.cs.hardware_compressor.GenVerilog \
    --compression LZ \
    --config configFiles/lz.csv \
    --gen-decompressor \
    -- --target-dir .."

# Compile with VCS
cd ..
vcs -full64 -sverilog -timescale=1ns/1ps \
    -f filelist_chisel_e2e.f \
    -top lz_e2e_chisel_tb \
    -o simv_chisel_e2e

# Run
./simv_chisel_e2e +pattern=4 +size=1024
```

## Extending the Tests

To add new test patterns, edit `lz_e2e_chisel_tb.sv`:
```systemverilog
task generate_test_pattern(int pattern, int size);
    case (pattern)
        // Add new patterns here
        7: begin // Your custom pattern
            for (int i = 0; i < size; i++) begin
                input_data[i] = your_pattern_logic;
            end
        end
    endcase
endtask
```
