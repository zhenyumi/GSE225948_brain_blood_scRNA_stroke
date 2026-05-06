# Phase 11b Result Files — Detailed Guide

This directory contains the 51 exploratory cell-type-specific DE results from Phase 11b. See also `results/README.md` for the top-level overview.

**Remediation 2026-05-03**: Rerun with `max.cells.per.ident=2000` (paper-faithful) and `random.seed=1` (reproducibility). Pre-remediation results archived at `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/`. Comparison helper files: `phase11b_prepost_file_pairing.tsv`, `phase11b_prepost_summary.tsv`, `phase11b_remediation_comparison_manifest.tsv`.

**Sample unit**: All group n values refer to independent GSM-level pooled experiments, not individual mice. Young brain groups are n = 4 pooled GSMs per condition, each generated from 4-5 pooled hemispheres. Young blood groups are n = 4 for Sham D02/Stroke D02 and n = 3 for Stroke D14, each generated from blood pooled from two mice. See `docs/SAMPLE_UNIT_REFERENCE.md`.

---

## Conventions: Control-Denominator Convention (Updated)

Phase 11b uses the **control-denominator convention** for fold-change direction.

### Definition

```
avg_log2FC = log2(numerator_group / denominator_group)
```

Where:
- **numerator_group** = case/higher-timepoint group (direction defined per comparison_id mapping below)
- **denominator_group** = control/baseline group (direction defined per comparison_id mapping below)

### Interpretation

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

### Naming

This project uses **numerator/denominator** language exclusively. The terms "up" and "down" are avoided because they are ambiguous when the comparison groups are not a simple treatment vs. control pair. The `comparison_id` (e.g., `ShamD02_vs_StrokeD02`) is a legacy label; fold-change direction is defined by the explicit `numerator_group`/`denominator_group` columns in each DE CSV, not by the filename order.

### Direction mapping per comparison

| comparison_id | denominator_group (control) | numerator_group (case) |
|---|---|---|
| `ShamD02_vs_StrokeD02` | ShamD02 | StrokeD02 |
| `ShamD02_vs_StrokeD14` | ShamD02 | StrokeD14 |
| `StrokeD02_vs_StrokeD14` | StrokeD02 | StrokeD14 |

### Example

For `brain_ShamD02_vs_StrokeD02` in brain microglia (Mg):
- `denominator_group = ShamD02`, `numerator_group = StrokeD02`
- `avg_log2FC > 0` → higher in **StrokeD02** (numerator/case)
- `avg_log2FC < 0` → higher in **ShamD02** (denominator/control)
- Red/right on volcano → StrokeD02 higher
- Blue/left on volcano → ShamD02 higher

---

## Legacy Archive

The original Phase 11b results used a `group1_vs_group2` naming convention without explicit numerator/denominator semantics. Those files have been archived to:

```
results/archive/phase11b_group1_vs_group2_legacy/
```

This archive contains the original `de_tables/`, `volcano_plots/`, and `dryrun/` directories. The current `results/phase11b/` files use the control-denominator convention and are the authoritative versions.

---

## Subdirectories

| Directory | Contents | Count |
|-----------|----------|-------|
| `de_tables/` | DE result CSV tables (one per comparison) | 51 |
| `volcano_plots/` | Volcano plot PNGs (one per comparison) | 51 |
| `dryrun/` | Dry-run validation CSV (technical check only) | 1 |

---

## File Naming Rules

All formal result files follow a consistent naming pattern:

```
phase11b_{type}_{tissue}_{comparison_id}_parent_{label}.{ext}
```

Note: the `comparison_id` is a legacy label. Direction is defined by `numerator_group`/`denominator_group` columns in the CSV.

| Component | Values | Examples |
|-----------|--------|----------|
| `{type}` | `de` or `volcano` | `de`, `volcano` |
| `{tissue}` | `brain` or `PB` | `brain`, `PB` |
| `{comparison_id}` | Comparison identifier | `brain_ShamD02_vs_StrokeD02` |
| `{label}` | Parent cell-type label | `Mg`, `Neu`, `Tc`, `Bc` |
| `{ext}` | `.csv` or `.png` | `.csv` for DE tables, `.png` for volcano plots |

### Examples

- DE table: `phase11b_de_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.csv`
- Volcano plot: `phase11b_volcano_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.png`
- Blood DE table: `phase11b_de_PB_blood_ShamD02_vs_StrokeD14_parent_Neu.csv`

### Pairing DE table with volcano plot

To find the matching volcano plot for a DE table (or vice versa), replace `_de_` with `_volcano_` and `.csv` with `.png`:

```
phase11b_de_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.csv
                    ↓
phase11b_volcano_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.png
```

---

## Group Labels Explained

The group labels encode condition + time point:

| Label | Meaning |
|-------|---------|
| `ShamD02` | Sham surgery, Day 2 |
| `StrokeD02` | Stroke (MCAO), Day 2 |
| `StrokeD14` | Stroke (MCAO), Day 14 |

The 3 comparisons executed per cell type:

| comparison_id | numerator | denominator | Interpretation |
|---------------|-----------|-------------|---------------|
| `{tissue}_ShamD02_vs_StrokeD02` | ShamD02 | StrokeD02 | Acute stroke effect (Day 2) |
| `{tissue}_ShamD02_vs_StrokeD14` | ShamD02 | StrokeD14 | Stroke effect at Day 14 |
| `{tissue}_StrokeD02_vs_StrokeD14` | StrokeD02 | StrokeD14 | Temporal evolution within stroke |

**Fold-change direction**: `avg_log2FC = log2(numerator / denominator)`.
- `avg_log2FC > 0` → higher expression in **numerator**
- `avg_log2FC < 0` → higher expression in **denominator**

For example, in `ShamD02_vs_StrokeD02` (denominator=ShamD02, numerator=StrokeD02):
- Positive `avg_log2FC` → higher in StrokeD02 (numerator/case)
- Negative `avg_log2FC` → higher in ShamD02 (denominator/control)

---

## Cell-Type Labels

### Brain (9 parent labels)

BAM, Bc, DC, EC, Gran, MdC, Mg, NK, Tc

### Blood (8 parent labels)

Bc, DC, Eos.Bas, Mo, Neu, NK, Tc, pre

All labels are **parent-level** (not sub.celltype). Sub.celltype DE was deferred.

---

## Filter Applied

All 51 comparisons used cells filtered to:
- `age_group == "young"`
- `sex_sample == "male"`

This means results reflect young male mice only.

---

## Important Notes

### Counts layer NOT raw UMI

The `counts` layer in the Seurat objects is all-zero (v5_empty_counts pattern). It was **never** used as raw UMI counts. All DE was performed on the `data` slot (processed values). Do not interpret any output as raw-count-based.

### Matrix units unresolved

The processed matrix format is `preliminary_processed_noninteger_units_uncertain`. The biological interpretation of log2FC depends on the actual normalization applied to these processed values.

### Pseudoreplication caveat

MAST treats individual cells as independent observations. With 4 vs 4 GSM-level pooled biological replicate experiments per group (4 vs 3 for some blood comparisons), this means the model operates at cell-level resolution without formal sample-level correction. Results are exploratory and are not per-mouse inference.

---

## Index Files

| File | Description |
|------|-------------|
| `phase11b_result_index.tsv` | 51-row index with per-comparison summary stats (gene counts, significant genes, top genes by direction) |
| `phase11b_file_inventory.tsv` | 103-row inventory of all pre-existing Phase 11b artifacts with file sizes |
| `phase11b_quick_lookup.tsv` | Quick lookup by tissue/comparison/parent with direct file paths |

### Index fields

| Field | Meaning |
|-------|---------|
| `result_id` | Unique identifier: `phase11b_{tissue}_{parent}_{comparison_id}` |
| `tissue` | `brain` or `blood` |
| `comparison_id` | Comparison identifier (e.g., `brain_ShamD02_vs_StrokeD02`) |
| `comparison_label` | Human-readable label (e.g., `ShamD02 vs StrokeD02`) |
| `parent_label` | Cell-type label |
| `denominator_group` | Denominator group (control/baseline); direction defined per comparison_id mapping |
| `numerator_group` | Numerator group (case/higher-timepoint); direction defined per comparison_id mapping |
| `de_table_path` | Path to DE CSV |
| `volcano_plot_path` | Path to volcano PNG |
| `n_genes_reported` | Total genes in the DE table |
| `n_sig_padj_0_05` | Genes with `p_val_adj < 0.05` |
| `n_sig_padj_0_05_abs_log2fc_0_25` | Genes with `p_val_adj < 0.05` AND `|avg_log2FC| > 0.25` |
| `top_higher_in_numerator_genes` | Top 5 genes with `avg_log2FC > 0` (higher in numerator), sorted by `p_val_adj` ascending then `avg_log2FC` descending |
| `top_higher_in_denominator_genes` | Top 5 genes with `avg_log2FC < 0` (higher in denominator), sorted by `p_val_adj` ascending then `|avg_log2FC|` descending |
| `runtime_status` | `completed` for all 51 rows |
| `interpretation_label` | `exploratory_cell_level_DE; not_confirmatory_sample_inference` |

---

## Cross-Reference

For full details on methods, parameters, package versions, and limitations, see:
- `results/README.md` — top-level guide
- `docs/phase11b_de_execution_report.md` — full execution report
- `docs/phase11b_method_manifest.tsv` — method parameters
- `docs/phase11b_warning_limitations.tsv` — limitations
- `docs/phase11b_runtime_status.tsv` — per-row runtime metadata
