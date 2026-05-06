# Phase 11d: Supplemental Cd47 GSM-Level Visualization

**Phase**: 11d — Supplemental Cd47 GSM-Level Visualization
**Date**: 2026-05-04
**Status**: PASS

---

## Purpose

This directory contains supplemental visualizations for Cd47 expression in young male brain microglia (Mg).
Phase 11d is a **supplemental visualization only**, not a new DE analysis, not a replacement for Phase 11b MAST results,
and not confirmatory sample-level inference.

## Conventions

- **Sample unit**: Each point represents one **GSM-level pooled experiment** (independent Drop-seq library / GEO Sample),
  not an individual mouse. Young brain n = 4 means four independent pooled GSM-level experiments per condition;
  each brain GSM was generated from 4-5 pooled hemispheres.
- **Cd47-positive**: Defined as processed Cd47 expression > 0 in the RNA data layer.
  This is log-normalized processed expression, NOT raw UMI detection.
- **Plotting subset**: max.cells.per.ident = 2000, random.seed = 1 (matches Phase 11b remediation parameters).
- **DE annotations**: From post-remediation Phase 11b MAST cell-level DE with max.cells.per.ident=2000.

## Files

### Original Phase 11d Outputs

| File | Description |
|------|-------------|
| `phase11d_cd47_mg_grouped_bubble.png/pdf` | Bubble plot: circle size = % Cd47+ Mg cells, color = mean Cd47 expression |
| `phase11d_cd47_mg_grouped_violin.png/pdf` | Violin plot: cell-level distribution with GSM-level summary points |
| `phase11d_cd47_mg_sample_summary_maxcells2000.tsv` | GSM-level summary metrics (12 rows) |
| `phase11d_cd47_mg_cell_subset_manifest.tsv` | Cell-level manifest of plotting subset |
| `phase11d_cd47_mg_cd47_de_annotation.tsv` | Cd47 DE annotations from active Phase 11b Mg tables |

### Enhanced Phase 11d Outputs (supplemental, additive to originals)

| File | Description |
|------|-------------|
| `phase11d_cd47_mg_enhanced_pct_cd47_positive.png/pdf` | GSM-level % Cd47+ dot/superplot with mean ± SEM |
| `phase11d_cd47_mg_enhanced_mean_expression.png/pdf` | GSM-level mean Cd47 expression dot/superplot with mean ± SEM |
| `phase11d_cd47_mg_enhanced_bubble_scatter.png/pdf` | Enhanced bubble-scatter: x=group, y=%+, color=mean expr, size=n cells |
| `phase11d_cd47_mg_enhanced_positive_only_violin.png/pdf` | Violin of Cd47 expression among positive cells only |
| `phase11d_cd47_mg_enhanced_group_summary.tsv` | Group-level summary with min/max/SEM (3 rows) |
| `phase11d_cd47_mg_enhanced_interpretation_notes.tsv` | Machine-readable interpretation notes (6 rows) |

## Phase 11b Cd47 DE Annotations

| Comparison | avg_log2FC | p_val | p_val_adj | pct.1 | pct.2 |
|-----------|-----------|-------|-----------|-------|-------|
| ShamD02 vs StrokeD02 | 1.3955 | 3.251032e-03 | 1e+00 | 0.229 | 0.149 |
| ShamD02 vs StrokeD14 | 3.6584 | 1.098314e-02 | 1e+00 | 0.219 | 0.149 |
| StrokeD02 vs StrokeD14 | 2.2630 | 2.356478e-10 | 4.643205e-06 | 0.219 | 0.229 |

## Limitations

- Phase 11d inherits all Phase 11b limitations: processed non-integer matrix, cell-level MAST exploratory DE,
  pseudoreplication caveat, max.cells.per.ident = 2000, random.seed = 1.
- This is descriptive/exploratory visualization, not confirmatory sample-level inference.
- Do not infer mechanisms, causality, biomarker validity, pathway activation, or composition change from these plots.
- Individual mouse-level expression values are not recoverable from the current processed matrices.

## Provenance

- Source object: `objects/phase05b/brain_merged_seurat.rds` (read-only)
- DE annotations: active `results/phase11b/de_tables/` (post-remediation)
- Archive: NOT used — `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` excluded

