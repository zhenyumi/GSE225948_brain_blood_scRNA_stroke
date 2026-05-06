# Phase 11: Cell-Type-Specific DE Method Review

**Phase**: 11 — Cell-Type-Specific DE Method Review and Execution Specification
**Date**: 2026-05-02
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: **PASS** — method review/specification PASS; no DE execution performed.

---

## 0. No-Analysis Statement

Phase 11 is a **method review and execution specification only**. No FindMarkers, MAST, or any DE method was run. No expression matrices were read. No Seurat objects were loaded. No volcano plots were generated. No DE tables were produced. No NormalizeData, ScaleData, PCA, UMAP, FindNeighbors, FindClusters, or clustering was run. No pseudobulk, trajectory, CCC, module scoring, or pathway analysis was executed. No files under `data/` or `objects/` were modified.

---

## 1. Input Files Reviewed

| Input | What Was Used |
|-------|---------------|
| `docs/phase02_source_paper_method_audit.md` | Paper DE methods: MAST v1.05 via FindAllMarkers/FindMarkers; pseudobulk limma-voom for aged-vs-young only |
| `docs/phase03_matrix_format_validation.md` | Matrix status: `preliminary_processed_noninteger_units_uncertain`; raw-count methods BLOCKED |
| `docs/phase04_sample_design_validation.md` | 6 approved comparisons; aged blocked; cross-tissue descriptive_only |
| `docs/phase05b_full_object_construction_report.md` | 31 RDS objects PASS; brain_merged 55K cells, blood_merged 52K cells; Seurat v5 multi-layer |
| `docs/phase07_annotation_audit.md` | 18 parents + 82 sub.celltypes, 100% paper-mapped |
| `docs/phase07_label_counts_by_sample.tsv` | Per-sample parent label cell counts — adequacy filtering input |
| `docs/phase07_parent_label_counts.tsv` | Summary: 18 parents, total cells, tissue specificity |
| `docs/phase08_focus_cell_type_feasibility.md` | Microglia feasible_for_later_planning; astrocytes limitation_only; neurons unsupported |
| `docs/phase08_feasible_microglia_comparisons.tsv` | Microglia feasible for brain comparisons #1, #2, #3 |
| `docs/phase10_exploratory_analysis_plan.md` | E10-12 (broad parent DE), E10-17 (Mg subcluster DE): later_phase_only |
| `docs/phase10_exploratory_scope_table.tsv` | 24 exploratory items; E10-12 and E10-17 gate to Phase 11 |
| `docs/METHOD_REFERENCE_POLICY.md` | Evidence hierarchy and deviation categories |
| `docs/OFFICIAL_REFERENCES_TO_CHECK.md` | Seurat FindMarkers reference, MAST reference |

### Files Intentionally Not Read

- All `*_counts.csv.gz` expression matrices — **not read**
- All Seurat objects (`objects/phase05b/*.rds`) — **not loaded**
- `references/Source_paper.pdf` — already fully extracted in Phase 02

---

## 2. Upstream Gate Summary

| Gate | Phase | Status | Key Constraint |
|------|-------|--------|----------------|
| Matrix | 03 | PASS_WITH_WARNINGS | Processed non-integer floats; raw-count methods BLOCKED |
| Design | 04 | PASS_WITH_WARNINGS | 6 young comparisons approved; aged blocked; cross-tissue descriptive_only |
| Object construction | 05b | PASS | 31 RDS objects; brain_merged 55K cells × 28K genes, 36 layers; blood_merged 52K cells × 17K genes, 22 layers |
| QC | 06/06a | PASS | nCount_RNA NOT raw UMI; no filtering approved |
| Annotation | 07 | PASS | 18 parents + 82 sub.celltypes; 100% paper-mapped |
| Focus | 08 | PASS_WITH_WARNINGS | Microglia feasible; astrocytes limitation_only; neurons unsupported |
| Paper-faithful | 09 | PASS | 34 P-items classified; DE is reproducible_with_constraints |
| Exploratory | 10 | PASS | 24 E-items; E10-12 and E10-17 gate to Phase 11 |

**Gate check result**: UNBLOCKED for Phase 11 method review and execution specification.

---

## 3. Method Choice

### 3.1. Paper DE Methods (Phase 02 Evidence)

| Method | Paper Use | Parameters |
|--------|-----------|------------|
| MAST v1.05 via Seurat FindAllMarkers | Cell-level marker detection | `only.pos=T, min.pct=0.1, logfc.threshold=log2(1.5), max.cells.per.ident=2,000` |
| MAST via Seurat FindMarkers | Cell-level aged-vs-young DGE | `|log2FC| > 1, FDR < 0.05` |
| limma-voom on pseudobulk | Pseudobulk aged-vs-young only | `aggregateAcrossCells`, mitochondria/ribo/Hb/sex/Gm genes excluded |
| Wilcoxon rank-sum + Bonferroni | Module score comparison (ISG, aged-vs-young) | Bonferroni correction |
| edgeR quasi-likelihood F-test | Human blood DGE (separate cohort) | `FDR < 0.05, |FC| > 2` |

**Key fact**: The paper used **MAST at cell level** for all cluster markers and all young brain comparisons. Pseudobulk was used **only for aged-vs-young**. The paper **did not perform pseudobulk DE for Sham-vs-Stroke within young male** (Phase 02 line 329).

### 3.2. Method Selection

| Method | Matrix Compatible? | Status | Deviation Category |
|--------|-------------------|--------|-------------------|
| **Seurat FindMarkers(test.use="MAST")** | Yes — operates on log-normalized/non-integer data | **SELECTED** for Phase 11b | `paper-faithful` |
| Seurat FindMarkers default (Wilcoxon) | Yes | Not selected — not paper-faithful for cell-level DE | — |
| DESeq2 | Requires raw integer counts | **BLOCKED** by Phase 03 | `blocked_by_matrix_status` |
| edgeR | Requires raw integer counts | **BLOCKED** by Phase 03 | `blocked_by_matrix_status` |
| limma-voom on pseudobulk | Ideally wants count data | **BLOCKED** for current matrix; only used by paper for aged-vs-young | `blocked_by_matrix_status` |
| SCTransform | Requires raw UMI counts | **BLOCKED** by Phase 03 | `blocked_by_matrix_status` |

**Rationale**: The paper used MAST via Seurat FindAllMarkers/FindMarkers at cell level. Seurat v5's `FindMarkers(test.use = "MAST")` wraps the MAST package's hurdle model, which handles zero-inflation and supports latent variables. This is the most direct paper-faithful method for the available processed non-integer expression data.

### 3.3. Method-Policy Classification

- **Primary method**: `paper-faithful` — MAST via Seurat FindMarkers, matching the paper's cell-level DE approach
- **Deviation from paper**: `only.pos = FALSE` and `logfc.threshold = 0` (paper used `only.pos = TRUE` and `logfc.threshold = log2(1.5)`). Classification: `exploratory deviation` — Phase 11b reports both up and down for full exploratory screening; paper-faithful reproduction with original thresholds remains a separate track

---

## 4. Object and Layer Strategy

### 4.1. Object Selection

| Object | Tissue | Cells | Genes | RDS MB | Path |
|--------|--------|-------|-------|--------|------|
| brain_merged_seurat.rds | brain | 55,268 | 27,641 | 294.0 | `objects/phase05b/brain_merged_seurat.rds` |
| blood_merged_seurat.rds | peripheral blood | 51,709 | 16,623 | 192.1 | `objects/phase05b/blood_merged_seurat.rds` |

Per-sample objects (`objects/phase05b/GSM70608XX_seurat.rds`) are available but not the primary path.

### 4.2. Seurat v5 Multi-Layer Structure

After Phase 05b merge, each sample is a separate layer:

- `brain_merged`: 36 layers (18 counts.1–counts.18 + 18 data.1–data.18)
- `blood_merged`: 22 layers (11 counts.1–counts.11 + 11 data.1–data.11)

**FindMarkers cannot access data across per-sample layers.** `JoinLayers()` is required to consolidate all data layers into a single `data` layer.

### 4.3. Phase 11b Layer Strategy

**Sequence**:
1. Load merged object (brain_merged or blood_merged)
2. Set active assay to `"RNA"`
3. Subset to cells belonging to the target parent label
4. Run `JoinLayers()` on the subset (consolidates data.1, data.2, ... into single "data")
5. Run `FindMarkers()` on the joined object
6. Clean up temporary objects

**Layer semantics**:
- `slot = "data"` — use processed expression layer
- `counts` layer is all-zero (v5_empty_counts pattern) — **never interpret as raw UMI**
- No `NormalizeData()` — data is already processed

### 4.4. JoinLayers Dry-Run

Phase 11b must perform a dry-run before full execution:

1. Create temporary copy of merged object
2. Subset to the smallest non-focus parent label that passes adequacy for one approved comparison
3. Run `JoinLayers()` on the subset
4. Record layer names before/after
5. Verify RNA@data layer accessible with expected dims
6. Verify RNA@counts layer present and all-zero
7. Do NOT interpret counts layer as raw UMI
8. Run `FindMarkers()` on the dry-run label
9. Verify output structure (columns present, no errors)
10. Remove temporary object
11. If any step fails, Phase 11b stops before full DE

---

## 5. Comparison Scope

### 5.1. Approved Comparisons (Phase 04)

| ID | Tissue | Comparison | Groups (n) | Phase 04 Status |
|----|--------|-----------|-----------|-----------------|
| #1 | brain | Sham D02 vs Stroke D02 | 4 vs 4 pooled GSM-level experiments | approved |
| #2 | brain | Sham D02 vs Stroke D14 | 4 vs 4 pooled GSM-level experiments | approved_with_caution |
| #3 | brain | Stroke D02 vs Stroke D14 | 4 vs 4 pooled GSM-level experiments | approved |
| #4 | blood | Sham D02 vs Stroke D02 | 4 vs 4 pooled GSM-level experiments | approved |
| #5 | blood | Sham D02 vs Stroke D14 | 4 vs 3 pooled GSM-level experiments | approved_with_caution |
| #6 | blood | Stroke D02 vs Stroke D14 | 4 vs 3 pooled GSM-level experiments | approved_with_caution |

### 5.2. Blocked Comparisons

| ID | Comparison | Status | Blocker |
|----|-----------|--------|---------|
| #7–11 | All aged brain | `blocked_by_design` | n=1–2 per group, sex-confounded |
| #12 | Aged vs Young | `blocked_by_design` + `blocked_by_matrix_status` | Matrix + design dual blocker |
| #13 | Brain vs Blood formal DE | `blocked_by_design` | descriptive_only per Phase 04 |

---

## 6. Cell Label Scope

### 6.1. Parent-Level (Approved for Phase 11b)

**Candidate scope**: parent-level only. Brain tissue-compatible = 13 brain-present parent labels × 3 young brain comparisons = up to 39. Blood tissue-compatible = 9 blood-present parent labels × 3 young blood comparisons = up to 27. Total candidate maximum = up to 66.

Tissue compatibility:
- **Brain-only (9)**: BAM, EC, Epi, Gran, MaC, MC, MdC, Mg, OD
- **Blood-only (5)**: Eos.Bas, Mo, Neu, pre, UC
- **Shared (4)**: Bc, DC, NK, Tc — appear in both tissues

### 6.2. Sub.celltype-Level (Deferred)

All 82 sub.celltype DE is deferred to a later phase. Reasons:
- 82 subclusters × 6 comparisons = 492 candidate rows (excessive multiplicity)
- Many subclusters are sparse (e.g., Mg7 absent from 5/18 samples)
- The paper used parent-level for most DE
- Subcluster-level sparsity review needed before execution

### 6.3. Microglia Subcluster DE (Deferred)

Mg1–Mg8 subcluster DE is deferred to a separate microglia/subcluster planning phase:
- Mg7 absent from 5/18 samples
- Mg8 absent from 4/18 samples
- GSM7060821 (young Stroke D02 rep 3) has only 58 total Mg cells
- Requires dedicated subcluster-level sparsity review

### 6.4. Focus Cell Type Status

| Cell Type | Phase 08 Status | Phase 11 DE Status |
|-----------|-----------------|-------------------|
| Microglia (Mg parent) | feasible_for_later_planning | Approved for Phase 11b (brain comparisons #1, #2, #3 only) |
| Microglia (Mg1–Mg8 subclusters) | feasible_for_later_planning | `deferred_to_microglia_subcluster_planning` |
| Astrocytes | limitation_only | `blocked_by_annotation` |
| Neurons | unsupported | `unsupported` (Neu = neutrophils) |

---

## 7. Minimum Adequacy Rules

### 7.1. Rules

| Tier | Rule | Phase 11b Status |
|------|------|-----------------|
| Hard minimum cells | Each comparison arm >= 10 cells total for that parent label | `approved_for_phase11b` (if also meets sample rule) |
| Hard minimum samples | Each arm >= 2 biological samples with that parent label present | `approved_for_phase11b` (if also meets cell rule) |
| Warning tier | Either arm < 50 cells total **or** exactly 2 samples with label | `approved_with_warnings` |
| Block | Either arm < 10 cells **or** < 2 samples with label present | `method_review_only` — not approved for Phase 11b |
| Interpretation limit | All results remain exploratory — cell-level DE does not provide confirmatory sample-level inference | Applies to all tiers |

### 7.2. Adequacy Filtering Results

Source: `docs/phase11_comparison_adequacy.tsv` (metadata-only; computed from `docs/phase07_label_counts_by_sample.tsv`).

| Tier | Count |
|------|-------|
| `approved_for_phase11b` | 51 |
| `approved_with_warnings` | 10 |
| `method_review_only` | 5 |
| **Total candidates** | **66** |

### 7.3. Blocked (method_review_only)

| Comparison | Parent | Blocker |
|-----------|--------|---------|
| brain_ShamD02_vs_StrokeD02 | Epi | 7 cells in StrokeD02 arm, 3 samples; 1 cell in ShamD02 min |
| brain_ShamD02_vs_StrokeD02 | MaC | 6 cells in ShamD02 arm (<10), 3 samples |
| brain_ShamD02_vs_StrokeD14 | MaC | 6 cells in ShamD02 arm (<10), 3 samples |
| brain_StrokeD02_vs_StrokeD14 | Epi | 7 cells in StrokeD02 arm (<10), 3 samples |
| brain_StrokeD02_vs_StrokeD14 | MaC | 8 cells in StrokeD02 arm (<10), 4 samples but min=1 |

### 7.4. Warnings (approved_with_warnings)

| Comparison | Parent | Warning Reason |
|-----------|--------|---------------|
| brain_ShamD02_vs_StrokeD02 | MC | 74 vs 35 cells; min 4 vs 1 cells/sample |
| brain_ShamD02_vs_StrokeD02 | OD | 27 vs 17 cells; min 2 vs 0 |
| brain_ShamD02_vs_StrokeD14 | Epi | 44 vs 24 cells; min 1 vs 4 |
| brain_ShamD02_vs_StrokeD14 | MC | 74 vs 27 cells; min 4 vs 4 |
| brain_ShamD02_vs_StrokeD14 | OD | 27 vs 27 cells; min 2 vs 3 |
| brain_StrokeD02_vs_StrokeD14 | MC | 35 vs 27 cells; min 1 vs 4 |
| brain_StrokeD02_vs_StrokeD14 | OD | 17 vs 27 cells; min 0 vs 3 |
| blood_ShamD02_vs_StrokeD02 | UC | 25 vs 26 cells; 2 vs 3 samples |
| blood_ShamD02_vs_StrokeD14 | UC | 25 vs 17 cells; 2 vs 2 samples |
| blood_StrokeD02_vs_StrokeD14 | UC | 26 vs 17 cells; 3 vs 2 samples |

---

## 8. Covariates and Model

### 8.1. FindMarkers Parameters

```r
FindMarkers(
  object = subset_joined_object,
  ident.1 = numerator_group_cells,   # case/higher-timepoint; positive avg_log2FC = higher here
  ident.2 = denominator_group_cells,  # control/baseline; negative avg_log2FC = higher here
  assay = "RNA",
  slot = "data",
  test.use = "MAST",
  latent.vars = "nFeature_RNA",
  densify = FALSE,
  min.cells.group = 10,
  logfc.threshold = 0,
  min.pct = 0.1,
  only.pos = FALSE,
  max.cells.per.ident = 2000,
  random.seed = 1
)
```

**Note**: `group1`/`group2` columns in the execution spec are **legacy comparison labels only** and MUST NOT be used for human-facing direction interpretation. Direction is defined by the explicit `numerator_group`/`denominator_group` columns.

### 8.2. Parameter Justification

| Parameter | Value | Rationale |
|-----------|-------|-----------|
| `assay` | `"RNA"` | Default Seurat assay; confirmed all objects have RNA assay |
| `slot` | `"data"` | Processed expression layer; NOT counts (all-zero) |
| `test.use` | `"MAST"` | Paper-faithful; MAST hurdle model handles zero-inflation |
| `latent.vars` | `"nFeature_RNA"` | Descriptive technical covariate (integer, plausible detected-gene-count); controls for cellular detection rate. **Not proof of raw UMI depth.** Do NOT use nCount_RNA (non-integer, unreliable as raw UMI proxy) |
| `densify` | `FALSE` | Preserves sparse representation; reduces memory for large subsets |
| `min.cells.group` | `10` | Hard minimum per adequacy rules; aligns with min 10 cells per arm |
| `logfc.threshold` | `0` | No pre-filtering; full results for volcano; FDR filtering done post-hoc |
| `min.pct` | `0.1` | Gene must be detected in >= 10% of cells in either group |
| `only.pos` | `FALSE` | Reports both up and down; paper used `TRUE`; Phase 11 exploratory deviation |
| `max.cells.per.ident` | `2000` | Paper-faithful; subsamples cells per identity class to match source paper parameter. Ensures large clusters do not dominate DE results. `random.seed=1` ensures reproducibility. |
| `random.seed` | `1` | Ensures reproducibility of subsampling by `max.cells.per.ident` |

### 8.3. Deviation from Paper

| Paper Parameter | Phase 11b Parameter | Classification |
|-----------------|---------------------|---------------|
| `only.pos = TRUE` | `only.pos = FALSE` | `exploratory deviation` |
| `logfc.threshold = log2(1.5)` | `logfc.threshold = 0` | `exploratory deviation` |
| `max.cells.per.ident = 2000` | `max.cells.per.ident = 2000` | `paper-faithful` (added 2026-05-03 remediation) |

Phase 11b reports both directions for full exploratory screening. Paper-faithful reproduction with original thresholds remains a separate track (Phase 09 P09-06).

### 8.4. Blocked Models

| Model | Status | Reason |
|-------|--------|--------|
| `nCount_RNA` as raw UMI | **BLOCKED** | Non-integer; Phase 06a D1 |
| DESeq2 / negbinom / poisson | **BLOCKED** | Requires raw integer counts |
| edgeR | **BLOCKED** | Requires raw integer counts |
| limma-voom | **BLOCKED** | Requires raw counts for pseudobulk |
| Replicate/set_id as covariate in MAST | Not used | Small GSM-level pooled-experiment structure (4 vs 4) risks overfitting; MAST is cell-level; sample-level replication is a caveat for interpretation |

---

## 8A. Control-Denominator Direction Convention

Phase 11b MUST use **control-denominator convention** for all DE output tables and volcano plots:

### 8A.1. Definition

```
avg_log2FC = log2(numerator_group / denominator_group)
```

- **positive avg_log2FC** = higher expression in the numerator (case/higher-timepoint) group
- **negative avg_log2FC** = higher expression in the denominator (control/baseline) group

### 8A.2. Per-Comparison Mapping

| comparison_id | denominator_group (control) | numerator_group (case) | FindMarkers ident.1 | FindMarkers ident.2 |
|---|---|---|---|---|
| `ShamD02_vs_StrokeD02` | ShamD02 | StrokeD02 | StrokeD02 | ShamD02 |
| `ShamD02_vs_StrokeD14` | ShamD02 | StrokeD14 | StrokeD14 | ShamD02 |
| `StrokeD02_vs_StrokeD14` | StrokeD02 | StrokeD14 | StrokeD14 | StrokeD02 |

Per Seurat `FindMarkers` convention: `positive avg_log2FC = higher in ident.1`. Therefore `ident.1 = numerator_group` and `ident.2 = denominator_group`.

### 8A.3. Output Column Mapping

Phase 11b output tables use **22 columns** (not the old 19-column group1/group2 schema):

| Column | Source |
|--------|--------|
| `denominator_group` | From execution spec direction_map |
| `numerator_group` | From execution spec direction_map |
| `ident_1_group` | Always == numerator_group |
| `ident_2_group` | Always == denominator_group |
| `fc_direction_definition` | Fixed string: `"avg_log2FC = log2(numerator_group / denominator_group)"` |
| `n_cells_numerator` | Cells in ident.1 (numerator) group |
| `n_cells_denominator` | Cells in ident.2 (denominator) group |
| `n_samples_numerator` | Samples in ident.1 group |
| `n_samples_denominator` | Samples in ident.2 group |

The old `group1`/`group2` columns are **legacy comparison labels only** and MUST NOT be used for human-facing direction interpretation.

### 8A.4. Volcano Plot Direction

- Red/right side: genes higher in **numerator_group** (case/higher-timepoint)
- Blue/left side: genes higher in **denominator_group** (control/baseline)
- No ambiguous "Up"/"Down" language in plot labels or legend

---

## 9. Output Specification for Phase 11b

### 9.1. DE Table Columns (22 columns)

| Column | Type | Description |
|--------|------|-------------|
| `gene` | string | Gene symbol (mouse) |
| `avg_log2FC` | float | log2(numerator_group / denominator_group); positive = higher in numerator |
| `p_val` | float | Raw p-value from MAST |
| `p_val_adj` | float | Bonferroni-adjusted p-value (Seurat default) |
| `pct.1` | float | % cells expressing gene in ident.1 (= numerator_group) |
| `pct.2` | float | % cells expressing gene in ident.2 (= denominator_group) |
| `method` | string | `"MAST"` |
| `comparison_id` | string | e.g., `brain_ShamD02_vs_StrokeD02` |
| `tissue` | string | `brain` or `PB` |
| `label_level` | string | `"parent"` |
| `label` | string | Parent label (e.g., `Mg`) |
| `denominator_group` | string | Control/baseline group (e.g., `ShamD02`) |
| `numerator_group` | string | Case/higher-timepoint group (e.g., `StrokeD02`) |
| `ident_1_group` | string | Always == numerator_group |
| `ident_2_group` | string | Always == denominator_group |
| `fc_direction_definition` | string | `"avg_log2FC = log2(numerator_group / denominator_group)"` |
| `n_cells_numerator` | int | Total cells in numerator group for this label |
| `n_cells_denominator` | int | Total cells in denominator group for this label |
| `n_samples_numerator` | int | Samples in numerator group with label present |
| `n_samples_denominator` | int | Samples in denominator group with label present |
| `adequacy_tier` | string | From adequacy table |
| `limitations` | string | Fixed: `"exploratory_cell_level_DE; not_confirmatory_sample_inference; MAST_cell_level_no_pseudoreplication_correction"` |

### 9.2. Volcano Plot Requirements

- **X-axis**: avg_log2FC = log2(numerator_group / denominator_group)
- **Y-axis**: -log10(p_val_adj)
- **Threshold lines**: |log2FC| > 0.25 (vertical dashed) and p_val_adj < 0.05 (horizontal dashed)
- **Watermark**: `"EXPLORATORY — not confirmatory"` in top-left corner
- **Color**: red/right = numerator_group higher, blue/left = denominator_group higher
- **Legend**: `numerator_group_higher` / `denominator_group_higher` (no ambiguous "Up"/"Down")
- **Gene labels**: Top 10 genes by |log2FC| (or top 10 significant if available)
- **One plot per approved comparison × parent label**
- **Format**: PNG (600 DPI) or PDF (vector)

### 9.3. File Naming Rules

```
phase11b_de_{tissue}_{comparison_id}_parent_{parent_label}.csv
phase11b_volcano_{tissue}_{comparison_id}_parent_{parent_label}.png
```

Example: `phase11b_de_brain_ShamD02_vs_StrokeD02_parent_Mg.csv`

### 9.4. Output Location

- DE tables: `results/phase11b/de_tables/`
- Volcano plots: `results/phase11b/volcano_plots/`
- Execution log: `logs/phase11b_execution_log.md`
- Method manifest: `docs/phase11b_method_manifest.tsv`

---

## 10. Stop Conditions for Phase 11b

Phase 11b must stop if:

1. **S1**: Phase 05b objects (`brain_merged_seurat.rds` or `blood_merged_seurat.rds`) are missing or corrupted
2. **S2**: Phase 11 approval is missing for the exact method/comparison/cell label
3. **S3**: JoinLayers dry-run fails (any step from §4.4)
4. **S4**: `min.cells.group = 10` is not met for either comparison arm
5. **S5**: Adequacy filtering marks a row as `method_review_only`
6. **S6**: FindMarkers raises an error or returns empty results
7. **S7**: Pseudobulk/DESeq2/edgeR/limma-voom is requested (blocked by matrix status)
8. **S8**: Astrocyte/neuron analysis is requested (blocked/unsupported)
9. **S9**: Aged or cross-tissue formal DE is requested (blocked by design)
10. **S10**: Expression matrix is read during Phase 11b DE (objects should be loaded from RDS, not CSV)

---

## 11. Residual Limitations

| # | Limitation | Impact |
|---|-----------|--------|
| 1 | Matrix units unresolved (`preliminary_processed_noninteger_units_uncertain`) | MAST operates on processed non-integer values; biological interpretation of log2FC depends on actual normalization method |
| 2 | Cell-level DE does not provide sample-level inference | MAST is cell-level; results are exploratory; pseudoreplication caveat applies |
| 3 | Small GSM-level pooled-experiment replicate structure (4 vs 4 or 4 vs 3) | Limited power for detecting subtle effects; MAST cannot model sample as random effect; do not describe this as per-mouse inference |
| 4 | nFeature_RNA as latent variable is descriptive, not proven raw-depth proxy | Covariate may not fully capture technical noise |
| 5 | Gene count heterogeneity (young brain 19,704; aged brain 27,514; blood 16,623) | Affects gene detection rates across tissues |
| 6 | Seurat v5 multi-layer merged objects | JoinLayers required; must be validated on subset before full execution |
| 7 | Paper used `only.pos = TRUE`; Phase 11b uses `FALSE` | More permissive; captures down-regulated genes; results not directly comparable to paper |
| 8 | No raw UMI counts available | Pseudobulk, DESeq2, edgeR blocked; paper-faithful pseudobulk reproduction blocked |
| 9 | Microglia subcluster DE (Mg1–Mg8) deferred | Subcluster sparsity review not yet performed |
| 10 | Supplementary Table 5 (module score gene lists) not locally available | Module scoring blocked until gene lists obtained |
| 11 | Aged comparisons blocked | n=1–2 per group, sex-confounded; cannot perform formal DE |
| 12 | Brain-blood formal DE blocked | Different FACS, pooling, dissociation protocols confound tissue effects |

---

## 12. Files Created or Updated

| File | Action |
|------|--------|
| `docs/phase11_de_method_review.md` | Created (this report) |
| `docs/phase11_de_execution_spec.tsv` | Created (approved items for Phase 11b) |
| `docs/phase11_blocked_de_items.tsv` | Created (blocked items) |
| `docs/phase11_phase11b_readiness_checklist.tsv` | Created (readiness checklist) |
| `docs/phase11_method_reference_table.tsv` | Created (method citations) |
| `docs/phase11_comparison_adequacy.tsv` | Created (adequacy table — metadata-only computation) |
| `scripts/phase11_compute_adequacy.py` | Created (adequacy computation script) |

## 13. Files Intentionally Not Touched

- All files under `data/` — not modified
- All files under `objects/` — not loaded or modified
- No Seurat objects accessed
- No expression matrices read
- No packages installed

### Governance Updates (after PASS confirmation)

- `config/project.yml` — update `phase11_status` only
- `plan.md` — update Phase 11 status, date, key outputs, limitations

---

## 14. Phase 11 Status

**Method review complete.**

- 51 rows `approved_for_phase11b` (clean adequacy)
- 10 rows `approved_with_warnings` (small cell counts or exactly 2 samples)
- 5 rows `method_review_only` (blocked by adequacy)
- Phase 11b is **UNBLOCKED** for the 51 clean-adequacy items; the 10 warning-tier items may be executed only with explicit warning labels/limitations or if Phase 11b is instructed to include warning-tier rows
- Phase 11b must perform JoinLayers dry-run before full execution
- All results remain exploratory — not confirmatory
