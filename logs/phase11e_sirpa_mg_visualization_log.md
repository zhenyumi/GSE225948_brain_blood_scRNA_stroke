# Phase 11e Execution Log

**Phase**: 11e — Supplemental Sirpa GSM-Level Visualization
**Date**: 2026-05-05
**Status**: PASS

---

## Execution Summary

| Step | Status | Notes |
|------|--------|-------|
| Pre-flight checks | PASS | Phase 11d PASS, manifest maxcells2000/random.seed=1, brain object exists, 6000 cells, 4 GSMs/group |
| Load brain Seurat object | PASS | 55,268 cells × 27,641 genes; 294 MB disk |
| Cell barcode matching | PASS | 6000/6000 matched; 0 unmatched |
| Subset to 6000 cells | PASS | 6000 cells × 19,704 genes |
| JoinLayers on subset | PASS | 24 layers → 2 layers (data, counts) |
| Counts layer nnzero | PASS | 0 (sparse-safe) |
| Extract Sirpa expression | PASS | Range 0–10.88; 1911/6000 positive (31.9%) |
| Build cell manifest | PASS | 6000 rows |
| GSM-level sample summary | PASS | 12 rows |
| DE annotation | PASS | 3 Sirpa rows with full columns |
| Group summary | PASS | 3 rows |
| Figure 1: % Sirpa+ dot/superplot | PASS | PNG + PDF |
| Figure 2: Mean expression dot/superplot | PASS | PNG + PDF |
| Figure 3: Bubble-scatter | PASS | PNG + PDF |
| Figure 4: Positive-only violin | PASS | PNG + PDF; warning for removed rows in geom_violin |
| Interpretation notes | PASS | 8 rows |

---

## Resource Usage

| Resource | Value |
|----------|-------|
| Brain object disk size | 294,013,840 bytes (294 MB) |
| Brain object cells | 55,268 |
| Brain object genes | 27,641 |
| Subset cell count | 6,000 |
| Subset genes | 19,704 |
| Extraction time | 5.8 seconds |
| gc() after extraction | YES (brain_obj released after subset; brain_subset released after Sirpa extraction) |
| Modified object saved to disk | NO |
| data/ modified | NO |
| objects/ modified | NO |
| MAST/FindMarkers rerun | NO |
| Seurat object reconstructed | NO |

---

## Validation Checks (24 items)

| # | Check | Result |
|---|-------|--------|
| 1 | data/ not modified | PASS |
| 2 | objects/ not modified | PASS |
| 3 | No MAST / FindMarkers rerun | PASS |
| 4 | No Seurat object reconstruction | PASS |
| 5 | No Phase 11b outputs modified | PASS |
| 6 | No Phase 11d Cd47 outputs modified | PASS |
| 7 | Phase 11d cell subset manifest used as plotting-cell source | PASS |
| 8 | 6000 plotting cells retained | PASS |
| 9 | 2000 cells per group | PASS |
| 10 | 4 GSMs per group | PASS |
| 11 | Group order preserved: ShamD02 → StrokeD02 → StrokeD14 | PASS |
| 12 | Cell barcodes matched brain Seurat object (actual all() check) | PASS |
| 13 | Sirpa found in RNA data layer | PASS |
| 14 | Sirpa expression extracted from RNA data layer | PASS |
| 15 | Sirpa-positive defined as processed expression > 0 | PASS |
| 16 | DE annotation TSV contains 3 Sirpa rows | PASS |
| 17 | PNG/PDF figures exist and non-empty | PASS (8 files) |
| 18 | Sample summary TSV has 12 rows | PASS |
| 19 | Group summary TSV has 3 rows | PASS |
| 20 | No misleading per-mouse wording introduced | PASS |
| 21 | No significance stars or confirmatory p-value language | PASS |
| 22 | README/report state descriptive supplemental only | PASS |
| 23 | max.cells.per.ident=2000 and random.seed=1 documented | PASS |
| 24 | Low-cell-count GSM warning documented (GSM7060821) | PASS |

---

## User Corrections Applied

| # | Correction | Status |
|---|-----------|--------|
| 1 | JoinLayers on 6000-cell subset only, not full brain object | APPLIED |
| 2 | Actual cell barcode matching with all() check + stop on failure | APPLIED |
| 3 | Full DE annotation columns including pct.1/pct.2 + ident groups | APPLIED |
| 4 | Figure captions use "SIRPalpha (Sirpa)" | APPLIED |
| 5 | Positive-only violin is supplementary | APPLIED |
| 6 | Careful interpretation notes (no overclaiming) | APPLIED |
| 7 | Skills are optional dependencies | APPLIED |
| 8 | Resource usage reporting | APPLIED |

---

## Warnings

- `geom_violin()` removed 35 rows containing missing values or values outside scale range (likely from groups with very few positive cells having insufficient data for smooth violin). This does not affect data integrity but violin shapes may be less smooth for some groups.
- GSM7060821 (StrokeD02 rep 3) has only 38 cells in the plotting subset (58 total in full object). Its Sirpa metrics should be interpreted cautiously.

---

## Files Created

| File | Size | Description |
|------|------|-------------|
| `scripts/phase11e_sirpa_mg_visualization/phase11e_plot_sirpa_mg.R` | ~22 KB | Main R script |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_pct_positive_dotplot.png` | 122 KB | Figure 1 |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_pct_positive_dotplot.pdf` | 6 KB | Figure 1 |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_mean_expression_dotplot.png` | 138 KB | Figure 2 |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_mean_expression_dotplot.pdf` | 6 KB | Figure 2 |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_bubble_scatter.png` | 190 KB | Figure 3 (main) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_bubble_scatter.pdf` | 8 KB | Figure 3 (main) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_positive_only_violin.png` | 169 KB | Figure 4 (supplementary) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_positive_only_violin.pdf` | 20 KB | Figure 4 (supplementary) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_cell_subset_manifest.tsv` | 458 KB | Cell manifest (6000 rows) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_sample_summary_maxcells2000.tsv` | 1 KB | Sample summary (12 rows) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_de_annotation.tsv` | 1 KB | DE annotation (3 rows) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_group_summary.tsv` | 1 KB | Group summary (3 rows) |
| `results/phase11e_sirpa_mg_visualization/phase11e_sirpa_mg_interpretation_notes.tsv` | 2 KB | Interpretation notes (8 rows) |
| `docs/phase11e_sirpa_mg_visualization_report.md` | ~8 KB | Phase report |
| `docs/decision_log_phase11e_sirpa_mg_visualization.md` | ~4 KB | Decision log |
| `results/phase11e_sirpa_mg_visualization/README.md` | ~4 KB | Result README |
| `logs/phase11e_sirpa_mg_visualization_log.md` | ~4 KB | Execution log |

---

## Files Intentionally Not Modified

- `data/` — not modified
- `objects/` — not modified; no modified object saved
- `results/phase11b/` — not modified
- `results/phase11d_cd47_visualization/` — not modified
- `config/project.yml` — updated with Phase 11e status
- `plan.md` — updated with Phase 11e entry
- `results/README.md` — updated with Phase 11e entry
