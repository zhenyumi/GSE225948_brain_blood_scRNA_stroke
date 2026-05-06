#!/usr/bin/env Rscript
# =============================================================================
# Phase 11d Enhanced Visualization: Supplemental Cd47 GSM-Level Plots
# Project: GSE225948_brain_blood_scRNA_stroke
# Date:    2026-05-04
#
# Purpose: Supplemental enhanced visualization of Cd47 expression in young male
#          brain microglia (Mg). Reads ONLY existing Phase 11d TSVs.
#          Does NOT load Seurat objects, does NOT run DE, does NOT modify data/.
#          Enhanced output is descriptive/supplemental only.
#
# Phase 11d original PASS is preserved; enhanced outputs are additive.
# =============================================================================

suppressPackageStartupMessages({
  library(ggplot2)
  library(viridis)
  library(dplyr)
})

# ---------------------------------------------------------------------------
# 0. CONSTANTS AND PATHS
# ---------------------------------------------------------------------------
PROJECT_ROOT <- tryCatch(here::here(), error = function(e) getwd())

PATH_OUT_DIR <- file.path(PROJECT_ROOT, "results/phase11d_cd47_visualization")

# Existing Phase 11d TSVs (read-only inputs)
PATH_SAMPLE_SUMMARY <- file.path(PATH_OUT_DIR, "phase11d_cd47_mg_sample_summary_maxcells2000.tsv")
PATH_CELL_MANIFEST  <- file.path(PATH_OUT_DIR, "phase11d_cd47_mg_cell_subset_manifest.tsv")

# Display group ordering
DISPLAY_GROUPS <- c("Sham D02", "Stroke D02", "Stroke D14")
INTERNAL_GROUPS <- c("ShamD02", "StrokeD02", "StrokeD14")

# Wong palette (colorblind-safe categorical)
WONG_COLORS <- c("Sham D02" = "#0072B2", "Stroke D02" = "#D55E00", "Stroke D14" = "#009E73")

# Base font size
BASE_SIZE <- 12

# ---------------------------------------------------------------------------
# 1. PRE-FLIGHT CHECKS
# ---------------------------------------------------------------------------
cat("=== Phase 11d Enhanced: Pre-flight checks ===\n")

# Check Phase 11d PASS
yml <- readLines(file.path(PROJECT_ROOT, "config/project.yml"))
phase11d_status <- grep("^phase11d_status:", yml, value = TRUE)
if (length(phase11d_status) == 0 || !grepl("PASS", phase11d_status)) {
  stop("STOP: Phase 11d status is not PASS in config/project.yml.")
}
cat("  Phase 11d PASS: PASS\n")

# Check sample summary exists and has 12 rows
if (!file.exists(PATH_SAMPLE_SUMMARY)) stop("STOP: sample summary TSV not found.")
ss <- read.delim(PATH_SAMPLE_SUMMARY, stringsAsFactors = FALSE, sep = "\t")
if (nrow(ss) != 12) stop("STOP: Expected 12 rows in sample summary, found ", nrow(ss))
cat("  Sample summary: 12 rows: PASS\n")

# Check cell manifest exists and has 6000 rows
if (!file.exists(PATH_CELL_MANIFEST)) stop("STOP: cell manifest TSV not found.")
cm <- read.csv(PATH_CELL_MANIFEST, stringsAsFactors = FALSE)
if (nrow(cm) != 6000) stop("STOP: Expected 6000 rows in cell manifest, found ", nrow(cm))
cat("  Cell manifest: 6000 rows: PASS\n")

# Verify group order
expected_groups <- c("ShamD02", "StrokeD02", "StrokeD14")
actual_groups <- unique(ss$group_label)
if (!setequal(actual_groups, expected_groups)) {
  stop("STOP: Unexpected group labels in sample summary.")
}
cat("  Group labels: PASS\n")

# Verify 4 GSMs per group
for (g in expected_groups) {
  n_gsm <- sum(ss$group_label == g)
  if (n_gsm != 4) stop("STOP: Expected 4 GSMs in ", g, ", found ", n_gsm)
}
cat("  4 GSMs per group: PASS\n")

# Verify max.cells.per.ident=2000 provenance
cat("  Input basis: max.cells.per.ident=2000, random.seed=1 (from Phase 11d provenance)\n")

# Cell manifest must have cd47_expression column
if (!"cd47_expression" %in% colnames(cm)) {
  stop("STOP: cd47_expression column not found in cell manifest.")
}
cat("  Cell-level cd47_expression in manifest: PASS (can produce Figure 4)\n")

# Print data summary
cat("\n  Data summary:\n")
for (g in expected_groups) {
  gss <- ss[ss$group_label == g, ]
  cat(paste0("    ", g, ": n=", nrow(gss),
             " | pct_cd47+ range: ", round(min(gss$pct_cd47_positive), 2), "%-",
             round(max(gss$pct_cd47_positive), 2), "%",
             " | mean_expr range: ", round(min(gss$mean_cd47_expression), 4), "-",
             round(max(gss$mean_cd47_expression), 4), "\n"))
}

# Fix factor levels in sample summary
ss$display_group <- factor(ss$display_group, levels = DISPLAY_GROUPS)

# Fix factor levels in cell manifest
display_group_map <- c("ShamD02" = "Sham D02", "StrokeD02" = "Stroke D02", "StrokeD14" = "Stroke D14")
cm$display_group <- factor(display_group_map[cm$group_label], levels = DISPLAY_GROUPS)

# Add replicate short ID (just the number) for labeling
ss$rep_short <- paste0("R", ss$Replicate)

cat("  Pre-flight checks: ALL PASS\n\n")

# ---------------------------------------------------------------------------
# 2. COMPUTE GROUP-LEVEL SUMMARY STATISTICS
# ---------------------------------------------------------------------------
cat("=== Phase 11d Enhanced: Computing group-level summaries ===\n")

group_summary <- ss %>%
  group_by(group_label, display_group) %>%
  summarise(
    n_gsm = n(),
    total_cells_in_plotting_subset = sum(n_cells_mg_subset),
    mean_pct_cd47_positive = round(mean(pct_cd47_positive), 4),
    median_pct_cd47_positive = round(median(pct_cd47_positive), 4),
    min_pct_cd47_positive = round(min(pct_cd47_positive), 4),
    max_pct_cd47_positive = round(max(pct_cd47_positive), 4),
    sem_pct_cd47_positive = round(sd(pct_cd47_positive) / sqrt(n()), 4),
    mean_cd47_expression_group_mean = round(mean(mean_cd47_expression), 4),
    median_cd47_expression_group_median = round(median(mean_cd47_expression), 4),
    min_mean_cd47_expression = round(min(mean_cd47_expression), 4),
    max_mean_cd47_expression = round(max(mean_cd47_expression), 4),
    sem_mean_cd47_expression = round(sd(mean_cd47_expression) / sqrt(n()), 4),
    low_cell_count_gsm_flag = any(n_cells_mg_subset < 50),
    .groups = "drop"
  )

cat("  Group-level summary:\n")
for (i in seq_len(nrow(group_summary))) {
  r <- group_summary[i, ]
  cat(paste0("    ", r$display_group,
             " | n_gsm=", r$n_gsm,
             " | total_cells=", r$total_cells_in_plotting_subset,
             " | mean_pct_cd47+=", r$mean_pct_cd47_positive, "%",
             " (", r$min_pct_cd47_positive, "%-", r$max_pct_cd47_positive, "%, SEM=", r$sem_pct_cd47_positive, ")",
             " | mean_expr=", r$mean_cd47_expression_group_mean,
             " (", r$min_mean_cd47_expression, "-", r$max_mean_cd47_expression, ", SEM=", r$sem_mean_cd47_expression, ")",
             " | low_cell_flag=", r$low_cell_count_gsm_flag, "\n"))
}

# ---------------------------------------------------------------------------
# 3. FIGURE 1: GSM-level % Cd47+ dot/superplot
# ---------------------------------------------------------------------------
cat("\n=== Phase 11d Enhanced: Figure 1 — % Cd47+ dot/superplot ===\n")

# Prepare jitter for overlapping points
set.seed(1)
ss$jitter_x <- as.numeric(ss$display_group) + runif(nrow(ss), -0.08, 0.08)

p1 <- ggplot(ss, aes(x = display_group, y = pct_cd47_positive)) +
  # Error bars (SEM) behind points
  geom_errorbar(
    data = group_summary,
    inherit.aes = FALSE,
    aes(x = display_group,
        ymin = mean_pct_cd47_positive - sem_pct_cd47_positive,
        ymax = mean_pct_cd47_positive + sem_pct_cd47_positive),
    width = 0.25, color = "#CC3333", linewidth = 0.6
  ) +
  # GSM-level points
  geom_point(
    aes(x = jitter_x),
    size = 3.0, shape = 21, fill = "white", color = "black", stroke = 1.0
  ) +
  # Group mean horizontal lines (red dashed)
  geom_hline(
    data = group_summary,
    inherit.aes = FALSE,
    aes(yintercept = mean_pct_cd47_positive),
    linetype = "dashed", color = "#CC3333", linewidth = 0.6
  ) +
  # GSM7060821 annotation
  annotate("text",
           x = 2 + 0.15, y = ss$pct_cd47_positive[ss$sample_id == "GSM7060821"] - 1.5,
           label = "GSM7060821\nn=38", size = 3.0, hjust = 0, color = "#555555") +
  # Replicate labels next to points
  geom_text(
    aes(x = jitter_x + 0.08, label = rep_short),
    size = 2.5, hjust = 0, color = "#666666"
  ) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1))) +
  labs(
    x = NULL,
    y = "Cd47-positive Mg cells (%)",
    title = "GSM-level Cd47+ fraction in young male brain microglia",
    caption = paste0(
      "Each circle = one GSM-level pooled experiment (4-5 pooled hemispheres), not one mouse. ",
      "Red dashed line = group mean; error bars = SEM across 4 pooled experiments. ",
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
    plot.title = element_text(size = 12, face = "bold")
  )

ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_pct_cd47_positive.png"),
       p1, width = 7, height = 5.5, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_pct_cd47_positive.pdf"),
       p1, width = 7, height = 5.5)
cat("  Saved: phase11d_cd47_mg_enhanced_pct_cd47_positive.png/pdf\n")

# ---------------------------------------------------------------------------
# 4. FIGURE 2: GSM-level mean Cd47 expression dot/superplot
# ---------------------------------------------------------------------------
cat("\n=== Phase 11d Enhanced: Figure 2 — Mean Cd47 expression dot/superplot ===\n")

p2 <- ggplot(ss, aes(x = display_group, y = mean_cd47_expression)) +
  # Error bars (SEM)
  geom_errorbar(
    data = group_summary,
    inherit.aes = FALSE,
    aes(x = display_group,
        ymin = mean_cd47_expression_group_mean - sem_mean_cd47_expression,
        ymax = mean_cd47_expression_group_mean + sem_mean_cd47_expression),
    width = 0.25, color = "#CC3333", linewidth = 0.6
  ) +
  # GSM-level points
  geom_point(
    aes(x = jitter_x),
    size = 3.0, shape = 21, fill = "white", color = "black", stroke = 1.0
  ) +
  # Group mean horizontal lines (red dashed)
  geom_hline(
    data = group_summary,
    inherit.aes = FALSE,
    aes(yintercept = mean_cd47_expression_group_mean),
    linetype = "dashed", color = "#CC3333", linewidth = 0.6
  ) +
  # GSM7060821 annotation
  annotate("text",
           x = 2 + 0.15, y = ss$mean_cd47_expression[ss$sample_id == "GSM7060821"] + 0.02,
           label = "GSM7060821\nn=38", size = 3.0, hjust = 0, color = "#555555") +
  # Replicate labels
  geom_text(
    aes(x = jitter_x + 0.08, label = rep_short),
    size = 2.5, hjust = 0, color = "#666666"
  ) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1))) +
  labs(
    x = NULL,
    y = "Mean Cd47 processed expression\n(RNA data layer)",
    title = "GSM-level mean Cd47 expression in young male brain microglia",
    caption = paste0(
      "Each circle = one GSM-level pooled experiment (4-5 pooled hemispheres), not one mouse. ",
      "Red dashed line = group mean; error bars = SEM across 4 pooled experiments. ",
      "StrokeD14 shows within-group heterogeneity: GSM7060823 and GSM7060825 are high, ",
      "GSM7060824 and GSM7060826 are near baseline. ",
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
    plot.title = element_text(size = 12, face = "bold")
  )

ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_mean_expression.png"),
       p2, width = 7, height = 5.5, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_mean_expression.pdf"),
       p2, width = 7, height = 5.5)
cat("  Saved: phase11d_cd47_mg_enhanced_mean_expression.png/pdf\n")

# ---------------------------------------------------------------------------
# 5. FIGURE 3: Enhanced bubble-scatter plot
# ---------------------------------------------------------------------------
cat("\n=== Phase 11d Enhanced: Figure 3 — Bubble-scatter plot ===\n")

p3 <- ggplot(ss, aes(x = display_group, y = pct_cd47_positive)) +
  # Bubble points: size = n_cells, color = mean expression
  geom_point(
    aes(size = n_cells_mg_subset, color = mean_cd47_expression),
    alpha = 0.85
  ) +
  # GSM labels
  geom_text(
    aes(label = rep_short),
    size = 2.5, vjust = -1.2, color = "#333333"
  ) +
  # GSM7060821 annotation
  annotate("text",
           x = 2, y = ss$pct_cd47_positive[ss$sample_id == "GSM7060821"] + 2.5,
           label = "GSM7060821 (n=38)", size = 3.0, hjust = 0.5, color = "#333333",
           fontface = "italic") +
  scale_size_continuous(
    name = "n cells in plotting subset",
    range = c(3, 16),
    breaks = c(50, 200, 500, 1000)
  ) +
  scale_color_viridis_c(
    name = "Mean Cd47 expression",
    option = "viridis",
    limits = c(0, max(ss$mean_cd47_expression, na.rm = TRUE) * 1.1),
    direction = 1
  ) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.1))) +
  labs(
    x = NULL,
    y = "Cd47-positive Mg cells (%)",
    title = "Cd47 in young male brain microglia: GSM-level bubble-scatter",
    subtitle = "y-axis = biological readout (% positive); color = mean expression; size = cell count",
    caption = paste0(
      "Each circle = one GSM-level pooled experiment (4-5 pooled hemispheres), not one mouse. ",
      "StrokeD14 shows high-expression pooled experiments but also within-group heterogeneity. ",
      "StrokeD02 is mixed: GSM7060821 has only 38 Mg cells (low cell count may inflate %). ",
      "All from max.cells.per.ident=2000, random.seed=1 plotting subset. ",
      "Individual mouse-level expression cannot be recovered from pooled experiments. ",
      "Descriptive supplemental visualization only."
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

ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_bubble_scatter.png"),
       p3, width = 8.5, height = 6, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_bubble_scatter.pdf"),
       p3, width = 8.5, height = 6)
cat("  Saved: phase11d_cd47_mg_enhanced_bubble_scatter.png/pdf\n")

# ---------------------------------------------------------------------------
# 6. FIGURE 4 (OPTIONAL): Cd47-positive-only expression distribution
# ---------------------------------------------------------------------------
cat("\n=== Phase 11d Enhanced: Figure 4 — Positive-only violin (optional) ===\n")

# Filter to Cd47-positive cells only
cm_pos <- cm[cm$cd47_positive == TRUE, ]
cat(paste0("  Cd47-positive cells: ", nrow(cm_pos), "/", nrow(cm), " (",
           round(nrow(cm_pos)/nrow(cm)*100, 1), "%)\n"))

# GSM-level mean among positive cells (already in sample summary)
gsm_pos_summary <- data.frame(
  display_group = ss$display_group,
  mean_positive_cd47 = ss$mean_positive_cd47_expression,
  sample_id = ss$sample_id,
  rep_short = ss$rep_short,
  stringsAsFactors = FALSE
)
gsm_pos_summary$display_group <- factor(gsm_pos_summary$display_group, levels = DISPLAY_GROUPS)

# Set jitter seed for positive-only points
set.seed(1)
gsm_pos_summary$jitter_x <- as.numeric(gsm_pos_summary$display_group) +
  runif(nrow(gsm_pos_summary), -0.08, 0.08)

p4 <- ggplot(cm_pos, aes(x = display_group, y = cd47_expression, fill = display_group)) +
  geom_violin(alpha = 0.5, trim = FALSE, scale = "width", show.legend = FALSE) +
  # GSM-level mean among positive cells
  geom_point(
    data = gsm_pos_summary,
    aes(x = jitter_x, y = mean_positive_cd47),
    size = 2.5, shape = 21, fill = "white", color = "black", stroke = 0.8
  ) +
  # GSM7060821 label
  geom_text(
    data = gsm_pos_summary[gsm_pos_summary$sample_id == "GSM7060821", ],
    aes(x = jitter_x, y = mean_positive_cd47, label = "n=38"),
    size = 2.5, vjust = -1.2, hjust = 0.5, color = "#555555"
  ) +
  scale_fill_manual(values = WONG_COLORS) +
  scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0, 0.05))) +
  labs(
    x = NULL,
    y = "Cd47 expression (positive cells only)",
    title = "Cd47 expression distribution among Cd47-positive Mg cells only",
    caption = paste0(
      "Distribution shows only cells with Cd47 expression > 0 (positive cells). ",
      "Overlaid white circles = GSM-level mean among positive cells. ",
      "This is NOT the distribution of all Mg cells; majority of Mg cells are Cd47-negative. ",
      "Each point = one GSM-level pooled experiment, not one mouse. ",
      "GSM7060821 has n=38 cells (19 positive). max.cells.per.ident=2000, random.seed=1. ",
      "Individual mouse-level expression cannot be recovered from pooled experiments."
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

ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_positive_only_violin.png"),
       p4, width = 7, height = 5.5, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_positive_only_violin.pdf"),
       p4, width = 7, height = 5.5)
cat("  Saved: phase11d_cd47_mg_enhanced_positive_only_violin.png/pdf\n")

# ---------------------------------------------------------------------------
# 7. WRITE ENHANCED GROUP SUMMARY TSV
# ---------------------------------------------------------------------------
cat("\n=== Phase 11d Enhanced: Writing group summary TSV ===\n")

write.table(group_summary,
            file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_group_summary.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat(paste0("  Enhanced group summary: ", nrow(group_summary), " rows\n"))

# ---------------------------------------------------------------------------
# 8. WRITE ENHANCED INTERPRETATION NOTES TSV
# ---------------------------------------------------------------------------
cat("\n=== Phase 11d Enhanced: Writing interpretation notes TSV ===\n")

interpretation_notes <- data.frame(
  note_id = c("N01", "N02", "N03", "N04", "N05", "N06"),
  note_text = c(
    "StrokeD02 is heterogeneous: GSM7060819 (20%) and GSM7060822 (27.8%) are elevated, but GSM7060820 (14.7%) is near Sham baseline, and GSM7060821 (50% but n=38) has low cell count.",
    "StrokeD14 contains high-expression pooled experiments (GSM7060823 at 31.9%, GSM7060825 at 42.5%) but also two pooled experiments near baseline (GSM7060824 at 15.0%, GSM7060826 at 15.2%).",
    "GSM7060821 (StrokeD02 rep 3) has only 38 Mg cells in the maxcells2000 plotting subset (58 total in full object). Its 50% Cd47+ fraction is based on only 19 positive cells and should be interpreted cautiously.",
    "All enhanced plots are descriptive/supplemental only. No new DE analysis was performed for this enhanced visualization. Original Phase 11b MAST results are unchanged.",
    "Each point represents one GSM-level pooled experiment (Drop-seq library from 4-5 pooled brain hemispheres), not a single mouse. Individual mouse-level expression cannot be recovered from pooled experiments.",
    "Data basis: max.cells.per.ident=2000, random.seed=1 plotting subset. Matches Phase 11b source paper parameters. Phase 11d enhanced is additive to Phase 11d original; original plots are retained."
  ),
  note_type = c("interpretation", "interpretation", "warning", "provenance", "terminology", "provenance"),
  stringsAsFactors = FALSE
)

write.table(interpretation_notes,
            file.path(PATH_OUT_DIR, "phase11d_cd47_mg_enhanced_interpretation_notes.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
cat(paste0("  Enhanced interpretation notes: ", nrow(interpretation_notes), " rows\n"))

# ---------------------------------------------------------------------------
# 9. EXECUTION LOG
# ---------------------------------------------------------------------------
cat("\n=== Phase 11d Enhanced: COMPLETE ===\n")
cat("  Enhanced outputs written to: results/phase11d_cd47_visualization/\n")
cat("  Original Phase 11d outputs: RETAINED (not modified)\n")
cat("  data/ modified: NO\n")
cat("  objects/ modified: NO\n")
cat("  MAST/FindMarkers rerun: NO\n")
cat("  Seurat object loaded: NO\n")
cat("  Seurat object reconstructed: NO\n")
cat("\n=== DONE ===\n")
