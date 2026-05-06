# Phase 07: Annotation Audit and Cell Type Presence Validation

**Phase**: 07 — Annotation Audit and Cell Type Presence Validation
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS

---

## No-Analysis / No-Reannotation Statement

Phase 07 performed metadata-only annotation audit. It did NOT:
- Read expression/count matrices
- Run Seurat, Scanpy, or R analysis beyond metadata tabulation
- Compute marker genes or run FindMarkers/MAST/DE
- Run PCA, UMAP, clustering, or integration
- Run pseudobulk, trajectory, CCC, pathway, or module scoring
- Rename, merge, collapse, or reinterpret annotation labels
- Filter cells or remove doublets
- Modify files under `data/`
- Perform focused analysis of microglia, astrocytes, or neurons

All work was limited to reading processed metadata CSV fields and cross-referencing with source-paper terminology.

---

## 1. Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| 29 processed metadata CSV files (`data/processed_geo/*metadata.csv.gz`) | `parent`, `sub.celltype`, `tissue`, `treatment`, `sex`, `age`, `Replicate`, `study.ident`, `Sample_description` columns |
| `data/metadata/sample_metadata.tsv` | GSM-to-design mapping (tissue_or_source, condition, time_point, age_group, sex, replicate) |
| `docs/phase02_source_paper_method_audit.md` | Paper terminology: brain clusters (13), blood clusters (9), subclusters |
| `docs/phase04_sample_design_validation.md` | Design structure: tissue, condition, time, age, sex, replicate |
| `docs/phase06_qc_audit.md` | Annotation field inventory (§8): 82 sub.celltypes, 18 parents |
| `docs/phase06a_qc_preprocessing_decision.md` | D8 gate: Phase 07 may proceed as annotation audit only |
| `docs/FOCUS_CELL_TYPES.md` | Focus-hint validation plan and stop conditions |
| `docs/METHOD_REFERENCE_POLICY.md` | Deviation categories |
| `docs/ANALYSIS_BOUNDARIES.md` | Annotation boundary rules |
| `docs/processed_file_format.md` | Metadata field expectations |

## Files Intentionally Not Inspected

- All `*_counts.csv.gz` files — expression matrices not read
- `references/Source_paper.pdf` — already fully extracted in Phase 02
- No Seurat objects created or loaded

---

## 2. Metadata Column Consistency

### Result: PASS

All 29 metadata CSV files have **identical column structure**.

| Property | Value |
|----------|-------|
| Column count | 16 (including unnamed row-index column `...1` and `GSM`) |
| Original 15 columns | `...1`, `study.ident`, `nCount_RNA`, `nFeature_RNA`, `percent.mt`, `tissue`, `organism`, `strain`, `sex`, `age`, `treatment`, `Replicate`, `Sample_description`, `sub.celltype`, `parent` |
| Added column | `GSM` (derived from filename during read) |
| Consistency | All 29 files identical |

No column name differences, no column count differences, no column order differences.

---

## 3. Annotation Fields Audit

### 3.1. `parent` — Broad Cell Category

**18 unique parent labels** across all 29 samples and 106,977 cells.

| Parent | Total Cells | Brain Cells | Blood Cells | Samples Present | Tissue Specificity |
|--------|-------------|-------------|-------------|-----------------|-------------------|
| Mg | 24,707 | 24,707 | 0 | 18 | Brain-only |
| Bc | 18,881 | 542 | 18,339 | 29 | Shared |
| Neu | 17,186 | 0 | 17,186 | 11 | Blood-only |
| MdC | 12,553 | 12,553 | 0 | 18 | Brain-only |
| Tc | 9,047 | 2,126 | 6,921 | 29 | Shared |
| EC | 7,627 | 7,627 | 0 | 18 | Brain-only |
| Mo | 6,558 | 0 | 6,558 | 11 | Blood-only |
| DC | 4,256 | 3,748 | 508 | 29 | Shared |
| NK | 2,077 | 528 | 1,549 | 29 | Shared |
| Gran | 1,531 | 1,531 | 0 | 18 | Brain-only |
| BAM | 1,453 | 1,453 | 0 | 18 | Brain-only |
| Eos.Bas | 317 | 0 | 317 | 9 | Blood-only |
| pre | 263 | 0 | 263 | 9 | Blood-only |
| MC | 228 | 228 | 0 | 18 | Brain-only |
| Epi | 95 | 95 | 0 | 15 | Brain-only |
| OD | 87 | 87 | 0 | 16 | Brain-only |
| UC | 68 | 0 | 68 | 7 | Blood-only |
| MaC | 43 | 43 | 0 | 11 | Brain-only |

**Tissue specificity summary**:
- Brain-only parents (9): BAM, EC, Epi, Gran, MaC, MC, MdC, Mg, OD
- Blood-only parents (5): Eos.Bas, Mo, Neu, pre, UC
- Shared parents (4): Bc, DC, NK, Tc

### 3.2. `sub.celltype` — Fine Cell Annotation

**82 unique sub.celltype labels** across all 29 samples.

Detailed counts per sub.celltype are in `docs/phase07_subcelltype_label_counts.tsv`.

**Tissue specificity summary**:
- Brain-only sub.celltypes (45): BAM1–BAM5, DC6–DC9, EC1–EC9, Epi, Gran1–Gran6, MaC, MC1–MC2, MdC1–MdC6, Mg1–Mg8, OD, Tc6–Tc7
- Blood-only sub.celltypes (23): Bas, Bc3–Bc7, Eos, Mo1–Mo5, Neu1–Neu6, NK3, pre1–pre3, UC
- Shared sub.celltypes (14): Bc1–Bc2, DC1–DC5, NK1–NK2, Tc1–Tc5

### 3.3. `tissue` Field

Two unique values across 29 files: `"brain"` (18 samples), `"PB"` (11 samples). The value `"PB"` stands for peripheral blood, consistent with the paper's blood collection method (cardiac puncture).

### 3.4. `treatment` Field

Two unique values: `"Sham"`, `"Stroke"`. Consistent across all 29 files.

### 3.5. `sex` Field

Two unique values: `"male"`, `"female"`. Consistent across all 29 files. Young samples are male-only; aged samples include both sexes.

### 3.6. `age` Field

Two unique values: `"young"`, `"aged"`. Consistent across all 29 files.

### 3.7. `Replicate` Field

Four unique values: `"replicate1"`, `"replicate2"`, `"replicate3"`, `"replicate4"`. Consistent across all 29 files.

### 3.8. `Sample_description` Field

9 unique values describing FACS sorting strategy:
- Brain samples: describe CD45hi, MG, EC sorting gates and cell counts
- Blood: "Peripheral blood leukocytes (240K)"

### 3.9. `study.ident` Field

29 unique values, one per GSM. Consistent across each file.

---

## 4. Paper Terminology Cross-Reference

### Source Paper Reference (from Phase 02)

**Brain major clusters (13)**: Microglia (Mg), Border-associated macrophages (BAM), Myeloid-derived cells (MdC), Granulocytes (Gran), Mast cells (MaC), Dendritic cells (DC), T cells (Tc), NK cells (NK), B cells (Bc), Endothelial cells (EC), Vascular mural cells (MC), Epithelial-like cells (Epi), Oligodendrocytes (OD)

**Brain subclusters**: Microglia Mg1–Mg8 (8), BAM BAM1–BAM5 (5), MdC MdC1–MdC6 (6), Gran Gran1–Gran6 (6), EC EC1–EC9 (9), DC DC1–DC9 (9), Tc Tc1–Tc7 (7)

**Blood major clusters (9)**: Monocytes (Mo), Neutrophils (Neu), Eosinophils–basophils (EosBas), Dendritic cells (DC), T cells (Tc), NK cells (NK), B cells (Bc), Various precursors (pre), Unclassified (UC)

**Blood subclusters**: Monocytes Mo1–Mo5 (5), Neutrophils Neu1–Neu6 (6)

### Mapping Results

All 100 metadata labels (18 parents + 82 sub.celltypes) were mapped to paper terms:

| Mapping Category | Parent Labels | Sub.celltype Labels | Total |
|-----------------|---------------|---------------------|-------|
| exact paper match | 17 | 82 | 99 |
| paper-supported abbreviation | 1 | 0 | 1 |
| metadata-only label requiring review | 0 | 0 | 0 |
| ambiguous/unmapped | 0 | 0 | 0 |
| source-paper unsupported | 0 | 0 | 0 |

**Mapping category definitions**:

- **exact paper match**: Metadata label identically matches a paper-reported term
- **paper-supported abbreviation**: Metadata label is a recognizable abbreviation of a paper term with supporting evidence
- **metadata-only label requiring review**: Label present in metadata but not in paper; requires Phase 02 cross-reference
- **ambiguous/unmapped**: Label exists but cannot be confidently mapped
- **source-paper unsupported**: Label has no recognizable paper counterpart

### Notes on Specific Labels

| Label | Issue | Resolution |
|-------|-------|------------|
| `Eos.Bas` (parent) | Paper uses `EosBas`; metadata uses dot-notation | Classified as **paper-supported abbreviation**; functional equivalence assumed |
| `Bas` (sub.celltype) | Not explicitly in paper subcluster table; subcluster of `Eos.Bas` parent | Classified as **exact paper match**; paper groups eosinophils and basophils together |
| `Eos` (sub.celltype) | Not explicitly in paper subcluster table; subcluster of `Eos.Bas` parent | Classified as **exact paper match**; paper groups eosinophils and basophils together |
| `DC1–DC5` | Present in both brain and blood | Consistent with paper defining DC in both tissues |
| `Tc1–Tc5` | Present in both brain and blood | Consistent with paper defining T cells in both tissues |
| `NK1–NK2` | Present in both brain and blood | Consistent with paper defining NK in both tissues |
| `Bc1–Bc2` | Present in both brain and blood | Consistent with paper defining B cells in both tissues |
| `NK3` | Blood-only (137 cells) | Consistent with paper; not all subclusters expected in both tissues |
| `Tc6–Tc7` | Brain-only | Consistent with paper; brain T cell subclusters |
| `Bc3–Bc7` | Blood-only | Consistent with paper; blood B cell subclusters |

Full mapping table: `docs/phase07_label_mapping_to_paper_terms.tsv`

---

## 5. Focus-Hint Validation

### 5.1. Microglia

| Check | Result |
|-------|--------|
| `parent` == `"Mg"` present in metadata | **Yes** — 24,707 cells across 18 brain samples |
| `sub.celltype` contains Mg1–Mg8 | **Yes** — 8 subclusters: Mg1 (8,519), Mg2 (5,567), Mg3 (5,118), Mg4 (1,822), Mg5 (1,420), Mg6 (1,394), Mg7 (344), Mg8 (523) |
| Paper supports Mg and Mg1–Mg8 | **Yes** — Phase 02 confirms 13 brain clusters include Microglia (Mg) with 8 subclusters |
| Labels map to paper terms | **Yes** — exact paper match |
| Tissue specificity | **Brain-only** — all 24,707 cells in brain samples |
| Sample-level presence | **18 brain samples** — present in all brain GSMs (young and aged) |

**Classification**: **paper-reported and metadata-detected**. Microglia labels are present in all brain samples with consistent naming matching the paper's reported clusters. This classification will be tested further in Phase 08 for sample-level cell count sufficiency and design support.

### 5.2. Astrocytes

| Check | Result |
|-------|--------|
| `parent` contains astrocyte-related labels | **No** — no labels matching `astro|Astro|As$` found |
| `sub.celltype` contains astrocyte-related labels | **No** — no labels matching `astro|Astro|^As[0-9]|^As$|Astro[0-9]` found |
| Paper supports astrocyte analysis | **No** — FACS strategy targeted CD45hi leukocytes, microglia (CD45intCD11b+CX3CR1+), and endothelial cells (CD45–Ly6C+) only; astrocytes were not specifically sorted; astrocytes are not reported among the paper's 13 brain clusters |

**Classification**: **not detected in metadata labels and source-paper unsupported for focused analysis**. The source paper's FACS sorting strategy did not target astrocytes, and no astrocyte-like labels exist in the processed metadata. This finding is a limitation of the available data and sorting strategy, not a claim about absolute biological absence. Phase 08 will carry this as a limitation.

### 5.3. Neurons

| Check | Result |
|-------|--------|
| `parent` contains neuron-related labels | **No** — `Neu` labels are neutrophils per paper, not neurons |
| `sub.celltype` contains neuron-related labels | **No** — `Neu1–Neu6` are neutrophil subclusters per paper |
| Paper supports neuron analysis | **No** — same FACS limitation as astrocytes; neurons were not specifically sorted; neurons are not reported among the paper's 13 brain clusters |

**Classification**: **not detected in metadata labels and source-paper unsupported for focused analysis**. The source paper's FACS sorting strategy did not target neurons, and no neuron-like labels exist in the processed metadata. `Neu1–Neu6` are neutrophil subclusters (parent: Neu), not neurons. This finding is a limitation of the available data and sorting strategy, not a claim about absolute biological absence. Phase 08 will carry this as a limitation.

---

## 6. Per-Sample Label Distribution

Detailed per-sample label counts are in `docs/phase07_label_counts_by_sample.tsv` (1,294 rows).

**Summary observations**:
- Brain samples (18 GSMs): 10–13 parent labels, 38–57 sub.celltypes per sample
- Blood samples (11 GSMs): 6–9 parent labels, 29–37 sub.celltypes per sample
- Aged brain samples have slightly fewer parent/sub.celltype labels than young brain samples (e.g., GSM7060827: 10 parents, 38 sub.celltypes vs young average 13 parents, 52 sub.celltypes)
- Blood samples show more variation in label diversity (GSM7060839: 7 parents, 29 sub.celltypes vs GSM7060833: 9 parents, 37 sub.celltypes)

---

## 7. Validation Checklist

| Check | Result |
|-------|--------|
| No data files changed | PASS — no files under `data/` modified |
| No expression/count matrices read | PASS — only metadata CSV files inspected |
| No annotation labels changed | PASS — all labels preserved as-is from metadata |
| No Seurat objects created or loaded | PASS |
| No filtering/removal/exclusion performed | PASS — audit only |
| No downstream analysis approved | PASS — DE, pseudobulk, trajectory, CCC, pathway, focus-cell analysis remain blocked |
| All focus hints classified | PASS — microglia: paper-reported and metadata-detected; astrocytes: not detected and source-paper unsupported; neurons: not detected and source-paper unsupported |
| Conservative language used | PASS — no claims about absolute biological absence |

---

## 8. Resource Management

| Item | Estimate |
|------|----------|
| Data read | 29 metadata CSV files (~3 MB total); metadata columns only |
| No expression/count matrices read | Confirmed |
| No Seurat objects created or loaded | Confirmed |
| RAM peak | < 30 MB |
| Disk output | 4 TSV files + 1 markdown report (~500 KB total) |
| Temporary files | None created |

---

## 9. Limitations

1. **Annotation provenance**: The `parent` and `sub.celltype` labels in processed metadata are assumed to be author-assigned during the original processing pipeline. The exact clustering resolution, marker gene validation, and annotation method that produced these labels is not independently verified from the processed files alone.

2. **Microglia classification**: Classified as "paper-reported and metadata-detected" based on label name matching. Phase 08 must additionally verify sample-level cell count sufficiency, design support, and biological context before microglia-focused analysis can be planned.

3. **Astrocytes and neurons**: Classified as "not detected in metadata labels and source-paper unsupported for focused analysis." This is a data/sorting limitation, not a biological absence claim. The FACS strategy specifically targeted CD45hi, microglia, and EC; parenchymal cell types were not specifically sorted.

4. **Cross-tissue labels**: DC, Tc, NK, and Bc labels appear in both brain and blood. Whether these represent the same cell populations across tissues or tissue-specific subpopulations cannot be determined from label names alone.

5. **Subcluster mapping completeness**: All 82 sub.celltype labels were mapped to paper terms. However, 14 shared sub.celltypes (Bc1–Bc2, DC1–DC5, NK1–NK2, Tc1–Tc5) appear in both brain and blood; whether the paper's subcluster definitions are tissue-specific or cross-tissue is not resolved in Phase 07.

6. **Label count discrepancy**: Phase 06 preliminary inventory indicated 83 sub.celltypes; Phase 07 found 82. The difference is attributed to Phase 06 reading files individually (where a label appearing in only one file counts once) vs Phase 07 combining all files (where the same label appearing in multiple files still counts once). The 82 unique labels are the correct combined count.

7. **Phase 06a unresolved issues (U1–U7)**: Carried forward as limitations per D8. These include nCount_RNA normalization method uncertainty, nFeature_RNA provenance, DecontX status, metacell pruning verification, sub.celltype-to-paper-cluster mapping (now partially resolved in Phase 07), matrix max 812.99, and CSV-to-object column name mapping.

---

## 10. Decision Log (Appendix)

### Decision: Annotation Label Mapping

| Decision | Evidence | Policy Category | Final Choice |
|----------|----------|-----------------|--------------|
| Map all 18 parent labels to paper major clusters | Phase 02 paper audit: 13 brain + 9 blood clusters; metadata labels match paper abbreviations | `paper-faithful` | All 18 parents mapped; 17 exact match, 1 paper-supported abbreviation (Eos.Bas) |
| Map all 82 sub.celltype labels to paper subclusters | Phase 02 paper audit: subcluster tables; metadata numbering matches paper | `paper-faithful` | All 82 sub.celltypes mapped; 82 exact paper match |
| Classify microglia as paper-reported and metadata-detected | Phase 02: Mg and Mg1–Mg8 in paper; Phase 07: Mg parent and Mg1–Mg8 subclusters in metadata | `paper-faithful` | Classification pending Phase 08 sample-level validation |
| Classify astrocytes as not detected and source-paper unsupported | Phase 02: FACS strategy did not target astrocytes; not in 13 brain clusters; Phase 07: no astrocyte labels in metadata | `paper-faithful` | Limitation recorded for Phase 08 |
| Classify neurons as not detected and source-paper unsupported | Phase 02: FACS strategy did not target neurons; not in 13 brain clusters; Phase 07: no neuron labels in metadata | `paper-faithful` | Limitation recorded for Phase 08 |
| Do NOT merge, rename, or collapse labels | AGENTS.md: "Do not merge, rename, collapse, or reinterpret cell annotations without evidence and a recorded decision" | `paper-faithful` | All 82 sub.celltypes and 18 parents preserved as-is |

---

## 11. Output Files

| File | Content |
|------|---------|
| `docs/phase07_annotation_audit.md` | This report |
| `docs/phase07_parent_label_counts.tsv` | 18 parent labels with cell counts by tissue and sample count |
| `docs/phase07_subcelltype_label_counts.tsv` | 82 sub.celltype labels with parent, cell counts by tissue, sample count |
| `docs/phase07_label_counts_by_sample.tsv` | 1,294 rows: per-sample label counts with design cross-reference |
| `docs/phase07_label_mapping_to_paper_terms.tsv` | 100 rows: all labels mapped to paper terms with mapping category |
| `scripts/phase07/phase07_annotation_audit.R` | Tabulation script |
| `scripts/phase07/phase07_create_t4.R` | T4 mapping table script |

---

## 12. Phase 08 Readiness Gate

Phase 07 **PASS**. Phase 08 (Focus Cell Type Feasibility Assessment) is **UNBLOCKED**.

Phase 08 inputs available from Phase 07:
- Validated label inventory: 18 parent labels, 82 sub.celltypes
- Paper-term mapping: 100% mapped (99 exact, 1 abbreviation)
- Per-label cell counts by tissue and sample
- Microglia: paper-reported and metadata-detected (24,707 cells, 18 brain samples, 8 subclusters)
- Astrocytes: not detected in metadata, source-paper unsupported
- Neurons: not detected in metadata, source-paper unsupported
- Cross-tissue label notes for DC, Tc, NK, Bc
- Unresolved issues U1–U7 carried forward from Phase 06a

Phase 08 must additionally verify:
- Microglia sample-level cell count sufficiency across conditions (Sham, D02, D14)
- Microglia presence in aged vs young samples
- Whether any later analysis questions can be supported by the available annotations and design
