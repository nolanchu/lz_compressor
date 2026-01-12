#!/bin/bash
# ============================================================================
# run_chisel_e2e_test.sh - Run end-to-end test with Chisel decompressor
#
# This script:
# 1. Checks that the Chisel-generated Verilog exists
# 2. Compiles all SV and Verilog files with VCS
# 3. Runs the simulation with specified test parameters
#
# Prerequisites:
#   - VCS simulator
#   - Generated LZDecompressor.v (run chisel_decompressor/generate_verilog.sh first)
#
# Usage:
#   ./run_chisel_e2e_test.sh [options]
#
# Options:
#   --pattern N     Use test pattern N (1=zeros, 2=seq, 3=random, 4=ABCD, 5=escape, 6=text)
#   --size N        Test size in bytes (default: 256)
#   --input FILE    Use input file instead of pattern
#   --output FILE   Save decompressed output to file
#   --waves         Enable waveform dump
#   --debug         Enable debug output (input/output byte trace)
#   --debug-mt      Enable deep match tracker state tracing
#   --debug-adapter Enable adapter state tracing
#   --compile-only  Only compile, don't run
#
# Examples:
#   ./run_chisel_e2e_test.sh --pattern 4 --size 1024
#   ./run_chisel_e2e_test.sh --input test_data.bin --output output.bin
#   ./run_chisel_e2e_test.sh --input dacapo_avrora_rand1k --size 4096
# ============================================================================

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
cd "$SCRIPT_DIR"

# Default options
PATTERN=""
SIZE="256"
INPUT_FILE=""
OUTPUT_FILE=""
WAVES=""
DEBUG=""
DEBUG_MT=""
DEBUG_ADAPTER=""
COMPILE_ONLY=0

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --pattern)
            PATTERN="$2"
            shift 2
            ;;
        --size)
            SIZE="$2"
            shift 2
            ;;
        --input)
            INPUT_FILE="$2"
            shift 2
            ;;
        --output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        --waves)
            WAVES="+waves"
            shift
            ;;
        --debug)
            DEBUG="+debug"
            shift
            ;;
        --debug-mt)
            DEBUG_MT="+debug_mt"
            shift
            ;;
        --debug-adapter)
            DEBUG_ADAPTER="+debug_adapter"
            shift
            ;;
        --compile-only)
            COMPILE_ONLY=1
            shift
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

echo "=========================================="
echo "LZ E2E Test: SV Compressor + Chisel Decompressor"
echo "=========================================="

# Check for Chisel-generated Verilog
if [ ! -f "LZDecompressor.v" ]; then
    echo "ERROR: LZDecompressor.v not found!"
    echo ""
    echo "You need to generate the Verilog from Chisel first:"
    echo "  cd chisel_decompressor"
    echo "  ./generate_verilog.sh"
    echo ""
    exit 1
fi

echo "Found LZDecompressor.v"

# Compile
echo ""
echo "Compiling with VCS..."

# Build define options
VCS_DEFINES=""
if [ -n "$DEBUG_MT" ]; then
    VCS_DEFINES="$VCS_DEFINES +define+DEBUG_MATCH_TRACKER"
fi

vcs -full64 -sverilog -timescale=1ns/1ps \
    -f filelist_chisel_e2e.f \
    -top lz_e2e_chisel_tb \
    -o simv_chisel_e2e \
    +lint=all $VCS_DEFINES

if [ $COMPILE_ONLY -eq 1 ]; then
    echo "Compilation complete (--compile-only specified)"
    exit 0
fi

# Build simulation arguments
SIM_ARGS=""
if [ -n "$INPUT_FILE" ]; then
    SIM_ARGS="$SIM_ARGS +input=$INPUT_FILE"
fi
if [ -n "$PATTERN" ]; then
    SIM_ARGS="$SIM_ARGS +pattern=$PATTERN"
fi
if [ -n "$SIZE" ]; then
    SIM_ARGS="$SIM_ARGS +size=$SIZE"
fi
if [ -n "$OUTPUT_FILE" ]; then
    SIM_ARGS="$SIM_ARGS +output=$OUTPUT_FILE"
fi
if [ -n "$WAVES" ]; then
    SIM_ARGS="$SIM_ARGS $WAVES"
fi
if [ -n "$DEBUG" ]; then
    SIM_ARGS="$SIM_ARGS $DEBUG"
fi
if [ -n "$DEBUG_MT" ]; then
    SIM_ARGS="$SIM_ARGS $DEBUG_MT"
fi
if [ -n "$DEBUG_ADAPTER" ]; then
    SIM_ARGS="$SIM_ARGS $DEBUG_ADAPTER"
fi

# Run simulation
echo ""
echo "Running simulation..."
echo "Arguments: $SIM_ARGS"
echo ""

./simv_chisel_e2e $SIM_ARGS

echo ""
echo "=========================================="
echo "Test complete!"
echo "=========================================="
