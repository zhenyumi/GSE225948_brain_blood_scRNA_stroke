# Phase 11e: Supplemental Sirpa GSM-Level Visualization

**Phase**: 11e — Supplemental Sirpa GSM-Level Visualization
**Date**: 2026-05-05
**Status**: PASS

---

## Purpose

This directory contains supplemental visualizations for SIRPalpha (Sirpa) expression in young male brain microglia (Mg).
Phase 11e is a **supplemental visualization only**, not a new DE analysis, not a replacement for Phase 11b MAST results,
and not confirmatory sample-level inference.

## Conventions

- **Sample unit**: Each point represents one **GSM-level pooled experiment** (independent Drop-seq library / GEO Sample),
  not an individual mouse. Young brain n = 4 means four independent pooled GSM-level experiments per condition;
  each brain GSM was generated from 4-5 pooled hemispheres.
- **Sirpa-positive**: Defined as processed Sirpa expression > 0 in the RNA data layer.
  This is log-normalized processed expression, NOT raw UMI detection.
- **Plotting subset**: max.cells.per.ident = 2000, random.seed = 1 (matches Phase 11b remediation parameters).
  Same 6000-cell Mg plotting subset used for Phase 11d Cd47.
- **DE annotations**: From post-remediation Phase 11b MAST cell-level DE with max.cells.per.ident=2000.
- **Gene symbol**: `Sirpa` is the code gene symbol; `SIRPalpha (Sirpa)` is the display label.
- **Main recommended figure**: `phase11e_sirpa_mg_bubble_scatter` (shows % positive + mean expression in one plot).
- **Positive-only violin**: Supplementary figure only; excludes Sirpa-negative Mg cells.

## Files

### Figures

| File | Description |
|------|-------------|
| `phase11e_sirpa_mg_pct_positive_dotplot.png/pdf` | GSM-level % Sirpa+ dot/superplot with group median + min-max range |
| `phase11e_sirpa_mg_mean_expression_dotplot.png/pdf` | GSM-level mean Sirpa expression dot/superplot with group median + min-max range |
| `phase11e_sirpa_mg_bubble_scatter.png/pdf` | **MAIN RECOMMENDED**: y=%+, color=mean expr, size=n cells |
| `phase11e_sirpa_mg_positive_only_violin.png/pdf` | **SUPPLEMENTARY**: Violin of Sirpa expression among positive cells only |

### Tables

| File | Description |
|------|-------------|
| `phase11e_sirpa_mg_cell_subset_manifest.tsv` | Cell-level manifest with Sirpa expression (6000 rows) |
| `phase11e_sirpa_mg_sample_summary_maxcells2000.tsv` | GSM-level summary metrics (12 rows) |
| `phase11e_sirpa_mg_de_annotation.tsv` | Sirpa DE annotations from active Phase 11b Mg tables (3 rows) |
| `phase11e_sirpa_mg_group_summary.tsv` | Group-level summary with min/max (3 rows) |
| `phase11e_sirpa_mg_interpretation_notes.tsv` | Machine-readable interpretation notes (8 rows) |

## Phase 11b Sirpa DE Annotations

| Comparison | avg_log2FC | p_val | p_val_adj | pct.1 | pct.2 | numerator | denominator |
|-----------|-----------|-------|-----------|-------|-------|-----------|-------------|
| ShamD02 vs StrokeD02 | +4.9632 | 0.0155 | 1.0 | 0.372 | 0.244 | StrokeD02 | ShamD02 |
| ShamD02 vs StrokeD14 | +5.5303 | 0.000365 | 1.0 | 0.341 | 0.244 | StrokeD14 | ShamD02 |
| StrokeD02 vs StrokeD14 | +0.5671 | 6.29e-19 | 1.24e-14 | 0.341 | 0.372 | StrokeD14 | StrokeD02 |

## Group-Level Sirpa Summary

| Group | n_gsm | Total Cells | Mean % Sirpa+ | Range % Sirpa+ | Mean Expression |
|-------|-------|-------------|---------------|----------------|-----------------|
| Sham D02 | 4 | 2000 | 24.9% | 18.5%–40.1% | 0.3047 |
| Stroke D02 | 4 | 2000 | 42.6% | 30.6%–60.5% | 0.4470 |
| Stroke D14 | 4 | 2000 | 41.6% | 18.3%–63.3% | 0.8244 |

**Low cell count warning**: GSM7060821 (StrokeD02 rep 3) has only 38 cells in the plotting subset.

## Limitations

- Phase 11e inherits all Phase 11b limitations: processed non-integer matrix, cell-level MAST exploratory DE,
  pseudoreplication caveat, max.cells.per.ident = 2000, random.seed = 1.
- This is descriptive/exploratory visualization, not confirmatory sample-level inference.
- Do not infer mechanisms, causality, biomarker validity, pathway activation, or composition change from these plots.
- Individual mouse-level expression values are not recoverable from the current processed matrices.
- `Sirpa-positive` = processed RNA data layer expression > 0. This is NOT raw UMI detection.
- Positive-only violin excludes Sirpa-negative cells; interpret as supplementary only.

## Provenance

- Source object: `objects/phase05b/brain_merged_seurat.rds` (read-only; 294 MB disk)
- Cell barcodes: `results/phase11d_cd47_visualization/phase11d_cd47_mg_cell_subset_manifest.tsv`
- DE annotations: active `results/phase11b/de_tables/` (post-remediation)
- Archive: NOT used — `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` excluded
- JoinLayers on 6000-cell subset only (not full brain object)
- gc() run after extraction; no modified object saved to disk
