# Sample Unit and Replicate Reference

**Date**: 2026-05-04
**Status**: Canonical terminology for all downstream reports, figures, prompts, and interpretation notes.

---

## Purpose

This document fixes the project-wide meaning of `sample`, `replicate`, `n`, `GSM`, and `mouse` for GSE225948. Use this wording whenever presenting sample-level summaries, per-sample plots, Cd47 expression distributions, or differential-expression limitations.

---

## Evidence Checked

| Evidence source | Relevant support |
|---|---|
| `references/Source_paper.pdf` | Methods report brain pooling as 4-5 hemispheres per experiment, blood pooling as blood from two mice per experiment, Drop-seq processing, and replicate experiments grouped into four sets. |
| GEO Series `GSE225948` | Lists 29 GEO Samples: 12 young brain, 6 aged brain, and 11 young peripheral blood samples. |
| Representative GEO Samples `GSM7060815`, `GSM7060833` | Each GSM is a GEO Sample with one SRA relation and one processed count CSV plus one processed metadata CSV. Extraction protocol states brain and blood pooling rules. |
| `data/metadata/sample_metadata.tsv` | Confirms GSM, SRR, BioSample, tissue, condition, time point, age group, sex, and replicate labels for all 29 samples. |
| `data/metadata/SraRunTable.csv` | Confirms each GSM maps to one SRR run, one BioSample, and one single-cell RNA-seq library entry. |
| `data/metadata/processed_files_manifest.tsv` | Confirms each GSM has exactly two processed files, one `*_counts.csv.gz` and one `*_metadata.csv.gz`. |
| Bioskills consulted | `arming-thought`, `bio-geo-data`, `bio-experimental-design-batch-design`, and `bio-expression-matrix-metadata-joins`. |

No full expression matrix was read for this reference update.

---

## Canonical Definitions

| Term | Project meaning | Required wording |
|---|---|---|
| GEO Sample / `GSM` | One independent pooled experiment represented as one GEO Sample. Locally, each GSM maps 1:1 to one SRR, one BioSample, and one processed count/metadata file pair. | "GSM-level pooled experiment" or "GSM-level biological replicate experiment" |
| Biological replicate | The pooled experiment/library/GSM, not an individual mouse. | "n = number of independent GSM-level pooled experiments" |
| Brain pool | The source paper reports 4-5 brain hemispheres pooled for each experiment. Individual hemisphere or mouse identities are not preserved in GEO processed matrices. | "4-5 hemispheres pooled per GSM-level experiment" |
| Blood pool | The source paper reports blood from two mice pooled for each experiment. Individual mouse identities are not preserved in GEO processed matrices. | "blood from two mice pooled per GSM-level experiment" |
| Cell | A cell is nested inside a pooled GSM-level experiment. Cells are not independent biological replicates. | "cells nested within pooled experiments" |
| `replicate1`-`replicate4` | Replicate/set/batch labels for young samples. They are not longitudinal repeated measures on the same animal. | "replicate set" or "batch/set label" |
| `n = 4` in young brain | Four independent GSM-level pooled experiments per condition, each generated from a separate pooled brain experiment. | "n = 4 pooled GSM-level experiments" |

Do not write "n = 4 mice", "each mouse", "per mouse expression", or "4/4 mice" when referring to the GEO processed scRNA-seq samples. Individual mouse-level expression values are not recoverable from the current processed files.

---

## Sample Structure

| Scope | Group | GSM-level n | GSMs | Pooling unit |
|---|---:|---:|---|---|
| Young male brain | Sham D02 | 4 | GSM7060815-GSM7060818 | 4-5 hemispheres per GSM-level experiment |
| Young male brain | Stroke D02 | 4 | GSM7060819-GSM7060822 | 4-5 hemispheres per GSM-level experiment |
| Young male brain | Stroke D14 | 4 | GSM7060823-GSM7060826 | 4-5 hemispheres per GSM-level experiment |
| Aged brain | Sham D02 male | 1 | GSM7060827 | 4-5 hemispheres per GSM-level experiment |
| Aged brain | Sham D02 female | 1 | GSM7060828 | 4-5 hemispheres per GSM-level experiment |
| Aged brain | Stroke D02 male | 1 | GSM7060829 | 4-5 hemispheres per GSM-level experiment |
| Aged brain | Stroke D02 female | 2 | GSM7060830-GSM7060831 | 4-5 hemispheres per GSM-level experiment |
| Aged brain | Stroke D14 female | 1 | GSM7060832 | 4-5 hemispheres per GSM-level experiment |
| Young male peripheral blood | Sham D02 | 4 | GSM7060833-GSM7060836 | blood from 2 mice per GSM-level experiment |
| Young male peripheral blood | Stroke D02 | 4 | GSM7060837-GSM7060840 | blood from 2 mice per GSM-level experiment |
| Young male peripheral blood | Stroke D14 | 3 | GSM7060841-GSM7060843 | blood from 2 mice per GSM-level experiment |
| Aged peripheral blood | all groups | 0 | none | not present in GSE225948 processed samples |

---

## Correct Wording Examples

- Correct: "Young brain Sham D02 has n = 4 independent GSM-level pooled biological replicate experiments; each brain GSM was generated from 4-5 pooled hemispheres."
- Correct: "Young blood Stroke D14 has n = 3 independent GSM-level pooled experiments; each blood GSM pooled blood from two mice."
- Correct: "For Cd47 in Mg, plot each GSM-level pooled experiment as the sample-level unit, with cell-level distributions nested within each GSM."
- Correct: "If all four Stroke D02 brain GSM-level pools exceed all four Sham D02 pools, report this as 4/4 Stroke pooled experiments versus 4/4 Sham pooled experiments."
- Incorrect: "4/4 Stroke mice were higher than 4/4 Sham mice."
- Incorrect: "Per-mouse Cd47 expression from GEO processed matrices."

---

## Implications for Cd47 and Similar Gene Displays

For gene-level visualization, a plot can show:

1. Cell-level expression distributions within each GSM.
2. A sample-level summary per GSM, such as mean processed expression, median processed expression, or percent expressing cells.
3. Group labels ordered as Sham D02, Stroke D02, Stroke D14.
4. Phase 11b `avg_log2FC`, raw `p_val`, and `p_val_adj` as exploratory cell-level DE statistics.

The plot must label the sample points as **pooled GSM-level experiments**, not mice. A pattern such as "4/4 Stroke pooled experiments higher than 4/4 Sham pooled experiments" is useful descriptive evidence, but it is still not individual mouse-level proof because the underlying unit is a pool.

---

## What Must Not Be Inferred

- Do not infer individual mouse-level expression values from GEO processed matrices.
- Do not infer that cells are biological replicates.
- Do not treat `replicate1` across Sham, Stroke D02, and Stroke D14 as the same mouse followed over time.
- Do not treat aged replicate labels as comparable across sex strata without explicit stratification.
- Do not present cell-level MAST p values as confirmatory sample-level inference.
- Do not present sorted/enriched brain and blood samples as whole-tissue abundance measurements.

