# Phase 11d: Supplemental Cd47 GSM-Level Visualization Plan

**Phase**: 11d - Supplemental Cd47 GSM-Level Visualization
**Date**: 2026-05-04
**Status**: PLANNED_PROMPT_READY

---

## Purpose

Phase 11d is a supplemental visualization phase for `Cd47` in young male brain microglia (`parent == "Mg"`). It will produce one grouped bubble plot and one grouped violin plot ordered as:

1. `Sham D02`
2. `Stroke D02`
3. `Stroke D14`

This phase is **not** a main analysis pipeline phase. It does not create new DE results, does not run FindMarkers/MAST, does not modify Phase 11b tables, and does not change Phase 11b interpretation. It is a visual companion to the post-remediation Phase 11b results.

---

## Non-Negotiable Provenance Rule

All Phase 11d DE annotations and any reported Phase 11b statistics must come from the active post-remediation Phase 11b outputs generated with:

- `max.cells.per.ident = 2000`
- `random.seed = 1`
- `min.pct = 0.1`
- `only.pos = FALSE`
- `logfc.threshold = 0`
- `test.use = "MAST"`

Before execution, the script must verify `docs/phase11b_method_manifest.tsv` contains `max.cells.per.ident` equal to `2000` and `random.seed` equal to `1`. It must not read or use `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` except to explicitly confirm it is not used.

---

## Required Inputs

| Input | Purpose |
|---|---|
| `AGENTS.md` | Governance and no-data-modification rules |
| `plan.md` | Phase ordering and Phase 11d boundary |
| `docs/ANALYSIS_BOUNDARIES.md` | Interpretation boundaries |
| `docs/METHOD_REFERENCE_POLICY.md` | Evidence and deviation categories |
| `docs/SAMPLE_UNIT_REFERENCE.md` | GSM-level pooled experiment terminology |
| `references/Source_paper.pdf` | Source-paper authority for pooling and MAST parameters |
| `docs/phase04_sample_design_validation.md` | Young brain n = 4 pooled GSM-level experiments per group |
| `docs/phase07_annotation_audit.md` | `Mg` parent label support |
| `docs/phase08_focus_cell_type_feasibility.md` | Microglia feasibility |
| `docs/phase11_de_method_review.md` | Phase 11 DE method and direction convention |
| `docs/phase11b_de_execution_report.md` | Phase 11b post-remediation report |
| `docs/phase11b_method_manifest.tsv` | Must verify `max.cells.per.ident=2000` |
| `results/phase11b/de_tables/*Mg.csv` | Post-remediation Cd47 DE annotations only |
| `objects/phase05b/brain_merged_seurat.rds` | Source for Cd47 expression visualization |

---

## Planned Outputs

| Output | Required path |
|---|---|
| R plotting script | `scripts/phase11d_cd47_visualization/phase11d_plot_cd47_mg.R` |
| Execution log | `logs/phase11d_cd47_visualization_log.md` |
| Phase report | `docs/phase11d_cd47_visualization_report.md` |
| Decision log | `docs/decision_log_phase11d_cd47_visualization.md` |
| Bubble plot | `results/phase11d_cd47_visualization/phase11d_cd47_mg_grouped_bubble.png` and `.pdf` |
| Violin plot | `results/phase11d_cd47_visualization/phase11d_cd47_mg_grouped_violin.png` and `.pdf` |
| Sample summary | `results/phase11d_cd47_visualization/phase11d_cd47_mg_sample_summary_maxcells2000.tsv` |
| Cell subset manifest | `results/phase11d_cd47_visualization/phase11d_cd47_mg_cell_subset_manifest.tsv` |
| Result README | `results/phase11d_cd47_visualization/README.md` |

If any Phase 11d outputs already exist, archive them before overwrite under `results/archive/phase11d_cd47_visualization_pre_rerun_YYYYMMDD_HHMMSS/`.

---

## Visualization Specification

### Grouped Bubble Plot

- Single panel.
- X-axis: `Sham D02`, `Stroke D02`, `Stroke D14`.
- Y-axis: GSM-level pooled experiment label, preferably `replicate1 GSM...` through `replicate4 GSM...`.
- One circle = one GSM-level pooled experiment, not one mouse.
- Circle size = percent Cd47-positive Mg cells in the Phase 11d maxcells2000 plotting subset.
- Circle color = mean Cd47 processed expression in the same subset.
- Continuous color palette: `viridis` or `cividis`.
- Caption must state: `Each circle is one GSM-level pooled experiment, not one mouse. Supplemental visualization only; not a new DE analysis. Cell-level plotting subset uses max.cells.per.ident=2000 and random.seed=1.`

### Grouped Violin Plot

- Single panel.
- X-axis: `Sham D02`, `Stroke D02`, `Stroke D14`.
- Y-axis: Cd47 processed expression from the Seurat RNA `data` layer.
- Violin layer: cell-level Cd47 expression using the Phase 11d maxcells2000 plotting subset.
- Overlay GSM-level summary points from the same subset.
- Group fill colors should be colorblind-friendly and conservative:
  - `Sham D02`: `#0072B2`
  - `Stroke D02`: `#D55E00`
  - `Stroke D14`: `#009E73`
- Do not use red/green as the only contrast; avoid rainbow palettes.

---

## Maxcells2000 Plotting Rule

Phase 11d must use a deterministic cell-level plotting subset aligned with Phase 11b remediation:

- `set.seed(1)`
- cap at `max.cells.per.ident = 2000` per display group (`ShamD02`, `StrokeD02`, `StrokeD14`)
- record all selected cell barcodes and sample/GSM membership in `phase11d_cd47_mg_cell_subset_manifest.tsv`

The script may compute an optional all-cells sensitivity table, but the primary plots and primary sample summary must use the maxcells2000 subset.

---

## Stop Conditions

Stop before plotting if any of the following occur:

1. `docs/phase11b_method_manifest.tsv` does not contain `max.cells.per.ident=2000` and `random.seed=1`.
2. Required active Phase 11b Mg DE CSVs are missing.
3. Any Phase 11b DE annotation is read from `results/archive/`.
4. `objects/phase05b/brain_merged_seurat.rds` is missing.
5. `Cd47` is absent from the brain object RNA `data` layer.
6. `Mg` parent label or young male group metadata cannot be verified.
7. The three groups do not resolve to 4 GSM-level pooled experiments each.
8. Any operation would modify `data/`, `objects/`, or active Phase 11b result files.
9. Any text labels sample points as mice rather than GSM-level pooled experiments.

---

## What Must Not Be Inferred

- Do not infer new differential expression.
- Do not infer sample-level statistical significance.
- Do not infer individual mouse-level expression.
- Do not infer mechanism, causality, biomarker validity, pathway activation, tissue-level abundance, or composition change.
- Do not treat the grouped violin as sample-level inference; it is a cell-level distribution display with GSM-level summaries overlaid.

---

## Prompt

The execution prompt for opencode is stored at:

`docs/phase11d_cd47_visualization_prompt.txt`

