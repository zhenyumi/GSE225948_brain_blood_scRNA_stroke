# Phase 11d Execution Log

**Date**: 2026-05-04 11:47:48
**Status**: COMPLETE (pending validation)

---


=== Phase 11d: Pre-flight checks ===
  max.cells.per.ident = 2000: PASS
  random.seed = 1: PASS
  brain_merged_seurat.rds: 294 MB
  3 Mg DE CSVs (active Phase 11b): PASS
  Archive path exists (will NOT use): TRUE
  Seurat: 5.5.0
  ggplot2: 4.0.3
  viridis: 0.6.5
  Matrix: 1.7.3
  Output directory created: results/phase11d_cd47_visualization/

=== Phase 11d: Loading brain_merged_seurat.rds ===
  Loaded: 55268 cells, 27641 genes
  Load time: 2.1s

=== Phase 11d: Subsetting to young male Mg ===
  Young male cells: 43269
  Mg cells: 24707
  Young male Mg target cells: 18737
  Subset verification: PASS (all young, male, Mg, valid groups)
  Cells per group:
    ShamD02: 10874
    StrokeD02: 2693
    StrokeD14: 5170
  GSMs per group:
    ShamD02: 4 GSMs: GSM7060815, GSM7060816, GSM7060817, GSM7060818
    StrokeD02: 4 GSMs: GSM7060819, GSM7060820, GSM7060821, GSM7060822
    StrokeD14: 4 GSMs: GSM7060823, GSM7060824, GSM7060825, GSM7060826
  GSM count verification: PASS (4 per group, 12 total)

=== Phase 11d: JoinLayers on Mg subset ===
  Layers BEFORE JoinLayers: 24
  Layers AFTER JoinLayers: 2
    data, counts
  JoinLayers time: 1.5s
  RNA@counts nnzero: 0 (must be 0)
  Cd47 in RNA data layer: PASS

=== Phase 11d: max.cells.per.ident=2000 plotting subset ===
  ShamD02: 2000 cells selected (of 10874 total)
  StrokeD02: 2000 cells selected (of 2693 total)
  StrokeD14: 2000 cells selected (of 5170 total)
  Total plotting subset: 6000 cells

=== Phase 11d: Building cell subset manifest ===
  Cell manifest rows: 6000
  Cd47-positive cells (expr > 0): 1205/6000

=== Phase 11d: Computing GSM-level summaries ===
  GSM-level summary (12 rows):
    Sham D02 | 1 GSM7060815 | n=459 | Cd47+=74 (16.12%) | mean=0.2139
    Sham D02 | 2 GSM7060816 | n=566 | Cd47+=82 (14.49%) | mean=0.1492
    Sham D02 | 3 GSM7060817 | n=370 | Cd47+=53 (14.32%) | mean=0.1522
    Sham D02 | 4 GSM7060818 | n=605 | Cd47+=95 (15.7%) | mean=0.1567
    Stroke D02 | 1 GSM7060819 | n=470 | Cd47+=94 (20%) | mean=0.2429
    Stroke D02 | 2 GSM7060820 | n=503 | Cd47+=74 (14.71%) | mean=0.1537
    Stroke D02 | 3 GSM7060821 | n=38 | Cd47+=19 (50%) | mean=0.1255
    Stroke D02 | 4 GSM7060822 | n=989 | Cd47+=275 (27.81%) | mean=0.3528
    Stroke D14 | 1 GSM7060823 | n=376 | Cd47+=120 (31.91%) | mean=0.5236
    Stroke D14 | 2 GSM7060824 | n=374 | Cd47+=56 (14.97%) | mean=0.1884
    Stroke D14 | 3 GSM7060825 | n=266 | Cd47+=113 (42.48%) | mean=0.6182
    Stroke D14 | 4 GSM7060826 | n=984 | Cd47+=150 (15.24%) | mean=0.1405

=== Phase 11d: Reading Cd47 DE annotations from Phase 11b ===
  ShamD02_vs_StrokeD02: log2FC=1.395 p=3.251032e-03 padj=1e+00 pct.1=0.229 pct.2=0.149
  ShamD02_vs_StrokeD14: log2FC=3.658 p=1.098314e-02 padj=1e+00 pct.1=0.219 pct.2=0.149
  StrokeD02_vs_StrokeD14: log2FC=2.263 p=2.356478e-10 padj=4.643205e-06 pct.1=0.219 pct.2=0.229

=== Phase 11d: Generating bubble plot ===
  Bubble plot saved: PNG + PDF

=== Phase 11d: Generating violin plot ===
  Violin plot saved: PNG + PDF

=== Phase 11d: Writing output files ===
  Cell subset manifest: 6000 rows
  Sample summary: 12 rows
  DE annotation: 3 rows

=== Phase 11d: Writing result README ===
  Result README: written

=== Phase 11d: COMPLETE ===

---

# Phase 11d Enhanced Visualization Execution Log

**Date**: 2026-05-04 12:28
**Status**: COMPLETE
**Script**: `scripts/phase11d_cd47_visualization/phase11d_plot_cd47_mg_enhanced.R`

=== Phase 11d Enhanced: Pre-flight checks ===
  Phase 11d PASS: PASS
  Sample summary: 12 rows: PASS
  Cell manifest: 6000 rows: PASS
  Group labels: PASS
  4 GSMs per group: PASS
  Input basis: max.cells.per.ident=2000, random.seed=1 (from Phase 11d provenance)
  Cell-level cd47_expression in manifest: PASS (can produce Figure 4)
  Pre-flight checks: ALL PASS

  Data summary:
    ShamD02: n=4 | pct_cd47+ range: 14.32%-16.12% | mean_expr range: 0.1492-0.2139
    StrokeD02: n=4 | pct_cd47+ range: 14.71%-50% | mean_expr range: 0.1255-0.3528
    StrokeD14: n=4 | pct_cd47+ range: 14.97%-42.48% | mean_expr range: 0.1405-0.6182

=== Phase 11d Enhanced: Computing group-level summaries ===
  Group-level summary:
    Sham D02 | n_gsm=4 | total_cells=2000 | mean_pct_cd47+=15.1575% (14.32%-16.12%, SEM=0.4442) | mean_expr=0.168 (0.1492-0.2139, SEM=0.0154) | low_cell_flag=FALSE
    Stroke D02 | n_gsm=4 | total_cells=2000 | mean_pct_cd47+=28.13% (14.71%-50%, SEM=7.7706) | mean_expr=0.2187 (0.1255-0.3528, SEM=0.0512) | low_cell_flag=TRUE
    Stroke D14 | n_gsm=4 | total_cells=2000 | mean_pct_cd47+=26.15% (14.97%-42.48%, SEM=6.7322) | mean_expr=0.3677 (0.1405-0.6182, SEM=0.1193) | low_cell_flag=FALSE

=== Phase 11d Enhanced: Figure 1 — % Cd47+ dot/superplot ===
  Saved: phase11d_cd47_mg_enhanced_pct_cd47_positive.png/pdf

=== Phase 11d Enhanced: Figure 2 — Mean Cd47 expression dot/superplot ===
  Saved: phase11d_cd47_mg_enhanced_mean_expression.png/pdf

=== Phase 11d Enhanced: Figure 3 — Bubble-scatter plot ===
  Saved: phase11d_cd47_mg_enhanced_bubble_scatter.png/pdf

=== Phase 11d Enhanced: Figure 4 — Positive-only violin (optional) ===
  Cd47-positive cells: 1205/6000 (20.1%)
  Saved: phase11d_cd47_mg_enhanced_positive_only_violin.png/pdf

=== Phase 11d Enhanced: Writing output files ===
  Enhanced group summary: 3 rows
  Enhanced interpretation notes: 6 rows

=== Phase 11d Enhanced: COMPLETE ===
  Enhanced outputs written to: results/phase11d_cd47_visualization/
  Original Phase 11d outputs: RETAINED (not modified)
  data/ modified: NO
  objects/ modified: NO
  MAST/FindMarkers rerun: NO
  Seurat object loaded: NO
  Seurat object reconstructed: NO
