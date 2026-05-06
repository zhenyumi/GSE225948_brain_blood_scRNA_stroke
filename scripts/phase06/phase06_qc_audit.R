## Phase 06: QC Audit — Read QC columns from all 29 metadata files
## and compute per-sample summary statistics.
##
## No expression/count matrices are read. No filtering. No thresholds.
## No Seurat operations. No downstream analysis.

options(warn = 1)

base_dir <- tryCatch(here::here(), error = function(e) getwd())
meta_dir <- file.path(base_dir, "data", "processed_geo")
out_dir  <- file.path(base_dir, "docs")

meta_files <- sort(list.files(meta_dir, pattern = "_metadata\\.csv\\.gz$", full.names = TRUE))
cat("Found", length(meta_files), "metadata files\n")

## ---- Helper: compute distribution summary ----
dist_summary <- function(x) {
  x <- x[!is.na(x)]
  if (length(x) == 0) return(data.frame(
    n = 0L, n_NA = 0L,
    min = NA_real_, Q1 = NA_real_, median = NA_real_,
    mean = NA_real_, Q3 = NA_real_, max = NA_real_,
    is_integer_like = NA, stringsAsFactors = FALSE
  ))
  q <- quantile(x, probs = c(0, 0.25, 0.5, 0.75, 1), names = FALSE)
  int_like <- all(x == floor(x))
  data.frame(
    n = length(x), n_NA = sum(is.na(x)),
    min = q[1], Q1 = q[2], median = q[3], mean = mean(x), Q3 = q[4], max = q[5],
    is_integer_like = int_like,
    stringsAsFactors = FALSE
  )
}

## ---- Collect per-sample summaries ----
results <- list()
header_check <- list()

for (i in seq_along(meta_files)) {
  f <- meta_files[i]
  gsm <- sub("_.*", "", basename(f))
  dat <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)

  hdr <- paste(names(dat), collapse = "|")
  header_check[[gsm]] <- data.frame(gsm = gsm, ncol = ncol(dat), header = hdr, stringsAsFactors = FALSE)

  nc <- dist_summary(dat$nCount_RNA)
  nf <- dist_summary(dat$nFeature_RNA)
  pm <- dist_summary(dat$percent.mt)

  results[[gsm]] <- data.frame(
    gsm = gsm,
    file = basename(f),
    n_cells = nrow(dat),
    # nCount_RNA
    nc_n = nc$n, nc_min = nc$min, nc_Q1 = nc$Q1, nc_median = nc$median,
    nc_mean = nc$mean, nc_Q3 = nc$Q3, nc_max = nc$max,
    # nFeature_RNA
    nf_n = nf$n, nf_min = nf$min, nf_Q1 = nf$Q1, nf_median = nf$median,
    nf_mean = nf$mean, nf_Q3 = nf$Q3, nf_max = nf$max, nf_integer_like = nf$is_integer_like,
    # percent.mt
    pm_n = pm$n, pm_min = pm$min, pm_Q1 = pm$Q1, pm_median = pm$median,
    pm_mean = pm$mean, pm_Q3 = pm$Q3, pm_max = pm$max,
    stringsAsFactors = FALSE
  )
}

## ---- Header consistency check ----
hdr_df <- do.call(rbind, header_check)
ref_header <- hdr_df$header[1]
hdr_consistent <- all(hdr_df$header == ref_header)

cat("\n=== HEADER CONSISTENCY ===\n")
cat("All 29 files identical header:", hdr_consistent, "\n")
cat("Reference header:\n", ref_header, "\n")
if (!hdr_consistent) {
  mismatches <- hdr_df[hdr_df$header != ref_header, ]
  cat("\nMISMATCHED FILES:\n")
  print(mismatches)
}

## ---- Summary table ----
summary_df <- do.call(rbind, results)
rownames(summary_df) <- NULL

## ---- Print full summary ----
cat("\n=== PER-SAMPLE QC SUMMARY ===\n")
print(summary_df, digits = 4)

## ---- Aggregate statistics ----
cat("\n=== AGGREGATE STATISTICS ACROSS ALL 29 SAMPLES ===\n")
cat("Total cells:", sum(summary_df$n_cells), "\n")
cat("Cells per sample: min=", min(summary_df$n_cells),
    " median=", median(summary_df$n_cells),
    " max=", max(summary_df$n_cells), "\n")

cat("\nnCount_RNA (across all samples):\n")
cat("  min of mins:", min(summary_df$nc_min, na.rm=TRUE), "\n")
cat("  max of maxs:", max(summary_df$nc_max, na.rm=TRUE), "\n")
cat("  median of medians:", median(summary_df$nc_median, na.rm=TRUE), "\n")
cat("  mean of means:", mean(summary_df$nc_mean, na.rm=TRUE), "\n")

cat("\nnFeature_RNA (across all samples):\n")
cat("  min of mins:", min(summary_df$nf_min, na.rm=TRUE), "\n")
cat("  max of maxs:", max(summary_df$nf_max, na.rm=TRUE), "\n")
cat("  median of medians:", median(summary_df$nf_median, na.rm=TRUE), "\n")
cat("  mean of means:", mean(summary_df$nf_mean, na.rm=TRUE), "\n")
cat("  all integer-like:", all(summary_df$nf_integer_like), "\n")
cat("  any non-integer:", any(!summary_df$nf_integer_like), "\n")

cat("\npercent.mt (across all samples):\n")
cat("  min of mins:", min(summary_df$pm_min, na.rm=TRUE), "\n")
cat("  max of maxs:", max(summary_df$pm_max, na.rm=TRUE), "\n")
cat("  median of medians:", median(summary_df$pm_median, na.rm=TRUE), "\n")

## ---- nCount_RNA float check (first 3 files) ----
cat("\n=== nCount_RNA FLOAT CHECK (first 3 files) ===\n")
for (i in 1:3) {
  f <- meta_files[i]
  dat <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)
  vals <- dat$nCount_RNA
  cat(basename(f), ": first 5 values =", paste(head(vals, 5), collapse = ", "),
      "; any non-integer =", any(vals != floor(vals), na.rm = TRUE),
      "; sample has NAs =", any(is.na(vals)), "\n")
}

## ---- nFeature_RNA float check (first 3 files) ----
cat("\n=== nFeature_RNA FLOAT CHECK (first 3 files) ===\n")
for (i in 1:3) {
  f <- meta_files[i]
  dat <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)
  vals <- dat$nFeature_RNA
  cat(basename(f), ": first 5 values =", paste(head(vals, 5), collapse = ", "),
      "; any non-integer =", any(vals != floor(vals), na.rm = TRUE),
      "; sample has NAs =", any(is.na(vals)), "\n")
}

## ---- percent.mt float check (first 3 files) ----
cat("\n=== percent.mt FLOAT CHECK (first 3 files) ===\n")
for (i in 1:3) {
  f <- meta_files[i]
  dat <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)
  vals <- dat$percent.mt
  cat(basename(f), ": first 5 values =", paste(head(vals, 5), collapse = ", "),
      "; any non-integer =", any(vals != floor(vals), na.rm = TRUE),
      "; sample has NAs =", any(is.na(vals)), "\n")
}

## ---- Unique Sample_description values ----
cat("\n=== UNIQUE Sample_description VALUES ===\n")
all_sdesc <- character()
for (f in meta_files) {
  dat <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)
  all_sdesc <- c(all_sdesc, unique(dat$Sample_description))
}
cat(sort(unique(all_sdesc)), sep = "\n")

## ---- Unique sub.celltype values ----
cat("\n=== UNIQUE sub.celltype VALUES ===\n")
all_sct <- character()
for (f in meta_files) {
  dat <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)
  all_sct <- c(all_sct, unique(dat$sub.celltype))
}
cat(sort(unique(all_sct)), sep = "\n")

## ---- Unique parent values ----
cat("\n=== UNIQUE parent VALUES ===\n")
all_parent <- character()
for (f in meta_files) {
  dat <- read.csv(f, stringsAsFactors = FALSE, check.names = FALSE)
  all_parent <- c(all_parent, unique(dat$parent))
}
cat(sort(unique(all_parent)), sep = "\n")

## ---- Write TSV output ----
tsv_path <- file.path(out_dir, "phase06_qc_summary.tsv")
write.table(summary_df, file = tsv_path, sep = "\t", row.names = FALSE, quote = FALSE)
cat("\nWrote summary to:", tsv_path, "\n")

cat("\nPhase 06 QC audit script completed.\n")
