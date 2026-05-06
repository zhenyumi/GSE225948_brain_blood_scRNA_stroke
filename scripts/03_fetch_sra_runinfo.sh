#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# 03_fetch_sra_runinfo.sh
# Fetch SRA RunInfo table and extract run accessions
# Uses fetch_sra_runinfo.py (Python script via EFetch XML)
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

META_DIR="$PROJ_DIR/data/metadata"
SRA_DIR="$PROJ_DIR/data/raw_sra"
LOG_DIR="$PROJ_DIR/logs"
mkdir -p "$META_DIR" "$SRA_DIR" "$LOG_DIR"

LOG_FILE="$LOG_DIR/03_fetch_sra_runinfo.log"

echo "==========================================" | tee "$LOG_FILE"
echo "SRA RunInfo fetch: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
echo "BioProject: PRJNA938082" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"

# Check for Python runner
if command -v uv &>/dev/null; then
    PYTHON_RUNNER="uv run --no-project"
    echo "[INFO] Using uv as Python runner" | tee -a "$LOG_FILE"
elif command -v python3 &>/dev/null; then
    PYTHON_RUNNER="python3"
    echo "[INFO] Using python3" | tee -a "$LOG_FILE"
else
    echo "[ERROR] Neither uv nor python3 found" | tee -a "$LOG_FILE"
    exit 1
fi

PY_SCRIPT="$SCRIPT_DIR/fetch_sra_runinfo.py"

if [ ! -f "$PY_SCRIPT" ]; then
    echo "[ERROR] $PY_SCRIPT not found" | tee -a "$LOG_FILE"
    exit 1
fi

$PYTHON_RUNNER "$PY_SCRIPT" "$META_DIR" 2>&1 | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "=== SRA Run Info Summary ===" | tee -a "$LOG_FILE"

CSV_OUT="$META_DIR/SraRunTable.csv"
RUN_ACC_FILE="$SRA_DIR/run_accessions.txt"

if [ -f "$RUN_ACC_FILE" ]; then
    run_count=$(wc -l < "$RUN_ACC_FILE")
    echo "SraRunTable: $CSV_OUT" | tee -a "$LOG_FILE"
    echo "Run accessions: $RUN_ACC_FILE ($run_count runs)" | tee -a "$LOG_FILE"
    echo "Run list:" | tee -a "$LOG_FILE"
    cat "$RUN_ACC_FILE" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "[DONE] SRA RunInfo fetch complete: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
