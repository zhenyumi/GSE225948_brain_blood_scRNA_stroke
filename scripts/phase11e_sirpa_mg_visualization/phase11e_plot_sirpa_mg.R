#!/usr/bin/env Rscript
# =============================================================================
# Phase 11e: Supplemental Sirpa GSM-Level Visualization in Microglia
# Project: GSE225948_brain_blood_scRNA_stroke
# Date:    2026-05-05
#
# Purpose: Supplemental visualization of SIRPalpha (Sirpa) expression in young
#          male brain microglia (Mg). Uses the SAME 6000-cell Mg plotting subset
#          as Phase 11d Cd47. Reads cell barcodes from Phase 11d manifest, loads
#          brain Seurat object read-only, subsets to 6000 cells, JoinLayers on
#          subset only, extracts Sirpa from RNA data layer.
#
# User corrections applied (2026-05-05):
#   1. JoinLayers on 6000-cell subset only, not full brain object
#   2. Actual cell barcode matching with all() check + stop on failure
#   3. Full DE annotation columns including pct.1/pct.2 + ident groups
#   4. Figure captions use "SIRPalpha (Sirpa)"
#   5. Positive-only violin is supplementary
#   6. Careful interpretation notes (no overclaiming)
#   7. Skills are optional dependencies
#   8. Resource usage reporting
# =============================================================================

suppressPackageStartupMessages({
  library(Seurat)
  library(ggplot2)
  library(viridis)
  library(dplyr)
})

# ---------------------------------------------------------------------------
# 0. CONSTANTS AND PATHS
# ---------------------------------------------------------------------------
PROJECT_ROOT <- tryCatch(here::here(), error = function(e) getwd())

PATH_OUT_DIR <- file.path(PROJECT_ROOT, "results/phase11e_sirpa_mg_visualization")

# Phase 11d Cd47 cell manifest (read-only input for cell barcodes)
PATH_CD47_MANIFEST <- file.path(PROJECT_ROOT,
  "results/phase11d_cd47_visualization/phase11d_cd47_mg_cell_subset_manifest.tsv")

# Brain Seurat object (read-only)
PATH_BRAIN_OBJECT <- file.path(PROJECT_ROOT, "objects/phase05b/brain_merged_seurat.rds")

# Phase 11b Mg DE CSVs (read-only for Sirpa annotation)
PATH_DE_CSVS <- c(
  file.path(PROJECT_ROOT, "results/phase11b/de_tables/phase11b_de_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.csv"),
  file.path(PROJECT_ROOT, "results/phase11b/de_tables/phase11b_de_brain_brain_ShamD02_vs_StrokeD14_parent_Mg.csv"),
  file.path(PROJECT_ROOT, "results/phase11b/de_tables/phase11b_de_brain_brain_StrokeD02_vs_StrokeD14_parent_Mg.csv")
)

# Gene symbol
GENE_SYMBOL <- "Sirpa"
GENE_DISPLAY <- "SIRPalpha (Sirpa)"

# Display group ordering
DISPLAY_GROUPS <- c("Sham D02", "Stroke D02", "Stroke D14")
INTERNAL_GROUPS <- c("ShamD02", "StrokeD02", "StrokeD14")

# Wong palette (colorblind-safe categorical)
WONG_COLORS <- c("Sham D02" = "#0072B2", "Stroke D02" = "#D55E00", "Stroke D14" = "#009E73")

# Base font size
BASE_SIZE <- 12

# Resource tracking
resource_log <- list()

# ---------------------------------------------------------------------------
# 1. PRE-FLIGHT CHECKS
# ---------------------------------------------------------------------------
cat("=== Phase 11e: Pre-flight checks ===\n")

# Check Phase 11d PASS
yml <- readLines(file.path(PROJECT_ROOT, "config/project.yml"))
phase11d_status <- grep("^phase11d_status:", yml, value = TRUE)
if (length(phase11d_status) == 0 || !grepl("PASS", phase11d_status)) {
  stop("STOP: Phase 11d status is not PASS in config/project.yml.")
}
cat("  Phase 11d PASS: PASS\n")

# Check Phase 11b manifest has max.cells.per.ident=2000 and random.seed=1
manifest <- read.delim(file.path(PROJECT_ROOT, "docs/phase11b_method_manifest.tsv"),
                        stringsAsFactors = FALSE, sep = "\t")
mcpi <- manifest$value[manifest$parameter == "max.cells.per.ident"]
rs <- manifest$value[manifest$parameter == "random.seed"]
if (mcpi != "2000") stop("STOP: max.cells.per.ident != 2000 in manifest.")
if (rs != "1") stop("STOP: random.seed != 1 in manifest.")
cat("  max.cells.per.ident=2000, random.seed=1: PASS\n")

# Check brain object exists
if (!file.exists(PATH_BRAIN_OBJECT)) stop("STOP: brain Seurat object not found.")
cat("  Brain object exists: PASS\n")
cat("  Brain object disk size: ",
    format(file.size(PATH_BRAIN_OBJECT), big.mark = ","), " bytes\n")

# Check CD47 cell manifest
if (!file.exists(PATH_CD47_MANIFEST)) stop("STOP: Phase 11d cell manifest not found.")
cd47_cm <- read.csv(PATH_CD47_MANIFEST, stringsAsFactors = FALSE)
if (nrow(cd47_cm) != 6000) stop("STOP: Expected 6000 rows, found ", nrow(cd47_cm))
cat("  Phase 11d cell manifest: 6000 rows: PASS\n")

# Check 4 GSMs per group
for (g in INTERNAL_GROUPS) {
  gsms <- unique(cd47_cm$sample_id[cd47_cm$group_label == g])
  if (length(gsms) != 4) stop("STOP: Expected 4 GSMs in ", g, ", found ", length(gsms))
}
cat("  4 GSMs per group: PASS\n")

# Check 2000 cells per group
for (g in INTERNAL_GROUPS) {
  n_cells <- sum(cd47_cm$group_label == g)
  if (n_cells != 2000) stop("STOP: Expected 2000 cells in ", g, ", found ", n_cells)
}
cat("  2000 cells per group: PASS\n")

# Check DE CSVs exist
for (p in PATH_DE_CSVS) {
  if (!file.exists(p)) stop("STOP: DE CSV not found: ", p)
}
cat("  All 3 Mg DE CSVs exist: PASS\n")

cat("  Pre-flight checks: ALL PASS\n\n")

# ---------------------------------------------------------------------------
# 2. LOAD BRAIN SEURAT OBJECT
# ---------------------------------------------------------------------------
cat("=== Phase 11e: Loading brain Seurat object ===\n")
t0 <- proc.time()

brain_obj <- readRDS(PATH_BRAIN_OBJECT)
cat("  Object loaded: ", ncol(brain_obj), " cells x ", nrow(brain_obj), " genes\n")
resource_log$brain_obj_cells <- ncol(brain_obj)
resource_log$brain_obj_genes <- nrow(brain_obj)

cat("  Setting DefaultAssay to RNA\n")
DefaultAssay(brain_obj) <- "RNA"

# ---------------------------------------------------------------------------
# 3. MATCH AND SUBSET CELLS (correction #2: actual matching, not format check)
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Cell barcode matching ===\n")

cell_barcodes <- cd47_cm$cell_barcode
cat("  Target barcodes from Phase 11d manifest: ", length(cell_barcodes), "\n")

# Actual matching check
matched <- cell_barcodes %in% colnames(brain_obj)
n_matched <- sum(matched)
n_unmatched <- sum(!matched)

cat("  Matched: ", n_matched, " / ", length(cell_barcodes), "\n")

if (n_unmatched > 0) {
  unmatched_barcodes <- cell_barcodes[!matched]
  cat("  STOP: ", n_unmatched, " barcodes not found in brain Seurat object.\n")
  cat("  First 10 unmatched:\n")
  cat(paste("   ", head(unmatched_barcodes, 10)), sep = "\n")
  # Write unmatched list
  writeLines(unmatched_barcodes,
             file.path(PATH_OUT_DIR, "phase11e_unmatched_barcodes.txt"))
  stop("STOP: Cell barcode matching failed. Unmatched barcodes written to phase11e_unmatched_barcodes.txt")
}

if (n_matched != 6000) {
  stop("STOP: Expected 6000 matched cells, found ", n_matched)
}

cat("  All 6000 barcodes matched: PASS\n")

# Subset to 6000 cells (correction #1: subset BEFORE JoinLayers)
cat("  Subsetting brain object to 6000 cells...\n")
brain_subset <- brain_obj[, cell_barcodes]
cat("  Subset dimensions: ", ncol(brain_subset), " cells x ", nrow(brain_subset), " genes\n")
resource_log$subset_cells <- ncol(brain_subset)

# Free full brain object to save memory
rm(brain_obj)
gc()
cat("  Full brain object released from memory\n")

# ---------------------------------------------------------------------------
# 4. JoinLayers ON SUBSET ONLY (correction #1)
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: JoinLayers on 6000-cell subset ===\n")
cat("  Layers before JoinLayers:\n")
cat(paste("   ", Layers(brain_subset)), sep = "\n")

brain_subset <- JoinLayers(brain_subset)

cat("  Layers after JoinLayers:\n")
cat(paste("   ", Layers(brain_subset)), sep = "\n")

# Confirm counts layer is all-zero (sparse-safe)
counts_nnz <- Matrix::nnzero(GetAssayData(brain_subset, layer = "counts"))
cat("  RNA counts layer nnzero: ", counts_nnz, "\n")
if (counts_nnz > 0) {
  warning("WARNING: counts layer has non-zero values. Matrix status remains uncertain.")
}
resource_log$counts_layer_nnz <- counts_nnz

# ---------------------------------------------------------------------------
# 5. EXTRACT Sirpa EXPRESSION FROM RNA DATA LAYER
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Extracting Sirpa expression ===\n")

if (!GENE_SYMBOL %in% rownames(brain_subset)) {
  stop("STOP: '", GENE_SYMBOL, "' not found in RNA data layer rownames.")
}

sirpa_expr <- GetAssayData(brain_subset, layer = "data")[GENE_SYMBOL, ]
cat("  Sirpa extracted: ", length(sirpa_expr), " cells\n")
cat("  Sirpa expression range: ", round(min(sirpa_expr), 4), " - ",
    round(max(sirpa_expr), 4), "\n")
cat("  Sirpa-positive cells (expr > 0): ", sum(sirpa_expr > 0), " / ",
    length(sirpa_expr), " (", round(sum(sirpa_expr > 0) / length(sirpa_expr) * 100, 1), "%)\n")

# Free subset object after extraction
rm(brain_subset)
gc()
cat("  Subset object released from memory\n")
resource_log$sirpa_positive_total <- sum(sirpa_expr > 0)
resource_log$sirpa_positive_pct <- round(sum(sirpa_expr > 0) / length(sirpa_expr) * 100, 1)

# Record resource
resource_log$extraction_time_sec <- round((proc.time() - t0)["elapsed"], 1)
cat("  Extraction time: ", resource_log$extraction_time_sec, " seconds\n")

# ---------------------------------------------------------------------------
# 6. BUILD CELL MANIFEST WITH Sirpa EXPRESSION
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Building cell manifest ===\n")

sirpa_cm <- data.frame(
  cell_barcode = cell_barcodes,
  sample_id = cd47_cm$sample_id,
  Replicate = cd47_cm$Replicate,
  group_label = cd47_cm$group_label,
  display_group = cd47_cm$display_group,
  sirpa_expression = as.numeric(sirpa_expr[cell_barcodes]),
  sirpa_positive = as.numeric(sirpa_expr[cell_barcodes]) > 0,
  stringsAsFactors = FALSE
)

write.table(sirpa_cm,
            file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_cell_subset_manifest.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat("  Cell manifest written: ", nrow(sirpa_cm), " rows\n")

# ---------------------------------------------------------------------------
# 7. COMPUTE GSM-LEVEL SAMPLE SUMMARY
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Computing GSM-level sample summary ===\n")

sample_summary <- sirpa_cm %>%
  group_by(sample_id, Replicate, group_label, display_group) %>%
  summarise(
    n_cells_mg_subset = n(),
    n_sirpa_positive = sum(sirpa_positive),
    pct_sirpa_positive = round(sum(sirpa_positive) / n() * 100, 4),
    mean_sirpa_expression = round(mean(sirpa_expression), 4),
    median_sirpa_expression = round(median(sirpa_expression), 4),
    mean_positive_sirpa_expression = round(mean(sirpa_expression[sirpa_positive]), 4),
    .groups = "drop"
  ) %>%
  mutate(replicate_label = paste0("R", Replicate))

write.table(sample_summary,
            file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_sample_summary_maxcells2000.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat("  Sample summary: ", nrow(sample_summary), " rows (expected 12)\n")
if (nrow(sample_summary) != 12) stop("STOP: Expected 12 rows in sample summary.")

# Print summary
cat("\n  GSM-level Sirpa summary:\n")
for (i in seq_len(nrow(sample_summary))) {
  r <- sample_summary[i, ]
  cat(paste0("    ", r$sample_id, " (", r$display_group, " R", r$Replicate, "): ",
             "n=", r$n_cells_mg_subset, " | Sirpa+=", r$n_sirpa_positive, "/",
             r$n_cells_mg_subset, " (", round(r$pct_sirpa_positive, 1), "%)",
             " | mean_expr=", round(r$mean_sirpa_expression, 4),
             " | mean_positive=", round(r$mean_positive_sirpa_expression, 4), "\n"))
}

# ---------------------------------------------------------------------------
# 8. READ Phase 11b Sirpa DE ANNOTATION (correction #3: full columns)
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Reading Phase 11b Sirpa DE annotation ===\n")

de_rows <- list()
for (i in seq_along(PATH_DE_CSVS)) {
  de_df <- read.csv(PATH_DE_CSVS[i], stringsAsFactors = FALSE)
  sirpa_row <- de_df[de_df$gene == GENE_SYMBOL, ]
  if (nrow(sirpa_row) == 0) {
    stop("STOP: Sirpa not found in ", PATH_DE_CSVS[i])
  }
  de_rows[[i]] <- sirpa_row
}

de_annotation <- do.call(rbind, de_rows)
cat("  Sirpa DE rows found: ", nrow(de_annotation), " (expected 3)\n")
if (nrow(de_annotation) != 3) stop("STOP: Expected 3 Sirpa DE rows.")

# Select required columns (correction #3)
de_cols <- c("gene", "avg_log2FC", "p_val", "p_val_adj", "pct.1", "pct.2",
             "denominator_group", "numerator_group", "ident_1_group", "ident_2_group",
             "fc_direction_definition",
             "n_cells_numerator", "n_cells_denominator",
             "n_samples_numerator", "n_samples_denominator")

# Add comparison_id if present
if ("comparison_id" %in% colnames(de_annotation)) {
  de_cols <- c("gene", "comparison_id", de_cols[-1])
}

de_out <- de_annotation[, de_cols[de_cols %in% colnames(de_annotation)]]

# Add limitations column
de_out$limitations <- "exploratory_cell_level_DE; not_confirmatory_sample_inference; MAST_cell_level_no_pseudoreplication_correction; padj=1 means Bonferroni_correction did not pass, not that there is no difference"

write.table(de_out,
            file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_de_annotation.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat("  DE annotation written: ", nrow(de_out), " rows\n")

# Print DE summary
cat("\n  Phase 11b Sirpa DE annotations:\n")
for (i in seq_len(nrow(de_out))) {
  r <- de_out[i, ]
  cat(paste0("    ", r$comparison_id, ":",
             " avg_log2FC=", round(r$avg_log2FC, 4),
             " | p_val=", format(r$p_val, digits = 3),
             " | p_val_adj=", format(r$p_val_adj, digits = 3),
             " | pct.1=", r$pct.1, " | pct.2=", r$pct.2,
             " | num=", r$numerator_group, " | den=", r$denominator_group,
             "\n"))
}

# ---------------------------------------------------------------------------
# 9. COMPUTE GROUP-LEVEL SUMMARY
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Computing group-level summary ===\n")

display_group_map <- c("ShamD02" = "Sham D02", "StrokeD02" = "Stroke D02", "StrokeD14" = "Stroke D14")

group_summary <- sample_summary %>%
  mutate(display_group = factor(display_group, levels = DISPLAY_GROUPS)) %>%
  group_by(group_label, display_group) %>%
  summarise(
    n_gsm = n(),
    total_cells_in_plotting_subset = sum(n_cells_mg_subset),
    mean_pct_sirpa_positive = round(mean(pct_sirpa_positive), 4),
    median_pct_sirpa_positive = round(median(pct_sirpa_positive), 4),
    min_pct_sirpa_positive = round(min(pct_sirpa_positive), 4),
    max_pct_sirpa_positive = round(max(pct_sirpa_positive), 4),
    mean_sirpa_expression_group_mean = round(mean(mean_sirpa_expression), 4),
    median_sirpa_expression_group_median = round(median(mean_sirpa_expression), 4),
    min_mean_sirpa_expression = round(min(mean_sirpa_expression), 4),
    max_mean_sirpa_expression = round(max(mean_sirpa_expression), 4),
    low_cell_count_gsm_flag = any(n_cells_mg_subset < 50),
    .groups = "drop"
  )

write.table(group_summary,
            file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_group_summary.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat("  Group summary written: ", nrow(group_summary), " rows\n")

cat("\n  Group-level Sirpa summary:\n")
for (i in seq_len(nrow(group_summary))) {
  r <- group_summary[i, ]
  cat(paste0("    ", r$display_group, ":",
             " n_gsm=", r$n_gsm,
             " | total_cells=", r$total_cells_in_plotting_subset,
             " | mean_pct_Sirpa+=", round(r$mean_pct_sirpa_positive, 1), "%",
             " (", round(r$min_pct_sirpa_positive, 1), "%-",
             round(r$max_pct_sirpa_positive, 1), "%)",
             " | mean_expr=", round(r$mean_sirpa_expression_group_mean, 4),
             " (", round(r$min_mean_sirpa_expression, 4), "-",
             round(r$max_mean_sirpa_expression, 4), ")",
             " | low_cell_flag=", r$low_cell_count_gsm_flag, "\n"))
}

# ---------------------------------------------------------------------------
# 10. PREPARE PLOTTING DATA
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Preparing plotting data ===\n")

# Factor levels for sample summary
ss <- as.data.frame(sample_summary)
ss$display_group <- factor(ss$display_group, levels = DISPLAY_GROUPS)

# Factor levels for cell manifest
sirpa_cm$display_group <- factor(display_group_map[sirpa_cm$group_label],
                                  levels = DISPLAY_GROUPS)

# Add replicate short ID
ss$rep_short <- paste0("R", ss$Replicate)

# Jitter seed for consistent point placement
set.seed(1)
ss$jitter_x <- as.numeric(ss$display_group) + runif(nrow(ss), -0.08, 0.08)

# Fix factor levels for group summary
group_summary$display_group <- factor(group_summary$display_group, levels = DISPLAY_GROUPS)

cat("  Plotting data prepared\n")

# ---------------------------------------------------------------------------
# 11. FIGURE 1: GSM-level Sirpa-positive fraction dot/superplot
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Figure 1 — % Sirpa+ dot/superplot ===\n")

p1 <- ggplot(ss, aes(x = display_group, y = pct_sirpa_positive)) +
  # Min-max range bars behind points (correction: use min-max, not SEM)
  geom_errorbar(
    data = group_summary,
    inherit.aes = FALSE,
    aes(x = display_group,
        ymin = min_pct_sirpa_positive,
        ymax = max_pct_sirpa_positive),
    width = 0.25, color = "#888888", linewidth = 0.6
  ) +
  # GSM-level points (correction: group color fill, black border)
  geom_point(
    aes(x = jitter_x, fill = display_group),
    size = 3.0, shape = 21, color = "black", stroke = 1.0
  ) +
  scale_fill_manual(values = WONG_COLORS) +
  # Group median horizontal lines (correction: median, not mean)
  geom_hline(
    data = group_summary,
    inherit.aes = FALSE,
    aes(yintercept = median_pct_sirpa_positive),
    linetype = "dashed", color = "#CC3333", linewidth = 0.6
  ) +
  # GSM7060821 annotation (low cell count)
  annotate("text",
           x = 2 + 0.15,
           y = ss$pct_sirpa_positive[ss$sample_id == "GSM7060821"] - 1.5,
           label = "GSM7060821\nn=38", size = 3.0, hjust = 0, color = "#555555") +
  # Replicate labels next to points
  geom_text(
    aes(x = jitter_x + 0.08, label = rep_short),
    size = 2.5, hjust = 0, color = "#666666"
  ) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1))) +
  labs(
    x = NULL,
    y = paste0(GENE_DISPLAY, "-positive Mg cells (%)"),
    title = paste0("GSM-level ", GENE_DISPLAY, "+ fraction in young male brain microglia"),
    caption = paste0(
      "Each circle = one GSM-level pooled experiment (4-5 pooled hemispheres), not one mouse. ",
      "Red dashed line = group median; error bars = min-max range across 4 pooled experiments. ",
      "GSM7060821 has only 38 Mg cells in the maxcells2000 plotting subset. ",
      "All summaries from max.cells.per.ident=2000, random.seed=1 plotting subset. ",
      "Descriptive supplemental visualization only; not confirmatory."
    )
  ) +
  theme_bw(base_size = BASE_SIZE) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", linewidth = 0.5),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color = "black"),
    plot.caption = element_text(size = 7.5, hjust = 0, lineheight = 1.2),
    plot.title = element_text(size = 12, face = "bold"),
    legend.position = "none"
  )

ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_pct_positive_dotplot.png"),
       p1, width = 7, height = 5.5, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_pct_positive_dotplot.pdf"),
       p1, width = 7, height = 5.5)
cat("  Saved: phase11e_sirpa_mg_pct_positive_dotplot.png/pdf\n")

# ---------------------------------------------------------------------------
# 12. FIGURE 2: GSM-level mean Sirpa expression dot/superplot
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Figure 2 — Mean Sirpa expression dot/superplot ===\n")

p2 <- ggplot(ss, aes(x = display_group, y = mean_sirpa_expression)) +
  # Min-max range bars
  geom_errorbar(
    data = group_summary,
    inherit.aes = FALSE,
    aes(x = display_group,
        ymin = min_mean_sirpa_expression,
        ymax = max_mean_sirpa_expression),
    width = 0.25, color = "#888888", linewidth = 0.6
  ) +
  # GSM-level points (group color, black border)
  geom_point(
    aes(x = jitter_x, fill = display_group),
    size = 3.0, shape = 21, color = "black", stroke = 1.0
  ) +
  scale_fill_manual(values = WONG_COLORS) +
  # Group median horizontal lines
  geom_hline(
    data = group_summary,
    inherit.aes = FALSE,
    aes(yintercept = median_sirpa_expression_group_median),
    linetype = "dashed", color = "#CC3333", linewidth = 0.6
  ) +
  # GSM7060821 annotation
  annotate("text",
           x = 2 + 0.15,
           y = ss$mean_sirpa_expression[ss$sample_id == "GSM7060821"] + 0.02,
           label = "GSM7060821\nn=38", size = 3.0, hjust = 0, color = "#555555") +
  # Replicate labels
  geom_text(
    aes(x = jitter_x + 0.08, label = rep_short),
    size = 2.5, hjust = 0, color = "#666666"
  ) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1))) +
  labs(
    x = NULL,
    y = paste0("Mean ", GENE_DISPLAY, " processed expression\n(RNA data layer)"),
    title = paste0("GSM-level mean ", GENE_DISPLAY, " expression in young male brain microglia"),
    caption = paste0(
      "Each circle = one GSM-level pooled experiment (4-5 pooled hemispheres), not one mouse. ",
      "Red dashed line = group median; error bars = min-max range across 4 pooled experiments. ",
      "Individual mouse-level expression cannot be recovered from pooled experiments. ",
      "max.cells.per.ident=2000, random.seed=1. Descriptive supplemental only."
    )
  ) +
  theme_bw(base_size = BASE_SIZE) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", linewidth = 0.5),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color = "black"),
    plot.caption = element_text(size = 7.5, hjust = 0, lineheight = 1.2),
    plot.title = element_text(size = 12, face = "bold"),
    legend.position = "none"
  )

ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_mean_expression_dotplot.png"),
       p2, width = 7, height = 5.5, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_mean_expression_dotplot.pdf"),
       p2, width = 7, height = 5.5)
cat("  Saved: phase11e_sirpa_mg_mean_expression_dotplot.png/pdf\n")

# ---------------------------------------------------------------------------
# 13. FIGURE 3: Enhanced bubble-scatter plot
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Figure 3 — Bubble-scatter plot (main recommended) ===\n")

p3 <- ggplot(ss, aes(x = display_group, y = pct_sirpa_positive)) +
  # Bubble points: size = n_cells, color = mean expression
  geom_point(
    aes(size = n_cells_mg_subset, color = mean_sirpa_expression),
    alpha = 0.85
  ) +
  # GSM labels
  geom_text(
    aes(label = rep_short),
    size = 2.5, vjust = -1.2, color = "#333333"
  ) +
  # GSM7060821 annotation
  annotate("text",
           x = 2,
           y = ss$pct_sirpa_positive[ss$sample_id == "GSM7060821"] + 2.5,
           label = "GSM7060821 (n=38)", size = 3.0, hjust = 0.5, color = "#333333",
           fontface = "italic") +
  scale_size_continuous(
    name = "n cells in plotting subset",
    range = c(2.5, 8),
    breaks = c(50, 200, 500, 1000)
  ) +
  scale_color_viridis_c(
    name = paste0("Mean ", GENE_DISPLAY, "\nexpression"),
    option = "viridis",
    limits = c(0, max(ss$mean_sirpa_expression, na.rm = TRUE) * 1.1),
    direction = 1
  ) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1))) +
  labs(
    x = NULL,
    y = paste0(GENE_DISPLAY, "-positive Mg cells (%)"),
    title = paste0(GENE_DISPLAY, " in young male brain microglia: GSM-level bubble-scatter"),
    subtitle = "y-axis = biological readout (% positive); color = mean expression; size = cell count",
    caption = paste0(
      "Each circle = one GSM-level pooled experiment (4-5 pooled hemispheres), not one mouse. ",
      "size = n cells in maxcells2000 plotting subset; color = mean processed expression. ",
      "GSM7060821 (StrokeD02 rep 3) has only 38 Mg cells; interpret with caution. ",
      "All from max.cells.per.ident=2000, random.seed=1 plotting subset. ",
      "Individual mouse-level expression cannot be recovered from pooled experiments. ",
      "MAIN RECOMMENDED FIGURE. Descriptive supplemental visualization only."
    )
  ) +
  theme_bw(base_size = BASE_SIZE) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", linewidth = 0.5),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color = "black"),
    plot.caption = element_text(size = 7.5, hjust = 0, lineheight = 1.2),
    plot.title = element_text(size = 12, face = "bold"),
    plot.subtitle = element_text(size = 9.5, color = "#555555"),
    legend.position = "right"
  )

ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_bubble_scatter.png"),
       p3, width = 8.5, height = 6, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_bubble_scatter.pdf"),
       p3, width = 8.5, height = 6)
cat("  Saved: phase11e_sirpa_mg_bubble_scatter.png/pdf\n")

# ---------------------------------------------------------------------------
# 14. FIGURE 4: Sirpa-positive-only expression distribution (SUPPLEMENTARY)
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Figure 4 — Positive-only violin (SUPPLEMENTARY) ===\n")

# Filter to Sirpa-positive cells only
cm_pos <- sirpa_cm[sirpa_cm$sirpa_positive == TRUE, ]
cat(paste0("  Sirpa-positive cells: ", nrow(cm_pos), "/", nrow(sirpa_cm), " (",
           round(nrow(cm_pos)/nrow(sirpa_cm)*100, 1), "%)\n"))

# Check if positive cells are sufficient per group
for (g in DISPLAY_GROUPS) {
  n_pos <- sum(cm_pos$display_group == g)
  cat(paste0("    ", g, ": ", n_pos, " positive cells\n"))
  if (n_pos < 20) {
    warning(paste0("WARNING: Only ", n_pos, " Sirpa-positive cells in ", g,
                   ". Violin may be unreliable."))
  }
}

# GSM-level mean among positive cells
gsm_pos_summary <- data.frame(
  display_group = ss$display_group,
  mean_positive_sirpa = ss$mean_positive_sirpa_expression,
  sample_id = ss$sample_id,
  rep_short = ss$rep_short,
  n_positive = ss$n_sirpa_positive,
  stringsAsFactors = FALSE
)
gsm_pos_summary$display_group <- factor(gsm_pos_summary$display_group, levels = DISPLAY_GROUPS)

set.seed(1)
gsm_pos_summary$jitter_x <- as.numeric(gsm_pos_summary$display_group) +
  runif(nrow(gsm_pos_summary), -0.08, 0.08)

p4 <- ggplot(cm_pos, aes(x = display_group, y = sirpa_expression, fill = display_group)) +
  geom_violin(alpha = 0.5, trim = FALSE, scale = "width", show.legend = FALSE) +
  # GSM-level mean among positive cells
  geom_point(
    data = gsm_pos_summary,
    aes(x = jitter_x, y = mean_positive_sirpa),
    size = 2.5, shape = 21, fill = "white", color = "black", stroke = 0.8
  ) +
  # GSM7060821 label
  geom_text(
    data = gsm_pos_summary[gsm_pos_summary$sample_id == "GSM7060821", ],
    aes(x = jitter_x, y = mean_positive_sirpa, label = paste0("n=", n_positive)),
    size = 2.5, vjust = -1.2, hjust = 0.5, color = "#555555"
  ) +
  scale_fill_manual(values = WONG_COLORS) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.05))) +
  labs(
    x = NULL,
    y = paste0(GENE_DISPLAY, " expression (positive cells only)"),
    title = paste0(GENE_DISPLAY, " expression among Sirpa-positive Mg cells only"),
    caption = paste0(
      "SUPPLEMENTARY FIGURE. Distribution shows only cells with Sirpa expression > 0. ",
      "This is NOT the distribution of all Mg cells; many Mg cells are Sirpa-negative. ",
      "Overlaid white circles = GSM-level mean among positive cells. ",
      "Each point = one GSM-level pooled experiment, not one mouse. ",
      "GSM7060821 has low n (", gsm_pos_summary$n_positive[gsm_pos_summary$sample_id == "GSM7060821"],
      " positive cells). max.cells.per.ident=2000, random.seed=1."
    )
  ) +
  theme_bw(base_size = BASE_SIZE) +
  theme(
    panel.grid.major.x = element_blank(),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", linewidth = 0.5),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color = "black"),
    plot.caption = element_text(size = 7.5, hjust = 0, lineheight = 1.2),
    plot.title = element_text(size = 12, face = "bold"),
    legend.position = "none"
  )

ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_positive_only_violin.png"),
       p4, width = 7, height = 5.5, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_positive_only_violin.pdf"),
       p4, width = 7, height = 5.5)
cat("  Saved: phase11e_sirpa_mg_positive_only_violin.png/pdf\n")

# ---------------------------------------------------------------------------
# 15. WRITE INTERPRETATION NOTES (correction #6: careful language)
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Writing interpretation notes ===\n")

# Identify high-expression and low-expression GSMs for notes
strokeD14_high <- ss$sample_id[ss$group_label == "StrokeD14" &
                                ss$pct_sirpa_positive > median(ss$pct_sirpa_positive[ss$group_label == "StrokeD14"])]
strokeD14_low <- ss$sample_id[ss$group_label == "StrokeD14" &
                               ss$pct_sirpa_positive <= median(ss$pct_sirpa_positive[ss$group_label == "StrokeD14"])]

interpretation_notes <- data.frame(
  note_id = c("N01", "N02", "N03", "N04", "N05", "N06", "N07", "N08"),
  note_text = c(
    "Phase 11b MAST cell-level results suggest higher Sirpa expression in StrokeD02 and StrokeD14 versus Sham at the effect-size level (avg_log2FC positive), but the two Sham comparisons did not pass Bonferroni correction (p_val_adj=1). The StrokeD02-vs-StrokeD14 comparison has significant cell-level differential expression (p_val_adj=1.24e-14) with a modest fold change (avg_log2FC=0.57). GSM-level plots are descriptive and used to inspect consistency and heterogeneity.",
    "Detection fraction (pct.1, pct.2) and continuous expression component (avg_log2FC) do not always move in the same direction. For StrokeD02-vs-StrokeD14, avg_log2FC is positive (higher in StrokeD14) but pct.1=0.341 < pct.2=0.372, meaning the fraction of expressing cells is slightly lower in StrokeD14 while the mean expression among expressing cells is higher. This is consistent with MAST's hurdle model which separates zero-inflation from continuous expression.",
    "GSM7060821 (StrokeD02 rep 3) has only 38 Mg cells in the maxcells2000 plotting subset (58 total in full object). Its Sirpa metrics should be interpreted cautiously due to low cell count.",
    "StrokeD14 is heterogeneous: some pooled experiments show high Sirpa % and expression, others are near Sham baseline. This within-group heterogeneity should be explicitly discussed when presenting results.",
    "All Phase 11e plots are descriptive/supplemental only. No new DE analysis was performed. Original Phase 11b MAST results and Phase 11d Cd47 results are unchanged.",
    "Each point represents one GSM-level pooled experiment (Drop-seq library from 4-5 pooled brain hemispheres), not a single mouse. Individual mouse-level expression cannot be recovered from pooled experiments.",
    "Data basis: max.cells.per.ident=2000, random.seed=1 plotting subset. Matches Phase 11b source paper parameters. Sirpa expression extracted from RNA data layer (processed non-integer expression). Sirpa-positive = processed expression > 0, NOT raw UMI detection.",
    "The main recommended figure is phase11e_sirpa_mg_bubble_scatter, which shows both % positive (y-axis) and mean expression (color) in a single plot. The positive-only violin (Figure 4) excludes Sirpa-negative cells and is supplementary."
  ),
  note_type = c("interpretation", "interpretation", "warning", "interpretation",
                "provenance", "terminology", "provenance", "recommendation"),
  stringsAsFactors = FALSE
)

write.table(interpretation_notes,
            file.path(PATH_OUT_DIR, "phase11e_sirpa_mg_interpretation_notes.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat("  Interpretation notes written: ", nrow(interpretation_notes), " rows\n")

# ---------------------------------------------------------------------------
# 16. FINAL RESOURCE REPORT
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: Resource usage ===\n")
cat("  Brain object disk size: ", format(file.size(PATH_BRAIN_OBJECT), big.mark = ","), " bytes\n")
cat("  Subset cell count: 6000\n")
cat("  Peak/observed: Seurat object loaded + subset + extraction completed\n")
cat("  gc() run after extraction: YES (brain_subset removed after Sirpa extraction)\n")
cat("  No modified object saved to disk: YES (no writeRDS/saveRDS called)\n")
cat("  data/ modified: NO\n")
cat("  objects/ modified: NO\n")
cat("  MAST/FindMarkers rerun: NO\n")
cat("  Seurat object reconstructed: NO\n")

# ---------------------------------------------------------------------------
# 17. EXECUTION SUMMARY
# ---------------------------------------------------------------------------
cat("\n=== Phase 11e: COMPLETE ===\n")
cat("  Outputs written to: results/phase11e_sirpa_mg_visualization/\n")
cat("  Cell manifest: 6000 rows\n")
cat("  Sample summary: 12 rows (4 GSMs x 3 groups)\n")
cat("  Group summary: 3 rows\n")
cat("  DE annotation: 3 Sirpa rows (full pct.1/pct.2/ident columns)\n")
cat("  Figures: 4 types x 2 formats (PNG + PDF) = 8 files\n")
cat("  Main recommended figure: phase11e_sirpa_mg_bubble_scatter\n")
cat("  Positive-only violin: SUPPLEMENTARY (not main)\n")
cat("\n=== DONE ===\n")
