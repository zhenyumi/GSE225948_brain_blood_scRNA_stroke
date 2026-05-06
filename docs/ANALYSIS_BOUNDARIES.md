# Analysis Boundaries

This project is in planning-first governance mode for GEO `GSE225948`, BioProject `PRJNA938082`, and source paper `references/Source_paper.pdf`. Phases through 11c have been completed, including exploratory Phase 11b cell-level MAST DE. Those DE results are not confirmatory sample-level inference.

## Current Boundaries

- Do not run new formal analysis unless a later phase explicitly authorizes it.
- Do not read large matrices during planning.
- Do not run Seurat or Scanpy.
- Do not download FASTQ files.
- Do not install new packages.
- Do not modify files under `data/`.
- Do not infer biological conclusions from file names, metadata hints, or expected biology.

## Matrix Boundary

The GEO processed matrix format is `preliminary_processed_noninteger_units_uncertain`. Phase 05b objects use the Seurat v5 `v5_empty_counts` pattern: the `data` layer stores processed expression values and the `counts` layer is not raw UMI.

Do not assume:

- raw UMI counts are available;
- normalized values are suitable for raw-count-dependent methods;
- `*_counts.csv.gz` means raw count matrix;
- object construction is approved;
- pseudobulk differential expression is approved.

If Phase 03 finds the matrices are not raw counts, raw-count-dependent DE or pseudobulk must not be run unless raw counts are obtained or a documented method-supported alternative is approved.

## Design Boundary

Formal sample-level statistical conclusions require Phase 04 validation of replicate structure and confounders. If replicate support is missing or a comparison is confounded, that comparison must be descriptive only or unsupported.

Use `docs/SAMPLE_UNIT_REFERENCE.md` for sample-unit terminology. A biological replicate in the current GEO processed scRNA-seq data means a **GSM-level pooled experiment**, not an individual mouse. Young brain n = 4 means four independent pooled GSM-level experiments per condition, each generated from 4-5 pooled hemispheres. Young blood n = 4 or n = 3 means GSM-level pooled blood experiments, each generated from blood pooled from two mice. Do not label sample-level plots as "per mouse".

## Supplemental Visualization Boundary

Supplemental plots such as planned Phase 11d may visualize already validated objects and active post-remediation Phase 11b results only after an explicit phase gate. They must not run new DE, must not modify active Phase 11b results, must not use archived pre-`max.cells.per.ident=2000` outputs as active input, and must label GSM-level pooled experiments correctly.

## Annotation Boundary

Cell-type labels must be audited before use. Do not rename, merge, collapse, or reinterpret labels without source-paper support, local data support, official documentation support where relevant, and a decision-log entry.

Microglia, astrocytes, and neurons are **focus hints pending validation** and **biological priorities, not assumed detected cell types**.

## Unsupported By Default

The following are not approved until later validation gates explicitly justify them:

- new differential expression beyond explicitly approved Phase 11b outputs;
- pseudobulk analysis;
- cell-type-specific stroke response analysis;
- composition or abundance modeling;
- pathway/gene set analysis;
- brain-blood comparison;
- cell-cell communication;
- trajectory or pseudotime analysis;
- focused analysis of microglia, astrocytes, or neurons.

## Evidence Grading

Every later conclusion must be graded by support:

- source-paper support;
- local data support;
- official documentation support;
- deviation category from `docs/METHOD_REFERENCE_POLICY.md`;
- limitation level.
