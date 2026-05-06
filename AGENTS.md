# AGENTS.md

## Project Identity

This project is `GSE225948_brain_blood_scRNA_stroke`, a planning-first workspace for GEO `GSE225948` and BioProject `PRJNA938082`. The source paper is `references/Source_paper.pdf`. Current local data consist of GEO processed files, metadata tables, validated Seurat objects, and exploratory Phase 11b results.

Current status: phases through 11d have been completed. Phase 11b executed exploratory cell-level MAST DE for approved parent-label comparisons, including the 2026-05-03 `max.cells.per.ident=2000` remediation. Phase 11d supplemental Cd47 visualization completed 2026-05-04 (bubble and violin plots for young male brain Mg). Phase 11d enhanced visualization remediation completed 2026-05-04 (4 enhanced figures + 2 enhanced TSVs: dot/superplots, bubble-scatter, positive-only violin; reads only Phase 11d TSVs, no Seurat object loading). These results and plots remain exploratory and are not confirmatory sample-level inference.

The processed matrix format is `preliminary_processed_noninteger_units_uncertain`. Do not treat processed matrices as raw UMI counts. Raw-count-dependent methods remain blocked unless raw counts are obtained or a later decision log justifies a method-supported alternative.

## Sample Unit and Replicate Terminology

Use `docs/SAMPLE_UNIT_REFERENCE.md` as the canonical reference for sample and replicate wording.

- A GSM is one independent pooled experiment / Drop-seq library / SRA run / BioSample-level sample represented locally by one processed count file and one processed metadata file.
- Young brain: each condition has n = 4 independent GSM-level pooled biological replicate experiments. Each brain GSM was generated from 4-5 pooled brain hemispheres.
- Young blood: Sham D02 and Stroke D02 each have n = 4 GSM-level pooled experiments; Stroke D14 has n = 3. Each blood GSM pools blood from two mice.
- Aged brain is sparse (n = 1-2 per sex/condition/time stratum); aged blood is absent.
- Individual mouse-level expression values are not recoverable after pooling. Do not write "per mouse", "each mouse", or "4/4 mice" for the GEO processed scRNA-seq samples.
- `replicate1`-`replicate4` are replicate set/batch labels, not longitudinal repeated measures on the same animal.

## Required Reading Order for Every New Phase

Before starting any new phase, read:

1. `AGENTS.md`
2. `plan.md`
3. `docs/ANALYSIS_BOUNDARIES.md`
4. `docs/METHOD_REFERENCE_POLICY.md`
5. upstream validation outputs required by the current phase
6. `references/Source_paper.pdf` sections relevant to the current phase
7. official references listed in `docs/OFFICIAL_REFERENCES_TO_CHECK.md` for the method area

If upstream validation outputs do not exist, stop and create a planning note rather than starting downstream analysis.

## Non-Negotiable Rules

- Do not directly start new analysis when entering the project.
- Do not read large matrices, run Seurat/Scanpy, download FASTQ, install packages, or modify data files unless a later phase explicitly authorizes it.
- Start with data inventory, paper audit, and matrix validation.
- Do not guess cell-type naming, condition labels, grouping variables, thresholds, comparisons, or statistical models.
- Do not merge, rename, collapse, or reinterpret cell annotations without evidence and a recorded decision.
- Treat microglia, astrocytes, and neurons only as **focus hints pending validation** and **biological priorities, not assumed detected cell types**.
- Do not promise differential expression, pseudobulk, trajectory, cell-cell communication, or focus-cell-type analysis before validation gates pass.
- Use R as the primary implementation language for formal analysis. Python/Scanpy is conceptual reference only unless a later decision log justifies otherwise.

## Evidence Requirements

Every method choice must cite or record support from at least one of:

- `references/Source_paper.pdf`, highest priority;
- GEO/SRA metadata or local validation outputs;
- official package documentation or authoritative guide;
- bioskill guidance as implementation support, never as replacement for project evidence.

When a task involves uncertain evidence, conflicting phase outputs, method selection, or a transition from planning to execution, use the local 求是/qiushi skill framework when available. In this workspace, `arming-thought` is the primary 实事求是/qiushi router; use it, and any clearly relevant downstream qiushi skill, only when it materially improves judgment or validation. Qiushi skills supplement the evidence hierarchy; they never replace the source paper, official documentation, or local validation outputs.

When a method deviates from the source paper, classify it using `docs/METHOD_REFERENCE_POLICY.md`:

- `paper-faithful`
- `accepted modernized deviation`
- `data-constrained deviation`
- `exploratory deviation`
- `unsupported, do not run`

## Phase Gates

Each phase must define and preserve:

- input files or upstream outputs used;
- output files produced;
- validation method;
- stop conditions;
- what must not be inferred;
- limitations and unresolved questions.

No downstream phase may proceed if its required upstream validation gate failed or is missing.

## Data and Annotation Rules

- Use `data/metadata/sample_metadata.tsv`, `data/metadata/SraRunTable.csv`, and `data/metadata/processed_files_manifest.tsv` for inventory-level work.
- Do not inspect full expression matrices unless the current phase explicitly authorizes it.
- Do not assume `*_counts.csv.gz` contains raw UMI counts. The current matrix status is `preliminary_processed_noninteger_units_uncertain`.
- Cell-level annotations in processed metadata must be audited before use. Annotation fields such as `parent` or `sub.celltype`, if present, are candidate labels pending validation.
- Do not translate, harmonize, or simplify labels without paper support, metadata support, and a decision-log entry.

## Resource Management Rules

Memory and file management are required in Phase 03 and every later phase.

- Do not load full expression matrices unless the current phase explicitly authorizes it.
- Prefer headers, manifests, metadata summaries, streaming previews, sparse formats, or chunked reads over full in-memory loading.
- Do not stream through full counts matrices for convenience checks, including full `zcat ... | wc -l`, unless the phase explicitly authorizes it.
- Before any full matrix read or object construction, estimate input size, expected object size, RAM need, temporary disk use, and cleanup plan.
- For R/Seurat work, record object sizes after creation and after major transformations.
- Avoid dense conversion of sparse matrices unless explicitly justified and approved by the phase.
- Use pilot/sample-level validation before all-sample execution.
- Remove temporary objects when no longer needed and save only approved outputs.
- Do not modify files under `data/`.
- Keep generated outputs in phase-specific approved locations such as `docs/`, `logs/`, `results/`, or `objects/`, using clear phase prefixes such as `phase03_`.
- Record every created output in the phase report.
- Do not overwrite prior phase outputs without stating the reason and confirming the action is within scope.
- Do not create large intermediate files without documenting purpose, expected size, location, and retention policy.
- If temporary files are created, document whether they were removed or retained.
- Keep raw inputs, derived objects, reports, logs, and figures separated.

For Phase 03 specifically, header inspection of all 29 count files is allowed, but full counts file streaming, full row counting, dense matrix loading, and object construction are not allowed. The Phase 03 report must include a resource-management note stating what was read, what was not read, and whether any intermediate files were created.

## Reporting Rules for Every Modification

Every Codex change must summarize:

- inputs inspected;
- files created or updated;
- files intentionally not touched;
- validation checks run;
- memory and file-management actions;
- residual limitations.

If a phase produces a decision, add or update a decision-log record using `docs/DECISION_LOG_TEMPLATE.md`.

## Safe Next Action

The next recommended project action is to resolve the current user-requested documentation or visualization task using existing validated outputs only. New downstream analysis requires an explicit phase gate, source-paper evidence, method documentation, and a decision log where appropriate.
