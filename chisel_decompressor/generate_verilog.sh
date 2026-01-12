#!/bin/bash
# ============================================================================
# generate_verilog.sh - Generate Verilog from Chisel LZDecompressor
#
# This script compiles the Chisel code and generates Verilog output.
# The generated Verilog will be placed in the parent directory.
#
# Prerequisites:
#   - Java 8+ (JDK)
#   - sbt (Scala Build Tool)
#
# Usage:
#   ./generate_verilog.sh
# ============================================================================

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
OUTPUT_DIR="$SCRIPT_DIR/.."

echo "=========================================="
echo "Generating Verilog from Chisel"
echo "=========================================="

cd "$SCRIPT_DIR"

# Check for sbt
if ! command -v sbt &> /dev/null; then
    echo "ERROR: sbt not found. Please install sbt first."
    echo "  macOS: brew install sbt"
    echo "  Ubuntu: sudo apt-get install sbt"
    echo "  Or visit: https://www.scala-sbt.org/download.html"
    exit 1
fi

# Check for Java
if ! command -v java &> /dev/null; then
    echo "ERROR: Java not found. Please install JDK 8+."
    exit 1
fi

echo "Running sbt to generate Verilog..."
echo ""

# Run the Chisel generator
sbt "runMain edu.vt.cs.hardware_compressor.GenVerilog \
    --compression LZ \
    --config configFiles/lz.csv \
    --gen-decompressor \
    --print-config \
    -- \
    --target-dir $OUTPUT_DIR"

echo ""
echo "=========================================="
echo "Verilog generation complete!"
echo "Generated file: $OUTPUT_DIR/LZDecompressor.v"
echo "=========================================="

# Verify the output exists
if [ -f "$OUTPUT_DIR/LZDecompressor.v" ]; then
    echo "File size: $(wc -c < "$OUTPUT_DIR/LZDecompressor.v") bytes"
    echo "Lines: $(wc -l < "$OUTPUT_DIR/LZDecompressor.v")"
else
    echo "WARNING: Expected output file not found!"
    echo "Check for errors above."
    exit 1
fi
