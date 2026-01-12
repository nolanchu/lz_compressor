#!/bin/bash
# switch_config.sh - Switch between small/medium/large configs
#
# Usage: ./switch_config.sh <small|medium|large> [--regen-decomp]
#
# This script:
# 1. Copies the appropriate lz_config_*.sv to lz_pkg.sv
# 2. Copies the matching lz_*.csv to chisel_decompressor/configFiles/lz.csv
# 3. Optionally regenerates LZDecompressor.v (--regen-decomp)

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/configs"
CHISEL_DIR="$SCRIPT_DIR/chisel_decompressor"

usage() {
    echo "Usage: $0 <small|medium|large> [--regen-decomp]"
    echo ""
    echo "Configs:"
    echo "  small   - CAM_SIZE=128  (fastest compile, ~5-10 min)"
    echo "  medium  - CAM_SIZE=256  (moderate compile, ~20-30 min)"
    echo "  large   - CAM_SIZE=1016 (full compile, ~1+ hour)"
    echo ""
    echo "Options:"
    echo "  --regen-decomp  Regenerate Chisel decompressor Verilog"
    echo ""
    exit 1
}

if [ $# -lt 1 ]; then
    usage
fi

CONFIG="$1"
REGEN_DECOMP=0

shift
while [ $# -gt 0 ]; do
    case "$1" in
        --regen-decomp)
            REGEN_DECOMP=1
            ;;
        *)
            echo "Unknown option: $1"
            usage
            ;;
    esac
    shift
done

case "$CONFIG" in
    small|medium|large)
        ;;
    *)
        echo "Error: Invalid config '$CONFIG'"
        usage
        ;;
esac

echo "=== Switching to $CONFIG config ==="

# Copy SV package
SV_CONFIG="$CONFIG_DIR/lz_config_${CONFIG}.sv"
if [ ! -f "$SV_CONFIG" ]; then
    echo "Error: $SV_CONFIG not found"
    exit 1
fi

echo "Copying $SV_CONFIG -> lz_pkg.sv"
cp "$SV_CONFIG" "$SCRIPT_DIR/lz_pkg.sv"

# Copy Chisel CSV config
CSV_CONFIG="$CONFIG_DIR/lz_${CONFIG}.csv"
if [ ! -f "$CSV_CONFIG" ]; then
    echo "Error: $CSV_CONFIG not found"
    exit 1
fi

echo "Copying $CSV_CONFIG -> chisel_decompressor/configFiles/lz.csv"
cp "$CSV_CONFIG" "$CHISEL_DIR/configFiles/lz.csv"

# Show what was set
echo ""
echo "Active config:"
grep "CAM_SIZE" "$SCRIPT_DIR/lz_pkg.sv" | head -1
grep "camSize" "$CHISEL_DIR/configFiles/lz.csv"

# Regenerate decompressor if requested
if [ $REGEN_DECOMP -eq 1 ]; then
    echo ""
    echo "=== Regenerating Chisel decompressor ==="
    cd "$CHISEL_DIR"
    if [ -f "generate_verilog.sh" ]; then
        ./generate_verilog.sh
        echo "Decompressor regenerated: $SCRIPT_DIR/LZDecompressor.v"
    else
        echo "Warning: generate_verilog.sh not found, skipping regeneration"
        echo "You may need to regenerate LZDecompressor.v manually"
    fi
fi

echo ""
echo "=== Done ==="
echo "Config switched to: $CONFIG"
echo ""
echo "Next steps:"
echo "  1. If running E2E tests, regenerate decompressor: ./switch_config.sh $CONFIG --regen-decomp"
echo "  2. For Quartus timing: cd quartus_timing && ./run_timing.sh synth"
