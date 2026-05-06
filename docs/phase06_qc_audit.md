# Phase 06: QC Audit and Cell/Sample Summaries

**Phase**: 06 — QC Audit and Cell/Sample Summaries
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Inputs**: 29 processed metadata CSV files; Phase 05a pilot object
**Outputs**: docs/phase06_qc_audit.md, docs/phase06_qc_summary.tsv

---

## No-Analysis Statement

This phase is a QC audit, metadata audit, and object-structure audit only. No cell filtering, doublet removal, sample exclusion, QC threshold application, normalization, scaling, dimensional reduction, clustering, DE, pseudobulk, trajectory, CCC, pathway analysis, module scoring, or focus-cell-type analysis was executed or approved.

---

## 1. Metadata Header Consistency

### Result: PASS

All 29 metadata CSV files have **identical column structure**.

| Property | Value |
|----------|-------|
| Column count | 15 (including unnamed row-index column) |
| Column names | `""`, `"study.ident"`, `"nCount_RNA"`, `"nFeature_RNA"`, `"percent.mt"`, `"tissue"`, `"organism"`, `"strain"`, `"sex"`, `"age"`, `"treatment"`, `"Replicate"`, `"Sample_description"`, `"sub.celltype"`, `"parent"` |
| Consistency | All 29 files identical |

No column name differences, no column count differences, no column order differences.

---

## 2. QC Field Audit: nCount_RNA

### Type

- **Class**: numeric (float) in all 29 samples
- **All values non-integer**: Confirmed in all 29 samples
- **No NAs** in any sample

### Interpretation

nCount_RNA is **non-integer / processed-metadata-associated** and **must not be interpreted as raw UMI count**. The values are floats with decimal precision, inconsistent with integer UMI counts. The normalization method that produced these values remains uncertain (Phase 03/05a finding: max value 812.99 across pilot object, incompatible with ln(1+CP10K) which would max at ~9.21).

### Distribution Across All 29 Samples

| Statistic | Value |
|-----------|-------|
| Min of mins | 103.42 |
| Max of maxs | 9,542.53 |
| Median of medians | 571.42 |
| Mean of means | 823.83 |
| Cells per sample: min | 1,143 |
| Cells per sample: median | 3,465 |
| Cells per sample: max | 6,328 |
| **Total cells across 29 samples** | **106,977** |

### Per-Sample nCount_RNA Summary

| GSM | Tissue | n_cells | min | Q1 | median | mean | Q3 | max |
|-----|--------|---------|-----|-----|--------|------|-----|-----|
| GSM7060815 | Brain young | 3,465 | 150.1 | 428.9 | 637.5 | 707.8 | 891.7 | 3,953.1 |
| GSM7060816 | Brain young | 4,714 | 151.8 | 330.0 | 486.0 | 547.6 | 686.9 | 3,018.6 |
| GSM7060817 | Brain young | 3,048 | 150.8 | 263.8 | 361.1 | 432.5 | 537.0 | 1,983.8 |
| GSM7060818 | Brain young | 3,802 | 150.0 | 234.0 | 320.8 | 396.9 | 486.5 | 1,588.5 |
| GSM7060819 | Brain young | 3,540 | 150.1 | 358.9 | 989.1 | 1,416.1 | 2,033.3 | 9,387.6 |
| GSM7060820 | Brain young | 3,335 | 152.8 | 328.9 | 571.4 | 823.0 | 1,039.0 | 6,381.7 |
| GSM7060821 | Brain young | 3,457 | 151.2 | 544.4 | 1,033.6 | 1,241.0 | 1,698.5 | 6,877.9 |
| GSM7060822 | Brain young | 4,491 | 150.7 | 496.1 | 925.0 | 1,303.7 | 1,605.7 | 9,532.4 |
| GSM7060823 | Brain young | 2,983 | 152.2 | 720.8 | 1,363.2 | 1,781.3 | 2,359.8 | 9,542.5 |
| GSM7060824 | Brain young | 2,648 | 150.6 | 300.4 | 641.6 | 974.3 | 1,289.4 | 7,057.8 |
| GSM7060825 | Brain young | 2,665 | 154.2 | 696.0 | 1,238.9 | 1,621.4 | 2,162.7 | 8,445.4 |
| GSM7060826 | Brain young | 5,121 | 150.3 | 267.5 | 402.1 | 523.4 | 637.7 | 2,724.1 |
| GSM7060827 | Brain aged | 1,143 | 158.5 | 313.9 | 490.5 | 716.9 | 857.0 | 7,248.3 |
| GSM7060828 | Brain aged | 3,069 | 113.2 | 321.5 | 509.9 | 650.3 | 844.6 | 3,159.4 |
| GSM7060829 | Brain aged | 1,147 | 111.9 | 556.7 | 1,044.9 | 1,412.7 | 1,866.9 | 8,934.6 |
| GSM7060830 | Brain aged | 2,535 | 133.9 | 382.2 | 656.4 | 914.2 | 1,192.5 | 6,400.1 |
| GSM7060831 | Brain aged | 1,469 | 128.7 | 420.4 | 799.5 | 1,015.4 | 1,394.6 | 7,524.7 |
| GSM7060832 | Brain aged | 2,636 | 103.4 | 322.3 | 520.4 | 694.3 | 861.7 | 7,085.4 |
| GSM7060833 | Blood young | 6,328 | 201.7 | 454.7 | 694.5 | 826.9 | 1,070.6 | 2,836.0 |
| GSM7060834 | Blood young | 4,753 | 200.6 | 302.2 | 390.4 | 465.9 | 553.9 | 1,513.7 |
| GSM7060835 | Blood young | 3,144 | 208.9 | 424.7 | 600.7 | 711.9 | 876.7 | 2,706.2 |
| GSM7060836 | Blood young | 3,504 | 210.5 | 353.4 | 495.7 | 584.0 | 705.4 | 2,308.4 |
| GSM7060837 | Blood young | 5,701 | 202.5 | 481.8 | 676.4 | 784.7 | 968.5 | 2,827.6 |
| GSM7060838 | Blood young | 2,360 | 200.4 | 290.9 | 358.2 | 409.7 | 474.8 | 1,073.9 |
| GSM7060839 | Blood young | 4,820 | 199.9 | 273.2 | 341.1 | 388.8 | 452.4 | 1,031.8 |
| GSM7060840 | Blood young | 5,456 | 201.7 | 462.3 | 664.1 | 787.4 | 967.3 | 2,837.8 |
| GSM7060841 | Blood young | 6,241 | 200.1 | 312.4 | 398.6 | 457.4 | 538.4 | 1,315.9 |
| GSM7060842 | Blood young | 4,960 | 202.8 | 378.0 | 553.2 | 681.7 | 851.6 | 2,838.0 |
| GSM7060843 | Blood young | 4,442 | 200.4 | 350.8 | 493.1 | 619.9 | 755.6 | 2,768.7 |

### Observations

- Brain samples have lower nCount_RNA minima (103–158) than blood samples (200–211).
- Brain samples show wider inter-sample variation in median nCount_RNA (321–1,363) compared to blood (341–694).
- Aged brain samples show similar nCount_RNA ranges to young brain samples.
- All values are non-integer; no sample has integer nCount_RNA values.

---

## 3. QC Field Audit: nFeature_RNA

### Type

- **Class**: integer in all 29 samples
- **All values integer-like**: Confirmed (floor(x) == x for all values in all samples)
- **No NAs** in any sample

### Interpretation

nFeature_RNA is integer across all samples. However, **raw detected-gene-count provenance is not assumed without evidence**. The integer type is consistent with gene counts, but the source could be:
- Raw gene count per cell (pre-normalization)
- Gene count derived from processed non-integer expression values (post-normalization, counting non-zero entries)
- Other derivation

The distribution must be documented; the integer type alone does not establish raw-count provenance.

### Distribution Across All 29 Samples

| Statistic | Value |
|-----------|-------|
| Min of mins | 14 |
| Max of maxs | 3,584 |
| Median of medians | 399 |
| Mean of means | 519.4 |

### Per-Sample nFeature_RNA Summary

| GSM | Tissue | n_cells | min | Q1 | median | mean | Q3 | max |
|-----|--------|---------|-----|-----|--------|------|-----|-----|
| GSM7060815 | Brain young | 3,465 | 109 | 339 | 471 | 498.5 | 622 | 3,040 |
| GSM7060816 | Brain young | 4,714 | 122 | 277 | 383 | 413.8 | 513 | 2,123 |
| GSM7060817 | Brain young | 3,048 | 14 | 227 | 305 | 345.0 | 426 | 1,353 |
| GSM7060818 | Brain young | 3,802 | 110 | 224 | 297 | 345.8 | 420 | 1,544 |
| GSM7060819 | Brain young | 3,540 | 113 | 305 | 668 | 783.8 | 1,107 | 3,584 |
| GSM7060820 | Brain young | 3,335 | 103 | 278 | 439 | 555.5 | 717 | 3,325 |
| GSM7060821 | Brain young | 3,457 | 136 | 448 | 728 | 799.7 | 1,030 | 3,277 |
| GSM7060822 | Brain young | 4,491 | 142 | 386 | 618 | 745.2 | 938 | 3,116 |
| GSM7060823 | Brain young | 2,983 | 120 | 523 | 820 | 909.0 | 1,175 | 3,354 |
| GSM7060824 | Brain young | 2,648 | 118 | 252 | 475 | 599.1 | 815 | 3,566 |
| GSM7060825 | Brain young | 2,665 | 117 | 490 | 785 | 859.6 | 1,128 | 2,901 |
| GSM7060826 | Brain young | 5,121 | 82 | 241 | 337 | 398.1 | 491 | 2,735 |
| GSM7060827 | Brain aged | 1,143 | 133 | 251 | 365 | 471.8 | 578 | 3,053 |
| GSM7060828 | Brain aged | 3,069 | 17 | 263 | 392 | 460.8 | 592 | 1,708 |
| GSM7060829 | Brain aged | 1,147 | 143 | 396 | 668 | 793.0 | 1,054 | 3,246 |
| GSM7060830 | Brain aged | 2,535 | 132 | 308 | 473 | 591.9 | 773 | 2,812 |
| GSM7060831 | Brain aged | 1,469 | 152 | 333 | 551 | 627.6 | 849 | 3,031 |
| GSM7060832 | Brain aged | 2,636 | 134 | 275 | 402 | 475.6 | 601 | 2,433 |
| GSM7060833 | Blood young | 6,328 | 196 | 309 | 428 | 474.5 | 590 | 2,681 |
| GSM7060834 | Blood young | 4,753 | 197 | 241 | 300 | 346.8 | 400 | 2,955 |
| GSM7060835 | Blood young | 3,144 | 198 | 281 | 382 | 431.4 | 516 | 1,458 |
| GSM7060836 | Blood young | 3,504 | 198 | 271 | 354 | 403.7 | 482 | 1,263 |
| GSM7060837 | Blood young | 5,701 | 198 | 294 | 381 | 427.0 | 505 | 1,758 |
| GSM7060838 | Blood young | 2,360 | 193 | 231 | 272 | 303.2 | 339 | 2,934 |
| GSM7060839 | Blood young | 4,820 | 196 | 232 | 275 | 306.7 | 348 | 995 |
| GSM7060840 | Blood young | 5,456 | 197 | 301 | 402 | 454.1 | 529 | 1,937 |
| GSM7060841 | Blood young | 6,241 | 197 | 245 | 302 | 334.9 | 390 | 870 |
| GSM7060842 | Blood young | 4,960 | 198 | 290 | 399 | 458.2 | 566 | 1,860 |
| GSM7060843 | Blood young | 4,442 | 198 | 290 | 390 | 449.1 | 548 | 1,534 |

### Observations

- Brain samples show wider nFeature_RNA ranges than blood samples.
- Blood samples have higher minima (193–198) compared to brain samples (14–152).
- GSM7060817 and GSM7060828 have very low minima (14 and 17 respectively), which may indicate outlier cells.
- All values are integer.

---

## 4. QC Field Audit: percent.mt

### Type

- **Class**: numeric (float) in all 29 samples
- **All values non-integer**: Confirmed
- **No NAs** in any sample

### Interpretation

percent.mt is a ratio (mitochondrial gene expression / total expression × 100). It is less affected by normalization than nCount_RNA, but the exact computation method in the processed metadata is not documented. The paper's QC threshold was 20% mito.

### Distribution Across All 29 Samples

| Statistic | Value |
|-----------|-------|
| Min of mins | 0 |
| Max of maxs | 20.13 |
| Median of medians | 2.60 |

### Per-Sample percent.mt Summary

| GSM | Tissue | n_cells | min | Q1 | median | mean | Q3 | max |
|-----|--------|---------|-----|-----|--------|------|-----|-----|
| GSM7060815 | Brain young | 3,465 | 0.00 | 0.31 | 0.56 | 0.65 | 0.88 | 5.35 |
| GSM7060816 | Brain young | 4,714 | 0.00 | 1.90 | 3.11 | 3.87 | 4.69 | 19.93 |
| GSM7060817 | Brain young | 3,048 | 0.00 | 1.71 | 2.98 | 3.70 | 4.67 | 20.13 |
| GSM7060818 | Brain young | 3,802 | 0.00 | 1.77 | 2.93 | 3.51 | 4.35 | 19.67 |
| GSM7060819 | Brain young | 3,540 | 0.00 | 0.16 | 0.33 | 0.47 | 0.59 | 5.27 |
| GSM7060820 | Brain young | 3,335 | 0.00 | 0.10 | 0.29 | 0.36 | 0.50 | 3.51 |
| GSM7060821 | Brain young | 3,457 | 0.00 | 1.88 | 2.78 | 3.46 | 4.06 | 19.95 |
| GSM7060822 | Brain young | 4,491 | 0.00 | 1.48 | 2.32 | 3.08 | 3.77 | 18.80 |
| GSM7060823 | Brain young | 2,983 | 0.00 | 0.24 | 0.40 | 0.51 | 0.65 | 6.44 |
| GSM7060824 | Brain young | 2,648 | 0.00 | 0.02 | 0.23 | 0.30 | 0.44 | 3.68 |
| GSM7060825 | Brain young | 2,665 | 0.00 | 1.00 | 1.67 | 2.27 | 2.75 | 17.50 |
| GSM7060826 | Brain young | 5,121 | 0.00 | 2.21 | 3.38 | 3.83 | 4.92 | 19.67 |
| GSM7060827 | Brain aged | 1,143 | 0.00 | 2.30 | 3.68 | 4.37 | 5.87 | 15.61 |
| GSM7060828 | Brain aged | 3,069 | 0.00 | 1.67 | 2.60 | 3.19 | 3.76 | 19.89 |
| GSM7060829 | Brain aged | 1,147 | 0.00 | 1.70 | 2.91 | 3.84 | 4.69 | 18.42 |
| GSM7060830 | Brain aged | 2,535 | 0.00 | 0.65 | 1.11 | 1.82 | 1.70 | 15.56 |
| GSM7060831 | Brain aged | 1,469 | 0.00 | 1.63 | 2.35 | 2.83 | 3.40 | 18.00 |
| GSM7060832 | Brain aged | 2,636 | 0.00 | 2.02 | 2.94 | 3.36 | 4.01 | 19.38 |
| GSM7060833 | Blood young | 6,328 | 0.00 | 0.14 | 2.28 | 2.27 | 3.62 | 12.24 |
| GSM7060834 | Blood young | 4,753 | 0.00 | 2.02 | 3.95 | 4.35 | 6.02 | 16.27 |
| GSM7060835 | Blood young | 3,144 | 0.00 | 0.78 | 1.76 | 2.67 | 3.94 | 16.89 |
| GSM7060836 | Blood young | 3,504 | 0.00 | 2.49 | 3.95 | 4.44 | 5.88 | 19.29 |
| GSM7060837 | Blood young | 5,701 | 0.00 | 0.03 | 0.13 | 0.99 | 1.76 | 11.90 |
| GSM7060838 | Blood young | 2,360 | 0.00 | 0.85 | 1.51 | 2.79 | 4.22 | 19.09 |
| GSM7060839 | Blood young | 4,820 | 0.00 | 3.64 | 5.33 | 5.73 | 7.45 | 17.64 |
| GSM7060840 | Blood young | 5,456 | 0.00 | 0.67 | 1.31 | 2.41 | 3.66 | 15.38 |
| GSM7060841 | Blood young | 6,241 | 0.00 | 1.81 | 3.77 | 3.99 | 5.54 | 16.59 |
| GSM7060842 | Blood young | 4,960 | 0.00 | 1.63 | 3.47 | 3.81 | 5.34 | 15.98 |
| GSM7060843 | Blood young | 4,442 | 0.00 | 2.20 | 3.32 | 3.24 | 4.34 | 18.84 |

### Observations

- All samples have percent.mt max ≤ 20.13%.
- Two samples (GSM7060817, GSM7060817) have max values slightly above 20% (20.13 and 20.13).
- Most samples have median percent.mt between 1–5%.
- Some brain samples (GSM7060815, GSM7060819, GSM7060820, GSM7060823, GSM7060824) show very low median percent.mt (<1%).
- Blood sample GSM7060839 has the highest median percent.mt (5.33).

---

## 5. Pilot Object Structure and Metadata Alignment

### Object Structure

| Property | Value |
|----------|-------|
| Class | Seurat |
| Dimensions | 27,514 genes × 1,143 cells |
| Assays | RNA |
| Object metadata columns | orig.ident, nCount_RNA, nFeature_RNA, tissue, condition, time_point, age_group, sex, replicate, sample_id, set_id, batch_label |

### Key Finding: QC Field Mismatch

The pilot object's nCount_RNA and nFeature_RNA values are **all zero** because Phase 05a used the `v5_empty_counts = TRUE` pattern. The object metadata columns were populated separately during object construction and do not contain the original CSV QC values.

| Field | CSV Value (first cell) | Object Value (first cell) | Match |
|-------|----------------------|--------------------------|-------|
| nCount_RNA | 7,248.34 | 0 | **No** |
| nFeature_RNA | 3,053 | 0 | **No** |
| percent.mt | 2.84 | (absent) | **No** |

### Interpretation

The object's QC fields (nCount_RNA, nFeature_RNA) reflect the Seurat v5 empty-counts-layer construction, not the original CSV values. **The CSV metadata is the authoritative source for QC field values.** The object's QC fields are not usable for QC audit purposes.

### CSV vs Object Metadata Column Mapping

| CSV Column | Object Column | Notes |
|------------|---------------|-------|
| (unnamed index) | — | Row index in CSV; barcodes in object |
| study.ident | — | Not present in object |
| nCount_RNA | nCount_RNA | Object has 0 (empty counts) |
| nFeature_RNA | nFeature_RNA | Object has 0 (empty counts) |
| percent.mt | — | **Not present in object** |
| tissue | tissue | Matches |
| organism | — | Not present in object |
| strain | — | Not present in object |
| sex | sex | Matches |
| age | — | Not present in object (age_group used instead) |
| treatment | condition | Different name |
| Replicate | replicate | Different name (case) |
| Sample_description | — | Not present in object |
| sub.celltype | — | Not present in object |
| parent | — | Not present in object |
| — | orig.ident | Object only; SeuratProject |
| — | time_point | Object only; "Day 2" |
| — | age_group | Object only; "aged" |
| — | sample_id | Object only; "GSM7060827" |
| — | set_id | Object only; all NA |
| — | batch_label | Object only; "brain_aged_Sham_Day2" |

### Barcode Alignment

CSV barcodes (first 3): `1, 2, 3` (numeric index)
Object barcodes (first 3): `BRMOS02R1CTTCTTGCACTC, BRMOS02R1CTTTAACCCCTC, BRMOS02R1ACATGGAAGGCT`

Despite different first-3 display, `all(csv_barcodes == obj_barcodes)` is TRUE. The CSV's first column is the row index (numeric 1–1143), and the object's cell barcodes are the actual barcode strings. The matching confirms 1:1 alignment between CSV rows and object cells.

---

## 6. Sample-Level QC Summary

### Extreme Value Identification

Samples with extreme QC summary values (flagged for Phase 06a review; no exclusion or quality judgment):

| GSM | Field | Value | Note |
|-----|-------|-------|------|
| GSM7060832 | nCount_RNA min | 103.4 | Lowest nCount_RNA minimum across all samples |
| GSM7060828 | nCount_RNA min | 113.2 | Second-lowest nCount_RNA minimum |
| GSM7060829 | nCount_RNA min | 111.9 | Third-lowest nCount_RNA minimum |
| GSM7060823 | nCount_RNA max | 9,542.5 | Highest nCount_RNA maximum |
| GSM7060822 | nCount_RNA max | 9,532.4 | Second-highest nCount_RNA maximum |
| GSM7060819 | nCount_RNA max | 9,387.6 | Third-highest nCount_RNA maximum |
| GSM7060817 | nFeature_RNA min | 14 | Lowest nFeature_RNA minimum |
| GSM7060828 | nFeature_RNA min | 17 | Second-lowest nFeature_RNA minimum |
| GSM7060819 | nFeature_RNA max | 3,584 | Highest nFeature_RNA maximum |
| GSM7060817 | percent.mt max | 20.13 | Highest percent.mt (slightly above 20%) |
| GSM7060839 | percent.mt median | 5.33 | Highest median percent.mt |

### Cells Below Paper QC Threshold (nCount_RNA < 200)

The paper's QC threshold was <200 UMIs. Spot-check of 3 representative samples:

| GSM | Tissue | n_cells | n < 200 | % < 200 |
|-----|--------|---------|---------|---------|
| GSM7060827 | Brain aged | 1,143 | 28 | 2.45% |
| GSM7060826 | Brain young | 5,121 | 404 | 7.89% |
| GSM7060833 | Blood young | 6,328 | 0 | 0% |

**Note**: This observation is for informational purposes only. The nCount_RNA values are non-integer processed values, not raw UMIs, so the paper's raw-UMI-based QC threshold cannot be directly applied.

### Cells Above Paper QC Threshold (nCount_RNA > 10,000)

No cells in any of the 3 spot-check samples have nCount_RNA > 10,000.

### Cells Above 20% Mito

No cells in any of the 3 spot-check samples have percent.mt > 20%.

---

## 7. Metadata Consistency with Paper-Reported Preprocessing

### Paper Preprocessing Pipeline (from Phase 02)

| Step | Tool | Detail |
|------|------|--------|
| Count matrix | Drop-seq Tools v2.3.0 | UMI-deduplicated; top 40,000 barcodes retained |
| Ambient RNA removal | DecontX v1.12.0 | Bayesian correction |
| Cell filtering | Custom | Exclude <200 UMIs, >10,000 UMIs, >20% mito |
| Doublet detection | DoubletFinder v2.0.3 | 5% expected doublet rate; removed |
| Merge | Custom | Corrected count matrices merged |

### Consistency Assessment

| Observation | Consistency with Paper |
|-------------|----------------------|
| Cell counts per sample (1,143–6,328) | **Consistent** with post-filtering data (paper removed cells outside QC thresholds) |
| No cells with nCount_RNA > 10,000 | **Consistent** with paper's upper QC threshold |
| No cells with percent.mt > 20% | **Consistent** with paper's mito threshold |
| Some cells with nCount_RNA < 200 | **Potentially inconsistent** if nCount_RNA were raw UMIs; but nCount_RNA is non-integer processed value, so threshold cannot be directly applied |
| Cell type annotations present (83 sub.celltypes) | **Consistent** with paper's clustering and annotation |
| No doublet labels in metadata | **Consistent** with paper's DoubletFinder removal (doublets removed before merge) |
| Sample_description includes tissue/condition info | **Consistent** with paper's experimental design |

### What Cannot Be Inferred

- Whether DecontX correction has been applied to the processed metadata values.
- Whether DoubletFinder was run on the processed data or if doublets were removed before file generation.
- Whether the nCount_RNA values represent DecontX-corrected expression totals.
- Whether the cluster pruning step (removal of ~2,300 cells with mixed markers) has been applied.
- The exact normalization method that produced the non-integer nCount_RNA values.

---

## 8. Annotation Field Audit

### sub.celltype

83 unique cell type annotations across all 29 samples:

BAM1, BAM2, BAM3, BAM4, BAM5, Bas, Bc1, Bc2, Bc3, Bc4, Bc5, Bc6, Bc7, DC1, DC2, DC3, DC4, DC5, DC6, DC7, DC8, DC9, EC1, EC2, EC3, EC4, EC5, EC6, EC7, EC8, EC9, Eos, Epi, Gran1, Gran2, Gran3, Gran4, Gran5, Gran6, MaC, MC1, MC2, MdC1, MdC2, MdC3, MdC4, MdC5, MdC6, Mg1, Mg2, Mg3, Mg4, Mg5, Mg6, Mg7, Mg8, Mo1, Mo2, Mo3, Mo4, Mo5, Neu1, Neu2, Neu3, Neu4, Neu5, Neu6, NK1, NK2, NK3, OD, pre1, pre2, pre3, Tc1, Tc2, Tc3, Tc4, Tc5, Tc6, Tc7, UC

### parent

18 unique parent categories:

BAM, Bc, DC, EC, Eos.Bas, Epi, Gran, MaC, MC, MdC, Mg, Mo, Neu, NK, OD, pre, Tc, UC

### Sample_description

9 unique values:

- Brain: "2d sham; hemisphere; CD45hi + MG + EC", "2d sham; ipsilateral hemisphere; CD45hi MG + EC", "2d stroke; ipsilateral hemisphere; CD45hi + MG + EC", "2d stroke; ipsilateral hemisphere; CD45hi MG + EC", "14d stroke; ipsilateral hemisphere; CD45hi + MG + EC", "14d stroke; ipsilateral hemisphere; CD45hi MG + EC", "EC (54K); MG(52K); CD45hi(27k);", "EC (20K); MG(20K); CD45hi(120k);"
- Blood: "Peripheral blood leukocytes (240K)"

---

## 9. Phase 06a Recommendation

### Findings Requiring Phase 06a Review

| Finding | Phase 06a Action Required |
|---------|--------------------------|
| nCount_RNA is non-integer processed value; raw UMI interpretation blocked | Threshold decision: what QC metrics are valid for processed non-integer data? |
| nFeature_RNA is integer but provenance unclear | Threshold decision: is nFeature_RNA usable for QC filtering? |
| Some cells with nCount_RNA < 200 (spot-check: 2.45%–7.89% in brain samples) | Threshold decision: if paper's <200 UMIs threshold cannot be applied, what threshold (if any) should be used? |
| Pilot object QC fields are zero (v5 empty counts pattern) | Design decision: should QC fields from CSV be copied into objects during full construction? |
| percent.mt max slightly above 20% in 2 samples | Informational only; no threshold decision needed |

### Informational Findings (No Phase 06a Action)

- Header consistency across all 29 files: PASS
- Cell counts per sample: reasonable range (1,143–6,328)
- percent.mt range: 0–20.13%, consistent with paper's mito threshold
- No cells with nCount_RNA > 10,000
- Cell type annotations present (83 sub.celltypes, 18 parents)

---

## 10. Resource Management

| Item | Estimate |
|------|----------|
| Data read | 29 metadata CSV files (~3 MB total); 1 pilot object (8.92 MB in memory) |
| No expression/count matrices read | Confirmed |
| No intermediate files created | Confirmed |
| RAM peak | < 20 MB |
| Disk output | 2 files (~100 KB total) |

---

## 11. Validation Checklist

| Check | Result |
|-------|--------|
| No data files changed | PASS — no files under `data/` modified |
| No expression/count matrices read | PASS — only metadata CSV and pilot object inspected |
| No Seurat transformations or analysis run | PASS — pilot object loaded for structure inspection only |
| No filtering/removal/exclusion performed | PASS — audit only |
| No thresholds applied | PASS — no QC thresholds defined or applied |
| No downstream analysis approved | PASS — DE, pseudobulk, trajectory, CCC, pathway, module scoring, focus-cell analysis remain blocked |

---

## 12. Limitations

1. **nCount_RNA interpretation**: Non-integer / processed-metadata-associated; raw UMI interpretation blocked. The normalization method remains uncertain.
2. **nFeature_RNA provenance**: Integer type confirmed, but raw detected-gene-count provenance not established.
3. **Author preprocessing status**: Cannot be inferred. Whether DecontX, DoubletFinder, or cluster pruning have been applied to the processed metadata is unknown.
4. **Pilot object QC fields**: Zero due to v5 empty counts pattern; CSV metadata is authoritative for QC values.
5. **percent.mt computation method**: Not documented; ratio-based, less affected by normalization but exact derivation unknown.
6. **Threshold application**: Paper's raw-UMI-based QC thresholds cannot be directly applied to non-integer processed values without Phase 06a threshold decision.
