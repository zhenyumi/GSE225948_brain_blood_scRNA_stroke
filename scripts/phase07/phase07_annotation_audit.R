## Phase 07: Annotation Audit — Metadata Tabulation
## Reads only processed metadata CSVs; no expression matrices touched.
## Outputs: 4 TSV files for docs/phase07_*

library(readr)
library(dplyr)
library(tidyr)

# --- paths ---
project_root <- tryCatch(here::here(), error = function(e) getwd())
base     <- file.path(project_root, "data/processed_geo")
meta_tsv <- file.path(project_root, "data/metadata/sample_metadata.tsv")
out_dir  <- file.path(project_root, "docs")

# --- sample metadata for design cross-reference ---
sm <- read_tsv(meta_tsv, show_col_types = FALSE)

# --- list and read all 29 metadata CSVs ---
meta_files <- list.files(base, pattern = "_metadata\\.csv\\.gz$", full.names = TRUE)
cat("Found", length(meta_files), "metadata CSV files\n")

# Read each file, add GSM column from filename
all_meta <- lapply(meta_files, function(f) {
  gsm <- sub(".*(GSM[0-9]+)_.*", "\\1", basename(f))
  df  <- read_csv(f, show_col_types = FALSE)
  df$GSM <- gsm
  df
})

# Column consistency check
cols_list <- lapply(all_meta, names)
if (length(unique(cols_list)) == 1) {
  cat("PASS: All 29 files have identical column names\n")
  cat("Columns:", paste(cols_list[[1]], collapse = ", "), "\n")
} else {
  cat("WARNING: Column name inconsistency detected!\n")
  for (i in seq_along(cols_list)) {
    cat("File", i, ":", paste(cols_list[[i]], collapse = ", "), "\n")
  }
}

# --- merge with sample metadata for design info ---
# sm has GSM (gsm) mapping to tissue, condition, time, age, sex, replicate
sm_map <- sm %>%
  select(gsm, condition, time_point, age_group, replicate) %>%
  rename(GSM = gsm)

# combine all cell-level metadata
combined <- bind_rows(all_meta)
cat("Total cells combined:", nrow(combined), "\n")
cat("Unique parents:", length(unique(combined$parent)), "\n")
cat("Unique sub.celltypes:", length(unique(combined$sub.celltype)), "\n")

# add design info per GSM
combined_design <- combined %>%
  left_join(sm_map, by = "GSM")

# --- T1: parent label counts ---
t1 <- combined %>%
  group_by(parent) %>%
  summarise(
    n_cells_total   = n(),
    n_cells_brain   = sum(tissue == "brain", na.rm = TRUE),
    n_cells_blood   = sum(tissue == "PB", na.rm = TRUE),
    n_samples_present = n_distinct(GSM),
    .groups = "drop"
  ) %>%
  arrange(desc(n_cells_total))

write_tsv(t1, file.path(out_dir, "phase07_parent_label_counts.tsv"))
cat("\nT1: parent label counts (n =", nrow(t1), "parents)\n")
print(t1)

# --- T2: sub.celltype label counts ---
t2 <- combined %>%
  group_by(sub.celltype, parent) %>%
  summarise(
    n_cells_total   = n(),
    n_cells_brain   = sum(tissue == "brain", na.rm = TRUE),
    n_cells_blood   = sum(tissue == "PB", na.rm = TRUE),
    n_samples_present = n_distinct(GSM),
    .groups = "drop"
  ) %>%
  arrange(parent, sub.celltype)

write_tsv(t2, file.path(out_dir, "phase07_subcelltype_label_counts.tsv"))
cat("\nT2: sub.celltype label counts (n =", nrow(t2), "sub.celltypes)\n")
print(as.data.frame(t2))

# --- T3: label counts by sample ---
t3 <- combined %>%
  left_join(sm_map, by = "GSM") %>%
  group_by(GSM, tissue, treatment, age, sex, Replicate, parent, sub.celltype) %>%
  summarise(n_cells = n(), .groups = "drop") %>%
  arrange(GSM, parent, sub.celltype)

write_tsv(t3, file.path(out_dir, "phase07_label_counts_by_sample.tsv"))
cat("\nT3: label counts by sample (n =", nrow(t3), "rows)\n")

# --- Focus-hint search: astrocyte/neuron labels ---
cat("\n--- Focus-hint search ---\n")
cat("Searching for astrocyte-related labels in parent/sub.celltype...\n")
astro_parent <- grep("astro|Astro|As$", unique(combined$parent), value = TRUE)
astro_sub    <- grep("astro|Astro|^As[0-9]|^As$|Astro[0-9]", unique(combined$sub.celltype), value = TRUE)
cat("Astrocyte-like parent labels:", ifelse(length(astro_parent) == 0, "NONE", paste(astro_parent, collapse = ", ")), "\n")
cat("Astrocyte-like sub.celltype labels:", ifelse(length(astro_sub) == 0, "NONE", paste(astro_sub, collapse = ", ")), "\n")

cat("Searching for neuron-related labels in parent/sub.celltype...\n")
neuron_parent <- grep("neuron|Neuron|Neu", unique(combined$parent), value = TRUE)
neuron_sub    <- grep("neuron|Neuron|Neu[0-9]", unique(combined$sub.celltype), value = TRUE)
# Note: Neu1-Neu6 are neutrophils per paper, not neurons
cat("Neuron-like parent labels:", ifelse(length(neuron_parent) == 0, "NONE", paste(neuron_parent, collapse = ", ")), "\n")
cat("Neuron-like sub.celltype labels:", ifelse(length(neuron_sub) == 0, "NONE", paste(neuron_sub, collapse = ", ")), "\n")
cat("(Note: Neu1-Neu6 are neutrophils per paper, not neurons)\n")

# --- Per-file label consistency ---
cat("\n--- Per-file label consistency ---\n")
per_file <- combined %>%
  group_by(GSM) %>%
  summarise(
    n_cells          = n(),
    n_parent_labels  = n_distinct(parent),
    n_sub_labels     = n_distinct(sub.celltype),
    parent_labels    = paste(sort(unique(parent)), collapse = ";"),
    .groups = "drop"
  ) %>%
  arrange(GSM)

cat("Per-file parent label counts:\n")
for (i in seq_len(nrow(per_file))) {
  cat(sprintf("  %s: %d cells, %d parents, %d sub.celltypes\n",
              per_file$GSM[i], per_file$n_cells[i],
              per_file$n_parent_labels[i], per_file$n_sub_labels[i]))
}

# --- Tissue-label overlap analysis ---
cat("\n--- Tissue-label overlap ---\n")
brain_parents <- sort(unique(combined$parent[combined$tissue == "brain"]))
blood_parents <- sort(unique(combined$parent[combined$tissue == "PB"]))
shared_parents <- intersect(brain_parents, blood_parents)
brain_only <- setdiff(brain_parents, blood_parents)
blood_only <- setdiff(blood_parents, brain_parents)

cat("Brain-only parents:", paste(brain_only, collapse = ", "), "\n")
cat("Blood-only parents:", paste(blood_only, collapse = ", "), "\n")
cat("Shared parents:", paste(shared_parents, collapse = ", "), "\n")

# Sub.celltype overlap
brain_subs <- sort(unique(combined$sub.celltype[combined$tissue == "brain"]))
blood_subs <- sort(unique(combined$sub.celltype[combined$tissue == "PB"]))
shared_subs <- intersect(brain_subs, blood_subs)
brain_only_subs <- setdiff(brain_subs, blood_subs)
blood_only_subs <- setdiff(blood_subs, brain_subs)

cat("\nBrain-only sub.celltypes (", length(brain_only_subs), "):", paste(brain_only_subs, collapse = ", "), "\n")
cat("Blood-only sub.celltypes (", length(blood_only_subs), "):", paste(blood_only_subs, collapse = ", "), "\n")
cat("Shared sub.celltypes (", length(shared_subs), "):", paste(shared_subs, collapse = ", "), "\n")

# --- All unique labels for T4 mapping ---
cat("\n--- All unique labels for T4 mapping ---\n")
cat("All unique parent labels:\n")
cat(paste(sort(unique(combined$parent)), collapse = "\n"), "\n")
cat("\nAll unique sub.celltype labels:\n")
cat(paste(sort(unique(combined$sub.celltype)), collapse = "\n"), "\n")

cat("\nPhase 07 tabulation complete.\n")
