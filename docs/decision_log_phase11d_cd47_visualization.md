# Decision Log: Phase 11d Cd47 Visualization

**Phase**: 11d — Supplemental Cd47 GSM-Level Visualization
**Date**: 2026-05-04

---

## Decision 1: Visualization Scope

| Field | Value |
|-------|-------|
| Decision | Create supplemental bubble and violin plots for Cd47 in young male brain Mg, NOT new DE |
| Evidence | User request; Phase 11b PASS; post-remediation results available |
| Policy category | `exploratory deviation` |
| Risk | Plots could be misinterpreted as confirmatory sample-level inference |
| Mitigation | All captions, README, and report explicitly state "supplemental visualization only; not a new DE analysis" |
| Final choice | Proceed with supplemental visualization |

## Decision 2: max.cells.per.ident = 2000 for Plotting Subset

| Field | Value |
|-------|-------|
| Decision | Use `max.cells.per.ident = 2000` per group for the plotting subset, matching Phase 11b remediation |
| Evidence | Source paper Methods: `max.cells.per.ident = 2,000`; Phase 11b method manifest confirms `max.cells.per.ident=2000` and `random.seed=1` |
| Policy category | `paper-faithful` |
| Risk | Random subsampling changes per-GSM cell counts; GSM7060821 has only 58 total Mg cells |
| Mitigation | Document subset parameters; record deterministic seed; manifest captures selected barcodes |
| Final choice | Use `set.seed(1)` and `max.cells.per.ident = 2000` |

## Decision 3: Cd47-Positive Threshold

| Field | Value |
|-------|-------|
| Decision | Define Cd47-positive as processed/log-normalized expression > 0 |
| Evidence | RNA data layer stores log-normalized processed values; > 0 is the standard threshold for "expressing" in this context |
| Policy category | `accepted modernized deviation` |
| Risk | Threshold is not derived from raw UMI counts; expression > 0 in processed space may not equal biological detection |
| Mitigation | Document threshold definition in README and report; note this is NOT raw UMI detection |
| Final choice | Use `expression > 0` as Cd47-positive threshold |

## Decision 4: GSM-Level Summary from Plotting Subset

| Field | Value |
|-------|-------|
| Decision | Compute GSM-level summaries (n_cells, % Cd47+, mean Cd47) from the maxcells2000 plotting subset, not all cells |
| Evidence | Plotting subset matches Phase 11b subsampling; summary from subset aligns with displayed distributions |
| Policy category | `paper-faithful` |
| Risk | GSM cell counts in the subset reflect subsampling proportions, not full cell counts |
| Mitigation | Document that summaries are from the maxcells2000 subset; label file accordingly |
| Final choice | Use maxcells2000 subset for GSM-level summaries |

## Decision 5: Color Palettes

| Field | Value |
|-------|-------|
| Decision | Bubble plot: viridis (sequential, colorblind-safe). Violin plot: Wong palette (#0072B2, #D55E00, #009E73) |
| Evidence | Official viridis documentation; Wong (2011) colorblind-safe palette; OFFICIAL_REFERENCES_TO_CHECK.md lists viridis |
| Policy category | `accepted modernized deviation` |
| Risk | Minimal — palette choice does not affect data interpretation |
| Final choice | viridis for bubble, Wong for violin |

## Decision 6: Violin Plot GSM-Level Points

| Field | Value |
|-------|-------|
| Decision | Overlay GSM-level mean Cd47 expression as white-filled circles on violin distributions |
| Evidence | User specification; ggplot2 `geom_point()` pattern from visualization skills |
| Policy category | `accepted modernized deviation` |
| Risk | Points show mean expression, not full distribution; may emphasize outliers |
| Mitigation | Caption states "overlaid points are GSM-level pooled experiments" |
| Final choice | Overlay GSM-level summary points on violin |

---

## Enhanced Visualization Decisions (2026-05-04)

## Decision 7: Enhanced Script Reads TSVs Only (No Seurat Object)

| Field | Value |
|-------|-------|
| Decision | Enhanced script reads only existing Phase 11d TSVs (sample_summary + cell_manifest); does NOT load Seurat object |
| Evidence | All needed data (GSM-level summaries + cell-level expression) already in Phase 11d TSV outputs |
| Policy category | `paper-faithful` |
| Risk | None — avoids unnecessary object loading |
| Final choice | TSV-only approach; saves ~2 GB memory and minutes of load time |

## Decision 8: Error Bars Show SEM Across Pooled Experiments

| Field | Value |
|-------|-------|
| Decision | Error bars in dot/superplots show SEM (standard error of the mean) across n=4 pooled experiments per group |
| Evidence | Standard visualization practice; ggplot2 stat_summary guidance |
| Policy category | `accepted modernized deviation` |
| Risk | SEM from n=4 is wide; may underestimate group differences |
| Mitigation | Caption explicitly states "error bars = SEM across 4 pooled experiments" |
| Final choice | Use SEM; add clear caption |

## Decision 9: Per-Mouse Wording Rule (User-Modified)

| Field | Value |
|-------|-------|
| Decision | No misleading per-mouse wording; allowed phrases include "not one mouse", "not single mouse", "mouse-level expression cannot be recovered" |
| Evidence | User request; SAMPLE_UNIT_REFERENCE.md |
| Policy category | `paper-faithful` |
| Risk | Simple "grep for mouse" would incorrectly flag valid disclaimers |
| Final choice | Validation allows disclaimers that explicitly negate per-mouse interpretation |

## Decision 10: Enhanced Plot Caption Language

| Field | Value |
|-------|-------|
| Decision | Enhanced plots include explicit statement: "Current data do NOT support '4/4 Stroke pooled experiments all exceed 4/4 Sham pooled experiments'" |
| Evidence | Group-level heterogeneity visible in all enhanced plots; StrokeD02 GSM7060820 (14.71%) is near Sham baseline |
| Policy category | `paper-faithful` |
| Risk | Overclaiming from visual patterns |
| Final choice | Use accurate descriptive language about heterogeneity; no all-or-none claims |
