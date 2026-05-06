#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# 01_download_geo_data.sh
# Download GEO supplementary files for GSE225948
# Usage: bash scripts/01_download_geo_data.sh
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

RAW_DIR="$PROJ_DIR/data/raw_geo"
LOG_DIR="$PROJ_DIR/logs"
mkdir -p "$RAW_DIR" "$LOG_DIR"

LOG_FILE="$LOG_DIR/01_download_geo.log"

BASE_URL="https://ftp.ncbi.nlm.nih.gov/geo/series/GSE225nnn/GSE225948"
DOWNLOAD_DATE=$(date '+%Y-%m-%d %H:%M:%S')

echo "==========================================" | tee -a "$LOG_FILE"
echo "Download start: $DOWNLOAD_DATE" | tee -a "$LOG_FILE"
echo "Project: $PROJ_DIR" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"

download_file() {
    local url="$1"
    local outdir="$2"
    local fname="${url##*/}"

    if [ -f "$outdir/$fname" ] && [ -s "$outdir/$fname" ]; then
        local existing_size
        existing_size=$(stat -f%z "$outdir/$fname" 2>/dev/null || stat -c%s "$outdir/$fname" 2>/dev/null)
        echo "[SKIP] $fname already exists ($existing_size bytes)" | tee -a "$LOG_FILE"
        return 0
    fi

    echo "[DOWNLOAD] $fname" | tee -a "$LOG_FILE"
    if curl -L -C - --retry 5 --retry-delay 3 \
        -o "$outdir/$fname" \
        "$url" >> "$LOG_FILE" 2>&1; then
        local file_size
        file_size=$(stat -f%z "$outdir/$fname" 2>/dev/null || stat -c%s "$outdir/$fname" 2>/dev/null)
        echo "[OK] $fname ($file_size bytes)" | tee -a "$LOG_FILE"
    else
        echo "[FAIL] $fname" | tee -a "$LOG_FILE"
        return 1
    fi
}

# 1. Supplementary processed data (RAW.tar)
download_file "$BASE_URL/suppl/GSE225948_RAW.tar" "$RAW_DIR"

# 2. Series Matrix
download_file "$BASE_URL/matrix/GSE225948_series_matrix.txt.gz" "$RAW_DIR"

# 3. Family SOFT
download_file "$BASE_URL/soft/GSE225948_family.soft.gz" "$RAW_DIR"

# 4. Family MINiML
download_file "$BASE_URL/miniml/GSE225948_family.xml.tgz" "$RAW_DIR"

echo "==========================================" | tee -a "$LOG_FILE"
echo "Download complete: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"

echo ""
echo "Download directory: $RAW_DIR"
echo "Log file: $LOG_FILE"
ls -lh "$RAW_DIR"
