# Quartus Timing Analysis Guide

This directory contains Quartus project files and scripts for **aggressive timing optimization and analysis** of the LZ compressor/decompressor hardware.

## Quick Start

```bash
cd quartus_timing

# 1. Quick Fmax estimate (~5-10 min)
./run_timing.sh estimate --top=compressor

# 2. Full accurate timing analysis (~30-60 min)
./run_timing.sh full --top=compressor

# 3. View timing summary
./run_timing.sh report
```

## Commands

### Basic Modes

| Command | Description | Time | Accuracy |
|---------|-------------|------|----------|
| `synth` | Elaboration check only | ~5-10 min | N/A |
| `estimate` | Quick Fmax from synthesis | ~5-10 min | ±20% |
| `fit` | Place & Route (no STA) | ~20-30 min | N/A |
| `full` | Complete with timing analysis | ~30-60 min | High |
| `sta` | Re-run timing on existing fit | ~2-5 min | High |
| `report` | Display timing summary | Instant | N/A |

### Top-Level Selection

```bash
# Compressor only (faster, simpler)
./run_timing.sh full --top=compressor

# End-to-end pipeline (compressor + decompressor)
./run_timing.sh full --top=e2e
```

## Timing Optimization Settings

The `lz_timing.qsf` file includes **aggressive timing optimizations**:

### Synthesis
- `OPTIMIZATION_MODE = AGGRESSIVE PERFORMANCE`
- `SYNTH_TIMING_DRIVEN_SYNTHESIS = ON`
- `ALLOW_REGISTER_RETIMING = ON`
- `MUX_RESTRUCTURE = ON`

### Physical Synthesis
- `PHYSICAL_SYNTHESIS_COMBO_LOGIC = ON`
- `PHYSICAL_SYNTHESIS_REGISTER_DUPLICATION = ON`
- `PHYSICAL_SYNTHESIS_REGISTER_RETIMING = ON`
- `PHYSICAL_SYNTHESIS_EFFORT = EXTRA`

### Place & Route
- `PLACEMENT_EFFORT_MULTIPLIER = 4.0`
- `ROUTER_TIMING_OPTIMIZATION_LEVEL = MAXIMUM`
- `OPTIMIZE_HOLD_TIMING = ALL PATHS`
- `OPTIMIZE_MULTI_CORNER_TIMING = ON`

## Detailed Timing Analysis

After running `full` or `sta`, generate detailed reports:

### Critical Path Analysis
```bash
quartus_sta lz_timing --report_script=critical_paths.tcl
```

**Outputs:**
- `output_files/critical_paths_setup.txt` - Top 10 setup-limiting paths
- `output_files/critical_paths_hold.txt` - Top 10 hold violations
- `output_files/datapath_delays.txt` - Longest combinational paths
- `output_files/fmax_summary.txt` - Fmax per clock domain

### Slack Distribution
```bash
quartus_sta lz_timing --report_script=slack_histogram.tcl
```

**Outputs:**
- Slack histogram (timing margin distribution)
- Minimum pulse width violations
- Unconstrained path warnings

## Configuration Testing

Test different CAM sizes to find Fmax sweet spot:

```bash
# Small config (CAM_SIZE=128)
../switch_config.sh small
./run_timing.sh full --top=compressor

# Medium config (CAM_SIZE=256)
../switch_config.sh medium
./run_timing.sh full --top=compressor

# Large config (CAM_SIZE=1016)
../switch_config.sh large
./run_timing.sh full --top=compressor
```

## Interpreting Results

### Setup Slack (Fmax)
- **Positive slack** = Timing MET, can run faster
- **Negative slack** = Timing FAIL, must reduce clock frequency
- **Zero slack** = Exactly at limit

Example:
```
; Fmax Summary                 ;
Clock Name    | Fmax      | Restricted Fmax | Setup Slack |
clk           | 312.5 MHz | 312.5 MHz       | 0.132 ns    |
```
→ Can run at ~312 MHz with 0.132ns margin

### Critical Path Components
```
Data Path: state_reg -> next_state_logic -> state_reg
   Logic Levels: 8
   Route Delay: 2.134 ns (65%)
   Cell Delay:  1.145 ns (35%)
```
- **High logic levels** → Consider pipelining
- **High route delay** → Floorplanning may help

## Timing Constraints

See `lz_timing.sdc` for clock constraints:

```tcl
# 300 MHz target (3.333 ns period)
create_clock -name clk -period 3.333 [get_ports {clk}]

# Ignore I/O timing (internal timing only)
set_false_path -from [get_ports {*}] -to [get_registers *]
set_false_path -from [get_registers *] -to [get_ports {*}]
```

**To change target frequency:**
Edit period in `lz_timing.sdc` and re-run `sta`.

## Workflow for Optimization

1. **Baseline:** `./run_timing.sh full --top=compressor`
2. **Find bottlenecks:** `quartus_sta lz_timing --report_script=critical_paths.tcl`
3. **Review:** Check `output_files/critical_paths_setup.txt`
4. **Optimize:** Add pipeline stages, change CAM_SIZE, etc.
5. **Re-analyze:** `./run_timing.sh sta`
6. **Iterate** until target Fmax achieved

## Common Issues

### "No timing report found"
→ Run `./run_timing.sh full` first

### "Quartus not found"
→ Add to PATH: `export PATH=$PATH:/path/to/quartus/bin`

### Very long compile times
→ Use `estimate` mode first for quick feedback

### Negative slack everywhere
→ Reduce target frequency in `lz_timing.sdc` or add pipeline stages

## Device Configuration

Default: **Agilex 7** (AGIB027R29A1E2VB)

To change device, edit `lz_timing.qsf`:
```tcl
set_global_assignment -name FAMILY "Agilex 7"
set_global_assignment -name DEVICE AGIB027R29A1E2VB
```

Common alternatives:
- Stratix 10: `1SG280LU3F50E3VGS1`
- Arria 10: `10AX115U3F45I2SGE3`

---

**For questions or issues, contact your TA or check Quartus documentation.**
