# Phase 11e: Supplemental Sirpa GSM-Level Visualization in Microglia

**Phase**: 11e — Supplemental Sirpa GSM-Level Visualization
**Date**: 2026-05-05
**Status**: **PASS**

---

## Purpose

Phase 11e is a supplemental visualization phase for `SIRPalpha (Sirpa)` expression in young male brain microglia (`parent == "Mg"`). It produces 4 figure types (8 files: PNG + PDF each) and 5 TSV tables, using the same 6000-cell Mg plotting subset as Phase 11d Cd47.

**This is NOT a new DE analysis.** It does not run FindMarkers/MAST, does not modify Phase 11b tables, does not modify Phase 11d Cd47 results, and does not change any interpretation. It is a visual companion to the post-remediation Phase 11b results.

---

## Inputs Inspected

| Input | What Was Used |
|-------|---------------|
| `docs/phase11b_method_manifest.tsv` | Verified `max.cells.per.ident=2000` and `random.seed=1` |
| `objects/phase05b/brain_merged_seurat.rds` | Read-only load; 55,268 cells × 27,641 genes; subset to 6000 cells |
| `results/phase11d_cd47_visualization/phase11d_cd47_mg_cell_subset_manifest.tsv` | Cell barcodes for 6000-cell Mg plotting subset |
| `results/phase11b/de_tables/` (3 Mg CSVs) | Sirpa DE annotations only (not modified) |
| `docs/SAMPLE_UNIT_REFERENCE.md` | GSM-level pooled experiment terminology |

### Files Intentionally Not Inspected

- `data/` — not modified
- `objects/` — read-only access; no modified object saved
- `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` — NOT used as active input

---

## Non-Negotiable Provenance Verification

| Check | Result |
|-------|--------|
| `max.cells.per.ident` = 2000 in manifest | PASS |
| `random.seed` = 1 in manifest | PASS |
| Post-remediation Phase 11b Mg DE CSVs used | PASS |
| Archive NOT used as active input | PASS |
| Phase 11d cell manifest used as cell barcode source | PASS |
| Actual cell barcode matching (all 6000 in colnames) | PASS |
| JoinLayers on 6000-cell subset only (not full object) | PASS |

---

## Execution Summary

| Metric | Value |
|--------|-------|
| Brain object disk size | 294,013,840 bytes (294 MB) |
| Brain object cells | 55,268 |
| Brain object genes | 27,641 |
| Subset cell count | 6,000 |
| Subset genes | 19,704 |
| Cell barcodes matched | 6,000 / 6,000 (100%) |
| JoinLayers on subset | 24 layers → 2 layers (data, counts) |
| Counts layer nnzero | 0 (confirmed sparse-safe) |
| Sirpa in RNA data layer | PASS |
| Sirpa expression range | 0 – 10.88 |
| Sirpa-positive cells (expr > 0) | 1,911 / 6,000 (31.9%) |
| gc() after extraction | YES |
| Modified object saved | NO |

---

## GSM-Level Summary (maxcells2000 plotting subset)

| Group | GSM | Replicate | n_cells | Sirpa+ | % Sirpa+ | Mean Sirpa | Mean+ Sirpa |
|-------|-----|-----------|---------|--------|----------|------------|-------------|
| Sham D02 | GSM7060815 | 1 | 459 | 184 | 40.1% | 0.5661 | 1.4122 |
| Sham D02 | GSM7060816 | 2 | 566 | 112 | 19.8% | 0.2178 | 1.1008 |
| Sham D02 | GSM7060817 | 3 | 370 | 79 | 21.4% | 0.2390 | 1.1193 |
| Sham D02 | GSM7060818 | 4 | 605 | 112 | 18.5% | 0.1959 | 1.0584 |
| Stroke D02 | GSM7060819 | 1 | 470 | 188 | 40.0% | 0.7272 | 1.8180 |
| Stroke D02 | GSM7060820 | 2 | 503 | 154 | 30.6% | 0.4268 | 1.3939 |
| Stroke D02 | GSM7060821 | 3 | 38 | 23 | 60.5% | 0.0397 | 0.0656 |
| Stroke D02 | GSM7060822 | 4 | 989 | 389 | 39.3% | 0.5942 | 1.5108 |
| Stroke D14 | GSM7060823 | 1 | 376 | 238 | 63.3% | 1.5086 | 2.3833 |
| Stroke D14 | GSM7060824 | 2 | 374 | 93 | 24.9% | 0.3769 | 1.5157 |
| Stroke D14 | GSM7060825 | 3 | 266 | 159 | 59.8% | 1.2098 | 2.0240 |
| Stroke D14 | GSM7060826 | 4 | 984 | 180 | 18.3% | 0.2023 | 1.1059 |

**Note**: `n_cells` reflects the deterministic maxcells2000 plotting subset. GSM7060821 had only 58 total Mg cells, resulting in 38 cells in the plotting subset.

---

## Phase 11b Sirpa DE Annotations (Post-Remediation)

| Comparison | avg_log2FC | p_val | p_val_adj | pct.1 | pct.2 | numerator | denominator |
|-----------|-----------|-------|-----------|-------|-------|-----------|-------------|
| ShamD02 vs StrokeD02 | +4.9632 | 0.0155 | 1.0 | 0.372 | 0.244 | StrokeD02 | ShamD02 |
| ShamD02 vs StrokeD14 | +5.5303 | 0.000365 | 1.0 | 0.341 | 0.244 | StrokeD14 | ShamD02 |
| StrokeD02 vs StrokeD14 | +0.5671 | 6.29e-19 | 1.24e-14 | 0.341 | 0.372 | StrokeD14 | StrokeD02 |

All from post-remediation Phase 11b with `max.cells.per.ident=2000` and `random.seed=1`.

**Critical interpretation note for StrokeD02 vs StrokeD14**: avg_log2FC is positive (higher in StrokeD14) but pct.1=0.341 < pct.2=0.372, meaning the detection fraction is slightly lower in StrokeD14 while the mean expression among expressing cells is higher. This is consistent with MAST's hurdle model which separates zero-inflation from continuous expression. Detection fraction and continuous expression component do not always move in the same direction.

---

## Outputs Produced

### Figures (8 files)

| Output | Path | Description |
|--------|------|-------------|
| % Sirpa+ dot/superplot PNG | `phase11e_sirpa_mg_pct_positive_dotplot.png` | GSM-level % Sirpa+ with group median + min-max range |
| % Sirpa+ dot/superplot PDF | `phase11e_sirpa_mg_pct_positive_dotplot.pdf` | Same as above |
| Mean expression dot/superplot PNG | `phase11e_sirpa_mg_mean_expression_dotplot.png` | GSM-level mean Sirpa with group median + min-max range |
| Mean expression dot/superplot PDF | `phase11e_sirpa_mg_mean_expression_dotplot.pdf` | Same as above |
| Bubble-scatter PNG | `phase11e_sirpa_mg_bubble_scatter.png` | **MAIN RECOMMENDED**: y=%+, color=mean expr, size=n_cells |
| Bubble-scatter PDF | `phase11e_sirpa_mg_bubble_scatter.pdf` | Same as above |
| Positive-only violin PNG | `phase11e_sirpa_mg_positive_only_violin.png` | **SUPPLEMENTARY**: Sirpa>0 cells only |
| Positive-only violin PDF | `phase11e_sirpa_mg_positive_only_violin.pdf` | Same as above |

### Tables (5 files)

| Output | Path | Rows |
|--------|------|------|
| Cell manifest | `phase11e_sirpa_mg_cell_subset_manifest.tsv` | 6000 |
| Sample summary | `phase11e_sirpa_mg_sample_summary_maxcells2000.tsv` | 12 |
| DE annotation | `phase11e_sirpa_mg_de_annotation.tsv` | 3 |
| Group summary | `phase11e_sirpa_mg_group_summary.tsv` | 3 |
| Interpretation notes | `phase11e_sirpa_mg_interpretation_notes.tsv` | 8 |

---

## Recommended Figure

**Main recommended figure**: `phase11e_sirpa_mg_bubble_scatter` — shows both % Sirpa+ (y-axis) and mean expression (color) in a single plot, with cell count encoded as bubble size.

**Positive-only violin** is supplementary: it excludes Sirpa-negative Mg cells and may be misleading if interpreted as the full Mg expression distribution.

---

## Group-Level Sirpa Summary

| Group | n_gsm | Total Cells | Mean % Sirpa+ | Range % Sirpa+ | Mean Expression | Range Expression |
|-------|-------|-------------|---------------|----------------|-----------------|------------------|
| Sham D02 | 4 | 2000 | 24.9% | 18.5%–40.1% | 0.3047 | 0.1959–0.5661 |
| Stroke D02 | 4 | 2000 | 42.6% | 30.6%–60.5% | 0.4470 | 0.0397–0.7272 |
| Stroke D14 | 4 | 2000 | 41.6% | 18.3%–63.3% | 0.8244 | 0.2023–1.5086 |

**Low cell count warning**: GSM7060821 (StrokeD02 rep 3) has only 38 cells in the plotting subset.

---

## Limitations

- Phase 11e inherits all Phase 11b limitations: processed non-integer matrix, cell-level MAST exploratory DE, pseudoreplication caveat, max.cells.per.ident = 2000, random.seed = 1.
- This is descriptive/exploratory visualization, not confirmatory sample-level inference.
- Do not infer mechanisms, causality, biomarker validity, pathway activation, or composition change from these plots.
- Individual mouse-level expression values are not recoverable from the current processed matrices.
- `Sirpa-positive` = processed RNA data layer expression > 0. This is NOT raw UMI detection.
- Positive-only violin excludes Sirpa-negative cells; interpret as supplementary only.

---

## Provenance

- Source object: `objects/phase05b/brain_merged_seurat.rds` (read-only; 294 MB disk)
- Cell barcodes: `results/phase11d_cd47_visualization/phase11d_cd47_mg_cell_subset_manifest.tsv`
- DE annotations: active `results/phase11b/de_tables/` (post-remediation)
- Archive: NOT used — `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` excluded
- JoinLayers on 6000-cell subset only (not full brain object)
- gc() run after extraction; no modified object saved to disk
