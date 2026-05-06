# GSE225948 Brain and Blood scRNA-seq Stroke Project

## Current Stage

This repository is a planning-first and governance-controlled workspace for GEO series `GSE225948` and BioProject `PRJNA938082`.

Current status: phases through 11c have been completed. Phase 11b executed exploratory cell-level MAST DE for approved parent-label comparisons, followed by the 2026-05-03 `max.cells.per.ident=2000` remediation. Phase 11d supplemental Cd47 visualization is planned with prompt ready, but not executed. These results and planned plots are exploratory and must not be presented as confirmatory sample-level inference.

The GEO processed matrices are not raw UMI counts. Their current status is `preliminary_processed_noninteger_units_uncertain` in `config/project.yml`; raw-count-dependent workflows remain blocked unless raw counts are obtained or a later decision log justifies a method-supported alternative.

## Project Goal

The goal is to build a reproducible, evidence-driven framework for later analysis of brain and peripheral blood single-cell RNA-seq data after experimental stroke. Future Codex work should first validate the data inventory, source-paper methods, matrix format, sample design, and annotation reliability before choosing comparisons, thresholds, statistical models, or focused cell-type analyses.

## Data Sources

| Field | Current project fact |
|-------|----------------------|
| GEO accession | `GSE225948` |
| BioProject | `PRJNA938082` |
| Source paper | `references/Source_paper.pdf` |
| Species | `Mus musculus` |
| Platform in current metadata | Illumina NextSeq 500 / `GPL19057` |
| Current local data | GEO processed files plus GEO/SRA metadata |
| Current analysis mode | Planning-first governance with completed exploratory Phase 11b DE |
| Processed matrix status | `preliminary_processed_noninteger_units_uncertain` |

The source paper at `references/Source_paper.pdf` is the highest-priority scientific reference for experimental design, original processing, annotation, comparisons, and limitations. GEO/SRA metadata and official method documentation must be used to confirm and operationalize the paper record.

## Sample Unit and Replicate Terminology

Canonical sample wording is maintained in `docs/SAMPLE_UNIT_REFERENCE.md`.

- A GSM is one independent pooled experiment / Drop-seq library / SRA run / BioSample-level sample, represented locally by one processed count file and one processed metadata file.
- Young brain groups have n = 4 independent GSM-level pooled biological replicate experiments per condition. Each brain GSM was generated from 4-5 pooled brain hemispheres.
- Young blood has n = 4 GSM-level pooled experiments for Sham D02 and Stroke D02, and n = 3 for Stroke D14. Each blood GSM pools blood from two mice.
- Aged brain is sparse (n = 1-2 per sex/condition/time stratum); aged blood is absent.
- Do not describe GEO processed sample-level summaries as "per mouse" or "each mouse". Individual mouse-level expression values are not recoverable after pooling.
- `replicate1`-`replicate4` are replicate set/batch labels, not repeated measures on the same animal.

## Core Principles

- **Original-paper-first**: downstream methods and claims must first be checked against `references/Source_paper.pdf`.
- **Data-driven decisions**: do not infer groups, cell types, thresholds, contrasts, or statistical methods from project names or biological expectations.
- **R-first policy**: formal implementation should be in R, primarily around Seurat/Bioconductor-compatible workflows after validation. Python/Scanpy may be used only as conceptual reference unless a later decision log justifies otherwise.
- **Focus hints pending validation**: microglia, astrocytes, and neurons are biological priorities, not assumed detected cell types. They must be validated in metadata, source-paper terminology, and cell/sample support before any focused analysis.
- **Validation gates**: every analysis phase must define inputs, outputs, validation checks, stop conditions, and unsupported inferences.

## Current Project Structure

```text
GSE225948_brain_blood_scRNA_stroke/
├── README.md
├── AGENTS.md
├── plan.md
├── config/
│   └── project.yml
├── docs/
│   ├── ANALYSIS_BOUNDARIES.md
│   ├── DECISION_LOG_TEMPLATE.md
│   ├── FOCUS_CELL_TYPES.md
│   ├── METHOD_REFERENCE_POLICY.md
│   ├── OFFICIAL_REFERENCES_TO_CHECK.md
│   ├── PIPELINE_ROADMAP.md
│   └── processed_file_format.md
├── references/
│   ├── Source_paper.pdf
│   └── reference_manifest.tsv
├── data/
│   ├── raw_geo/
│   │   ├── GSE225948_RAW.tar
│   │   ├── GSE225948_series_matrix.txt.gz
│   │   ├── GSE225948_family.soft.gz
│   │   └── GSE225948_family.xml.tgz
│   ├── processed_geo/
│   │   ├── GSM7060815_*_counts.csv.gz
│   │   ├── GSM7060815_*_metadata.csv.gz
│   │   └── ... 58 files total in current inventory
│   ├── raw_sra/
│   │   └── run_accessions.txt
│   └── metadata/
│       ├── SraRunTable.csv
│       ├── sample_metadata.tsv
│       ├── sample_metadata.csv
│       ├── download_manifest.tsv
│       └── processed_files_manifest.tsv
├── scripts/
├── logs/
└── checksums/
    └── sha256sum.txt
```

## Downloaded Files and Metadata

Current local inventory includes GEO processed files and metadata generated before this planning stage:

| File or directory | Current description |
|-------------------|---------------------|
| `data/raw_geo/GSE225948_RAW.tar` | GEO supplementary archive containing processed per-sample files |
| `data/raw_geo/GSE225948_series_matrix.txt.gz` | GEO series matrix metadata file |
| `data/raw_geo/GSE225948_family.soft.gz` | GEO SOFT family file |
| `data/raw_geo/GSE225948_family.xml.tgz` | GEO MINiML family file |
| `data/processed_geo/` | Extracted per-sample `*_counts.csv.gz` and `*_metadata.csv.gz` files |
| `data/metadata/sample_metadata.tsv` | Unified sample metadata table |
| `data/metadata/SraRunTable.csv` | SRA run table for current samples |
| `data/metadata/processed_files_manifest.tsv` | Manifest for extracted processed GEO files |
| `data/raw_sra/run_accessions.txt` | SRA run accession list only; FASTQ files are not downloaded by default |

The current metadata inventory lists 29 samples and 29 SRA runs. Existing metadata summaries indicate brain and peripheral blood samples, Sham and Stroke conditions, Day 2 and Day 14 time points, young and aged groups, and male/female sex labels. These are inventory facts only; use `docs/SAMPLE_UNIT_REFERENCE.md` and `docs/phase04_sample_design_validation.md` for validated replicate-unit wording before making any sample-level statement.

## Processed Matrix Status

The processed GEO files were validated as `preliminary_processed_noninteger_units_uncertain`. They must not be treated as raw UMI counts. Current downstream use is constrained by Phase 03 and later decision logs, especially the Seurat v5 `v5_empty_counts` pattern used in Phase 05b.

- expression units remain preliminary and uncertain;
- gene-by-cell orientation and barcode compatibility were validated for approved object construction;
- raw-count-dependent workflows are not permitted from these processed matrices;
- downstream interpretation is limited by the processed non-integer matrix representation.

If Phase 03 finds that processed matrices are not raw counts, raw-count-dependent differential expression or pseudobulk analysis must not be run unless raw counts are obtained or a documented, method-supported alternative is approved.

## Future Analysis Overview

The roadmap is defined in `plan.md` and records completed phases through 11c. Later phases must continue to use the same gates before considering abundance analysis, pathway analysis, brain-blood comparison, optional cell-cell communication, optional trajectory assessment, and final reporting.

Optional analyses such as cell-cell communication and trajectory inference are not approved by default. They require explicit validation of data support, biological rationale, annotation reliability, and method documentation.

## Reproducibility and Checksums

The repository currently includes checksum records for downloaded and generated files:

```bash
shasum -a 256 -c checksums/sha256sum.txt
```

Checksum verification is an inventory action, not a biological analysis. Future phases should record whether checksums pass before using downloaded files.

## Re-running Download Scripts

Existing download and metadata scripts are retained for provenance and reproducibility:

```bash
bash scripts/01_download_geo_data.sh
bash scripts/02_prepare_geo_processed_files.sh
bash scripts/03_fetch_sra_runinfo.sh
bash scripts/04_build_metadata_tables.sh
bash scripts/99_make_checksums.sh
```

Do not run these scripts as part of the planning-only stage unless a future task explicitly authorizes that action. Do not download FASTQ files in this stage.

## Important Limits

- No data file under `data/` should be modified during planning.
- Do not run Seurat, Scanpy, differential expression, pseudobulk, trajectory, cell-cell communication, pathway analysis, or focused cell-type analysis until the relevant validation gates pass.
- Do not guess cell-type names from biology. Use the source paper, metadata fields, and validated annotations.
- Do not merge or rename cell annotations without a decision-log entry and evidence from the paper, data, and official documentation.
- Conclusions must be graded by evidence support: source-paper support, local data support, official documentation support, and deviation category.

## Recommended Next Step

For any new work, begin by reading `AGENTS.md`, `plan.md`, `docs/ANALYSIS_BOUNDARIES.md`, `docs/METHOD_REFERENCE_POLICY.md`, and `docs/SAMPLE_UNIT_REFERENCE.md`, then use only phase-approved inputs.
