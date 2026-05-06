#!/usr/bin/env Rscript
# Phase 05a: Pilot Seurat Object Construction for GSM7060827
# Author: Phase 05a pilot
# Date: 2026-05-01
# Purpose: Test Seurat v5 construction with log-normalized processed expression.
#          Only GSM7060827 is authorized for matrix reading.
#          No NormalizeData, no ScaleData, no QC, no DE, no downstream analysis.

cat("=== Phase 05a Pilot: Seurat Object Construction ===\n")

library(Seurat)
library(Matrix)

cat("Seurat version:", as.character(packageVersion("Seurat")), "\n")
cat("Matrix version:", as.character(packageVersion("Matrix")), "\n")

# Initialize log
log_lines <- character()

log <- function(...) {
  msg <- paste0("[", Sys.time(), "] ", paste0(..., collapse = ""))
  cat(msg, "\n")
  log_lines <<- c(log_lines, msg)
}

# === CONFIGURATION ===
counts_path <- "data/processed_geo/GSM7060827_Brain_aged_GR210708_counts.csv.gz"
meta_csv_path <- "data/processed_geo/GSM7060827_Brain_aged_GR210708_metadata.csv.gz"
sample_meta_path <- "data/metadata/sample_metadata.tsv"
output_rds <- "objects/phase05a/pilot_GSM7060827_seurat.rds"
log_path <- "logs/phase05a_pilot_execution.md"
memory_log_path <- "logs/phase05a_pilot_memory.txt"
manifest_path <- "objects/phase05a/manifest.tsv"

# Sample metadata for GSM7060827
gsm <- "GSM7060827"
sample_info <- list(
  geo_accession = gsm,
  tissue = "brain",
  condition = "Sham",
  time_point = "Day 2",
  age_group = "aged",
  sex = "male",
  replicate = "replicate1",
  sample_id = gsm,
  set_id = NA_character_,
  batch_label = "brain_aged_Sham_Day2"
)

# === ESTIMATE MEMORY/DISK BEFORE RUNNING ===
log("--- MEMORY/DISK ESTIMATES (before construction) ---")
counts_file_size <- file.size(counts_path)
meta_csv_size <- file.size(meta_csv_path)
log("Counts CSV file size (compressed): ", round(counts_file_size / 1e6, 2), " MB")
log("Metadata CSV file size (compressed): ", round(meta_csv_size / 1e6, 2), " MB")
log("Session memory before loading: ", round(sum(gc()[,2]) / 1e6, 2), " MB")

# === STEP 1: LOAD COUNTS CSV ===
log("--- STEP 1: Load counts CSV ---")
t1 <- proc.time()
counts_raw <- read.csv(gzfile(counts_path), row.names = 1, check.names = FALSE)
log("Raw data frame dimensions: ", nrow(counts_raw), " genes x ", ncol(counts_raw), " cells")
log("Raw data frame class: ", class(counts_raw)[1])
log("Raw data frame size in memory: ", round(object.size(counts_raw) / 1e6, 2), " MB")

# Convert to sparse matrix
counts_mat <- as(as.matrix(counts_raw), "dgCMatrix")
rm(counts_raw)
gc()

log("Sparse matrix dimensions: ", nrow(counts_mat), " genes x ", ncol(counts_mat), " cells")
log("Sparse matrix non-zero entries: ", nnzero(counts_mat))
log("Sparsity: ", round(1 - nnzero(counts_mat) / (nrow(counts_mat) * ncol(counts_mat)), 4))
log("Sparse matrix size in memory: ", round(object.size(counts_mat) / 1e6, 2), " MB")
log("Value range: ", round(min(counts_mat@x), 4), " to ", round(max(counts_mat@x), 4))
log("Value class: ", class(counts_mat@x)[1])
t_load <- (proc.time() - t1)[3]
log("Load time: ", round(t_load, 2), " seconds")

# === STEP 2: LOAD METADATA CSV ===
log("--- STEP 2: Load metadata CSV ---")
meta_csv <- read.csv(gzfile(meta_csv_path), row.names = 1, check.names = FALSE, stringsAsFactors = FALSE)
log("Metadata dimensions: ", nrow(meta_csv), " cells x ", ncol(meta_csv), " columns")
log("Metadata columns: ", paste(colnames(meta_csv), collapse = ", "))

# === STEP 3: FULL BARCODE MATCHING ===
log("--- STEP 3: Full barcode matching ---")
counts_barcodes <- colnames(counts_mat)
meta_barcodes <- rownames(meta_csv)
log("Counts barcodes length: ", length(counts_barcodes))
log("Metadata barcodes length: ", length(meta_barcodes))

barcode_match <- identical(counts_barcodes, meta_barcodes)
log("Full barcode match (identical): ", barcode_match)

if (!barcode_match) {
  mismatches <- which(counts_barcodes != meta_barcodes)
  log("Barcode mismatches at positions: ", paste(head(mismatches, 10), collapse = ", "))
  if (length(mismatches) > 0) {
    log("First mismatch - counts: ", counts_barcodes[mismatches[1]], " vs meta: ", meta_barcodes[mismatches[1]])
  }
}

# === STEP 4: SEURAT OBJECT CONSTRUCTION ===
log("--- STEP 4: Seurat object construction ---")
v5_result <- NA
v4_result <- NA
construction_method <- NA
seurat_version <- NA
construction_error <- NULL

# Test 1: v5 with data layer only (preferred)
log("Test 1: Seurat v5 - data layer only (no counts)")
tryCatch({
  assay_v5 <- CreateAssay5Object(data = counts_mat)
  log("  CreateAssay5Object(data=...) succeeded")
  log("  Assay class: ", class(assay_v5)[1])
  log("  Assay layers: ", paste(Layers(assay_v5), collapse = ", "))
  
  # Check if 'data' layer exists and contains our values
  test_val_data <- assay_v5[1, 1]
  test_val_csv <- counts_mat[1, 1]
  log("  data layer [1,1]: ", test_val_data, " (expected: ", test_val_csv, ")")
  data_values_match <- abs(test_val_data - test_val_csv) < 1e-10
  log("  data values match CSV: ", data_values_match)
  
  # Try to get counts layer - should fail or be empty
  counts_layer_result <- tryCatch({
    assay_v5_counts <- GetAssayData(assay_v5, layer = "counts")
    log("  counts layer accessible: ", !is.null(assay_v5_counts))
    !is.null(assay_v5_counts)
  }, error = function(e) {
    log("  counts layer access error (expected): ", e$message)
    FALSE
  })
  
  if (!counts_layer_result && data_values_match) {
    log("  Test 1 PASSED: v5 data-only construction works")
    v5_result <- "pass_data_only"
    construction_method <- "v5_data_only"
  } else {
    log("  Test 1 result: ambiguous (counts accessible: ", counts_layer_result, ", data match: ", data_values_match, ")")
    v5_result <- "ambiguous"
  }
}, error = function(e) {
  log("  Test 1 FAILED: ", e$message)
  construction_error <<- e$message
  v5_result <<- "fail"
})

# Test 2: If Test 1 failed, try v5 with explicitly empty counts + data
if (v5_result == "fail" || v5_result == "ambiguous") {
  log("Test 2: Seurat v5 - empty counts + data")
  tryCatch({
    empty_counts <- Matrix(0, nrow = nrow(counts_mat), ncol = ncol(counts_mat), sparse = TRUE)
    rownames(empty_counts) <- rownames(counts_mat)
    colnames(empty_counts) <- colnames(counts_mat)
    
    assay_v5_2 <- CreateAssay5Object(counts = empty_counts, data = counts_mat)
    log("  CreateAssay5Object(counts=empty, data=...) succeeded")
    log("  Assay layers: ", paste(Layers(assay_v5_2), collapse = ", "))
    
    # Verify counts layer is empty
    counts_check <- GetAssayData(assay_v5_2, layer = "counts")
    counts_is_empty <- all(counts_check == 0)
    log("  counts layer is all-zero: ", counts_is_empty)
    
    # Verify data layer has values
    data_check <- GetAssayData(assay_v5_2, layer = "data")
    data_has_values <- any(data_check != 0)
    log("  data layer has non-zero values: ", data_has_values)
    
    if (counts_is_empty && data_has_values) {
      log("  Test 2 PASSED: v5 empty-counts + data construction works")
      v5_result <- "pass_empty_counts"
      construction_method <- "v5_empty_counts"
    } else {
      log("  Test 2 result: ambiguous")
      v5_result <- "ambiguous"
    }
  }, error = function(e) {
    log("  Test 2 FAILED: ", e$message)
    construction_error <<- e$message
    v5_result <<- "fail_v5_both"
  })
}

# Test 3: If v5 failed, try v4.1.0 fallback (only if already installed)
if (v5_result %in% c("fail", "fail_v5_both", "ambiguous")) {
  log("Test 3: Seurat v4 fallback attempt")
  seurat_v4_available <- tryCatch({
    # v4 CreateSeuratObject exists in v5 as well
    obj_v4 <- CreateSeuratObject(counts = NULL, data = counts_mat, project = "GSM7060827_pilot")
    log("  CreateSeuratObject(counts=NULL, data=...) succeeded")
    v4_result <- "pass"
    construction_method <- "v4_fallback"
    TRUE
  }, error = function(e) {
    log("  v4 fallback FAILED: ", e$message)
    construction_error <<- paste(construction_error, "| v4:", e$message)
    FALSE
  })
}

# === STEP 5: VERIFY NO NORMALIZEDATA ===
log("--- STEP 5: Verify no NormalizeData applied ---")

# Build final object based on construction method
seurat_obj <- NULL

if (construction_method == "v5_data_only") {
  seurat_obj <- CreateSeuratObject(counts = counts_mat, assay = "RNA")
  seurat_obj[["RNA"]] <- CreateAssay5Object(data = counts_mat)
  seurat_version <- "v5"
} else if (construction_method == "v5_empty_counts") {
  empty_counts <- Matrix(0, nrow = nrow(counts_mat), ncol = ncol(counts_mat), sparse = TRUE)
  rownames(empty_counts) <- rownames(counts_mat)
  colnames(empty_counts) <- colnames(counts_mat)
  seurat_obj <- CreateSeuratObject(counts = counts_mat, assay = "RNA")
  seurat_obj[["RNA"]] <- CreateAssay5Object(counts = empty_counts, data = counts_mat)
  seurat_version <- "v5"
} else if (construction_method == "v4_fallback") {
  seurat_obj <- CreateSeuratObject(counts = NULL, data = counts_mat, project = "GSM7060827_pilot")
  seurat_version <- "v4"
}

if (!is.null(seurat_obj)) {
  # Verify data values match original CSV
  test_gene <- rownames(counts_mat)[1]
  test_bc <- colnames(counts_mat)[1]
  orig_val <- counts_mat[test_gene, test_bc]
  
  if (seurat_version == "v5") {
    seurat_val <- GetAssayData(seurat_obj, layer = "data")[test_gene, test_bc]
  } else {
    seurat_val <- GetAssayData(seurat_obj, slot = "data")[test_gene, test_bc]
  }
  
  normalize_check <- abs(orig_val - seurat_val) < 1e-10
  log("Original CSV value [1,1]: ", orig_val)
  log("Seurat data value [1,1]: ", seurat_val)
  log("Values match (no NormalizeData): ", normalize_check)
  
  if (!normalize_check) {
    log("WARNING: Values differ - NormalizeData may have been applied!")
  }
} else {
  log("No Seurat object created - cannot verify NormalizeData check")
  normalize_check <- FALSE
}

# === STEP 6: JOIN SAMPLE METADATA ===
log("--- STEP 6: Join sample metadata ---")
if (!is.null(seurat_obj)) {
  sample_meta <- read.delim(sample_meta_path, stringsAsFactors = FALSE, check.names = FALSE)
  gsm_row <- sample_meta[sample_meta$geo_accession == gsm, ]
  
  if (nrow(gsm_row) == 1) {
    seurat_obj$tissue <- sample_info$tissue
    seurat_obj$condition <- sample_info$condition
    seurat_obj$time_point <- sample_info$time_point
    seurat_obj$age_group <- sample_info$age_group
    seurat_obj$sex <- sample_info$sex
    seurat_obj$replicate <- sample_info$replicate
    seurat_obj$sample_id <- sample_info$sample_id
    seurat_obj$set_id <- sample_info$set_id
    seurat_obj$batch_label <- sample_info$batch_label
    log("Sample metadata joined: ", paste(names(sample_info), collapse = ", "))
  } else {
    log("ERROR: GSM not found in sample_metadata.tsv")
  }
}

# === STEP 7: MEMORY AND FILE MEASUREMENT ===
log("--- STEP 7: Memory and file measurement ---")
if (!is.null(seurat_obj)) {
  obj_size <- object.size(seurat_obj)
  log("Seurat object size in memory: ", round(obj_size / 1e6, 2), " MB")
  log("Object dimensions: ", nrow(seurat_obj), " genes x ", ncol(seurat_obj), " cells")
  
  # Save RDS
  saveRDS(seurat_obj, output_rds)
  rds_size <- file.size(output_rds)
  log("RDS file size (compressed): ", round(rds_size / 1e6, 2), " MB")
  
  # Session memory
  gc_result <- gc()
  log("Session memory after construction: ", round(sum(gc_result[,2]) / 1e6, 2), " MB")
}

# === WRITE LOGS ===
log("--- PILOT COMPLETE ---")

# Write execution log
log_header <- c(
  "# Phase 05a Pilot Execution Report",
  "",
  paste0("**Date**: ", Sys.time()),
  paste0("**Seurat version**: ", as.character(packageVersion("Seurat"))),
  paste0("**Matrix version**: ", as.character(packageVersion("Matrix"))),
  paste0("**R version**: ", R.version.string),
  "",
  "## Execution Log",
  "",
  "```"
)
log_footer <- c("```", "")

writeLines(c(log_header, log_lines, log_footer), log_path)
cat("Execution log written to:", log_path, "\n")

# Write memory log
mem_lines <- c(
  "# Phase 05a Memory Profile",
  "",
  paste0("**Date**: ", Sys.time()),
  paste0("**Seurat version**: ", as.character(packageVersion("Seurat"))),
  "",
  paste0("Counts CSV file size (compressed): ", round(counts_file_size / 1e6, 2), " MB"),
  paste0("Metadata CSV file size (compressed): ", round(meta_csv_size / 1e6, 2), " MB"),
  paste0("Sparse matrix non-zero entries: ", nnzero(counts_mat)),
  paste0("Sparse matrix size in memory: ", round(object.size(counts_mat) / 1e6, 2), " MB")
)

if (!is.null(seurat_obj)) {
  mem_lines <- c(mem_lines,
    paste0("Seurat object size in memory: ", round(object.size(seurat_obj) / 1e6, 2), " MB"),
    paste0("Object dimensions: ", nrow(seurat_obj), " genes x ", ncol(seurat_obj), " cells"),
    paste0("RDS file size (compressed): ", round(file.size(output_rds) / 1e6, 2), " MB")
  )
}

writeLines(mem_lines, memory_log_path)
cat("Memory log written to:", memory_log_path, "\n")

# Print summary
cat("\n=== PILOT SUMMARY ===\n")
cat("Construction method:", construction_method, "\n")
cat("Seurat version used:", seurat_version, "\n")
cat("v5 result:", v5_result, "\n")
cat("v4 result:", v4_result, "\n")
cat("Barcode match:", barcode_match, "\n")
cat("NormalizeData check:", normalize_check, "\n")
cat("Object created:", !is.null(seurat_obj), "\n")
if (!is.null(seurat_obj)) {
  cat("Object size:", round(object.size(seurat_obj) / 1e6, 2), "MB\n")
  cat("Object dims:", nrow(seurat_obj), "x", ncol(seurat_obj), "\n")
}
