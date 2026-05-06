# Decision Log: Phase 11e Sirpa Visualization

**Phase**: 11e — Supplemental Sirpa GSM-Level Visualization
**Date**: 2026-05-05

---

## Decision 1: Visualization Scope

| Field | Value |
|-------|-------|
| Decision | Create supplemental plots for Sirpa in young male brain Mg, NOT new DE |
| Evidence | User request; Phase 11b PASS; post-remediation results available |
| Policy category | `exploratory deviation` |
| Risk | Plots could be misinterpreted as confirmatory sample-level inference |
| Mitigation | All captions, README, and report explicitly state "supplemental visualization only" |
| Final choice | Proceed with supplemental visualization |

## Decision 2: Reuse Phase 11d Cd47 Cell Subset

| Field | Value |
|-------|-------|
| Decision | Use the same 6000-cell Mg plotting subset from Phase 11d Cd47 manifest |
| Evidence | Same max.cells.per.ident=2000, random.seed=1 parameters; enables direct comparison with Cd47 |
| Policy category | `paper-faithful` |
| Risk | None — uses identical cell barcodes |
| Final choice | Read cell barcodes from Phase 11d manifest |

## Decision 3: JoinLayers on Subset Only (User Correction #1)

| Field | Value |
|-------|-------|
| Decision | JoinLayers on 6000-cell subset only, NOT on full 55,268-cell brain object |
| Evidence | User correction; Phase 11d enhanced resource management pattern |
| Policy category | `paper-faithful` |
| Risk | None — avoids unnecessary memory peak |
| Final choice | Subset first, then JoinLayers |

## Decision 4: Actual Cell Barcode Matching (User Correction #2)

| Field | Value |
|-------|-------|
| Decision | Verify all(cell_barcodes %in% colnames(brain_object)) == TRUE; stop on failure |
| Evidence | User correction; format check alone is insufficient |
| Policy category | `paper-faithful` |
| Risk | None — strict matching prevents silent data loss |
| Final choice | all() check with stop on unmatched barcodes |

## Decision 5: Full DE Annotation Columns (User Correction #3)

| Field | Value |
|-------|-------|
| Decision | Include pct.1, pct.2, numerator_group, denominator_group, ident_1_group, ident_2_group in DE annotation TSV |
| Evidence | User correction; pct.1 alone is insufficient for interpretation |
| Policy category | `paper-faithful` |
| Risk | None — more complete annotation |
| Final choice | Full column set with interpretation note for StrokeD02-vs-StrokeD14 |

## Decision 6: Figure Captions Use "SIRPalpha (Sirpa)" (User Correction #4)

| Field | Value |
|-------|-------|
| Decision | All figure titles/captions use "SIRPalpha (Sirpa)" to clarify gene symbol |
| Evidence | User correction; avoids reader confusion about which gene |
| Policy category | `accepted modernized deviation` |
| Risk | None — improves clarity |
| Final choice | Display label = "SIRPalpha (Sirpa)", code gene symbol = "Sirpa" |

## Decision 7: Positive-Only Violin is Supplementary (User Correction #5)

| Field | Value |
|-------|-------|
| Decision | Positive-only violin marked as SUPPLEMENTARY; bubble-scatter is main recommended figure |
| Evidence | User correction; positive-only violin excludes Sirpa-negative cells |
| Policy category | `accepted modernized deviation` |
| Risk | Could mislead if interpreted as full Mg distribution |
| Mitigation | Caption explicitly states "SUPPLEMENTARY FIGURE" and "excludes Sirpa-negative cells" |
| Final choice | Bubble-scatter = main; positive-only violin = supplementary |

## Decision 8: Careful Interpretation Notes (User Correction #6)

| Field | Value |
|-------|-------|
| Decision | No overclaiming; Phase 11b MAST results described as "suggest higher expression at effect-size level" with explicit note that Sham comparisons did not pass Bonferroni correction |
| Evidence | User correction; padj=1 does not mean "no difference" |
| Policy category | `paper-faithful` |
| Risk | Overinterpretation of exploratory cell-level DE |
| Mitigation | Interpretation notes use careful language; detection fraction vs continuous expression discrepancy explained |
| Final choice | Careful, non-overclaiming interpretation language |

## Decision 9: Error Bars Show Min-Max Range (Not SEM)

| Field | Value |
|-------|-------|
| Decision | Error bars in dot/superplots show min-max range across n=4 pooled experiments per group |
| Evidence | User specification; min-max range preferred over SEM |
| Policy category | `accepted modernized deviation` |
| Risk | Min-max from n=4 is wide; may obscure central tendency |
| Mitigation | Caption explicitly states "error bars = min-max range across 4 pooled experiments" |
| Final choice | Use min-max range; add clear caption |

## Decision 10: Group Color Fill for Points

| Field | Value |
|-------|-------|
| Decision | Dot/superplot points use group color fill (Wong palette) with black border |
| Evidence | User specification; improves visual distinction vs white fill |
| Policy category | `accepted modernized deviation` |
| Risk | None — visual improvement |
| Final choice | Group color fill, black border, Wong palette
