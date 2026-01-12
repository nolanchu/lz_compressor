#!/bin/bash
# compile_and_validate.sh - Compile LZ compressor and run validation

set -e

# Directory containing this script
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR"

echo "=== Compiling LZ Compressor ==="

# Compile file-based testbench
vcs -full64 -sverilog -timescale=1ns/1ps \
    -f filelist.f lz_file_tb.sv \
    -top lz_file_tb \
    -o simv \
    -q

if [ ! -x simv ]; then
    echo "ERROR: Compilation failed"
    exit 1
fi

echo "Compilation successful"
echo ""

# Run validation
echo "=== Running Validation ==="

# Quick test first
echo "Quick test..."
python3 validate.py --quick --sv-dir "$SCRIPT_DIR" --work-dir /tmp/lz_quick

if [ $? -ne 0 ]; then
    echo "Quick test failed!"
    exit 1
fi

echo ""
echo "Quick test passed. Run full validation with:"
echo "  python3 validate.py --sv-dir $SCRIPT_DIR --page-size 4096 --num-pages 100"
