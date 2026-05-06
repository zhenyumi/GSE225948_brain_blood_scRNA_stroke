# results/ Directory Guide

This directory contains analysis results for the GSE225948 brain-blood scRNA-stroke project. As of 2026-05-04, Phase 11b results are present and Phase 11d supplemental Cd47 visualization is planned but not yet executed.

**Remediation 2026-05-03**: Phase 11b was rerun with `max.cells.per.ident=2000` and `random.seed=1` to match source paper parameters. Pre-remediation results archived at `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/`. See `docs/decision_log_phase11b_maxcells2000_remediation.md` for decision rationale.

**Sample unit**: In all result interpretation, `n` refers to independent GSM-level pooled experiments, not individual mice. Young brain n = 4 means four pooled GSM-level experiments per condition, each generated from 4-5 pooled hemispheres. Young blood n = 4 or n = 3 means pooled GSM-level blood experiments, each generated from blood pooled from two mice. See `docs/SAMPLE_UNIT_REFERENCE.md`.

**Phase 11d**: Completed 2026-05-04. **PASS**. Supplemental Cd47 GSM-level visualization in young male brain microglia (Mg). Bubble plot and violin plot generated. NOT a new DE analysis; supplemental visualization only. Uses post-remediation Phase 11b parameters (`max.cells.per.ident=2000`, `random.seed=1`). See `results/phase11d_cd47_visualization/README.md` and `docs/phase11d_cd47_visualization_report.md`.

**Phase 11d enhanced**: Completed 2026-05-04. **PASS**. 4 enhanced figures + 2 enhanced TSVs added. Reads only existing Phase 11d TSVs (no Seurat object loaded, no DE rerun). Original Phase 11d outputs retained. Enhanced plots provide more intuitive GSM-level % Cd47+, mean expression, bubble-scatter, and positive-only violin displays. Interpretation notes highlight StrokeD02/StrokeD14 within-group heterogeneity. See `results/phase11d_cd47_visualization/README.md`.

**Phase 11e**: Completed 2026-05-05. **PASS**. Supplemental Sirpa (SIRPalpha) GSM-level visualization in young male brain microglia (Mg). 4 figure types (8 files: PNG+PDF) + 5 TSV tables. Uses same 6000-cell Mg plotting subset as Phase 11d Cd47. JoinLayers on subset only (not full brain object). Actual cell barcode matching with all() check. NOT a new DE analysis; supplemental visualization only. Main recommended figure: bubble-scatter. Positive-only violin is supplementary. See `results/phase11e_sirpa_mg_visualization/README.md` and `docs/phase11e_sirpa_mg_visualization_report.md`.

---

## Directory Structure

```
results/
├── phase11b/                          # Phase 11b: approved cell-type-specific DE
│   ├── de_tables/                     # 51 DE result CSV tables
│   ├── volcano_plots/                 # 51 volcano plot PNGs
│   ├── dryrun/                        # 1 dry-run validation CSV (not a formal result)
│   ├── phase11b_result_index.tsv      # 51-row index of all formal DE comparisons
│   ├── phase11b_file_inventory.tsv    # 103-row inventory of all result artifacts
│   ├── phase11b_quick_lookup.tsv      # quick lookup by tissue/comparison/parent label
│   └── README.md                      # Phase-specific detailed guide
├── phase11d_cd47_visualization/        # Phase 11d: supplemental Cd47 Mg visualization (PASS)
├── phase11e_sirpa_mg_visualization/    # Phase 11e: supplemental Sirpa Mg visualization (PASS)
├── archive/
│   └── phase11b_group1_vs_group2_legacy/  # Legacy files with group1/group2 naming
└── README.md                          # This file
```

---

## Conventions: Control-Denominator Convention

Phase 11b uses the **control-denominator convention** for all fold-change reporting.

### Definition

```
avg_log2FC = log2(numerator_group / denominator_group)
```

Direction is defined by the explicit `numerator_group` and `denominator_group` columns in each DE CSV — **not** by the order of groups in the filename.

### Fold-change sign interpretation

| avg_log2FC sign | Meaning |
|-----------------|---------|
| **Positive (> 0)** | Higher in numerator_group |
| **Negative (< 0)** | Higher in denominator_group |

### Volcano plot side mapping

| Volcano side | Color convention | Meaning |
|-------------|-----------------|---------|
| **Right side** | Red (if significant) | Higher in numerator_group |
| **Left side** | Blue (if significant) | Higher in denominator_group |

### pct.1 and pct.2

| Column | Meaning |
|--------|---------|
| `pct.1` | % expressing in **ident.1** (numerator_group) |
| `pct.2` | % expressing in **ident.2** (denominator_group) |

### Why "numerator/denominator" instead of "up/down"

The terms "up" and "down" are ambiguous when both groups are experimental conditions (e.g., StrokeD02 vs StrokeD14). This project uses **numerator/denominator** language exclusively. The `comparison_id` (e.g., `ShamD02_vs_StrokeD02`) is a legacy label; fold-change direction is defined by the explicit `numerator_group`/`denominator_group` columns, not by the filename order.

### Example

For `brain_ShamD02_vs_StrokeD02` in brain microglia (Mg):
- `denominator_group = ShamD02`, `numerator_group = StrokeD02`
- `avg_log2FC > 0` → higher in **StrokeD02** (numerator/case)
- `avg_log2FC < 0` → higher in **ShamD02** (denominator/control)
- Red/right on volcano → StrokeD02 higher
- Blue/left on volcano → ShamD02 higher

---

## Phase 11b Results: What They Are

Phase 11b executed **51 exploratory cell-type-level differential expression comparisons** using MAST (via Seurat `FindMarkers`) on the Seurat RNA `data` slot. These are **exploratory cell-level DE results, not confirmatory sample-level inference**.

**Parameters (post-remediation)**: `max.cells.per.ident=2000` (paper-faithful), `random.seed=1` (reproducibility), `only.pos=FALSE` (exploratory deviation), `logfc.threshold=0` (exploratory deviation), `min.pct=0.1` (paper-faithful), `latent.vars="nFeature_RNA"` (documented deviation).

| Tissue | Parent labels | Comparisons per label | Total DE tables |
|--------|--------------|----------------------|-----------------|
| Brain | BAM, Bc, DC, EC, Gran, MdC, Mg, NK, Tc (9) | 3 | 27 |
| Blood (PB) | Bc, DC, Eos.Bas, Mo, Neu, NK, Tc, pre (8) | 3 | 24 |
| **Total** | | | **51** |

The 3 comparisons are:
- `ShamD02_vs_StrokeD02`: denominator=ShamD02 (control), numerator=StrokeD02 (case)
- `ShamD02_vs_StrokeD14`: denominator=ShamD02 (control), numerator=StrokeD14 (case)
- `StrokeD02_vs_StrokeD14`: denominator=StrokeD02 (baseline), numerator=StrokeD14 (higher timepoint)

All results apply the **young male** filter (`age_group == "young"`, `sex_sample == "male"`).

---

## How to Find a Result

### By directory listing

1. Go to `results/phase11b/de_tables/` or `results/phase11b/volcano_plots/`
2. Files are named: `phase11b_de_{tissue}_{comparison_id}_parent_{label}.csv`
   - Example: `phase11b_de_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.csv`
   - Note: the `comparison_id` is a legacy label. Direction is defined by `numerator_group`/`denominator_group` columns in the CSV.

### By index table

Open `results/phase11b/phase11b_result_index.tsv` — one row per comparison, searchable by tissue, comparison_id, parent_label.

### By quick lookup

Open `results/phase11b/phase11b_quick_lookup.tsv` — concise table with direct file paths.

### Example: find microglia (Mg) brain ShamD02 vs StrokeD02

1. In `phase11b_result_index.tsv`, filter: `tissue == brain`, `comparison_id == brain_ShamD02_vs_StrokeD02`, `parent_label == Mg`
2. Get `de_table_path`: `results/phase11b/de_tables/phase11b_de_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.csv`
3. Get `volcano_plot_path`: `results/phase11b/volcano_plots/phase11b_volcano_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.png`

---

## DE Table Columns Explained

Each DE CSV in `de_tables/` contains the following columns:

| Column | Meaning |
|--------|---------|
| `gene` | Gene symbol (mouse) |
| `avg_log2FC` | Average log2 fold change = `log2(numerator_group / denominator_group)`. Positive = higher in numerator; negative = higher in denominator. |
| `p_val` | Raw p-value from the MAST hurdle model |
| `p_val_adj` | Bonferroni-adjusted p-value (Seurat default). See interpretation note below. |
| `pct.1` | Fraction of cells in **ident.1** (numerator_group) expressing the gene |
| `pct.2` | Fraction of cells in **ident.2** (denominator_group) expressing the gene |
| `method` | `MAST` (all Phase 11b comparisons) |
| `comparison_id` | Comparison identifier (e.g., `brain_ShamD02_vs_StrokeD02`) |
| `tissue` | `brain` or `PB` |
| `label_level` | `parent` (all Phase 11b results are parent-level labels) |
| `label` | Cell-type label (e.g., `Mg`, `Neu`, `Tc`) |
| `denominator_group` | Denominator group (control/baseline); direction defined per comparison_id mapping |
| `numerator_group` | Numerator group (case/higher-timepoint); direction defined per comparison_id mapping |
| `ident_1_group` | Seurat ident.1 (equals numerator_group) |
| `ident_2_group` | Seurat ident.2 (equals denominator_group) |
| `fc_direction_definition` | `avg_log2FC = log2(numerator_group / denominator_group)` |
| `n_cells_numerator` | Number of cells in numerator group for this label |
| `n_cells_denominator` | Number of cells in denominator group for this label |
| `n_samples_numerator` | Number of biological samples in numerator group |
| `n_samples_denominator` | Number of biological samples in denominator group |
| `adequacy_tier` | `approved_for_phase11b` (all 51 executed rows) |
| `limitations` | Standard limitation string for this result type |

### `p_val_adj` interpretation note

Seurat's `p_val_adj` uses Bonferroni correction, which is conservative. In the context of **exploratory cell-level DE**, this adjusted p-value provides a per-comparison gene-level significance measure. It should **not** be interpreted as a confirmatory sample-level false discovery rate. Use it as a ranking and filtering tool, not as a definitive claim of statistical significance at the population level.

### Genes with `-Inf` log2FC

Some genes show `-Inf` or `Inf` `avg_log2FC`. This occurs when one group has zero expression (all cells at 0). These are mathematically valid but biologically extreme — interpret with caution.

---

## Volcano Plots Explained

Each PNG in `volcano_plots/` is a scatter plot of the corresponding DE table:

- **X-axis**: `avg_log2FC` (positive = higher in numerator, negative = higher in denominator)
- **Y-axis**: `-log10(p_val_adj)` (higher = more significant)
- **Dashed horizontal line**: `-log10(0.05)` reference — exploratory threshold only
- **Dashed vertical lines**: `±0.25` log2FC reference — exploratory fold-change threshold only
- **Color**: red = significant at `p_val_adj < 0.05` and `|avg_log2FC| > 0.25`; grey = not significant by these thresholds
- **Right side (red)**: Higher in numerator group
- **Left side (blue)**: Higher in denominator group

**These reference lines are for exploratory visualization only. They do not define confirmed significance thresholds.**

Each volcano plot is labeled with the tissue, comparison, and parent label. To find the matching DE table, replace `_volcano_` with `_de_` and `.png` with `.csv` in the filename.

---

## Legacy Archives

Two archives exist:

1. **group1_vs_group2_legacy** (`results/archive/phase11b_group1_vs_group2_legacy/`): Original Phase 11b results with group1/group2 naming convention. 103 files.

2. **pre_maxcells2000_remediation** (`results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/`): Results from Phase 11b with control-denominator convention but **without** `max.cells.per.ident=2000`. 122 files. Manifest at `archive_manifest.tsv`.

The current `results/phase11b/` files use the control-denominator convention **with** `max.cells.per.ident=2000` and are the authoritative versions.

---

## What Was NOT Executed

The following analyses were **not** performed in Phase 11b or any other phase:

| Category | Status |
|----------|--------|
| 10 `approved_with_warnings` rows | NOT executed (requires separate authorization) |
| 5 `method_review_only` rows | NOT executed (blocked by adequacy) |
| Sub.celltype DE (82 sublabels) | Deferred (sparsity/multiplicity review not performed) |
| Mg1–Mg8 subcluster DE | Deferred (dedicated feasibility review not performed) |
| Astrocyte DE | Not supported by current annotation |
| Neuron DE | Not supported by current annotation |
| Pseudobulk / DESeq2 / edgeR / limma-voom | Blocked by matrix status (processed non-integer units) |
| Pathway / gene set enrichment | Not executed |
| Cell-cell communication | Not executed |
| Trajectory / pseudotime | Not executed |
| Aged comparisons | Blocked by design (n=1–2 per group, sex-confounded) |
| Cross-tissue formal DE | Blocked by design (different FACS/pooling/dissociation confounders) |

---

## Result Interpretation Boundary

**These results are exploratory cell-level DE, not confirmatory sample-level inference.**

Key caveats:

1. MAST treats individual cells as independent observations. With 4 vs 4 GSM-level pooled biological replicate experiments, this creates a pseudoreplication caveat: the statistical model operates at cell-level resolution but does not formally account for the sample-level design. These are not per-mouse p values.
2. The processed matrix units are unresolved (`preliminary_processed_noninteger_units_uncertain`). The `counts` layer is all-zero and was never used as raw UMI.
3. `nFeature_RNA` was used as a descriptive technical covariate, not a proven raw-depth proxy.
4. Method deviations from the source paper: `only.pos=FALSE` (paper used `TRUE`), `logfc.threshold=0` (paper used `log2(1.5)`). These are exploratory deviations.
5. `p_val_adj` uses Bonferroni correction (conservative).

Do not infer:
- Confirmed biological mechanisms
- Validated biomarkers
- Causal pathways
- Tissue-level abundance or composition changes
- Confirmatory sample-level differential expression

---

## Key Documentation

| Document | Description |
|----------|-------------|
| `docs/phase11b_de_execution_report.md` | Full Phase 11b execution report with methods, results, limitations |
| `docs/phase11b_runtime_status.tsv` | Per-comparison runtime metadata (51 rows) |
| `docs/phase11b_method_manifest.tsv` | Method parameters and package versions |
| `docs/phase11b_warning_limitations.tsv` | Global limitations and provenance warnings |
| `logs/phase11b_execution_log.md` | Execution log with provenance notes |
| `logs/phase11b_dryrun_log.md` | Dry-run validation log |
| `docs/phase11_de_execution_spec.tsv` | Full 61-row execution specification |
| `docs/phase11_de_method_review.md` | Method review report |

---

## Phase 11c Navigation Files

These files were created by Phase 11c to help navigate Phase 11b results. They are not original Phase 11b result artifacts.

| File | Description |
|------|-------------|
| `results/README.md` | This file — top-level results guide |
| `results/phase11b/README.md` | Phase-specific detailed guide |
| `results/phase11b/phase11b_result_index.tsv` | 51-row result index with summary stats |
| `results/phase11b/phase11b_file_inventory.tsv` | 107-row inventory of Phase 11b artifacts |
| `results/phase11b/phase11b_quick_lookup.tsv` | Quick lookup table by tissue/comparison/parent |

---

## Provenance Note

Phase 11b DE was executed in three runs:

1. **First run** (2026-05-02): Control-denominator convention, no `max.cells.per.ident`. 51/51 success. Archived at `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/`.
2. **Main script** (`scripts/phase11b/phase11b_run_parent_de.R`): Remediation run with `max.cells.per.ident=2000, random.seed=1`. Completed dry-run (PASS) + 31/51 rows (all 27 brain + 4 blood). Timed out during blood batch.
3. **Continuation script** (`scripts/phase11b/phase11b_continue_blood.R`): Completed remaining 20 blood rows.

All 51 outputs are structurally identical regardless of which script produced them. The `runtime_status.tsv` records per-comparison metadata.
