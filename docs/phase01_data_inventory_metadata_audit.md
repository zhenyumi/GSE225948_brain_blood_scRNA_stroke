# Phase 01: Data Inventory and Metadata Audit

**Phase**: 01 — Data Inventory and Metadata Audit
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS_WITH_WARNINGS

---

## No-Analysis Statement

This phase performed inventory-level inspection only. No formal biological analysis was conducted. No expression matrices were read, no Seurat or Scanpy objects were created, no differential expression was tested, no pseudobulk analysis was run, no trajectory inference was attempted, no cell-cell communication was inferred, no pathway analysis was performed, and no cell-type-specific analysis was executed. This report does not claim raw counts, valid DE, valid pseudobulk, valid trajectory, valid CCC, or validated focus-cell-type analysis.

---

## Project Facts

| Field | Value |
|-------|-------|
| GEO accession | GSE225948 |
| BioProject | PRJNA938082 |
| SRA Study | SRP424227 |
| Source paper | references/Source_paper.pdf |
| Species | Mus musculus |
| Platform | Illumina NextSeq 500 / GPL19057 |
| Phase 01-time stage | analysis-planning only |
| Phase 01-time matrix_format_status | unknown_needs_validation |

---

## Inputs Inspected

| File or Directory | What Was Inspected |
|-------------------|--------------------|
| `AGENTS.md` | Full content |
| `plan.md` | Full content |
| `docs/ANALYSIS_BOUNDARIES.md` | Full content |
| `docs/METHOD_REFERENCE_POLICY.md` | Full content |
| `docs/processed_file_format.md` | Full content |
| `README.md` | Full content |
| `config/project.yml` | Full content |
| `references/reference_manifest.tsv` | Full content |
| `data/metadata/sample_metadata.tsv` | Full content (30 lines including header) |
| `data/metadata/SraRunTable.csv` | Full content (30 lines including header) |
| `data/metadata/processed_files_manifest.tsv` | Full content (59 lines including header) |
| `data/metadata/download_manifest.tsv` | Full content (5 lines including header) |
| `data/raw_sra/run_accessions.txt` | Full content (29 lines) |
| `checksums/sha256sum.txt` | Full content (67 lines) |
| `data/raw_geo/` | Directory listing and file sizes |
| `data/processed_geo/` | Directory listing and file count |
| `data/metadata/` | Directory listing |

## Files Intentionally Not Inspected

| File Category | Reason |
|---------------|--------|
| All `*_counts.csv.gz` in `data/processed_geo/` (29 files) | Large expression matrices; not read during planning-only phase |
| All `*_metadata.csv.gz` in `data/processed_geo/` (29 files) | Cell-level metadata; not opened during inventory phase |
| `data/raw_geo/GSE225948_RAW.tar` | Large archive (540 MB); presence and size recorded, content not re-extracted |
| `data/raw_geo/GSE225948_series_matrix.txt.gz` | GEO series matrix; not decompressed or parsed |
| `data/raw_geo/GSE225948_family.soft.gz` | GEO SOFT format; not decompressed or parsed |
| `data/raw_geo/GSE225948_family.xml.tgz` | GEO MINiML format; not decompressed or parsed |
| `references/Source_paper.pdf` | Reserved for Phase 02 source paper method audit |
| `data/metadata/sample_metadata.csv` | Duplicate of sample_metadata.tsv; not read |

---

## Metadata Table Summaries

### sample_metadata.tsv

- **Rows**: 29 (excluding header)
- **Columns**: 21
- **Column names**: geo_accession, sample_title, gsm, srr, biosample, bioproject, organism, platform, library_strategy, library_source, library_layout, tissue_or_source, condition, time_point, age_group, treatment, replicate, sex, cell_type, strain, raw_file_or_processed_file
- **GSM range**: GSM7060815 – GSM7060843
- **SRR range**: SRR23601432 – SRR23601460
- **BioSample range**: SAMN33425159 – SAMN33425187
- **All bioproject values**: PRJNA938082
- **All organism values**: Mus musculus
- **All library_strategy values**: RNA-Seq
- **All library_source values**: TRANSCRIPTOMIC SINGLE CELL
- **All library_layout values**: PAIRED
- **All platform values**: ILLUMINA
- **Empty columns** (all 29 rows blank): cell_type, strain, treatment

### SraRunTable.csv

- **Rows**: 29 (excluding header)
- **Columns**: 67
- **Key ID columns**: Run (SRR), LibraryName (GSM), BioSample, BioProject, SRAStudy
- **All BioProject values**: PRJNA938082
- **All SRAStudy values**: SRP424227
- **Platform/Model**: ILLUMINA / NextSeq 500
- **ScientificName**: Mus musculus
- **TaxID**: 10090

### processed_files_manifest.tsv

- **Rows**: 58 (excluding header)
- **Columns**: 8 (file_path, file_name, source_url, file_size, download_date, accession, description, sha256)
- **Accession values**: GSM7060815 – GSM7060843 (each appears twice: once for counts, once for metadata)
- **Source URL**: All from https://ftp.ncbi.nlm.nih.gov/geo/series/GSE225nnn/GSE225948/suppl/GSE225948_RAW.tar

### download_manifest.tsv

- **Rows**: 4 (excluding header)
- **Columns**: 8 (same schema as processed_files_manifest.tsv)
- **Covers**: 4 raw_geo files (GSE225948_family.soft.gz, GSE225948_family.xml.tgz, GSE225948_RAW.tar, GSE225948_series_matrix.txt.gz)

### run_accessions.txt

- **Rows**: 29
- **Content**: plain SRR accession list, one per line
- **Range**: SRR23601460 – SRR23601432 (descending order)

---

## Accession Reconciliation Summary

### GSM / SRR / BioSample Mapping

GSM/SRR/BioSample identifiers reconcile between `sample_metadata.tsv` and `SraRunTable.csv`, while `processed_files_manifest.tsv` confirms GSM-level processed file coverage. Specifically:

- 29 unique GSM accessions present in `sample_metadata.tsv`
- 29 unique SRR accessions present in `sample_metadata.tsv` and `SraRunTable.csv`
- 29 unique BioSample IDs present in `sample_metadata.tsv` and `SraRunTable.csv`
- Each GSM maps 1:1 to exactly one SRR and one BioSample in both tables
- All 29 GSMs appear in `processed_files_manifest.tsv` (each with 2 file entries)

### Sample Unit Clarification

For downstream wording, a GSM is one independent pooled experiment / library / SRR / BioSample-level sample, not one individual mouse. The validated canonical reference is `docs/SAMPLE_UNIT_REFERENCE.md`.

- Young brain groups contain n = 4 independent GSM-level pooled experiments per condition; the source paper and GEO protocol state that 4-5 hemispheres were pooled for each brain experiment.
- Young blood groups contain n = 4 GSM-level pooled experiments for Sham D02 and Stroke D02, and n = 3 for Stroke D14; the source paper and GEO protocol state that blood from two mice was pooled for each blood experiment.
- Aged brain groups are sparse (n = 1-2 per sex/condition/time stratum); aged blood is absent.
- Do not describe local processed files as per-mouse expression data. Individual mouse-level expression values are not recoverable from the current processed matrices.

### Full GSM–SRR–BioSample Mapping

| GSM | SRR | BioSample |
|-----|-----|-----------|
| GSM7060815 | SRR23601460 | SAMN33425187 |
| GSM7060816 | SRR23601459 | SAMN33425186 |
| GSM7060817 | SRR23601458 | SAMN33425185 |
| GSM7060818 | SRR23601457 | SAMN33425184 |
| GSM7060819 | SRR23601456 | SAMN33425183 |
| GSM7060820 | SRR23601455 | SAMN33425182 |
| GSM7060821 | SRR23601454 | SAMN33425181 |
| GSM7060822 | SRR23601453 | SAMN33425180 |
| GSM7060823 | SRR23601452 | SAMN33425179 |
| GSM7060824 | SRR23601451 | SAMN33425178 |
| GSM7060825 | SRR23601450 | SAMN33425177 |
| GSM7060826 | SRR23601449 | SAMN33425176 |
| GSM7060827 | SRR23601448 | SAMN33425175 |
| GSM7060828 | SRR23601447 | SAMN33425174 |
| GSM7060829 | SRR23601446 | SAMN33425173 |
| GSM7060830 | SRR23601445 | SAMN33425172 |
| GSM7060831 | SRR23601444 | SAMN33425171 |
| GSM7060832 | SRR23601443 | SAMN33425170 |
| GSM7060833 | SRR23601442 | SAMN33425169 |
| GSM7060834 | SRR23601441 | SAMN33425168 |
| GSM7060835 | SRR23601440 | SAMN33425167 |
| GSM7060836 | SRR23601439 | SAMN33425166 |
| GSM7060837 | SRR23601438 | SAMN33425165 |
| GSM7060838 | SRR23601437 | SAMN33425164 |
| GSM7060839 | SRR23601436 | SAMN33425163 |
| GSM7060840 | SRR23601435 | SAMN33425162 |
| GSM7060841 | SRR23601434 | SAMN33425161 |
| GSM7060842 | SRR23601433 | SAMN33425160 |
| GSM7060843 | SRR23601432 | SAMN33425159 |

### Other Accessions

| Accession Type | Value | Source |
|----------------|-------|--------|
| GEO Series | GSE225948 | config/project.yml, README.md |
| BioProject | PRJNA938082 | sample_metadata.tsv, SraRunTable.csv |
| SRA Study | SRP424227 | SraRunTable.csv |
| Platform | ILLUMINA NextSeq 500 / GPL19057 | SraRunTable.csv, README.md |

---

## Processed File Pairing Summary

### By Manifest and Filename Only

Each of the 29 GSMs has exactly 2 processed files in `data/processed_geo/`:

- `{GSM}_{sample_label}_counts.csv.gz` — described in manifest as "Processed count matrix (CSV)"
- `{GSM}_{sample_label}_metadata.csv.gz` — described in manifest as "Processed count matrix (CSV)"

The manifest description is identical for both file types; this is a manifest documentation issue, not a file-content claim. The `counts` suffix and `metadata` suffix in filenames are inventory facts only and must not be interpreted as proof of raw UMI counts or validated cell-level metadata.

### File Naming Pattern

| Tissue Group | Filename Prefix | GSM Range | Count |
|-------------|-----------------|-----------|-------|
| Brain (young) | `{GSM}_Brain_GR*` | GSM7060815 – GSM7060826 | 12 |
| Brain (aged) | `{GSM}_Brain_aged_GR*` | GSM7060827 – GSM7060832 | 6 |
| Blood (young) | `{GSM}_Blood_GR*` | GSM7060833 – GSM7060843 | 11 |

The `Brain_aged` prefix in filenames is an inventory observation, not an annotation. Phase 07 must audit actual metadata labels against source-paper terminology.

### File Size Ranges (from manifest)

| File Type | Min Size | Max Size |
|-----------|----------|----------|
| `*_counts.csv.gz` | ~4.0 MB (GSM7060827) | ~33.7 MB (GSM7060822) |
| `*_metadata.csv.gz` | ~35 KB (GSM7060827) | ~196 KB (GSM7060833) |

---

## Local Data Categories

| Category | Contents | Count / Size |
|----------|----------|-------------|
| GEO raw archive/metadata | `data/raw_geo/` | 4 files (540 MB total) |
| GEO processed per-sample files | `data/processed_geo/` | 58 files (29 counts + 29 metadata) |
| SRA metadata only | `data/raw_sra/` | 1 file (run_accessions.txt); no FASTQ downloaded |
| Checksums/manifests | `checksums/` | 1 file (sha256sum.txt, 67 entries) |
| Project metadata | `data/metadata/` | 5 files |

### Raw GEO Files Detail

| File | Size |
|------|------|
| GSE225948_RAW.tar | 540,252,160 bytes (~540 MB) |
| GSE225948_series_matrix.txt.gz | 4,843 bytes |
| GSE225948_family.soft.gz | 5,296 bytes |
| GSE225948_family.xml.tgz | 5,567 bytes |

---

## Checksum Manifest Presence Summary

The file `checksums/sha256sum.txt` contains 67 entries covering:

- 4 files in `data/raw_geo/`
- 58 files in `data/processed_geo/`
- 5 files in `data/metadata/`

SHA256 hash values are also recorded in:
- `processed_files_manifest.tsv` — one sha256 column for each of 58 processed files
- `download_manifest.tsv` — one sha256 column for each of 4 raw_geo files

At the manifest level, the sha256 values recorded in `processed_files_manifest.tsv` and `download_manifest.tsv` are consistent with the corresponding entries in `checksums/sha256sum.txt`. This is a manifest-level consistency check only. Phase 01 did not re-hash any large files to verify current file integrity on disk. Future phases may choose to run `shasum -a 256 -c checksums/sha256sum.txt` to re-verify file integrity.

---

## Issues and Uncertainties

| # | Description | Classification |
|---|-------------|----------------|
| 1 | `cell_type`, `strain`, and `treatment` columns in `sample_metadata.tsv` are empty for all 29 rows. These fields exist structurally but carry no data. | Metadata gap — no data loss implied; cell_type may be in per-cell metadata files |
| 2 | Aged group replicate labels may be reused across sex or subgroup strata (e.g., GSM7060827 "aged Sham Day 2 replicate1 (male)" and GSM7060828 "aged Sham Day 2 replicate1 (female)" share the same replicate number). Replicate numbering requires source-paper clarification and Phase 04 validation before formal use. | Candidate design warning for Phase 04 |
| 3 | No aged Sham Day 14 samples exist in the current dataset. This is a candidate design gap that Phase 04 must evaluate before approving aged subacute comparisons. | Candidate design warning for Phase 04 |
| 4 | Aged group samples have fewer replicates (1–2 per condition/sex) compared to young group samples (4 replicates per condition). Phase 04 must assess whether this supports formal sample-level inference. | Candidate design warning for Phase 04 |
| 5 | `SraRunTable.csv` `Sex` field appears empty for peripheral blood rows, while `sample_metadata.tsv` records `sex=male` for all blood samples. This cross-source sex-field mismatch requires Phase 04 validation. | Candidate design warning for Phase 04 |
| 6 | `processed_files_manifest.tsv` uses the same description ("Processed count matrix (CSV)") for both `*_counts.csv.gz` and `*_metadata.csv.gz` files. This is a manifest documentation inconsistency, not a data-content claim. | Minor manifest issue |
| 7 | File names use `Brain_aged` prefix for aged brain samples versus `Brain` for young brain samples. This naming pattern is an inventory fact; actual annotation labels must be audited in Phase 07. | Observation — not an issue per se |

---

## Matrix Format Status

At Phase 01, the processed matrix format remained **unknown_needs_validation**. Later validation updated the current project status to `preliminary_processed_noninteger_units_uncertain`. The `*_counts.csv.gz` file suffix must not be interpreted as proof of raw UMI counts, and raw-count-dependent downstream analysis remains blocked from these processed matrices.

---

## Focus Cell Type Status

Microglia, astrocytes, and neurons remain **focus hints pending validation** and **biological priorities, not assumed detected cell types**. Their presence, exact naming, annotation reliability, and sample-level support must be validated in Phase 07 and Phase 08 before any focused analysis is planned.

---

## Validation Gate Result

**PASS_WITH_WARNINGS**

### Rationale

- All 29 GSM/SRR/BioSample accessions reconcile between `sample_metadata.tsv` and `SraRunTable.csv`, and `processed_files_manifest.tsv` confirms GSM-level processed file coverage for all 29 GSMs.
- Each GSM has a paired counts file and metadata file present in `data/processed_geo/`.
- Checksum manifest exists and is internally consistent at the manifest level.
- Warnings exist regarding empty metadata columns, replicate numbering, design gaps, and cross-source field mismatches. These are candidate design warnings deferred to Phase 04 validation.
- No stop conditions are triggered.

### Stop Conditions

None triggered.

---

## What Must Not Be Inferred

- Do not infer expression units, raw-count status, or normalization state from file names or manifest descriptions.
- Do not infer cell-type presence, annotation reliability, or valid biological comparisons from metadata column names or sample titles.
- Do not infer valid contrasts, group definitions, or replicate structure from sample titles alone.
- Do not infer that aged/young or brain/blood comparisons are statistically valid before Phase 04 design validation.
- Do not infer file integrity from manifest-level consistency; on-disk re-verification was not performed in Phase 01.

---

## Files Created or Updated

| File | Action |
|------|--------|
| `docs/phase01_data_inventory_metadata_audit.md` | Created |

## Files Intentionally Not Touched

- All files under `data/`
- `references/Source_paper.pdf`
- `AGENTS.md`, `plan.md`, `README.md`, `config/project.yml`
- All other `docs/` files

---

## Next Recommended Phase

**Phase 02: Source Paper Method Audit** — extract paper-supported experimental design, sample definitions, processing workflow, annotation strategy, comparisons, and limitations from `references/Source_paper.pdf`, using the Phase 01 inventory report as context.
