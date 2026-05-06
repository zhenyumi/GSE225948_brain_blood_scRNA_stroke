#!/usr/bin/env Rscript
# =============================================================================
# Phase 11d: Supplemental Cd47 GSM-Level Visualization
# Project: GSE225948_brain_blood_scRNA_stroke
# Date:    2026-05-04
#
# Purpose: Supplemental visualization of Cd47 expression in young male brain
#          microglia (Mg). NOT a new DE analysis. NOT confirmatory inference.
#          Uses post-remediation Phase 11b parameters:
#            max.cells.per.ident = 2000, random.seed = 1
#
# Outputs:
#   - Bubble plot (PNG + PDF)
#   - Violin plot (PNG + PDF)
#   - Sample summary TSV (12 rows)
#   - Cell subset manifest TSV
#   - DE annotation TSV (3 rows)
#   - Result README.md
# =============================================================================

suppressPackageStartupMessages({
  library(Seurat)
  library(Matrix)
  library(ggplot2)
  library(viridis)
})

# ---------------------------------------------------------------------------
# 0. CONSTANTS AND PATHS
# ---------------------------------------------------------------------------
PROJECT_ROOT <- tryCatch(here::here(), error = function(e) getwd())

PATH_BRAIN_OBJ    <- file.path(PROJECT_ROOT, "objects/phase05b/brain_merged_seurat.rds")
PATH_MANIFEST     <- file.path(PROJECT_ROOT, "docs/phase11b_method_manifest.tsv")
PATH_DE_MG_1      <- file.path(PROJECT_ROOT, "results/phase11b/de_tables/phase11b_de_brain_brain_ShamD02_vs_StrokeD02_parent_Mg.csv")
PATH_DE_MG_2      <- file.path(PROJECT_ROOT, "results/phase11b/de_tables/phase11b_de_brain_brain_ShamD02_vs_StrokeD14_parent_Mg.csv")
PATH_DE_MG_3      <- file.path(PROJECT_ROOT, "results/phase11b/de_tables/phase11b_de_brain_brain_StrokeD02_vs_StrokeD14_parent_Mg.csv")

PATH_OUT_DIR      <- file.path(PROJECT_ROOT, "results/phase11d_cd47_visualization")
PATH_LOGS         <- file.path(PROJECT_ROOT, "logs")
PATH_DOCS         <- file.path(PROJECT_ROOT, "docs")

# Display group ordering
DISPLAY_GROUPS <- c("Sham D02", "Stroke D02", "Stroke D14")
INTERNAL_GROUPS <- c("ShamD02", "StrokeD02", "StrokeD14")

# Group label mapping
build_group_label <- function(condition, time_point) {
  out <- character(length(condition))
  out[condition == "Sham"   & time_point == "Day 2"]  <- "ShamD02"
  out[condition == "Stroke" & time_point == "Day 2"]  <- "StrokeD02"
  out[condition == "Stroke" & time_point == "Day 14"] <- "StrokeD14"
  return(out)
}

# Cd47-positive threshold
CD47_POSITIVE_THRESHOLD <- 0

# Execution log lines
log_lines <- character()
log_msg <- function(msg) {
  log_lines <<- c(log_lines, msg)
  cat(msg, "\n")
}

# ---------------------------------------------------------------------------
# 1. PRE-FLIGHT CHECKS
# ---------------------------------------------------------------------------
log_msg("=== Phase 11d: Pre-flight checks ===")

# Check manifest
if (!file.exists(PATH_MANIFEST)) stop("STOP: phase11b_method_manifest.tsv not found.")
manifest <- read.delim(PATH_MANIFEST, stringsAsFactors = FALSE, sep = "\t")
manifest_vals <- setNames(manifest$value, manifest$parameter)

if (as.integer(manifest_vals["max.cells.per.ident"]) != 2000) {
  stop("STOP: max.cells.per.ident != 2000 in manifest.")
}
log_msg("  max.cells.per.ident = 2000: PASS")

if (as.integer(manifest_vals["random.seed"]) != 1) {
  stop("STOP: random.seed != 1 in manifest.")
}
log_msg("  random.seed = 1: PASS")

# Check brain object
if (!file.exists(PATH_BRAIN_OBJ)) stop("STOP: brain_merged_seurat.rds not found.")
log_msg(paste0("  brain_merged_seurat.rds: ", round(file.size(PATH_BRAIN_OBJ) / 1e6, 1), " MB"))

# Check DE CSVs
for (p in c(PATH_DE_MG_1, PATH_DE_MG_2, PATH_DE_MG_3)) {
  if (!file.exists(p)) stop("STOP: Missing DE CSV: ", p)
}
log_msg("  3 Mg DE CSVs (active Phase 11b): PASS")

# Check no archive usage
archive_path <- file.path(PROJECT_ROOT, "results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037")
log_msg(paste0("  Archive path exists (will NOT use): ", file.exists(archive_path)))

# Package versions
log_msg(paste0("  Seurat: ", as.character(packageVersion("Seurat"))))
log_msg(paste0("  ggplot2: ", as.character(packageVersion("ggplot2"))))
log_msg(paste0("  viridis: ", as.character(packageVersion("viridis"))))
log_msg(paste0("  Matrix: ", as.character(packageVersion("Matrix"))))

# Archive existing Phase 11d outputs if they exist
if (dir.exists(PATH_OUT_DIR)) {
  ts <- format(Sys.time(), "%Y%m%d_%H%M%S")
  archive_dest <- file.path(PROJECT_ROOT, paste0("results/archive/phase11d_cd47_visualization_pre_rerun_", ts))
  dir.create(dirname(archive_dest), showWarnings = FALSE, recursive = TRUE)
  file.rename(PATH_OUT_DIR, archive_dest)
  log_msg(paste0("  Archived existing Phase 11d outputs to: ", archive_dest))
}

# Create output directories
dir.create(PATH_OUT_DIR, showWarnings = FALSE, recursive = TRUE)
log_msg("  Output directory created: results/phase11d_cd47_visualization/")

# ---------------------------------------------------------------------------
# 2. LOAD BRAIN OBJECT
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Loading brain_merged_seurat.rds ===")
t_load <- system.time({
  obj <- readRDS(PATH_BRAIN_OBJ)
})
log_msg(paste0("  Loaded: ", ncol(obj), " cells, ", nrow(obj), " genes"))
log_msg(paste0("  Load time: ", round(t_load["elapsed"], 1), "s"))

# Set active assay
DefaultAssay(obj) <- "RNA"

# ---------------------------------------------------------------------------
# 3. SUBSET TO YOUNG MALE MG
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Subsetting to young male Mg ===")

required_cols <- c("age_group", "sex_sample", "parent", "condition", "time_point", "sample_id", "Replicate")
missing_cols <- setdiff(required_cols, colnames(obj@meta.data))
if (length(missing_cols) > 0) {
  stop("STOP: Missing metadata columns: ", paste(missing_cols, collapse = ", "))
}

# Build group label
obj$group_label <- build_group_label(obj$condition, obj$time_point)

# Filter cells
cells_ym <- WhichCells(obj, expression = age_group == "young" & sex_sample == "male")
log_msg(paste0("  Young male cells: ", length(cells_ym)))

cells_mg <- WhichCells(obj, expression = parent == "Mg")
log_msg(paste0("  Mg cells: ", length(cells_mg)))

cells_target <- intersect(intersect(cells_ym, cells_mg),
                          WhichCells(obj, expression = group_label %in% INTERNAL_GROUPS))
log_msg(paste0("  Young male Mg target cells: ", length(cells_target)))

# Subset
obj_mg <- subset(obj, cells = cells_target)

# Verify subset
cat("  Verifying subset metadata...\n")
stopifnot(all(obj_mg$age_group == "young"))
stopifnot(all(obj_mg$sex_sample == "male"))
stopifnot(all(obj_mg$parent == "Mg"))
stopifnot(all(obj_mg$group_label %in% INTERNAL_GROUPS))
log_msg("  Subset verification: PASS (all young, male, Mg, valid groups)")

# Group counts
group_counts <- table(obj_mg$group_label)
log_msg("  Cells per group:")
for (g in INTERNAL_GROUPS) {
  log_msg(paste0("    ", g, ": ", group_counts[g]))
}

# GSM counts per group
gsm_per_group <- lapply(INTERNAL_GROUPS, function(g) {
  sort(unique(obj_mg$sample_id[obj_mg$group_label == g]))
})
names(gsm_per_group) <- INTERNAL_GROUPS
log_msg("  GSMs per group:")
for (g in INTERNAL_GROUPS) {
  log_msg(paste0("    ", g, ": ", length(gsm_per_group[[g]]), " GSMs: ",
                  paste(gsm_per_group[[g]], collapse = ", ")))
}

# HARD ASSERT: 4 GSMs per group, 12 total
all_gsms <- unique(obj_mg$sample_id)
if (length(all_gsms) != 12) {
  stop("STOP: Expected 12 unique GSMs, found ", length(all_gsms))
}
for (g in INTERNAL_GROUPS) {
  if (length(gsm_per_group[[g]]) != 4) {
    stop("STOP: Expected 4 GSMs in ", g, ", found ", length(gsm_per_group[[g]]))
  }
}
log_msg("  GSM count verification: PASS (4 per group, 12 total)")

# ---------------------------------------------------------------------------
# 4. JOINLAYERS AND LAYER VERIFICATION
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: JoinLayers on Mg subset ===")
log_msg(paste0("  Layers BEFORE JoinLayers: ", length(Layers(obj_mg[["RNA"]]))))

t_jl <- system.time({
  obj_mg[["RNA"]] <- JoinLayers(obj_mg[["RNA"]])
})
log_msg(paste0("  Layers AFTER JoinLayers: ", length(Layers(obj_mg[["RNA"]]))))
log_msg(paste0("    ", paste(Layers(obj_mg[["RNA"]]), collapse = ", ")))
log_msg(paste0("  JoinLayers time: ", round(t_jl["elapsed"], 1), "s"))

# Sparse-safe counts check (no dense conversion)
counts_mat <- GetAssayData(obj_mg[["RNA"]], layer = "counts")
nnzero_counts <- nnzero(counts_mat)
log_msg(paste0("  RNA@counts nnzero: ", nnzero_counts, " (must be 0)"))
if (nnzero_counts != 0) {
  stop("STOP: RNA@counts has non-zero values — counts layer semantics violated.")
}
rm(counts_mat)
gc()

# Verify Cd47
data_genes <- rownames(GetAssayData(obj_mg[["RNA"]], layer = "data"))
if (!"Cd47" %in% data_genes) {
  stop("STOP: Cd47 not found in RNA data layer rownames.")
}
log_msg("  Cd47 in RNA data layer: PASS")

# ---------------------------------------------------------------------------
# 5. MAXCELLS2000 SUBSETTING
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: max.cells.per.ident=2000 plotting subset ===")
set.seed(1)

# For each group, sample up to 2000 cells
cells_keep <- character()
for (g in INTERNAL_GROUPS) {
  g_cells <- WhichCells(obj_mg, expression = group_label == g)
  if (length(g_cells) > 2000) {
    g_cells <- sample(g_cells, 2000)
  }
  cells_keep <- c(cells_keep, g_cells)
  log_msg(paste0("  ", g, ": ", length(g_cells), " cells selected (of ",
                  sum(obj_mg$group_label == g), " total)"))
}
log_msg(paste0("  Total plotting subset: ", length(cells_keep), " cells"))

# Subset to plotting cells
obj_plot <- subset(obj_mg, cells = cells_keep)

# Record cell subset manifest
log_msg("\n=== Phase 11d: Building cell subset manifest ===")

# Extract Cd47 expression for all plotting cells
data_mat_plot <- GetAssayData(obj_plot[["RNA"]], layer = "data")
cd47_expr <- data_mat_plot["Cd47", ]

cell_manifest <- data.frame(
  cell_barcode = colnames(obj_plot),
  sample_id = obj_plot$sample_id,
  Replicate = obj_plot$Replicate,
  group_label = obj_plot$group_label,
  cd47_expression = as.numeric(cd47_expr),
  stringsAsFactors = FALSE
)
cell_manifest$cd47_positive <- cell_manifest$cd47_expression > CD47_POSITIVE_THRESHOLD

log_msg(paste0("  Cell manifest rows: ", nrow(cell_manifest)))
log_msg(paste0("  Cd47-positive cells (expr > 0): ",
                sum(cell_manifest$cd47_positive), "/", nrow(cell_manifest)))

# Display group mapping
display_group_map <- c("ShamD02" = "Sham D02", "StrokeD02" = "Stroke D02", "StrokeD14" = "Stroke D14")
cell_manifest$display_group <- display_group_map[cell_manifest$group_label]

# ---------------------------------------------------------------------------
# 6. GSM-LEVEL SUMMARY
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Computing GSM-level summaries ===")

sample_summary <- do.call(rbind, lapply(INTERNAL_GROUPS, function(g) {
  gsm_ids <- gsm_per_group[[g]]
  do.call(rbind, lapply(gsm_ids, function(s) {
    mask <- cell_manifest$sample_id == s
    sub <- cell_manifest[mask, ]
    n_cells <- nrow(sub)
    n_cd47_pos <- sum(sub$cd47_positive)
    pct_cd47_pos <- n_cd47_pos / n_cells * 100
    mean_cd47 <- mean(sub$cd47_expression)
    median_cd47 <- median(sub$cd47_expression)
    # Mean among positive cells only
    pos_cells <- sub$cd47_expression[sub$cd47_expression > 0]
    mean_positive_cd47 <- if (length(pos_cells) > 0) mean(pos_cells) else 0

    data.frame(
      sample_id = s,
      Replicate = sub$Replicate[1],
      group_label = g,
      display_group = display_group_map[g],
      n_cells_mg_subset = n_cells,
      n_cd47_positive = n_cd47_pos,
      pct_cd47_positive = round(pct_cd47_pos, 2),
      mean_cd47_expression = round(mean_cd47, 4),
      median_cd47_expression = round(median_cd47, 4),
      mean_positive_cd47_expression = round(mean_positive_cd47, 4),
      stringsAsFactors = FALSE
    )
  }))
}))

# Add replicate label for display
sample_summary$replicate_label <- paste0(sample_summary$Replicate, " ", sample_summary$sample_id)

# Display group as factor for ordered plotting
sample_summary$display_group <- factor(sample_summary$display_group, levels = DISPLAY_GROUPS)

log_msg("  GSM-level summary (12 rows):")
for (i in seq_len(nrow(sample_summary))) {
  r <- sample_summary[i, ]
  log_msg(paste0("    ", r$display_group, " | ", r$replicate_label,
                  " | n=", r$n_cells_mg_subset,
                  " | Cd47+=", r$n_cd47_positive, " (", r$pct_cd47_positive, "%)",
                  " | mean=", r$mean_cd47_expression))
}

# ---------------------------------------------------------------------------
# 7. DE ANNOTATION
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Reading Cd47 DE annotations from Phase 11b ===")

de_files <- list(
  list(path = PATH_DE_MG_1, comparison = "ShamD02_vs_StrokeD02"),
  list(path = PATH_DE_MG_2, comparison = "ShamD02_vs_StrokeD14"),
  list(path = PATH_DE_MG_3, comparison = "StrokeD02_vs_StrokeD14")
)

de_annotations <- do.call(rbind, lapply(de_files, function(finfo) {
  de <- read.csv(finfo$path, stringsAsFactors = FALSE)
  cd47_row <- de[de$gene == "Cd47", ]
  if (nrow(cd47_row) == 0) {
    log_msg(paste0("  WARNING: Cd47 not found in ", basename(finfo$path)))
    return(data.frame(
      comparison = finfo$comparison,
      gene = "Cd47",
      avg_log2FC = NA,
      p_val = NA,
      p_val_adj = NA,
      pct.1 = NA,
      pct.2 = NA,
      stringsAsFactors = FALSE
    ))
  }
  log_msg(paste0("  ", finfo$comparison, ": log2FC=", round(cd47_row$avg_log2FC, 3),
                  " p=", format(cd47_row$p_val, scientific = TRUE),
                  " padj=", format(cd47_row$p_val_adj, scientific = TRUE),
                  " pct.1=", cd47_row$pct.1, " pct.2=", cd47_row$pct.2))
  data.frame(
    comparison = finfo$comparison,
    gene = "Cd47",
    avg_log2FC = round(cd47_row$avg_log2FC, 4),
    p_val = cd47_row$p_val,
    p_val_adj = cd47_row$p_val_adj,
    pct.1 = cd47_row$pct.1,
    pct.2 = cd47_row$pct.2,
    stringsAsFactors = FALSE
  )
}))

# ---------------------------------------------------------------------------
# 8. BUBBLE PLOT
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Generating bubble plot ===")

p_bubble <- ggplot(sample_summary, aes(x = display_group, y = replicate_label)) +
  geom_point(aes(size = pct_cd47_positive, color = mean_cd47_expression)) +
  scale_size_continuous(
    name = "% Cd47+ Mg cells",
    range = c(3, 15),
    limits = c(0, 100)
  ) +
  scale_color_viridis_c(
    name = "Mean Cd47 expression",
    option = "viridis",
    limits = c(0, max(sample_summary$mean_cd47_expression, na.rm = TRUE) * 1.1)
  ) +
  scale_y_discrete(limits = rev(levels(factor(sample_summary$replicate_label)))) +
  labs(
    x = NULL,
    y = "GSM-level pooled experiment",
    title = "Cd47 expression in young male brain microglia (Mg)",
    caption = paste0(
      "Each circle is one GSM-level pooled experiment, not one mouse. ",
      "Supplemental visualization only; not a new DE analysis. ",
      "Cell-level plotting subset uses max.cells.per.ident=2000 and random.seed=1."
    )
  ) +
  theme_bw(base_size = 12) +
  theme(
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", linewidth = 0.5),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color = "black"),
    plot.caption = element_text(size = 8, hjust = 0),
    legend.position = "right"
  )

ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_grouped_bubble.png"),
       p_bubble, width = 8, height = 7, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_grouped_bubble.pdf"),
       p_bubble, width = 8, height = 7)
log_msg("  Bubble plot saved: PNG + PDF")

# ---------------------------------------------------------------------------
# 9. VIOLIN PLOT
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Generating violin plot ===")

# Build cell-level data frame for violin
violin_df <- data.frame(
  display_group = factor(cell_manifest$display_group, levels = DISPLAY_GROUPS),
  cd47_expression = cell_manifest$cd47_expression,
  sample_id = cell_manifest$sample_id,
  stringsAsFactors = FALSE
)

# GSM-level summary for overlay
gsm_points <- data.frame(
  display_group = factor(sample_summary$display_group, levels = DISPLAY_GROUPS),
  mean_cd47 = sample_summary$mean_cd47_expression,
  sample_id = sample_summary$sample_id,
  replicate_label = sample_summary$replicate_label,
  stringsAsFactors = FALSE
)

# Wong palette (colorblind-safe)
group_colors <- c("Sham D02" = "#0072B2", "Stroke D02" = "#D55E00", "Stroke D14" = "#009E73")

p_violin <- ggplot(violin_df, aes(x = display_group, y = cd47_expression, fill = display_group)) +
  geom_violin(alpha = 0.6, trim = FALSE, scale = "width") +
  geom_point(
    data = gsm_points,
    aes(x = display_group, y = mean_cd47),
    size = 2.5, shape = 21, fill = "white", color = "black", stroke = 0.8,
    position = position_jitter(width = 0.1, seed = 1)
  ) +
  scale_fill_manual(values = group_colors) +
  labs(
    x = NULL,
    y = "Cd47 processed expression (RNA data layer)",
    title = "Cd47 expression in young male brain microglia (Mg)",
    caption = paste0(
      "Violin distributions are cell-level and exploratory; overlaid points are GSM-level pooled experiments. ",
      "This is not confirmatory sample-level inference. ",
      "max.cells.per.ident=2000, random.seed=1."
    )
  ) +
  theme_bw(base_size = 12) +
  theme(
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    panel.border = element_rect(color = "black", linewidth = 0.5),
    axis.text = element_text(color = "black"),
    axis.ticks = element_line(color = "black"),
    plot.caption = element_text(size = 8, hjust = 0),
    legend.position = "none"
  )

ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_grouped_violin.png"),
       p_violin, width = 7, height = 6, dpi = 300)
ggsave(file.path(PATH_OUT_DIR, "phase11d_cd47_mg_grouped_violin.pdf"),
       p_violin, width = 7, height = 6)
log_msg("  Violin plot saved: PNG + PDF")

# ---------------------------------------------------------------------------
# 10. WRITE OUTPUT FILES
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Writing output files ===")

# Cell subset manifest
write.csv(cell_manifest,
          file.path(PATH_OUT_DIR, "phase11d_cd47_mg_cell_subset_manifest.tsv"),
          row.names = FALSE)
log_msg(paste0("  Cell subset manifest: ", nrow(cell_manifest), " rows"))

# Sample summary
write.table(sample_summary,
            file.path(PATH_OUT_DIR, "phase11d_cd47_mg_sample_summary_maxcells2000.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
log_msg(paste0("  Sample summary: ", nrow(sample_summary), " rows"))

# DE annotation
write.table(de_annotations,
            file.path(PATH_OUT_DIR, "phase11d_cd47_mg_cd47_de_annotation.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
log_msg(paste0("  DE annotation: ", nrow(de_annotations), " rows"))

# ---------------------------------------------------------------------------
# 11. RESULT README
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: Writing result README ===")

readme_text <- sprintf('# Phase 11d: Supplemental Cd47 GSM-Level Visualization

**Phase**: 11d — Supplemental Cd47 GSM-Level Visualization
**Date**: %s
**Status**: PASS

---

## Purpose

This directory contains supplemental visualizations for Cd47 expression in young male brain microglia (Mg).
Phase 11d is a **supplemental visualization only**, not a new DE analysis, not a replacement for Phase 11b MAST results,
and not confirmatory sample-level inference.

## Conventions

- **Sample unit**: Each point represents one **GSM-level pooled experiment** (independent Drop-seq library / GEO Sample),
  not an individual mouse. Young brain n = 4 means four independent pooled GSM-level experiments per condition;
  each brain GSM was generated from 4-5 pooled hemispheres.
- **Cd47-positive**: Defined as processed Cd47 expression > 0 in the RNA data layer.
  This is log-normalized processed expression, NOT raw UMI detection.
- **Plotting subset**: max.cells.per.ident = 2000, random.seed = 1 (matches Phase 11b remediation parameters).
- **DE annotations**: From post-remediation Phase 11b MAST cell-level DE with max.cells.per.ident=2000.

## Files

| File | Description |
|------|-------------|
| `phase11d_cd47_mg_grouped_bubble.png/pdf` | Bubble plot: circle size = %% Cd47+ Mg cells, color = mean Cd47 expression |
| `phase11d_cd47_mg_grouped_violin.png/pdf` | Violin plot: cell-level distribution with GSM-level summary points |
| `phase11d_cd47_mg_sample_summary_maxcells2000.tsv` | GSM-level summary metrics (12 rows) |
| `phase11d_cd47_mg_cell_subset_manifest.tsv` | Cell-level manifest of plotting subset |
| `phase11d_cd47_mg_cd47_de_annotation.tsv` | Cd47 DE annotations from active Phase 11b Mg tables |

## Phase 11b Cd47 DE Annotations

| Comparison | avg_log2FC | p_val | p_val_adj | pct.1 | pct.2 |
|-----------|-----------|-------|-----------|-------|-------|
| ShamD02 vs StrokeD02 | %.4f | %s | %s | %.3f | %.3f |
| ShamD02 vs StrokeD14 | %.4f | %s | %s | %.3f | %.3f |
| StrokeD02 vs StrokeD14 | %.4f | %s | %s | %.3f | %.3f |

## Limitations

- Phase 11d inherits all Phase 11b limitations: processed non-integer matrix, cell-level MAST exploratory DE,
  pseudoreplication caveat, max.cells.per.ident = 2000, random.seed = 1.
- This is descriptive/exploratory visualization, not confirmatory sample-level inference.
- Do not infer mechanisms, causality, biomarker validity, pathway activation, or composition change from these plots.
- Individual mouse-level expression values are not recoverable from the current processed matrices.

## Provenance

- Source object: `objects/phase05b/brain_merged_seurat.rds` (read-only)
- DE annotations: active `results/phase11b/de_tables/` (post-remediation)
- Archive: NOT used — `results/archive/phase11b_pre_maxcells2000_remediation_20260503_160037/` excluded
',
  format(Sys.time(), "%Y-%m-%d"),
  de_annotations$avg_log2FC[1],
  format(de_annotations$p_val[1], scientific = TRUE),
  format(de_annotations$p_val_adj[1], scientific = TRUE),
  de_annotations$pct.1[1], de_annotations$pct.2[1],
  de_annotations$avg_log2FC[2],
  format(de_annotations$p_val[2], scientific = TRUE),
  format(de_annotations$p_val_adj[2], scientific = TRUE),
  de_annotations$pct.1[2], de_annotations$pct.2[2],
  de_annotations$avg_log2FC[3],
  format(de_annotations$p_val[3], scientific = TRUE),
  format(de_annotations$p_val_adj[3], scientific = TRUE),
  de_annotations$pct.1[3], de_annotations$pct.2[3]
)

writeLines(readme_text, file.path(PATH_OUT_DIR, "README.md"))
log_msg("  Result README: written")

# ---------------------------------------------------------------------------
# 12. EXECUTION LOG
# ---------------------------------------------------------------------------
log_msg("\n=== Phase 11d: COMPLETE ===")

log_header <- sprintf("# Phase 11d Execution Log

**Date**: %s
**Status**: COMPLETE (pending validation)

---

", format(Sys.time(), "%Y-%m-%d %H:%M:%S"))

writeLines(c(log_header, paste(log_lines, collapse = "\n")),
           file.path(PATH_LOGS, "phase11d_cd47_visualization_log.md"))
log_msg("  Execution log: logs/phase11d_cd47_visualization_log.md")
log_msg("\n=== DONE ===")
