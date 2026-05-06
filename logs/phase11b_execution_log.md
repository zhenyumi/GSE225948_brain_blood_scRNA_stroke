# Phase 11b Execution Log (Remediation)

**Date**: 2026-05-03
**Status**: PASS
**Remediation**: max.cells.per.ident=2000, random.seed=1

## Summary

- Remediation reason: Add `max.cells.per.ident=2000` and `random.seed=1` to match source paper parameters
- Attempted: 51 rows
- Success: 51
- Failed: 0
- Skipped: 0

## Package Versions

- R: 4.5.1
- Seurat: 5.5.0
- SeuratObject: 5.3.0
- Matrix: 1.7.3
- MAST: 1.36.0
- ggplot2: 4.0.3

## Dry-run

- Object: NK, brain_ShamD02_vs_StrokeD02
- Status: PASS (see logs/phase11b_dryrun_log.md)
- NK young-male cells: 484
- Layers before JoinLayers: 24
- Layers after JoinLayers: 2
- FindMarkers time: 3.6s
- Genes returned: 1158

## Direction Convention

- Control-denominator convention: avg_log2FC = log2(numerator_group / denominator_group)
- positive avg_log2FC = higher in numerator (case/higher-timepoint)
- negative avg_log2FC = higher in denominator (control/baseline)
- FindMarkers ident.1 = numerator_group, ident.2 = denominator_group

## Parameters (with remediation)

- method: MAST via Seurat FindMarkers
- test.use: MAST
- assay: RNA
- slot: data
- latent.vars: nFeature_RNA
- densify: FALSE
- min.cells.group: 10
- logfc.threshold: 0 (exploratory deviation from paper's log2(1.5))
- min.pct: 0.1 (paper-faithful)
- only.pos: FALSE (exploratory deviation from paper's TRUE)
- **max.cells.per.ident: 2000 (paper-faithful, added in remediation)**
- **random.seed: 1 (for reproducibility of subsampling, added in remediation)**

## Execution Breakdown

### Brain batch (main script): 27/27 success
- Completed by: scripts/phase11b/phase11b_run_parent_de.R
- All 27 brain approved rows succeeded

### Blood batch (main script + continuation): 24/24 success
- First 4 rows completed by: scripts/phase11b/phase11b_run_parent_de.R (before timeout)
- Remaining 20 rows completed by: scripts/phase11b/phase11b_continue_blood.R
- All 24 blood approved rows succeeded

## Output Files

- DE tables: 51 CSVs in results/phase11b/de_tables/
- Volcano plots: 51 PNGs in results/phase11b/volcano_plots/
- Dryrun: 1 CSV in results/phase11b/dryrun/

## Pre/Post Comparison Summary

- Old results (without max.cells.per.ident): 9649 total significant genes
- New results (with max.cells.per.ident=2000): 7126 total significant genes
- Reduction: 2523 fewer significant genes (-26%)
- Largest change: brain Mg ShamD02 vs StrokeD02: 1353 → 840 (-513)

The reduction in significant genes is expected: subsampling to 2000 cells per identity class reduces the effective sample size, which increases variance estimates and reduces statistical power for detecting DE genes. This is the intended behavior matching the source paper's methodology.

## Limitations

- All results: exploratory cell-level DE, not confirmatory sample-level inference
- Processed matrix units: preliminary_processed_noninteger_units_uncertain
- counts layer: all-zero, not raw UMI
- nFeature_RNA: descriptive technical covariate, not proven raw-depth proxy
- Seurat p_val_adj: Bonferroni correction (conservative)
- Pseudoreplication caveat: MAST is cell-level, 4 vs 4 biological replicates
- Subsampling: max.cells.per.ident=2000 with random.seed=1; different seeds produce slightly different results

## Pre-Remediation Archive

- Path: results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/
- Contains: 51 DE CSVs, 51 volcano PNGs, 1 dryrun CSV, 2 scripts, 10 docs, 2 logs, 5 nav files
- Manifest: results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/archive_manifest.tsv

## Non-Executed Items

- 10 approved_with_warnings rows NOT executed
- 5 method_review_only rows NOT executed
- Sub.celltype DE deferred
- Mg1–Mg8 subcluster DE deferred
- Astrocyte/neuron DE not executed
- Pseudobulk/DESeq2/edgeR not run
- Aged/cross-tissue DE not run
