# Phase 11b: Approved Cell-Type-Specific DE Execution Report

**Phase**: 11b — Approved Cell-Type-Specific DE Execution and Volcano/Table Outputs
**Date**: 2026-05-02 (original); 2026-05-03 (remediation rerun with max.cells.per.ident=2000)
**Status**: **PASS**

**Remediation**: Added `max.cells.per.ident=2000` and `random.seed=1` to match source paper parameters. Pre-remediation results archived at `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/`. Decision log at `docs/decision_log_phase11b_maxcells2000_remediation.md`.

---

## 0. No-Analysis Statement (Phase 11)

Phase 11 was method review/specification only — no DE was executed in Phase 11. Phase 11b executes the 51 approved items.

---

## 1. Inputs Inspected

| Input | What Was Used |
|-------|---------------|
| `docs/phase11_de_execution_spec.tsv` | 61 rows total; 51 `approved_for_phase11b`, 10 `approved_with_warnings`, 5 `method_review_only` |
| `docs/phase11_comparison_adequacy.tsv` | 66 comparisons; adequacy tiers used for runtime cross-check |
| `docs/phase11_phase11b_readiness_checklist.tsv` | 15 requirements; 5 verified, 10 pending_phase11b |
| `docs/phase11_de_method_review.md` | Method: MAST via Seurat FindMarkers; parameters specified |
| `docs/phase11_blocked_de_items.tsv` | 14 blocked items |
| `objects/phase05b/brain_merged_seurat.rds` | 55,268 cells, 27,641 genes, 294.0 MB |
| `objects/phase05b/blood_merged_seurat.rds` | 51,709 cells, 16,623 genes, 192.1 MB |
| `docs/phase07_parent_label_counts.tsv` | 18 parent labels; tissue distribution |

### Files Intentionally Not Read

- All `*_counts.csv.gz` expression matrices — **not read**
- `objects/phase05b/GSM70608XX_seurat.rds` — per-sample objects not used
- `data/` — not modified
- `objects/phase05b/` — not modified

---

## 2. Execution Summary

| Metric | Value |
|--------|-------|
| DE rows attempted | 51 |
| Succeeded | **51** |
| Failed | 0 |
| Skipped | 0 |
| Total genes tested (across all comparisons) | 75,163 |
| Median genes per comparison | ~1,287 |
| Range genes per comparison | 740 (blood Bc) to 3,073 (blood pre) |
| Total significant genes (padj < 0.05) | 7,126 |

---

## 3. Dry-run Status

| Check | Result |
|-------|--------|
| Object | NK, brain_ShamD02_vs_StrokeD02 |
| Young-male filter | 43,269 / 55,268 cells retained |
| NK young-male cells | 484 |
| Layers before JoinLayers | 24 (12 counts.X + 12 data.X) |
| Layers after JoinLayers | 2 (data, counts) |
| RNA@data dims | 19,704 genes × 484 cells |
| RNA@data class | dgCMatrix |
| RNA@counts nnzero | 0 (all-zero, confirmed) |
| nFeature_RNA range | 165–1,872 |
| FindMarkers output | 1,158 genes |
| Columns verified | p_val, avg_log2FC, pct.1, pct.2, p_val_adj |
| Status | **PASS** |

Dry-run log: `logs/phase11b_dryrun_log.md`

---

## 4. Executed Rows

### 4.1. Brain (27 rows)

All 9 parent labels (BAM, Bc, DC, EC, Gran, MdC, Mg, NK, Tc) × 3 comparisons = 27 rows.

| Comparison | Labels | Total Cells Range | Genes Range |
|-----------|--------|-------------------|-------------|
| brain_ShamD02_vs_StrokeD02 | 9 | 135 (NK) to 13,567 (Mg) | 893–2,632 |
| brain_ShamD02_vs_StrokeD14 | 9 | 203 (NK) to 16,044 (Mg) | 814–2,062 |
| brain_StrokeD02_vs_StrokeD14 | 9 | 214 (NK) to 7,868 (MdC) | 843–2,694 |

### 4.2. Blood (24 rows)

All 8 parent labels (Bc, DC, Eos.Bas, Mo, Neu, NK, Tc, pre) × 3 comparisons = 24 rows.

| Comparison | Labels | Total Cells Range | Genes Range |
|-----------|--------|-------------------|-------------|
| blood_ShamD02_vs_StrokeD02 | 8 | 154 (pre) to 14,264 (Neu) | 740–2,954 |
| blood_ShamD02_vs_StrokeD14 | 8 | 119 (pre) to 8,373 (Neu) | 789–3,073 |
| blood_StrokeD02_vs_StrokeD14 | 8 | 213 (pre) to 11,735 (Neu) | 777–3,041 |

### 4.3. Confirmed NOT Executed

| Category | Count | Status |
|----------|-------|--------|
| `approved_with_warnings` rows | 10 | **NOT executed** |
| `method_review_only` rows | 5 | **NOT executed** |
| Sub.celltype DE | 0 | Deferred |
| Mg1–Mg8 subcluster DE | 0 | Deferred |
| Astrocyte DE | 0 | Blocked by annotation |
| Neuron DE | 0 | Unsupported |
| Pseudobulk/DESeq2/edgeR | 0 | Blocked by matrix status |
| Aged comparisons | 0 | Blocked by design |
| Cross-tissue formal DE | 0 | Blocked by design |

---

## 5. Package Versions

| Package | Version |
|---------|---------|
| R | 4.5.1 (2025-06-13) |
| Seurat | 5.5.0 |
| SeuratObject | 5.3.0 |
| Matrix | 1.7.3 |
| MAST | 1.36.0 |
| ggplot2 | 4.0.3 |

---

## 6. Output Files

| File | Count | Location |
|------|-------|----------|
| DE tables (CSV) | 51 | `results/phase11b/de_tables/` |
| Volcano plots (PNG) | 51 | `results/phase11b/volcano_plots/` |
| Dry-run table (CSV) | 1 | `results/phase11b/dryrun/phase11b_dryrun_NK.csv` |
| Dry-run log (MD) | 1 | `logs/phase11b_dryrun_log.md` |
| Execution log (MD) | 1 | `logs/phase11b_execution_log.md` |
| Execution report (MD) | 1 | `docs/phase11b_de_execution_report.md` |
| Method manifest (TSV) | 1 | `docs/phase11b_method_manifest.tsv` |
| Runtime status (TSV) | 1 | `docs/phase11b_runtime_status.tsv` |
| Warning/limitations (TSV) | 1 | `docs/phase11b_warning_limitations.tsv` |
| Main R script | 1 | `scripts/phase11b/phase11b_run_parent_de.R` |
| Continuation R script | 1 | `scripts/phase11b/phase11b_continue_blood.R` |

---

## 7. Resource Usage

| Resource | Value |
|----------|-------|
| Brain object load | 55,268 cells, 294.0 MB RDS |
| Blood object load | 51,709 cells, 192.1 MB RDS |
| Brain batch runtime | ~8 minutes |
| Blood batch runtime | ~8 minutes (two runs) |
| Dry-run runtime | ~5 seconds |
| Memory peak (brain) | ~2.5 GB (Mg 13K cells) |
| Memory peak (blood) | ~1.4 GB (Neu 14K cells) |
| Disk: DE tables | ~15 MB total |
| Disk: volcano plots | ~25 MB total |

---

## 8. Residual Limitations

| # | Limitation | Impact |
|---|-----------|--------|
| 1 | Matrix units: `preliminary_processed_noninteger_units_uncertain` | MAST operates on processed non-integer values; log2FC biological interpretation depends on actual normalization |
| 2 | `counts` layer all-zero (v5_empty_counts pattern) | Not raw UMI; never interpret as raw count |
| 3 | MAST cell-level DE | Exploratory, not confirmatory sample-level inference |
| 4 | `nFeature_RNA` as latent variable | Descriptive technical covariate, not proven raw-depth proxy |
| 5 | Seurat `p_val_adj` | Bonferroni correction (conservative); may miss subtle effects |
| 6 | Pseudoreplication caveat | MAST treats cells as independent; 4 vs 4 means GSM-level pooled biological replicate experiments, not individual mice |
| 7 | Warning-tier rows (10) not executed | Requires separate authorization |
| 8 | Sub.celltype/Mg subcluster DE deferred | Sparsity review not yet performed |
| 9 | Some genes show `-Inf` log2FC | Zero expression in one group; mathematically valid, biologically extreme |
| 10 | Aged comparisons blocked | n=1–2 per group, sex-confounded |
| 11 | Cross-tissue formal DE blocked | Different FACS/pooling/dissociation confounders |
| 12 | `only.pos=FALSE` (paper used `TRUE`) | Exploratory deviation; captures both directions |
| 13 | `logfc.threshold=0` (paper used `log2(1.5)`) | Exploratory deviation; no pre-filtering |

---

## 9. Provenance Note

Phase 11b DE was executed in two runs:

1. **Main script** (`phase11b_run_parent_de.R`): Completed dry-run (PASS) and 32/51 rows (all 27 brain + 5 blood). Timed out after 15 minutes during Neu (blood_ShamD02_vs_StrokeD02, 14,264 cells). This timeout is a session-level interruption, not a DE failure.
2. **Continuation script** (`phase11b_continue_blood.R`): Completed remaining 19 blood rows. Checked which DE tables already existed and processed only missing rows.

**Elapsed time logging**: The main script logged `elapsed_seconds` for all 32 rows it completed. The continuation script did not capture `elapsed_seconds` to the runtime_status TSV (logging limitation). 32/51 rows have exact `elapsed_seconds`; 19/51 rows succeeded but exact elapsed is unavailable. This is a runtime logging limitation, not a DE failure.

Final outputs: **51/51 DE tables** and **51/51 volcano plots** produced. All DE results are identical in structure and quality regardless of which script produced them.

---

## 10. Governance

### Files Modified
- `logs/phase11b_execution_log.md` — created
- `docs/phase11b_de_execution_report.md` — created (this report)
- `docs/phase11b_method_manifest.tsv` — created
- `docs/phase11b_runtime_status.tsv` — created
- `docs/phase11b_warning_limitations.tsv` — created
- `results/phase11b/de_tables/*.csv` — 51 files created
- `results/phase11b/volcano_plots/*.png` — 51 files created
- `results/phase11b/dryrun/phase11b_dryrun_NK.csv` — created
- `logs/phase11b_dryrun_log.md` — created
- `scripts/phase11b/phase11b_run_parent_de.R` — created
- `scripts/phase11b/phase11b_continue_blood.R` — created

### Files Intentionally Not Modified
- `data/` — not modified
- `objects/phase05b/` — not modified

### Governance Updates Completed
- `config/project.yml` — `phase11b_status: PASS` added
- `plan.md` — Phase 11b status block added; duplicate Phase 11b section removed

### Analysis Mode
`analysis_mode` remains `planning_only` in `config/project.yml`. Phase 11b is the first execution phase but does not change the project-wide mode.

---

## 11. Final Status

**PASS** — all 51 approved_for_phase11b rows executed successfully; 0 failed; 0 skipped; dry-run passed; no warning-tier rows executed; no data/ or objects/ files modified. PASS refers to 51/51 DE execution success. Provenance/runtime logging limitations (19/51 elapsed_seconds unavailable; two-script execution) are documented here and in `docs/phase11b_warning_limitations.tsv`, but do not affect DE result validity.
