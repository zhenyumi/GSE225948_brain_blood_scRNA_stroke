# GSE225948 Analysis-Planning Roadmap

This roadmap is for `GSE225948` / BioProject `PRJNA938082`, using `references/Source_paper.pdf` as the highest-priority scientific source. The project remains planning-first and governance-controlled, but phases through 11c have been completed, including exploratory Phase 11b cell-level MAST DE. Current data come from GEO processed files plus metadata. The processed matrix format is `preliminary_processed_noninteger_units_uncertain`.

Microglia, astrocytes, and neurons are **focus hints pending validation** and **biological priorities, not assumed detected cell types**.

**Canonical sample-unit rule**: Use `docs/SAMPLE_UNIT_REFERENCE.md` for replicate wording. A biological replicate in this GEO processed dataset is a GSM-level pooled experiment, not an individual mouse. Young brain n = 4 means four independent pooled GSM-level experiments per condition; each brain GSM was generated from 4-5 pooled hemispheres. Young blood n = 4 for Sham D02/Stroke D02 and n = 3 for Stroke D14 means GSM-level pooled blood experiments; each blood GSM pools blood from two mice.

## Phase 00: Analysis Planning and Project Governance

**Purpose**: Establish planning-only rules, evidence hierarchy, file boundaries, validation gates, and decision logging.

**Required inputs**: `README.md`, `AGENTS.md`, this `plan.md`, `docs/ANALYSIS_BOUNDARIES.md`, `docs/METHOD_REFERENCE_POLICY.md`, `config/project.yml`.

**Planned outputs**: stable planning framework, decision-log template, official reference checklist, and no-analysis governance.

**Key questions**: Are project facts recorded correctly? Are unsupported analyses explicitly blocked? Are focus cell types framed only as hints?

**Method references to check**: Codex best practices, Codex AGENTS.md guide, source paper for scientific scope.

**Validation gate**: All governance files state planning-first boundaries, source-paper priority, and blocked raw-count assumptions; `config/project.yml` records current phase and matrix status flags.

**Stop conditions**: Stop if requested work would alter `data/`, run Seurat/Scanpy, load large matrices, install packages, download FASTQ, or make biological conclusions.

**What must not be inferred**: Do not infer matrix units, cell-type existence, valid comparisons, QC thresholds, or statistical methods.

## Phase 01: Data Inventory and Metadata Audit

**Purpose**: Inventory local files and small metadata tables without reading expression matrices.

**Required inputs**: directory listings, `data/metadata/sample_metadata.tsv`, `data/metadata/SraRunTable.csv`, `data/metadata/processed_files_manifest.tsv`, `data/metadata/download_manifest.tsv`, `checksums/sha256sum.txt`.

**Planned outputs**: inventory report listing files, sizes, accessions, sample count, run count, metadata columns, missing files, and checksum status.

**Key questions**: Which files exist? Which GSM/SRR/BioSample/BioProject identifiers map together? Are there expected count/metadata pairs for each sample? Are data paths stable?

**Method references to check**: GEO/SRA documentation, bioskill guidance for GEO data access, Codex governance docs.

**Validation gate**: Inventory report reconciles GEO accessions, BioProject `PRJNA938082`, sample metadata rows, SRA rows, and processed file manifest rows.

**Stop conditions**: Stop if file pairing is incomplete, metadata tables disagree, checksums fail, or required source files are absent.

**What must not be inferred**: Do not infer expression units, cell-level QC quality, cell-type reliability, or biological comparisons from file names alone.

## Phase 02: Source Paper Method Audit

**Purpose**: Extract paper-supported experimental design, sample definitions, processing workflow, annotation strategy, comparisons, and limitations.

**Required inputs**: `references/Source_paper.pdf`, Phase 01 inventory report, GEO/SRA metadata links recorded locally.

**Planned outputs**: paper audit report with quoted or paraphrased evidence, methods table, comparison table, annotation terminology table, and limitation notes.

**Key questions**: What did the paper analyze? What preprocessing and annotation methods did it report? Which tissue, condition, time, age, sex, and replicate structures were used? Which conclusions depend on raw counts or specific models?

**Method references to check**: source paper first, GEO record, SRA metadata, official methods cited by the paper.

**Validation gate**: Every planned downstream comparison has a source-paper status: reported, implied but unconfirmed, not reported, or unsupported.

**Stop conditions**: Stop if the paper cannot be accessed, methods cannot be extracted reliably, or paper terminology conflicts with local metadata and cannot be resolved.

**What must not be inferred**: Do not infer cell-type naming, thresholds, group labels, or comparisons not documented by the paper or local metadata.

## Phase 03: Matrix Format Validation

**Purpose**: Determine whether GEO processed matrices contain raw counts, normalized values, log-normalized values, or another representation before object construction.

**Required inputs**: Phase 01 inventory, Phase 02 paper audit, `docs/processed_file_format.md`, processed file manifest, small header/sample checks only as approved by the phase.

**Planned outputs**: matrix-format validation report documenting units, orientation, dimensions, metadata barcode compatibility, sparsity/file format expectations, and downstream limitations.

**Key questions**: Are values raw integer UMI counts? Are matrices genes by cells? Do barcodes match metadata? Is there a raw count layer available? Are files suitable for Seurat object construction?

**Method references to check**: source paper processing methods, Seurat object construction docs, SingleCellExperiment docs, matrix-ingest bioskill guidance.

**Validation gate**: Matrix status is updated from `unknown_needs_validation` to a documented status with approved and prohibited downstream uses.

**Stop conditions**: If processed matrices are not raw counts, do not run raw-count-dependent DE or pseudobulk unless raw counts are obtained. Stop if matrix/metadata matching fails, orientation is unclear, or file contents contradict the paper.

**What must not be inferred**: Do not assume `*_counts.csv.gz` means raw counts. Do not infer normalization method from file name alone.

## Phase 04: Sample and Experimental Design Validation

**Purpose**: Validate sample-level experimental design and determine which comparisons are supported.

**Required inputs**: Phase 01 inventory, Phase 02 paper audit, Phase 03 matrix status, `sample_metadata.tsv`, `SraRunTable.csv`.

**Planned outputs**: design validation report with sample counts by tissue, condition, time point, age, sex, replicate, and candidate comparison matrix.

**Key questions**: Which groups have biological replicates? Are brain and blood designs comparable? Are time, age, sex, or tissue confounded? Which contrasts are descriptive only?

**Method references to check**: source paper, OSCA multisample guidance, sc-best-practices, muscat/edgeR/DESeq2 docs for replicate requirements.

**Validation gate**: Each candidate comparison is labeled approved for formal sample-level inference, descriptive only, or unsupported.

**Stop conditions**: If sample-level replicate structure does not support a comparison, do not make formal sample-level statistical conclusions for that comparison.

**What must not be inferred**: Do not infer valid contrasts from sample titles alone. Do not collapse age/time/tissue/sex without evidence.

## Phase 05: Seurat Object Construction Strategy

**Purpose**: Plan object construction only after matrix format and design support are known.

**Required inputs**: Phase 03 matrix validation, Phase 04 design validation, Seurat v5 docs, SingleCellExperiment docs.

**Planned outputs**: object construction strategy specifying permitted assay/layer use, metadata joins, sample identifiers, provenance fields, and blocked operations.

**Key questions**: Which matrix layer should become counts/data? Is raw-count slot valid? Should objects be per sample first? How should metadata keys be joined?

**Method references to check**: Seurat get-started docs, Seurat v5 essential commands, SingleCellExperiment docs, source paper methods.

**Validation gate**: Construction strategy states exact assumptions, required input checks, and failure rules before any object creation.

**Stop conditions**: Stop if Phase 03 did not approve object construction, if barcodes do not match metadata, or if raw-count slots would be incorrectly populated.

**What must not be inferred**: Do not infer raw counts, normalization state, integration need, or assay semantics without Phase 03 evidence.

**Pilot status**: Phase 05a pilot completed 2026-05-01. Seurat v5 `v5_empty_counts` pattern validated on GSM7060827 (27,514 genes × 1,143 cells). Full barcode matching passed. No NormalizeData applied. Object size 8.92 MB in memory, 4.85 MB RDS. Construction log at `logs/phase05a_pilot_execution.md`.

## Phase 05b: Full Seurat Object Construction Execution

**Purpose**: Execute full per-sample and approved merged Seurat object construction using the Phase 05 strategy and Phase 05a validated `v5_empty_counts` pattern.

**Required inputs**: Phase 03 matrix validation, Phase 04 design validation, Phase 05 strategy, Phase 05a pilot validation log, Phase 06a metadata-copy decisions, all 29 processed count/metadata file pairs, and sample metadata.

**Planned outputs**: per-sample Seurat RDS checkpoints, approved merged brain/blood objects, construction manifest, memory log, barcode/metadata join validation report, and object provenance report.

**Key questions**: Do all 29 count/metadata pairs load with matching barcodes? Are processed values stored only in the expression/data layer? Are raw-count semantics avoided? Are sample metadata and CSV QC/annotation fields copied correctly? Are object sizes and disk use within expected bounds?

**Method references to check**: Phase 05/05a local validation, Seurat v5 docs, SingleCellExperiment docs as conceptual reference, source paper preprocessing methods.

**Validation gate**: PASS only if all constructed objects preserve processed-expression semantics, `counts` remains empty/zero and not interpreted as raw UMI counts, no `NormalizeData()`/PCA/UMAP/clustering/DE is run, barcode and metadata joins pass, object sizes are recorded, and outputs are listed in a phase report.

**Stop conditions**: Stop if any sample has barcode mismatch, if processed values would be placed in a raw-count layer, if memory/disk estimates are exceeded without a documented mitigation plan, or if object construction would require modifying files under `data/`.

**What must not be inferred**: Do not infer that object construction approves analysis. Do not infer raw counts, DE readiness, clustering readiness, or biological signal from successful object construction.

**Phase 05b status**: Phase 05b completed 2026-05-02. **PASS**. 29 per-sample Seurat objects + 2 merged (brain + blood) = 31 RDS files constructed using Seurat v5 `v5_empty_counts` pattern. All 29 barcode matches pass, all counts layers empty/zero, all data layers validated (sparse-safe: dims, rownames, colnames, nnzero, range, sentinel values). 106,977 total cells. Dense peak memory max 831.9 MB (GSM7060841). Total disk 974.2 MB. No NormalizeData/ScaleData/PCA/UMAP/clustering/DE executed. data/ not modified. All combined object deferred. Gene count heterogeneity: young brain 19,704, aged brain 27,514, blood 16,623 genes. Reports: `docs/phase05b_full_object_construction_report.md`, `docs/phase05b_object_manifest.tsv`, `docs/phase05b_barcode_metadata_join_validation.tsv`, `docs/phase05b_resource_management.tsv`, `logs/phase05b_execution_log.md`. Script: `scripts/phase05b/phase05b_construct_objects.R`. Objects: `objects/phase05b/*.rds` (31 files).

## Phase 06: QC Audit and Cell/Sample Summaries

**Purpose**: Audit QC fields, metadata consistency, and object structure without filtering, thresholding, or downstream analysis.

**Required inputs**: validated object strategy, source-paper QC methods, metadata fields such as `nCount_RNA`, `nFeature_RNA`, and `percent.mt` if present. Phase 06 requires Phase 05a pilot object-construction validation to have passed before it can begin (pilot status: `pilot_validated` as of 2026-05-01).

**Planned outputs**: `docs/phase06_qc_audit.md`, `docs/phase06_qc_summary.tsv`.

**Key questions**: Which QC metrics exist? Are fields consistent across all 29 samples? What is the type and distribution of nCount_RNA, nFeature_RNA, percent.mt? Is metadata consistent with paper-reported preprocessing? Which samples have extreme QC summary values?

**Method references to check**: source paper, OSCA, scater, scran, scDblFinder, sc-best-practices.

**Validation gate**: QC thresholds, if proposed later, are documented as paper-faithful, accepted modernized, data-constrained, or exploratory.

**Stop conditions**: Stop if required QC fields are absent or matrix type prevents metric interpretation. Do not filter cells without an approved threshold decision.

**What must not be inferred**: Do not assume `nCount_RNA` means raw UMI total until matrix/metadata provenance is validated.

**Pilot status**: Phase 06 completed 2026-05-01. **PASS**. All 29 metadata files have consistent 15-column structure. nCount_RNA is non-integer / processed-metadata-associated (must not be interpreted as raw UMI count). nFeature_RNA is integer but raw detected-gene-count provenance not assumed. percent.mt range 0–20.13%. Total 106,977 cells across 29 samples. Pilot object QC fields are zero (v5 empty counts pattern); CSV metadata is the working source for QC fields during object construction. Metadata consistency with paper-reported preprocessing assessed; author preprocessing status not inferred. Extreme value samples flagged for Phase 06a review. No filtering, thresholding, or downstream analysis approved.

## Phase 06a: QC/Preprocessing Decision

**Purpose**: Make evidence-based decisions about QC metrics and preprocessing status before Phase 07 annotation audit. This is a decision/planning phase, not execution.

**Required inputs**: Phase 06 QC audit (PASS), Phase 02 paper audit, Phase 03 matrix validation, Phase 05/05a pilot validation, docs/METHOD_REFERENCE_POLICY.md.

**Planned outputs**: `docs/phase06a_qc_preprocessing_decision.md` with decision table and decision log appendix.

**Key questions**: Can nCount_RNA be interpreted as raw UMI count? Can nFeature_RNA be used for hard filtering? Should the paper's 20% mito threshold be re-applied? Should additional doublet removal be performed? How should CSV QC fields be handled during full object construction?

**Method references to check**: source paper, Seurat metadata conventions, DoubletFinder documentation, OSCA/sc-best-practices QC guidance.

**Validation gate**: PASS if all decisions are recorded with evidence, policy category, and recommendation; no filtering or preprocessing approved.

**Stop conditions**: Stop if nCount_RNA is claimed as raw UMI count, if filtering is approved without Phase 06b, if doublet removal is re-proposed, or if downstream analysis is requested before decisions are recorded.

**What must not be inferred**: Do not infer that nCount_RNA values are raw UMI counts. Do not infer that absence of doublet labels proves doublets remain or proves all doublets were removed. Do not infer that the paper's 20% mito threshold can be re-applied to processed metadata without Phase 06b justification.

**Phase 06a decision status and Phase 07 readiness gate**: Phase 06a completed 2026-05-01. **PASS**. 8 decisions recorded: (D1) nCount_RNA is NOT raw UMI count — `data-constrained deviation`; (D2) retain nCount_RNA as descriptive metadata — `data-constrained deviation`; (D3) nFeature_RNA plausible but unconfirmed — `data-constrained deviation`; (D4) retain nFeature_RNA as descriptive, filtering gated to Phase 06b — `data-constrained deviation` / `exploratory deviation`; (D5) retain percent.mt as descriptive, 20% is paper-reported, re-application not approved without Phase 06b — `paper-faithful` / `data-constrained deviation`; (D6) do NOT perform additional doublet removal — `paper-faithful`; (D7) copy CSV QC fields into @meta.data during construction — `accepted modernized deviation`; (D8) Phase 07 may proceed as annotation audit only. No filtering, thresholding, or preprocessing approved. Phase 07 readiness: **UNBLOCKED** for annotation audit. Unresolved issues (U1–U7) carried as Phase 07 limitations.

## Phase 07: Annotation Audit and Cell Type Presence Validation

**Purpose**: Audit cell annotation fields and validate candidate cell-type presence without renaming or merging labels.

**Required inputs**: Phase 02 paper annotation audit, Phase 03 matrix validation, Phase 06 QC audit (PASS), Phase 06a QC/preprocessing decision (PASS), cell metadata fields such as `parent` and `sub.celltype` if present.

**Planned outputs**: annotation audit report listing original labels, source-paper label mapping, metadata fields, counts by sample/group, and reliability status.

**Key questions**: Which annotation fields exist? What labels did the paper use? Do metadata labels match paper terms? Are annotations sample-aware?

**Method references to check**: source paper, Seurat annotation guidance, OSCA annotation chapters, sc-best-practices annotation guidance.

**Validation gate**: Each annotation field is classified as approved, candidate, ambiguous, or unsupported for downstream use.

**Stop conditions**: Stop if annotations are missing, undocumented, inconsistent with the paper, or too sparse for reliable use.

**What must not be inferred**: Do not guess that a label means microglia, astrocyte, neuron, or any broader class without evidence.

**Phase 07 status and Phase 08 readiness gate**: Phase 07 completed 2026-05-01. **PASS**. 18 parent labels and 82 sub.celltypes audited across 29 samples (106,977 cells). All 100 labels mapped to paper terms: 99 exact paper match, 1 paper-supported abbreviation (Eos.Bas). No labels ambiguous, unmapped, or source-paper unsupported. Microglia: paper-reported and metadata-detected (Mg parent, 24,707 cells, 18 brain samples, Mg1–Mg8 subclusters). Astrocytes: not detected in metadata labels and source-paper unsupported for focused analysis (FACS limitation). Neurons: not detected in metadata labels and source-paper unsupported for focused analysis (FACS limitation). Cross-tissue labels (DC, Tc, NK, Bc) shared between brain and blood. Phase 08 readiness: **UNBLOCKED** for focus-hint feasibility assessment. Unresolved issues U1–U7 carried forward from Phase 06a.

**Phase 08 status and Phase 09 readiness gate**: Phase 08 completed 2026-05-01. **PASS_WITH_WARNINGS**. Microglia: `feasible_for_later_planning` for young male brain approved comparisons (#1 Sham D02 vs Stroke D02, #3 Stroke D02 vs Stroke D14, #2 Sham D02 vs Stroke D14); raw-count-dependent methods (pseudobulk edgeR/DESeq2) remain blocked by matrix status; MAST/FindMarkers remain later method candidates requiring Phase 11 method review and design validation; GSM7060821 sparse (58 Mg cells); aged-brain comparisons descriptive_only. Astrocytes: `limitation_only` — not detected in metadata, source-paper unsupported (FACS limitation). Neurons: `unsupported` — not detected in metadata, source-paper unsupported; Neu = neutrophils not neurons. Subcluster sparsity documented (Mg7 absent from 5 samples, Mg8 from 4). Phase 09 readiness: **UNBLOCKED** for paper-faithful reproduction planning.

**Phase 09 status and Phase 10 readiness gate**: Phase 09 completed 2026-05-02. **PASS**. 34 paper-reported outputs classified across 6 feasibility categories: 3 reproducible_from_current_processed_data, 10 reproducible_with_constraints, 1 blocked_by_current_matrix_status, 11 requires_raw_counts_fastq_or_unavailable_intermediates, 7 optional_later_phase_only, 2 unsupported. Microglia scope: planning note only (P09-16 trajectory gated). Astrocyte/neuron limitations carried from Phase 08 unchanged. Phase 10 is unblocked for exploratory analysis track planning/scoping only; exploratory execution remains gated by object construction, method review, and downstream approvals.

## Phase 08: Focus Cell Type Feasibility Assessment

**Purpose**: Assess whether microglia, astrocytes, and neurons can be considered for later focused analysis.

**Required inputs**: Phase 07 annotation audit, source-paper terminology, sample-level design validation, cell counts per candidate label and sample.

**Planned outputs**: focus-hint feasibility report for microglia, astrocytes, and neurons with presence, naming, reliability, sample support, and limitation status.

**Key questions**: Are these focus hints present in metadata? What exact names are used? Are counts sufficient across samples and groups? Are labels paper-supported?

**Method references to check**: source paper, annotation references, OSCA/sc-best-practices cell-type validation guidance.

**Validation gate**: Each focus hint is labeled feasible for later planning, limitation only, or unsupported.

**Stop conditions**: If astrocytes or neurons are absent, insufficient, or annotation reliability is unresolved, record only a limitation and do not run focused analysis. Apply the same evidence standard to microglia.

**What must not be inferred**: Do not infer that biological priorities are detected cell types. Do not expand labels into broader families without evidence.

## Phase 09: Paper-Faithful Reproduction Track

**Purpose**: Plan analyses that reproduce paper-supported methods and comparisons where local data permit.

**Required inputs**: Phase 02 paper audit, Phase 03 matrix validation, Phase 04 design validation, Phase 07 annotation audit.

**Planned outputs**: paper-faithful reproduction plan with approved figures/tables, comparisons, methods, and known limitations.

**Key questions**: Which paper analyses can be reproduced from local processed data? Which require raw FASTQ or unavailable intermediates? Which are blocked by matrix type?

**Method references to check**: source paper, official docs for methods named in the paper, GEO/SRA metadata.

**Validation gate**: Every reproduction item is classified as reproducible from current data, reproducible with constraints, requires raw data, or unsupported.

**Stop conditions**: Stop if reproduction would require unvalidated raw counts, unavailable files, undocumented methods, or unsupported contrasts.

**What must not be inferred**: Do not fill missing paper details with modern defaults unless marked as an approved deviation.

## Phase 10: Exploratory Data-Driven Analysis Track

**Purpose**: Plan exploratory analyses that are clearly labeled and separated from paper-faithful reproduction.

**Required inputs**: completed validation reports from Phases 03-08 and method policy.

**Planned outputs**: exploratory analysis plan with deviation labels, evidence requirements, and limitation language.

**Key questions**: Which exploratory questions are supported by matrix type, design, and annotation? Which are descriptive only?

**Method references to check**: OSCA, sc-best-practices, Seurat docs, Bioconductor package docs.

**Validation gate**: Every exploratory item has a deviation category and a stop rule.

**Stop conditions**: Stop if exploratory analysis would be presented as confirmatory or if the required data layer/design support is missing.

**What must not be inferred**: Do not infer causal mechanisms or formal statistical significance from exploratory summaries. Do not infer that Phase 10 authorizes execution of any analysis. Phase 10 is planning/scoping only and does NOT authorize: object construction, UMAP, PCA, DE, pseudobulk, trajectory, CCC, module scoring, or focused cell-type analysis.

**Phase 10 status and Phase 11 readiness gate**: Phase 10 completed 2026-05-02. **PASS**. 24 exploratory items classified across 8 feasibility categories: 4 planning_only_candidate, 2 descriptive_only_candidate, 13 later_phase_only, 1 blocked_by_matrix_status, 1 blocked_by_design, 1 blocked_by_annotation, 1 blocked_by_unavailable_intermediates, 1 unsupported. 13 exploratory deviation, 6 data-constrained deviation, 3 accepted modernized deviation, 2 unsupported, do not run. Microglia: E10-17 microglia subcluster DE scoped as `later_phase_only` (does not upgrade Phase 08 `feasible_for_later_planning` status). Astrocytes: `limitation_only` carried unchanged (E10-18 blocked_by_annotation). Neurons: `unsupported` carried unchanged (E10-19 unsupported). 6 metadata-only items (E10-01–E10-05, E10-09) are immediately scopeable after Phase 10 approval if metadata-only execution is separately authorized. Phase 11 readiness: **UNBLOCKED** for cell-type-specific method review planning. Phase 10 outputs available for Phase 11: exploratory scope table, gate mappings, stop rules. Phase 10 does not authorize any execution.

## Phase 11: Cell-Type-Specific DE Method Review

**Purpose**: Review DE methods and specify execution parameters for Phase 11b cell-type-specific DE. Planning/specification only — no DE executed.

**Required inputs**: Phase 03 matrix validation, Phase 04 design validation, Phase 05b object construction, Phase 07 annotation audit, Phase 08 focus feasibility, Phase 09/10 scope tables, Seurat FindMarkers docs, MAST docs.

**Planned outputs**: method review report, execution spec TSV, blocked items TSV, readiness checklist, method reference table, adequacy table.

**Key questions**: Which DE method is compatible with processed non-integer data? Which comparisons × parent labels pass adequacy? How should Seurat v5 multi-layer merged objects be handled?

**Method references to check**: source paper (MAST v1.05), Seurat FindMarkers docs, MAST package docs.

**Validation gate**: Method choice justified with evidence; adequacy filtering applied; execution spec complete; blocked items documented.

**Stop conditions**: Stop if method choice lacks evidence; if adequacy rules not applied; if execution spec is incomplete.

**What must not be inferred**: Do not infer that Phase 11 authorizes DE execution — Phase 11b executes. Do not infer that cell-level MAST DE provides sample-level confirmatory inference.

**Phase 11 status**: Phase 11 completed 2026-05-02. **PASS**. Method: MAST via Seurat FindMarkers (paper-faithful). Adequacy filtering: 51 approved_for_phase11b, 10 approved_with_warnings, 5 method_review_only. Object/layer strategy: JoinLayers on per-celltype subset of merged objects; slot="data"; counts layer all-zero (never interpret as raw UMI). JoinLayers dry-run required before full execution. Dry-run must use smallest non-focus parent label passing adequacy. All results exploratory — not confirmatory. Sub.celltype DE (82 labels) deferred. Microglia subcluster DE (Mg1-Mg8) deferred to separate planning phase. Astrocyte DE blocked_by_annotation. Neuron DE unsupported. Aged/cross-tissue DE blocked. Pseudobulk/DESeq2/edgeR/limma-voom blocked_by_matrix_status. Reports: `docs/phase11_de_method_review.md`, `docs/phase11_de_execution_spec.tsv`, `docs/phase11_blocked_de_items.tsv`, `docs/phase11_phase11b_readiness_checklist.tsv`, `docs/phase11_method_reference_table.tsv`, `docs/phase11_comparison_adequacy.tsv`.

**Revision 2026-05-02**: Direction convention corrected to control-denominator orientation. avg_log2FC = log2(numerator_group / denominator_group). numerator = ident.1, denominator = ident.2 in FindMarkers. Execution spec updated with denominator_group, numerator_group, ident_1_group, ident_2_group, fc_direction_definition columns for all rows. §8A added to method review. Readiness checklist updated with direction verification items (C11-016, C11-017, C11-018).

## Phase 11b: Approved Cell-Type-Specific DE Execution and Volcano/Table Outputs

**Purpose**: Execute only the cell-type-specific differential expression analyses that Phase 11 explicitly approves, and produce DE result tables, volcano plots, execution logs, and limitation statements.

**Required inputs**: Phase 05b full object construction PASS, Phase 11 method review PASS for the selected cell labels/comparisons/methods, Phase 04 design validation, Phase 07 annotation audit, Phase 08 focus feasibility, Phase 10 stop rules, and official documentation for the approved DE method.

**Planned outputs**: approved DE result tables, volcano plots, method-parameter manifest, per-comparison/cell-type execution report, warnings/limitations register, and file index under approved phase-specific output locations.

**Key questions**: Which Phase 11-approved cell labels and comparisons are being executed? Which DE method is approved for the current processed expression layer? Are minimum cell/sample support rules met? Are exploratory results labeled correctly? Are volcano plots generated only from approved DE tables?

**Method references to check**: source paper for paper-faithful MAST/FindMarkers context, Seurat FindMarkers docs, MAST docs, OSCA/sc-best-practices guidance on biological replication and pseudoreplication, and any relevant bioskill implementation guidance.

**Validation gate**: PASS only if every output traces to a Phase 11-approved item, no raw-count-dependent method is run without raw counts, no unsupported cell type/comparison is executed, tables and plots are reproducible from logged parameters, and limitations distinguish exploratory cell-level evidence from sample-level confirmatory inference.

**Stop conditions**: Stop if Phase 05b objects are missing, if Phase 11 has not approved the exact method/comparison/cell label, if pseudobulk/edgeR/DESeq2/limma-voom is requested without raw counts, if astrocyte/neuron analysis is requested without new validated evidence, or if aged/cross-tissue comparisons are treated as formal inference despite prior design gates.

**What must not be inferred**: Do not infer confirmed stroke-response mechanisms, tissue-level abundance, pathway activation, or causality from exploratory DE tables or volcano plots. Do not upgrade exploratory cell-level DE into confirmatory sample-level inference.

**Phase 11b status**: Phase 11b completed 2026-05-02. **PASS**. 51/51 approved_for_phase11b rows executed successfully; 0 failed; 0 skipped. Dry-run (NK, brain_ShamD02_vs_StrokeD02) passed. 51 DE CSV tables + 51 volcano PNG plots generated. 10 approved_with_warnings rows NOT executed. 5 method_review_only rows NOT executed. Sub.celltype DE deferred. Mg1–Mg8 subcluster DE deferred. Astrocyte/neuron DE not executed. Pseudobulk/DESeq2/edgeR not run. Aged/cross-tissue DE not run. data/ and objects/ not modified. All results exploratory — not confirmatory. Reports: `docs/phase11b_de_execution_report.md`, `docs/phase11b_method_manifest.tsv`, `docs/phase11b_runtime_status.tsv`, `docs/phase11b_warning_limitations.tsv`, `logs/phase11b_execution_log.md`, `logs/phase11b_dryrun_log.md`. Scripts: `scripts/phase11b/phase11b_run_parent_de.R`, `scripts/phase11b/phase11b_continue_blood.R`.

**Revision 2026-05-02**: Phase 11b rerun with control-denominator convention. avg_log2FC = log2(numerator_group / denominator_group). FindMarkers ident.1 = numerator_group, ident.2 = denominator_group. Old group1-vs-group2 results archived at `results/archive/phase11b_group1_vs_group2_legacy/`. New output schema: 22 columns (replaces old 19-column schema). New columns: denominator_group, numerator_group, ident_1_group, ident_2_group, fc_direction_definition, n_cells_numerator, n_cells_denominator, n_samples_numerator, n_samples_denominator. Bug fix: tissue filtering corrected from regex-on-de_id to tissue-column match (prevented cross-tissue mis-assignment). Volcano plots use numerator_higher/denominator_higher labels (no ambiguous up/down).

**Remediation 2026-05-03**: **PASS** — Added `max.cells.per.ident = 2000` and `random.seed = 1` to all FindMarkers() calls to match source paper parameters. Pre-remediation results archived at `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/`. Decision log at `docs/decision_log_phase11b_maxcells2000_remediation.md`. 51/51 approved items rerun successfully. 18/18 verification checks passed. Comparison helper files generated: `phase11b_prepost_file_pairing.tsv`, `phase11b_prepost_summary.tsv`, `phase11b_remediation_comparison_manifest.tsv`. Pre/post comparison: old 9,649 significant genes → new 7,126 significant genes (−26%), expected due to subsampling. data/ and objects/ not modified.

## Phase 11c: Result README, Index, and Human Navigation Guide

**Purpose**: Create a human-readable guide for the Phase 11b result files so users can understand what each result directory, DE table, volcano plot, dry-run file, report, and limitation file represents.

**Required inputs**: Phase 11b PASS, `docs/phase11b_de_execution_report.md`, `docs/phase11b_runtime_status.tsv`, `docs/phase11b_method_manifest.tsv`, `docs/phase11b_warning_limitations.tsv`, `docs/phase11_de_execution_spec.tsv`, and existing files under `results/phase11b/`.

**Planned outputs**: `results/README.md` as the top-level human navigation guide; optional phase-specific `results/phase11b/README.md`; result index tables such as `results/phase11b/phase11b_result_index.tsv`, `results/phase11b/phase11b_file_inventory.tsv`, and concise summary tables for significant-gene counts or top genes if computed only from existing Phase 11b DE tables.

**Key questions**: What does each result file contain? Which tissue, comparison, parent label, and method does each file correspond to? Which files are official Phase 11b outputs versus dry-run/provenance files? How should a human interpret DE tables and volcano plots without overclaiming biological conclusions?

**Method references to check**: Phase 11/11b reports, Phase 11 execution spec, Phase 11b runtime status, Phase 11b warning/limitations file, and project interpretation boundaries.

**Validation gate**: PASS only if `results/README.md` clearly explains the directory structure, file naming conventions, table columns, volcano plot axes/thresholds, exploratory interpretation limits, blocked/non-executed rows, dry-run/provenance files, and links or paths to all key Phase 11b outputs. File counts in the README/index must match the actual result files.

**Stop conditions**: Stop if Phase 11b outputs are missing, if file counts disagree with the runtime status, if README text upgrades exploratory DE to confirmatory inference, if original DE tables/volcano plots would need to be renamed or overwritten, or if creating the guide would require modifying files under `data/` or `objects/`.

**What must not be inferred**: Do not infer mechanisms, causal pathways, tissue-level abundance, pathway activation, or confirmatory sample-level DE from Phase 11b results. Do not imply warning-tier, method_review_only, sub.celltype, Mg subcluster, aged, cross-tissue, astrocyte, neuron, pseudobulk, or pathway analyses were executed.

**Phase 11c status**: Phase 11c revised 2026-05-02. **PASS**. 5 output files created/updated: `results/README.md`, `results/phase11b/README.md`, `results/phase11b/phase11b_result_index.tsv` (51 rows), `results/phase11b/phase11b_file_inventory.tsv` (103 rows), `results/phase11b/phase11b_quick_lookup.tsv` (51 rows). All nav files use control-denominator convention: `avg_log2FC = log2(numerator_group / denominator_group)`. Direction is defined by explicit `numerator_group`/`denominator_group` columns in each DE CSV, not by filename order. `top_higher_in_numerator_genes` / `top_higher_in_denominator_genes` used. Red/right volcano = numerator (case) higher; blue/left = denominator (control) higher. No ambiguous up/down language. Old group1-vs-group2 results archived at `results/archive/phase11b_group1_vs_group2_legacy/`. Active Phase 11b DE CSVs/PNGs are corrected control-denominator versions. data/ and objects/ not modified.

## Phase 11d: Supplemental Cd47 GSM-Level Visualization

**Purpose**: Produce supplemental, single-panel grouped bubble and grouped violin plots for `Cd47` expression in young male brain microglia (`parent == "Mg"`), ordered as Sham D02, Stroke D02, Stroke D14.

**Required inputs**: Phase 11b post-remediation PASS, `docs/phase11b_method_manifest.tsv` with `max.cells.per.ident=2000` and `random.seed=1`, active post-remediation Phase 11b Mg DE tables under `results/phase11b/de_tables/`, Phase 04 sample-unit validation, Phase 07/08 Mg validation, `docs/SAMPLE_UNIT_REFERENCE.md`, and `objects/phase05b/brain_merged_seurat.rds` read-only.

**Planned outputs**: `scripts/phase11d_cd47_visualization/phase11d_plot_cd47_mg.R`, `results/phase11d_cd47_visualization/` figures/tables/README, `docs/phase11d_cd47_visualization_report.md`, `logs/phase11d_cd47_visualization_log.md`, and `docs/decision_log_phase11d_cd47_visualization.md`.

**Key questions**: Do the post-remediation Phase 11b files confirm `max.cells.per.ident=2000`? Do Cd47 visual summaries show GSM-level pooled experiment patterns across Sham D02, Stroke D02, and Stroke D14? Are all labels clear that points are GSM-level pooled experiments, not mice?

**Method references to check**: Source paper pooling and MAST parameters, Seurat v5 layer documentation, ggplot2 documentation, viridis/colorblind-safe palette guidance, `docs/SAMPLE_UNIT_REFERENCE.md`, and relevant visualization bioskills.

**Validation gate**: PASS only if plots and tables use the post-remediation maxcells2000 Phase 11b provenance, do not use archive results as active input, do not run new DE, do not modify `data/`, `objects/`, or active Phase 11b files, and clearly label Phase 11d as supplemental visualization only.

**Stop conditions**: Stop if `max.cells.per.ident=2000` or `random.seed=1` is absent from the Phase 11b manifest, if Cd47 or Mg cannot be verified, if the three young brain groups do not resolve to 4 GSM-level pooled experiments each, if archive Phase 11b results would be used, or if any output would imply per-mouse or confirmatory sample-level inference.

**What must not be inferred**: Do not infer new DE, confirmed biomarkers, mechanisms, causal pathways, tissue-level abundance, or sample-level statistical significance from Phase 11d plots.

**Phase 11d status**: Completed 2026-05-04. **PASS**. Bubble and violin plots generated for Cd47 in young male brain Mg. 18/18 validation checks passed. Reports: `docs/phase11d_cd47_visualization_report.md`, `docs/decision_log_phase11d_cd47_visualization.md`, `logs/phase11d_cd47_visualization_log.md`. Script: `scripts/phase11d_cd47_visualization/phase11d_plot_cd47_mg.R`. Outputs: `results/phase11d_cd47_visualization/`. Execution prompt created at `docs/phase11d_cd47_visualization_prompt.txt`; planning report at `docs/phase11d_cd47_visualization_plan.md`; script directory initialized at `scripts/phase11d_cd47_visualization/`. No Phase 11d plotting script or result figures have been generated yet. Any future execution must use post-remediation Phase 11b results with `max.cells.per.ident=2000`.

**Phase 11d enhanced visualization remediation**: Completed 2026-05-04. **PASS**. 4 enhanced figures + 2 enhanced TSVs added. Script reads only existing Phase 11d TSVs (no Seurat object loading, no DE rerun). Original Phase 11d outputs retained. 16/16 enhanced validation checks passed. Enhanced script: `scripts/phase11d_cd47_visualization/phase11d_plot_cd47_mg_enhanced.R`. Enhanced outputs: `results/phase11d_cd47_visualization/phase11d_cd47_mg_enhanced_*`. Report and decision log updated with D7-D10.

## Phase 11e: Supplemental Sirpa GSM-Level Visualization in Microglia

**Purpose**: Produce supplemental, single-panel grouped dot/superplots, bubble-scatter, and positive-only violin plots for `SIRPalpha (Sirpa)` expression in young male brain microglia (`parent == "Mg"`), ordered as Sham D02, Stroke D02, Stroke D14.

**Required inputs**: Phase 11b post-remediation PASS, `docs/phase11b_method_manifest.tsv` with `max.cells.per.ident=2000` and `random.seed=1`, active post-remediation Phase 11b Mg DE tables under `results/phase11b/de_tables/`, Phase 11d Cd47 cell subset manifest for 6000 cell barcodes, `objects/phase05b/brain_merged_seurat.rds` read-only, Phase 04 sample-unit validation, Phase 07/08 Mg validation, `docs/SAMPLE_UNIT_REFERENCE.md`.

**Planned outputs**: `scripts/phase11e_sirpa_mg_visualization/phase11e_plot_sirpa_mg.R`, `results/phase11e_sirpa_mg_visualization/` figures/tables/README, `docs/phase11e_sirpa_mg_visualization_report.md`, `docs/decision_log_phase11e_sirpa_mg_visualization.md`, `logs/phase11e_sirpa_mg_visualization_log.md`.

**Key questions**: Do the post-remediation Phase 11b files confirm `max.cells.per.ident=2000`? Does Sirpa exist in RNA data layer? Do Sirpa visual summaries show GSM-level pooled experiment patterns across Sham D02, Stroke D02, and Stroke D14? Are all labels clear that points are GSM-level pooled experiments, not mice?

**Method references to check**: Source paper pooling and MAST parameters, Seurat v5 layer documentation, ggplot2 documentation, viridis/colorblind-safe palette guidance, `docs/SAMPLE_UNIT_REFERENCE.md`.

**Validation gate**: PASS only if plots and tables use the post-remediation maxcells2000 Phase 11b provenance, do not use archive results as active input, do not run new DE, do not modify `data/`, `objects/`, or active Phase 11b/11d files, JoinLayers on 6000-cell subset only, actual cell barcode matching with all() check, and clearly label Phase 11e as supplemental visualization only.

**Stop conditions**: Stop if `max.cells.per.ident=2000` or `random.seed=1` is absent from the Phase 11b manifest, if Sirpa cannot be verified in RNA data layer, if cell barcodes do not match brain Seurat object colnames, if the three young brain groups do not resolve to 4 GSM-level pooled experiments each, if archive Phase 11b results would be used, or if any output would imply per-mouse or confirmatory sample-level inference.

**What must not be inferred**: Do not infer new DE, confirmed biomarkers, mechanisms, causal pathways, tissue-level abundance, or sample-level statistical significance from Phase 11e plots.

**Phase 11e status**: Completed 2026-05-05. **PASS**. 4 figure types (8 files: PNG+PDF) + 5 TSV tables generated for Sirpa in young male brain Mg. 24/24 validation checks passed. Same 6000-cell Mg plotting subset as Phase 11d Cd47. JoinLayers on subset only (not full object). Actual cell barcode matching with all() check. Reports: `docs/phase11e_sirpa_mg_visualization_report.md`, `docs/decision_log_phase11e_sirpa_mg_visualization.md`, `logs/phase11e_sirpa_mg_visualization_log.md`. Script: `scripts/phase11e_sirpa_mg_visualization/phase11e_plot_sirpa_mg.R`. Outputs: `results/phase11e_sirpa_mg_visualization/`. Main recommended figure: bubble-scatter. Positive-only violin is supplementary. No data/ or objects/ modified. No DE rerun.

## Phase 12: Composition and Abundance Analysis

**Purpose**: Plan cell composition or abundance analyses if design and annotation support them.

**Required inputs**: Phase 04 design validation, Phase 06 QC audit, Phase 07 annotation audit.

**Planned outputs**: composition analysis plan with denominator definitions, sample-level count tables, candidate models, and limitations.

**Key questions**: Are cell-type proportions meaningful given sorting/enrichment? Are samples comparable? Which denominator should be used?

**Method references to check**: source paper, OSCA multisample guidance, sc-best-practices, muscat or related compositional analysis guidance.

**Validation gate**: Composition denominators and sample-level units are approved before modeling.

**Stop conditions**: Stop if sorting strategy, missing cell populations, or sample imbalance makes composition uninterpretable.

**What must not be inferred**: Do not infer tissue-level abundance from sorted or enriched samples without paper and design support.

## Phase 13: Gene Set and Pathway Analysis

**Purpose**: Plan pathway or gene set analysis only after valid gene-level statistics exist.

**Required inputs**: approved differential or ranked gene outputs from prior phases, gene ID mapping plan, source-paper pathway methods.

**Planned outputs**: pathway analysis plan specifying input statistics, gene universe, organism database, method, and interpretation limits.

**Key questions**: Are gene identifiers compatible? Is there a valid ranked list or contrast? Is the gene universe defined?

**Method references to check**: clusterProfiler book, fgsea docs, Bioconductor annotation resources, source paper.

**Validation gate**: Pathway inputs are validated before any enrichment is run.

**Stop conditions**: Stop if gene-level statistics are exploratory only, unsupported, or incompatible with pathway method requirements.

**What must not be inferred**: Do not infer pathway activation from marker lists without appropriate statistics and limitations.

## Phase 14: Brain-Blood Comparison, Only If Data Supports It

**Purpose**: Assess whether brain-blood comparisons are scientifically and technically supported.

**Required inputs**: Phase 02 paper audit, Phase 04 design validation, Phase 07 annotation audit, Phase 12 composition feasibility if relevant.

**Planned outputs**: brain-blood comparison feasibility plan and limitation statement.

**Key questions**: Are brain and blood samples comparable? Were they processed similarly? Are cell types shared or tissue-specific? Are sample groups balanced?

**Method references to check**: source paper, OSCA multisample guidance, Seurat integration docs, sc-best-practices.

**Validation gate**: Brain-blood comparison is labeled approved, descriptive only, or unsupported.

**Stop conditions**: Stop if tissue-specific sorting, incompatible annotations, matrix differences, or design imbalance prevents valid comparison.

**What must not be inferred**: Do not infer systemic brain-blood correspondence without validated matching and biological rationale.

## Phase 15: Optional Cell-Cell Communication, Only If Justified

**Purpose**: Decide whether cell-cell communication analysis is justified, not run it by default.

**Required inputs**: Phase 07 annotation audit, Phase 08 focus feasibility if relevant, matrix validation, design validation, ligand-receptor method documentation.

**Planned outputs**: CCC readiness assessment with approved inputs, blocked conditions, and method candidates.

**Key questions**: Are annotations reliable enough? Are expression values suitable? Are cell groups comparable across samples? Is CCC biologically meaningful for the sampled cells?

**Method references to check**: LIANA documentation, source paper if CCC is discussed, sc-best-practices or method guides.

**Validation gate**: CCC is marked justified or unsupported before any run.

**Stop conditions**: Stop if annotations are unstable, sample-level support is inadequate, matrix units are unsuitable, or the analysis would be purely speculative.

**What must not be inferred**: Do not infer physical interaction, causality, or directionality from ligand-receptor scores alone.

## Phase 16: Optional Trajectory/Readiness Assessment, Only If Justified

**Purpose**: Decide whether trajectory or pseudotime analysis is appropriate, not run it by default.

**Required inputs**: validated cell labels, biological question, time structure, matrix suitability, annotation/QC reports.

**Planned outputs**: trajectory readiness report with required assumptions, candidate lineage/state, and limitations.

**Key questions**: Is there a continuous biological process? Are samples and time points adequate? Is the cell population sufficiently coherent?

**Method references to check**: slingshot docs, OSCA trajectory guidance, sc-best-practices, source paper.

**Validation gate**: Trajectory is marked justified, descriptive readiness only, or unsupported.

**Stop conditions**: Stop if data are cross-sectional without justified continuity, cell states are not coherent, or time/design support is inadequate.

**What must not be inferred**: Do not infer lineage, fate, or temporal progression from clustering alone.

## Phase 17: Final Report, Reproducibility, Limitations

**Purpose**: Assemble final outputs, evidence grading, reproducibility notes, and limitations after approved phases only.

**Required inputs**: all validation reports, decision logs, method references, analysis outputs from approved future phases.

**Planned outputs**: final report, reproducibility manifest, limitation register, decision log, and file index.

**Key questions**: Which conclusions are paper-faithful, modernized, data-constrained, exploratory, or unsupported? Are outputs traceable to inputs and validation gates?

**Method references to check**: Codex best practices, source paper, official docs for all methods actually used.

**Validation gate**: Final report separates validated findings, exploratory observations, and limitations.

**Stop conditions**: Stop if provenance is incomplete, unsupported claims remain, or outputs cannot be traced to approved inputs.

**What must not be inferred**: Do not upgrade exploratory observations into confirmed biological conclusions.
