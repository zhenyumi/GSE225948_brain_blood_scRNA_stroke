#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# 04_build_metadata_tables.sh
# Wrapper for 04_build_metadata_tables.py
# Build sample_metadata tables from GEO + SRA sources
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

LOG_DIR="$PROJ_DIR/logs"
mkdir -p "$LOG_DIR"

LOG_FILE="$LOG_DIR/04_build_metadata_tables.log"

echo "==========================================" | tee "$LOG_FILE"
echo "Metadata build: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"

PY_SCRIPT="$SCRIPT_DIR/04_build_metadata_tables.py"

if [ ! -f "$PY_SCRIPT" ]; then
    echo "[ERROR] $PY_SCRIPT not found" | tee -a "$LOG_FILE"
    exit 1
fi

# Check for uv
if command -v uv &>/dev/null; then
    PYTHON_RUNNER="uv run --no-project"
    echo "[INFO] Using uv as Python runner" | tee -a "$LOG_FILE"
elif command -v python3 &>/dev/null; then
    PYTHON_RUNNER="python3"
    echo "[INFO] Using python3 directly" | tee -a "$LOG_FILE"
else
    echo "[ERROR] Neither uv nor python3 found" | tee -a "$LOG_FILE"
    exit 1
fi

$PYTHON_RUNNER "$PY_SCRIPT" --proj-dir "$PROJ_DIR" 2>&1 | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "[DONE] Metadata tables built: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
