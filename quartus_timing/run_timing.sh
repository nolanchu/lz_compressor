#!/bin/bash
# Run Quartus timing analysis for LZ compressor/decompressor
# Usage: ./run_timing.sh [synth|fit|full|report]

set -e

PROJECT="lz_timing"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Check if Quartus is in PATH
if ! command -v quartus_sh &> /dev/null; then
    echo "Quartus not found. Try:"
    echo "  export PATH=\$PATH:/media/yuyue/201a650f-8785-4e05-a34d-0481a7f216ea/23.4/quartus/bin"
    exit 1
fi

# Show active config
echo "=== Active Config ==="
if [ -f "$PROJECT_ROOT/lz_pkg.sv" ]; then
    # Extract just the CAM_SIZE value from the parameter declaration
    CAM_SIZE=$(grep -E "^\s*parameter\s+int\s+CAM_SIZE\s*=" "$PROJECT_ROOT/lz_pkg.sv" | sed 's/.*=\s*\([0-9]*\).*/\1/' | head -1)
    case "$CAM_SIZE" in
        128)  echo "Config: SMALL (CAM_SIZE=128)" ;;
        256)  echo "Config: MEDIUM (CAM_SIZE=256)" ;;
        1016) echo "Config: LARGE (CAM_SIZE=1016)" ;;
        *)    echo "Config: CUSTOM (CAM_SIZE=$CAM_SIZE)" ;;
    esac
else
    echo "Warning: lz_pkg.sv not found"
fi
echo ""

case "${1:-synth}" in
    synth)
        echo "=== Running Synthesis Only ==="
        echo "This will check for elaboration errors and give initial timing estimates"
        quartus_syn $PROJECT
        echo ""
        echo "=== Synthesis Complete ==="
        echo "Check output_files/${PROJECT}.syn.rpt for details"
        ;;

    fit)
        echo "=== Running Synthesis + Fitter ==="
        quartus_syn $PROJECT
        quartus_fit $PROJECT
        echo ""
        echo "=== Fitter Complete ==="
        ;;

    full)
        echo "=== Running Full Compilation ==="
        quartus_syn $PROJECT
        quartus_fit $PROJECT
        quartus_asm $PROJECT
        quartus_sta $PROJECT
        echo ""
        echo "=== Full Compilation Complete ==="
        ;;

    sta)
        echo "=== Running Timing Analysis Only ==="
        quartus_sta $PROJECT
        ;;

    report)
        echo "=== Timing Summary ==="
        if [ -f "output_files/${PROJECT}.sta.summary" ]; then
            cat "output_files/${PROJECT}.sta.summary"
        else
            echo "No timing report found. Run './run_timing.sh full' first."
        fi
        ;;

    clean)
        echo "=== Cleaning ==="
        rm -rf output_files db incremental_db
        echo "Done"
        ;;

    *)
        echo "Usage: $0 [synth|fit|full|sta|report|clean]"
        echo "  synth  - Synthesis only (quick, ~5-10 min)"
        echo "  fit    - Synthesis + Fitter (~20-30 min)"
        echo "  full   - Full compile with timing analysis"
        echo "  sta    - Timing analysis only (after fit)"
        echo "  report - Show timing summary"
        echo "  clean  - Remove generated files"
        ;;
esac
