#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# 02_prepare_geo_processed_files.sh
# Extract GSE225948_RAW.tar into data/processed_geo/
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

RAW_DIR="$PROJ_DIR/data/raw_geo"
PROC_DIR="$PROJ_DIR/data/processed_geo"
LOG_DIR="$PROJ_DIR/logs"
mkdir -p "$PROC_DIR" "$LOG_DIR"

LOG_FILE="$LOG_DIR/02_prepare_geo.log"

echo "==========================================" | tee "$LOG_FILE"
echo "Extract start: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
echo "Source: $RAW_DIR/GSE225948_RAW.tar" | tee -a "$LOG_FILE"
echo "Target: $PROC_DIR" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"

TAR_FILE="$RAW_DIR/GSE225948_RAW.tar"

if [ ! -f "$TAR_FILE" ]; then
    echo "[ERROR] $TAR_FILE not found. Run 01_download_geo_data.sh first." | tee -a "$LOG_FILE"
    exit 1
fi

# Check if already extracted: count files inside tar vs already present
tar_file_count=$(tar tf "$TAR_FILE" | wc -l | tr -d ' ')
existing_count=$(find "$PROC_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')

if [ "$existing_count" -ge "$tar_file_count" ] && [ "$existing_count" -gt 0 ]; then
    echo "[SKIP] Already extracted ($existing_count files found in $PROC_DIR)" | tee -a "$LOG_FILE"
    echo "To force re-extraction, delete files in $PROC_DIR and rerun." | tee -a "$LOG_FILE"
else
    echo "[EXTRACT] tar -xf $TAR_FILE -C $PROC_DIR" | tee -a "$LOG_FILE"
    tar -xf "$TAR_FILE" -C "$PROC_DIR" 2>&1 | tee -a "$LOG_FILE"

    extracted_count=$(find "$PROC_DIR" -type f | wc -l | tr -d ' ')
    echo "[OK] Extracted $extracted_count files" | tee -a "$LOG_FILE"
fi

echo "" | tee -a "$LOG_FILE"
echo "Files in $PROC_DIR:" | tee -a "$LOG_FILE"
find "$PROC_DIR" -type f | sort | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "Total size:" | tee -a "$LOG_FILE"
du -sh "$PROC_DIR" | tee -a "$LOG_FILE"
