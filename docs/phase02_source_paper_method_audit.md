# Phase 02: Source Paper Method Audit

**Phase**: 02 — Source Paper Method Audit
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS

---

## No-Analysis Statement

This phase performed document audit only. No formal biological analysis was conducted. No expression matrices were read, no Seurat or Scanpy objects were created, no differential expression was tested, no pseudobulk analysis was run, no trajectory inference was attempted, no cell-cell communication was inferred, no pathway analysis was performed, and no cell-type-specific analysis was executed. This report does not claim raw counts, valid DE, valid pseudobulk, valid trajectory, valid CCC, or validated focus-cell-type analysis. Methods described below are what the source paper reported, not what is executable from current local files.

---

## Paper Identity

| Field | Value |
|-------|-------|
| Title | Analysis of brain and blood single-cell transcriptomics in acute and subacute phases after experimental stroke |
| Authors | Lidia Garcia-Bonilla, Ziasmin Shahanoor, Rose Sciortino, Omina Nazarzoda, Gianfranco Racchumi, Costantino Iadecola, Josef Anrather |
| Journal | Nature Immunology |
| Volume/Pages | Volume 25, 357–370 |
| Year | 2024 (published online 4 January 2024) |
| DOI | 10.1038/s41590-023-01711-x |
| GEO accession | GSE225948 |
| Local file | references/Source_paper.pdf |

---

## Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| `references/Source_paper.pdf` | Full text extracted via pdftotext; all sections read including abstract, results, methods, references, extended data figure legends |
| `docs/phase01_data_inventory_metadata_audit.md` | Full content; cross-referenced sample metadata findings |
| `data/metadata/sample_metadata.tsv` | Re-read for cross-referencing sample titles against paper design |
| `plan.md` | Phase 02 requirements and validation gate |
| `docs/ANALYSIS_BOUNDARIES.md` | Current focus-hint language |
| `docs/METHOD_REFERENCE_POLICY.md` | Deviation classification framework |
| `docs/OFFICIAL_REFERENCES_TO_CHECK.md` | Reference checklist for downstream phases |

## Files Intentionally Not Inspected

- All files under `data/processed_geo/` and `data/raw_geo/` — not read during paper audit
- `references/Source_paper.pdf` supplementary tables (not available locally) — paper references Supplementary Tables 2–5 for antibody lists, mouse characteristics, and module score gene lists; these are not in local data and must be obtained separately if needed

---

## Experimental Design Summary

### Animal Model and Stroke Induction

| Parameter | Value |
|-----------|-------|
| Species | Mus musculus |
| Young strain | C57BL/6J (Jackson Laboratory, IMSR_JAX:000664) |
| Young age/sex | 8–12 weeks, male |
| Aged strain | C57BL/6JN (NIA-NIH) |
| Aged age/sex | 17–20 months, male and female |
| Stroke model | Transient MCAo (intraluminal filament), 35 min occlusion |
| Reperfusion confirmation | CBF reduction >85% during occlusion; CBF recovery >80% after 10 min reperfusion |
| Anesthesia | Isoflurane (1.5–2% maintenance) |
| Temperature control | Rectal temp 37.0 +/- 0.5 degrees C; post-housing at 29–32 degrees C up to 7 days |
| Analgesia | Topical lidocaine/bupivacaine pre-op; buprenorphine 0.5 mg/kg SC q12h for 72 h |
| Approval | IACUC, Weill Cornell Medicine; ARRIVE guidelines |

### Conditions and Time Points

| Condition | Abbreviation | Time Point |
|-----------|-------------|------------|
| Sham surgery | Sham | Day 2 (same harvest time as D02) |
| Stroke, acute | D02 | 2 days post-MCAo |
| Stroke, subacute | D14 | 14 days post-MCAo |

Paper quote: "young male mice 2 days after sham surgery (Sham) or 2 and 14 days after stroke (D02 and D14, respectively)"

### Tissue Collection

| Tissue | Harvest Details |
|--------|----------------|
| Brain | Right ischemic hemisphere (or sham equivalent); separated from cerebellum and olfactory bulb |
| Peripheral blood | 0.5 ml blood by cardiac puncture into heparinized tubes |

### FACS Sorting Strategy

| Population | Sorting Gates | Destination |
|-----------|--------------|-------------|
| Infiltrating leukocytes | CD45hi | Drop-seq |
| Microglia | CD45intCD11b+CX3CR1+ | Drop-seq |
| Endothelial cells | CD45–Ly6C+ | Drop-seq |
| Blood leukocytes | Erythrocyte-depleted (Ter-119 negative selection) | Drop-seq |

**Critical implication**: The FACS sorting strategy targeted only CD45hi leukocytes, microglia, and endothelial cells. Astrocytes, neurons, oligodendrocytes (except as incidental capture), and other parenchymal cell types were not specifically sorted. The paper does report a small oligodendrocyte cluster among the 13 brain clusters, but astrocytes and neurons are not reported among the 13 brain clusters.

### Pooling and Replicate Structure

| Parameter | Detail |
|-----------|--------|
| Brain pooling | 4–5 hemispheres pooled per experiment |
| Blood pooling | Blood from 2 mice pooled per experiment |
| Batch structure | "Replicate experiments were combined into four sets so that each set included a Sham, D02 and D14 experiment" |
| Harmony grouping | Batch correction grouped by these 4 sets |
| Total young male mice | n = 83 |
| Total aged male mice | n = 4 |
| Total aged female mice | n = 12 |
| Sample size determination | "No statistical methods were used to predetermine sample size; this was determined based on previous studies or pilot experiments" |

**Canonical sample-unit interpretation**: For the GEO processed scRNA-seq data, the analysis sample/biological replicate is the pooled experiment represented by one GSM, not an individual mouse. Brain n values in local group tables count GSM-level pooled experiments; each brain GSM was generated from 4-5 pooled hemispheres. Blood n values count GSM-level pooled experiments; each blood GSM pooled blood from two mice. Individual mouse-level expression values are not recoverable.

**Cross-reference to Phase 01 Issue #2**: The paper's "four sets" structure (each containing Sham + D02 + D14) is a batch/replicate grouping. Phase 04 resolves this for young samples as replicate/set labels (`replicate1`-`replicate4`) that map across Sham, D02, and D14 GSMs. These labels are set/batch labels, not longitudinal repeated measures on the same animal.

### Aged Mice Design

| Aged Group | Sex | Conditions | Notes |
|-----------|-----|-----------|-------|
| Aged Sham Day 2 | Male + Female | Sham | Both sexes represented |
| Aged Stroke Day 2 | Male + Female | D02 | Both sexes represented |
| Aged Stroke Day 14 | Female only | D14 | Paper states "female aged D14 mice"; aged male D14 not present due to high mortality |

**Cross-reference to Phase 01 Issue #3**: Confirmed — no aged Sham Day 14 samples exist. The paper does not report aged Sham D14 data.

**Cross-reference to Phase 01 Issue #4**: Aged groups have far fewer replicates (1–2 per sex/condition) compared to young groups (4 replicates per condition). This is a candidate design warning for Phase 04.

---

## Preprocessing Pipeline (Paper-Reported)

| Step | Tool/Method | Version | Detail |
|------|------------|---------|--------|
| Sequencing platform | Illumina NextSeq 500 | — | 75-cycle High Output v2 kit; 3–4 libraries multiplexed per run |
| Read configuration | Drop-seq | — | Read1: 20 bp (cell barcode + UMI), Index1: 8 bp, Read2: 64 bp |
| Demultiplexing | fastq_illumina_filter | v0.1 | Filter reads not passing Illumina PF |
| Tagging | Drop-seq Tools | v2.3.0 | Cell barcode (bases 1–12) + UMI (bases 13–20) from Read1 tagged onto Read2 |
| Trimming | Drop-seq Tools | v2.3.0 | Adapter and poly-A trimming |
| Alignment | STAR | v2.7.3a | Mouse reference: Ensembl GRCm38.94 |
| Gene tagging | Drop-seq Tools | v2.3.0 | Exonic reads tagged with gene symbol |
| Count matrix | Drop-seq Tools | v2.3.0 | UMI-deduplicated reads per gene per cell barcode; top 40,000 barcodes by UMI count retained |
| Ambient RNA removal | DecontX (celda) | v1.12.0 | Bayesian hierarchical model; corrected count matrix produced |
| Cell filtering | Custom | — | Exclude cells with <200 UMIs, >10,000 UMIs, or >20% mitochondrial genes |
| Doublet detection | DoubletFinder | v2.0.3 | Expected doublet rate 5%; tagged cells removed |
| Merge | Custom | — | Corrected count matrices merged into single matrix |

**Key implication for Phase 03**: The paper reports UMI-deduplicated, DecontX-corrected count matrices. At Phase 02, whether GEO processed files contained raw counts, DecontX-corrected counts, or log-normalized values remained `unknown_needs_validation`. Later validation updated the current project status to `preliminary_processed_noninteger_units_uncertain`. The DecontX correction step means even "raw" counts in the paper's pipeline had ambient RNA removed before downstream analysis.

---

## Bioinformatic Analysis Steps (Paper-Reported)

### Main Clustering Pipeline (Seurat v4.1.0)

| Step | Operation | Parameters |
|------|-----------|-----------|
| 1 | Log-normalization | ln(1 + counts per 10,000) |
| 2 | Variable feature selection | FindVariableFeatures; 3,000 genes |
| 3 | Scaling | ScaleData (Z-score transformation) |
| 4 | PCA + Harmony batch correction | Harmony v0.1.1 on first 40 PCA dimensions; max 20 iterations; grouped by 4 replicate sets |
| 5 | UMAP | RunUMAP on 40 harmony components |
| 6 | Clustering | FindClusters (Louvain); resolution 1.2 (brain), 0.7 (blood) |
| 7 | Marker detection | FindAllMarkers with MAST v1.05; only.pos=T, min.pct=0.1, logfc.threshold=log2(1.5), max.cells.per.ident=2,000 |

### Subclustering Pipeline (Repeated Steps 1–7 with Modifications)

| Modification | Detail |
|-------------|--------|
| Gene filtering | Mitochondrial, ribosomal, and Gm-annotated genes removed |
| Variable features | 2,000 instead of 3,000 |
| Harmony | First 15 PCA dimensions instead of 40 |
| UMAP | min.dist=0.1 for clusters with >2,500 cells |
| Clustering resolution | 0.4 instead of 1.2/0.7 |

### Cell Type Annotation

| Method | Detail |
|--------|--------|
| Primary | SingleR v2.2.0 with ImmGen, BrainImmuneAtlas, and Tabula Muris references |
| Validation | Manual scoring of top-10 DEGs per cluster for canonical marker genes |

### Cluster Pruning

After subclustering, the paper detected and removed metacells with mixed marker expression (potential doublets):
- 1,730 microglia, 287 DCs, 145 BAMs, 70 granulocytes, 65 T cells, 41 NK metacells removed
- After removal, the full pipeline (steps 1–7) was re-run de novo

### Aged–Young Combined Analysis

| Step | Detail |
|------|--------|
| Aged cell annotation | FindTransferAnchors + TransferData using young brain as reference; SingleR adjudication; max correlation score used |
| Merging | Young dataset downsampled (max 5,000 cells per treatment); merged with all aged cells |
| Re-processing | Steps 1–6 on merged object; harmony on first 40 PCs |
| DGE (aged vs young) | MAST (FindMarkers) at cell level; also limma-voom v3.50.0 on pseudobulk (aggregateAcrossCells, scuttle v1.10.3) |
| Gene exclusion for DGE | Mitochondrial, ribosomal, hemoglobin, sex-specific (Tsix, Xist), Gm-annotated genes removed |
| DGE threshold | |log2FC| > 1 and FDR < 0.05 |

### Trajectory Inference

| Parameter | Detail |
|-----------|--------|
| Tool | dyno R package v0.1.2; Slingshot selected as most appropriate method |
| Input | Brain + blood merged; downsampled to max 1,000 cells per cluster and treatment |
| Variable genes | 2,000 (FindVariableFeatures) |
| Starting populations | Microglia: all Sham microglia; Monocytes/MdCs: blood inflammatory monocytes; Granulocytes: blood neutrophils |
| UMAP for visualization | First 15 PCA dimensions |

### CellChat Analysis

| Parameter | Detail |
|-----------|--------|
| Tool | CellChat R package v1.6.1 |
| Database | Custom mouse ligand–receptor database (RNAMagnet + CellChat combined) |
| Input | Seurat object split by treatment (Sham, D02, D14); clusters downsampled to max 1,000 cells |
| Computation | computeCommunProb with truncatedMean (trim=0.15); filterCommunication with min 20 cells per cluster |
| Joint analysis | CellChat objects merged; compareInteractions + rankNet |

### Module Score Calculation

| Score | Gene Source |
|-------|-----------|
| ISG (type I interferon) | As previously reported (ref 96) |
| DAM | Gene list from ref 19 |
| DIM | Gene list from ref 19 |
| Foamy macrophages | Ref 32 |
| Stroke-associated macrophages | Ref 6 |
| Monocyte | Ref 97 |

All marker genes reported in Supplementary Table 5 (not available locally).

### Human–Mouse Comparison

| Component | Detail |
|-----------|--------|
| Human dataset | GSE122709 (acute + subacute stroke + matched controls) |
| Human DGE | edgeR v3.42.4 quasi-likelihood F-test; FDR < 0.05, |FC| > 2 |
| Pathway enrichment | pathfindR v2.3.0 with Biogrid + KEGG; disease terms removed |
| Blood composition matching | ABIS deconvolution (29 immune cell types); mouse scRNA-seq adjusted to match human composition |
| Mouse DGE (composition-adjusted) | MAST; FDR < 0.05, |FC| > 1.2 |
| Cross-species comparison | KEGG term overlap via eulerr; term clustering via simplifyEnrichment + rrvgo |

---

## Cell Type Terminology (Paper-Reported Labels)

### Brain Major Clusters (13)

| Cluster | Abbreviation | Key Markers (Paper-Reported) |
|---------|-------------|------------------------------|
| Microglia | Mg | Hexb, Olfml3, Fcrls |
| Border-associated macrophages | BAM | Mrc1 (CD206) |
| Myeloid-derived cells | MdC | Infiltrating macrophage lineage |
| Granulocytes | Gran | Neutrophil-lineage |
| Mast cells | MaC | — |
| Dendritic cells | DC | Cd11c, MHCII |
| T cells | Tc | Cd3d |
| NK cells | NK | Nkg7, Gzma |
| B cells | Bc | — |
| Endothelial cells | EC | Pecam1/CD31, Ly6C– sorted |
| Vascular mural cells | MC | — |
| Epithelial-like cells | Epi | — |
| Oligodendrocytes | OD | — |

### Brain Subclusters (Paper-Reported)

| Parent | Subclusters | Count |
|--------|------------|-------|
| Microglia | Mg1, Mg2, Mg3, Mg4, Mg5, Mg6, Mg7, Mg8 | 8 |
| BAM | BAM1, BAM2, BAM3, BAM4, BAM5 | 5 |
| MdC | MdC1, MdC2, MdC3, MdC4, MdC5, MdC6 | 6 |
| Granulocytes | Gran1, Gran2, Gran3, Gran4, Gran5, Gran6 | 6 |
| EC | EC1, EC2, EC3, EC4, EC5, EC6, EC7, EC8, EC9 | 9 |
| DC | DC1, DC2, DC3, DC4, DC5, DC6, DC7, DC8, DC9 | 9 |
| T cells | Tc1, Tc2, Tc3, Tc4, Tc5, Tc6, Tc7 | 7 |

### Blood Major Clusters (9)

| Cluster | Abbreviation | Key Markers |
|---------|-------------|-------------|
| Monocytes | Mo | Ly6c2, Cd36 |
| Granulocytes (neutrophils) | Neu | Ly6g |
| Eosinophils–basophils | EosBas | — |
| Dendritic cells | DC | — |
| T cells | Tc | — |
| NK cells | NK | — |
| B cells | Bc | — |
| Various precursors | pre | — |
| Unclassified | UC | — |

### Blood Subclusters (Paper-Reported)

| Parent | Subclusters | Count |
|--------|------------|-------|
| Monocytes | Mo1, Mo2, Mo3, Mo4, Mo5 | 5 |
| Neutrophils | Neu1, Neu2, Neu3, Neu4, Neu5, Neu6 | 6 |

---

## Comparisons Reported by the Paper

| # | Comparison | Method | Status |
|---|-----------|--------|--------|
| 1 | Sham vs D02 vs D14 (brain, young male) | Cluster frequency bar graphs; UMAP overlay; DEGs via MAST FindAllMarkers | Reported |
| 2 | Sham vs D02 vs D14 (blood, young male) | Same as above | Reported |
| 3 | Brain vs blood combined UMAP | UMAP overlay; trajectory (dyno/Slingshot) | Reported |
| 4 | Microglia subcluster trajectories | Slingshot; Sham→D02 and Sham→D14 trajectories | Reported |
| 5 | Monocyte→MdC trajectory | Slingshot; blood Mo1/Mo2 → brain MdC3 → MdC2/MdC4/MdC1 → MdC6 | Reported |
| 6 | Neutrophil→granulocyte trajectory | Slingshot; blood Neu → brain Gran | Reported |
| 7 | Cell-cell communication (Igf1–Igf1r) | CellChat; BAM→EC Igf1–Igf1r | Reported |
| 8 | Cell-cell communication (Cxcr3–Cxcl10) | CellChat; T cell–microglia/MdC | Reported |
| 9 | Cell-cell communication (NK–DC) | CellChat; Il18 and Xcl1 signaling | Reported |
| 10 | Aged vs young brain (cell composition) | Bar graphs of relative frequencies | Reported |
| 11 | Aged vs young DGE (cell level) | MAST FindMarkers; |log2FC| > 1, FDR < 0.05; sex-specific genes excluded | Reported |
| 12 | Aged vs young DGE (pseudobulk) | limma-voom on aggregateAcrossCells; mitochondria/ribo/Hb/sex/Gm genes excluded | Reported |
| 13 | ISG module scores (aged vs young) | Wilcoxon rank-sum test with Bonferroni correction | Reported |
| 14 | Human–mouse blood pathway comparison | pathfindR KEGG on composition-adjusted mouse blood + human GSE122709 | Reported |
| 15 | Young male Stroke vs Sham per cluster (pseudobulk) | Not reported for young male; pseudobulk was only used for aged vs young | Not reported |
| 16 | Young male brain vs blood direct comparison | Combined UMAP only; no formal DGE between tissues | Not reported |
| 17 | Aged male D14 brain | Not possible due to high mortality; only aged female D14 data exist | Unsupported |

---

## Key Method Facts for Downstream Phases

| Fact | Implication |
|------|-------------|
| Platform is Drop-seq, not 10x Chromium | Cell barcode structure differs from 10x; Phase 03 must verify barcode format in processed files |
| Paper used log-normalization (ln(1+CP10K)) | Not SCTransform; reproducing paper methods requires log-norm, not SCT |
| Harmony for batch correction (4 sets) | Not Seurat anchor integration; Harmony was run on PCA embeddings |
| DecontX applied before QC filtering | Ambient RNA was computationally removed; GEO processed files may or may not include this correction |
| DoubletFinder applied (5% rate) | Doublets were computationally removed; GEO processed files may or may not have doublets removed |
| Cluster pruning (1,730 microglia + others removed) | Post-subclustering doublet removal was performed; downstream cell counts reflect post-pruning |
| Pseudobulk DE only for aged-vs-young | The paper did not perform pseudobulk DE for Sham-vs-Stroke within young male; any such analysis would be an accepted modernized deviation or exploratory deviation |
| Cell-level MAST DE used for cluster markers | MAST FindAllMarkers/FindMarkers was the paper's primary DE method at cell level |
| CellChat was run per-treatment (Sham, D02, D14 separately) then merged | Not run on pooled data; treatment-specific CellChat objects were compared |
| Trajectory used dyno/Slingshot | Not Monocle; Slingshot was selected by dyno's guideline recommendation |
| Brain cells were FACS-sorted (CD45hi, microglia, ECs) | Cell-type representation is biased by sorting gates; composition analysis must account for sorting strategy |

---

## Focus Cell Type Status Update

### Microglia

Microglia are **paper-reported present** among the 13 brain major clusters, with 8 subclusters (Mg1–Mg8) described in detail. Microglia are confirmed as a FACS-sorted population (CD45intCD11b+CX3CR1+). Metadata and annotation validation remain pending Phase 07.

### Astrocytes

Astrocytes are **not reported among the paper-defined 13 brain clusters** and are **not expected from the reported FACS strategy**, which targeted only CD45hi leukocytes, microglia, and endothelial cells. No astrocyte sorting gate or cluster annotation appears in the paper. Astrocyte-focused analysis is **source-paper unsupported** unless Phase 07 metadata/annotation audit later provides validated contrary evidence.

### Neurons

Neurons are **not reported among the paper-defined 13 brain clusters** and are **not expected from the reported FACS strategy**. No neuron sorting gate or cluster annotation appears in the paper. Neuron-focused analysis is **source-paper unsupported** unless Phase 07 metadata/annotation audit later provides validated contrary evidence.

### Summary Table

| Cell Type | Paper-Reported Present? | FACS Strategy Compatible? | Focused Analysis Source-Paper Support |
|-----------|------------------------|--------------------------|--------------------------------------|
| Microglia | Yes (8 subclusters) | Yes (explicitly sorted) | Supported, pending Phase 07 annotation validation |
| Astrocytes | No | No (not sorted) | Unsupported unless Phase 07 provides validated contrary evidence |
| Neurons | No | No (not sorted) | Unsupported unless Phase 07 provides validated contrary evidence |

### Governance Status

Phase 02 evidence strongly deprioritized astrocyte and neuron focused analysis. Later Phase 07/08 validation resolved the focus-hint status: microglia is feasible for later planning, astrocytes are limitation_only, and neurons are unsupported.

### Later Governance Resolution

Phase 07 confirmed no astrocyte or neuron annotations in the processed metadata. Phase 08 recorded astrocytes as limitation_only and neurons as unsupported; `Neu` is neutrophils, not neurons.

---

## Phase 01 Issues Cross-Reference

| Phase 01 Issue | Phase 02 Resolution |
|----------------|---------------------|
| #2: Replicate labels may be reused across sex/strata | Paper states replicate experiments were "combined into four sets so that each set included a Sham, D02 and D14 experiment." The per-GSM replicate numbering in sample_metadata.tsv does not directly map to these 4 sets. Phase 04 must resolve the mapping. Candidate design warning preserved. |
| #3: No aged Sham Day 14 samples | Confirmed by paper: aged D14 data are stroke-only, female-only. No aged Sham D14 was collected. Candidate design warning preserved. |
| #4: Aged replicate sparsity | Confirmed by paper: n=4 aged male, n=12 aged female total across all conditions. Candidate design warning preserved. |
| #5: Sex-field mismatch in blood rows | Paper confirms young blood samples are male. SraRunTable empty Sex field for blood is a metadata omission. Candidate design warning preserved. |
| #7: Brain_aged filename prefix | Paper uses "aged" to describe 17–20 month mice; filename prefix is consistent with paper terminology. Observation only. |

---

## Limitations and Unresolved Questions

| # | Limitation | Implication |
|---|-----------|-------------|
| 1 | Aged male D14 data absent due to high mortality | Aged-vs-young subacute comparison is female-only for aged; male-specific subacute aged analysis is unsupported |
| 2 | No aged Sham Day 14 | Aged Sham baseline at subacute time point cannot be established; aged D14 comparisons lack age-matched sham control |
| 3 | Blood from 2 mice pooled per experiment | Individual mouse identity lost for blood samples; pseudobulk at individual mouse level is not possible for blood |
| 4 | Brain hemispheres pooled (4-5 per experiment) | Individual mouse identity lost for brain samples as well; biological replicate is the GSM-level pooled experiment, not the mouse |
| 5 | Sorting strategy biases cell-type representation | CD45hi gate enriches for infiltrating leukocytes; microglia gate specifically captures microglia; EC gate captures endothelial cells; composition analysis must not be interpreted as tissue-level abundance |
| 6 | Supplementary Tables 3 and 5 not locally available | These contain per-run characteristics and module score gene lists; must be obtained from GEO or authors if needed |
| 7 | Paper's code available on request only | Not open-source; reproduction relies on method description and parameter documentation |
| 8 | Cx3cr1-Td reporter experiments are separate | The tdTomato lineage-tracing data are from a separate mouse cohort (n=9 young male); not among the 29 GSMs in the GEO dataset |

---

## What Must Not Be Inferred

- Do not infer that the GEO processed files contain raw UMI counts. Later Phase 03/05b/11 governance constrains the current matrices as processed non-integer values with uncertain units.
- Do not infer that pseudobulk, MAST DE, CellChat, trajectory, or focus-cell analysis is executable from current local files — the paper reported these methods, but local data usability depends on Phase 03–04–07 validation.
- Do not infer astrocyte or neuron focused-analysis support from expected biology. Later Phase 07/08 validation records astrocytes as limitation_only and neurons as unsupported.
- Do not infer that the paper's 4-set batch structure directly maps to the replicate numbering in sample_metadata.tsv — Phase 04 must resolve this.
- Do not infer that brain composition reflects tissue-level cell-type abundance — FACS sorting biases representation.
- Do not infer that aged-vs-young comparisons are balanced — aged groups have far fewer animals and lack aged male D14.
- Do not infer valid contrasts from sample titles or paper figures alone — Phase 04 must validate each comparison.

---

## Matrix Format Status

Phase 02-time status was **unknown_needs_validation**. Current project status after later validation is `preliminary_processed_noninteger_units_uncertain`. The paper reports UMI-deduplicated, DecontX-corrected count matrices, but the available GEO processed matrices must not be treated as raw UMI counts.

---

## Validation Gate Result

**PASS**

### Rationale

- Every planned downstream comparison has a source-paper status: reported, implied-but-unconfirmed, not reported, or unsupported.
- Paper methods were extracted reliably from the PDF text.
- Paper terminology is recorded for cross-referencing with local metadata in Phase 04 and Phase 07.
- Focus cell type status is updated with paper evidence while deferring final determination to Phase 07/08.
- No stop conditions are triggered.

### Stop Conditions

None triggered.

---

## Files Created or Updated

| File | Action |
|------|--------|
| `docs/phase02_source_paper_method_audit.md` | Created |

## Files Intentionally Not Touched

- All files under `data/`
- `AGENTS.md`, `plan.md`, `README.md`, `config/project.yml`
- All other `docs/` files
- `references/Source_paper.pdf`

---

## Next Recommended Phase

**Phase 03: Matrix Format Validation** — determine whether GEO processed matrices contain raw counts, DecontX-corrected counts, log-normalized values, or another representation, using the Phase 02 preprocessing pipeline description as the reference standard.
