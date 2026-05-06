Loading brain_merged_seurat.rds ...
  Loaded: 55268 cells, 27641 genes
Filtering to age_group == 'young' & sex_sample == 'male' ...
  Young-male cells: 43269 / 55268
Subsetting to parent == 'NK' & young-male ...
  NK young-male cells: 484
  Layers BEFORE JoinLayers: 24
    counts.1, counts.2, counts.3, counts.4, counts.5, counts.6, counts.7, counts.8, counts.9, counts.10, counts.11, counts.12, data.1, data.2, data.3, data.4, data.5, data.6, data.7, data.8, data.9, data.10, data.11, data.12
Running JoinLayers() ...
  Layers AFTER JoinLayers: 2
    data, counts
  JoinLayers time: 0.6s
  RNA@data dims: 19704 genes x 484 cells
  RNA@data class: dgCMatrix
  RNA@data nnzero: 245301
  RNA@counts dims: 19704 x 484
  RNA@counts nnzero: 0 (must be 0)
  nFeature_RNA range: 165 – 1872
  parent labels in subset: NK
Building group assignment for dry-run (control-denominator convention) ...
  Numerator (StrokeD02) cells (= ident.1): 73
  Denominator (ShamD02) cells (= ident.2): 62
Running FindMarkers (MAST) on dry-run subset ...
  FindMarkers returned 1158 genes
  Columns: p_val, avg_log2FC, pct.1, pct.2, p_val_adj
  Fold-change column: avg_log2FC
  FindMarkers time: 3.6s
  Top 5 genes with highest avg_log2FC (positive = numerator/StrokeD02 higher):
    Ccl5 log2FC=63.557 padj=1e+00
    Xcl1 log2FC=44.045 padj=1e+00
    B2m log2FC=28.789 padj=1e+00
    Gzma log2FC=25.675 padj=1e+00
    Pabpc1 log2FC=23.627 padj=1e+00
  Direction convention verification:
    ident.1 (numerator): StrokeD02 (73 cells)
    ident.2 (denominator): ShamD02 (62 cells)
    fc_direction_definition: avg_log2FC = log2(numerator_group / denominator_group)
    positive avg_log2FC = higher in StrokeD02 (numerator)
    negative avg_log2FC = higher in ShamD02 (denominator)
  Saved dry-run table: results/phase11b/dryrun/phase11b_dryrun_NK.csv
=== DRY-RUN PASSED ===
