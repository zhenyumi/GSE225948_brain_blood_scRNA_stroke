#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# download_sra_fastq_optional.sh
# OPTIONAL: Download SRA FASTQ files for GSE225948
#
# WARNING: This script is NOT run by default.
# Run it ONLY when you explicitly decide to download FASTQ.
# Total estimated size: ~168 GB (29 runs × ~5.8 GB each)
#
# Requirements:
#   - sra-tools (fasterq-dump, prefetch)
#   - Sufficient disk space (recommend 250 GB+ free)
#
# Usage:
#   bash scripts/download_sra_fastq_optional.sh
# ============================================================

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJ_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

SRA_DIR="$PROJ_DIR/data/raw_sra"
FASTQ_DIR="$SRA_DIR/fastq"
LOG_DIR="$PROJ_DIR/logs"
mkdir -p "$FASTQ_DIR" "$LOG_DIR"

LOG_FILE="$LOG_DIR/download_sra_fastq.log"
RUN_ACC_FILE="$SRA_DIR/run_accessions.txt"

echo "==========================================" | tee "$LOG_FILE"
echo "SRA FASTQ Download: $(date '+%Y-%m-%d %H:%M:%S')" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"

# === DISK SPACE CHECK ===

check_disk_space() {
    local available_bytes
    local available_gb
    local estimated_needed_gb=250

    if command -v df &>/dev/null; then
        available_bytes=$(df -k "$FASTQ_DIR" | tail -1 | awk '{print $4}')
        available_gb=$((available_bytes / 1024 / 1024))

        echo "Available disk space: ${available_gb} GB" | tee -a "$LOG_FILE"
        echo "Estimated needed: ${estimated_needed_gb} GB" | tee -a "$LOG_FILE"

        if [ "$available_gb" -lt "$estimated_needed_gb" ]; then
            echo "==========================================" | tee -a "$LOG_FILE"
            echo "WARNING: Low disk space!" | tee -a "$LOG_FILE"
            echo "  Available: ${available_gb} GB" | tee -a "$LOG_FILE"
            echo "  Recommended: ${estimated_needed_gb} GB" | tee -a "$LOG_FILE"
            echo "==========================================" | tee -a "$LOG_FILE"
            echo ""
            echo -n "Continue anyway? (y/N): "
            read -r answer
            if [ "$answer" != "y" ] && [ "$answer" != "Y" ]; then
                echo "[ABORT] User cancelled" | tee -a "$LOG_FILE"
                exit 1
            fi
        fi
    else
        echo "[WARN] Cannot check disk space (df not available)" | tee -a "$LOG_FILE"
    fi
}

# === CHECK DEPENDENCIES ===

check_dependencies() {
    local missing=0

    if ! command -v fasterq-dump &>/dev/null; then
        echo "[ERROR] fasterq-dump not found. Install sra-tools:" | tee -a "$LOG_FILE"
        echo "  conda install -c bioconda sra-tools" | tee -a "$LOG_FILE"
        echo "  or: brew install sra-tools" | tee -a "$LOG_FILE"
        missing=1
    fi

    if ! command -v prefetch &>/dev/null; then
        echo "[ERROR] prefetch not found. Install sra-tools." | tee -a "$LOG_FILE"
        missing=1
    fi

    if [ "$missing" -eq 1 ]; then
        exit 1
    fi
}

# === CHECK INPUT ===

if [ ! -f "$RUN_ACC_FILE" ]; then
    echo "[ERROR] Run accession file not found: $RUN_ACC_FILE" | tee -a "$LOG_FILE"
    echo "Run scripts/03_fetch_sra_runinfo.sh first." | tee -a "$LOG_FILE"
    exit 1
fi

run_count=$(wc -l < "$RUN_ACC_FILE")
echo "Run accessions file: $RUN_ACC_FILE ($run_count runs)" | tee -a "$LOG_FILE"

# === MAIN DOWNLOAD LOOP ===

echo ""
echo "==========================================" | tee -a "$LOG_FILE"
echo "Starting FASTQ download" | tee -a "$LOG_FILE"
echo "Output directory: $FASTQ_DIR" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"

total_runs=0
downloaded=0
skipped=0
failed=0

while IFS= read -r run_acc; do
    [ -z "$run_acc" ] && continue
    total_runs=$((total_runs + 1))

    echo "" | tee -a "$LOG_FILE"
    echo "--- [$total_runs/$run_count] Processing $run_acc ---" | tee -a "$LOG_FILE"

    # Check if FASTQ already exists (R1 and R2 for paired-end)
    r1_fastq="$FASTQ_DIR/${run_acc}_1.fastq.gz"
    r2_fastq="$FASTQ_DIR/${run_acc}_2.fastq.gz"

    if [ -f "$r1_fastq" ] && [ -f "$r2_fastq" ] && [ -s "$r1_fastq" ] && [ -s "$r2_fastq" ]; then
        echo "[SKIP] $run_acc FASTQ already exists" | tee -a "$LOG_FILE"
        skipped=$((skipped + 1))
        continue
    fi

    echo "[DOWNLOAD] $run_acc (fasterq-dump + gzip)" | tee -a "$LOG_FILE"

    # Use fasterq-dump to download and convert to FASTQ
    if fasterq-dump \
        --outdir "$FASTQ_DIR" \
        --threads 4 \
        --progress \
        "$run_acc" >> "$LOG_FILE" 2>&1; then

        # Gzip the resulting FASTQ files
        for f in "$FASTQ_DIR/${run_acc}"*.fastq; do
            if [ -f "$f" ]; then
                echo "[GZIP] $f" | tee -a "$LOG_FILE"
                gzip "$f"
            fi
        done

        echo "[OK] $run_acc downloaded" | tee -a "$LOG_FILE"
        downloaded=$((downloaded + 1))
    else
        echo "[FAIL] $run_acc download failed" | tee -a "$LOG_FILE"
        failed=$((failed + 1))
    fi

done < "$RUN_ACC_FILE"

# === SUMMARY ===

echo "" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"
echo "FASTQ Download Summary" | tee -a "$LOG_FILE"
echo "  Total runs: $total_runs" | tee -a "$LOG_FILE"
echo "  Downloaded: $downloaded" | tee -a "$LOG_FILE"
echo "  Skipped:    $skipped" | tee -a "$LOG_FILE"
echo "  Failed:     $failed" | tee -a "$LOG_FILE"
echo "==========================================" | tee -a "$LOG_FILE"
echo ""
echo "Output directory: $FASTQ_DIR"
echo "Log file: $LOG_FILE"
echo ""
echo "Disk usage:"
du -sh "$FASTQ_DIR" 2>/dev/null || echo "(no files yet)"
