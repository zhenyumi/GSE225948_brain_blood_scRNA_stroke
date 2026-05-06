# Focus Cell Types

This document records focus-cell-type governance for GEO `GSE225948` and BioProject `PRJNA938082`. Phases 07 and 08 have now audited the focus hints.

Current status:

- Microglia (`Mg`) is source-paper-supported and metadata-detected; it is feasible for later planning within approved young brain comparisons.
- Astrocytes are `limitation_only`: not detected in current metadata labels and not supported by the source-paper FACS design for focused analysis.
- Neurons are `unsupported`: not detected in current metadata labels; `Neu` means neutrophils, not neurons.

For sample-unit wording, use `docs/SAMPLE_UNIT_REFERENCE.md`.

## Why These Are Focus Hints

These cell types were biological priorities for later consideration because the project concerns brain and blood single-cell RNA-seq in experimental stroke. Their presence, names, reliability, and sample support have now been evaluated in Phase 07 and Phase 08; any new focused analysis still needs its own method gate.

## Presence Validation Plan

Future phases must check:

- whether metadata contains cell annotation fields such as `parent`, `sub.celltype`, or equivalent;
- whether any field contains paper-supported names corresponding to microglia, astrocytes, or neurons;
- whether exact names differ from expected biological names;
- whether labels are present across enough samples and groups for any later question;
- whether annotation confidence is documented by the paper or metadata provenance;
- whether the matrix and design support the proposed downstream method.

## Metadata Fields To Audit

Candidate fields to inspect after Phase 01 and Phase 07 include:

- sample identifiers: `geo_accession`, `gsm`, `srr`, `biosample`, `bioproject`;
- sample design fields: `tissue_or_source`, `condition`, `time_point`, `age_group`, `sex`, `replicate`;
- cell-level metadata fields from processed GEO metadata, including candidate annotation columns if present;
- source-paper terminology for cell sorting, clusters, parent labels, sub-cell labels, and figure/table annotations.

Do not merge or rename metadata fields during this audit.

## Literature Confirmation Needed

The source paper must be checked for:

- whether these cell types were present, enriched, sorted, annotated, excluded, or not discussed;
- exact names used for cell populations;
- marker or annotation evidence used by the authors;
- whether brain and blood samples were analyzed separately or together;
- limitations that affect these focus hints.

## When Focused Analysis Is Allowed

Focused analysis may be planned only if all conditions are met:

- Phase 03 approves the matrix for the intended method;
- Phase 04 approves relevant sample-level comparisons;
- Phase 07 approves annotation fields and labels;
- Phase 08 confirms presence, sufficient cells, sufficient samples, and paper-supported naming;
- the method is labeled under `docs/METHOD_REFERENCE_POLICY.md`;
- a decision-log entry records evidence and limitations.

## When To Stop

Stop and write only a limitation if:

- a focus hint is absent from metadata and the source paper does not support a mapping;
- astrocytes or neurons are absent, too sparse, or annotation reliability is unresolved;
- microglia are absent, too sparse, or annotation reliability is unresolved;
- sample-level replicate support is inadequate for the proposed comparison;
- matrix format blocks the proposed method;
- the analysis would require guessing cell-type identity from expected biology.
