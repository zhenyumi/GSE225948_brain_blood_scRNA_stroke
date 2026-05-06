# Phase 05: Seurat Object Construction Strategy

**Phase**: 05 — Seurat Object Construction Strategy
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS_WITH_WARNINGS

---

## No-Analysis Statement

This phase is a **strategy document only**. No Seurat objects were created, no pilot was run, no matrices were loaded, no analysis was performed, and no downstream method (DE, pseudobulk, trajectory, CCC, focus-cell-type analysis) was approved for execution. Phase 05 specifies the rules that must govern future object construction; it does not execute those rules.

---

## Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| `docs/phase03_matrix_format_validation.md` | Matrix format status, slot semantics, blockages, Seurat implications |
| `docs/phase04_sample_design_validation.md` | Design table, batch/set structure, grouping variables, comparison statuses |
| `docs/phase02_source_paper_method_audit.md` | Paper's preprocessing pipeline (Drop-seq, Seurat v4.1.0, Harmony) |
| `docs/phase01_data_inventory_metadata_audit.md` | Processed file structure, barcode patterns, metadata fields |
| `data/metadata/sample_metadata.tsv` | Structure cross-reference (no matrix reading) |
| `AGENTS.md` | Resource management rules |
| `plan.md` | Phase 05 requirements and validation gate |

## Files Intentionally Not Inspected

- All files under `data/processed_geo/` and `data/raw_geo/` — no matrices read
- `references/Source_paper.pdf` — already fully extracted in Phase 02
- No R, Python, or Seurat code was executed

---

## Slot/Layer Semantics

### Non-Negotiable Rule

**Do not populate a raw-counts layer with processed log-normalized values.** The processed matrices contain `ln(1 + CP10K)` log-normalized expression values, not raw integer UMI counts. Assigning raw-count semantics to processed values would silently corrupt all downstream methods that assume integer counts (DESeq2, edgeR, pseudobulk, scran normalization, or any count-dependent method). This is a **critical error** — not a minor slot mislabeling.

### Slot/Layer Status

| Seurat Slot/Layer | Intended Content | Status |
|-------------------|-----------------|--------|
| `counts` (v4 slot / v5 layer) | Raw integer UMI counts | **Not available** — no raw counts from processed files; must not be populated with log-normalized values |
| `data` (v4 slot / v5 layer) | Log-normalized expression | Primary target for processed values; exact slot/layer assignment is a **pilot-tested implementation risk** (see below) |
| `scale.data` | Z-scored expression | Not yet computed; produced by `ScaleData()` during PCA workflow; not approved by Phase 05 |

### Pilot-Tested Implementation Risk

Seurat v5 uses a different internal structure than v4 (layers vs slots). The exact mechanism for initializing an object with log-normalized values in the expression layer and an absent/empty raw-counts layer must be **pilot-tested on GSM7060827** before any full construction. Potential approaches include:

1. Initialize with `data` layer only, omitting `counts`
2. Initialize with an explicitly empty sparse matrix for `counts` and populate `data` separately
3. Use `CreateAssay5Object(data = log_norm_matrix)` without `counts` argument

Each approach has version-specific compatibility implications that cannot be resolved without running the pilot. Phase 05 identifies this as an **implementation risk requiring pilot validation**, not a solved problem.

---

## Seurat Version Guidance

### Primary Path: Seurat v5 (Accepted Modernized Deviation)

| Aspect | Detail |
|--------|--------|
| Classification | `accepted modernized deviation` per `docs/METHOD_REFERENCE_POLICY.md` |
| Rationale | Seurat v5 is the current maintained version; better memory handling for large objects; native support for multi-layer assays |
| Risk | Slot/layer semantics differ from v4; some function names and parameters changed; requires pilot validation |
| Object type | `Assay5` for assay; standard Seurat v5 object |
| Recommended action | Pilot on GSM7060827; verify `GetAssayData()` returns expected values for each layer; confirm `NormalizeData()` is not called |

### Fallback Path: Seurat v4.1.0 (Paper-Faithful)

| Aspect | Detail |
|--------|--------|
| Classification | `paper-faithful` per `docs/METHOD_REFERENCE_POLICY.md` |
| Rationale | Paper used Seurat v4.1.0; exact parameter settings documented in Phase 02 |
| Risk | Slower for large objects; less actively maintained; some features deprecated |
| Object type | Standard `Assay` object with `counts`, `data`, `scale.data` slots |
| Recommended action | Use if v5 pilot fails or if paper-faithful reproduction is prioritized |

### Decision Rule

Pilot-test Seurat v5 first on GSM7060827. If the v5 slot/layer handling proves incompatible with absent raw counts, fall back to v4.1.0. Document the chosen version in `logs/phase05_construction_log.txt` after pilot completion.

---

## Assay Strategy

| Decision | Choice | Rationale |
|----------|--------|-----------|
| Assay name | `"RNA"` | Seurat default; document that this is NOT raw RNA counts |
| Assay type | Seurat v5 `Assay5` (primary) or v4 `Assay` (fallback) | Version-dependent; pilot must resolve |
| Layer count | `data` layer populated; `counts` layer intentionally absent or empty | Per Phase 03 matrix format determination |
| NormalizeData | **Blocked** unless raw counts are obtained or a method-supported reason is documented | Data is already log-normalized; re-normalizing would produce ln(ln(1+CP10K)) — incorrect |
| ScaleData | **Later candidate operation** — not approved by Phase 05; gated to post-pilot Phase 06/07 | Z-score scaling is required for PCA; will be planned when PCA is scheduled |

---

## Construction Order: Per-Sample RDS Checkpoint

### Strategy

Per-sample Seurat objects are constructed first, saved to disk as RDS checkpoint files, then loaded and merged in a separate step. This enables per-sample QC inspection (Phase 06), re-loading of individual samples for debugging, and parallelization of construction.

### Steps (When Execution is Approved)

**Phase 5a: Single-sample pilot (GSM7060827)**

1. Read `GSM7060827_Brain_aged_GR210708_counts.csv.gz` with `read.csv(gzfile(...), row.names = 1)` into sparse matrix
2. Read `GSM7060827_Brain_aged_GR210708_metadata.csv.gz` with same approach
3. Verify barcode order matching between counts columns and metadata rows
4. Construct Seurat object per chosen version path (v5 primary, v4 fallback)
5. Verify slot/layer content:
   - `counts` layer/slot errors or returns empty (expected)
   - `data` layer/slot returns log-normalized matrix
   - No `NormalizeData()` called
6. Join sample metadata row from `sample_metadata.tsv` (GSM7060827) to `@meta.data`
7. Measure and record memory usage with `object.size()`
8. Document any Seurat version compatibility issues
9. If pilot fails on v5, document failure and switch to v4 fallback path
10. Save pilot object as `objects/phase05_pilot/GSM7060827_seurat.rds`
11. Record construction log in `logs/phase05_construction_log.txt`

**Phase 5b: Full 29-sample construction (if pilot passes)**

1. Loop through all 29 GSMs, repeating pilot steps for each
2. Save each per-sample object as `objects/phase05_per_sample/{GSM}_seurat.rds`
3. Load and merge per-sample objects with `merge()`
4. Add `set_id` batch variable for young samples (replicate1–4)
5. Save merged brain object, merged blood object, and combined object separately
6. Record final memory usage and dimensions in construction log
7. If any sample fails during construction, document failure and skip (do not block all-sample construction)

---

## Metadata Join Plan

### Per-Cell Metadata (from `*_metadata.csv.gz`)

| Field | Source File | Join Key | Content |
|-------|-----------|----------|---------|
| Cell barcode (row names) | `*_counts.csv.gz` and `*_metadata.csv.gz` | Direct | Drop-seq barcodes with sample prefix |
| `study.ident` | `*_metadata.csv.gz` | Barcode | Run identifier (e.g., `GR210708`) |
| `nCount_RNA` | `*_metadata.csv.gz` | Barcode | Float (post-normalization; not raw UMI total) |
| `nFeature_RNA` | `*_metadata.csv.gz` | Barcode | Integer (number of detected features) |
| `percent.mt` | `*_metadata.csv.gz` | Barcode | Float (mitochondrial gene percentage) |
| `sub.celltype` | `*_metadata.csv.gz` | Barcode | Candidate label; Phase 07 pending |
| `parent` | `*_metadata.csv.gz` | Barcode | Candidate label; Phase 07 pending |

### Per-Sample Metadata (from `sample_metadata.tsv`)

| Field | Join Key | Content |
|-------|----------|---------|
| `tissue` | GSM → `geo_accession` | `brain` / `peripheral blood` |
| `condition` | GSM | `Sham` / `Stroke` |
| `time_point` | GSM | `Day 2` / `Day 14` |
| `age_group` | GSM | `young` / `aged` |
| `sex` | GSM | `male` / `female` |
| `replicate` | GSM | `replicate1`–`replicate4` (batch variable for young samples) |
| `sample_id` | GSM | Full GSM accession (e.g., `GSM7060827`) |
| `set_id` | GSM | Batch grouping: `replicate1`–`replicate4` for young; `NA` for aged |
| `batch_label` | Derived | `{tissue}_{age_group}_{condition}_{time_point}` descriptive label |

### Metadata Consistency

Phase 03 confirmed that barcodes in counts file headers match metadata file rows for the first 5 entries of GSM7060827. Full barcode vector matching is deferred to pilot phase.

---

## Separate Object Strategy

### Brain and Blood Separate by Default

Brain and blood scRNA-seq data should be **constructed and validated separately by default**. The two tissues have:

- Different FACS gates (CD45hi/microglia/EC for brain; blood leukocytes)
- Different pooling strategies (4–5 hemispheres vs 2 mice)
- Different cell-type compositions (brain: microglia, BAMs, ECs; blood: monocytes, neutrophils)
- Phase 04 classification: cross-tissue comparison is **descriptive only**

Combined brain-blood objects are allowed only as a **later paper-faithful visualization/reproduction strategy** after explicit review. If combined, brain and blood samples must carry distinct `tissue` labels and be identifiable as separate groups in all downstream operations.

### Young and Aged Separate by Default

Young samples (12 brain + 11 blood) and aged samples (6 brain) have different:

- Sex composition (young: male only; aged: male + female)
- Replicate structure (young: 4 sets; aged: 1–2 per condition/sex)
- Phase 04 classification: aged-vs-young is **paper_reported_but_blocked_by_current_matrix**

Young and aged samples may be merged for visualization purposes, but any formal comparison requires Phase 04 approval (blocked unless raw counts obtained).

---

## Memory and File Estimation

### Per-Sample Estimates

| Sample Type | Cells (range) | Genes (est.) | Compressed CSV | Sparse Matrix (est.) | RAM (est.) |
|------------|--------------|-------------|---------------|---------------------|-----------|
| Smallest (GSM7060827) | 1,143 | ~15,000 | 4 MB | ~5 MB | ~50 MB |
| Largest (GSM7060833) | 6,329 | ~15,000 | 29 MB | ~20 MB | ~150 MB |
| Average | ~4,000 | ~15,000 | ~15 MB | ~12 MB | ~100 MB |

### Aggregate Estimates

| Object | Cells (est.) | Sparse Size (est.) | RAM (est.) |
|--------|-------------|-------------------|-----------|
| All 29 per-sample RDS (sequential) | ~116,000 | ~350 MB | ~500 MB–1 GB |
| Merged brain object (18 GSMs) | ~68,000 | ~150 MB | ~2–3 GB |
| Merged blood object (11 GSMs) | ~48,000 | ~100 MB | ~1–2 GB |
| Merged all 29 (if later approved) | ~116,000 | ~200 MB | ~2–4 GB |

**Assumptions**: ~15,000 genes (conservative mouse genome estimate), 99% sparsity, sparse matrix storage. RAM estimates include Seurat object overhead (metadata, graphs, reductions). Numbers are estimates only and do not replace pilot measurement.

**Recommendation**: 8 GB RAM minimum for merged work; 16 GB preferred.

### Disk Usage Plan

| Output | Path | Format | Est. Size | Retention |
|--------|------|--------|-----------|-----------|
| Per-sample RDS | `objects/phase05_per_sample/{GSM}_seurat.rds` | RDS (gzip) | ~5–20 MB each (~350 MB total) | Keep until Phase 06 QC audit complete |
| Merged brain RDS | `objects/phase05_merged_brain.rds` | RDS (gzip) | ~200 MB | Keep for downstream phases |
| Merged blood RDS | `objects/phase05_merged_blood.rds` | RDS (gzip) | ~100 MB | Keep for downstream phases |
| Construction log | `logs/phase05_construction_log.txt` | Text | ~5 KB | Keep permanent |
| Memory profile | `logs/phase05_memory_profile.txt` | Text | ~2 KB | Keep permanent |

**Total disk estimate**: ~650 MB for all per-sample + merged objects + logs.

---

## Blocked Operations (Strategy Rules)

| Operation | Status | Reason |
|-----------|--------|--------|
| `NormalizeData()` | **Blocked** unless raw counts obtained or method-supported reason documented | Data is already ln(1+CP10K); re-normalizing produces incorrect values |
| `SCTransform()` | **Blocked** | Requires raw UMI counts as input; incompatible with pre-normalized values |
| Assigning raw-count semantics to processed values | **Blocked** — critical error | Would silently corrupt all downstream count-dependent methods |
| Merging brain and blood into one analysis object | **Blocked by default** | Only allowed as later paper-faithful reproduction after explicit review |
| Running Harmony on merged objects before pilot validates batch structure | **Blocked** | Batch correction deferred to post-construction planning |
| Aggregating cells without per-GSM provenance tracking | **Blocked** | Individual GSM identity must be preserved in metadata |
| Running `ScaleData()` | **Not approved by Phase 05** | Later candidate operation gated to Phase 06/07 when PCA is scheduled |
| Running `RunPCA()`, `RunUMAP()`, `FindNeighbors()`, `FindClusters()` | **Not approved by Phase 05** | Gated to Phase 06 QC audit and Phase 07 annotation audit |
| Running any DE method (FindMarkers, MAST, etc.) | **Not approved by Phase 05** | Gated to Phase 04 design validation + Phase 07 annotation audit + method-policy review |

---

## Phase 05 Stopped Operations

Phase 05 explicitly does **not** perform the following:

| Operation | Reason |
|-----------|--------|
| Seurat object construction | Strategy only; no pilot run, no full construction |
| Matrix loading | No CSV files read or loaded into R/Python |
| Memory profiling | No objects created to measure |
| Barcode vector matching | Deferred to pilot phase |
| Gene count measurement | Deferred to pilot phase |
| Harmony batch correction | Deferred to post-construction planning |

---

## Implications for Phase 06 QC Audit

If Phase 05 pilot passes and objects are constructed, Phase 06 must:

1. Audit `nCount_RNA`, `nFeature_RNA`, and `percent.mt` distributions per sample
2. Determine whether QC thresholds are paper-supported or data-derived
3. Evaluate whether `nCount_RNA` (float, post-normalization) is suitable for QC filtering or whether a raw-count proxy is needed
4. Identify outlier samples or cells
5. Document QC thresholds with evidence grading per `docs/METHOD_REFERENCE_POLICY.md`

Phase 06 cannot begin until Phase 05 pilot passes and at least the pilot object is available for inspection.

---

## Validation Gate Result

**PASS_WITH_WARNINGS**

### Rationale

- Non-negotiable slot semantics clearly documented: assigning raw-count semantics to processed values = critical error.
- Seurat v5 primary (accepted modernized deviation) and v4.1.0 fallback (paper-faithful) paths documented.
- Matrix layer/data-slot handling is explicitly documented as a pilot-tested implementation risk.
- Per-sample RDS checkpoint strategy is specified with clear construction order.
- Metadata join plan covers 16 fields with join keys and sources.
- Memory and file estimates provided with explicit assumptions.
- Brain and blood separate by default; combined objects allowed only as later paper-faithful reproduction after explicit review.
- NormalizeData blocked; ScaleData is later candidate, not approved by Phase 05.
- All downstream methods (DE, pseudobulk, trajectory, CCC, focus-cell analysis) correctly documented as not approved by Phase 05.
- Warnings: pilot must resolve v5 slot/layer compatibility before full construction proceeds.

### Stop Conditions

None triggered. Strategy document passes as a planning-only deliverable.

---

## What Must Not Be Inferred

- Do not infer that Seurat objects were created or pilot was run — this is strategy only.
- Do not infer that `data` layer is the only valid storage target for processed values — v5 layer strategy must be pilot-tested.
- Do not infer that `NormalizeData()` is approved — it is blocked unless raw counts obtained or method-supported reason documented.
- Do not infer that `ScaleData()` is approved — it is a later candidate, not approved by Phase 05.
- Do not infer that brain-blood or aged-young merged objects are approved for formal comparison — Phase 04 design validation controls comparison eligibility.
- Do not infer that any downstream DE, pseudobulk, trajectory, CCC, or focus-cell-type analysis is approved — these remain gated by their respective validation phases.
- Do not infer that the pilot will succeed on Seurat v5 — the slot/layer implementation risk must be resolved empirically.

---

## Files Created or Updated

| File | Action |
|------|--------|
| `docs/phase05_seurat_object_construction_strategy.md` | Created |

## Files Intentionally Not Touched

- All files under `data/` — not modified
- `config/project.yml` — not modified
- `AGENTS.md`, `plan.md`, `README.md` — not modified
- `docs/phase01_data_inventory_metadata_audit.md` — not modified
- `docs/phase02_source_paper_method_audit.md` — not modified
- `docs/phase03_matrix_format_validation.md` — not modified
- `docs/phase04_sample_design_validation.md` — not modified
- No R, Python, or Seurat code was executed or written

---

## Pilot Status

**Status**: `pilot_validated` — Seurat v5 construction semantics confirmed on GSM7060827.

**Date**: 2026-05-01

**Construction method**: `v5_empty_counts` — Seurat v5 with explicitly empty sparse counts layer + data layer containing processed expression values.

**Key findings**:
- Full barcode matching: all 1,143 barcodes match between counts and metadata (resolves Phase 03 limitation #3)
- No NormalizeData applied: values match original CSV input
- Object size: 8.92 MB in memory, 4.85 MB RDS compressed
- Dimensions: 27,514 genes × 1,143 cells
- Matrix values are processed non-integer expression values; exact expression units remain unresolved because full pilot inspection found high values (max 812.99) incompatible with ln(1+CP10K)
- Raw-count-dependent DE/pseudobulk remain blocked
- NormalizeData remains blocked
- Phase 06 may proceed only as QC audit/metadata/object-structure audit, not as thresholding/filtering or formal QC decisions
- Seurat v5 `v5_empty_counts` pattern is the validated construction approach (pilot_validated)

**Detailed execution log**: `logs/phase05a_pilot_execution.md`
**Memory profile**: `logs/phase05a_pilot_memory.txt`
**Pilot object**: `objects/phase05a/pilot_GSM7060827_seurat.rds`
**Object manifest**: `objects/phase05a/manifest.tsv`

---

## Next Recommended Phase

**Phase 06: QC Audit and Cell/Sample Summaries** — plan QC summaries and cell/sample audit metrics. Phase 06 requires at least the pilot Seurat object to exist (after Phase 05 pilot passes) and cannot begin until object construction is validated.
