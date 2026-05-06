# Phase 10: Exploratory Data-Driven Analysis Track

**Phase**: 10 — Exploratory Data-Driven Analysis Track
**Date**: 2026-05-02
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS

---

## No-Analysis Statement

Phase 10 performed exploratory-scope classification and feasibility planning only. No expression matrices were read, no Seurat or Scanpy objects were created, no differential expression was tested, no pseudobulk analysis was run, no trajectory inference was attempted, no cell-cell communication was inferred, no pathway analysis was performed, no module scoring was executed, no focused cell-type analysis was run, and no object construction was initiated. This report does not authorize any analysis for execution. All classifications are planning-only labels indicating feasibility status, deviation category, and downstream gate mapping.

---

## 1. Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| `docs/phase02_source_paper_method_audit.md` | Full content: comparisons reported, method sections, cell-type terminology, preprocessing pipeline |
| `docs/phase03_matrix_format_validation.md` | Matrix format status: `preliminary_processed_noninteger_units_uncertain`; downstream blockages for raw-count-dependent methods |
| `docs/phase04_sample_design_validation.md` | Phase 04 comparison table (16 comparisons), design structure, replicate counts, batch/set structure |
| `docs/phase05_seurat_object_construction_strategy.md` | Object construction strategy; pilot validated for GSM7060827; no full 29-sample object |
| `docs/phase06_qc_audit.md` | QC field distributions; non-integer nCount_RNA |
| `docs/phase06a_qc_preprocessing_decision.md` | D1–D8 decisions; U1–U7 unresolved issues |
| `docs/phase07_annotation_audit.md` | 18 parent labels, 82 sub.celltypes; all 100 mapped to paper terms |
| `docs/phase08_focus_cell_type_feasibility.md` | Microglia `feasible_for_later_planning`; astrocytes `limitation_only`; neurons `unsupported` |
| `docs/phase08_focus_hint_status.tsv` | Status summary for all 3 focus hints |
| `docs/phase09_paper_faithful_reproduction_plan.md` | 34 P-items classified; Phase 10 unblocked for planning/scoping only |
| `docs/phase09_reproduction_scope_table.tsv` | Full scope table: 34 rows |
| `docs/phase09_blocked_outputs.tsv` | 12 blocked/unavailable items |
| `docs/phase09_later_phase_dependencies.tsv` | 7 later-phase-gated items |
| `docs/METHOD_REFERENCE_POLICY.md` | Evidence hierarchy and deviation categories |
| `docs/ANALYSIS_BOUNDARIES.md` | Current boundaries for planning-only work |
| `docs/OFFICIAL_REFERENCES_TO_CHECK.md` | Official method references for downstream phases |
| `config/project.yml` | Current status flags |
| `logs/phase05a_pilot_execution.md` | Pilot on GSM7060827: 27,514 genes × 1,143 cells; matrix max 812.99 |

## Files Intentionally Not Inspected

- All `*_counts.csv.gz` expression matrices — **not read**
- All `*_metadata.csv.gz` per-cell metadata files — **not read during planning** (Phase 06/07 summary TSVs were sufficient)
- No Seurat objects loaded or created
- `references/Source_paper.pdf` — already fully extracted in Phase 02

---

## 2. Upstream Gate Summary

All upstream gates (Phase 03–09) pass. Key constraints carried forward:

| Gate | Phase | Key Constraint |
|------|-------|----------------|
| Matrix | 03 | Processed non-integer floats; raw-count methods blocked |
| Design | 04 | Young male brain/blood approved; aged descriptive_only; aged-vs-young = paper_reported_but_blocked_by_current_matrix |
| QC | 06/06a | nCount_RNA NOT raw UMI; nFeature_RNA integer but provisional; no filtering approved |
| Annotation | 07 | 18 parents + 82 sub.celltypes, 100% paper-mapped; microglia detected; astrocytes/neurons absent |
| Focus | 08 | Microglia: feasible_for_later_planning; astrocytes: limitation_only; neurons: unsupported |
| Paper-faithful | 09 | 34 P-items classified; Phase 10 unblocked for **planning/scoping only** |

---

## 3. Non-Authorized Activities

Phase 10 does **NOT** authorize any of the following:

| Activity | Blocker |
|----------|---------|
| Object construction (Seurat, SingleCellExperiment) | Gated to Phase 05/05b |
| Dimensionality reduction (PCA, UMAP, t-SNE) | Requires object construction |
| Clustering (FindClusters) | Requires object + dimensional reduction |
| Differential expression (MAST, FindMarkers, Wilcoxon, DESeq2, edgeR) | Gated to Phase 11 + design |
| Pseudobulk analysis | Blocked by matrix status |
| Cell-cell communication (CellChat, LIANA) | Gated to Phase 15 |
| Trajectory inference (Slingshot) | Gated to Phase 16 |
| Module scoring (AddModuleScore, AUCell) | Requires validated gene lists |
| Pathway enrichment (clusterProfiler, fgsea) | Requires valid DE statistics (Phase 13) |
| Focused cell-type analysis (microglia, any parent) | Gated to Phase 11 |
| Astrocyte/neuron analysis | Phase 08: limitation_only / unsupported |
| Aged-vs-young formal comparison | Phase 04 #12: blocked by matrix + design |
| Reading expression matrices (`*_counts.csv.gz`) | Not authorized |
| Modifying any project file | Plan mode only |

---

## 4. Exploratory Question Catalog

Status labels: `planning_only_candidate` | `descriptive_only_candidate` | `later_phase_only` | `blocked_by_matrix_status` | `blocked_by_design` | `blocked_by_annotation` | `blocked_by_unavailable_intermediates` | `unsupported`

### 4.1 Metadata-Only Planning/Descriptive Candidates

These require only Phase 06/07 metadata CSV outputs and Phase 04 design fields. No expression matrices or Seurat objects needed.

| E-ID | Question | Status | Deviation | Evidence | Stop Rule |
|------|----------|--------|-----------|----------|-----------|
| **E10-01** | Cell-type composition variation across GSM-level pooled biological replicate experiments within the same condition — quantify replicate-to-replicate variability in parent and subcluster proportions (young male brain Sham D02 x4 pooled GSMs, Stroke D02 x4 pooled GSMs, Stroke D14 x4 pooled GSMs) | `planning_only_candidate` | `exploratory deviation` | Phase 07: per-sample label counts validated. Phase 04: replicate structure documented. `docs/SAMPLE_UNIT_REFERENCE.md`: GSM-level pooled experiment is the biological replicate; not per-mouse data. OSCA multisample §2. Source paper: shows per-sample composition but does not formally quantify replicate variability. | Stop if composition tables misinterpreted as formal analysis, per-mouse data, or denominators not explicitly defined. |
| **E10-02** | QC metric distribution comparison (nCount_RNA, nFeature_RNA, percent.mt) by parent cell type and condition — identify cell types with systematically different QC profiles | `planning_only_candidate` | `data-constrained deviation` | Phase 06/06a: all 3 QC fields present in 29 metadata CSVs. nCount_RNA is non-integer descriptive; nFeature_RNA integer but provisional; percent.mt is paper-reported descriptive. sc-best-practices §QC. | Stop if nCount_RNA claimed as raw UMI count. Stop if QC distributions used for filtering without Phase 06b approval. |
| **E10-03** | Sample-level cell-type composition entropy/richness (Shannon entropy of subcluster proportions per parent; unique subcluster count per parent) across stroke conditions — descriptive diversity summary only | `planning_only_candidate` | `exploratory deviation` | Phase 07: 82 sub.celltypes across 29 samples. Phase 04: 3 approved comparisons. Source paper: does not analyze cell-type diversity. **Note**: ecological biodiversity methods (Hill numbers, iNEXT, coverage-based rarefaction) are NOT authoritative scRNA cell-type diversity references. Simple entropy/richness statistics are sufficient for descriptive scRNA composition inspection; no ecological diversity inference intended. | Stop if diversity metrics presented as formal statistical inference. Stop if ecological biodiversity concepts inappropriately applied to scRNA-seq cell-type counts. Stop if metric choice is post-hoc justified. |
| **E10-04** | Cross-tissue shared cell-type proportion comparison — for DC, Tc, NK, Bc parents: compare proportion within tissue-specific total, young male Stroke D02 only | `descriptive_only_candidate` | `exploratory deviation` | Phase 07: DC, Tc, NK, Bc validated as shared. Phase 04 #13: brain vs blood is descriptive_only. Source paper: shows UMAP overlay; no formal tissue DGE. | Stop if cross-tissue proportions presented as formal statistical inference. Stop if different tissue FACS denominators ignored. |
| **E10-05** | Aged brain cell-type composition descriptive summary — parent and subcluster cell counts per aged GSM without formal comparison to young or across aged conditions | `descriptive_only_candidate` | `data-constrained deviation` | Phase 07: label counts for all 6 aged brain GSMs. Phase 04 #7–11: all aged comparisons descriptive_only (n=1–2 per stratum, sex-confounded). Phase 06a U1–U7 unresolved. | Stop if aged descriptive summaries presented as formal comparison. Stop if aged-vs-young claims made without explicit descriptive only labeling. |
| **E10-09** | Descriptive correlation between nCount_RNA and nFeature_RNA by parent cell type — assess unusual count-to-feature relationships using metadata CSV fields from Phase 06/07 outputs | `planning_only_candidate` | `data-constrained deviation` | Phase 06: nCount_RNA and nFeature_RNA present in all 29 metadata CSVs. Phase 07: parent labels validated. No Seurat object needed — input data are per-cell metadata CSVs with QC fields and annotation columns. | Stop if non-linear relationship between nCount_RNA and original UMI count ignored. Stop if correlation patterns used for filtering without Phase 06b approval. |

### 4.2 Later-Phase-Gated Candidates

These require prerequisites (object construction, specific method approval, or downstream phase clearance) before they become actionable.

| E-ID | Question | Status | Deviation | Evidence | Gate | Stop Rule |
|------|----------|--------|-----------|----------|------|-----------|
| **E10-06** | PCA-based variance decomposition — quantify proportion of total expression variance explained by tissue, condition, batch/set, and interactions | `later_phase_only` | `exploratory deviation` | Phase 04: batch/set structure documented. Phase 03: PCA is matrix-compatible. OSCA §8. Source paper: uses Harmony without reporting pre-integration variance decomposition. | Phase 05b object → standalone exploratory QC step (pre-integration) | Stop if variance decomposition used to justify removal of biological variation. Stop if batch effect confused with condition effect. |
| **E10-07** | UMAP visualization of cells colored by QC metrics (nCount_RNA, nFeature_RNA, percent.mt) — identify whether potential low-quality cells form distinct clusters | `later_phase_only` | `exploratory deviation` | Phase 06: QC field distributions documented. OSCA §2.4. Source paper: does not show QC-metric UMAP. | Phase 05b object + dimensional reduction | Stop if QC-metric UMAP used as sole justification for cell filtering. Stop if poor quality claimed without Phase 06b threshold approval. |
| **E10-08** | Comparison of author-assigned subcluster labels (82 sub.celltypes) vs Seurat re-clustering at multiple resolutions (0.2, 0.4, 0.8, 1.2) — assess clustering stability and author label concordance without replacing author labels | `later_phase_only` | `accepted modernized deviation` | Phase 07: 82 sub.celltypes validated. Seurat docs support clustering with resolution parameters; multi-resolution concordance is an exploratory/modernized QC practice, not a paper-faithful requirement. Source paper: uses resolution 0.4; does not report multi-resolution comparison. | Phase 05b object → paper-faithful clustering pipeline (per Phase 09 P09-08/P09-09 reproducible_with_constraints) | Stop if author labels replaced or corrected based on re-clustering. Stop if re-clustering uses different preprocessing than paper pipeline (2,000 HVGs, 15 Harmony PCs). |
| **E10-10** | Expression pattern visualization of a literature-curated stroke-related gene panel — descriptive feature plots or violin plots for a pre-specified gene panel, not a formal module score | `later_phase_only` | `exploratory deviation` | **Gene panel placeholder only** — specific genes and authoritative literature sources must be pre-specified and approved. Status: `literature_gene_panel_placeholder/evidence_pending`. Source paper: does not show these individual gene patterns; exploratory. | Phase 05b object + literature gene panel pre-approval | Stop if gene panel not pre-specified with authoritative citations. Stop if feature plots misinterpreted as DE. Stop if gene panel confused with paper Supplementary Table 5 module scores (P09-22–P09-28). |
| **E10-11** | Cell-type proportion change detection using propeller — estimate whether any parent cell type shows proportion change across stroke conditions (young brain: Sham vs D02, D02 vs D14) without pseudobulk DE or cell-level expression testing | `later_phase_only` | `accepted modernized deviation` | Phase 07: label counts per sample available. Phase 04: 3 approved comparisons. **propeller** (speckle Bioconductor): arcsin-sqrt transformed proportions with limma-based moderated tests, accounts for replicate structure. Source paper: shows composition bar graphs; does not run formal compositional testing. | Phase 12 composition/abundance method review (primary gate). Phase 05b object is optional — metadata proportions path does not require object; if implementation chooses object-based input Phase 05b becomes prerequisite. | Stop if propeller results interpreted as cell-level DE or biological mechanism. Stop if sample-level replicate structure violated. Stop if composition analysis confused with tissue-level abundance analysis (FACS sorting). |
| **E10-12** | Exploratory MAST-based differential expression for all parent cell types across approved young brain comparisons (#1: Sham vs D02, #3: D02 vs D14) — hypothesis-generating only | `later_phase_only` | `exploratory deviation` | Phase 03: MAST compatible with processed non-integer data. Phase 04: 3 approved comparisons. Source paper: does NOT run all-parent DE; exploratory. | Phase 05b object → Phase 11 method review | Stop if exploratory DE presented as confirmatory or paper-faithful. Stop if Phase 11 has not approved MAST for processed data. Stop if cell-level tests used for sample-level inference without pseudoreplication treatment. |
| **E10-13** | Expression variance partitioning across experimental factors — use variancePartition or lme4 to decompose per-gene expression variance into tissue, condition, batch, and residual components | `later_phase_only` | `accepted modernized deviation` | variancePartition Bioconductor docs: linear mixed model variance decomposition of normalized expression. OSCA §8. Source paper: does not report variance partitioning. | Phase 05b object → standalone exploratory QC step (pre-integration variance assessment). Not gated through Phase 11 — variancePartition is a general linear mixed model tool, not a cell-type-specific DE method. Requires dedicated method review before execution even if not Phase 11-gated. | Stop if variance components interpreted as effect sizes without appropriate shrinkage. Stop if batch treated as fixed effect rather than random. |
| **E10-14** | Brain-blood cross-tissue shared cell-type expression profile correlation — for shared parents (DC, Tc, NK, Bc): correlate mean expression profiles between brain and blood | `later_phase_only` | `exploratory deviation` | Phase 07: DC, Tc, NK, Bc validated as shared. Phase 04 #13: brain-blood is descriptive_only. Source paper: does not run cross-tissue correlation. **Interpretation limit**: results are descriptive_only — must not be presented as formal brain-blood DGE or systemic correspondence. | Phase 05b object → Phase 14 brain-blood comparison feasibility assessment | Stop if cross-tissue correlation interpreted as formal tissue comparison. Stop if different FACS/pooling strategies ignored as confounders. Stop if descriptive_only interpretation limit exceeded. |
| **E10-15** | Broad ligand-receptor screening across all cell types — screen all LR pairs in the default CellChat mouse database (not just paper-reported pairs), young brain Stroke D02 only, exploratory screening only | `later_phase_only` | `exploratory deviation` | CellChat docs: default mouse database. Source paper: reports only 3 specific LR pairs (P09-19–P09-21). | Phase 05b object → Phase 15 CCC readiness assessment | Stop if full LR screening presented as paper-faithful. Stop if LR pairs claimed as validated without experimental support. |
| **E10-17** | Focused microglia subcluster DE (Mg1–Mg8 across conditions) | `later_phase_only` | `exploratory deviation` | Phase 08: microglia feasible_for_later_planning. Phase 11 gating: method review, cell count adequacy, design validation. Mg7 absent 5/18, Mg8 absent 4/18. Phase 06a U1-U7 unresolved. | Phase 05b object → Phase 11 method review + Phase 08 microglia feasibility gate | Stop if Phase 11 has not approved microglia-specific DE method. Stop if subcluster sparsity (Mg7 absent 5/18, Mg8 absent 4/18) ignored. |
| **E10-22** | Gene set enrichment (GO, KEGG, Reactome) from exploratory gene lists | `later_phase_only` | `exploratory deviation` | Phase 13 gating: requires valid DE statistics or ranked gene lists. Cannot proceed from exploratory marker lists without appropriate statistical framework. | Phase 11 (valid DE statistics) → Phase 13 | Stop if enrichment run without valid input statistics. |
| **E10-23** | Trajectory or pseudotime analysis for any cell population | `later_phase_only` | `exploratory deviation` | Phase 16 gating: readiness assessment, biological continuity justification, validated dimensional reduction. | Phase 05b object → Phase 16 trajectory readiness assessment | Stop if biological continuity not justified. Stop if cross-sectional data treated as longitudinal. |
| **E10-24** | Formal cell-cell communication analysis (CellChat, LIANA, NicheNet) beyond E10-15 screening | `later_phase_only` | `exploratory deviation` | Phase 15 gating: annotation validation, matrix suitability, method-specific approval. | Phase 05b object → Phase 15 CCC readiness assessment | Stop if Phase 15 has not approved CCC execution. |

### 4.3 Blocked or Unsupported

| E-ID | Question | Status | Deviation | Reason |
|------|----------|--------|-----------|--------|
| **E10-16** | Raw-count-dependent pseudobulk DE for any comparison | `blocked_by_matrix_status` | `data-constrained deviation` | Phase 03: processed matrices are non-integer floats; pseudobulk aggregation from non-count values is methodologically unsupported. Unlock path: obtain raw counts. |
| **E10-18** | Astrocyte analysis of any kind | `blocked_by_annotation` | `unsupported, do not run` | Phase 07: no astrocyte labels. Phase 08: limitation_only. FACS did not target. |
| **E10-19** | Neuron analysis of any kind | `unsupported` | `unsupported, do not run` | Phase 07: no neuron labels. Phase 08: unsupported. Neu = neutrophils. FACS did not target. |
| **E10-20** | Aged-vs-young formal comparison (exploratory or paper-faithful) | `blocked_by_design` | `data-constrained deviation` | Dual blocker. Matrix: Phase 04 #12 is `paper_reported_but_blocked_by_current_matrix`. Design: n=1–2 per condition/sex for aged; sex confounded with age; no time-matched aged Sham D14. |
| **E10-21** | Module scoring using paper's Supplementary Table 5 gene lists (ISG, DAM, DIM, Foamy macrophage, Stroke-associated macrophage, Monocyte) | `blocked_by_unavailable_intermediates` | `data-constrained deviation` | Primary: Supplementary Table 5 gene lists not locally available. Secondary: even if obtained, module scoring is later-phase gated pending gene set validation. |

---

## 5. Summary Table

| Status | Count | E-IDs |
|--------|-------|-------|
| `planning_only_candidate` | 4 | E10-01, E10-02, E10-03, E10-09 |
| `descriptive_only_candidate` | 2 | E10-04, E10-05 |
| `later_phase_only` | 13 | E10-06, E10-07, E10-08, E10-10, E10-11, E10-12, E10-13, E10-14, E10-15, E10-17, E10-22, E10-23, E10-24 |
| `blocked_by_matrix_status` | 1 | E10-16 |
| `blocked_by_design` | 1 | E10-20 |
| `blocked_by_annotation` | 1 | E10-18 |
| `blocked_by_unavailable_intermediates` | 1 | E10-21 |
| `unsupported` | 1 | E10-19 |
| **Total** | **24** | |

---

## 6. Deviation Category Summary

All 24 items have a deviation category per `METHOD_REFERENCE_POLICY.md`:

| Deviation Category | Count | E-IDs |
|--------------------|-------|-------|
| `exploratory deviation` | 13 | E10-01, E10-03, E10-04, E10-06, E10-07, E10-10, E10-12, E10-14, E10-15, E10-17, E10-22, E10-23, E10-24 |
| `data-constrained deviation` | 6 | E10-02, E10-05, E10-09, E10-16, E10-20, E10-21 |
| `accepted modernized deviation` | 3 | E10-08, E10-11, E10-13 |
| `unsupported, do not run` | 2 | E10-18, E10-19 |
| **Total** | **24** | |

---

## 7. Items That Should NOT Enter Phase 11–16

### 7.1 Never Proceed

No downstream phase can authorize these without new evidence and a formal decision-log entry:

| E-ID | Status | Irreversible Blocker |
|------|--------|---------------------|
| E10-18 | `blocked_by_annotation` | No astrocyte labels; FACS did not target |
| E10-19 | `unsupported` | No neuron labels; Neu = neutrophils; FACS did not target |

### 7.2 Blocked Until Input Obtained

Cannot enter any downstream phase unless the missing input is obtained:

| E-ID | Status | Missing Input |
|------|--------|---------------|
| E10-16 | `blocked_by_matrix_status` | Raw integer UMI counts (FASTQ reprocessing or author data) |
| E10-20 | `blocked_by_design` | Raw counts (matrix blocker) AND adequate aged replicate structure (design blocker — potentially unresolvable) |
| E10-21 | `blocked_by_unavailable_intermediates` | Supplementary Table 5 gene lists from paper/GEO |

### 7.3 Proceed Only to Named Gate

May advance to a specific downstream phase per the gate column; must not skip gates:

| E-ID | Allowed Next Gate | Explicitly Blocked From |
|------|-------------------|------------------------|
| E10-06 | Phase 05b object → standalone exploratory QC | Phase 11+ until variance decomposition complete |
| E10-07 | Phase 05b object → dimensional reduction | Phase 11+ (QC visualization, not biological question) |
| E10-08 | Phase 05b object → paper-faithful clustering pipeline (P09-08/P09-09) | Must not replace author labels |
| E10-10 | Phase 05b object + gene panel pre-approval | Phase 13 (no pathway enrichment without valid statistics) |
| E10-11 | Phase 12 composition/abundance method review | Phase 11 (not a cell-level DE question) |
| E10-12 | Phase 05b → Phase 11 method review | Must not be presented as confirmatory; Phase 13 blocked until exploratory labeling addressed |
| E10-13 | Phase 05b object → standalone exploratory QC (not Phase 11-gated) | Phase 12+ (variance decomposition, not composition) |
| E10-14 | Phase 05b → Phase 14 brain-blood feasibility | Must not be presented as formal tissue comparison |
| E10-15 | Phase 05b → Phase 15 CCC readiness | Phase 11–14 (not DE/composition/pathway) |
| E10-17 | Phase 05b → Phase 11 + Phase 08 microglia gate | Phase 13 (no pathway enrichment without exploratory labeling) |
| E10-22 | Phase 11 (valid DE) → Phase 13 | Must not proceed without Phase 11-approved input statistics |
| E10-23 | Phase 05b → Phase 16 trajectory readiness | Phase 11–15 |
| E10-24 | Phase 05b → Phase 15 CCC readiness | Phase 11–14 |

---

## 8. Focus Cell Type Scope

### Microglia

Microglia-related exploratory items:

- **E10-17**: Focused microglia subcluster DE (Mg1–Mg8). `later_phase_only`. Gate: Phase 05b + Phase 11 method review + Phase 08 microglia feasibility. Does not upgrade microglia status from Phase 08 `feasible_for_later_planning`. Does not approve any specific microglia analysis method.

Microglia subcluster sparsity (Mg7 absent 5/18, Mg8 absent 4/18) is carried as a limitation.

### Astrocytes

Phase 08 `limitation_only` status carried unchanged. No astrocyte exploratory items are scopeable. E10-18 is `blocked_by_annotation`.

### Neurons

Phase 08 `unsupported` status carried unchanged. No neuron exploratory items are scopeable. E10-19 is `unsupported`. `Neu`/`Neu1–Neu6` labels must always be documented as neutrophils.

---

## 9. Resource Management Note

### 9.1 Phase 10 Planning Itself (Current)

| Item | Estimate |
|------|----------|
| Data read | Existing Phase 02–09 reports (markdown); Phase 07 TSV tables (~54 KB); Phase 04 TSV (~3 KB); Phase 09 TSVs (~30 KB) |
| Expression/count matrices (`*_counts.csv.gz`) | **Not read** |
| Per-cell metadata (`*_metadata.csv.gz`) | **Not read during planning** (Phase 06/07 summary TSVs were sufficient) |
| Seurat objects | **Not loaded or created** |
| RAM | < 20 MB (text/TSV only) |
| Disk output | `docs/phase10_exploratory_analysis_plan.md` + `docs/phase10_exploratory_scope_table.tsv` (~30 KB total) |
| Temporary files | None |
| `data/` modification | **None** |

### 9.2 Future Metadata-Only Execution (If Separately Approved)

If a future phase explicitly authorizes metadata-only execution of `planning_only_candidate` or `descriptive_only_candidate` items (E10-01–E10-05, E10-09), the following data access would be needed:

| Item | Scope |
|------|-------|
| Per-cell metadata CSVs | 29 `data/processed_geo/*metadata.csv.gz` files (~3 MB total). Metadata fields read: `nCount_RNA`, `nFeature_RNA`, `percent.mt`, `parent`, `sub.celltype`, `tissue`, `treatment`, `age`, `sex`, `Replicate`. |
| Expression/count matrices | **Must NOT be read.** `*_counts.csv.gz` files remain off-limits unless a separate phase explicitly authorizes matrix access. |
| Seurat objects | Not required for metadata-only tabulation. |

### 9.3 General Constraints (All Tiers)

- No expression or count matrices may be read unless explicitly authorized by a later phase.
- No Seurat objects may be loaded or created unless Phase 05b approves.
- No `data/` files may be modified.
- Outputs must go to approved locations (`docs/`, `logs/`, `results/`, or `objects/`) with phase prefixes.

---

## 10. Validation Checklist

| # | Check | Result |
|---|-------|--------|
| 1 | 24 E-items with unique identifiers (E10-01–E10-24) | PASS |
| 2 | E10-06,07,08,10,11 classified as `later_phase_only` (require object construction) | PASS |
| 3 | E10-11 references speckle/propeller, not ASCA | PASS |
| 4 | E10-20: dual blocker recorded; references Phase 04 #12 `paper_reported_but_blocked_by_current_matrix` | PASS |
| 5 | E10-21: `blocked_by_unavailable_intermediates` (gene list), not `blocked_by_matrix_status` | PASS |
| 6 | E10-03: no ecological biodiversity references (iNEXT, Hill numbers) as authoritative scRNA references | PASS |
| 7 | E10-10: `literature_gene_panel_placeholder/evidence_pending` | PASS |
| 8 | E10-09: metadata-only, no Seurat object needed | PASS |
| 9 | E10-14: `later_phase_only`, gate includes Phase 14 | PASS |
| 10 | §5 count table clean (no draft residue) | PASS |
| 11 | All 24 items assigned deviation categories, counts sum to 24 | PASS |
| 12 | E10-08 evidence: conservative wording (exploratory/modernized QC practice) | PASS |
| 13 | E10-13 gate: standalone exploratory QC, not Phase 11; requires dedicated method review | PASS |
| 14 | E10-11 gate: Phase 12 primary; Phase 05b optional per implementation | PASS |
| 15 | §7 distinguishes never / blocked-until-input / proceed-to-named-gate | PASS |
| 16 | No item authorizes execution | PASS |
| 17 | Microglia not upgraded from Phase 08 `feasible_for_later_planning` | PASS |
| 18 | No conflict with Phase 09 paper-faithful scope | PASS |
| 19 | All `later_phase_only` items have explicit gate names | PASS |
| 20 | Deviation categories assigned per `METHOD_REFERENCE_POLICY.md` | PASS |

---

## 11. What Must Not Be Inferred

1. Do not infer that Phase 10 authorizes any analysis for execution — this is planning/scoping only.
2. Do not infer that `planning_only_candidate` items are approved for execution — they require a separate execution authorization.
3. Do not infer that `descriptive_only_candidate` items can become formal inference — they are descriptive at best.
4. Do not infer that `later_phase_only` items are closer to execution — they remain gated by prerequisites (object construction, method review).
5. Do not infer that `blocked_by_*` items will eventually be unblocked — some blockers (design, annotation) may never be resolvable for this dataset.
6. Do not infer that microglia exploratory scope (E10-17) upgrades microglia from Phase 08 `feasible_for_later_planning` — Phase 10 does not change focus-hint status.
7. Do not infer that astrocyte or neuron limitations have changed — they remain `limitation_only` and `unsupported` respectively.
8. Do not infer that `later_phase_only` items can skip their named gates — gate mapping is explicit and must be followed.
9. Do not infer that exploratory items can be presented as confirmatory or paper-faithful — all exploratory items carry `exploratory deviation` labeling.
10. Do not infer that processed non-integer expression values have been validated as any specific normalization — matrix units remain unresolved.
11. Do not infer that Neu/Neu1–Neu6 labels are neurons — they are neutrophils.
12. Do not infer that ecological biodiversity concepts (Hill numbers, iNEXT) are authoritative scRNA-seq diversity references — E10-03 uses simple entropy/richness only.

---

## 12. Limitations and Unresolved Questions

| # | Limitation |
|---|-----------|
| 1 | **Object construction prerequisite**: 12 of 24 items are `later_phase_only`, all depending on Phase 05b full object construction. E10-11 has an optional metadata-only path. |
| 2 | **nCount_RNA units unresolved**: Matrix max 812.99 inconsistent with ln(1+CP10K). Expression-dependent items carry caveat that magnitudes may not be linearly interpretable. |
| 3 | **Phase 02 extraction dependency**: Paper knowledge derives from Phase 02. Phase 02 updates require Phase 10 re-review. |
| 4 | **Exploratory vs confirmatory boundary**: Classification only; future phases may reframe items — a Phase 11+ governance concern. |
| 5 | **Microglia subcluster sparsity**: Mg7 absent 5/18 samples, Mg8 absent 4/18. |
| 6 | **Cross-tissue FACS confounding**: Brain (CD45hi/microglia/EC) vs blood (leukocytes) sorting strategies differ fundamentally. |
| 7 | **E10-10 gene panel**: No genes specified; formal literature review and pre-specification required before execution. |
| 8 | **Phase 06a unresolved issues (U1–U7)**: Carried forward as limitations per D8. These include nCount_RNA normalization method uncertainty, nFeature_RNA provenance, DecontX status, metacell pruning verification, matrix max 812.99, and CSV-to-object column name mapping. |

---

## 13. Decision Log (Appendix)

### Decision: Exhaustive Exploratory Item Extraction

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Extract all exploratory questions that go beyond paper-faithful reproduction | Phase 02 paper audit; Phase 03-09 validation outputs; OSCA/sc-best-practices guidance | `exploratory deviation` (primary) | 24 E-items extracted across 4 categories |
| Separate metadata-only from expression-dependent items | Phase 06/07: metadata CSVs contain QC fields and annotation labels sufficient for 6 items | `data-constrained deviation` / `exploratory deviation` | 6 metadata-only items (E10-01–E10-05, E10-09) |

### Decision: E10-09 Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify E10-09 as `planning_only_candidate` (metadata-only) | Phase 06: nCount_RNA and nFeature_RNA in metadata CSVs. Phase 07: parent labels in metadata CSVs. No Seurat object needed for per-cell QC field correlation from CSVs. | `data-constrained deviation` | planning_only_candidate; metadata CSV input path |

### Decision: E10-11 propeller Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify E10-11 as `later_phase_only` with Phase 12 primary gate | speckle/propeller docs: arcsin-sqrt transformed proportions with limma-based moderated tests. Phase 04: approved comparisons. Phase 07: per-sample label counts available. Metadata proportions path possible without Seurat object. | `accepted modernized deviation` | later_phase_only; Phase 12 primary gate; Phase 05b optional |

### Decision: E10-20 Dual Blocker Documentation

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Record both matrix and design blockers for E10-20 | Phase 03: matrix blocks raw-count methods. Phase 04 #12: `paper_reported_but_blocked_by_current_matrix`. Design: n=1–2 per stratum, sex confounded with age. | `data-constrained deviation` | blocked_by_design; dual blocker documented |

### Decision: E10-21 Primary Blocker

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Primary blocker is gene list unavailability, not matrix status | Phase 09: P09-22–P09-28 blocked by Supplementary Table 5 unavailability. Even if gene lists obtained, module scoring is later-phase gated. | `data-constrained deviation` | blocked_by_unavailable_intermediates |

---

## 14. Output Files

| File | Content |
|------|---------|
| `docs/phase10_exploratory_analysis_plan.md` | This report |
| `docs/phase10_exploratory_scope_table.tsv` | Full scope table: 24 rows × 14 columns |

---

## 15. Files Intentionally Not Touched

- All files under `data/` — not modified
- All files under `objects/` — not modified
- All files under `logs/` — not modified
- All files under `scripts/` — not modified
- `AGENTS.md`, `README.md` — not modified
- `docs/phase01_data_inventory_metadata_audit.md` through `docs/phase09_paper_faithful_reproduction_plan.md` — not modified
- `config/project.yml` — not modified by Phase 10 report itself (updated separately)

---

## 16. Recommended Next Action

**Gate proposal only, not execution approval:**

1. **Phase 05b planning priority**: Object construction is the prerequisite for most expression-dependent items. Plan Phase 05b as the next major gate.

2. **Phase 11 parallel planning**: Phase 11 (cell-type-specific method review) may proceed in parallel with Phase 05b planning, but must not authorize DE execution until objects exist.

3. **Phase 12 gate confirmation**: E10-11 (propeller) is gated to Phase 12 composition/abundance method review. Confirm Phase 12 scope includes compositional testing methods.

4. **Gate enforcement**: Before Phase 11 begins, verify no Phase 10 item has been prematurely escalated beyond its named gate.
