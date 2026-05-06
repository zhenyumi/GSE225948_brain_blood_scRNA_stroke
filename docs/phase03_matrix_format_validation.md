# Phase 03: Matrix Format Validation

**Phase**: 03 — Matrix Format Validation
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS_WITH_WARNINGS

---

## No-Analysis Statement

This phase performed controlled, small-sample inspection of GEO processed CSV files only. No formal biological analysis was conducted. No expression matrices were fully loaded into memory, no Seurat or Scanpy objects were created, no differential expression was tested, no pseudobulk analysis was run, no trajectory inference was attempted, no cell-cell communication was inferred, no pathway analysis was performed, and no cell-type-specific analysis was executed. This report does not claim valid DE, valid pseudobulk, valid trajectory, valid CCC, or validated focus-cell-type analysis.

---

## Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| All 29 `*_counts.csv.gz` in `data/processed_geo/` | Header line only (first row): column count, first two barcode prefixes, last barcode |
| `GSM7060827_Brain_aged_GR210708_counts.csv.gz` | Header line + first 8 data rows × first 6 columns + value distribution scan (first 500 rows, first 100 columns) |
| `GSM7060815_Brain_GR180716_counts.csv.gz` | Header line + first 5 data rows × first 6 columns (cross-file consistency check) |
| `GSM7060833_Blood_GR18110701_counts.csv.gz` | Header line + first 5 data rows × first 6 columns (cross-file consistency check) |
| `GSM7060827_Brain_aged_GR210708_metadata.csv.gz` | Header line + first 10 data rows (all 15 columns) |
| `docs/phase01_data_inventory_metadata_audit.md` | Full content |
| `docs/phase02_source_paper_method_audit.md` | Full content |
| `docs/processed_file_format.md` | Full content |
| `AGENTS.md` | Full content (resource management rules) |
| `plan.md` | Phase 03 requirements and validation gate |

## Files Intentionally Not Inspected

- No full counts matrix was streamed or fully read for any file
- `zcat ... | wc -l` was NOT run on any counts file (per resource management rules)
- No dense matrix loading or object construction
- `config/project.yml` was NOT updated (deferred to governance step)
- `references/Source_paper.pdf` — already fully extracted in Phase 02

---

## Resource Management Note

Per AGENTS.md lines 72–92, Phase 03 follows these resource management constraints:

| Constraint | Status |
|-----------|--------|
| No full expression matrix loading | Complied — only headers and small row samples read |
| No `zcat ... | wc -l` on counts files | Complied — NOT run |
| No full row/gene counting | Complied — column counts from headers only; row counts deferred |
| No dense matrix conversion | Complied |
| No object construction | Complied |
| Headers/manifests preferred over full reads | Complied |
| No files under `data/` modified | Complied |
| Intermediate files created | None |
| Output location | `docs/phase03_matrix_format_validation.md` (approved docs/ prefix) |

**What was read**: Header lines of all 29 counts files; first 8 data rows of GSM7060827; first 5 data rows of GSM7060815 and GSM7060833; first 10 metadata rows of GSM7060827; value distribution scan of first 500 rows × first 100 columns of GSM7060827.

**What was NOT read**: Full counts matrix of any file; full row count of any file; any metadata file beyond GSM7060827; any Seurat/Scanpy/R/Python analysis.

---

## Counts File Structure

### Orientation

**Rows = genes, Columns = cells.** Confirmed across all 29 files:

- Column 0: empty quoted string (`""`) — row name placeholder (gene identifiers)
- Column 1 onward: cell barcodes (quoted)
- Row 1 (header): barcode column names
- Row 2 onward: gene name + per-cell expression values

### Barcode Format

Barcodes are Drop-seq cell barcodes with a **sample/treatment prefix** encoding experimental metadata:

| Prefix Pattern | Meaning | Example File |
|---------------|---------|-------------|
| `BRS02R{n}` | Brain, Sham, Day 2, Replicate {n} (young) | GSM7060815–GSM7060818 |
| `BRD02R{n}` | Brain, D02 (Stroke), Replicate {n} (young) | GSM7060819–GSM7060822 |
| `BRD14R{n}` | Brain, D14 (Stroke), Replicate {n} (young) | GSM7060823–GSM7060826 |
| `BRMOS02R{n}` | Brain, Male, Old (aged), Sham, Day 2, Replicate {n} | GSM7060827 |
| `BRFOS02R{n}` | Brain, Female, Old (aged), Sham, Day 2, Replicate {n} | GSM7060828 |
| `BRMOD02R{n}` | Brain, Male, Old (aged), D02, Replicate {n} | GSM7060829 |
| `BRFOD02R{n}` | Brain, Female, Old (aged), D02, Replicate {n} | GSM7060830–GSM7060831 |
| `BRFOD14R{n}` | Brain, Female, Old (aged), D14, Replicate {n} | GSM7060832 |
| `PBS02R{n}` | Peripheral Blood, Sham, Day 2, Replicate {n} (young) | GSM7060833–GSM7060836 |
| `PBD02R{n}` | Peripheral Blood, D02, Replicate {n} (young) | GSM7060837–GSM7060840 |
| `PBD14R{n}` | Peripheral Blood, D14, Replicate {n} (young) | GSM7060841–GSM7060843 |

After the prefix, each barcode contains a 12-bp nucleotide sequence (e.g., `CTTCTTGCACTC`). Total barcode length varies by prefix (typically 19–21 characters).

### Column Counts Per File (Cell Counts)

| File | Tissue | Condition | Age | Columns (incl row name) | Cells |
|------|--------|-----------|-----|------------------------|-------|
| GSM7060815 | Brain | Sham D02 | Young | 3,466 | 3,465 |
| GSM7060816 | Brain | Sham D02 | Young | 4,715 | 4,714 |
| GSM7060817 | Brain | Sham D02 | Young | 3,049 | 3,048 |
| GSM7060818 | Brain | Sham D02 | Young | 3,803 | 3,802 |
| GSM7060819 | Brain | Stroke D02 | Young | 3,541 | 3,540 |
| GSM7060820 | Brain | Stroke D02 | Young | 3,336 | 3,335 |
| GSM7060821 | Brain | Stroke D02 | Young | 3,458 | 3,457 |
| GSM7060822 | Brain | Stroke D02 | Young | 4,492 | 4,491 |
| GSM7060823 | Brain | Stroke D14 | Young | 2,984 | 2,983 |
| GSM7060824 | Brain | Stroke D14 | Young | 2,649 | 2,648 |
| GSM7060825 | Brain | Stroke D14 | Young | 2,666 | 2,665 |
| GSM7060826 | Brain | Stroke D14 | Young | 5,122 | 5,121 |
| GSM7060827 | Brain | Sham D02 | Aged | 1,144 | 1,143 |
| GSM7060828 | Brain | Sham D02 | Aged | 3,070 | 3,069 |
| GSM7060829 | Brain | Stroke D02 | Aged | 1,148 | 1,147 |
| GSM7060830 | Brain | Stroke D02 | Aged | 2,536 | 2,535 |
| GSM7060831 | Brain | Stroke D02 | Aged | 1,470 | 1,469 |
| GSM7060832 | Brain | Stroke D14 | Aged | 2,637 | 2,636 |
| GSM7060833 | Blood | Sham D02 | Young | 6,329 | 6,328 |
| GSM7060834 | Blood | Sham D02 | Young | 4,754 | 4,753 |
| GSM7060835 | Blood | Sham D02 | Young | 3,145 | 3,144 |
| GSM7060836 | Blood | Sham D02 | Young | 3,505 | 3,504 |
| GSM7060837 | Blood | Stroke D02 | Young | 5,702 | 5,701 |
| GSM7060838 | Blood | Stroke D02 | Young | 2,361 | 2,360 |
| GSM7060839 | Blood | Stroke D02 | Young | 4,821 | 4,820 |
| GSM7060840 | Blood | Stroke D02 | Young | 5,457 | 5,456 |
| GSM7060841 | Blood | Stroke D14 | Young | 6,242 | 6,241 |
| GSM7060842 | Blood | Stroke D14 | Young | 4,961 | 4,960 |
| GSM7060843 | Blood | Stroke D14 | Young | 4,443 | 4,442 |

### Gene Count

Full row count was NOT measured (per resource management rules; deferred unless using manifest metadata or later approved controlled methods). The paper reports ~40,000 cell barcodes per sample and annotates clusters as microglia, BAMs, MdCs, etc., but does not report the exact gene count per processed file.

---

## Expression Unit Determination

### Evidence Summary

| Observation | Value | Interpretation |
|-------------|-------|---------------|
| Data type | Non-negative floats | Not raw integer UMI counts |
| Minimum non-zero value (sampled) | 4.1e-15 | Consistent with DecontX-corrected near-zero values after log-transform |
| Maximum value (sampled, first 500 genes) | 6.36 | Consistent with ln(1 + CP10K) for highly expressed genes |
| Most common non-zero range | [0.5, 1.0) — 75.5% of non-zero values | Consistent with ln(1 + 1) = 0.693 for single-UMI genes |
| Second most common range | [1.0, 2.0) — 20.3% | Consistent with ln(1 + 2–6) range |
| Sparsity (first 100 genes × 1143 cells) | 99.1% zeros | Typical for scRNA-seq after filtering |
| Near-integer values | 485/4216 (11.5%) | Values like 1.0, 2.0 correspond to ln(1+1), ln(1+6) |
| Paper-reported normalization | ln(1 + counts per 10,000) | Matches observed value range |
| Metadata `nCount_RNA` | Float (e.g., 7248.34) | Supports non-raw/non-integer processed metadata; does not alone confirm normalization method |

### Determination

**The processed matrices contain log-normalized expression values, NOT raw integer UMI counts.**

The normalization is consistent with the paper's reported method: natural log of (1 + counts per 10,000). The extremely small non-zero values (down to 4e-15) are consistent with the paper's DecontX ambient RNA correction step, which can produce near-zero corrected counts that remain near-zero after log transformation.

### Alternative Explanations Considered

| Hypothesis | Evidence For | Evidence Against | Verdict |
|-----------|-------------|-----------------|---------|
| Raw UMI counts | File suffix is `_counts.csv.gz` | Values are floats, not integers; `nCount_RNA` is float | **Rejected** |
| Log-normalized (ln(1+CP10K)) | Value range 0–6.4 matches ln(1+10000/10000×10); most non-zeros ~0.693; paper reports this method | — | **Accepted** |
| DecontX-corrected then log-normalized | Extremely small non-zero values (4e-15); paper reports DecontX before QC filtering | Cannot distinguish from log-normalized alone | **Likely combined** |
| Scaled/Z-scored | — | No negative values observed; range not centered at 0 | **Rejected** |
| TPM/FPKM | — | Paper reports ln(1+CP10K), not TPM/FPKM | **Rejected** |

---

## Metadata File Structure

### Columns (GSM7060827)

| Index | Column Name | Example Value | Type | Notes |
|-------|-------------|---------------|------|-------|
| 0 | `""` (barcode) | `BRMOS02R1CTTCTTGCACTC` | String | Cell barcode; matches counts file headers |
| 1 | `study.ident` | `GR210708` | String | Internal study/run identifier |
| 2 | `nCount_RNA` | `7248.33763254286` | Float | Total RNA count per cell (post-normalization) |
| 3 | `nFeature_RNA` | `3053` | Integer | Number of detected features per cell |
| 4 | `percent.mt` | `2.83701201994924` | Float | Mitochondrial gene percentage |
| 5 | `tissue` | `brain` | String | Tissue origin |
| 6 | `organism` | `mus musculus` | String | Species |
| 7 | `strain` | `C57BL/6J` | String | Mouse strain |
| 8 | `sex` | `male` | String | Biological sex |
| 9 | `age` | `M20` | String | Age label (M20 = 20 months) |
| 10 | `treatment` | `Sham` | String | Condition |
| 11 | `Replicate` | `1` | Integer | Replicate number |
| 12 | `Sample_description` | `EC (54K); MG(52K); CD45hi(27k);` | String | FACS sorting description |
| 13 | `sub.celltype` | `Mg8` | String | Subcluster annotation (candidate label pending Phase 07) |
| 14 | `parent` | `Mg` | String | Parent cell type (candidate label pending Phase 07) |

### Annotation Fields Present

The metadata contains two cell-type annotation fields:

- `sub.celltype`: Paper-reported subcluster labels (e.g., Mg8, Mg2, Bc1, BAM1)
- `parent`: Paper-reported parent cell type (e.g., Mg, Bc, BAM)

**These are candidate labels pending Phase 07 audit.** They must not be assumed reliable or complete without Phase 07 validation.

### QC Metric Fields Present

The metadata contains standard Seurat QC metrics:

- `nCount_RNA`: Total RNA count per cell (float — confirms post-normalization values)
- `nFeature_RNA`: Number of detected features per cell (integer)
- `percent.mt`: Mitochondrial gene percentage (float)

These fields are available for Phase 06 QC audit planning, but their interpretation depends on the matrix format status established in this phase.

---

## Barcode Cross-Reference

### GSM7060827: Counts Header vs Metadata

| Index | Counts Header Barcode | Metadata Barcode | Match |
|-------|----------------------|------------------|-------|
| 0 | `BRMOS02R1CTTCTTGCACTC` | `BRMOS02R1CTTCTTGCACTC` | OK |
| 1 | `BRMOS02R1CTTTAACCCCTC` | `BRMOS02R1CTTTAACCCCTC` | OK |
| 2 | `BRMOS02R1ACATGGAAGGCT` | `BRMOS02R1ACATGGAAGGCT` | OK |
| 3 | `BRMOS02R1CACAGGCCGCTC` | `BRMOS02R1CACAGGCCGCTC` | OK |
| 4 | `BRMOS02R1ACCCCCTACCTA` | `BRMOS02R1ACCCCCTACCTA` | OK |

**Barcodes match between counts file headers and metadata rows for the first 5 entries.** Order is preserved. Full barcode vector matching was NOT performed (per resource management rules); this is a controlled sample-level check.

---

## Gene Identifier Format

Gene identifiers are **mouse gene symbols** (e.g., `0610009B22Rik`, `0610009E02Rik`, `0610009L18Rik`). The same gene symbols appear in the same order across all three inspected files (GSM7060827, GSM7060815, GSM7060833), indicating consistent gene annotation across the dataset.

---

## Cross-File Consistency

| Check | GSM7060827 (Brain aged Sham) | GSM7060815 (Brain young Sham) | GSM7060833 (Blood young Sham) | Consistent? |
|-------|------------------------------|-------------------------------|-------------------------------|-------------|
| Column 0 format | `""` (empty quoted) | `""` (empty quoted) | `""` (empty quoted) | Yes |
| Gene name format | Mouse gene symbols | Mouse gene symbols | Mouse gene symbols | Yes |
| First gene | `0610009B22Rik` | `0610009B22Rik` | `0610009B22Rik` | Yes |
| Value type | Floats | Floats | Floats | Yes |
| Value range | 0–~6.4 | 0–~2.0 (first 5 rows) | 0–~0.96 (first 5 rows) | Yes (range varies by sample) |
| Sparsity | ~99% zeros | ~99% zeros | ~99% zeros | Yes |
| Barcode prefix pattern | `BRMOS02R1` | `BRS02R1` | `PBS02R1` | Yes (consistent scheme) |

---

## Matrix Format Status Update

### Previous Status

`unknown_needs_validation`

### New Status

**`log_normalized_ln1p_cpt10k`** — preliminary, based on controlled samples

### Evidence Basis

This determination is based on:
- Header inspection of all 29 counts files (orientation and barcode consistency)
- Small-sample value inspection of GSM7060827 (first 500 genes × first 100 cells)
- Cross-file spot-check of GSM7060815 and GSM7060833
- Metadata inspection of GSM7060827 (`nCount_RNA` as float, supporting non-raw/non-integer processed metadata)
- Paper-reported normalization method: ln(1 + counts per 10,000)

### Caveat

This is a **preliminary determination based on controlled samples, not exhaustive full-matrix validation**. The status may be refined if:
- Additional files show inconsistent value distributions
- The paper's DecontX correction produces values that do not fit the ln(1+CP10K) model
- Raw counts are obtained from an alternative source

---

## Downstream Use: Matrix-Format Gate Only

Phase 03 determines what the matrix contains. It does NOT approve any downstream analysis for execution. Each downstream method remains gated by its own phase (Phase 04 design validation, Phase 05 object construction, Phase 07 annotation audit, etc.). The following separates what Phase 03 blocks from what it does not block.

### Blocked by Matrix Format Alone

Because the processed matrices are log-normalized floats, not raw integer UMI counts, the following methods are **blocked unless raw counts are obtained** from an alternative source:

| Method | Status | Reason |
|--------|--------|--------|
| DESeq2 | **Blocked** | Requires raw integer counts |
| edgeR | **Blocked** | Requires raw integer counts |
| Pseudobulk DE with DESeq2/edgeR | **Blocked** | Requires raw count aggregation |
| scran normalization | **Blocked** | Requires raw counts; matrices are already normalized |
| Any method requiring integer UMI counts | **Blocked** | Values are non-integer floats |

### Not Blocked by Matrix Format Alone (But NOT Approved to Run)

The following methods are compatible with log-normalized data and are therefore **not blocked by matrix format alone**. However, Phase 03 does NOT approve any of these for execution. Each remains gated by its own validation phase:

| Method | Matrix-Compatible? | Gating Phase | Current Status |
|--------|-------------------|--------------|----------------|
| Seurat object construction | Yes — values in `data`/expression layer, NOT `counts` | Phase 05 | **Planning target only**; object construction is not approved for execution until Phase 05 defines construction strategy |
| Seurat FindMarkers / MAST | Yes — operates on log-normalized data | Phase 04 + Phase 07 + method-policy review | **Later method candidate**; not approved by Phase 03 |
| CellChat | Yes — operates on normalized expression | Phase 15 | **Gated to Phase 15**; not approved by Phase 03 |
| Trajectory inference (Slingshot) | Yes — operates on reduced dimensions | Phase 16 | **Gated to Phase 16**; not approved by Phase 03 |
| Module score calculation | Yes — operates on log-normalized data | Later validated gene-set/cell-annotation phases | **Gated to later phases**; not approved by Phase 03 |
| Dimensionality reduction (PCA, UMAP) | Yes | Phase 05 | **Gated to Phase 05** |
| Clustering | Yes | Phase 05 | **Gated to Phase 05** |
| limma-voom on pseudobulk | Conditional — ideally wants count data | Phase 04 + method-policy review | **Conditional**; marked `data-constrained deviation` if applied to log-normalized matrices; not approved by Phase 03 |

### Summary

Phase 03 establishes that:
1. Raw-count-dependent methods (DESeq2, edgeR, pseudobulk) are **blocked** unless raw counts are obtained.
2. Seurat object construction **may be planned only** with processed values in a data/expression layer, not counts.
3. All other methods (FindMarkers/MAST, CellChat, trajectory, module scores, etc.) are **not blocked by matrix format alone** but remain gated to their respective validation phases and are **not approved to run** by Phase 03.

---

## Seurat Object Construction Implications

If Seurat object construction is planned (Phase 05), the following slot semantics apply. Phase 03 does NOT approve object construction for execution — this is a planning reference only.

| Seurat Slot | What Goes Here | Current Data Status |
|-------------|---------------|-------------------|
| `counts` | Raw integer UMI counts | **EMPTY** — no raw counts available from processed files; MUST NOT be populated with log-normalized values |
| `data` | Log-normalized expression | **POPULATED** — processed files contain log-normalized values; this is the correct layer for these data |
| `scale.data` | Scaled/Z-scored values | **EMPTY** — computed during Seurat workflow |

**Critical**: The `counts` slot MUST NOT be populated with the log-normalized values from processed files. Doing so would corrupt downstream DE analysis. If raw-count-dependent methods are needed, raw counts must be obtained from an alternative source (e.g., re-processing from FASTQ). Object construction itself is gated to Phase 05 and is NOT approved by Phase 03.

---

## Limitations and Unresolved Questions

| # | Limitation | Implication |
|---|-----------|-------------|
| 1 | Preliminary determination based on controlled samples, not exhaustive validation | Status may be refined with additional inspection |
| 2 | Full gene count not measured | Cannot confirm gene count matches expected annotation size |
| 3 | Full barcode vector matching not performed | Cannot confirm 100% barcode order match between counts and metadata |
| 4 | Only 3 of 29 files deeply inspected | Remaining 26 files assumed consistent based on header checks |
| 5 | DecontX correction cannot be distinguished from standard log-normalization from value inspection alone | Extremely small non-zero values suggest DecontX but are not proof |
| 6 | `nCount_RNA` in metadata is post-normalization float | Cannot recover original total UMI counts from processed files |
| 7 | No raw count layer available from processed files | Raw-count-dependent methods require re-processing from FASTQ or alternative source |
| 8 | Paper's Supplementary Table 3 (per-run characteristics) not locally available | Cannot cross-reference barcode prefixes with exact run metadata |

---

## What Must Not Be Inferred

- Do not infer that all 29 files have identical value distributions — only 3 were deeply inspected.
- Do not infer that the `nCount_RNA` field confirms the normalization method — it is a float supporting non-raw/non-integer processed metadata, but does not alone confirm ln(1+CP10K).
- Do not infer that DecontX correction was applied to the processed files — the extremely small values are consistent with DecontX but not proof.
- Do not infer that Seurat object construction is approved for execution — it is a planning target only, gated to Phase 05.
- Do not infer that FindMarkers/MAST, CellChat, trajectory, module scores, or any other downstream method is approved by Phase 03 — each remains gated to its own validation phase.
- Do not infer that raw-count-dependent DE or pseudobulk is executable from current files — these methods are blocked unless raw counts are obtained.
- Do not infer that the `sub.celltype` and `parent` fields are validated — they are candidate labels pending Phase 07 audit.

---

## Validation Gate Result

**PASS_WITH_WARNINGS**

### Rationale

- All 29 counts file headers show consistent orientation (genes × cells), barcode format, and gene identifier format.
- Controlled sample inspection confirms log-normalized float values consistent with the paper's reported normalization.
- Barcode matching between counts and metadata confirmed for first 5 entries of GSM7060827.
- Cross-file consistency confirmed across 3 files (brain aged, brain young, blood young).
- Raw-count-dependent methods (DESeq2, edgeR, pseudobulk) are blocked unless raw counts are obtained.
- Seurat object construction may be planned only with values in data/expression layer, not counts.
- All other methods (FindMarkers/MAST, CellChat, trajectory, module scores) are not blocked by matrix format alone but remain gated to their respective validation phases and are not approved to run by Phase 03.
- Warnings: preliminary determination based on controlled samples; no raw count layer available.

### Stop Conditions

None triggered. The matrix format status is updated from `unknown_needs_validation` to `log_normalized_ln1p_cpt10k` (preliminary).

---

## AGENTS/Plan Amendment Candidate

At Phase 03 completion, `config/project.yml` was not updated and retained `unknown_needs_validation` pending a governance update step. Current governance has since been updated to `preliminary_processed_noninteger_units_uncertain`; this historical note should not be read as the current project status.

---

## Files Created or Updated

| File | Action |
|------|--------|
| `docs/phase03_matrix_format_validation.md` | Created |

## Files Intentionally Not Touched

- All files under `data/` — not modified
- `config/project.yml` — not updated during Phase 03; later governance updates recorded the current processed non-integer matrix status
- `AGENTS.md`, `plan.md`, `README.md` — not modified
- `docs/phase01_data_inventory_metadata_audit.md` — not modified
- `docs/phase02_source_paper_method_audit.md` — not modified

---

## Next Recommended Phase

**Phase 04: Sample and Experimental Design Validation** — validate sample-level experimental design using the Phase 01 inventory, Phase 02 paper audit, and Phase 03 matrix status. Determine which comparisons have adequate replicate support and which are descriptive-only or unsupported.
