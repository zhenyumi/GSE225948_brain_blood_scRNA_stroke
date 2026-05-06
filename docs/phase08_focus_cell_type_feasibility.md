# Phase 08: Focus Cell Type Feasibility Assessment

**Phase**: 08 — Focus Cell Type Feasibility Assessment
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS_WITH_WARNINGS

---

## No-Analysis / No-Focused-Analysis Statement

Phase 08 is a **feasibility/gating assessment only**. It did NOT:
- Read expression or count matrices
- Run Seurat, Scanpy, or any R/Python expression analysis
- Compute marker genes or run FindMarkers/MAST/DE
- Run PCA, UMAP, clustering, integration, or normalization
- Run pseudobulk, trajectory, CCC, pathway, or module scoring
- Rename, merge, collapse, or reinterpret annotation labels
- Filter cells, remove doublets, or apply QC thresholds
- Modify files under `data/`
- Perform focused microglia analysis (subclustering, DE, module scoring)
- Analyze astrocytes or neurons (they are limitations only)
- Treat `Neu` labels as neurons (they are neutrophils)
- Make biological conclusions about microglia activation states, disease relevance, or stroke response
- Approve DE, pseudobulk, trajectory, CCC, pathway, or module scoring for any cell type

All work was limited to metadata-only cell count tabulation, design cross-referencing, and feasibility classification.

---

## 1. Inputs Inspected

| Input | What Was Used | Notes |
|-------|---------------|-------|
| `docs/phase07_label_counts_by_sample.tsv` | Mg parent and Mg1–Mg8 per-sample cell counts | Primary input: 1,294 rows, filtered to `parent == "Mg"` rows |
| `docs/phase07_parent_label_counts.tsv` | Mg total and tissue counts | Summary-level cross-check |
| `docs/phase07_subcelltype_label_counts.tsv` | Mg1–Mg8 total and tissue counts | Summary-level cross-check |
| `docs/phase07_annotation_audit.md` | Full annotation audit results | §5 focus-hint validation results |
| `docs/phase04_sample_design_validation.md` | Comparison status table (5-tier), design structure, replicate counts | §Comparison Status Table, §Replicate Counts, §Batch/Set Structure |
| `docs/phase02_source_paper_method_audit.md` | Paper microglia subcluster terminology, FACS sorting | §Cell Type Terminology, §FACS Sorting Strategy |
| `docs/phase06a_qc_preprocessing_decision.md` | U1–U7 unresolved issues, D1–D8 decisions | §Unresolved Issues Carried Forward |
| `docs/phase03_matrix_format_validation.md` | Matrix format status and downstream blockages | Matrix boundary constraints |
| `data/metadata/sample_metadata.tsv` | GSM-to-design mapping for cross-referencing | Join key for Phase 07 label counts |

### Files Intentionally Not Inspected

- All `*_counts.csv.gz` expression matrices — **not read**
- No Seurat objects created or loaded
- `references/Source_paper.pdf` — already fully extracted in Phase 02

---

## 2. Focus-Hint Status Framework

| Status | Definition | Downstream Implication |
|--------|-----------|----------------------|
| `feasible_for_later_planning` | Paper-reported, metadata-detected, labels mapped, present in sufficient samples for at least one Phase 04-approved comparison, sample-level cell counts adequate for descriptive/later planning | Phase 11 may consider planning; still gated to Phase 09/10/11 method-specific validation and matrix status resolution |
| `limitation_only` | Absent from metadata labels or source-paper unsupported for focused analysis; no further focused analysis should proceed unless new metadata evidence is introduced and validated | Record limitation; no Phase 11 planning for this cell type |
| `unsupported` | Absent from metadata, source-paper contradicts presence, or labels are misleading (e.g., Neu = neutrophils, not neurons) | No analysis; explicit warning about label misinterpretation |
| `unresolved` | Evidence is ambiguous; prior phases left open questions that Phase 08 cannot resolve from metadata alone | Requires additional validation before any planning |

---

## 3. Microglia Feasibility Assessment

### 3.1. Parent Mg Assessment

**Mg cells per brain sample with design columns** (full table: `docs/phase08_microglia_counts_by_sample.tsv`):

| Group | GSMs | Mg cells per sample (range) | Group total |
|-------|------|---------------------------|-------------|
| Young Sham D02 | GSM7060815–818 | 2,093 – 3,293 | 10,874 |
| Young Stroke D02 | GSM7060819–822 | 58 – 1,324 | 2,693 |
| Young Stroke D14 | GSM7060823–826 | 684 – 2,625 | 5,170 |
| Aged Sham D02 (M) | GSM7060827 | 329 | 329 |
| Aged Sham D02 (F) | GSM7060828 | 2,385 | 2,385 |
| Aged Stroke D02 (M) | GSM7060829 | 326 | 326 |
| Aged Stroke D02 (F) | GSM7060830–831 | 170 – 956 | 1,126 |
| Aged Stroke D14 (F) | GSM7060832 | 1,804 | 1,804 |
| **All brain** | **18 GSMs** | **58 – 3,293** | **24,707** |

**Key finding**: Mg is present in **all 18 brain samples** with a total of 24,707 cells. The minimum per-sample count is 58 (GSM7060821, young Stroke D02 replicate 3).

### 3.2. Subcluster Mg1–Mg8 Assessment

**Mg subcluster counts per brain sample** (full table: `docs/phase08_microglia_subcluster_counts_by_sample.tsv`):

**Subcluster total across all 18 brain samples** (confirmed against `phase07_subcelltype_label_counts.tsv`):

| Subcluster | Total cells | Samples present | Samples absent |
|-----------|-------------|-----------------|---------------|
| Mg1 | 8,519 | 17 | GSM7060821 |
| Mg2 | 5,567 | 18 | — |
| Mg3 | 5,118 | 17 | GSM7060821 |
| Mg4 | 1,822 | 16 | GSM7060817, GSM7060827 |
| Mg5 | 1,420 | 17 | GSM7060827 |
| Mg6 | 1,394 | 15 | GSM7060819, GSM7060821, GSM7060831 |
| Mg7 | 344 | 13 | GSM7060815, GSM7060816, GSM7060817, GSM7060820, GSM7060821 |
| Mg8 | 523 | 14 | GSM7060821, GSM7060823, GSM7060824, GSM7060825 |

**Sparsity review** (descriptive, not a hard threshold or gate):

- Mg7 and Mg8 are the sparsest subclusters, absent from 5 and 4 samples respectively
- GSM7060821 (young Stroke D02 rep 3) has only 58 total Mg cells (Mg2=1, Mg4=56, Mg5=1), with 5 of 8 subclusters absent
- Even in approved comparisons, some samples contribute very few cells to specific subclusters
- This sparsity is noted as a limitation for subcluster-level analyses; it does not gate microglia feasibility at the parent level
- Subcluster-level sparsity implications for specific methods are deferred to Phase 11 method review

### 3.3. Comparison Feasibility

**Per-comparison microglia feasibility** (full table: `docs/phase08_feasible_microglia_comparisons.tsv`):

| # | Comparison | Phase 04 Status | Mg in All Groups? | Phase 08 Feasibility |
|---|-----------|-----------------|-------------------|---------------------|
| 1 | Young brain Sham D02 vs Stroke D02 | approved | Yes | **feasible_for_later_planning** |
| 3 | Young brain Stroke D02 vs Stroke D14 | approved | Yes | **feasible_for_later_planning** |
| 2 | Young brain Sham D02 vs Stroke D14 | approved_with_caution | Yes | **feasible_for_later_planning** |
| 7 | Aged brain Sham D02 vs Stroke D02 (M) | descriptive_only | Yes | limitation_only |
| 8 | Aged brain Sham D02 vs Stroke D02 (F) | descriptive_only | Yes | limitation_only |
| 9 | Aged brain Sham D02 vs Stroke D02 (pooled) | descriptive_only | Yes | limitation_only |
| 10 | Aged brain Sham D02 (F) vs Stroke D14 (F) | descriptive_only | Yes | limitation_only |
| 11 | Aged brain D02 vs D14 (pooled) | descriptive_only | Yes | limitation_only |
| 12 | Aged vs Young brain | paper_reported_but_blocked | Yes | unresolved |

### 3.4. Minimum Evidence for Phase 11 Planning

For microglia to be classified as `feasible_for_later_planning`, Phase 08 required ALL of:

1. Mg parent label exists in metadata and maps to paper term — **PASS** (Phase 07: exact paper match)
2. Mg present in all 18 brain samples — **PASS** (24,707 cells, 18 brain samples)
3. At least one Phase 04-approved comparison has Mg cells in every required sample group — **PASS** (all 3 approved young-brain comparisons: #1, #2, #3)
4. No annotation label ambiguity — **PASS** (Phase 07: all exact paper match)
5. Phase 08 does NOT require minimum cell count threshold per sample, minimum subcluster presence per sample, or raw count availability — these are Phase 11 method-specific requirements

**Result**: Microglia is classified as **`feasible_for_later_planning`**.

**Critical caveats carried forward**:
- Raw-count-dependent methods such as pseudobulk edgeR/DESeq2 remain blocked by matrix status (`preliminary_processed_noninteger_units_uncertain`); MAST/FindMarkers remain later method candidates requiring Phase 11 method review and design validation
- Phase 08 does NOT approve any specific analysis method
- Even if microglia is `feasible_for_later_planning`, every downstream method remains gated to Phase 09/10/11 method-specific validation, matrix status resolution, replicate support, and decision-log entry with evidence
- Aged-brain microglia: `descriptive_only` per Phase 04 — replicate support inadequate for formal inference

---

## 4. Astrocyte Limitation Assessment

### Search Method

All 18 parent labels and 82 sub.celltype labels from Phase 07 were searched for any label that could plausibly be mapped to astrocytes. Search patterns included: `astro`, `Astro`, `As$`, `^As[0-9]`, `Astro[0-9]`, `GFAP`, `AQP4`, `SLC1A2`, `SLC1A3`. No match was found among the 100 metadata labels.

### Confirmation

- Phase 07 status: not detected in metadata labels and source-paper unsupported for focused analysis
- No label among 18 parents or 82 sub.celltypes maps to astrocytes
- FACS sorting limitation: the paper's sorting strategy targeted CD45hi leukocytes, microglia (CD45intCD11b+CX3CR1+), and endothelial cells (CD45−Ly6C+); astrocytes were not specifically sorted and are not expected from the reported FACS gates
- Astrocytes are not among the paper's 13 brain clusters

### Classification: `limitation_only`

No astrocyte-focused analysis should proceed in Phase 09, 10, or 11 unless future validated external data or new metadata evidence (beyond Phase 07 audit) is introduced, and any such change requires a new annotation validation step and decision-log entry.

This is a data/sorting limitation, not a claim about absolute biological absence of astrocytes from brain tissue.

---

## 5. Neuron Limitation Assessment

### Search Method

All 18 parent labels and 82 sub.celltype labels from Phase 07 were searched for any label that could plausibly be mapped to neurons. Search patterns included: `neur`, `Neur`, `Neu$`, `^Neu[0-9]`, `excit`, `inhib`, `glutam`, `GABA`, `VGLUT`, `GAD`, `CAMK`, `RELN`, `SATB2`, `NeuroD`. No match was found among the 100 metadata labels.

The `Neu` parent and `Neu1–Neu6` sub.celltypes were confirmed as neutrophils per the source paper (Phase 02: blood major cluster "Neutrophils (Neu)" with subclusters Neu1–Neu6; Phase 07: Neu parent = 17,186 cells, all in blood, 0 in brain).

### Confirmation

- Phase 07 status: not detected in metadata labels and source-paper unsupported for focused analysis
- `Neu` parent abbreviation stands for "Neutrophils" per Phase 02 and Phase 07 mapping tables — **NOT neurons**
- `Neu1–Neu6` are neutrophil subclusters, present only in blood (11 PB samples, 0 brain cells)
- No label among 18 parents or 82 sub.celltypes maps to neurons
- Same FACS limitation as astrocytes: neurons were not specifically sorted and are not among the paper's 13 brain clusters

### Classification: `unsupported`

This is stronger than `limitation_only` because a specific label (`Neu`) could be misinterpreted as "neuron" by downstream users. No neuron-focused analysis should proceed. Any use of `Neu` or `Neu1–Neu6` labels in downstream phases must be documented as **neutrophil** analysis, not neuron analysis.

This is a data/sorting limitation, not a claim about absolute biological absence of neurons from brain tissue.

---

## 6. Focus-Hint Status Summary

| Focus Hint | Status | Key Evidence | Key Limitation |
|-----------|--------|-------------|----------------|
| Microglia | `feasible_for_later_planning` | Paper-reported (Mg, Mg1–Mg8); metadata-detected in all 18 brain samples; 24,707 cells; present in all required groups for approved comparisons | Raw-count-dependent methods blocked by matrix; MAST/FindMarkers require Phase 11 review; GSM7060821 sparse (58 cells); aged comparisons descriptive_only |
| Astrocytes | `limitation_only` | Not detected in metadata; FACS did not target; not in paper's 13 brain clusters | No astrocyte analysis unless new evidence introduced with decision-log entry |
| Neurons | `unsupported` | Not detected in metadata; FACS did not target; Neu = neutrophils not neurons | No neuron analysis; Neu/Neu1–Neu6 must always be documented as neutrophils |

---

## 7. Validation Checklist

| Check | Result |
|-------|--------|
| No data files changed | **PASS** — no files under `data/` modified |
| No expression/count matrices read | **PASS** — only metadata TSV files inspected |
| No Seurat objects created or loaded | **PASS** |
| No labels renamed/merged/reinterpreted | **PASS** — all labels used as-is from Phase 07 |
| No DE/pseudobulk/trajectory/CCC/pathway/module/focused analysis approved | **PASS** — feasibility classification only |
| Mg parent sample-level counts tabulated and cross-referenced with design | **PASS** — `phase08_microglia_counts_by_sample.tsv` |
| Mg subcluster sample-level counts tabulated | **PASS** — `phase08_microglia_subcluster_counts_by_sample.tsv` |
| At least one Phase 04-approved comparison has Mg in all required groups | **PASS** — all 3 approved comparisons (#1, #2, #3) |
| Astrocyte limitation confirmed with search evidence | **PASS** — searched all 100 labels; none maps to astrocytes |
| Neuron limitation confirmed with explicit Neu ≠ neuron statement | **PASS** — Neu = neutrophils confirmed; no neuron labels found |
| Focus-hint status table produced for all three hints | **PASS** — `phase08_focus_hint_status.tsv` |
| No biological conclusions about microglia activation, disease, or response | **PASS** — counts only, no inference |

**Validation gate result**: **PASS_WITH_WARNINGS**

Warnings:
1. GSM7060821 has only 58 Mg total cells (5 of 8 subclusters absent) — noted as sparsity, not a hard gate
2. Mg7 and Mg8 are absent from 5 and 4 brain samples respectively — noted as sparsity for subcluster-level analyses
3. Aged-brain microglia is present but `descriptive_only` per Phase 04

---

## 8. Relationship to Later Phases

### Phase 09: Paper-Faithful Reproduction Track
Phase 09 may use Phase 08 to scope which paper-reported microglia-related outputs are worth reviewing for reproducibility; trajectory/module scoring remain separately gated and not approved by Phase 08.

### Phase 10: Exploratory Data-Driven Analysis Track
Phase 10 may consider additional microglia analyses beyond paper reproduction, but only if Phase 08 classified microglia as `feasible_for_later_planning`. Phase 08 does NOT approve exploratory analysis; it only provides feasibility information.

### Phase 11: Cell-Type-Specific Stroke Response Analysis
Phase 08 is the primary gate for Phase 11 — only focus hints classified as `feasible_for_later_planning` may proceed to Phase 11 planning. Phase 11 must additionally verify: matrix suitability for the proposed method, replicate support for the specific comparison, cell count adequacy for the specific statistical model. If Phase 08 classified a focus hint as `limitation_only` or `unsupported`, Phase 11 must not plan analysis for that cell type unless new evidence is introduced and a decision-log entry records the change.

---

## 9. Resource Management

| Item | Estimate | Notes |
|------|----------|-------|
| Data read | Phase 07 TSV tables (~54 KB); sample_metadata.tsv (~3 KB) | All metadata/text files, no matrices |
| Expression matrices | **Not read** | Phase 08 is metadata-only |
| Seurat objects | **Not created or loaded** | |
| RAM | < 10 MB | Metadata tables only |
| Disk output | ~8 KB for TSV tables + this report | Small tabular outputs |
| Temporary files | None created | All outputs are approved deliverables |

---

## 10. What Must Not Be Inferred

- Do not infer that `feasible_for_later_planning` means microglia analysis is approved — it means Phase 11 *may* consider planning it, subject to method-specific validation
- Do not infer that sufficient cell counts imply sufficient statistical power — power depends on the specific method, comparison, and effect size
- Do not infer that microglia subcluster labels correspond to biological activation states — Mg1–Mg8 are paper-defined subclusters whose biological meaning is deferred to Phase 09/10/11
- Do not infer biological conclusions about microglia stroke response from cell count distributions alone
- Do not infer that `Neu` or `Neu1–Neu6` labels correspond to neurons — they are neutrophils
- Do not infer that astrocyte or neuron absence from this dataset means biological absence from brain tissue — the FACS sorting strategy did not target these cell types
- Do not infer that aged-brain microglia cell counts support formal statistical inference — aged comparisons are `descriptive_only` per Phase 04
- Do not infer that the matrix format supports raw-count-dependent methods — it does not; `preliminary_processed_noninteger_units_uncertain` status blocks pseudobulk and other raw-count-dependent methods
- Do not infer that cell count thresholds (e.g., ≥10 cells per sample per subcluster) are approved — Phase 08 notes sparsity descriptively but does not set hard thresholds; thresholds are Phase 11 method-specific decisions
- Do not infer that Phase 08 approves any specific analysis method for microglia

---

## 11. Decision Log (Appendix)

### Decision: Microglia Feasibility Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify microglia as feasible_for_later_planning | Phase 07: Mg paper-reported, metadata-detected, 24,707 cells, 18 brain samples; Phase 08: Mg in all required groups for approved comparisons; all labels exact paper match | `paper-faithful` | feasible_for_later_planning with caveats: matrix blocks raw-count-dependent methods; MAST/FindMarkers require Phase 11 review; aged comparisons descriptive_only |

### Decision: Astrocyte Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify astrocytes as limitation_only | Phase 07: not detected in metadata; Phase 02: FACS did not target; not in paper's 13 brain clusters; Phase 08: no astrocyte-related label among 100 metadata labels | `paper-faithful` | limitation_only; no analysis unless new evidence |

### Decision: Neuron Classification

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Classify neurons as unsupported | Phase 07: not detected in metadata; Phase 02: FACS did not target; Neu = neutrophils not neurons; Phase 08: no neuron-related label among 100 metadata labels; Neu label specifically misinterpretable | `paper-faithful` | unsupported; explicit Neu ≠ neuron warning required |

---

## 12. Output Files

| File | Content |
|------|---------|
| `docs/phase08_focus_cell_type_feasibility.md` | This report |
| `docs/phase08_microglia_counts_by_sample.tsv` | Mg parent cell counts per brain sample with design columns (18 rows) |
| `docs/phase08_microglia_subcluster_counts_by_sample.tsv` | Mg1–Mg8 cell counts per brain sample (wide format) with design columns (18 rows) |
| `docs/phase08_feasible_microglia_comparisons.tsv` | Per-comparison feasibility assessment for microglia (9 rows) |
| `docs/phase08_focus_hint_status.tsv` | Status for all three focus hints (3 rows) |
| `scripts/phase08/phase08_microglia_feasibility.R` | R script producing tabular outputs from Phase 07 inputs |

---

## 13. Phase 09 Readiness Gate

Phase 08 **PASS_WITH_WARNINGS**. Phase 09 (Paper-Faithful Reproduction Track) is **UNBLOCKED** for planning.

Phase 08 outputs available for Phase 09:
- Microglia: `feasible_for_later_planning` for young male brain approved comparisons (#1, #2, #3)
- Astrocytes: `limitation_only`
- Neurons: `unsupported`
- Subcluster sparsity documented (Mg7, Mg8 sparsest; GSM7060821 minimal representation)
- Matrix status constraint documented: raw-count-dependent methods blocked; MAST/FindMarkers remain later method candidates requiring Phase 11 method review and design validation
- Unresolved issues U1–U7 carried forward from Phase 06a
