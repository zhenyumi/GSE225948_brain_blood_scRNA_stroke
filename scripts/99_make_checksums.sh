#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# 99_make_checksums.sh
# Generate SHA256 checksums for all downloaded and processed files
# Generate download and processed manifests
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

RAW_DIR="$PROJ_DIR/data/raw_geo"
PROC_DIR="$PROJ_DIR/data/processed_geo"
META_DIR="$PROJ_DIR/data/metadata"
CHECK_DIR="$PROJ_DIR/checksums"
LOG_DIR="$PROJ_DIR/logs"
mkdir -p "$CHECK_DIR" "$META_DIR" "$LOG_DIR"

LOG_FILE="$LOG_DIR/99_make_checksums.log"
CHECK_FILE="$CHECK_DIR/sha256sum.txt"
DOWNLOAD_DATE=$(date '+%Y-%m-%d %H:%M:%S')

echo "==========================================" | tee "$LOG_FILE"
echo "Checksum & Manifest generation: $DOWNLOAD_DATE" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"

# Clean previous checksums
> "$CHECK_FILE"

# Base URL for GEO files
BASE_URL="https://ftp.ncbi.nlm.nih.gov/geo/series/GSE225nnn/GSE225948"

# --- Download Manifest (raw_geo) ---
MANIFEST="$META_DIR/download_manifest.tsv"
echo -e "file_path\tfile_name\tsource_url\tfile_size\tdownload_date\taccession\tdescription\tsha256" > "$MANIFEST"

if [ -d "$RAW_DIR" ]; then
    echo "[CHECKSUM] Processing raw_geo files..." | tee -a "$LOG_FILE"
    for f in "$RAW_DIR"/*; do
        [ -f "$f" ] || continue
        fname=$(basename "$f")
        sha=$(shasum -a 256 "$f" | cut -d' ' -f1)
        fsize=$(stat -f%z "$f" 2>/dev/null || stat -c%s "$f" 2>/dev/null)

        # Determine description
        desc=""
        case "$fname" in
            *RAW.tar*)      desc="GEO supplementary processed data (tar of CSV count matrices)" ;;
            *series_matrix*) desc="GEO series matrix file (sample metadata)" ;;
            *family.soft*)  desc="GEO family SOFT format file" ;;
            *family.xml*)   desc="GEO family MINiML format file" ;;
            *)              desc="GEO supplementary file" ;;
        esac

        # Determine accession
        acc="GSE225948"

        echo -e "$f\t$fname\t$BASE_URL/suppl/$fname\t$fsize\t$DOWNLOAD_DATE\t$acc\t$desc\t$sha" >> "$MANIFEST"
        echo "$sha  $f" >> "$CHECK_FILE"
        echo "  [OK] $fname ($sha)" | tee -a "$LOG_FILE"
    done
fi

# --- Processed Files Manifest (processed_geo) ---
PROC_MANIFEST="$META_DIR/processed_files_manifest.tsv"
echo -e "file_path\tfile_name\tsource_url\tfile_size\tdownload_date\taccession\tdescription\tsha256" > "$PROC_MANIFEST"

if [ -d "$PROC_DIR" ]; then
    echo "[CHECKSUM] Processing processed_geo files..." | tee -a "$LOG_FILE"
    for f in "$PROC_DIR"/*; do
        [ -f "$f" ] || continue
        fname=$(basename "$f")
        sha=$(shasum -a 256 "$f" | cut -d' ' -f1)
        fsize=$(stat -f%z "$f" 2>/dev/null || stat -c%s "$f" 2>/dev/null)

        # Extract GSM accession from filename
        gsm_acc=$(echo "$fname" | grep -o 'GSM[0-9]*' || echo "GSE225948")

        desc="Processed count matrix (CSV) from GSE225948_RAW.tar"
        src_url="$BASE_URL/suppl/GSE225948_RAW.tar"

        echo -e "$f\t$fname\t$src_url\t$fsize\t$DOWNLOAD_DATE\t$gsm_acc\t$desc\t$sha" >> "$PROC_MANIFEST"
        echo "$sha  $f" >> "$CHECK_FILE"
        echo "  [OK] $fname ($sha)" | tee -a "$LOG_FILE"
    done
fi

# --- Also checksum metadata files ---
echo "[CHECKSUM] Processing metadata files..." | tee -a "$LOG_FILE"
for f in "$META_DIR"/*; do
    [ -f "$f" ] || continue
    sha=$(shasum -a 256 "$f" | cut -d' ' -f1)
    echo "$sha  $f" >> "$CHECK_FILE"
done

echo "" | tee -a "$LOG_FILE"
echo "=== Summary ===" | tee -a "$LOG_FILE"
echo "SHA256 checksums: $CHECK_FILE" | tee -a "$LOG_FILE"
echo "Download manifest: $MANIFEST" | tee -a "$LOG_FILE"
echo "Processed files manifest: $PROC_MANIFEST" | tee -a "$LOG_FILE"

total=$(wc -l < "$CHECK_FILE")
echo "Total checksummed files: $total" | tee -a "$LOG_FILE"

echo "" | tee -a "$LOG_FILE"
echo "[DONE] Checksum & manifest generation complete: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
