# Decision Log: Phase 11b max.cells.per.ident Remediation

## Decision Record

**Decision**: Add `max.cells.per.ident = 2000` and `random.seed = 1` to all FindMarkers() calls in Phase 11b, then rerun all 51 approved DE comparisons.

**Date**: 2026-05-03

**Phase**: 11b remediation

**Person or agent**: opencode (automated audit-driven remediation)

**Evidence source**:

- `docs/phase11_de_method_review.md` line 65: Paper used `max.cells.per.ident=2000`
- `docs/phase02_source_paper_method_audit.md`: Source paper Methods section — MAST v1.05 via FindAllMarkers with `max.cells.per.ident=2000`
- Seurat FindMarkers documentation: `max.cells.per.ident` subsamples cells per identity class to improve speed and reduce dominance of large clusters

**Source paper support**:

- Source paper (`references/Source_paper.pdf`) Methods, scRNA-seq Differential Gene Expression section:
  > "DGE analysis was performed on cluster markers using the Seurat (v3.1.1) FindAllMarkers function using the following parameters: only.pos=T, min.pct=0.1, and logfc.threshold=log2(1.5). **Down-sampling was performed using max.cells.per.ident=2,000.** DGE was also performed for specific comparisons (for example, Sham vs. Stroke in young animals) using the FindMarkers function with the same parameters."

**Data support**:

- Current Phase 11b scripts (`phase11b_run_parent_de.R`, `phase11b_continue_blood.R`) do NOT include `max.cells.per.ident`
- Current method manifest (`docs/phase11b_method_manifest.tsv`) does NOT include `max.cells.per.ident`
- Current Phase 11b results were generated without subsampling — all cells per identity class used

**Official documentation support**:

- Seurat FindMarkers reference (https://satijalab.org/seurat/reference/findmarkers): `max.cells.per.ident` — "Down sample each identity class to a max number. Will subsample to max.cells.per.ident if the number of cells in the class is larger than this value."
- Seurat does not document a default for `max.cells.per.ident` — when not set, all cells are used (no subsampling)

**Bioskill or secondary guidance support**:

- `bio-single-cell-markers-annotation` skill: FindMarkers usage patterns include `max.cells.per.ident` for balanced marker detection
- OSCA multisample: biological replication and cell-level DE caveats documented

**Deviation category**: `paper-faithful`

Adding `max.cells.per.ident = 2000` is paper-faithful — it directly matches the source paper's stated parameter. The previous run (without this parameter) was an oversight in the original Phase 11b execution.

**Risk**:

- With `max.cells.per.ident=2000`, some identity classes with >2000 cells will be subsampled. For brain Mg (Microglia): ShamD02 ~10,200 cells, StrokeD02 ~8,000 cells, StrokeD14 ~6,500 cells — all exceed 2000 and will be subsampled.
- Subsampling introduces randomness; `random.seed = 1` ensures reproducibility.
- Results may differ from the previous run (without subsampling) because different cells participate in the test.
- The subsampling is exactly what the paper did, so results should be more paper-faithful.

**Final choice**:

1. Add `max.cells.per.ident = 2000, random.seed = 1` to all FindMarkers() calls in both scripts
2. Archive pre-remediation results at `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/`
3. Rerun all 51 approved_for_phase11b items
4. Generate comparison helper files for pre/post comparison
5. Update all documentation

**Inputs used**:

- `objects/phase05b/brain_merged_seurat.rds` (55,268 cells, 27,641 genes, 294.0 MB)
- `objects/phase05b/blood_merged_seurat.rds` (51,709 cells, 16,623 genes, 192.1 MB)
- `docs/phase11_de_execution_spec.tsv` (51 approved rows)

**Outputs affected**:

- `results/phase11b/de_tables/` — 51 DE CSV tables (overwritten)
- `results/phase11b/volcano_plots/` — 51 volcano PNGs (overwritten)
- `results/phase11b/dryrun/` — 1 dryrun CSV (overwritten)
- `results/phase11b/*.tsv` — nav files (regenerated)
- `docs/phase11b_method_manifest.tsv` — updated
- `docs/phase11b_de_execution_report.md` — updated
- `docs/phase11b_runtime_status.tsv` — updated
- `docs/phase11b_warning_limitations.tsv` — updated
- `logs/phase11b_execution_log.md` — updated
- `logs/phase11b_dryrun_log.md` — updated

**Validation method**:

- 18-point verification checklist (see remediation prompt §11)
- Pre/post comparison via helper TSV files
- DE CSV schema validation (22 columns)
- Direction convention verification (control-denominator)
- Tissue isolation verification

**Stop conditions considered**:

- Stop if FindMarkers fails on dry-run with new parameters
- Stop if >5 comparisons fail
- Stop if data/ or objects/ would be modified

**Limitations to report**:

- Subsampling randomness: `random.seed=1` ensures reproducibility but different seeds would produce slightly different results
- Results still exploratory cell-level DE, not confirmatory sample-level inference
- Matrix units still `preliminary_processed_noninteger_units_uncertain`
- `only.pos=FALSE` and `logfc.threshold=0` remain as documented exploratory deviations
- `latent.vars="nFeature_RNA"` remains as documented technical covariate deviation
