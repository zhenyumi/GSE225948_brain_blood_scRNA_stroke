# Phase 09: Paper-Faithful Reproduction Track Planning

**Phase**: 09 — Paper-Faithful Reproduction Track Planning
**Date**: 2026-05-02
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS

---

## No-Analysis Statement

Phase 09 performed paper-output classification and feasibility planning only. No expression matrices were read, no Seurat or Scanpy objects were created, no differential expression was tested, no pseudobulk analysis was run, no trajectory inference was attempted, no cell-cell communication was inferred, no pathway analysis was performed, no module scoring was executed, and no cell-type-specific analysis was run. This report does not claim that any paper output has been reproduced from current local data. All classifications are planning-only labels indicating feasibility status, not execution approval.

---

## 1. Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| `docs/phase02_source_paper_method_audit.md` | Full content: Comparisons Reported table (#1–17), all method sections, cell-type terminology tables, preprocessing pipeline, trajectory/CellChat/module-score/human-mouse comparison methods |
| `docs/phase03_matrix_format_validation.md` | Matrix format status: `preliminary_processed_noninteger_units_uncertain`; downstream blockages for raw-count-dependent methods |
| `docs/phase04_sample_design_validation.md` | Phase 04 comparison table (16 comparisons), design structure, replicate counts, batch/set structure, confounders |
| `docs/phase05_seurat_object_construction_strategy.md` | Object construction strategy; pilot validated for GSM7060827; no full 29-sample object |
| `docs/phase06_qc_audit.md` | QC field distributions; non-integer nCount_RNA |
| `docs/phase06a_qc_preprocessing_decision.md` | D1–D8 decisions; U1–U7 unresolved issues |
| `docs/phase07_annotation_audit.md` | 18 parent labels, 82 sub.celltypes; all 100 mapped to paper terms |
| `docs/phase08_focus_cell_type_feasibility.md` | Microglia `feasible_for_later_planning`; astrocytes `limitation_only`; neurons `unsupported` |
| `docs/phase08_focus_hint_status.tsv` | Status summary for all 3 focus hints |
| `docs/phase08_feasible_microglia_comparisons.tsv` | 9 comparison feasibility assessments for microglia |
| `logs/phase05a_pilot_execution.md` | Pilot on GSM7060827: 27,514 genes × 1,143 cells; matrix max 812.99 |
| `config/project.yml` | Current status flags; matrix_format_status; seurat_object_strategy_status |
| `docs/ANALYSIS_BOUNDARIES.md` | Current boundaries for planning-only work |
| `docs/METHOD_REFERENCE_POLICY.md` | Evidence hierarchy and deviation categories |
| `plan.md` | Phase 09 requirements and validation gate |

## Files Intentionally Not Inspected

- All files under `data/processed_geo/` and `data/raw_geo/` — no expression/count matrices read
- No Seurat objects loaded or created
- `references/Source_paper.pdf` — already fully extracted in Phase 02

---

## 2. Paper Output Extraction Method

Paper-reported outputs were extracted exhaustively from `docs/phase02_source_paper_method_audit.md`. The extraction used three Phase 02 sections as primary sources:

1. **Comparisons Reported by the Paper** (table #1–17): captured condition comparisons, cross-tissue comparisons, aged-vs-young comparisons, and unsupported comparisons.
2. **Bioinformatic Analysis Steps**: captured main clustering pipeline, subclustering pipeline, cluster pruning, aged-young combined analysis, trajectory inference, CellChat analysis, module score calculation, and human-mouse comparison.
3. **Cell Type Terminology tables**: captured cluster/subcluster definitions as context for annotation-dependent outputs.

Each paper output was classified as a standalone analysis module, not as a sub-step of a larger pipeline. Where a paper output (e.g., composition bar graphs) and a pipeline method (e.g., subclustering) both exist for the same data, they are separate rows. The seed list provided in the task instructions was used as a cross-check, not as the sole source.

Total: **34 paper-reported outputs** identified and classified.

---

## 3. Reproduction Classification Framework

Six mutually exclusive categories:

| Category | Definition | Allowed Action |
|----------|-----------|----------------|
| `reproducible_from_current_processed_data` | All data prerequisites are available from current processed metadata; no expression matrices or Seurat objects needed for the data layer | May be planned; data prerequisites are met; this does NOT mean the output has been generated |
| `reproducible_with_constraints` | Likely possible from current processed data but only after prerequisites such as full object construction, annotation/object validation, or additional planning gates | May be planned after prerequisites are resolved |
| `blocked_by_current_matrix_status` | Required method depends on raw counts or exact units not available in current processed matrices | Blocked unless raw counts are obtained |
| `requires_raw_counts_fastq_or_unavailable_intermediates` | Requires FASTQ reprocessing, raw counts, author intermediate objects, unavailable metadata, or unavailable external datasets | Blocked; requires obtaining missing inputs |
| `optional_later_phase_only` | Conceptually possible but gated to later phases such as trajectory, CCC, pathway analysis, or module scoring | Gated to specific later phase; not approved for execution |
| `unsupported` | Current project data/design do not support the output or the output is outside this dataset | No analysis; explicit warning |

---

## 4. Reproduction Scope Table Summary

Full table: `docs/phase09_reproduction_scope_table.tsv`

Total: **34 paper-reported outputs** classified.

| Category | Count |
|----------|-------|
| reproducible_from_current_processed_data | 3 |
| reproducible_with_constraints | 10 |
| blocked_by_current_matrix_status | 1 |
| requires_raw_counts_fastq_or_unavailable_intermediates | 11 |
| optional_later_phase_only | 7 |
| unsupported | 2 |
| **Total** | **34** |

---

## 5. Key Rationale Notes by Category

### 5.1. reproducible_from_current_processed_data (3 items)

- **P09-04 / P09-05**: Brain and blood cluster frequency bar graphs by condition (young male). Data prerequisites are available from metadata: all needed labels (Phase 07: 18 parents, 100% mapped), design fields (Phase 04: tissue, condition, time_point), and cell counts (Phase 07: per-sample label counts) are present in processed metadata CSV files. Exact figure reproduction may still require paper-specific plotting/normalization choices. This category means the data prerequisites are met; it does NOT mean the plots have been generated.
- **P09-10**: Author annotation summaries from processed metadata. All 100 labels validated as paper-matched in Phase 07. Per-sample label counts available from `phase07_label_counts_by_sample.tsv`. No expression matrices needed for summary tabulation.

### 5.2. reproducible_with_constraints (10 items)

- **P09-01 / P09-02 / P09-03**: UMAP visualizations (brain, blood, combined). Require full object construction (29-sample, Seurat v5 `v5_empty_counts` pattern), Harmony integration (4-set batch correction for young samples), and dimensional reduction (PCA + UMAP). None of these prerequisites exist yet; only GSM7060827 pilot object has been built.
- **P09-06 / P09-07**: Major cluster marker identification (FindAllMarkers MAST). Require full object with clustering (which itself requires object construction + dimensional reduction + FindClusters) and Phase 11 method review. MAST is compatible with processed non-integer expression values but method review and design validation are required prerequisites.
- **P09-08 / P09-09**: Subclustering pipeline reproduction. Requires full object construction + subsetting by parent label + re-running the modified clustering pipeline (2,000 variable features, 15 Harmony PCs, resolution 0.4). Note: processed metadata already contains author-assigned subcluster labels (P09-10), so subclustering reproduction is a method-reproduction step, not required for using existing labels.
- **P09-11**: Aged cell annotation via FindTransferAnchors + TransferData. Requires full young brain object (reference) and full aged brain object (query). Note: the annotation result already exists in metadata for all 6 aged brain samples; this is a method-reproduction step only.
- **P09-12**: Aged+young merged object with Harmony. Requires full young (12 brain GSMs) and aged (6 brain GSMs) Seurat objects with batch labels. Paper used downsampling (max 5,000 cells per treatment) for the merged object.
- **P09-13**: Aged vs young composition bar graphs. Data prerequisites available from metadata (Phase 07 labels + Phase 04 design). Classified as `reproducible_with_constraints` rather than `reproducible_from_current_processed_data` because: (1) paper's aged+young downsampling (max 5,000 cells/treatment for young) may affect the denominator used in the published figure; (2) Phase 04 comparison #12 design caveats apply — aged replicates are sparse (n=1–2 per condition/sex), sex is confounded with age (young = male only, aged = mixed sex), no time-matched aged Sham D14; (3) exact figure reproduction requires clarifying whether published bar graphs use the downsampled or full dataset.

### 5.3. blocked_by_current_matrix_status (1 item)

- **P09-15**: Aged vs young pseudobulk limma-voom. Raw count aggregation required for pseudobulk; current matrices are processed non-integer expression values with unresolved exact units. Pseudobulk aggregation from non-count values is methodologically unsupported. Paper reported limma-voom v3.50.0 on `aggregateAcrossCells` (scuttle v1.10.3) with mitochondria/ribo/Hb/sex/Gm gene exclusion. Unlock path: obtain raw counts from FASTQ reprocessing or author preprint data.

### 5.4. requires_raw_counts_fastq_or_unavailable_intermediates (11 items)

- **P09-22 through P09-27**: Module scores (ISG, DAM, DIM, Foamy macrophage, Stroke-associated macrophage, Monocyte). Primary blocker: gene lists from Supplementary Table 5 are not locally available. The cited references (refs 6, 19, 32, 96, 97) are published but gene list reconstruction has not been validated. Secondary note: even if gene lists are obtained, module scoring is later-phase gated (requires validated gene sets and Phase 11+ approval).
- **P09-28**: ISG aged vs young Wilcoxon rank-sum test. Depends on P09-22 (ISG module score); inherits gene list blocker from Supplementary Table 5 unavailability.
- **P09-29 through P09-32**: Human-mouse comparison pipeline (GSE122709 edgeR DE, pathfindR KEGG enrichment, ABIS deconvolution + composition-adjusted mouse MAST, cross-species KEGG term overlap). External dataset GSE122709 is not locally available. ABIS reference data and pathfindR input databases are not local. Entirely outside current GSE225948 local data scope.

### 5.5. optional_later_phase_only (7 items)

- **P09-14**: Aged vs young cell-level MAST FindMarkers. NOT blocked by matrix status (MAST operates on processed non-integer expression values). Classified as `optional_later_phase_only` because: (1) Phase 11 method review is prerequisite; (2) Phase 04 comparison #12 design caveats apply — sex confounded with age (young = male only, aged = mixed sex), sparse aged replicates (n=1–2 per condition/sex), no time-matched aged Sham D14; (3) Phase 04 note states "descriptive/planning only unless raw counts are obtained or method-supported alternative is formally approved"; (4) the comparison is not approved for formal sample-level inference.
- **P09-16 through P09-18**: Trajectory outputs (microglia Slingshot, monocyte→MdC Slingshot, neutrophil→granulocyte Slingshot). Phase 16 gated. Requires full brain+blood merged object and validated dimensional reduction.
- **P09-19 through P09-21**: CellChat outputs (BAM→EC Igf1-Igf1r, T cell→microglia/MdC Cxcr3-Cxcl10, NK/DC Il18/Xcl1). Phase 15 gated. Requires per-treatment brain Seurat objects, normalized expression, and custom mouse ligand-receptor database (RNAMagnet + CellChat combined).

### 5.6. unsupported (2 items)

- **P09-33**: Cx3cr1-Td lineage tracing — separate experimental cohort (n=9 young male mice), not among the 29 GSMs in GSE225948. Not applicable to current scRNA-seq dataset.
- **P09-34**: Flow cytometry validation — experimental modality, not scRNA-seq data. Not applicable to current dataset.

---

## 6. Blocked Outputs and Reasons

Full table: `docs/phase09_blocked_outputs.tsv`

This file covers **12 items** whose primary category is `blocked_by_current_matrix_status` (1 item: P09-15) or `requires_raw_counts_fastq_or_unavailable_intermediates` (11 items: P09-22 through P09-32). It explicitly excludes `optional_later_phase_only` items such as CellChat (P09-19–21) and trajectory (P09-16–18), which are tracked in `docs/phase09_later_phase_dependencies.tsv` instead.

| Primary Blocker | Affected Outputs | Count |
|----------------|------------------|-------|
| Raw count aggregation required; current matrices are processed non-integer expression values with unresolved exact units | P09-15 | 1 |
| Gene lists from Supplementary Table 5 not locally available | P09-22–P09-28 | 7 |
| External dataset (GSE122709) not locally available | P09-29–P09-32 | 4 |
| **Total** | | **12** |

---

## 7. Outputs Feasible Only After Later Gates

Full table: `docs/phase09_later_phase_dependencies.tsv`

This file covers **7 items** classified as `optional_later_phase_only`:

| Phase Gate | Affected Outputs | Count |
|-----------|------------------|-------|
| Phase 11 (method review) | P09-14 | 1 |
| Phase 16 (trajectory) | P09-16, P09-17, P09-18 | 3 |
| Phase 15 (CCC) | P09-19, P09-20, P09-21 | 3 |
| **Total** | | **7** |

---

## 8. Microglia-Specific Reproduction Scope

Planning note only. Microglia-related outputs in the scope table:

- **P09-08**: Brain subclustering pipeline reproduction includes microglia Mg1–Mg8. Classified as `reproducible_with_constraints` — requires full object construction + subclustering pipeline.
- **P09-16**: Microglia trajectory (Slingshot). Classified as `optional_later_phase_only` — Phase 16 gated.
- **P09-19**: CellChat BAM→EC Igf1-Igf1r. Classified as `optional_later_phase_only` — Phase 15 gated. (Not directly microglia-focused but part of brain CCC.)
- **P09-20**: CellChat T cell→microglia/MdC Cxcr3-Cxcl10. Classified as `optional_later_phase_only` — Phase 15 gated. This is the primary microglia-relevant CCC output.

No microglia analysis is approved for execution by Phase 09. Microglia feasibility status remains `feasible_for_later_planning` from Phase 08. Phase 09 does not upgrade this status or approve any microglia-focused method.

---

## 9. Astrocyte and Neuron Limitations

Carried from Phase 07/08 unchanged:

- **Astrocytes**: `limitation_only` — not detected in metadata labels, source-paper unsupported (FACS limitation). No astrocyte outputs appear in the scope table because no astrocyte-specific outputs were reported by the paper.
- **Neurons**: `unsupported` — not detected in metadata labels, source-paper unsupported. `Neu`/`Neu1`–`Neu6` labels are neutrophils, not neurons. No neuron outputs appear in the scope table.

No new analysis scope for either cell type was identified in Phase 09.

---

## 10. Resource Management Notes

| Item | Estimate |
|------|----------|
| Data read | Existing Phase 02–08 reports (markdown); small TSV files (~54 KB total from Phase 07/08) |
| Expression/count matrices | **Not read** |
| Seurat objects | **Not loaded or created** |
| RAM | < 10 MB (text files only) |
| Disk output | 1 markdown report + 3 TSV files (~50 KB total) |
| Temporary files | None created |
| Files under `data/` modified | **None** |

---

## 11. Limitation: Phase 02 Extraction Dependency

Phase 09 scope classification is derived entirely from `docs/phase02_source_paper_method_audit.md`. Phase 09 did **not** directly re-check `references/Source_paper.pdf` for relevant sections. Therefore:

- Phase 09 scope is constrained by Phase 02 extraction completeness.
- If Phase 02 is later updated, corrected, or expanded, Phase 09 must be re-reviewed and updated.
- Any paper-reported output missed by Phase 02 is also missed by Phase 09.
- The 34 outputs classified here represent Phase 02's extraction, not an independent paper audit.

This limitation does not affect the validity of individual classifications, which are based on Phase 02 evidence plus Phase 03–08 validation outputs. It affects only the completeness guarantee of the scope table.

---

## 12. Validation Gate Result

**PASS**

### Rationale

- All 34 paper-reported outputs from Phase 02 were identified and classified into 6 categories.
- Each output has a unique identifier, paper section reference, and classification.
- `reproducible_from_current_processed_data` items are explicitly noted as having data prerequisites available only; no output is claimed as reproduced.
- Raw-count-dependent pseudobulk (P09-15) is classified as `blocked_by_current_matrix_status`.
- Module scores and human-mouse comparison are classified as `requires_raw_counts_fastq_or_unavailable_intermediates`.
- CellChat and trajectory outputs remain `optional_later_phase_only`.
- Microglia scope is planning-only; astrocyte/neuron limitations are carried forward.
- No files under `data/` were modified; no matrices were read; no analysis was run.

### Stop Conditions

None triggered.

---

## 12. What Must Not Be Inferred

1. Do not infer that any paper output has been reproduced — this is a planning classification only.
2. Do not infer that `reproducible_from_current_processed_data` means the output was generated — it means data prerequisites are available from metadata; exact figure reproduction may still require paper-specific plotting/normalization choices.
3. Do not infer that `reproducible_with_constraints` outputs are approved for execution — they remain gated by prerequisites such as full object construction and Phase 11 method review.
4. Do not infer that aged-vs-young cell-level MAST (P09-14) is approved because it is not matrix-blocked — design caveats (sex confounding, sparse aged replicates) and Phase 11 method review are mandatory.
5. Do not infer that module score gene lists can be reconstructed from cited references without validation — gene lists from Supplementary Table 5 remain unavailable intermediates.
6. Do not infer that human-mouse comparison outputs are within scope — they require external datasets not present in this project.
7. Do not infer that microglia feasibility from Phase 08 translates to approved microglia analysis — Phase 09 is planning only and does not upgrade microglia status.
8. Do not infer that Phase 10 is unblocked for exploratory execution — Phase 10 is unblocked for exploratory analysis track planning/scoping only; exploratory execution remains gated by object construction, method review, and downstream approvals. Phase 10 does NOT authorize object construction, UMAP, DE, pseudobulk, trajectory, CCC, module scoring, or focused cell-type analysis.
9. Do not infer that the processed non-integer expression values have been validated as `ln(1+CP10K)` — Phase 05a found matrix max 812.99, which is inconsistent with that normalization; the exact units remain unresolved.
10. Do not infer that Neu/Neu1–Neu6 labels are neurons — they are neutrophils.
11. Do not infer that Cx3cr1-Td or flow cytometry outputs are applicable to the current GSE225948 scRNA-seq dataset — they are from separate cohorts/modalities.
12. Do not infer that the scope table exhaustiveness is guaranteed — it is derived from Phase 02; if Phase 02 is later updated, Phase 09 scope should be revisited.

---

## 13. Decision Log (Appendix)

### Decision: Exhaustive Paper Output Extraction

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Extract all paper-reported outputs from Phase 02 audit, not only seed list | Phase 02 paper audit: Comparisons Reported table, method sections, cell-type terminology | `paper-faithful` | 34 outputs extracted; seed list used as cross-check |
| Separate paper output from pipeline method | Phase 02: annotation summaries exist in metadata; FindTransferAnchors is a method reproduction step | `paper-faithful` | P09-10 (annotation summaries) and P09-11 (FindTransferAnchors) are separate rows |

### Decision: Composition Bar Graph Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify P09-04/P09-05 as reproducible_from_current_processed_data | Phase 07: all 100 labels validated; Phase 04: design fields available; per-sample label counts exist in metadata | `paper-faithful` | Data prerequisites available; note that exact figure reproduction may require paper-specific plotting/normalization choices |
| Classify P09-13 as reproducible_with_constraints | Phase 04 comparison #12: aged sparse replicates, age/sex confounding, paper downsampling uncertainty | `paper-faithful` / `data-constrained deviation` | Data available but design caveats and downsampling ambiguity require constraints |

### Decision: Aged-vs-Young Cell-Level MAST Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify P09-14 as optional_later_phase_only, not blocked_by_current_matrix_status | MAST is not raw-count-dependent; Phase 04 comparison #12 note allows "method-supported alternative" but not yet formally approved | `data-constrained deviation` | optional_later_phase_only with design caveats; Phase 11 method review required |

### Decision: Module Score Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify P09-22–P09-28 as requires_raw_counts_fastq_or_unavailable_intermediates | Supplementary Table 5 gene lists not locally available; also later-phase gated even if gene lists obtained | `data-constrained deviation` | Primary: unavailable intermediates; secondary: later-phase gated |

### Decision: Human-Mouse Comparison Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify P09-29–P09-32 as requires_raw_counts_fastq_or_unavailable_intermediates | GSE122709, ABIS, pathfindR inputs not local; entirely outside GSE225948 scope | `unsupported` for GSE225948-only scope | requires_raw_counts_fastq_or_unavailable_intermediates |

---

## 14. Output Files

| File | Content |
|------|---------|
| `docs/phase09_paper_faithful_reproduction_plan.md` | This report |
| `docs/phase09_reproduction_scope_table.tsv` | Full scope table: 34 rows × 15 columns |
| `docs/phase09_blocked_outputs.tsv` | Blocked + unavailable-intermediate items: 12 rows |
| `docs/phase09_later_phase_dependencies.tsv` | Later-phase-gated items: 7 rows |

---

## 15. Files Intentionally Not Touched

- All files under `data/` — not modified
- `objects/` — not modified
- `AGENTS.md`, `README.md` — not modified
- `docs/phase01_data_inventory_metadata_audit.md` through `docs/phase08_focus_cell_type_feasibility.md` — not modified
- `logs/` — not modified
- `scripts/` — not modified

---

## 16. Recommended Next Step

**Phase 10: Exploratory Data-Driven Analysis Track** — planning/scoping only. Classify exploratory analyses that are clearly labeled and separated from paper-faithful reproduction. Phase 10 is unblocked for **exploratory analysis track planning/scoping only**. Phase 10 does NOT authorize:

- Object construction (full 29-sample or per-sample Seurat objects)
- UMAP, PCA, or any dimensional reduction
- Differential expression (MAST, FindMarkers, DESeq2, edgeR)
- Pseudobulk analysis
- Trajectory inference (Slingshot or any other)
- Cell-cell communication (CellChat or any other)
- Module scoring
- Focused cell-type analysis (microglia, astrocytes, or any other)

All of the above remain gated by object construction, method review, and downstream phase approvals.
