#!/usr/bin/env Rscript
# =============================================================================
# Phase 11b: Approved Cell-Type-Specific DE Execution
# Project: GSE225948_brain_blood_scRNA_stroke
# Date:    2026-05-02
#
# Direction convention: CONTROL-DENOMINATOR
#   avg_log2FC = log2(numerator_group / denominator_group)
#   positive avg_log2FC = higher in numerator group (case/higher-timepoint)
#   FindMarkers ident.1 = numerator_group, ident.2 = denominator_group
#
# Scope:   Execute only the 51 approved_for_phase11b rows from Phase 11
# Method:  MAST via Seurat FindMarkers (paper-faithful)
# Labels:  parent-level only
# Groups:  young male only (ShamD02, StrokeD02, StrokeD14)
# =============================================================================

suppressPackageStartupMessages({
  library(Seurat)
  library(Matrix)
  library(ggplot2)
})

# ---------------------------------------------------------------------------
# 0. CONSTANTS AND PATHS
# ---------------------------------------------------------------------------
PROJECT_ROOT <- tryCatch(here::here(), error = function(e) getwd())

PATH_EXEC_SPEC    <- file.path(PROJECT_ROOT, "docs/phase11_de_execution_spec.tsv")
PATH_ADEQUACY     <- file.path(PROJECT_ROOT, "docs/phase11_comparison_adequacy.tsv")
PATH_BRAIN_OBJ    <- file.path(PROJECT_ROOT, "objects/phase05b/brain_merged_seurat.rds")
PATH_BLOOD_OBJ    <- file.path(PROJECT_ROOT, "objects/phase05b/blood_merged_seurat.rds")
PATH_DRYRUN_DIR   <- file.path(PROJECT_ROOT, "results/phase11b/dryrun")
PATH_DE_DIR       <- file.path(PROJECT_ROOT, "results/phase11b/de_tables")
PATH_VOLCANO_DIR  <- file.path(PROJECT_ROOT, "results/phase11b/volcano_plots")
PATH_LOGS         <- file.path(PROJECT_ROOT, "logs")

LIMITATIONS_STRING <- "exploratory_cell_level_DE; not_confirmatory_sample_inference; MAST_cell_level_no_pseudoreplication_correction"
FC_DIRECTION_DEFINITION <- "avg_log2FC = log2(numerator_group / denominator_group)"

# Group label mapping (exact match to Phase 11 spec)
build_group_label <- function(condition, time_point) {
  out <- character(length(condition))
  out[condition == "Sham"   & time_point == "Day 2"]  <- "ShamD02"
  out[condition == "Stroke" & time_point == "Day 2"]  <- "StrokeD02"
  out[condition == "Stroke" & time_point == "Day 14"] <- "StrokeD14"
  if (any(out == "")) {
    warning("Unmapped condition/time_point combination detected; cells with empty group_label will be dropped.")
  }
  return(out)
}

# ---------------------------------------------------------------------------
# 0a. PACKAGE VERSION CAPTURE
# ---------------------------------------------------------------------------
get_versions <- function() {
  data.frame(
    package = c("R", "Seurat", "SeuratObject", "Matrix", "MAST", "ggplot2"),
    version = c(
      paste0(R.version$major, ".", R.version$minor),
      as.character(packageVersion("Seurat")),
      as.character(packageVersion("SeuratObject")),
      as.character(packageVersion("Matrix")),
      as.character(packageVersion("MAST")),
      as.character(packageVersion("ggplot2"))
    ),
    stringsAsFactors = FALSE
  )
}

# ---------------------------------------------------------------------------
# 0b. HARD ASSERT: exactly 51 clean rows
# ---------------------------------------------------------------------------
cat("=== Phase 11b: Pre-flight checks ===\n")

# MAST availability
if (!requireNamespace("MAST", quietly = TRUE)) {
  stop("STOP: MAST package not available. Phase 11b cannot proceed.")
}
cat("  MAST:         available (", as.character(packageVersion("MAST")), ")\n")

# ggplot2
if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("STOP: ggplot2 package not available. Phase 11b cannot proceed.")
}
cat("  ggplot2:      available (", as.character(packageVersion("ggplot2")), ")\n")

# Seurat
cat("  Seurat:       ", as.character(packageVersion("Seurat")), "\n")
cat("  SeuratObject: ", as.character(packageVersion("SeuratObject")), "\n")
cat("  Matrix:       ", as.character(packageVersion("Matrix")), "\n")

# Load execution spec
exec_spec <- read.delim(PATH_EXEC_SPEC, stringsAsFactors = FALSE, sep = "\t")
clean_rows <- exec_spec[exec_spec$status == "approved_for_phase11b", ]

if (nrow(clean_rows) != 51) {
  stop("STOP: Execution scope mismatch — expected 51 approved_for_phase11b rows, found ", nrow(clean_rows), ".")
}
cat("  Execution spec: ", nrow(exec_spec), " total rows, ", nrow(clean_rows), " clean rows (", 51, " expected)\n", sep = "")

# Load adequacy table for runtime cross-check
adequacy <- read.delim(PATH_ADEQUACY, stringsAsFactors = FALSE, sep = "\t")

# Verify objects exist
if (!file.exists(PATH_BRAIN_OBJ)) stop("STOP: brain_merged_seurat.rds not found.")
if (!file.exists(PATH_BLOOD_OBJ)) stop("STOP: blood_merged_seurat.rds not found.")
cat("  Objects:      brain_merged (", file.size(PATH_BRAIN_OBJ) / 1e6, " MB), blood_merged (",
    file.size(PATH_BLOOD_OBJ) / 1e6, " MB)\n", sep = "")

# Create output dirs (safety)
dir.create(PATH_DRYRUN_DIR,  showWarnings = FALSE, recursive = TRUE)
dir.create(PATH_DE_DIR,      showWarnings = FALSE, recursive = TRUE)
dir.create(PATH_VOLCANO_DIR, showWarnings = FALSE, recursive = TRUE)

cat("  Output dirs:  created\n")

# ---------------------------------------------------------------------------
# 1. DRY-RUN: NK in brain_ShamD02_vs_StrokeD02
# ---------------------------------------------------------------------------
cat("\n=== Phase 11b: Dry-run (NK, brain_ShamD02_vs_StrokeD02) ===\n")

dryrun_log_lines <- character()

dryrun_log <- function(msg) {
  dryrun_log_lines <<- c(dryrun_log_lines, msg)
  cat("  [dryrun]", msg, "\n")
}

# Load brain object
dryrun_log("Loading brain_merged_seurat.rds ...")
obj_brain <- readRDS(PATH_BRAIN_OBJ)
dryrun_log(paste0("  Loaded: ", ncol(obj_brain), " cells, ", nrow(obj_brain), " genes"))

# Set active assay
DefaultAssay(obj_brain) <- "RNA"

# Filter to young male
dryrun_log("Filtering to age_group == 'young' & sex_sample == 'male' ...")
if (!all(c("age_group", "sex_sample") %in% colnames(obj_brain@meta.data))) {
  stop("STOP: age_group or sex_sample missing from brain_merged metadata.")
}
young_male_cells <- WhichCells(obj_brain, expression = age_group == "young" & sex_sample == "male")
dryrun_log(paste0("  Young-male cells: ", length(young_male_cells), " / ", ncol(obj_brain)))

# Build group label
obj_brain$group_label <- build_group_label(obj_brain$condition, obj_brain$time_point)

# Subset to NK + young male
dryrun_log("Subsetting to parent == 'NK' & young-male ...")
nk_cells <- intersect(
  WhichCells(obj_brain, expression = parent == "NK"),
  young_male_cells
)
dryrun_log(paste0("  NK young-male cells: ", length(nk_cells)))

if (length(nk_cells) < 20) {
  stop("STOP: NK cells in young-male subset < 20; dry-run cannot proceed.")
}

obj_dryrun <- subset(obj_brain, cells = nk_cells)

# Layer names before JoinLayers
layers_before <- Layers(obj_dryrun[["RNA"]])
dryrun_log(paste0("  Layers BEFORE JoinLayers: ", length(layers_before)))
dryrun_log(paste0("    ", paste(layers_before, collapse = ", ")))

# JoinLayers
dryrun_log("Running JoinLayers() ...")
t_jl <- system.time({
  obj_dryrun[["RNA"]] <- JoinLayers(obj_dryrun[["RNA"]])
})
layers_after <- Layers(obj_dryrun[["RNA"]])
dryrun_log(paste0("  Layers AFTER JoinLayers: ", length(layers_after)))
dryrun_log(paste0("    ", paste(layers_after, collapse = ", ")))
dryrun_log(paste0("  JoinLayers time: ", round(t_jl["elapsed"], 1), "s"))

# Verify data layer
data_mat <- GetAssayData(obj_dryrun, assay = "RNA", layer = "data")
dryrun_log(paste0("  RNA@data dims: ", nrow(data_mat), " genes x ", ncol(data_mat), " cells"))
dryrun_log(paste0("  RNA@data class: ", class(data_mat)[1]))
dryrun_log(paste0("  RNA@data nnzero: ", nnzero(data_mat)))

# Verify counts all-zero
counts_mat <- GetAssayData(obj_dryrun, assay = "RNA", layer = "counts")
dryrun_log(paste0("  RNA@counts dims: ", nrow(counts_mat), " x ", ncol(counts_mat)))
dryrun_log(paste0("  RNA@counts nnzero: ", nnzero(counts_mat), " (must be 0)"))
if (nnzero(counts_mat) != 0) {
  stop("STOP: RNA@counts has non-zero values in dry-run subset — counts layer semantics violated.")
}

# nFeature_RNA check
if (!"nFeature_RNA" %in% colnames(obj_dryrun@meta.data)) {
  stop("STOP: nFeature_RNA missing from metadata.")
}
if (any(is.na(obj_dryrun$nFeature_RNA))) {
  stop("STOP: nFeature_RNA has NA values in dry-run subset.")
}
dryrun_log(paste0("  nFeature_RNA range: ", min(obj_dryrun$nFeature_RNA), " – ", max(obj_dryrun$nFeature_RNA)))

# Parent label exact match
dryrun_log(paste0("  parent labels in subset: ", paste(unique(obj_dryrun$parent), collapse = ", ")))

# Group assignment (control-denominator: ident.1 = numerator, ident.2 = denominator)
dryrun_log("Building group assignment for dry-run (control-denominator convention) ...")
cells_dryrun_1 <- WhichCells(obj_dryrun, expression = group_label == "StrokeD02")  # numerator/ident.1
cells_dryrun_2 <- WhichCells(obj_dryrun, expression = group_label == "ShamD02")    # denominator/ident.2
dryrun_log(paste0("  Numerator (StrokeD02) cells (= ident.1): ", length(cells_dryrun_1)))
dryrun_log(paste0("  Denominator (ShamD02) cells (= ident.2): ", length(cells_dryrun_2)))

if (length(cells_dryrun_1) < 10 || length(cells_dryrun_2) < 10) {
  stop("STOP: Dry-run group cell count < 10.")
}

# Set Idents
Idents(obj_dryrun) <- "group_label"

# Run FindMarkers
dryrun_log("Running FindMarkers (MAST) on dry-run subset ...")
t_fm <- system.time({
  de_dryrun <- tryCatch({
    FindMarkers(
      object        = obj_dryrun,
      ident.1       = "StrokeD02",   # numerator
      ident.2       = "ShamD02",     # denominator
      assay         = "RNA",
      slot          = "data",
      test.use      = "MAST",
      latent.vars   = "nFeature_RNA",
      densify       = FALSE,
      min.cells.group = 10,
      logfc.threshold = 0,
      min.pct       = 0.1,
      only.pos      = FALSE,
      max.cells.per.ident = 2000,
      random.seed   = 1
    )
  }, error = function(e) {
    dryrun_log(paste0("  ERROR: FindMarkers failed: ", conditionMessage(e)))
    NULL
  })
})

if (is.null(de_dryrun)) {
  stop("STOP: FindMarkers dry-run failed.")
}

# Verify output structure
dryrun_log(paste0("  FindMarkers returned ", nrow(de_dryrun), " genes"))
dryrun_log(paste0("  Columns: ", paste(colnames(de_dryrun), collapse = ", ")))

fc_col <- if ("avg_log2FC" %in% colnames(de_dryrun)) "avg_log2FC" else "avg_logFC"
required_cols <- c("p_val", fc_col, "pct.1", "pct.2", "p_val_adj")
missing_cols <- setdiff(required_cols, colnames(de_dryrun))
if (length(missing_cols) > 0) {
  stop("STOP: FindMarkers output missing required columns: ", paste(missing_cols, collapse = ", "))
}
dryrun_log(paste0("  Fold-change column: ", fc_col))
dryrun_log(paste0("  FindMarkers time: ", round(t_fm["elapsed"], 1), "s"))

# Top genes preview (direction: positive = numerator/StrokeD02 higher)
top_preview <- head(de_dryrun[order(de_dryrun[[fc_col]], decreasing = TRUE), ], 5)
dryrun_log("  Top 5 genes with highest avg_log2FC (positive = numerator/StrokeD02 higher):")
for (i in seq_len(nrow(top_preview))) {
  dryrun_log(paste0("    ", rownames(top_preview)[i], " log2FC=", round(top_preview[[fc_col]][i], 3),
                     " padj=", format(top_preview$p_val_adj[i], scientific = TRUE)))
}

# Direction verification log
dryrun_log("  Direction convention verification:")
dryrun_log(paste0("    ident.1 (numerator): StrokeD02 (", length(cells_dryrun_1), " cells)"))
dryrun_log(paste0("    ident.2 (denominator): ShamD02 (", length(cells_dryrun_2), " cells)"))
dryrun_log(paste0("    fc_direction_definition: ", FC_DIRECTION_DEFINITION))
dryrun_log("    positive avg_log2FC = higher in StrokeD02 (numerator)")
dryrun_log("    negative avg_log2FC = higher in ShamD02 (denominator)")

# Save dry-run output (separate from formal DE tables)
de_dryrun_out <- de_dryrun
de_dryrun_out$gene <- rownames(de_dryrun_out)
de_dryrun_out <- de_dryrun_out[, c("gene", setdiff(colnames(de_dryrun_out), "gene"))]
write.csv(de_dryrun_out,
          file.path(PATH_DRYRUN_DIR, "phase11b_dryrun_NK.csv"),
          row.names = FALSE)
dryrun_log("  Saved dry-run table: results/phase11b/dryrun/phase11b_dryrun_NK.csv")

# Cleanup
rm(data_mat, counts_mat, obj_dryrun, de_dryrun, de_dryrun_out)
gc()

dryrun_log("=== DRY-RUN PASSED ===")

# Write dry-run log
writeLines(dryrun_log_lines, file.path(PATH_LOGS, "phase11b_dryrun_log.md"))
cat("\n  Dry-run log written to logs/phase11b_dryrun_log.md\n")

# Keep brain object loaded for batch; we'll reuse it
# ---------------------------------------------------------------------------
# 2. VOLCANO PLOT FUNCTION (control-denominator convention)
# ---------------------------------------------------------------------------
make_volcano <- function(de_table, fc_col_name, comparison_id, parent_label, tissue_code,
                         num_label, den_label) {
  de <- de_table
  fc_col <- fc_col_name

  # Standardize column name for output
  if (fc_col != "avg_log2FC" && "avg_log2FC" %in% colnames(de)) {
    # already has avg_log2FC
  } else if (fc_col != "avg_log2FC") {
    de$avg_log2FC <- de[[fc_col]]
  }

  # Handle p_val_adj == 0
  de$neg_log10_padj <- -log10(pmax(de$p_val_adj, .Machine$double.xmin))

  # Threshold columns (use numerator/denominator labels, no ambiguous up/down)
  num_label_short <- ifelse(is.na(num_label), "numerator", num_label)
  den_label_short <- ifelse(is.na(den_label), "denominator", den_label)
  de$sig <- "NS"
  de$sig[de$p_val_adj < 0.05 & de$avg_log2FC > 0.25] <- paste0(num_label_short, " higher")
  de$sig[de$p_val_adj < 0.05 & de$avg_log2FC < -0.25] <- paste0(den_label_short, " higher")
  de$sig[de$p_val_adj >= 0.05 | abs(de$avg_log2FC) <= 0.25] <- "NS"

  # Top genes to label (top 10 by |log2FC| among significant)
  sig_genes <- de[de$sig != "NS", ]
  if (nrow(sig_genes) > 10) {
    sig_genes <- sig_genes[order(abs(sig_genes$avg_log2FC), decreasing = TRUE), ]
    sig_genes <- head(sig_genes, 10)
  }
  top_genes <- rownames(sig_genes)

  # Color values
  num_color <- "red3"
  den_color <- "blue3"
  color_vals <- c("NS" = "grey60", "Significant" = "purple3")
  color_vals[[paste0(num_label_short, " higher")]] <- num_color
  color_vals[[paste0(den_label_short, " higher")]] <- den_color

  # Plot
  p <- ggplot(de, aes(x = avg_log2FC, y = neg_log10_padj, color = sig)) +
    geom_point(alpha = 0.5, size = 0.8) +
    scale_color_manual(values = color_vals, name = "Direction") +
    geom_vline(xintercept = c(-0.25, 0.25), linetype = "dashed", color = "grey40") +
    geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "grey40") +
    labs(
      title = paste0("EXPLORATORY — ", tissue_code, " ", comparison_id, " / ", parent_label),
      subtitle = paste0("avg_log2FC = log2(", num_label_short, "/", den_label_short,
                        ") | EXPLORATORY — not confirmatory"),
      x = paste0("avg_log2FC = log2(", num_label_short, "/", den_label_short, ")"),
      y = expression(-log[10](p[adj]))
    ) +
    theme_bw() +
    theme(
      plot.title = element_text(size = 10, face = "bold"),
      plot.subtitle = element_text(size = 8, color = "grey40"),
      legend.position = "bottom"
    )

  # Add gene labels (use ggrepel if available, else plain text)
  if (length(top_genes) > 0) {
    label_df <- de[top_genes, ]
    label_df$gene <- top_genes
    if (requireNamespace("ggrepel", quietly = TRUE)) {
      p <- p + ggrepel::geom_text_repel(
        data = label_df,
        aes(label = gene),
        size = 2.5,
        max.overlaps = 15,
        color = "black"
      )
    } else {
      p <- p + geom_text(
        data = label_df,
        aes(label = gene),
        size = 2.5,
        nudge_y = 0.5,
        color = "black"
      )
    }
  }

  fname <- paste0("phase11b_volcano_", tissue_code, "_", comparison_id, "_parent_", parent_label, ".png")
  ggsave(file.path(PATH_VOLCANO_DIR, fname), plot = p, width = 7, height = 6, dpi = 600)

  return(fname)
}

# ---------------------------------------------------------------------------
# 3. BATCH EXECUTION FUNCTION
# ---------------------------------------------------------------------------
run_one_de <- function(exec_row, adequacy_df, obj_loaded) {
  # exec_row: single row from clean_rows
  # obj_loaded: the merged Seurat object (already loaded)

  result <- list(
    de_id        = exec_row$de_id,
    comparison_id = exec_row$comparison_id,
    tissue       = exec_row$tissue,
    label        = exec_row$label,
    denominator_group = exec_row$denominator_group,
    numerator_group   = exec_row$numerator_group,
    status       = "pending",
    n_genes_tested = NA_integer_,
    n_cells_numerator   = NA_integer_,
    n_cells_denominator = NA_integer_,
    n_samples_numerator   = NA_integer_,
    n_samples_denominator = NA_integer_,
    fc_column_used = NA_character_,
    time_seconds = NA_real_,
    error_message = NA_character_,
    de_table_path = NA_character_,
    volcano_path = NA_character_
  )

  t_start <- proc.time()

  tryCatch({
    # 3a. Set active assay
    DefaultAssay(obj_loaded) <- "RNA"

    # 3b. Filter to young male
    ym_cells <- WhichCells(obj_loaded, expression = age_group == "young" & sex_sample == "male")

    # 3c. Subset to parent label + young male
    parent_cells <- WhichCells(obj_loaded, expression = parent == exec_row$label)
    target_cells <- intersect(parent_cells, ym_cells)

    if (length(target_cells) < 20) {
      result$status <- "skipped"
      result$error_message <- paste0("Insufficient cells after young-male filter: ", length(target_cells))
      return(result)
    }

    obj_subset <- subset(obj_loaded, cells = target_cells)

    # 3d. Verify parent label
    actual_labels <- unique(obj_subset$parent)
    if (!identical(actual_labels, exec_row$label)) {
      result$status <- "skipped"
      result$error_message <- paste0("Parent label mismatch: expected '", exec_row$label,
                                     "', got '", paste(actual_labels, collapse = ", "), "'")
      rm(obj_subset); gc()
      return(result)
    }

    # 3e. nFeature_RNA check
    if (!"nFeature_RNA" %in% colnames(obj_subset@meta.data)) {
      result$status <- "skipped"
      result$error_message <- "nFeature_RNA missing"
      rm(obj_subset); gc()
      return(result)
    }
    if (any(is.na(obj_subset$nFeature_RNA))) {
      result$status <- "skipped"
      result$error_message <- "nFeature_RNA has NA values"
      rm(obj_subset); gc()
      return(result)
    }

    # 3f. Build group label
    obj_subset$group_label <- build_group_label(obj_subset$condition, obj_subset$time_point)

    # Drop cells with unmapped group_label
    valid_cells <- WhichCells(obj_subset, expression = group_label != "")
    if (length(valid_cells) < ncol(obj_subset)) {
      obj_subset <- subset(obj_subset, cells = valid_cells)
    }

    # 3g. JoinLayers
    layers_before <- Layers(obj_subset[["RNA"]])
    obj_subset[["RNA"]] <- JoinLayers(obj_subset[["RNA"]])
    layers_after <- Layers(obj_subset[["RNA"]])

    # 3h. Verify data layer
    data_mat <- GetAssayData(obj_subset, assay = "RNA", layer = "data")
    if (is.null(data_mat)) {
      result$status <- "failed"
      result$error_message <- "RNA@data is NULL after JoinLayers"
      rm(data_mat, obj_subset); gc()
      return(result)
    }

    # 3i. Counts all-zero check
    counts_mat <- GetAssayData(obj_subset, assay = "RNA", layer = "counts")
    if (nnzero(counts_mat) != 0) {
      result$status <- "failed"
      result$error_message <- "RNA@counts has non-zero values"
      rm(data_mat, counts_mat, obj_subset); gc()
      return(result)
    }
    rm(counts_mat)

    # 3j. Select cells: numerator = ident.1, denominator = ident.2
    cells_num <- WhichCells(obj_subset, expression = group_label == exec_row$numerator_group)
    cells_den <- WhichCells(obj_subset, expression = group_label == exec_row$denominator_group)

    result$n_cells_numerator   <- length(cells_num)
    result$n_cells_denominator <- length(cells_den)

    # Runtime adequacy check
    if (length(cells_num) < 10 || length(cells_den) < 10) {
      result$status <- "skipped"
      result$error_message <- paste0("Cells < 10: numerator=", length(cells_num), " denominator=", length(cells_den))
      rm(data_mat, obj_subset); gc()
      return(result)
    }

    # Sample counts (approximate from metadata)
    samples_num <- unique(obj_subset@meta.data[cells_num, "set_id"])
    samples_den <- unique(obj_subset@meta.data[cells_den, "set_id"])
    result$n_samples_numerator   <- length(samples_num)
    result$n_samples_denominator <- length(samples_den)

    if (length(samples_num) < 2 || length(samples_den) < 2) {
      result$status <- "skipped"
      result$error_message <- paste0("Samples < 2: numerator=", length(samples_num), " denominator=", length(samples_den))
      rm(data_mat, obj_subset); gc()
      return(result)
    }

    # 3k. Set Idents
    Idents(obj_subset) <- "group_label"

    # 3l. Run FindMarkers (ident.1 = numerator, ident.2 = denominator)
    t_fm <- system.time({
      de_result <- tryCatch({
        FindMarkers(
          object        = obj_subset,
          ident.1       = exec_row$numerator_group,
          ident.2       = exec_row$denominator_group,
          assay         = "RNA",
          slot          = "data",
          test.use      = "MAST",
          latent.vars   = "nFeature_RNA",
          densify       = FALSE,
          min.cells.group = 10,
          logfc.threshold = 0,
          min.pct       = 0.1,
          only.pos      = FALSE,
          max.cells.per.ident = 2000,
          random.seed   = 1
        )
      }, error = function(e) {
        NULL
      })
    })

    if (is.null(de_result)) {
      result$status <- "failed"
      result$error_message <- "FindMarkers returned error"
      rm(data_mat, obj_subset); gc()
      return(result)
    }

    # 3m. Verify columns
    fc_col <- if ("avg_log2FC" %in% colnames(de_result)) "avg_log2FC" else "avg_logFC"
    result$fc_column_used <- fc_col
    result$n_genes_tested <- nrow(de_result)

    # 3n. Build output table (22-column control-denominator schema)
    de_out <- de_result
    de_out$gene <- rownames(de_result)
    if (fc_col != "avg_log2FC") {
      de_out$avg_log2FC <- de_out[[fc_col]]
    }
    de_out$method          <- "MAST"
    de_out$comparison_id   <- exec_row$comparison_id
    de_out$tissue          <- exec_row$tissue
    de_out$label_level     <- "parent"
    de_out$label           <- exec_row$label
    de_out$denominator_group <- exec_row$denominator_group
    de_out$numerator_group   <- exec_row$numerator_group
    de_out$ident_1_group   <- exec_row$numerator_group
    de_out$ident_2_group   <- exec_row$denominator_group
    de_out$fc_direction_definition <- FC_DIRECTION_DEFINITION
    de_out$n_cells_numerator   <- result$n_cells_numerator
    de_out$n_cells_denominator <- result$n_cells_denominator
    de_out$n_samples_numerator   <- result$n_samples_numerator
    de_out$n_samples_denominator <- result$n_samples_denominator
    de_out$adequacy_tier   <- "approved_for_phase11b"
    de_out$limitations     <- LIMITATIONS_STRING

    # Reorder columns (22 columns)
    first_cols <- c("gene", "avg_log2FC", "p_val", "p_val_adj", "pct.1", "pct.2",
                    "method", "comparison_id", "tissue", "label_level", "label",
                    "denominator_group", "numerator_group", "ident_1_group", "ident_2_group",
                    "fc_direction_definition",
                    "n_cells_numerator", "n_cells_denominator",
                    "n_samples_numerator", "n_samples_denominator", "adequacy_tier", "limitations")
    # Add any original columns not in first_cols (e.g. avg_logFC if different)
    extra_cols <- setdiff(colnames(de_out), first_cols)
    de_out <- de_out[, c(first_cols, extra_cols)]

    # 3o. Write DE table
    tissue_code <- exec_row$tissue
    fname_de <- paste0("phase11b_de_", tissue_code, "_", exec_row$comparison_id,
                       "_parent_", exec_row$label, ".csv")
    write.csv(de_out, file.path(PATH_DE_DIR, fname_de), row.names = FALSE)
    result$de_table_path <- file.path("results/phase11b/de_tables", fname_de)

    # 3p. Generate volcano plot (with numerator/denominator labels)
    fname_volcano <- tryCatch({
      make_volcano(de_out, fc_col, exec_row$comparison_id, exec_row$label, tissue_code,
                   exec_row$numerator_group, exec_row$denominator_group)
    }, error = function(e) {
      warning(paste0("Volcano plot failed for ", exec_row$de_id, ": ", conditionMessage(e)))
      NA_character_
    })
    result$volcano_path <- if (!is.na(fname_volcano)) file.path("results/phase11b/volcano_plots", fname_volcano) else NA_character_

    result$status <- "success"
    result$time_seconds <- round((proc.time() - t_start)["elapsed"], 1)

    # Cleanup
    rm(data_mat, obj_subset, de_result, de_out)
    gc()

    return(result)

  }, error = function(e) {
    result$status <- "failed"
    result$error_message <- conditionMessage(e)
    result$time_seconds <- round((proc.time() - t_start)["elapsed"], 1)
    return(result)
  })
}

# ---------------------------------------------------------------------------
# 4. BATCH EXECUTION: BRAIN
# ---------------------------------------------------------------------------
cat("\n=== Phase 11b: Batch execution — BRAIN ===\n")

# Filter by tissue column (not regex on de_id, to avoid cross-tissue mis-assignment)
brain_rows <- clean_rows[clean_rows$tissue == "brain", ]
cat("  Brain approved rows: ", nrow(brain_rows), "\n")

# Load brain object (reuse from dry-run; obj_brain still in memory)
obj_brain$group_label <- build_group_label(obj_brain$condition, obj_brain$time_point)

brain_results <- vector("list", nrow(brain_rows))
for (i in seq_len(nrow(brain_rows))) {
  row <- brain_rows[i, ]
  cat(sprintf("  [%02d/%02d] %s: %s / %s (num=%s vs den=%s) ...",
              i, nrow(brain_rows), row$de_id, row$comparison_id, row$label, row$numerator_group, row$denominator_group))

  brain_results[[i]] <- run_one_de(row, adequacy, obj_brain)

  status_str <- brain_results[[i]]$status
  time_str <- if (!is.na(brain_results[[i]]$time_seconds)) paste0(brain_results[[i]]$time_seconds, "s") else "NA"
  genes_str <- if (!is.na(brain_results[[i]]$n_genes_tested)) paste0(brain_results[[i]]$n_genes_tested, " genes") else "NA"
  cat(sprintf(" %s (%s, %s)\n", status_str, time_str, genes_str))

  if (status_str == "failed" && grepl("JoinLayers|layer", brain_results[[i]]$error_message, ignore.case = TRUE)) {
    # Track tissue-level layer failures
    brain_layer_failures <- sum(sapply(brain_results, function(r) !is.null(r) && r$status == "failed" && grepl("JoinLayers|layer", r$error_message, ignore.case = TRUE)))
    if (brain_layer_failures >= 3) {
      cat("  STOP: 3+ JoinLayers failures in brain tissue — stopping full run.\n")
      break
    }
  }
}

# Remove brain object, free memory
rm(obj_brain)
gc()
cat("  Brain batch complete. Memory freed.\n")

# ---------------------------------------------------------------------------
# 5. BATCH EXECUTION: BLOOD
# ---------------------------------------------------------------------------
cat("\n=== Phase 11b: Batch execution — BLOOD ===\n")

# Filter by tissue column (not regex on de_id, to avoid cross-tissue mis-assignment)
blood_rows <- clean_rows[clean_rows$tissue == "PB", ]
cat("  Blood approved rows: ", nrow(blood_rows), "\n")

# Load blood object
cat("  Loading blood_merged_seurat.rds ...\n")
obj_blood <- readRDS(PATH_BLOOD_OBJ)
cat("  Loaded: ", ncol(obj_blood), " cells, ", nrow(obj_blood), " genes\n")

DefaultAssay(obj_blood) <- "RNA"
obj_blood$group_label <- build_group_label(obj_blood$condition, obj_blood$time_point)

blood_results <- vector("list", nrow(blood_rows))
for (i in seq_len(nrow(blood_rows))) {
  row <- blood_rows[i, ]
  cat(sprintf("  [%02d/%02d] %s: %s / %s (num=%s vs den=%s) ...",
              i, nrow(blood_rows), row$de_id, row$comparison_id, row$label, row$numerator_group, row$denominator_group))

  blood_results[[i]] <- run_one_de(row, adequacy, obj_blood)

  status_str <- blood_results[[i]]$status
  time_str <- if (!is.na(blood_results[[i]]$time_seconds)) paste0(blood_results[[i]]$time_seconds, "s") else "NA"
  genes_str <- if (!is.na(blood_results[[i]]$n_genes_tested)) paste0(blood_results[[i]]$n_genes_tested, " genes") else "NA"
  cat(sprintf(" %s (%s, %s)\n", status_str, time_str, genes_str))

  if (status_str == "failed" && grepl("JoinLayers|layer", blood_results[[i]]$error_message, ignore.case = TRUE)) {
    blood_layer_failures <- sum(sapply(blood_results, function(r) !is.null(r) && r$status == "failed" && grepl("JoinLayers|layer", r$error_message, ignore.case = TRUE)))
    if (blood_layer_failures >= 3) {
      cat("  STOP: 3+ JoinLayers failures in blood tissue — stopping full run.\n")
      break
    }
  }
}

rm(obj_blood)
gc()
cat("  Blood batch complete. Memory freed.\n")

# ---------------------------------------------------------------------------
# 6. COMPILE RESULTS AND WRITE OUTPUTS
# ---------------------------------------------------------------------------
cat("\n=== Phase 11b: Compiling results ===\n")

all_results <- c(brain_results, blood_results)
results_df <- do.call(rbind, lapply(all_results, function(r) as.data.frame(r, stringsAsFactors = FALSE)))

# Counts
n_success  <- sum(results_df$status == "success")
n_failed   <- sum(results_df$status == "failed")
n_skipped  <- sum(results_df$status == "skipped")
n_attempted <- n_success + n_failed + n_skipped

cat("  Attempted: ", n_attempted, "\n")
cat("  Success:   ", n_success, "\n")
cat("  Failed:    ", n_failed, "\n")
cat("  Skipped:   ", n_skipped, "\n")

# Write runtime status
write.csv(results_df, file.path(PROJECT_ROOT, "docs/phase11b_runtime_status.tsv"), row.names = FALSE)
cat("  Written: docs/phase11b_runtime_status.tsv\n")

# Write method manifest
versions <- get_versions()
manifest <- data.frame(
  parameter = c(
    "method", "test.use", "assay", "slot", "latent.vars", "densify",
    "min.cells.group", "logfc.threshold", "min.pct", "only.pos",
    "direction_convention", "fc_direction_definition",
    "seurat_version", "mast_version", "r_version", "matrix_version",
    "ggplot2_version", "seuratobject_version"
  ),
  value = c(
    "MAST via Seurat FindMarkers", "MAST", "RNA", "data", "nFeature_RNA", "FALSE",
    "10", "0", "0.1", "FALSE",
    "control_denominator", "avg_log2FC = log2(numerator_group / denominator_group)",
    as.character(packageVersion("Seurat")),
    as.character(packageVersion("MAST")),
    paste0(R.version$major, ".", R.version$minor),
    as.character(packageVersion("Matrix")),
    as.character(packageVersion("ggplot2")),
    as.character(packageVersion("SeuratObject"))
  ),
  stringsAsFactors = FALSE
)
write.table(manifest, file.path(PROJECT_ROOT, "docs/phase11b_method_manifest.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat("  Written: docs/phase11b_method_manifest.tsv\n")

# Write warning/limitations table
warning_rows <- results_df[results_df$status != "success", ]
if (nrow(warning_rows) > 0) {
  warning_out <- data.frame(
    de_id = warning_rows$de_id,
    comparison_id = warning_rows$comparison_id,
    label = warning_rows$label,
    status = warning_rows$status,
    error_message = warning_rows$error_message,
    stringsAsFactors = FALSE
  )
} else {
  warning_out <- data.frame(
    de_id = character(), comparison_id = character(), label = character(),
    status = character(), error_message = character(),
    stringsAsFactors = FALSE
  )
}
write.table(warning_out, file.path(PROJECT_ROOT, "docs/phase11b_warning_limitations.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat("  Written: docs/phase11b_warning_limitations.tsv\n")

# Determine final status
if (n_failed == 0 && n_skipped == 0) {
  final_status <- "PASS"
} else if (n_success > 0 && (n_failed + n_skipped) < n_attempted) {
  final_status <- "PASS_WITH_WARNINGS"
} else {
  final_status <- "FAIL"
}
cat("\n  FINAL STATUS: ", final_status, "\n")

# Write execution log
log_lines <- character()
log_lines <- c(log_lines, "# Phase 11b Execution Log")
log_lines <- c(log_lines, "")
log_lines <- c(log_lines, paste0("**Date**: ", Sys.time()))
log_lines <- c(log_lines, paste0("**Status**: ", final_status))
log_lines <- c(log_lines, "")
log_lines <- c(log_lines, "## Summary")
log_lines <- c(log_lines, paste0("- Attempted: ", n_attempted, " rows"))
log_lines <- c(log_lines, paste0("- Success:   ", n_success))
log_lines <- c(log_lines, paste0("- Failed:    ", n_failed))
log_lines <- c(log_lines, paste0("- Skipped:   ", n_skipped))
log_lines <- c(log_lines, "")
log_lines <- c(log_lines, "## Package Versions")
for (i in seq_len(nrow(versions))) {
  log_lines <- c(log_lines, paste0("- ", versions$package[i], ": ", versions$version[i]))
}
log_lines <- c(log_lines, "")
log_lines <- c(log_lines, "## Dry-run")
log_lines <- c(log_lines, "- Object: NK, brain_ShamD02_vs_StrokeD02")
log_lines <- c(log_lines, "- Status: PASS (see logs/phase11b_dryrun_log.md)")
log_lines <- c(log_lines, "")
log_lines <- c(log_lines, "## Direction Convention (Revised)")
log_lines <- c(log_lines, "- Control-denominator convention: avg_log2FC = log2(numerator_group / denominator_group)")
log_lines <- c(log_lines, "- positive avg_log2FC = higher in numerator (case/higher-timepoint)")
log_lines <- c(log_lines, "- negative avg_log2FC = higher in denominator (control/baseline)")
log_lines <- c(log_lines, "- FindMarkers ident.1 = numerator_group, ident.2 = denominator_group")
log_lines <- c(log_lines, "- Old group1-vs-group2 results archived at results/archive/phase11b_group1_vs_group2_legacy/")
log_lines <- c(log_lines, "")
log_lines <- c(log_lines, "## Output Files")
log_lines <- c(log_lines, paste0("- DE tables: ", n_success, " CSVs in results/phase11b/de_tables/"))
log_lines <- c(log_lines, paste0("- Volcano plots: ", sum(!is.na(results_df$volcano_path[results_df$status == "success"])),
                                  " PNGs in results/phase11b/volcano_plots/"))
log_lines <- c(log_lines, "")
log_lines <- c(log_lines, "## Limitations")
log_lines <- c(log_lines, "- All results: exploratory cell-level DE, not confirmatory sample-level inference")
log_lines <- c(log_lines, "- Processed matrix units: preliminary_processed_noninteger_units_uncertain")
log_lines <- c(log_lines, "- counts layer: all-zero, not raw UMI")
log_lines <- c(log_lines, "- nFeature_RNA: descriptive technical covariate, not proven raw-depth proxy")
log_lines <- c(log_lines, "- Seurat p_val_adj: Bonferroni correction (conservative)")
log_lines <- c(log_lines, "- Pseudoreplication caveat: MAST is cell-level, 4 vs 4 biological replicates")
log_lines <- c(log_lines, "")

writeLines(log_lines, file.path(PATH_LOGS, "phase11b_execution_log.md"))
cat("  Written: logs/phase11b_execution_log.md\n")

cat("\n=== Phase 11b execution complete. ===\n")
cat("  Status: ", final_status, "\n")
cat("  DE tables: ", n_success, " / ", n_attempted, "\n")
cat("  Volcano plots: ", sum(!is.na(results_df$volcano_path[results_df$status == "success"])), "\n")
