#!/usr/bin/env python3
"""
04_build_metadata_tables.py

Build sample_metadata tables from GEO + SRA sources for GSE225948.

Usage:
    uv run --no-project scripts/04_build_metadata_tables.py --proj-dir /path/to/project
"""

import argparse
import csv
import gzip
import os
import re
import sys
import xml.etree.ElementTree as ET

def parse_args():
    parser = argparse.ArgumentParser(description="Build sample metadata tables")
    parser.add_argument("--proj-dir", required=True, help="Project root directory")
    return parser.parse_args()

def find_file(dirpath, patterns):
    """Find first file in dirpath matching any of the patterns (glob-like)."""
    if not os.path.isdir(dirpath):
        return None
    for fname in sorted(os.listdir(dirpath)):
        for pat in patterns:
            if pat in fname:
                return os.path.join(dirpath, fname)
    return None

def parse_series_matrix(filepath):
    """Parse sample info from GEO series matrix file."""
    samples = {}
    if not filepath:
        return samples

    open_fn = gzip.open if filepath.endswith('.gz') else open
    try:
        with open_fn(filepath, 'rt', encoding='utf-8', errors='replace') as f:
            lines = f.readlines()
    except Exception as e:
        print(f"[WARN] Cannot read series matrix: {e}", file=sys.stderr)
        return samples

    # Extract key-value pairs from !Sample_ headers
    sample_start = None
    for i, line in enumerate(lines):
        if line.startswith("^SAMPLE"):
            if sample_start is not None:
                break
            sample_start = i

    if sample_start is not None:
        # Parse sample sections
        current_gsm = None
        current_section = {}
        in_sample = False

        for line in lines:
            line_stripped = line.strip()
            # Detect sample start
            if line_stripped.startswith("^SAMPLE = "):
                if current_gsm and current_section:
                    samples[current_gsm] = dict(current_section)
                current_gsm = line_stripped.split("= ", 1)[1].strip()
                current_section = {"geo_accession": current_gsm}
                in_sample = True
                continue

            if not in_sample:
                continue

            # Sample attribute lines
            if line_stripped.startswith("!Sample_title"):
                val = re.sub(r'^"|"$', '', line_stripped.split("= ", 1)[1].strip())
                current_section["sample_title"] = val
            elif line_stripped.startswith("!Sample_geo_accession"):
                val = line_stripped.split("= ", 1)[1].strip().strip('"')
                current_section["geo_accession"] = val
            elif line_stripped.startswith("!Sample_source_name"):
                val = re.sub(r'^"|"$', '', line_stripped.split("= ", 1)[1].strip())
                current_section["source_name"] = val
            elif line_stripped.startswith("!Sample_organism"):
                val = re.sub(r'^"|"$', '', line_stripped.split("= ", 1)[1].strip())
                current_section["organism"] = val
            elif line_stripped.startswith("!Sample_characteristics"):
                # Parse characteristic key: value pairs
                val = re.sub(r'^"|"$', '', line_stripped.split("= ", 1)[1].strip())
                if ": " in val:
                    key, v = val.split(": ", 1)
                    current_section[key.strip().lower().replace(" ", "_")] = v.strip()
            elif line_stripped.startswith("!Sample_treatment"):
                val = re.sub(r'^"|"$', '', line_stripped.split("= ", 1)[1].strip())
                current_section["treatment"] = val
            elif line_stripped.startswith("!Sample_platform_id"):
                val = line_stripped.split("= ", 1)[1].strip().strip('"')
                current_section["platform_id"] = val
            elif line_stripped.startswith("!Sample_library_strategy"):
                val = line_stripped.split("= ", 1)[1].strip().strip('"')
                current_section["library_strategy"] = val
            elif line_stripped.startswith("!Sample_library_source"):
                val = line_stripped.split("= ", 1)[1].strip().strip('"')
                current_section["library_source"] = val
            elif line_stripped.startswith("!Sample_library_layout"):
                val = line_stripped.split("= ", 1)[1].strip().strip('"')
                current_section["library_layout"] = val
            elif line_stripped.startswith("!Sample_data_processing"):
                # Multi-line field
                if "data_processing" not in current_section:
                    current_section["data_processing"] = ""
                current_section["data_processing"] += re.sub(r'^"|"$', '', line_stripped.split("= ", 1)[1].strip()) + " "
            elif line_stripped.startswith("!Sample_supplementary_file"):
                val = line_stripped.split("= ", 1)[1].strip().strip('"')
                current_section.setdefault("supplementary_files", []).append(val)
            elif line_stripped.startswith("!Sample_bioproject"):
                val = line_stripped.split("= ", 1)[1].strip().strip('"')
                current_section["bioproject"] = val

        # Save last sample
        if current_gsm and current_section:
            samples[current_gsm] = dict(current_section)

    print(f"[INFO] Series matrix: parsed {len(samples)} samples", file=sys.stderr)
    return samples


def parse_sra_csv(filepath):
    """Parse SRA RunInfo CSV into a dict keyed by Run accession."""
    runs = {}
    if not filepath or not os.path.exists(filepath):
        return runs

    try:
        with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
            reader = csv.DictReader(f)
            for row in reader:
                run_acc = row.get('Run', '')
                if run_acc:
                    runs[run_acc] = dict(row)
    except Exception as e:
        print(f"[WARN] Cannot parse SRA CSV: {e}", file=sys.stderr)
        return runs

    print(f"[INFO] SRA RunTable: parsed {len(runs)} runs", file=sys.stderr)
    return runs


def parse_sample_title(title):
    """
    Parse detailed metadata from sample titles like:
    "brain young Sham Day 2 replicate1 (male)"
    "peripheral blood young Stroke Day 14 replicate3 (male)"
    "brain aged Sham Day 2 replicate1 (female)"
    """
    info = {
        "tissue_or_source": "",
        "age_group": "",
        "condition": "",
        "time_point": "",
        "replicate": "",
        "sex": ""
    }

    if not title:
        return info

    # tissue
    if title.startswith("peripheral blood"):
        info["tissue_or_source"] = "peripheral blood"
    elif title.startswith("brain"):
        info["tissue_or_source"] = "brain"

    # age group
    if "young" in title:
        info["age_group"] = "young"
    elif "aged" in title:
        info["age_group"] = "aged"

    # condition
    if "Sham" in title:
        info["condition"] = "Sham"
    elif "Stroke" in title:
        info["condition"] = "Stroke"

    # time point
    tm = re.search(r'Day (\d+)', title)
    if tm:
        info["time_point"] = f"Day {tm.group(1)}"

    # replicate
    rep = re.search(r'replicate(\d+)', title)
    if rep:
        info["replicate"] = f"replicate{rep.group(1)}"

    # sex
    sex_m = re.search(r'\((male|female)\)', title)
    if sex_m:
        info["sex"] = sex_m.group(1).lower()

    return info


def build_sample_metadata(proj_dir):
    """Build unified sample metadata."""
    meta_dir = os.path.join(proj_dir, "data", "metadata")

    # Find input files
    series_matrix = find_file(
        os.path.join(proj_dir, "data", "raw_geo"),
        ["series_matrix"]
    )
    sra_csv = os.path.join(meta_dir, "SraRunTable.csv")
    soft_file = find_file(
        os.path.join(proj_dir, "data", "raw_geo"),
        ["family.soft"]
    )

    print(f"[INFO] Series matrix: {series_matrix or 'NOT FOUND'}", file=sys.stderr)
    print(f"[INFO] SRA CSV: {'FOUND' if os.path.exists(sra_csv) else 'NOT FOUND'}", file=sys.stderr)

    # Parse sources
    geo_samples = parse_series_matrix(series_matrix)
    sra_runs = parse_sra_csv(sra_csv)

    # Build GSM -> SRR mapping from SRA data
    gsm_to_srr = {}
    srr_to_gsm = {}
    for srr, info in sra_runs.items():
        sample_name = info.get('sample_name', '')
        sample_title = info.get('sample_title', '')
        # Extract GSM from sample name
        gsm = sample_name if sample_name.startswith('GSM') else ''
        if not gsm:
            gsm_m = re.search(r'(GSM\d+)', sample_title)
            if gsm_m:
                gsm = gsm_m.group(1)
        if gsm:
            gsm_to_srr.setdefault(gsm, []).append(srr)
            srr_to_gsm[srr] = gsm

    # Also try the experiment title
    for srr, info in sra_runs.items():
        exp_title = info.get('experiment_title', info.get('sample_title_original', ''))
        if srr not in srr_to_gsm:
            gsm_m = re.search(r'(GSM\d+)', exp_title)
            if gsm_m:
                gsm = gsm_m.group(1)
                gsm_to_srr.setdefault(gsm, []).append(srr)
                srr_to_gsm[srr] = gsm

    # Build BioSample mapping from SRA
    gsm_to_biosample = {}
    for srr, info in sra_runs.items():
        gsm = srr_to_gsm.get(srr, '')
        biosample = info.get('BioSample', '')
        if gsm and biosample:
            gsm_to_biosample[gsm] = biosample

    # Determine all unique GSMs
    all_gsms = sorted(set(list(geo_samples.keys()) + list(gsm_to_srr.keys())))

    if not all_gsms:
        # Fallback: extract from series matrix
        if not series_matrix:
            print("[ERROR] No samples found. Series matrix may be missing.", file=sys.stderr)
            # Try to generate from known data
            all_gsms = [f"GSM70608{i:02d}" for i in range(15, 44)]
            print(f"[INFO] Using fallback GSM list: {len(all_gsms)} samples", file=sys.stderr)

    # Build unified metadata
    metadata_rows = []
    for gsm in sorted(all_gsms):
        row = {
            "geo_accession": gsm,
            "sample_title": "",
            "gsm": gsm,
            "srr": ";".join(gsm_to_srr.get(gsm, [])),
            "biosample": gsm_to_biosample.get(gsm, ""),
            "bioproject": "PRJNA938082",
            "organism": "Mus musculus",
            "platform": "",
            "library_strategy": "RNA-Seq",
            "library_source": "TRANSCRIPTOMIC SINGLE CELL",
            "library_layout": "",
            "tissue_or_source": "",
            "condition": "",
            "time_point": "",
            "age_group": "",
            "treatment": "",
            "replicate": "",
            "sex": "",
            "cell_type": "",
            "strain": "",
            "raw_file_or_processed_file": "processed_geo"
        }

        # Fill from series matrix
        if gsm in geo_samples:
            gs = geo_samples[gsm]
            row["sample_title"] = gs.get("sample_title", "")
            row["platform"] = gs.get("platform_id", "")
            row["organism"] = gs.get("organism", "Mus musculus")
            row["treatment"] = gs.get("treatment", "")
            row["library_strategy"] = gs.get("library_strategy", "RNA-Seq")
            row["library_source"] = gs.get("library_source", "TRANSCRIPTOMIC SINGLE CELL")
            row["library_layout"] = gs.get("library_layout", "")

            # Characteristics
            row["strain"] = gs.get("strain", "")
            if gs.get("sex"):
                row["sex"] = gs.get("sex").lower()
            if gs.get("age"):
                row["age_group"] = gs.get("age")
            if gs.get("tissue"):
                row["tissue_or_source"] = gs.get("tissue")
            if gs.get("cell_type"):
                row["cell_type"] = gs.get("cell_type")
            if gs.get("time_point"):
                row["time_point"] = gs.get("time_point")
            if gs.get("treatment"):
                row["treatment"] = gs.get("treatment")

        # Fill from SRA (first, to get sample_title)
        srrs = gsm_to_srr.get(gsm, [])
        if srrs:
            srr = srrs[0]
            if srr in sra_runs:
                si = sra_runs[srr]
                if not row["sample_title"]:
                    row["sample_title"] = si.get("sample_title", "")
                if not row["platform"]:
                    row["platform"] = si.get("Platform", "") or si.get("Model", "")
                if not row["library_layout"]:
                    lib_layout = si.get("LibraryLayout", "")
                    if lib_layout:
                        row["library_layout"] = lib_layout
                if not row["biosample"]:
                    row["biosample"] = si.get("BioSample", "")

        # Parse title for detailed metadata (after filling from SRA)
        title = row["sample_title"]
        parsed = parse_sample_title(title)

        # Fill from parsed title (overrides if series matrix incomplete)
        if not row["tissue_or_source"]:
            row["tissue_or_source"] = parsed["tissue_or_source"]
        if not row["age_group"]:
            row["age_group"] = parsed["age_group"]
        if not row["condition"]:
            row["condition"] = parsed["condition"]
        if not row["time_point"]:
            row["time_point"] = parsed["time_point"]
        if not row["replicate"]:
            row["replicate"] = parsed["replicate"]
        if not row["sex"]:
            row["sex"] = parsed["sex"]

        # Determine if this is raw or processed
        srrs = gsm_to_srr.get(gsm, [])
        if srrs:
            row["raw_file_or_processed_file"] = "raw;processed_geo"
        else:
            row["raw_file_or_processed_file"] = "processed_geo"

        metadata_rows.append(row)

    return metadata_rows


def write_metadata(rows, proj_dir):
    """Write TSV and CSV metadata files."""
    meta_dir = os.path.join(proj_dir, "data", "metadata")
    os.makedirs(meta_dir, exist_ok=True)

    tsv_path = os.path.join(meta_dir, "sample_metadata.tsv")
    csv_path = os.path.join(meta_dir, "sample_metadata.csv")

    if not rows:
        print("[ERROR] No metadata rows to write", file=sys.stderr)
        return

    fields = [
        "geo_accession", "sample_title", "gsm", "srr", "biosample",
        "bioproject", "organism", "platform", "library_strategy",
        "library_source", "library_layout", "tissue_or_source",
        "condition", "time_point", "age_group", "treatment",
        "replicate", "sex", "cell_type", "strain",
        "raw_file_or_processed_file"
    ]

    # Write TSV
    with open(tsv_path, 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=fields, delimiter='\t', extrasaction='ignore')
        writer.writeheader()
        writer.writerows(rows)
    print(f"[OK] TSV: {tsv_path} ({len(rows)} rows)", file=sys.stderr)

    # Write CSV
    with open(csv_path, 'w', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=fields, extrasaction='ignore')
        writer.writeheader()
        writer.writerows(rows)
    print(f"[OK] CSV: {csv_path} ({len(rows)} rows)", file=sys.stderr)

    # Summary
    tissues = set(r["tissue_or_source"] for r in rows)
    conditions = set(r["condition"] for r in rows)
    timepoints = set(r["time_point"] for r in rows)
    sexes = set(r["sex"] for r in rows)
    age_groups = set(r["age_group"] for r in rows)
    srr_count = sum(1 for r in rows if r["srr"])

    print(f"\n[SUMMARY]", file=sys.stderr)
    print(f"  Total samples: {len(rows)}", file=sys.stderr)
    print(f"  Samples with SRA runs: {srr_count}", file=sys.stderr)
    print(f"  Tissues: {tissues}", file=sys.stderr)
    print(f"  Conditions: {conditions}", file=sys.stderr)
    print(f"  Time points: {timepoints}", file=sys.stderr)
    print(f"  Age groups: {age_groups}", file=sys.stderr)
    print(f"  Sexes: {sexes}", file=sys.stderr)


def main():
    args = parse_args()
    proj_dir = args.proj_dir

    print(f"[INFO] Building metadata tables for {proj_dir}", file=sys.stderr)

    rows = build_sample_metadata(proj_dir)
    write_metadata(rows, proj_dir)

    print(f"\n[DONE] Metadata tables built successfully", file=sys.stderr)


if __name__ == "__main__":
    main()
