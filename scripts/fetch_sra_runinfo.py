#!/usr/bin/env python3
"""
fetch_sra_runinfo.py - Fetch SRA RunInfo for a BioProject using EFetch XML.

Usage:
    uv run --no-project scripts/fetch_sra_runinfo.py PRJNA938082 output_dir
"""

import csv
import os
import re
import sys
import urllib.request
import xml.etree.ElementTree as ET

BIOPROJECT = "PRJNA938082"

# All 29 SRA UIDs for PRJNA938082
SRA_UIDS = [
    26766251, 26766252, 26766253, 26766254, 26766255,
    26766256, 26766257, 26766258, 26766259, 26766260,
    26766261, 26766262, 26766263, 26766264, 26766265,
    26766266, 26766267, 26766268, 26766269, 26766270,
    26766271, 26766272, 26766273, 26766274, 26766275,
    26766276, 26766277, 26766278, 26766279,
]

def fetch_xml(uids):
    """Fetch EFetch XML for the given SRA UIDs."""
    uid_str = ",".join(str(u) for u in uids)
    url = f"https://eutils.ncbi.nlm.nih.gov/entrez/eutils/efetch.fcgi?db=sra&id={uid_str}&retmode=xml"
    print(f"[XML] Fetching: {url}", file=sys.stderr)
    
    req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
    with urllib.request.urlopen(req, timeout=120) as resp:
        data = resp.read().decode("utf-8")
    
    print(f"[XML] Received {len(data)} bytes", file=sys.stderr)
    return data


def extract_field(pattern, text, default=""):
    """Extract first match of regex group from text."""
    m = re.search(pattern, text, re.DOTALL)
    return m.group(1).strip() if m else default


def extract_run_info(xml_text):
    """Extract run information from SRA XML using simple regex."""
    # Split into experiment packages
    packages = re.split(r'(?=<\?xml|<EXPERIMENT_PACKAGE>)', xml_text)
    packages = [p for p in packages if p.strip().startswith("<EXPERIMENT_PACKAGE")]
    
    if not packages:
        # Try finding package boundaries differently
        packages = re.findall(r'<EXPERIMENT_PACKAGE>.*?</EXPERIMENT_PACKAGE>', xml_text, re.DOTALL)
    
    print(f"[XML] Found {len(packages)} experiment packages", file=sys.stderr)
    
    rows = []
    for pkg in packages:
        row = {}
        
        # Run info
        row["Run"] = extract_field(r'<RUN\s+accession="([^"]+)"', pkg)
        row["spots"] = extract_field(r'total_spots="([^"]+)"', pkg)
        row["bases"] = extract_field(r'total_bases="([^"]+)"', pkg)
        bytes_val = extract_field(r'size="([^"]+)"', pkg)
        row["bytes"] = bytes_val
        if bytes_val and bytes_val != "NA":
            try:
                row["size_MB"] = str(round(int(bytes_val) / 1024 / 1024, 1))
            except ValueError:
                row["size_MB"] = ""
        else:
            row["size_MB"] = ""
        
        # Experiment
        row["Experiment"] = extract_field(r'<EXPERIMENT\s+accession="([^"]+)"', pkg)
        
        # Study
        row["SRAStudy"] = extract_field(r'<STUDY_REF\s+accession="([^"]+)"', pkg)
        row["BioProject"] = extract_field(r'BioProject">([^<]+)</EXTERNAL_ID>', pkg)
        row["study_title"] = extract_field(r'<STUDY_TITLE>([^<]+)</STUDY_TITLE>', pkg)
        row["study_alias"] = extract_field(r'<STUDY[^>]*alias="([^"]+)"', pkg)
        
        # Library
        row["LibraryStrategy"] = extract_field(r'<LIBRARY_STRATEGY>([^<]+)</LIBRARY_STRATEGY>', pkg)
        row["LibrarySource"] = extract_field(r'<LIBRARY_SOURCE>([^<]+)</LIBRARY_SOURCE>', pkg)
        row["LibrarySelection"] = extract_field(r'<LIBRARY_SELECTION>([^<]+)</LIBRARY_SELECTION>', pkg)
        row["LibraryLayout"] = extract_field(r'<LIBRARY_LAYOUT>\s*<([^/\s>]+)', pkg)
        row["LibraryName"] = extract_field(r'<LIBRARY_NAME>([^<]*)</LIBRARY_NAME>', pkg)
        
        # Platform
        row["Platform"] = "ILLUMINA"
        row["Model"] = extract_field(r'<INSTRUMENT_MODEL>([^<]+)</INSTRUMENT_MODEL>', pkg)
        
        # Sample
        row["Sample"] = extract_field(r'<SAMPLE[^>]*accession="([^"]+)"', pkg)
        row["BioSample"] = extract_field(r'BioSample">([^<]+)</EXTERNAL_ID>', pkg)
        row["TaxID"] = extract_field(r'<TAXON_ID>([^<]+)</TAXON_ID>', pkg)
        row["ScientificName"] = extract_field(r'<SCIENTIFIC_NAME>([^<]+)</SCIENTIFIC_NAME>', pkg)
        
        # Sample name/title
        row["sample_name"] = extract_field(r'<SAMPLE\s+alias="([^"]+)"', pkg)
        
        # Sample title - from SAMPLE > TITLE (not the first TITLE which is experiment)
        # Find the SAMPLE section and extract TITLE from inside it
        sample_section = extract_field(r'(<SAMPLE[^>]*>.*?</SAMPLE>)', pkg)
        if sample_section:
            row["sample_title"] = extract_field(r'<TITLE>([^<]+)</TITLE>', sample_section)
        else:
            row["sample_title"] = ""
        
        # Experiment title
        row["experiment_title"] = extract_field(r'<TITLE>([^<]+)</TITLE>', pkg)
        
        # Sample attributes
        attrs = {}
        attr_matches = re.findall(
            r'<SAMPLE_ATTRIBUTE>\s*<TAG>([^<]+)</TAG>\s*<VALUE>([^<]*)</VALUE>\s*</SAMPLE_ATTRIBUTE>',
            pkg
        )
        for tag, val in attr_matches:
            attrs[tag.strip()] = val.strip()
        
        row["source"] = attrs.get("source_name", attrs.get("tissue", ""))
        row["Sex"] = attrs.get("Sex", attrs.get("sex", ""))
        row["treatment"] = attrs.get("treatment", "")
        row["time_point"] = attrs.get("time point", "")
        row["cell_type"] = attrs.get("cell type", "")
        row["age"] = attrs.get("age", "")
        row["strain"] = attrs.get("strain", "")
        
        # Submission
        row["submission_center"] = extract_field(r'center_name="([^"]+)"', pkg)
        row["submission_date"] = extract_field(r'<SUBMISSION[^>]*accession="([^"]+)"', pkg)
        
        # Sample URL / experiment URL (construct)
        if row["Sample"]:
            row["sample_url"] = f"https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc={row['sample_name']}"
        
        if row["Run"]:
            rows.append(row)
    
    print(f"[XML] Parsed {len(rows)} run records", file=sys.stderr)
    return rows


def write_csv(rows, filepath):
    """Write SRA RunInfo CSV."""
    if not rows:
        print("[ERROR] No rows to write to CSV", file=sys.stderr)
        return False
    
    fields = [
        "Run", "ReleaseDate", "LoadDate", "spots", "bases", "spots_with_mates",
        "avgLength", "size_MB", "AssemblyName", "download_path", "Experiment",
        "LibraryName", "LibraryStrategy", "LibrarySelection", "LibrarySource",
        "LibraryLayout", "InsertSize", "InsertDev", "Platform", "Model",
        "SRAStudy", "BioProject", "Study_PubChem_id", "ProjectID", "Sample",
        "BioSample", "SampleType", "TaxID", "ScientificName", "SampleName",
        "g1k_pop_code", "source", "g1k_analysis_group", "Subject_ID", "Sex",
        "Disease", "Tumor", "Affection_Status", "Analyte_Type",
        "Histological_Type", "Body_Site", "CenterName", "Submission",
        "dbgap_study_accession", "Consent", "RunHash", "ReadType",
        "Platform_Model", "RunSize", "FastqSize", "IsAligned",
        "Alignment_Score", "Is_sra_valid", "Is_sra_demultiplexed",
        "Load_Date", "Release_Date", "Load_Time", "Release_Time", "bytes",
        "bases_std", "experiment_title", "experiment_url", "gal_file",
        "library_name", "mbases", "mbits", "project_name", "project_url",
        "read_groups", "sample_name", "sample_title", "sample_url",
        "sra_download_url", "submission_center", "submission_date",
        "submission_label", "submission_url", "sra_study_url", "study_alias",
        "study_title"
    ]
    
    os.makedirs(os.path.dirname(filepath), exist_ok=True)
    with open(filepath, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fields, extrasaction="ignore", restval="")
        writer.writeheader()
        writer.writerows(rows)
    
    print(f"[OK] CSV: {filepath} ({len(rows)} rows)", file=sys.stderr)
    return True


def write_run_accessions(rows, filepath):
    """Write run_accessions.txt (one SRR per line)."""
    os.makedirs(os.path.dirname(filepath), exist_ok=True)
    with open(filepath, "w") as f:
        for row in rows:
            if row.get("Run"):
                f.write(row["Run"] + "\n")
    print(f"[OK] Run accessions: {filepath} ({len(rows)} accessions)", file=sys.stderr)


def main():
    if len(sys.argv) > 1:
        meta_dir = sys.argv[1]
    else:
        meta_dir = "data/metadata"
    
    sra_dir = os.path.join(os.path.dirname(meta_dir), "raw_sra")
    
    csv_path = os.path.join(meta_dir, "SraRunTable.csv")
    acc_path = os.path.join(sra_dir, "run_accessions.txt")
    
    # Fetch XML
    print(f"[INFO] Fetching SRA data for {BIOPROJECT}", file=sys.stderr)
    xml_data = fetch_xml(SRA_UIDS)
    
    # Parse
    rows = extract_run_info(xml_data)
    
    if not rows:
        print("[ERROR] No run records extracted. XML may be malformed.", file=sys.stderr)
        sys.exit(1)
    
    # Write outputs
    write_csv(rows, csv_path)
    write_run_accessions(rows, acc_path)
    
    # Summary
    print(f"\n[DONE] SRA RunInfo summary:", file=sys.stderr)
    print(f"  Total runs: {len(rows)}", file=sys.stderr)
    print(f"  CSV: {csv_path}", file=sys.stderr)
    print(f"  Accessions: {acc_path}", file=sys.stderr)


if __name__ == "__main__":
    main()
