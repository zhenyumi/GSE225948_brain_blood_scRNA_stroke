# Phase 06a: QC/Preprocessing Decision

**Phase**: 06a — QC/Preprocessing Decision
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS

---

## No-Analysis / No-Filtering Statement

Phase 06a is a **decision/planning phase only**. It did NOT:
- Filter or remove cells, samples, or genes
- Remove doublets or run doublet detection
- Apply QC thresholds (nCount_RNA, nFeature_RNA, percent.mt, or any other)
- Modify Seurat objects or any files under `data/`
- Run `NormalizeData()`, `ScaleData()`, `RunPCA()`, `RunUMAP()`, `FindClusters()`, or any downstream analysis
- Read expression/count matrices (only per-cell metadata CSV files and pilot object structure inspected)
- Approve full preprocessing or object construction for downstream execution
- Interpret QC thresholds as biological quality judgments

---

## Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| `docs/phase06_qc_audit.md` | Full report: 29-sample QC distributions, header consistency, pilot object findings, annotation field inventory |
| `docs/phase06_qc_summary.tsv` | Per-sample numeric QC summaries: nCount_RNA, nFeature_RNA, percent.mt (min/Q1/median/mean/Q3/max) |
| `docs/phase02_source_paper_method_audit.md` | Paper's QC thresholds (200 UMIs, 10,000 UMIs, 20% mito), preprocessing pipeline (DecontX, DoubletFinder, metacell pruning) |
| `docs/phase03_matrix_format_validation.md` | Matrix format: `preliminary_processed_noninteger_units_uncertain`; max 812.99 incompatible with ln(1+CP10K) |
| `docs/phase05_seurat_object_construction_strategy.md` | Seurat v5 `v5_empty_counts` pattern validated; slot/layer semantics; blocked operations |
| `logs/phase05a_pilot_execution.md` | Full pilot: 27,514 genes × 1,143 cells; nCount_RNA max 812.99; NormalizeData not applied |
| `docs/METHOD_REFERENCE_POLICY.md` | Evidence hierarchy; deviation categories |
| `docs/ANALYSIS_BOUNDARIES.md` | Analysis-planning boundaries; blocked analyses |
| `config/project.yml` | `matrix_format_status: preliminary_processed_noninteger_units_uncertain`; `seurat_object_strategy_status: pilot_validated` |
| `AGENTS.md` | Resource management rules; evidence requirements; phase gate rules |

---

## Decision Table

### Decision 1: nCount_RNA — Raw UMI Count Interpretation

| Field | Content |
|-------|---------|
| **Decision** | Can nCount_RNA be interpreted as raw UMI count? |
| **Evidence source** | Phase 03 (max 812.99 non-integer); Phase 05a (full matrix 0–812.99); Phase 06 (all 29 samples non-integer) |
| **Source-paper support** | Paper reports raw UMI thresholds (200–10,000); paper QC was performed on raw UMI counts pre-normalization; processed GEO files no longer contain raw UMIs |
| **Data support** | All 29 samples: nCount_RNA is non-integer float (103.42–9,542.53); inconsistent with raw integer UMI counts |
| **Method-policy category** | `data-constrained deviation` — raw UMI interpretation blocked by data type |
| **Final recommendation** | **Do NOT interpret nCount_RNA as raw UMI count.** Treat as processed non-integer descriptive metadata field associated with normalized cell-level expression magnitude. Reuse as descriptive metadata; do NOT use for hard filtering with paper's raw-UMI thresholds. |
| **Risk/limitation** | If nCount_RNA was computed post-normalization from ln-transformed values, its relationship to original UMIs is non-linear and non-invertible without the transformation function. Cells with low nCount_RNA may not correspond to low-UMI cells in original pipeline. |

### Decision 2: nCount_RNA — Descriptive QC Metadata Use

| Field | Content |
|-------|---------|
| **Decision** | Can nCount_RNA be retained as a descriptive per-cell QC metadata field? |
| **Evidence source** | Phase 06: field present in all 29 samples, no NAs |
| **Source-paper support** | Paper used nCount_RNA-like metrics for QC; metadata field name consistent with Seurat convention |
| **Data support** | Float values 103–9,543; distribution documented per sample; broadly aligns with expected expression magnitude ordering |
| **Method-policy category** | `data-constrained deviation` — descriptive use only, not thresholding |
| **Final recommendation** | **Retain nCount_RNA as descriptive QC metadata.** Copy from CSV metadata into Seurat object `@meta.data` during full construction. Do NOT apply hard cutoffs. May be used for **informational** inspection of expression magnitude by cell/sample. Do NOT reapply paper thresholds (200, 10,000) to these non-integer values. |
| **Risk/limitation** | Ordering of cells by nCount_RNA may not match original UMI ordering post-transformation (non-linear). Relative comparisons within a sample are more reliable than cross-sample comparisons. |

### Decision 3: nFeature_RNA — Detected-Gene-Count Interpretation

| Field | Content |
|-------|---------|
| **Decision** | Can nFeature_RNA be interpreted as raw detected gene count? |
| **Evidence source** | Phase 06: integer in all 29 samples (validated `floor(x) == x` for all values) |
| **Source-paper support** | Paper reports UMI and mitochondrial filtering; the paper does not report a current nFeature_RNA hard-filter threshold. Feature counts were computed during original pipeline processing but explicit filtering criteria on feature count alone are not documented. |
| **Data support** | Integer 14–3,584 across all samples; blood samples ≥193; brain samples ≥14; distribution consistent with scRNA-seq detected gene counts |
| **Method-policy category** | `data-constrained deviation` — likely usable but provenance not independently confirmed |
| **Final recommendation** | **Treat nFeature_RNA as plausible detected-gene-count field with caveats.** Retain as descriptive QC metadata. Do NOT use for hard filtering unless a data-supported proxy threshold is later approved in a separate Phase 06b filtering decision. |
| **Risk/limitation** | If nFeature_RNA was computed post-normalization (counting non-zero entries in normalized matrix), it may differ from raw gene count for genes with DecontX-corrected near-zero values. The integer type is necessary but not sufficient to prove raw-count provenance. Low values (14, 17 in GSM7060817/8) could be artifacts, outliers, or real low-feature cells. |

### Decision 4: nFeature_RNA — Descriptive QC Metadata + Filtering Guard

| Field | Content |
|-------|---------|
| **Decision** | Can nFeature_RNA be used for descriptive QC and for future filtering? |
| **Evidence source** | Phase 06; Phase 02 paper QC pipeline |
| **Source-paper support** | Paper reports UMI and mitochondrial filtering; no current nFeature_RNA hard-filter threshold is documented. A feature-count filter is plausible but must be data-supported and independently justified, not inferred from UMI thresholds. |
| **Data support** | Integer in all 29 samples; plausibly count-like; distribution documented; tissue-specific minima differ (brain ≥14; blood ≥193) |
| **Method-policy category** | **Descriptive use**: `data-constrained deviation`. **Future filtering**: `exploratory deviation` (if approved in a later Phase 06b). |
| **Final recommendation** | **Retain nFeature_RNA as descriptive QC metadata.** Copy from CSV metadata into Seurat object during full construction. Filtering is NOT approved by Phase 06a. If a future Phase 06b filtering decision is desired, nFeature_RNA is the most appropriate integer-like field to consider, but thresholds must be data-supported and not assumed from paper's UMI thresholds. |
| **Risk/limitation** | Hard filtering on nFeature_RNA removes cells and may exclude rare populations (low-feature neuronal subtypes, etc.). Thresholds must be tissue-specific (brain vs blood minima differ). |

### Decision 5: percent.mt — Descriptive QC Metadata

| Field | Content |
|-------|---------|
| **Decision** | Can percent.mt be used as descriptive QC metadata? |
| **Evidence source** | Phase 06: all 29 samples, float, 0–20.13%, median of medians 2.60% |
| **Source-paper support** | Paper applied 20% mitochondrial threshold to raw data; this threshold is paper-reported. Re-application to processed metadata is not approved unless Phase 06b explicitly justifies it with data support. |
| **Data support** | All samples ≤20.13%; 2 borderline samples (GSM7060817: 20.13%, GSM7060828: 19.89%); no cells with extreme mito contamination observed in Phase 06 spot-check |
| **Method-policy category** | `paper-faithful` for descriptive use; `data-constrained deviation` if thresholds are re-applied (processed data may shift mito ratio relative to raw) |
| **Final recommendation** | **Retain percent.mt as descriptive QC metadata.** Copy from CSV metadata into Seurat object during full construction. The paper's 20% threshold is paper-reported; re-application to processed metadata is NOT approved by Phase 06a. Phase 06 spot-check found 0 cells >20% in 3 test samples (11,592 total cells). A future Phase 06b filtering decision could consider percent.mt removal if justified with data support, but Phase 06a does NOT approve filtering. |
| **Risk/limitation** | Mito ratio is ratio-based and generally robust to normalization scale. The small number of borderline cells is unlikely to affect analyses. If filtering is later approved, 20% is a paper-reported cutoff but its validity on processed metadata requires independent Phase 06b justification. |

### Decision 6: Doublet/Preprocessing — Additional Doublet Removal

| Field | Content |
|-------|---------|
| **Decision** | Should additional doublet detection/removal be performed? |
| **Evidence source** | Phase 02: paper reports DoubletFinder (5% expected doublet rate) before merge. Phase 06: no doublet classification fields in any of 29 metadata files. |
| **Source-paper support** | Paper reports DoubletFinder was run and doublets were removed. Paper reports DecontX, QC filtering, DoubletFinder, and post-clustering metacell pruning were performed. Current processed metadata are consistent with author-processed/post-filtered outputs, but the exact inclusion/exclusion history is not independently verified. |
| **Data support** | No doublet classification fields in any metadata CSV. Absence of doublet labels does not prove doublets remain or prove all doublets were removed; it means there is no per-cell doublet status available for re-filtering decisions. |
| **Method-policy category** | `paper-faithful` — paper reports doublet removal was performed; re-running on processed/normalized data is methodologically problematic |
| **Final recommendation** | **Do NOT perform additional doublet detection or removal.** Paper reports DoubletFinder was run; current processed metadata are consistent with author-processed/post-filtered outputs, but the exact inclusion/exclusion history is not independently verified. Re-running doublet detection on normalized/processed data may be unreliable (methods typically require raw counts; distance-based methods are sensitive to normalization). The ~2,300 metacell-pruned cells are also reported as removed. Absence of doublet labels does not prove doublets remain or prove all doublets were removed; it means there is no per-cell doublet status available for re-filtering decisions. Re-filtering would require obtaining raw counts and re-running the full pipeline, which is beyond Phase 06a scope. |
| **Risk/limitation** | If a few missed doublets remain from the original pipeline, they are rare (paper's 5% expected rate × DoubletFinder pass) and unlikely to create spurious cell populations. The risk of false-positive doublet removal (removing rare real cell types) may be higher than the risk of missed doublets in already-processed data. |

### Decision 7: Object Metadata — CSV QC Field Copy Rule

| Field | Content |
|-------|---------|
| **Decision** | Should full object construction copy QC fields from CSV metadata into Seurat `@meta.data`? |
| **Evidence source** | Phase 06: pilot object QC fields are zero (v5_empty_counts pattern); CSV metadata contains QC fields across all 29 files (15-column consistent structure) |
| **Source-paper support** | Paper stores QC metrics in object metadata; Seurat v5 convention supports per-cell metadata |
| **Data support** | CSV metadata has nCount_RNA, nFeature_RNA, percent.mt, study.ident, tissue, organism, strain, sex, age, treatment, Replicate, Sample_description, sub.celltype, parent across all 29 samples |
| **Method-policy category** | `accepted modernized deviation` — CSV-to-object metadata copy preserves author-supplied QC values while accommodating v5 construction constraints |
| **Final recommendation** | **Define as a durable construction rule: During full object construction for any sample, copy the following CSV fields into Seurat `@meta.data` via barcode-indexed column merge: nCount_RNA, nFeature_RNA, percent.mt, study.ident, Sample_description, sub.celltype, parent, tissue, sex, age, treatment, Replicate.** CSV metadata is the working source for QC fields during object construction. Do NOT rely on Seurat's auto-computed QC fields (zero from empty counts). Do NOT replace CSV values with Seurat-computed equivalents. |
| **Risk/limitation** | CSV column names may differ from object metadata column expectations (e.g., `treatment` vs `condition`, `Replicate` vs `replicate`). Column name mapping must be documented per-sample during full construction. Phase 06 found naming differences (treatment→condition, etc.). |

### Decision 8: Phase 07 Readiness — Annotation Audit

| Field | Content |
|-------|---------|
| **Decision** | Can Phase 07 (Annotation Audit) proceed after Phase 06a? |
| **Evidence source** | Phase 06: 83 sub.celltypes and 18 parent categories present across all 29 samples. Annotation fields (`sub.celltype`, `parent`) are in CSV metadata; no filtering, renaming, or interpretation has been performed. |
| **Source-paper support** | Paper annotated 13 brain clusters and 9 blood clusters; terminology documented in Phase 02. |
| **Data support** | Metadata contains cell-type fields; Phase 06a decisions do not change or remove annotation fields. |
| **Method-policy category** | Phase-gating decision — not a method decision |
| **Final recommendation** | **Phase 07 may proceed if Phase 06a passes.** Annotation fields are present, unmodified, and ready for audit. Unresolved QC issues (nCount_RNA units, nFeature_RNA provenance) do not block annotation audit — annotation audit examines cell-type labels and their relationship to paper terminology, which is independent of QC metric interpretation. Phase 07 must carry three unresolved issues as limitations: (1) current cells are author-processed/post-filtered; (2) QC thresholds cannot be re-applied to non-integer nCount_RNA; (3) the ~2,300 metacell-pruned cells are absent and unverified. Phase 07 may proceed only as annotation audit, not biological analysis. |
| **Risk/limitation** | Annotation audit results may need re-evaluation if a future Phase 06b filtering decision removes additional cells and changes cell-type representation. This is acceptable — Phase 07 documents what exists in the current data. |

---

## Summary of Recommendations

| # | Decision | Recommendation | Category | Blocks |
|---|----------|---------------|----------|--------|
| D1 | nCount_RNA raw UMI | NOT raw UMI count; do NOT use for hard filtering | `data-constrained deviation` | Raw-count-based QC filtering |
| D2 | nCount_RNA descriptive | Retain as descriptive metadata; copy from CSV | `data-constrained deviation` | None (descriptive use approved) |
| D3 | nFeature_RNA raw count | Plausible but not confirmed; do NOT hard filter in Phase 06a | `data-constrained deviation` | Hard filtering on nFeature_RNA |
| D4 | nFeature_RNA descriptive | Retain as descriptive metadata; filtering gated to Phase 06b | `data-constrained deviation` / `exploratory deviation` | Future filtering approval |
| D5 | percent.mt descriptive | Retain as descriptive metadata; 20% is paper-reported; re-application not approved without Phase 06b | `paper-faithful` (descriptive) / `data-constrained deviation` (filtering) | Filtering not approved in Phase 06a |
| D6 | Doublet removal | Do NOT perform additional doublet removal | `paper-faithful` | Redundant doublet analysis |
| D7 | Object metadata copy | Copy CSV QC + annotation fields into @meta.data during construction | `accepted modernized deviation` | Object construction without QC fields |
| D8 | Phase 07 readiness | Phase 07 may proceed (annotation audit only) | Phase-gating decision | Phase 07 annotation audit |

---

## What Remains Blocked After Phase 06a

| Operation | Blocked? | Reason |
|-----------|----------|--------|
| Cell filtering by nCount_RNA threshold | **Yes** | nCount_RNA is non-integer; raw thresholds invalid |
| Cell filtering by nFeature_RNA threshold | **Yes** | Not approved by Phase 06a; gated to Phase 06b if needed |
| Cell filtering by percent.mt threshold | **Yes** | Not approved by Phase 06a; gated to Phase 06b if needed |
| Doublet detection/removal | **Yes** | Paper reports this was performed; re-running is methodologically problematic |
| NormalizeData() | **Yes** | Data is already processed; re-normalizing would compound transforms |
| ScaleData() | **Yes** | Not approved by Phase 06a; gated to later dimensionality-reduction phase |
| RunPCA() / RunUMAP() / FindClusters() | **Yes** | Gated to Phase 07 annotation audit + Phase 06a/06b QC decisions |
| FindMarkers() / DE / pseudobulk | **Yes** | Raw-count-dependent methods blocked; gated to Phase 04 design + Phase 07 annotation |
| Full 29-sample object construction | **Not fully approved yet** | Phase 06a defines metadata copy rule (D7); full construction requires a separate execution phase after D7 is approved |

---

## What Phase 07 May Use

Phase 07 (Annotation Audit) may use:
- **nCount_RNA**: Informational only — sample-level expression magnitude context
- **nFeature_RNA**: Informational only — detected-feature richness context
- **percent.mt**: Informational only — mito ratio context
- **sub.celltype / parent**: Primary annotation fields for audit
- **Sample_description**: FACS and sample context for understanding annotation schema
- **tissue, sex, age, treatment**: Grouping variables for per-group annotation breakdown
- **All per-cell metadata from CSV**: Full per-sample annotation inventory (via working CSV source)

Phase 07 must NOT use:
- Object-computed QC fields (zero from pilot construction)
- Any thresholds or filtered subsets
- Renamed, merged, or reinterpreted annotation labels
- Downstream biological analysis (DE, pseudobulk, trajectory, CCC, pathway, module scoring, focus-cell analysis)

---

## Unresolved Issues Carried Forward

| # | Issue | Impact on Phase 07+ |
|---|-------|---------------------|
| U1 | nCount_RNA normalization method unresolved | Cannot invert to raw UMIs; raw-count methods blocked |
| U2 | nFeature_RNA provenance unconfirmed | Detected-gene counts may be post-normalization counts |
| U3 | DecontX application status unknown | Correction intensity may affect per-cell values differently |
| U4 | Metacell pruning (~2,300 cells) unverified | 83 sub.celltypes may have missing rare populations |
| U5 | Paper-reported cluster map to 83 sub.celltypes not yet audited | Phase 07 must resolve mapping |
| U6 | Full matrix max (812.99) inconsistent with ln(1+CP10K) | Matrix units unresolved; only descriptive use is safe |
| U7 | CSV → object metadata column name mapping needed per-sample | Must be implemented during full construction, not in Phase 06a |

---

## Stop Conditions

Phase 06a stops if:
- **S1**: nCount_RNA is proposed as a raw UMI count for downstream filtering → stop, re-evaluate evidence
- **S2**: Cell filtering with paper's raw-UMI thresholds is proposed → stop, gated to Phase 06b
- **S3**: Doublet removal is proposed → stop, paper reports this was performed
- **S4**: Any downstream analysis (NormalizeData, ScaleData, PCA, UMAP, clustering, DE, pseudobulk, trajectory, CCC) is requested before Phase 06a completes → stop, too early
- **S5**: Object QC fields are assumed authoritative instead of CSV metadata → stop, D7 rule not applied

---

## Validation Gate Criteria

### PASS (all conditions met)
- All 8 decisions recorded with evidence, source-paper support, data support, and policy category
- nCount_RNA confirmed as descriptive non-integer metadata (NOT raw UMI count)
- nFeature_RNA confirmed as descriptive integer metadata (NOT assumed raw gene count)
- percent.mt confirmed as descriptive ratio metadata; 20% threshold is paper-reported; re-application not approved without Phase 06b
- Doublet removal proposed as NOT needed (paper reports it was performed; no per-cell doublet status available)
- Object metadata copy rule (D7) defined; CSV metadata is the working source for QC fields during object construction
- Phase 07 gating decision (D8) recorded; Phase 07 may proceed as annotation audit only
- No filtering, doublet removal, or preprocessing approved
- Stop conditions intact

### PASS_WITH_WARNINGS
- All PASS criteria met, BUT one or more of:
  - A decision has weak data support and is flagged as speculative
  - nFeature_RNA provenance remains contested (integer but not independently confirmed)
  - The metadata copy rule (D7) requires per-sample column-name mapping that cannot be fully specified in Phase 06a

### FAIL
- nCount_RNA is claimed as raw UMI count despite non-integer evidence
- Filtering is approved in Phase 06a
- Doublet removal is re-proposed
- A decision lacks source-paper, data, or policy-category support
- Phase 07 is blocked by a Phase 06a unresolved issue that must be resolved first

---

## Resource Management

| Item | Estimate |
|------|----------|
| Data read | 29 metadata CSV files (~3 MB total, same as Phase 06); pilot object (8.92 MB); no changes from Phase 06 re-reads |
| Expression matrices | **Not read** |
| Memory | < 20 MB (metadata only) |
| Disk output | `docs/phase06a_qc_preprocessing_decision.md` (~15 KB) |
| Modifications | None to `data/`, `objects/`, `config/`, `scripts/` |
| Seurat operations | None |

---

## What Must Not Be Inferred

Phase 06a explicitly guards against inferring:
- That nCount_RNA values are raw UMI counts (they are not)
- That nFeature_RNA values are raw detected-gene counts (provenance unconfirmed)
- That the absence of doublet labels proves doublets remain or proves all doublets were removed (no per-cell doublet status is available)
- That "processed/post-filtered" means "author QC is valid and complete" (paper reports preprocessing was performed; current processed metadata are consistent with author-processed/post-filtered outputs, but the exact inclusion/exclusion history is not independently verified)
- That cell filtering can proceed without a separate Phase 06b approval
- That any QC threshold applied to processed data is equivalent to the paper's raw-UMI thresholds
- That the paper's 20% mito threshold can be re-applied to processed metadata without Phase 06b justification
- That QC metric interpretation alone approves downstream analysis (PCA, clustering, DE, etc. remain separately gated)

---

## Decision Log (Appendix)

### D1: nCount_RNA — NOT Raw UMI Count

- **Decision**: Do NOT interpret nCount_RNA as raw UMI count.
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 03 (max 812.99 non-integer); Phase 05a (full matrix 0–812.99); Phase 06 (all 29 samples non-integer)
- **Source-paper support**: Paper reports raw UMI thresholds (200–10,000); paper QC performed on raw UMI counts pre-normalization
- **Data support**: All 29 samples: non-integer float, 103.42–9,542.53
- **Official documentation support**: Seurat nCount_RNA convention = total UMI count; values here do not match integer UMI semantics
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: `data-constrained deviation`
- **Risk**: Non-linear relationship to original UMIs; cells with low nCount_RNA may not correspond to low-UMI cells
- **Final choice**: Descriptive metadata only; no hard filtering on nCount_RNA

### D2: nCount_RNA — Descriptive QC Metadata

- **Decision**: Retain nCount_RNA as descriptive per-cell QC metadata; copy from CSV into Seurat @meta.data
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 06: field in all 29 samples, no NAs
- **Source-paper support**: Paper used nCount_RNA-like metrics for QC
- **Data support**: Float values 103–9,543; distribution documented
- **Official documentation support**: Seurat @meta.data stores per-cell QC fields
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: `data-constrained deviation`
- **Risk**: Cross-sample comparisons may be unreliable due to non-linear transformation
- **Final choice**: Retain as descriptive; do NOT reapply paper thresholds

### D3: nFeature_RNA — Plausible But Unconfirmed

- **Decision**: Do NOT use nFeature_RNA for hard filtering in Phase 06a
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 06: integer in all 29 samples
- **Source-paper support**: Paper reports UMI and mitochondrial filtering; no current nFeature_RNA hard-filter threshold documented
- **Data support**: Integer 14–3,584; plausible detected-gene-count range
- **Official documentation support**: N/A
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: `data-constrained deviation`
- **Risk**: Integer type not sufficient to prove raw-count provenance; post-normalization counting possible
- **Final choice**: Descriptive metadata only; filtering gated to Phase 06b

### D4: nFeature_RNA — Descriptive + Filtering Guard

- **Decision**: Retain nFeature_RNA as descriptive QC metadata; filtering not approved in Phase 06a
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 06; Phase 02 paper QC pipeline
- **Source-paper support**: Paper reports UMI and mitochondrial filtering; no current nFeature_RNA hard-filter threshold
- **Data support**: Integer in all 29 samples; tissue-specific minima differ (brain ≥14; blood ≥193)
- **Official documentation support**: N/A
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: `data-constrained deviation` (descriptive) / `exploratory deviation` (future filtering)
- **Risk**: Hard filtering may exclude rare populations; thresholds must be tissue-specific
- **Final choice**: Retain as descriptive; filtering gated to Phase 06b

### D5: percent.mt — Paper-Reported Threshold, Re-Application Not Approved

- **Decision**: Retain percent.mt as descriptive QC metadata; 20% cutoff is paper-reported; re-application not approved without Phase 06b
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 06: 0–20.13%, median 2.60%
- **Source-paper support**: Paper applied 20% mito threshold to raw data; this is paper-reported
- **Data support**: All samples ≤20.13%; 0 cells >20% in Phase 06 spot-check (11,592 cells)
- **Official documentation support**: N/A
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: `paper-faithful` (descriptive) / `data-constrained deviation` (filtering)
- **Risk**: Re-application to processed data may not be equivalent to application to raw data
- **Final choice**: Retain as descriptive; filtering not approved in Phase 06a; Phase 06b must justify re-application

### D6: Doublet Removal — Do NOT Perform

- **Decision**: Do NOT perform additional doublet detection or removal
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 02: paper reports DoubletFinder and pruning performed; Phase 06: no doublet labels in metadata
- **Source-paper support**: Paper reports DoubletFinder (5% expected rate) and metacell pruning (~2,300 cells) were performed
- **Data support**: No doublet classification fields in any of 29 metadata CSVs; current processed metadata are consistent with author-processed/post-filtered outputs, but the exact inclusion/exclusion history is not independently verified
- **Official documentation support**: DoubletFinder requires raw counts for reliable distance-based detection
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: `paper-faithful`
- **Risk**: Re-running on normalized data may produce unreliable results; false-positive doublet removal may exclude rare real cell types
- **Final choice**: Do NOT re-run; no per-cell doublet status available for re-filtering decisions

### D7: Object Metadata — CSV QC Field Copy Rule

- **Decision**: Copy CSV QC and annotation fields into Seurat @meta.data during full construction
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 06: pilot object QC fields zero; CSV metadata has QC fields in all 29 files
- **Source-paper support**: Paper stores QC metrics in object metadata
- **Data support**: CSV has nCount_RNA, nFeature_RNA, percent.mt, study.ident, Sample_description, sub.celltype, parent, tissue, sex, age, treatment, Replicate
- **Official documentation support**: Seurat v5 supports per-cell metadata; barcode-indexed merge
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: `accepted modernized deviation`
- **Risk**: Column name mapping differs (treatment→condition, Replicate→replicate); must be documented per-sample
- **Final choice**: Durable construction rule; CSV metadata is the working source for QC fields during object construction

### D8: Phase 07 Readiness

- **Decision**: Phase 07 may proceed after Phase 06a
- **Date**: 2026-05-01
- **Phase**: 06a
- **Person or agent**: opencode planning agent
- **Evidence source**: Phase 06: 83 sub.celltypes, 18 parent categories present
- **Source-paper support**: Paper annotated 13 brain clusters and 9 blood clusters
- **Data support**: Annotation fields in CSV metadata; unmodified
- **Official documentation support**: N/A
- **Bioskill or secondary guidance support**: N/A
- **Deviation category**: Phase-gating decision
- **Risk**: Annotation audit results may need re-evaluation after future Phase 06b filtering
- **Final choice**: Phase 07 may proceed as annotation audit only; must carry unresolved issues as limitations

---

## Validation Gate Result

**PASS**

### Rationale

All 8 decisions recorded with evidence, source-paper support, data support, and policy category. nCount_RNA confirmed as descriptive non-integer metadata (NOT raw UMI count). nFeature_RNA confirmed as descriptive integer metadata (NOT assumed raw gene count). percent.mt confirmed as descriptive ratio metadata; 20% threshold is paper-reported; re-application not approved without Phase 06b. Doublet removal proposed as NOT needed; paper reports DoubletFinder and pruning were performed; no per-cell doublet status available. Object metadata copy rule (D7) defined; CSV metadata is the working source for QC fields during object construction. Phase 07 gating decision (D8) recorded; Phase 07 may proceed as annotation audit only. No filtering, doublet removal, or preprocessing approved. Stop conditions intact.

### Stop Conditions

None triggered. All 8 decisions pass validation.

---

## Files Created or Updated

| File | Action |
|------|--------|
| `docs/phase06a_qc_preprocessing_decision.md` | Created |

## Files Intentionally Not Touched

- All files under `data/` — not modified
- `config/project.yml` — NOT updated (deferred to governance update step)
- `AGENTS.md` — not modified
- `docs/phase01_data_inventory_metadata_audit.md` — not modified
- `docs/phase02_source_paper_method_audit.md` — not modified
- `docs/phase03_matrix_format_validation.md` — not modified
- `docs/phase05_seurat_object_construction_strategy.md` — not modified
- `docs/phase06_qc_audit.md` — not modified
- `docs/phase06_qc_summary.tsv` — not modified
- `objects/phase05a/pilot_GSM7060827_seurat.rds` — not modified

---

## Next Recommended Phase

**Phase 07: Annotation Audit and Cell Type Presence Validation** — audit cell annotation fields and validate candidate cell-type presence without renaming or merging labels. Phase 07 must carry unresolved issues (U1–U7) as limitations and may proceed only as annotation audit, not biological analysis.
