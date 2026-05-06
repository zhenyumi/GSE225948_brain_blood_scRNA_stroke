#!/usr/bin/env Rscript
# =============================================================================
# Phase 11b SECONDARY CONTINUATION SCRIPT
#   Direction convention: control-denominator — MUST match phase11b_run_parent_de.R
#   avg_log2FC = log2(numerator_group / denominator_group)
#   FindMarkers ident.1 = numerator_group, ident.2 = denominator_group
#
# Processes only rows that do not already have a DE table CSV
# =============================================================================

suppressPackageStartupMessages({
  library(Seurat)
  library(Matrix)
  library(ggplot2)
})

PROJECT_ROOT <- tryCatch(here::here(), error = function(e) getwd())
PATH_EXEC_SPEC  <- file.path(PROJECT_ROOT, "docs/phase11_de_execution_spec.tsv")
PATH_DE_DIR     <- file.path(PROJECT_ROOT, "results/phase11b/de_tables")
PATH_VOLCANO_DIR <- file.path(PROJECT_ROOT, "results/phase11b/volcano_plots")

LIMITATIONS_STRING <- "exploratory_cell_level_DE; not_confirmatory_sample_inference; MAST_cell_level_no_pseudoreplication_correction"
FC_DIRECTION_DEFINITION <- "avg_log2FC = log2(numerator_group / denominator_group)"

build_group_label <- function(condition, time_point) {
  out <- character(length(condition))
  out[condition == "Sham"   & time_point == "Day 2"]  <- "ShamD02"
  out[condition == "Stroke" & time_point == "Day 2"]  <- "StrokeD02"
  out[condition == "Stroke" & time_point == "Day 14"] <- "StrokeD14"
  return(out)
}

make_volcano <- function(de_table, fc_col_name, comparison_id, parent_label, tissue_code,
                         num_label, den_label) {
  de <- de_table
  fc_col <- fc_col_name
  if (fc_col != "avg_log2FC" && "avg_log2FC" %in% colnames(de)) {
  } else if (fc_col != "avg_log2FC") {
    de$avg_log2FC <- de[[fc_col]]
  }
  de$neg_log10_padj <- -log10(pmax(de$p_val_adj, .Machine$double.xmin))

  num_label_short <- ifelse(is.na(num_label), "numerator", num_label)
  den_label_short <- ifelse(is.na(den_label), "denominator", den_label)
  de$sig <- "NS"
  de$sig[de$p_val_adj < 0.05 & de$avg_log2FC > 0.25] <- paste0(num_label_short, " higher")
  de$sig[de$p_val_adj < 0.05 & de$avg_log2FC < -0.25] <- paste0(den_label_short, " higher")
  de$sig[de$p_val_adj >= 0.05 | abs(de$avg_log2FC) <= 0.25] <- "NS"

  sig_genes <- de[de$sig != "NS", ]
  if (nrow(sig_genes) > 10) {
    sig_genes <- sig_genes[order(abs(sig_genes$avg_log2FC), decreasing = TRUE), ]
    sig_genes <- head(sig_genes, 10)
  }
  top_genes <- rownames(sig_genes)

  color_vals <- c("NS" = "grey60")
  color_vals[[paste0(num_label_short, " higher")]] <- "red3"
  color_vals[[paste0(den_label_short, " higher")]] <- "blue3"

  p <- ggplot(de, aes(x = avg_log2FC, y = neg_log10_padj, color = sig)) +
    geom_point(alpha = 0.5, size = 0.8) +
    scale_color_manual(values = color_vals, name = "Direction") +
    geom_vline(xintercept = c(-0.25, 0.25), linetype = "dashed", color = "grey40") +
    geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "grey40") +
    labs(title = paste0("EXPLORATORY — ", tissue_code, " ", comparison_id, " / ", parent_label),
         subtitle = paste0("avg_log2FC = log2(", num_label_short, "/", den_label_short,
                           ") | EXPLORATORY — not confirmatory"),
         x = paste0("avg_log2FC = log2(", num_label_short, "/", den_label_short, ")"),
         y = expression(-log[10](p[adj]))) +
    theme_bw() + theme(plot.title = element_text(size = 10, face = "bold"),
                        plot.subtitle = element_text(size = 8, color = "grey40"),
                        legend.position = "bottom")
  if (length(top_genes) > 0) {
    label_df <- de[top_genes, ]; label_df$gene <- top_genes
    if (requireNamespace("ggrepel", quietly = TRUE)) {
      p <- p + ggrepel::geom_text_repel(data = label_df, aes(label = gene), size = 2.5, max.overlaps = 15, color = "black")
    } else {
      p <- p + geom_text(data = label_df, aes(label = gene), size = 2.5, nudge_y = 0.5, color = "black")
    }
  }
  fname <- paste0("phase11b_volcano_", tissue_code, "_", comparison_id, "_parent_", parent_label, ".png")
  ggsave(file.path(PATH_VOLCANO_DIR, fname), plot = p, width = 7, height = 6, dpi = 600)
  return(fname)
}

# Load spec (now includes direction columns)
exec_spec <- read.delim(PATH_EXEC_SPEC, stringsAsFactors = FALSE, sep = "\t")
clean_rows <- exec_spec[exec_spec$status == "approved_for_phase11b", ]
cat("Clean rows total: ", nrow(clean_rows), "\n")

# Filter to blood rows only (this is the blood continuation script)
clean_rows <- clean_rows[clean_rows$tissue == "PB", ]
cat("Blood clean rows: ", nrow(clean_rows), "\n")

# Find missing rows
existing_tables <- list.files(PATH_DE_DIR, pattern = "\\.csv$")
# Build expected filename for each row
clean_rows$expected_file <- paste0("phase11b_de_", clean_rows$tissue, "_", clean_rows$comparison_id,
                                    "_parent_", clean_rows$label, ".csv")
missing_rows <- clean_rows[!clean_rows$expected_file %in% existing_tables, ]
cat("Missing blood rows: ", nrow(missing_rows), " rows\n")
cat(paste(missing_rows$de_id, collapse = ", "), "\n")

if (nrow(missing_rows) == 0) {
  cat("All 51 DE tables present. Nothing to do.\n")
  quit(status = 0)
}

# Load blood object (all remaining rows are blood)
cat("Loading blood_merged_seurat.rds ...\n")
obj_blood <- readRDS(file.path(PROJECT_ROOT, "objects/phase05b/blood_merged_seurat.rds"))
DefaultAssay(obj_blood) <- "RNA"
obj_blood$group_label <- build_group_label(obj_blood$condition, obj_blood$time_point)
cat("Loaded: ", ncol(obj_blood), " cells\n")

# Process each missing row (control-denominator convention)
for (i in seq_len(nrow(missing_rows))) {
  row <- missing_rows[i, ]
  cat(sprintf("[%02d/%02d] %s: %s / %s (num=%s vs den=%s) ...",
              i, nrow(missing_rows), row$de_id, row$comparison_id, row$label,
              row$numerator_group, row$denominator_group))

  t_start <- proc.time()

  tryCatch({
    DefaultAssay(obj_blood) <- "RNA"
    ym_cells <- WhichCells(obj_blood, expression = age_group == "young" & sex_sample == "male")
    parent_cells <- WhichCells(obj_blood, expression = parent == row$label)
    target_cells <- intersect(parent_cells, ym_cells)

    if (length(target_cells) < 20) {
      cat(" SKIPPED (", length(target_cells), " cells)\n")
      next
    }

    obj_sub <- subset(obj_blood, cells = target_cells)
    obj_sub[["RNA"]] <- JoinLayers(obj_sub[["RNA"]])

    # Control-denominator: numerator = ident.1, denominator = ident.2
    cells_num <- WhichCells(obj_sub, expression = group_label == row$numerator_group)
    cells_den <- WhichCells(obj_sub, expression = group_label == row$denominator_group)

    if (length(cells_num) < 10 || length(cells_den) < 10) {
      cat(" SKIPPED (cells < 10: num=", length(cells_num), " den=", length(cells_den), ")\n")
      rm(obj_sub); gc()
      next
    }

    samples_num <- unique(obj_sub@meta.data[cells_num, "set_id"])
    samples_den <- unique(obj_sub@meta.data[cells_den, "set_id"])
    if (length(samples_num) < 2 || length(samples_den) < 2) {
      cat(" SKIPPED (samples < 2)\n")
      rm(obj_sub); gc()
      next
    }

    Idents(obj_sub) <- "group_label"

    t_fm <- system.time({
      de_result <- tryCatch({
        FindMarkers(object = obj_sub, ident.1 = row$numerator_group, ident.2 = row$denominator_group,
                    assay = "RNA", slot = "data", test.use = "MAST",
                    latent.vars = "nFeature_RNA", densify = FALSE,
                    min.cells.group = 10, logfc.threshold = 0, min.pct = 0.1, only.pos = FALSE,
                    max.cells.per.ident = 2000, random.seed = 1)
      }, error = function(e) { cat(" ERROR:", conditionMessage(e)); NULL })
    })

    if (is.null(de_result)) { cat("\n"); rm(obj_sub); gc(); next }

    fc_col <- if ("avg_log2FC" %in% colnames(de_result)) "avg_log2FC" else "avg_logFC"

    # Build 22-column output (control-denominator schema)
    de_out <- de_result
    de_out$gene <- rownames(de_result)
    if (fc_col != "avg_log2FC") de_out$avg_log2FC <- de_out[[fc_col]]
    de_out$method <- "MAST"
    de_out$comparison_id <- row$comparison_id
    de_out$tissue <- row$tissue
    de_out$label_level <- "parent"
    de_out$label <- row$label
    de_out$denominator_group <- row$denominator_group
    de_out$numerator_group <- row$numerator_group
    de_out$ident_1_group <- row$numerator_group
    de_out$ident_2_group <- row$denominator_group
    de_out$fc_direction_definition <- FC_DIRECTION_DEFINITION
    de_out$n_cells_numerator <- length(cells_num)
    de_out$n_cells_denominator <- length(cells_den)
    de_out$n_samples_numerator <- length(samples_num)
    de_out$n_samples_denominator <- length(samples_den)
    de_out$adequacy_tier <- "approved_for_phase11b"
    de_out$limitations <- LIMITATIONS_STRING

    # 22-column schema
    first_cols <- c("gene", "avg_log2FC", "p_val", "p_val_adj", "pct.1", "pct.2",
                    "method", "comparison_id", "tissue", "label_level", "label",
                    "denominator_group", "numerator_group", "ident_1_group", "ident_2_group",
                    "fc_direction_definition",
                    "n_cells_numerator", "n_cells_denominator",
                    "n_samples_numerator", "n_samples_denominator", "adequacy_tier", "limitations")
    extra_cols <- setdiff(colnames(de_out), first_cols)
    de_out <- de_out[, c(first_cols, extra_cols)]

    fname_de <- row$expected_file
    write.csv(de_out, file.path(PATH_DE_DIR, fname_de), row.names = FALSE)

    fname_vol <- tryCatch(
      make_volcano(de_out, fc_col, row$comparison_id, row$label, row$tissue,
                   row$numerator_group, row$denominator_group),
      error = function(e) NA_character_
    )

    elapsed <- round((proc.time() - t_start)["elapsed"], 1)
    cat(sprintf(" success (%ss, %d genes)\n", elapsed, nrow(de_result)))

    rm(obj_sub, de_result, de_out)
    gc()

  }, error = function(e) {
    cat(" FAILED:", conditionMessage(e), "\n")
  })
}

# Verify final count
final_count <- length(list.files(PATH_DE_DIR, pattern = "\\.csv$"))
cat("\nFinal DE table count: ", final_count, " / 51\n")
