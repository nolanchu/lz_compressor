#!/bin/bash
# Run Quartus timing analysis for LZ compressor/decompressor
# Usage: ./run_timing.sh [synth|fit|full|sta|report|clean] [--top=compressor|e2e]

set -e

PROJECT="lz_timing"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Default to E2E mode
TOP_MODE="e2e"

# Parse arguments
MODE="${1:-synth}"
shift || true

while [[ $# -gt 0 ]]; do
    case $1 in
        --top=*)
            TOP_MODE="${1#*=}"
            shift
            ;;
        --top)
            TOP_MODE="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Validate top mode
case "$TOP_MODE" in
    compressor|comp)
        TOP_ENTITY="lz_compressor"
        TOP_MODE="compressor"
        ;;
    e2e|end-to-end)
        TOP_ENTITY="lz_e2e_top"
        TOP_MODE="e2e"
        ;;
    *)
        echo "Error: Invalid --top mode. Use 'compressor' or 'e2e'"
        exit 1
        ;;
esac

# Check if Quartus is in PATH
if ! command -v quartus_sh &> /dev/null; then
    echo "Quartus not found. Try:"
    echo "  export PATH=\$PATH:/media/yuyue/201a650f-8785-4e05-a34d-0481a7f216ea/23.4/quartus/bin"
    exit 1
fi

# Show active configuration
echo "=== Active Configuration ==="
echo "Top-Level: $TOP_ENTITY ($TOP_MODE mode)"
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

# Update top-level entity in QSF file
echo "=== Updating Top-Level Entity ==="
quartus_sh --set TOP_LEVEL_ENTITY=$TOP_ENTITY $PROJECT
echo "Set TOP_LEVEL_ENTITY to $TOP_ENTITY"
echo ""

case "$MODE" in
    synth)
        echo "=== Running Synthesis Only ==="
        echo "This will check for elaboration errors and give initial timing estimates"
        quartus_syn $PROJECT
        echo ""
        echo "=== Synthesis Complete ==="
        echo "Top-Level: $TOP_ENTITY"
        echo "Check output_files/${PROJECT}.syn.rpt for details"
        ;;

    fit)
        echo "=== Running Synthesis + Fitter ==="
        quartus_syn $PROJECT
        quartus_fit $PROJECT
        echo ""
        echo "=== Fitter Complete ==="
        echo "Top-Level: $TOP_ENTITY"
        ;;

    full)
        echo "=== Running Full Compilation ==="
        quartus_syn $PROJECT
        quartus_fit $PROJECT
        quartus_asm $PROJECT
        quartus_sta $PROJECT
        echo ""
        echo "=== Full Compilation Complete ==="
        echo "Top-Level: $TOP_ENTITY"
        echo "Run './run_timing.sh report' to see timing summary"
        ;;

    sta)
        echo "=== Running Timing Analysis Only ==="
        quartus_sta $PROJECT
        echo ""
        echo "Top-Level: $TOP_ENTITY"
        ;;

    report)
        echo "=== Timing Summary for $TOP_ENTITY ==="
        if [ -f "output_files/${PROJECT}.sta.summary" ]; then
            cat "output_files/${PROJECT}.sta.summary"
        else
            echo "No timing report found. Run './run_timing.sh full --top=$TOP_MODE' first."
        fi
        ;;

    clean)
        echo "=== Cleaning ==="
        rm -rf output_files db incremental_db qdb tmp-clearbox dni
        echo "Done"
        ;;

    *)
        echo "Usage: $0 [synth|fit|full|sta|report|clean] [--top=compressor|e2e]"
        echo ""
        echo "Modes:"
        echo "  synth  - Synthesis only (quick, ~5-10 min)"
        echo "  fit    - Synthesis + Fitter (~20-30 min)"
        echo "  full   - Full compile with timing analysis"
        echo "  sta    - Timing analysis only (after fit)"
        echo "  report - Show timing summary"
        echo "  clean  - Remove generated files"
        echo ""
        echo "Top-Level Options:"
        echo "  --top=compressor - Analyze compressor only (lz_compressor)"
        echo "  --top=e2e        - Analyze end-to-end pipeline (lz_e2e_top) [default]"
        echo ""
        echo "Examples:"
        echo "  $0 full --top=compressor  # Full timing for compressor only"
        echo "  $0 full --top=e2e         # Full timing for E2E pipeline"
        echo "  $0 synth --top=compressor # Quick syntax check for compressor"
        ;;
esac
