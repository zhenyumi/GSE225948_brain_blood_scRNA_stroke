# Method Reference Policy

This project is planning-first and governance-controlled for GEO `GSE225948` and BioProject `PRJNA938082`. The source paper is `references/Source_paper.pdf`. Current data include GEO processed files, metadata, validated Seurat objects, and exploratory Phase 11b outputs. The processed matrix format is `preliminary_processed_noninteger_units_uncertain`; raw-count-dependent methods remain blocked unless raw counts are obtained or a later decision log justifies a method-supported alternative.

## Evidence Hierarchy

1. **Source paper first**: `references/Source_paper.pdf` is the highest-priority scientific authority for experimental design, methods, annotations, comparisons, and limitations.
2. **Official data records**: GEO, SRA, BioProject, local manifests, and validation outputs define what is actually available.
3. **Official method documentation**: package websites, Bioconductor manuals, Seurat documentation, OSCA, and sc-best-practices guide implementation details.
4. **Authoritative guides**: community best-practice references may support modernized workflows when the paper is incomplete.
5. **Bioskill guidance**: use bioskills as implementation scaffolding, never as a substitute for source-paper or official documentation.

For sample-unit wording, use `docs/SAMPLE_UNIT_REFERENCE.md`: GSM-level pooled experiments are the biological replicate unit; individual mouse-level expression is not recoverable from the current processed matrices.

## Deviation Categories

Every method choice must be labeled:

| Category | Meaning | Allowed action |
|----------|---------|----------------|
| `paper-faithful` | Matches the source paper and local data support it | May be planned for reproduction |
| `accepted modernized deviation` | Differs from the paper but is supported by official modern documentation and preserves the scientific question | May be planned with explicit rationale |
| `data-constrained deviation` | Required because current local data lack raw FASTQ, raw counts, or paper intermediates | May be planned with limitations |
| `exploratory deviation` | Not a paper reproduction; used for hypothesis generation only | May be planned only with exploratory labeling |
| `unsupported, do not run` | Lacks source-paper, data, or documentation support | Must not be run |

## Required Method Record

Each future method decision must record:

- decision and date;
- evidence from `references/Source_paper.pdf`;
- local data or validation support;
- official documentation support;
- deviation category;
- risk and limitation;
- final choice.

Use `docs/DECISION_LOG_TEMPLATE.md`.

## Matrix-Dependent Methods

Raw-count-dependent methods, including many pseudobulk differential expression workflows, require validated raw counts or a documented method-supported substitute. If Phase 03 finds the GEO processed matrices are not raw counts, raw-count-dependent DE or pseudobulk must not be run unless raw counts are obtained.

## Focus Cell Type Policy

Microglia, astrocytes, and neurons are **focus hints pending validation** and **biological priorities, not assumed detected cell types**. Any focused method requires confirmed metadata labels, paper terminology, annotation reliability, sample support, and cell count support.
