# Processed GEO File Format Notes

This document records the local GEO processed file organization for GEO `GSE225948` / BioProject `PRJNA938082`. It does not make any raw-count claim.

Phase 03 and later governance now classify the processed matrix format as `preliminary_processed_noninteger_units_uncertain`. Older local notes that suggested normalized/log-scale values are not sufficient by themselves; downstream use must follow Phase 03, Phase 05b, Phase 11, and decision-log constraints.

## Source

Processed files were extracted from `data/raw_geo/GSE225948_RAW.tar`, which was downloaded from GEO.

## File Pairing

Each current sample appears to have two processed GEO files:

- `{GSM_accession}_{sample_id}_counts.csv.gz`
- `{GSM_accession}_{sample_id}_metadata.csv.gz`

These file names are inventory facts only. The `counts` suffix must not be interpreted as proof of raw UMI counts.

## Counts CSV: Validated With Constraints

Phase 03 validated the processed files sufficiently for constrained object construction, but the `counts` suffix must still not be read as raw UMI evidence. Current constraints:

- expression values are processed non-integer values with uncertain units;
- raw UMI counts are not available from these processed matrices;
- Seurat objects use the `v5_empty_counts` pattern, with processed expression in the `data` layer and no raw-count semantics in `counts`;
- raw-count-dependent pseudobulk or DE methods remain blocked from these files.

## Metadata CSV: Validated With Constraints

Phase 06 and Phase 07 audited the metadata fields used later in the project. Relevant fields include:

- cell barcode row names or first column;
- `study.ident`;
- `nCount_RNA`;
- `nFeature_RNA`;
- `percent.mt`;
- `tissue`;
- `organism`;
- `strain`;
- `sex`;
- `age`;
- `treatment`;
- `Replicate`;
- `Sample_description`;
- `sub.celltype`;
- `parent`.

Annotation fields such as `sub.celltype` and `parent` were audited in Phase 07 and mapped to source-paper terminology. Any new annotation reinterpretation still requires source-paper support and a decision log.

## Downstream Use Boundary

The processed files are usable only under the constraints already approved by later phases. Raw-count-dependent DE or pseudobulk must not be run unless raw counts are obtained or a documented method-supported alternative is approved.

For sample-unit wording, use `docs/SAMPLE_UNIT_REFERENCE.md`: each GSM is one pooled experiment, not one individual mouse.

## Focus Cell Type Boundary

Microglia is validated as source-paper-supported and metadata-detected for later planning. Astrocytes are limitation-only and neurons are unsupported in current annotations. See Phase 07 and Phase 08 reports for the current status.
