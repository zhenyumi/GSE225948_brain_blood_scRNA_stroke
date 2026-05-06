# Phase 11d: Supplemental Cd47 GSM-Level Visualization Report

**Phase**: 11d — Supplemental Cd47 GSM-Level Visualization
**Date**: 2026-05-04
**Status**: **PASS**

---

## Purpose

Phase 11d is a supplemental visualization phase for `Cd47` expression in young male brain microglia (`parent == "Mg"`). It produces one grouped bubble plot and one grouped violin plot ordered as Sham D02 → Stroke D02 → Stroke D14.

**This is NOT a new DE analysis.** It does not run FindMarkers/MAST, does not modify Phase 11b tables, and does not change Phase 11b interpretation. It is a visual companion to the post-remediation Phase 11b results.

---

## Inputs Inspected

| Input | What Was Used |
|-------|---------------|
| `docs/phase11b_method_manifest.tsv` | Verified `max.cells.per.ident=2000` and `random.seed=1` |
| `objects/phase05b/brain_merged_seurat.rds` | Read-only load; 55,268 cells × 27,641 genes |
| `results/phase11b/de_tables/` (3 Mg CSVs) | Cd47 DE annotations only (not modified) |
| `docs/SAMPLE_UNIT_REFERENCE.md` | GSM-level pooled experiment terminology |
| `docs/phase11d_cd47_visualization_plan.md` | Pre-existing planning document |

### Files Intentionally Not Inspected

- `data/` — not modified
- `objects/` — read-only access
- `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` — NOT used as active input

---

## Non-Negotiable Provenance Verification

| Check | Result |
|-------|--------|
| `max.cells.per.ident` = 2000 in manifest | PASS |
| `random.seed` = 1 in manifest | PASS |
| Post-remediation Phase 11b Mg DE CSVs used | PASS |
| Archive NOT used as active input | PASS |

---

## Execution Summary

| Metric | Value |
|--------|-------|
| Brain object loaded | 55,268 cells, 27,641 genes |
| Young male Mg cells | 18,737 |
| Groups | ShamD02 (10,874), StrokeD02 (2,693), StrokeD14 (5,170) |
| GSMs per group | 4 each (12 total) |
| JoinLayers result | 2 layers (data, counts) |
| Counts layer nnzero | 0 (confirmed sparse-safe) |
| Cd47 in RNA data layer | PASS |
| Plotting subset | 6,000 cells (2,000 per group) |
| Cd47-positive cells (expr > 0) | 1,205 / 6,000 (20.1%) |

---

## GSM-Level Summary (maxcells2000 plotting subset)

| Group | GSM | Replicate | n_cells | Cd47+ | % Cd47+ | Mean Cd47 |
|-------|-----|-----------|---------|-------|---------|-----------|
| Sham D02 | GSM7060815 | 1 | 459 | 74 | 16.12% | 0.2139 |
| Sham D02 | GSM7060816 | 2 | 566 | 82 | 14.49% | 0.1492 |
| Sham D02 | GSM7060817 | 3 | 370 | 53 | 14.32% | 0.1522 |
| Sham D02 | GSM7060818 | 4 | 605 | 95 | 15.70% | 0.1567 |
| Stroke D02 | GSM7060819 | 1 | 470 | 94 | 20.00% | 0.2429 |
| Stroke D02 | GSM7060820 | 2 | 503 | 74 | 14.71% | 0.1537 |
| Stroke D02 | GSM7060821 | 3 | 38 | 19 | 50.00% | 0.1255 |
| Stroke D02 | GSM7060822 | 4 | 989 | 275 | 27.81% | 0.3528 |
| Stroke D14 | GSM7060823 | 1 | 376 | 120 | 31.91% | 0.5236 |
| Stroke D14 | GSM7060824 | 2 | 374 | 56 | 14.97% | 0.1884 |
| Stroke D14 | GSM7060825 | 3 | 266 | 113 | 42.48% | 0.6182 |
| Stroke D14 | GSM7060826 | 4 | 984 | 150 | 15.24% | 0.1405 |

**Note**: `n_cells` reflects the deterministic maxcells2000 plotting subset. StrokeD02 total was 2,693 → subsampled to 2,000. GSM7060821 had only 58 total Mg cells, resulting in 38 cells in the plotting subset.

---

## Phase 11b Cd47 DE Annotations (Post-Remediation)

| Comparison | avg_log2FC | p_val | p_val_adj | pct.1 | pct.2 |
|-----------|-----------|-------|-----------|-------|-------|
| ShamD02 vs StrokeD02 | +1.3955 | 3.25e-03 | 1.00 | 0.229 | 0.149 |
| ShamD02 vs StrokeD14 | +3.6584 | 1.10e-02 | 1.00 | 0.219 | 0.149 |
| StrokeD02 vs StrokeD14 | +2.2630 | 2.36e-10 | 4.64e-06 | 0.219 | 0.229 |

All from post-remediation Phase 11b with `max.cells.per.ident=2000` and `random.seed=1`.

---

## Outputs Produced

| Output | Path | Size |
|--------|------|------|
| Bubble plot PNG | `results/phase11d_cd47_visualization/phase11d_cd47_mg_grouped_bubble.png` | 221 KB |
| Bubble plot PDF | `results/phase11d_cd47_visualization/phase11d_cd47_mg_grouped_bubble.pdf` | 7.3 KB |
| Violin plot PNG | `results/phase11d_cd47_visualization/phase11d_cd47_mg_grouped_violin.png` | 141 KB |
| Violin plot PDF | `results/phase11d_cd47_visualization/phase11d_cd47_mg_grouped_violin.pdf` | 19 KB |
| Sample summary | `results/phase11d_cd47_visualization/phase11d_cd47_mg_sample_summary_maxcells2000.tsv` | 12 rows |
| Cell subset manifest | `results/phase11d_cd47_visualization/phase11d_cd47_mg_cell_subset_manifest.tsv` | 6,000 rows |
| DE annotation | `results/phase11d_cd47_visualization/phase11d_cd47_mg_cd47_de_annotation.tsv` | 3 rows |
| Result README | `results/phase11d_cd47_visualization/README.md` | — |
| Execution log | `logs/phase11d_cd47_visualization_log.md` | — |
| Decision log | `docs/decision_log_phase11d_cd47_visualization.md` | — |

---

## Validation Checklist

| # | Check | Result |
|---|-------|--------|
| 1 | data/ not modified | PASS |
| 2 | objects/ not modified | PASS |
| 3 | Archive not used as active input | PASS |
| 4 | Existing Phase 11d archived (if any) | PASS (no prior outputs existed) |
| 5 | PNG/PDF exist and non-empty | PASS (221K, 7.3K, 141K, 19K) |
| 6 | Sample summary 12 rows | PASS |
| 7 | 4 GSMs per group | PASS |
| 8 | Group order ShamD02 → StrokeD02 → StrokeD14 | PASS |
| 9 | Cd47 in RNA data layer | PASS |
| 10 | Mg subset parent = Mg | PASS (script assertion) |
| 11 | age_group = young | PASS (script assertion) |
| 12 | sex_sample = male | PASS (script assertion) |
| 13 | max.cells.per.ident=2000 and random.seed=1 in README | PASS |
| 14 | Sample summary from maxcells2000 | PASS |
| 15 | Cd47-positive = processed expr > 0 | PASS |
| 16 | Bubble plot size/color correct | PASS |
| 17 | Violin plot GSM summary points | PASS |
| 18 | No confirmatory sample-level DE claims | PASS |

**All 18 checks: PASS**

---

## What Must Not Be Inferred

- Do not infer new differential expression from Phase 11d plots.
- Do not infer confirmatory sample-level statistical significance.
- Do not infer individual mouse-level expression from GSM-level pooled experiments.
- Do not infer mechanism, causality, biomarker validity, pathway activation, or composition change.
- Do not treat the violin distributions as sample-level inference; they are cell-level displays with GSM-level summaries overlaid.

---

## Residual Limitations

- Phase 11d inherits all Phase 11b limitations: processed non-integer matrix, cell-level MAST exploratory DE, pseudoreplication caveat.
- GSM7060821 (Stroke D02 replicate 3) has only 58 total Mg cells; 38 in the plotting subset — sparse representation.
- The maxcells2000 plotting subset is a random sample; re-running with a different seed would produce slightly different per-GSM counts.
- Individual mouse-level expression values are not recoverable from the current processed matrices.

---

## Files Intentionally Not Touched

- `data/` — zero modification
- `objects/` — read-only access
- `results/phase11b/` — read-only annotation; not modified
- `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` — NOT used

---

# Phase 11d Enhanced Visualization Remediation

**Date**: 2026-05-04
**Status**: **PASS**
**Script**: `scripts/phase11d_cd47_visualization/phase11d_plot_cd47_mg_enhanced.R`

## Purpose

Phase 11d enhanced visualization produces supplemental, more intuitive GSM-level / pooled-experiment-level Cd47 plots.
It reads ONLY the existing Phase 11d TSVs (`sample_summary_maxcells2000.tsv` + `cell_subset_manifest.tsv`).
It does NOT load Seurat objects, does NOT run DE, does NOT modify `data/` or `objects/`.
Original Phase 11d PASS is preserved; enhanced outputs are additive.

## Inputs Inspected

| Input | What Was Used |
|-------|---------------|
| `phase11d_cd47_mg_sample_summary_maxcells2000.tsv` | 12 rows; GSM-level summaries |
| `phase11d_cd47_mg_cell_subset_manifest.tsv` | 6,000 rows; cell-level Cd47 expression |
| `docs/phase11b_method_manifest.tsv` | Verified `max.cells.per.ident=2000`, `random.seed=1` |

**No Seurat object loaded. No DE rerun. No data/ or objects/ modification.**

## Enhanced Outputs Produced

| Output | Path | Size |
|--------|------|------|
| % Cd47+ dot/superplot PNG | `phase11d_cd47_mg_enhanced_pct_cd47_positive.png` | 113 KB |
| % Cd47+ dot/superplot PDF | `phase11d_cd47_mg_enhanced_pct_cd47_positive.pdf` | 5.9 KB |
| Mean expression dot/superplot PNG | `phase11d_cd47_mg_enhanced_mean_expression.png` | 126 KB |
| Mean expression dot/superplot PDF | `phase11d_cd47_mg_enhanced_mean_expression.pdf` | 5.9 KB |
| Bubble-scatter PNG | `phase11d_cd47_mg_enhanced_bubble_scatter.png` | 196 KB |
| Bubble-scatter PDF | `phase11d_cd47_mg_enhanced_bubble_scatter.pdf` | 8.2 KB |
| Positive-only violin PNG | `phase11d_cd47_mg_enhanced_positive_only_violin.png` | 152 KB |
| Positive-only violin PDF | `phase11d_cd47_mg_enhanced_positive_only_violin.pdf` | 20 KB |
| Group summary TSV | `phase11d_cd47_mg_enhanced_group_summary.tsv` | 3 rows |
| Interpretation notes TSV | `phase11d_cd47_mg_enhanced_interpretation_notes.tsv` | 6 rows |

## Enhanced Group Summary

| Group | n GSM | % Cd47+ range | SEM | Mean Cd47 range | SEM | Low-cell flag |
|-------|-------|---------------|-----|-----------------|-----|---------------|
| Sham D02 | 4 | 14.32-16.12% | 0.44 | 0.1492-0.2139 | 0.0154 | FALSE |
| Stroke D02 | 4 | 14.71-50.00% | 7.77 | 0.1255-0.3528 | 0.0512 | TRUE (GSM7060821 n=38) |
| Stroke D14 | 4 | 14.97-42.48% | 6.73 | 0.1405-0.6182 | 0.1193 | FALSE |

## Enhanced Validation Checklist

| # | Check | Result |
|---|-------|--------|
| 1 | data/ not modified | PASS |
| 2 | objects/ not modified | PASS |
| 3 | No MAST/FindMarkers rerun | PASS (no DE in script) |
| 4 | No Seurat object reconstruction | PASS (no readRDS of objects in script) |
| 5 | Original Phase 11d outputs retained | PASS (timestamps unchanged at 11:47) |
| 6 | Enhanced PNG/PDF non-empty | PASS (113K-200K, 6K-20K) |
| 7 | Enhanced group summary TSV exists | PASS (3 rows, 14 columns) |
| 8 | Enhanced interpretation notes TSV exists | PASS (6 rows) |
| 9 | Sample summary still 12 rows | PASS |
| 10 | 4 GSMs per group | PASS |
| 11 | GSM7060821 low-cell warning present | PASS (N03 in interpretation notes) |
| 12 | No misleading per-mouse wording introduced | PASS (all uses are "not one mouse" or "mouse-level expression cannot be recovered") |
| 13 | No significance stars or confirmatory p-value language | PASS |
| 14 | Group order ShamD02 → StrokeD02 → StrokeD14 | PASS |
| 15 | Captions mention maxcells2000 and seed=1 | PASS |
| 16 | README states descriptive supplemental only | PASS |

**All 16 checks: PASS**

## Interpretation Notes

- StrokeD02 is heterogeneous, not uniformly elevated across all pooled experiments
- StrokeD14 contains high-expression pooled experiments but also within-group heterogeneity
- GSM7060821 has low Mg cell count (n=38) and should be interpreted cautiously
- Current data do NOT support "4/4 Stroke pooled experiments all exceed 4/4 Sham pooled experiments"
- More accurate: StrokeD14 shows higher Cd47 expression in some pooled experiments with clear within-group heterogeneity; StrokeD02 is mixed/heterogeneous
- Each point = GSM-level pooled experiment (4-5 pooled hemispheres), not a single mouse
- Individual mouse-level expression cannot be recovered from pooled experiments
- All summaries based on max.cells.per.ident=2000, random.seed=1 plotting subset
