# Pipeline Roadmap

This roadmap describes dependencies for work on GEO `GSE225948` / BioProject `PRJNA938082`. The project is planning-first and governance-controlled; phases through 11c have been completed, including exploratory Phase 11b cell-level MAST DE. Current data are GEO processed files plus metadata, validated Seurat objects, and Phase 11b result files. Processed matrix status is `preliminary_processed_noninteger_units_uncertain`.

Canonical sample-unit wording is maintained in `docs/SAMPLE_UNIT_REFERENCE.md`: a biological replicate is a GSM-level pooled experiment, not an individual mouse.

## Dependency Flow

```text
Phase 00 governance
  -> Phase 01 data inventory and metadata audit
  -> Phase 02 source paper method audit
  -> Phase 03 matrix format validation
  -> Phase 04 sample and experimental design validation
  -> Phase 05 Seurat object construction strategy
  -> Phase 06 QC audit and cell/sample summaries
  -> Phase 07 annotation audit and cell type presence validation
  -> Phase 08 focus cell type feasibility assessment
  -> Phase 09 paper-faithful reproduction track
  -> Phase 10 exploratory data-driven analysis track
  -> Phase 11 cell-type-specific stroke response analysis, if supported
  -> Phase 11d supplemental Cd47 visualization, not a main pipeline phase
  -> Phase 12 composition and abundance analysis, if supported
  -> Phase 13 gene set/pathway analysis, if supported
  -> Phase 14 brain-blood comparison, if supported
  -> Phase 15 optional cell-cell communication readiness, if justified
  -> Phase 16 optional trajectory readiness, if justified
  -> Phase 17 final report and limitations
```

## Inputs, Outputs, Dependencies

| Stage | Primary inputs | Planned outputs | Depends on |
|-------|----------------|-----------------|------------|
| Governance | README, AGENTS, plan, policy docs | working rules and boundaries | none |
| Inventory | manifests, metadata tables, checksums | inventory and metadata audit | governance |
| Paper audit | `references/Source_paper.pdf` | methods/design/annotation audit | inventory |
| Matrix validation | processed manifests, paper methods, small matrix checks | matrix status and limits | inventory, paper audit |
| Design validation | sample metadata, SRA table, paper audit | approved/descriptive/unsupported comparisons | inventory, paper audit |
| Object strategy | matrix status, design status, Seurat docs | object construction plan | matrix and design validation |
| QC audit | object strategy, metadata QC fields | QC summary plan and threshold policy | object strategy |
| Annotation audit | paper labels, metadata labels | validated annotation field status | QC and paper audit |
| Focus feasibility | annotation audit, design, counts per label | focus-hint feasibility report | annotation and design |
| Analysis tracks | approved upstream reports | planned analyses with stop rules | all relevant validation gates |
| Supplemental visualization | approved objects and post-remediation Phase 11b outputs | descriptive figures with explicit limitations | Phase 11b remediation and sample-unit validation |
| Final report | outputs and decision logs | reproducible report and limitations | approved analyses only |

## Direction Rule

Always validate data before deciding analysis direction. Do not decide thresholds, comparisons, cell types, or statistical methods until the relevant upstream validation gate has passed.

## Focus Hints

Microglia, astrocytes, and neurons remain **focus hints pending validation** and **biological priorities, not assumed detected cell types** until Phase 08 approves their feasibility.
