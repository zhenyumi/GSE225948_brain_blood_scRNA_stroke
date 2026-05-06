# Phase 04: Sample and Experimental Design Validation

**Phase**: 04 — Sample and Experimental Design Validation
**Date**: 2026-05-01
**Project**: GSE225948_brain_blood_scRNA_stroke
**Status**: PASS_WITH_WARNINGS

---

## No-Analysis Statement

This phase performed design validation only. No formal biological analysis was conducted. No expression matrices were read, no Seurat or Scanpy objects were created, no differential expression was tested, no pseudobulk analysis was run, no trajectory inference was attempted, no cell-cell communication was inferred, no pathway analysis was performed, and no cell-type-specific analysis was executed. This report does not approve any downstream DE, pseudobulk, trajectory, CCC, or focus-cell-type analysis for execution.

---

## Inputs Inspected

| Input | What Was Inspected |
|-------|--------------------|
| `data/metadata/sample_metadata.tsv` | Full content (29 rows × 21 columns) |
| `data/metadata/SraRunTable.csv` | Sex field cross-reference for blood rows |
| `docs/phase01_data_inventory_metadata_audit.md` | Issues #2–5, sample metadata structure |
| `docs/phase02_source_paper_method_audit.md` | Experimental design, pooling, replicate structure, aged mice section |
| `docs/phase03_matrix_format_validation.md` | Matrix format status, downstream blockages |
| `plan.md` | Phase 04 requirements and validation gate |

## Files Intentionally Not Inspected

- All files under `data/processed_geo/` and `data/raw_geo/` — not read
- `references/Source_paper.pdf` — already fully extracted in Phase 02
- No expression matrices were read or streamed

---

## Biological Replicate Unit

The biological replicate unit is the **pooled experiment (GSM)**, not the individual mouse. This is consistent with the paper's design:

| Tissue | Pooling | Per GSM |
|--------|---------|---------|
| Brain | 4-5 hemispheres pooled per experiment | One pooled brain experiment; individual hemisphere/mouse identities not retained |
| Blood | Blood from 2 mice pooled per experiment | 2 mice pooled |

Because hemispheres and blood are pooled, individual mouse identity is lost. Formal sample-level inference applies at the experiment/pool level. Each GSM in `sample_metadata.tsv` represents one such independent pooled experiment. Downstream reports must use the wording in `docs/SAMPLE_UNIT_REFERENCE.md`.

Canonical wording:

- Young brain: each condition has n = 4 independent GSM-level pooled biological replicate experiments; each brain GSM was generated from 4-5 pooled hemispheres.
- Young blood: Sham D02 and Stroke D02 each have n = 4 GSM-level pooled experiments; Stroke D14 has n = 3; each blood GSM pools blood from two mice.
- Aged brain: n = 1-2 per sex/condition/time stratum; descriptive only.
- Do not write "per mouse", "each mouse", or "4/4 mice" for sample-level expression summaries from GEO processed data.

The paper organized replicate experiments into "four sets so that each set included a Sham, D02 and D14 experiment." For young male brain and blood, the four replicates (replicate1–replicate4) correspond to these four independent experiments/sets. For aged samples, each GSM is a separate experiment not part of the young 4-set structure.

---

## Full Experimental Design Table

### Young Male Brain (12 GSMs)

| GSM | Tissue | Condition | Time | Age | Sex | Replicate | Cell Count (header) |
|-----|--------|-----------|------|-----|-----|-----------|-------------------|
| GSM7060815 | brain | Sham | Day 2 | young | male | replicate1 | 3,465 |
| GSM7060816 | brain | Sham | Day 2 | young | male | replicate2 | 4,714 |
| GSM7060817 | brain | Sham | Day 2 | young | male | replicate3 | 3,048 |
| GSM7060818 | brain | Sham | Day 2 | young | male | replicate4 | 3,802 |
| GSM7060819 | brain | Stroke | Day 2 | young | male | replicate1 | 3,540 |
| GSM7060820 | brain | Stroke | Day 2 | young | male | replicate2 | 3,335 |
| GSM7060821 | brain | Stroke | Day 2 | young | male | replicate3 | 3,457 |
| GSM7060822 | brain | Stroke | Day 2 | young | male | replicate4 | 4,491 |
| GSM7060823 | brain | Stroke | Day 14 | young | male | replicate1 | 2,983 |
| GSM7060824 | brain | Stroke | Day 14 | young | male | replicate2 | 2,648 |
| GSM7060825 | brain | Stroke | Day 14 | young | male | replicate3 | 2,665 |
| GSM7060826 | brain | Stroke | Day 14 | young | male | replicate4 | 5,121 |

### Aged Brain (6 GSMs)

| GSM | Tissue | Condition | Time | Age | Sex | Replicate | Cell Count (header) |
|-----|--------|-----------|------|-----|-----|-----------|-------------------|
| GSM7060827 | brain | Sham | Day 2 | aged | male | replicate1 | 1,143 |
| GSM7060828 | brain | Sham | Day 2 | aged | female | replicate1 | 3,069 |
| GSM7060829 | brain | Stroke | Day 2 | aged | male | replicate1 | 1,147 |
| GSM7060830 | brain | Stroke | Day 2 | aged | female | replicate1 | 2,535 |
| GSM7060831 | brain | Stroke | Day 2 | aged | female | replicate2 | 1,469 |
| GSM7060832 | brain | Stroke | Day 14 | aged | female | replicate1 | 2,636 |

### Young Male Blood (11 GSMs)

| GSM | Tissue | Condition | Time | Age | Sex | Replicate | Cell Count (header) |
|-----|--------|-----------|------|-----|-----|-----------|-------------------|
| GSM7060833 | peripheral blood | Sham | Day 2 | young | male | replicate1 | 6,328 |
| GSM7060834 | peripheral blood | Sham | Day 2 | young | male | replicate2 | 4,753 |
| GSM7060835 | peripheral blood | Sham | Day 2 | young | male | replicate3 | 3,144 |
| GSM7060836 | peripheral blood | Sham | Day 2 | young | male | replicate4 | 3,504 |
| GSM7060837 | peripheral blood | Stroke | Day 2 | young | male | replicate1 | 5,701 |
| GSM7060838 | peripheral blood | Stroke | Day 2 | young | male | replicate2 | 2,360 |
| GSM7060839 | peripheral blood | Stroke | Day 2 | young | male | replicate3 | 4,820 |
| GSM7060840 | peripheral blood | Stroke | Day 2 | young | male | replicate4 | 5,456 |
| GSM7060841 | peripheral blood | Stroke | Day 14 | young | male | replicate1 | 6,241 |
| GSM7060842 | peripheral blood | Stroke | Day 14 | young | male | replicate2 | 4,960 |
| GSM7060843 | peripheral blood | Stroke | Day 14 | young | male | replicate3 | 4,442 |

---

## Replicate Counts by Group

| Tissue | Age | Condition | Time | Sex | GSM-level pooled experiments | GSMs |
|--------|-----|-----------|------|-----|-----------|------|
| Brain | young | Sham | Day 2 | male | 4 | GSM7060815–818 |
| Brain | young | Stroke | Day 2 | male | 4 | GSM7060819–822 |
| Brain | young | Stroke | Day 14 | male | 4 | GSM7060823–826 |
| Brain | aged | Sham | Day 2 | male | 1 | GSM7060827 |
| Brain | aged | Sham | Day 2 | female | 1 | GSM7060828 |
| Brain | aged | Stroke | Day 2 | male | 1 | GSM7060829 |
| Brain | aged | Stroke | Day 2 | female | 2 | GSM7060830–831 |
| Brain | aged | Stroke | Day 14 | female | 1 | GSM7060832 |
| Blood | young | Sham | Day 2 | male | 4 | GSM7060833–836 |
| Blood | young | Stroke | Day 2 | male | 4 | GSM7060837–840 |
| Blood | young | Stroke | Day 14 | male | 3 | GSM7060841–843 |

### Missing Groups

| Missing Group | Evidence | Implication |
|--------------|----------|-------------|
| Brain aged Sham Day 14 | No GSM in local metadata; confirmed by Phase 02 paper audit | Aged subacute comparisons lack time-matched sham control |
| Blood aged (all conditions) | No GSM in local metadata; paper does not report aged blood scRNA-seq | All aged blood comparisons unsupported |
| Brain/blood young Sham Day 14 | No GSM in local metadata; paper Sham tissue is at Day 2 only | Sham baseline is at D02 time point for all comparisons |
| Brain aged Stroke Day 2 male-only vs Sham | Only 1 sham male (GSM7060827), 1 stroke male (GSM7060829) | n=1 per group for male-only aged D02 |

---

## Blood D14 Reconciliation

The Phase 02 paper audit reported blood collection at Sham, D02, and D14 time points. Local metadata confirms:

- **Blood Sham Day 2**: 4 replicates (GSM7060833–836)
- **Blood Stroke Day 2**: 4 replicates (GSM7060837–840)
- **Blood Stroke Day 14**: 3 replicates (GSM7060841–843)

Blood Sham is at Day 2 only (same harvest time point as D02 stroke), consistent with the paper's design where sham tissue is collected at one time point to serve as a common non-stroke baseline. Blood Stroke D14 exists in both local metadata (n=3) and the paper's reported blood scRNA-seq data (Sham, D02, and D14 time points). There is no blood Sham D14 group, meaning all blood D14 comparisons use D02 sham as baseline.

The local metadata and source paper are consistent on blood D14. Phase 04 records this as a design fact reconciled between paper and local metadata. The paper's blood Sham D02, blood Stroke D02, and blood Stroke D14 groups are all represented in local metadata.

---

## Phase 01 Candidate Design Warnings Resolution

| Phase 01 Warning | Phase 04 Resolution |
|-----------------|---------------------|
| #2: Aged replicate labels reused across sex/strata | Confirmed. "replicate1" appears for both aged Sham D02 male (GSM7060827) and aged Sham D02 female (GSM7060828). Replicate labels are meaningful only within the same tissue/age/condition/sex stratum. Sex is a required stratifier for any aged analysis. |
| #3: No aged Sham Day 14 | Confirmed. Aged Sham Day 14 does not exist in local metadata or the paper's reported data. All aged D14 comparisons lack time-matched sham control. |
| #4: Aged replicate sparsity | Confirmed. n=1–2 per condition/sex for aged brain. No aged comparison qualifies above descriptive_only. |
| #5: Sex-field mismatch (blood) | `sample_metadata.tsv` provides populated sex labels for blood rows, while `SraRunTable.csv` has missing sex values; treat `sample_metadata.tsv` as the working metadata source for Phase 04, and carry the SRA omission as a metadata discrepancy note. |

---

## Comparison Status Table

### Comparison Classification System (5-Tier)

| Label | Criteria |
|-------|----------|
| **approved** | >=3 GSM-level pooled biological replicate experiments per group; balanced; no fatal confounders; paper-reported design |
| **approved_with_caution** | ≥3 reps but imbalanced (3 vs 4) OR missing time-matched sham baseline; valid design pending model-specific checks |
| **descriptive_only** | 1–2 reps per group; confounded by sex/age; insufficient power for formal inference |
| **paper_reported_but_blocked_by_current_matrix** | Paper reported formal DGE/pseudobulk for this comparison, but Phase 03 blocks raw-count-dependent methods; may be descriptive/planning only unless raw counts are obtained or method-supported alternative is formally approved |
| **unsupported** | Missing group entirely; zero replicates; incompatible tissue/condition |

### Young Male Brain

| # | Comparison | Groups (GSM-level n) | Status | Notes |
|---|-----------|-----------|--------|-------|
| 1 | Sham D02 vs Stroke D02 | 4 vs 4 | **approved** | Balanced, paper-reported, same time point |
| 2 | Sham D02 vs Stroke D14 | 4 vs 4 | **approved_with_caution** | Paper-reported; interpreted only as subacute stroke state vs D02 sham baseline, not pure stroke effect or pure time effect |
| 3 | Stroke D02 vs Stroke D14 | 4 vs 4 | **approved** | Balanced; interpretation is post-stroke time/state contrast, not condition effect |

### Young Male Blood

| # | Comparison | Groups (GSM-level n) | Status | Notes |
|---|-----------|-----------|--------|-------|
| 4 | Sham D02 vs Stroke D02 | 4 vs 4 | **approved** | Balanced, paper-reported |
| 5 | Sham D02 vs Stroke D14 | 4 vs 3 | **approved_with_caution** | 4 vs 3 imbalance; missing Sham D14 baseline; interpreted as subacute stroke state vs D02 sham baseline |
| 6 | Stroke D02 vs Stroke D14 | 4 vs 3 | **approved_with_caution** | 4 vs 3 imbalance; post-stroke time/state contrast; reduced replicate support pending model-specific power checks |

### Aged Brain

| # | Comparison | Groups (GSM-level n) | Status | Notes |
|---|-----------|-----------|--------|-------|
| 7 | Sham D02 vs Stroke D02 (male) | 1 vs 1 | **descriptive_only** | n=1 per group |
| 8 | Sham D02 vs Stroke D02 (female) | 1 vs 2 | **descriptive_only** | n=1 vs n=2 |
| 9 | Sham D02 vs Stroke D02 (pooled sex) | 2 vs 3 | **descriptive_only** | Sex-confounded |
| 10 | Sham D02 (F) vs Stroke D14 (F) | 1 vs 1 | **descriptive_only** | n=1 per group; D02 sham not time-matched to D14 stroke |
| 11 | D02 vs D14 (pooled) | 3 vs 1 | **descriptive_only** | Unbalanced, sex-confounded |

### Aged vs Young

| # | Comparison | Status | Notes |
|---|-----------|--------|-------|
| 12 | Aged vs Young (brain, any condition) | **paper_reported_but_blocked_by_current_matrix** | Paper reported formal pseudobulk DE (limma-voom); Phase 03 blocks raw-count-dependent pseudobulk; descriptive/planning only unless raw counts are obtained or method-supported alternative is formally approved |

### Cross-Tissue

| # | Comparison | Status | Notes |
|---|-----------|--------|-------|
| 13 | Young brain vs Young blood | **descriptive_only** | Different FACS sorting (CD45hi/microglia/EC vs blood leukocytes), different pooling (4–5 hemispheres vs 2 mice blood), different tissue source; paper did not run formal tissue DGE; only UMAP overlay and trajectory |

### Unsupported

| # | Comparison | Status | Notes |
|---|-----------|--------|-------|
| 14 | Aged Sham D14 (any tissue, any sex) | **unsupported** | Not collected |
| 15 | Aged blood (all conditions) | **unsupported** | Not collected; paper does not report aged blood scRNA-seq |
| 16 | Young Sham D14 (brain or blood) | **unsupported** | Not collected; Sham is Day 2 only |

---

## Confounder Assessment

| Potential Confounder | Affected Comparisons | Assessment |
|---------------------|---------------------|-----------|
| Sex | All aged comparisons (#7–12); aged vs young (#12) | Young samples are male-only; aged samples include both sexes but with n=1–2 per sex. Sex cannot be separated from age in aged-vs-young comparisons. Sex is a required stratifier for aged analyses. |
| Age | Aged vs young (#12) | Young = 8–12 weeks (C57BL/6J); aged = 17–20 months (C57BL/6JN). Age is confounded with strain sub-line and sex in aged groups. |
| Tissue | Brain vs blood (#13) | Different FACS gates, different pooling, different dissociation protocols. Tissue effects confounded with technical processing. |
| Batch/Set | Young brain and blood (replicate1–4) | Each replicate number corresponds to an independent experiment/batch. Set identity is a known covariate. The paper used Harmony to correct for this batch structure. |
| Time point | Sham D02 vs Stroke D14 (#2, #5, #10) | Sham baseline is at Day 2 only; no time-matched Sham D14. D14 stroke comparisons use D02 sham as baseline, mixing time and condition effects. |
| Pooling strategy | All comparisons | Brain: 4–5 hemispheres pooled; blood: 2 mice pooled. Individual mouse identity lost. Replicate unit is the pool/experiment. |

---

## Batch/Set Structure Documentation

Young male brain and blood samples are organized into 4 sets (replicate1–replicate4). Each set contains Sham D02 + Stroke D02 + Stroke D14 from the same batch/experiment run.

| Set | Brain Sham D02 | Brain Stroke D02 | Brain Stroke D14 | Blood Sham D02 | Blood Stroke D02 | Blood Stroke D14 |
|-----|---------------|-----------------|-----------------|---------------|-----------------|-----------------|
| replicate1 | GSM7060815 | GSM7060819 | GSM7060823 | GSM7060833 | GSM7060837 | GSM7060841 |
| replicate2 | GSM7060816 | GSM7060820 | GSM7060824 | GSM7060834 | GSM7060838 | GSM7060842 |
| replicate3 | GSM7060817 | GSM7060821 | GSM7060825 | GSM7060835 | GSM7060839 | GSM7060843 |
| replicate4 | GSM7060818 | GSM7060822 | GSM7060826 | GSM7060836 | GSM7060840 | — |

Set identity is documented here as a known covariate for Phase 05 Seurat metadata planning. Phase 04 records this as a design fact but does NOT command Harmony execution — that is a Phase 05 construction strategy decision.

Aged samples are not part of the 4-set structure. Each aged GSM is a separate experiment.

---

## Implications for Phase 05 Seurat Grouping Variables

| Variable | Usage in Seurat | Notes |
|----------|----------------|-------|
| `replicate` (replicate1–4) | Batch variable for Harmony or integration | Maps to the 4-set structure for young samples |
| `condition` (Sham/Stroke) | Grouping variable for comparisons | Primary experimental factor |
| `time_point` (Day 2/Day 14) | Covariate or grouping variable | Sham is Day 2 only |
| `age_group` (young/aged) | Grouping variable for aged-vs-young | Blocked by matrix format until raw counts obtained |
| `sex` (male/female) | Stratifier for aged analyses | Required for aged groups; young is male-only |
| `tissue` (brain/peripheral blood) | Grouping variable for cross-tissue | Only descriptive; not for formal DGE |

---

## Validation Gate Result

**PASS_WITH_WARNINGS**

### Rationale

- All 29 GSMs are accounted for in the design table.
- Biological replicate unit is clearly defined (pooled experiment/GSM, not individual mouse).
- All potential comparisons are classified using the 5-tier system.
- Young brain Sham D02 vs Stroke D02 and Stroke D02 vs Stroke D14 are approved for formal GSM-level sample inference (4 vs 4 pooled experiments, balanced).
- Young brain Sham D02 vs Stroke D14 is approved_with_caution (paper-reported, subacute state vs D02 baseline).
- Young blood Sham D02 vs Stroke D02 is approved (4 vs 4 pooled experiments).
- Young blood Sham D02 vs Stroke D14 and Stroke D02 vs Stroke D14 are approved_with_caution (4 vs 3 pooled-experiment imbalance).
- All aged comparisons are descriptive_only (n=1–2, sex-confounded).
- Aged vs young is paper_reported_but_blocked_by_current_matrix (Phase 03 blocks raw-count-dependent pseudobulk).
- Cross-tissue comparisons are descriptive_only.
- Missing groups correctly identified as unsupported.
- Blood D14 reconciled between local metadata and source paper.
- Warnings: aged sparsity, missing Sham D14, sex confounding in aged groups.

### Stop Conditions

None triggered. Design validation passes for young brain and young blood comparisons. Aged comparisons are correctly classified as descriptive_only or blocked.

---

## What Must Not Be Inferred

- Do not infer valid contrasts from sample titles alone — all comparisons are formally classified in this report.
- Do not infer that approved comparisons imply any particular statistical method is ready to execute — method readiness depends on Phase 03 matrix status and Phase 05 object construction.
- Do not infer that aged-vs-young comparisons are executable from current processed matrices — Phase 03 blocks raw-count-dependent pseudobulk for this comparison.
- Do not infer that individual mouse-level replication exists — all inference is at the pooled experiment level.
- Do not infer that Sham D02 baseline is equivalent to Sham D14 — Sham D14 does not exist; D02 sham used as baseline for D14 comparisons mixes time and condition effects.
- Do not infer that cross-tissue comparisons are formally valid — different FACS, pooling, and dissociation protocols confound tissue effects with technical processing.
- Do not infer that sex effects can be separated from age in aged-vs-young comparisons — young is male-only, aged has both sexes with n=1–2 per stratum.
- Do not infer that Harmony integration is approved for execution — batch/set structure is recorded as a covariate for Phase 05 planning only.

---

## Files Created or Updated

| File | Action |
|------|--------|
| `docs/phase04_sample_design_validation.md` | Created |

## Files Intentionally Not Touched

- All files under `data/` — not modified
- `config/project.yml` — not modified
- `AGENTS.md`, `plan.md`, `README.md` — not modified
- `docs/phase01_data_inventory_metadata_audit.md` — not modified
- `docs/phase02_source_paper_method_audit.md` — not modified
- `docs/phase03_matrix_format_validation.md` — not modified

---

## Next Recommended Phase

**Phase 05: Seurat Object Construction Strategy** — plan object construction using Phase 03 matrix format status and Phase 04 design validation. Define permitted assay/layer use, metadata joins, sample identifiers, batch variables, and blocked operations.
