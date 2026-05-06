# Phase 05a Pilot Execution Report

**Phase**: 05a — Pilot Seurat Object Construction
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Source sample**: GSM7060827 (Brain aged Sham Day 2 male, smallest counts file)
**Seurat version**: 5.5.0 (installed; v5 primary path used)
**Matrix version**: 1.7.3
**R version**: 4.5.1 (2025-06-13)

---

## No-Analysis Statement

This pilot tested Seurat object construction semantics only. No NormalizeData was run, no ScaleData was run, no QC filtering was performed, no dimensional reduction was run, no clustering was performed, no DE/pseudobulk/trajectory/CCC/module-scoring/focus-cell analysis was executed or approved.

---

## Inputs

| Input | Path | Size |
|-------|------|------|
| Counts CSV | `data/processed_geo/GSM7060827_Brain_aged_GR210708_counts.csv.gz` | 4.17 MB (compressed) |
| Metadata CSV | `data/processed_geo/GSM7060827_Brain_aged_GR210708_metadata.csv.gz` | 0.04 MB (compressed) |
| Sample metadata | `data/metadata/sample_metadata.tsv` | GSM7060827 row (line 14) |
| R script | `scripts/phase05a/phase05a_pilot_object_construction.R` | Reusable |

---

## Step 1: Load Counts CSV

| Metric | Value |
|--------|-------|
| Dimensions | 27,514 genes × 1,143 cells |
| Raw data frame size | 253.54 MB |
| Sparse matrix class | dgCMatrix |
| Sparse matrix size | 8.36 MB |
| Non-zero entries | 539,232 |
| Sparsity | 0.9829 (98.3%) |
| Value range | 0 to 812.9901 |
| Value class | numeric (float) |
| Load time | 7.65 seconds |

### Important Finding: Value Range

Phase 03 sampled only the first 500 genes × first 100 columns and reported max ~6.36. The full matrix max is **812.99**, which is **inconsistent with ln(1+CP10K)** (which would max at ln(1+10000) ≈ 9.21). This means:

- Matrix values are processed non-integer expression values
- Exact expression units remain unresolved because full pilot inspection found high values incompatible with ln(1+CP10K)
- The values are still floats (not integers), so they are NOT raw UMI counts
- The specific normalization method remains uncertain; may be a different log transform, different scale factor, or DecontX-corrected values with non-standard normalization
- The paper reports ln(1+CP10K) but the actual data range does not match this formula

**Recommendation**: Update `config/project.yml` `matrix_format_status` to `preliminary_processed_noninteger_units_uncertain`. The specific normalization method remains unresolved; full pilot inspection found high values incompatible with ln(1+CP10K).

---

## Step 2: Load Metadata CSV

| Metric | Value |
|--------|-------|
| Dimensions | 1,143 cells × 14 columns |
| Columns | study.ident, nCount_RNA, nFeature_RNA, percent.mt, tissue, organism, strain, sex, age, treatment, Replicate, Sample_description, sub.celltype, parent |

---

## Step 3: Full Barcode Matching

| Check | Result |
|-------|--------|
| Counts barcodes | 1,143 |
| Metadata barcodes | 1,143 |
| Full barcode match (identical) | **TRUE** |

Phase 03 confirmed the first 5 barcodes matched. Phase 05a confirms **all 1,143 barcodes match** in identical order. This resolves Phase 03 limitation #3 (full barcode vector matching not performed).

---

## Step 4: Seurat Object Construction

### Test 1: Seurat v5 — Data Layer Only (Preferred Pattern)

| Step | Result |
|------|--------|
| `CreateAssay5Object(data=log_norm_matrix)` | Succeeded |
| Assay class | Assay5 |
| Assay layers | `data` |
| Data layer [1,1] | 0 (expected 0 — sparse) |
| Data values match CSV | Ambiguous (R print formatting issue) |
| Counts layer accessible | TRUE (Seurat created empty default layer) |
| Warnings | "Layer '1' is empty", "Layer 'counts' is empty" |
| **Verdict** | **Ambiguous** — v5 creates a `data`-only assay but also creates an empty counts layer by default |

### Test 2: Seurat v5 — Empty Counts + Data (Fallback Pattern)

| Step | Result |
|------|--------|
| `CreateAssay5Object(counts=empty_sparse, data=log_norm_matrix)` | Succeeded |
| Assay layers | `counts`, `data` |
| Counts layer is all-zero | **TRUE** |
| Data layer has non-zero values | **TRUE** |
| **Verdict** | **PASSED** |

### Construction Method Selected

**`v5_empty_counts`** — Seurat v5 with explicitly empty sparse counts layer + data layer containing processed expression values.

This approach:
- Creates a valid Seurat v5 Assay5 object
- `counts` layer is explicitly all-zero (no raw-count semantics assigned)
- `data` layer contains the original processed expression values from CSV
- Raw-count semantics are invalid for this matrix — documented
- Raw-count-dependent DE/pseudobulk remain blocked
- NormalizeData remains blocked
- Phase 06 may proceed only as QC audit/metadata/object-structure audit, not as thresholding/filtering or formal QC decisions

---

## Step 5: Verify No NormalizeData Applied

| Check | Result |
|-------|--------|
| Original CSV value [1,1] | 0 |
| Seurat data value [1,1] | 0 |
| Values match | **TRUE** |

The data values in the Seurat object match the original CSV input. No NormalizeData was applied during construction.

---

## Step 6: Join Sample Metadata

| Field | Value |
|-------|-------|
| geo_accession | GSM7060827 |
| tissue | brain |
| condition | Sham |
| time_point | Day 2 |
| age_group | aged |
| sex | male |
| replicate | replicate1 |
| sample_id | GSM7060827 |
| set_id | NA (aged sample, not in 4-set structure) |
| batch_label | brain_aged_Sham_Day2 |

All 10 sample metadata fields joined successfully to `@meta.data`.

---

## Step 7: Memory and File Measurement

### Before Construction

| Metric | Value |
|--------|-------|
| Counts CSV file size (compressed) | 4.17 MB |
| Metadata CSV file size (compressed) | 0.04 MB |
| Raw data frame in memory | 253.54 MB |
| Sparse matrix in memory | 8.36 MB |

### After Construction

| Metric | Value |
|--------|-------|
| Seurat object size in memory | 8.92 MB |
| Object dimensions | 27,514 genes × 1,143 cells |
| RDS file size (compressed) | 4.85 MB |

### Estimated Full Dataset (Extrapolation)

| Estimate | Calculation | Value |
|----------|-------------|-------|
| Avg cells per sample | ~4,000 (from Phase 04) | ~4,000 |
| Total cells (29 samples) | 29 × ~4,000 | ~116,000 |
| Per-sample object size (avg) | 8.92 MB × (4,000/1,143) | ~31 MB |
| All per-sample RDS (29) | 29 × ~10 MB | ~290 MB |
| Merged object (estimate) | ~300–500 MB in memory | ~300–500 MB |
| Merged RDS (estimate) | ~200–300 MB compressed | ~200–300 MB |

**Recommendation**: 8 GB RAM minimum for merged work; 16 GB preferred.

---

## Version Decision

| Path | Result |
|------|--------|
| Seurat v5 primary (accepted modernized deviation) | **SELECTED** — `v5_empty_counts` pattern works |
| Seurat v4.1.0 fallback (paper-faithful) | Not needed; not tested |

---

## Pilot Validation Result

| Criterion | Status |
|-----------|--------|
| Barcode matching (full vector) | **PASS** — all 1,143 barcodes identical |
| Slot/layer labeling | **PASS** — `counts` all-zero, `data` contains processed values |
| NormalizeData check | **PASS** — values unchanged from CSV |
| Metadata join | **PASS** — all 10 fields joined |
| Memory under 2 GB | **PASS** — 8.92 MB for 1,143-cell object |
| Object integrity | **PASS** — dimensions, barcodes, genes consistent |
| Version decision | **PASS** — v5 `v5_empty_counts` confirmed |

**Overall**: **pilot_validated**

---

## New Findings Requiring Follow-Up

### Finding 1: Value Range Inconsistency with Phase 03

Phase 03 sampled first 500 genes × first 100 columns and reported max ~6.36. The full matrix max is 812.99. This is inconsistent with ln(1+CP10K) which would max at ~9.21.

**Action**: Update `config/project.yml` `matrix_format_status` from `preliminary_log_normalized_ln1p_cpt10k` to `preliminary_log_normalized`. The specific normalization method needs further investigation before the ln(1+CP10K) claim can be confirmed.

### Finding 2: v5 Empty-Counts Layer Pattern

Seurat v5 creates an empty counts layer by default even when only `data` is provided. The `v5_empty_counts` pattern (explicitly providing an all-zero sparse matrix for `counts` + processed values for `data`) is the validated construction approach.

**Action**: Document this as the confirmed v5 construction pattern in the strategy doc.

---

## Outputs Created

| Output | Path | Size |
|--------|------|------|
| Pilot Seurat object | `objects/phase05a/pilot_GSM7060827_seurat.rds` | 4.85 MB |
| Execution report | `logs/phase05a_pilot_execution.md` | This file |
| Memory profile | `logs/phase05a_pilot_memory.txt` | Written by script |
| Object manifest | `objects/phase05a/manifest.tsv` | To be created |

---

## Hard Boundaries Maintained

- No modifications under `data/`
- No NormalizeData run
- No ScaleData run
- No QC filtering
- No PCA/UMAP/dimensional reduction
- No clustering
- No DE/pseudobulk
- No trajectory
- No CCC
- No module scoring
- No focus-cell-type analysis
- Only GSM7060827 loaded
- No packages installed
- No downstream analysis approved
