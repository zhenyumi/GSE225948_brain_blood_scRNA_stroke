#!/usr/bin/env Rscript
# Phase 05b: Full Seurat Object Construction (29 per-sample + 2 merged)
# Author: Phase 05b
# Date: 2026-05-02
# Purpose: Construct per-sample Seurat v5 objects using validated v5_empty_counts
#          pattern from Phase 05a pilot. No NormalizeData, no ScaleData, no PCA,
#          no UMAP, no clustering, no DE, no downstream analysis.
# Pattern: Same as Phase 05a pilot — CreateAssay5Object(counts=empty_sparse,
#          data=processed_expr); counts layer is explicitly all-zero.
# Decision-log: No new decision-log entry required; all construction follows
#          Phase 05a v5_empty_counts pattern.

cat("=== Phase 05b: Full Seurat Object Construction ===\n")

library(Seurat)
library(Matrix)

seurat_ver   <- as.character(packageVersion("Seurat"))
seuratobj_ver <- as.character(packageVersion("SeuratObject"))
matrix_ver   <- as.character(packageVersion("Matrix"))
r_ver        <- R.version.string

cat("R version:", r_ver, "\n")
cat("Seurat version:", seurat_ver, "\n")
cat("SeuratObject version:", seuratobj_ver, "\n")
cat("Matrix version:", matrix_ver, "\n")

# === CONFIGURATION ===
project_root <- tryCatch(here::here(), error = function(e) getwd())
sample_meta_path <- file.path(project_root, "data/metadata/sample_metadata.tsv")
processed_dir    <- file.path(project_root, "data/processed_geo")
output_dir       <- file.path(project_root, "objects/phase05b")

dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)

# === LOGGING ===
log_lines <- character()
log <- function(...) {
  msg <- paste0("[", format(Sys.time(), "%H:%M:%S"), "] ", paste0(..., collapse = ""))
  cat(msg, "\n")
  log_lines <<- c(log_lines, msg)
}

# === LOAD SAMPLE METADATA ===
log("--- Loading sample metadata ---")
sample_meta <- read.delim(sample_meta_path, stringsAsFactors = FALSE, check.names = FALSE)
log("Sample metadata rows: ", nrow(sample_meta))
log("Sample metadata columns: ", paste(colnames(sample_meta), collapse = ", "))

# === BUILD SAMPLE TABLE ===
# Map GSM -> file paths + sample-level metadata
sample_table <- data.frame(
  gsm      = sample_meta$geo_accession,
  tissue   = ifelse(sample_meta$tissue_or_source == "brain", "brain", "peripheral_blood"),
  condition = sample_meta$condition,
  time_point = sample_meta$time_point,
  age_group = sample_meta$age_group,
  sex      = sample_meta$sex,
  replicate = sample_meta$replicate,
  stringsAsFactors = FALSE
)

# Derive set_id: young samples have replicate1-4 as set_id; aged = NA
sample_table$set_id <- ifelse(sample_table$age_group == "young",
                              sample_table$replicate,
                              NA_character_)

# Derive batch_label
sample_table$batch_label <- paste(sample_table$tissue,
                                   sample_table$age_group,
                                   sample_table$condition,
                                   sample_table$time_point,
                                   sep = "_")

# File paths: match GSM prefix to file names in processed_dir
counts_files <- list.files(processed_dir, pattern = "_counts\\.csv\\.gz$", full.names = TRUE)
meta_csv_files <- list.files(processed_dir, pattern = "_metadata\\.csv\\.gz$", full.names = TRUE)

# Build GSM -> file mapping
sample_table$counts_path <- sapply(sample_table$gsm, function(g) {
  f <- grep(paste0("^", g, ".*_counts\\.csv\\.gz$"), basename(counts_files), value = TRUE)
  if (length(f) == 1) file.path(processed_dir, f) else NA_character_
})
sample_table$meta_csv_path <- sapply(sample_table$gsm, function(g) {
  f <- grep(paste0("^", g, ".*_metadata\\.csv\\.gz$"), basename(meta_csv_files), value = TRUE)
  if (length(f) == 1) file.path(processed_dir, f) else NA_character_
})

# Validate all 29 samples have files
missing_counts <- is.na(sample_table$counts_path)
missing_meta   <- is.na(sample_table$meta_csv_path)
if (any(missing_counts) || any(missing_meta)) {
  stop("STOP: Missing files for samples: ",
       paste(sample_table$gsm[missing_counts | missing_meta], collapse = ", "))
}
log("All 29 count/metadata file pairs mapped.\n")

# === RESOURCE PREFLIGHT ===
log("--- Resource preflight ---")
sample_table$counts_file_size_mb <- file.size(sample_table$counts_path) / 1e6
sample_table$meta_csv_file_size_mb <- file.size(sample_table$meta_csv_path) / 1e6
log("Count CSV.gz total: ", round(sum(sample_table$counts_file_size_mb), 1), " MB")
log("Metadata CSV.gz total: ", round(sum(sample_table$meta_csv_file_size_mb), 1), " MB")

# Dense import peak memory safety check
# Phase 05a empirical: GSM7060827 (4.17 MB compressed) produced 253.54 MB dense data.frame
# Rule: if any sample dense peak > 1.5 GB, stop and report
safety_threshold_mb <- 1500

log("\n=== PER-SAMPLE CONSTRUCTION ===\n")

# === PER-SAMPLE CONSTRUCTION LOOP ===
# Storage for validation data
barcode_validation <- data.frame()
resource_log <- data.frame()
manifest <- data.frame()

stop_triggered <- FALSE
stop_reason <- ""

for (i in seq_len(nrow(sample_table))) {
  row <- sample_table[i, ]
  gsm <- row$gsm
  log("--- Sample ", i, "/29: ", gsm, " ---")
  t_sample_start <- proc.time()

  # Step 1: Load counts CSV (dense data.frame)
  t_load <- system.time({
    counts_raw <- read.csv(gzfile(row$counts_path), row.names = 1, check.names = FALSE)
  })
  dense_size_mb <- as.numeric(object.size(counts_raw)) / 1e6
  ngenes <- nrow(counts_raw)
  ncells <- ncol(counts_raw)
  log("  Dense data.frame: ", ngenes, " genes x ", ncells, " cells, ",
      round(dense_size_mb, 1), " MB in memory")
  log("  Load time: ", round(t_load[3], 2), " sec")

  # Safety check
  if (dense_size_mb > safety_threshold_mb) {
    stop_triggered <- TRUE
    stop_reason <- paste0("STOP: ", gsm, " dense data.frame = ",
                          round(dense_size_mb, 0), " MB exceeds 1.5 GB threshold. ",
                          "Halting to protect memory.")
    log(stop_reason)
    rm(counts_raw); gc()
    break
  }

  # Step 2: Convert to sparse + capture sparse metrics
  t_sparse <- system.time({
    counts_mat <- as(as.matrix(counts_raw), "dgCMatrix")
  })
  rm(counts_raw); gc()
  sparse_size_mb <- as.numeric(object.size(counts_mat)) / 1e6
  nnz <- nnzero(counts_mat)
  sparsity <- round(1 - nnz / (ngenes * ncells), 4)
  val_min <- min(counts_mat@x)
  val_max <- max(counts_mat@x)
  log("  Sparse dgCMatrix: ", ngenes, " genes x ", ncells, " cells, ",
      round(sparse_size_mb, 1), " MB, nnz=", nnz, ", sparsity=", sparsity)
  log("  Value range: ", round(val_min, 4), " to ", round(val_max, 4))
  log("  Sparse conversion: ", round(t_sparse[3], 2), " sec")

  # Step 3: Load metadata CSV
  meta_csv <- read.csv(gzfile(row$meta_csv_path), row.names = 1,
                       check.names = FALSE, stringsAsFactors = FALSE)
  meta_ncells <- nrow(meta_csv)
  meta_ncols  <- ncol(meta_csv)
  meta_columns <- paste(colnames(meta_csv), collapse = ", ")
  log("  Metadata CSV: ", meta_ncells, " cells x ", meta_ncols, " cols [", meta_columns, "]")

  # Step 4: Barcode matching (identical vector comparison)
  counts_barcodes <- colnames(counts_mat)
  meta_barcodes   <- rownames(meta_csv)
  barcode_match   <- identical(counts_barcodes, meta_barcodes)
  if (!barcode_match) {
    mismatches <- which(counts_barcodes != meta_barcodes)
    stop_triggered <- TRUE
    stop_reason <- paste0("STOP: ", gsm, " barcode mismatch at ",
                          length(mismatches), " positions. First: ",
                          counts_barcodes[mismatches[1]], " vs ",
                          meta_barcodes[mismatches[1]])
    log(stop_reason)
    rm(counts_mat, meta_csv); gc()
    break
  }
  log("  Barcode match: ", barcode_match, " (", ncells, " barcodes)")

  # Step 5: Seurat v5 construction (v5_empty_counts pattern from Phase 05a)
  t_construct <- system.time({
    empty_counts <- Matrix(0, nrow = ngenes, ncol = ncells, sparse = TRUE)
    rownames(empty_counts) <- rownames(counts_mat)
    colnames(empty_counts) <- colnames(counts_mat)

    # Phase 05a temporary shell pattern:
    # CreateSeuratObject with counts=processed_expr to get a valid object,
    # then replace RNA assay with assay5 (counts=empty, data=processed_expr)
    seurat_obj <- CreateSeuratObject(counts = counts_mat, assay = "RNA")
    assay5 <- CreateAssay5Object(counts = empty_counts, data = counts_mat)
    seurat_obj[["RNA"]] <- assay5
  })
  log("  Seurat construction: ", round(t_construct[3], 2), " sec")

  # Step 6: Validate counts layer is empty and data layer is correct
  t_validate <- system.time({
    # counts layer must be all-zero
    counts_layer <- GetAssayData(seurat_obj, layer = "counts")
    counts_is_zero <- all(counts_layer == 0)

    # data layer: sparse-safe validation
    data_layer <- GetAssayData(seurat_obj, layer = "data")
    data_dims   <- dim(data_layer)
    data_rownames <- rownames(data_layer)
    data_colnames <- colnames(data_layer)
    data_nnzero   <- nnzero(data_layer)
    data_range    <- range(data_layer@x)

    # dimensions match
    dims_match <- identical(data_dims, c(ngenes, ncells))
    # rownames/colnames match
    rownames_match <- identical(data_rownames, rownames(counts_mat))
    colnames_match <- identical(data_colnames, colnames(counts_mat))
    # nnzero match
    nnzero_match <- data_nnzero == nnz
    # range match (within tolerance)
    range_match <- abs(data_range[1] - val_min) < 1e-8 &&
                   abs(data_range[2] - val_max) < 1e-8

    # Sentinel values: 5 random (gene, cell) positions
    set.seed(42)
    sentinel_idx <- sample.int(min(ngenes, ncells), 5)
    sentinel_data_vals <- sapply(sentinel_idx, function(k) data_layer[k, k])
    sentinel_csv_vals  <- sapply(sentinel_idx, function(k) counts_mat[k, k])
    sentinel_match <- all(abs(sentinel_data_vals - sentinel_csv_vals) < 1e-10)

    data_layer_valid <- dims_match && rownames_match && colnames_match &&
                        nnzero_match && range_match && sentinel_match
  })
  log("  Validation: ", round(t_validate[3], 2), " sec")
  log("    counts all-zero: ", counts_is_zero)
  log("    data dims match: ", dims_match, " (", data_dims[1], "x", data_dims[2], ")")
  log("    rownames match:  ", rownames_match)
  log("    colnames match:  ", colnames_match)
  log("    nnzero match:    ", nnzero_match, " (", data_nnzero, ")")
  log("    range match:     ", range_match, " (", round(data_range[1], 4), " to ",
      round(data_range[2], 4), ")")
  log("    sentinel match:  ", sentinel_match)
  log("    data layer valid:", data_layer_valid)

  if (!counts_is_zero || !data_layer_valid) {
    stop_triggered <- TRUE
    stop_reason <- paste0("STOP: ", gsm,
                          " validation failed: counts_zero=", counts_is_zero,
                          ", data_valid=", data_layer_valid)
    log(stop_reason)
    rm(seurat_obj, counts_mat, meta_csv, empty_counts, counts_layer, data_layer); gc()
    break
  }

  # Step 7: Copy CSV metadata fields into @meta.data (Phase 06a decision D7)
  csv_fields <- c("study.ident", "nCount_RNA", "nFeature_RNA", "percent.mt",
                  "tissue", "organism", "strain", "sex", "age", "treatment",
                  "Replicate", "Sample_description", "sub.celltype", "parent")
  for (fld in csv_fields) {
    if (fld %in% colnames(meta_csv)) {
      seurat_obj[[fld]] <- meta_csv[, fld]
    }
  }
  log("  CSV metadata fields copied: ", sum(csv_fields %in% colnames(meta_csv)))

  # Step 8: Join sample-level metadata
  seurat_obj$geo_accession <- row$gsm
  seurat_obj$tissue_sample <- row$tissue
  seurat_obj$condition     <- row$condition
  seurat_obj$time_point    <- row$time_point
  seurat_obj$age_group     <- row$age_group
  seurat_obj$sex_sample    <- row$sex
  seurat_obj$replicate     <- row$replicate
  seurat_obj$sample_id     <- row$gsm
  seurat_obj$set_id        <- row$set_id
  seurat_obj$batch_label   <- row$batch_label
  log("  Sample metadata joined: geo_accession, tissue_sample, condition, ",
      "time_point, age_group, sex_sample, replicate, sample_id, set_id, batch_label")

  # Step 9: Save per-sample RDS
  rds_path <- file.path(output_dir, paste0(gsm, "_seurat.rds"))
  saveRDS(seurat_obj, rds_path)
  rds_size_mb <- file.size(rds_path) / 1e6
  obj_mem_mb  <- as.numeric(object.size(seurat_obj)) / 1e6
  log("  Object memory: ", round(obj_mem_mb, 1), " MB")
  log("  RDS file size: ", round(rds_size_mb, 1), " MB")

  # Record metadata columns present
  meta_data_cols <- paste(sort(colnames(seurat_obj@meta.data)), collapse = "; ")

  # Accumulate barcode validation
  barcode_validation <- rbind(barcode_validation, data.frame(
    gsm = gsm,
    ncells = ncells,
    ngenes = ngenes,
    barcode_match = barcode_match,
    counts_all_zero = counts_is_zero,
    data_dims_match = dims_match,
    data_rowname_match = rownames_match,
    data_colname_match = colnames_match,
    data_nnzero_match = nnzero_match,
    data_range_match = range_match,
    sentinel_match = sentinel_match,
    overall_valid = data_layer_valid,
    stringsAsFactors = FALSE
  ))

  # Accumulate resource log
  resource_log <- rbind(resource_log, data.frame(
    gsm = gsm,
    counts_csv_mb = round(row$counts_file_size_mb, 2),
    meta_csv_mb = round(row$meta_csv_file_size_mb, 2),
    dense_df_mb = round(dense_size_mb, 1),
    sparse_mb = round(sparse_size_mb, 1),
    obj_mem_mb = round(obj_mem_mb, 1),
    rds_mb = round(rds_size_mb, 1),
    ngenes = ngenes,
    ncells = ncells,
    nnz = nnz,
    sparsity = sparsity,
    val_min = round(val_min, 4),
    val_max = round(val_max, 4),
    load_time_s = round(t_load[3], 2),
    sparse_time_s = round(t_sparse[3], 2),
    construct_time_s = round(t_construct[3], 2),
    validate_time_s = round(t_validate[3], 2),
    total_time_s = round((proc.time() - t_sample_start)[3], 2),
    stringsAsFactors = FALSE
  ))

  # Accumulate manifest
  manifest <- rbind(manifest, data.frame(
    file = paste0(gsm, "_seurat.rds"),
    path = rds_path,
    rds_size_mb = round(rds_size_mb, 1),
    ngenes = ngenes,
    ncells = ncells,
    tissue = row$tissue,
    condition = row$condition,
    time_point = row$time_point,
    age_group = row$age_group,
    sex = row$sex,
    replicate = row$replicate,
    stringsAsFactors = FALSE
  ))

  # Step 10: Cleanup
  rm(seurat_obj, counts_mat, meta_csv, empty_counts,
     counts_layer, data_layer, counts_raw)
  gc()
  log("  Memory freed.\n")
}

# === STOP CONDITION CHECK ===
if (stop_triggered) {
  log("\n=== PHASE 05b HALTED ===")
  log("Stop reason: ", stop_reason)
  log("Samples completed before stop: ", nrow(barcode_validation))
  log("No merged objects constructed.")

  # Write partial results
  if (nrow(barcode_validation) > 0) {
    write.table(barcode_validation,
                file.path(project_root, "docs/phase05b_barcode_metadata_join_validation.tsv"),
                sep = "\t", row.names = FALSE, quote = FALSE)
    write.table(resource_log,
                file.path(project_root, "docs/phase05b_resource_management.tsv"),
                sep = "\t", row.names = FALSE, quote = FALSE)
    write.table(manifest,
                file.path(project_root, "docs/phase05b_object_manifest.tsv"),
                sep = "\t", row.names = FALSE, quote = FALSE)
  }
  writeLines(log_lines, file.path(project_root, "logs/phase05b_execution_log.md"))
  stop(stop_reason)
}

# === MERGE: BRAIN ===
log("=== MERGE: BRAIN (18 samples) ===")
brain_gsms <- sample_table$gsm[sample_table$tissue == "brain"]
brain_objs <- list()
for (gsm in brain_gsms) {
  rds_path <- file.path(output_dir, paste0(gsm, "_seurat.rds"))
  brain_objs[[gsm]] <- readRDS(rds_path)
  log("  Loaded: ", gsm, " (", ncol(brain_objs[[gsm]]), " cells)")
}

t_merge_brain <- system.time({
  brain_merged <- merge(brain_objs[[1]],
                        y = brain_objs[-1],
                        add.cell.ids = names(brain_objs),
                        project = "GSE225948_brain")
})
brain_rds_path <- file.path(output_dir, "brain_merged_seurat.rds")
saveRDS(brain_merged, brain_rds_path)
brain_rds_mb <- file.size(brain_rds_path) / 1e6
brain_mem_mb <- as.numeric(object.size(brain_merged)) / 1e6
log("Brain merged: ", ncol(brain_merged), " cells x ", nrow(brain_merged), " genes")
log("Brain merged memory: ", round(brain_mem_mb, 1), " MB")
log("Brain merged RDS: ", round(brain_rds_mb, 1), " MB")
log("Brain merge time: ", round(t_merge_brain[3], 2), " sec")

# Validate brain merged (per-sample validation already passed; check structure)
brain_layers <- Layers(brain_merged[["RNA"]])
brain_ncells <- ncol(brain_merged)
brain_ngenes <- nrow(brain_merged)
log("Brain merged layers: ", paste(brain_layers, collapse = ", "))
log("Brain merged dims: ", brain_ngenes, " genes x ", brain_ncells, " cells")
log("Brain merged per-sample validation already passed; merged object inherits validated data")

manifest <- rbind(manifest, data.frame(
  file = "brain_merged_seurat.rds",
  path = brain_rds_path,
  rds_size_mb = round(brain_rds_mb, 1),
  ngenes = nrow(brain_merged),
  ncells = ncol(brain_merged),
  tissue = "brain",
  condition = "merged",
  time_point = "merged",
  age_group = "merged",
  sex = "merged",
  replicate = "merged",
  stringsAsFactors = FALSE
))

rm(brain_objs, brain_merged); gc()

# === MERGE: BLOOD ===
log("\n=== MERGE: BLOOD (11 samples) ===")
blood_gsms <- sample_table$gsm[sample_table$tissue == "peripheral_blood"]
blood_objs <- list()
for (gsm in blood_gsms) {
  rds_path <- file.path(output_dir, paste0(gsm, "_seurat.rds"))
  blood_objs[[gsm]] <- readRDS(rds_path)
  log("  Loaded: ", gsm, " (", ncol(blood_objs[[gsm]]), " cells)")
}

t_merge_blood <- system.time({
  blood_merged <- merge(blood_objs[[1]],
                        y = blood_objs[-1],
                        add.cell.ids = names(blood_objs),
                        project = "GSE225948_blood")
})
blood_rds_path <- file.path(output_dir, "blood_merged_seurat.rds")
saveRDS(blood_merged, blood_rds_path)
blood_rds_mb <- file.size(blood_rds_path) / 1e6
blood_mem_mb <- as.numeric(object.size(blood_merged)) / 1e6
log("Blood merged: ", ncol(blood_merged), " cells x ", nrow(blood_merged), " genes")
log("Blood merged memory: ", round(blood_mem_mb, 1), " MB")
log("Blood merged RDS: ", round(blood_rds_mb, 1), " MB")
log("Blood merge time: ", round(t_merge_blood[3], 2), " sec")

# Validate blood merged (per-sample validation already passed; check structure)
blood_layers <- Layers(blood_merged[["RNA"]])
blood_ncells <- ncol(blood_merged)
blood_ngenes <- nrow(blood_merged)
log("Blood merged layers: ", paste(blood_layers, collapse = ", "))
log("Blood merged dims: ", blood_ngenes, " genes x ", blood_ncells, " cells")
log("Blood merged per-sample validation already passed; merged object inherits validated data")

manifest <- rbind(manifest, data.frame(
  file = "blood_merged_seurat.rds",
  path = blood_rds_path,
  rds_size_mb = round(blood_rds_mb, 1),
  ngenes = nrow(blood_merged),
  ncells = ncol(blood_merged),
  tissue = "peripheral_blood",
  condition = "merged",
  time_point = "merged",
  age_group = "merged",
  sex = "merged",
  replicate = "merged",
  stringsAsFactors = FALSE
))

rm(blood_objs, blood_merged); gc()

# === WRITE OUTPUTS ===
log("\n=== WRITING OUTPUTS ===")

# Barcode validation TSV
write.table(barcode_validation,
            file.path(project_root, "docs/phase05b_barcode_metadata_join_validation.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
log("Wrote: docs/phase05b_barcode_metadata_join_validation.tsv")

# Resource management TSV
write.table(resource_log,
            file.path(project_root, "docs/phase05b_resource_management.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
log("Wrote: docs/phase05b_resource_management.tsv")

# Manifest TSV
write.table(manifest,
            file.path(project_root, "docs/phase05b_object_manifest.tsv"),
            sep = "\t", row.names = FALSE, quote = FALSE)
log("Wrote: docs/phase05b_object_manifest.tsv")

# Execution log
log_header <- c(
  "# Phase 05b Execution Log",
  "",
  paste0("**Date**: ", Sys.time()),
  paste0("**R version**: ", r_ver),
  paste0("**Seurat version**: ", seurat_ver),
  paste0("**SeuratObject version**: ", seuratobj_ver),
  paste0("**Matrix version**: ", matrix_ver),
  paste0("**Constructor pattern**: v5_empty_counts (same as Phase 05a pilot)"),
  paste0("**Decision-log**: No new decision-log entry required; all construction follows Phase 05a v5_empty_counts pattern"),
  "",
  "## Execution Log",
  "",
  "```"
)
log_footer <- c("```", "")

writeLines(c(log_header, log_lines, log_footer),
           file.path(project_root, "logs/phase05b_execution_log.md"))
log("Wrote: logs/phase05b_execution_log.md")

# === SUMMARY ===
total_samples <- nrow(barcode_validation)
all_valid <- all(barcode_validation$overall_valid)
all_counts_zero <- all(barcode_validation$counts_all_zero)

log("\n=== PHASE 05b SUMMARY ===")
log("Samples constructed: ", total_samples, "/29")
log("All barcode matches: ", all(barcode_validation$barcode_match))
log("All counts all-zero: ", all_counts_zero)
log("All data layers valid: ", all_valid)
log("Brain merged: brain_merged_seurat.rds (", round(brain_rds_mb, 1), " MB)")
log("Blood merged: blood_merged_seurat.rds (", round(blood_rds_mb, 1), " MB)")
log("Total RDS files: ", nrow(manifest))
log("Total disk: ", round(sum(manifest$rds_size_mb), 1), " MB")
log("No NormalizeData run: TRUE")
log("No ScaleData run: TRUE")
log("No PCA/UMAP/clustering/DE: TRUE")
log("data/ modified: FALSE")
log("\n=== PHASE 05b COMPLETE ===")
