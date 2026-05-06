library(dplyr)
library(tidyr)
library(readr)

base <- tryCatch(here::here(), error = function(e) getwd())

label_counts <- read_tsv(file.path(base, "docs/phase07_label_counts_by_sample.tsv"),
                         show_col_types = FALSE)

sample_meta <- read_tsv(file.path(base, "data/metadata/sample_metadata.tsv"),
                        show_col_types = FALSE)

treatment_to_condition <- function(trt) {
  case_when(trt == "Sham" ~ "Sham",
            trt == "D02"  ~ "Stroke",
            trt == "D14"  ~ "Stroke",
            TRUE ~ NA_character_)
}

treatment_to_timepoint <- function(trt) {
  case_when(trt == "Sham" ~ "Day 2",
            trt == "D02"  ~ "Day 2",
            trt == "D14"  ~ "Day 14",
            TRUE ~ NA_character_)
}

age_to_group <- function(age) {
  case_when(age %in% c("W8", "W9", "W10") ~ "young",
            age %in% c("M17", "M18", "M20") ~ "aged",
            TRUE ~ NA_character_)
}

mg_rows <- label_counts %>%
  filter(parent == "Mg", tissue == "brain")

mg_parent <- mg_rows %>%
  group_by(GSM, tissue, treatment, age, sex, Replicate) %>%
  summarise(mg_total_cells = sum(n_cells), .groups = "drop") %>%
  mutate(condition  = treatment_to_condition(treatment),
         time_point = treatment_to_timepoint(treatment),
         age_group  = age_to_group(age),
         replicate  = as.integer(gsub("replicate", "", Replicate))) %>%
  select(GSM, tissue, condition, time_point, age_group, sex, replicate,
         mg_total_cells) %>%
  arrange(age_group, condition, time_point, sex, replicate)

mg_subcluster <- mg_rows %>%
  select(GSM, tissue, treatment, age, sex, Replicate, sub.celltype, n_cells) %>%
  pivot_wider(names_from = sub.celltype,
              values_from = n_cells,
              values_fill = 0) %>%
  mutate(Mg1 = ifelse(!is.na(Mg1), Mg1, 0L),
         Mg2 = ifelse(!is.na(Mg2), Mg2, 0L),
         Mg3 = ifelse(!is.na(Mg3), Mg3, 0L),
         Mg4 = ifelse(!is.na(Mg4), Mg4, 0L),
         Mg5 = ifelse(!is.na(Mg5), Mg5, 0L),
         Mg6 = ifelse(!is.na(Mg6), Mg6, 0L),
         Mg7 = ifelse(!is.na(Mg7), Mg7, 0L),
         Mg8 = ifelse(!is.na(Mg8), Mg8, 0L),
         mg_total_cells = Mg1 + Mg2 + Mg3 + Mg4 + Mg5 + Mg6 + Mg7 + Mg8) %>%
  mutate(condition  = treatment_to_condition(treatment),
         time_point = treatment_to_timepoint(treatment),
         age_group  = age_to_group(age),
         replicate  = as.integer(gsub("replicate", "", Replicate))) %>%
  select(GSM, tissue, condition, time_point, age_group, sex, replicate,
         Mg1, Mg2, Mg3, Mg4, Mg5, Mg6, Mg7, Mg8, mg_total_cells) %>%
  arrange(age_group, condition, time_point, sex, replicate)

write_tsv(mg_parent,
         file.path(base, "docs/phase08_microglia_counts_by_sample.tsv"))
write_tsv(mg_subcluster,
         file.path(base, "docs/phase08_microglia_subcluster_counts_by_sample.tsv"))

comparisons <- tribble(
  ~comparison_id, ~comparison_label, ~phase04_status,
  1L, "Young brain Sham D02 vs Stroke D02", "approved",
  3L, "Young brain Stroke D02 vs Stroke D14", "approved",
  2L, "Young brain Sham D02 vs Stroke D14", "approved_with_caution",
  7L, "Aged brain Sham D02 vs Stroke D02 (male)", "descriptive_only",
  8L, "Aged brain Sham D02 vs Stroke D02 (female)", "descriptive_only",
  9L, "Aged brain Sham D02 vs Stroke D02 (pooled sex)", "descriptive_only",
  10L, "Aged brain Sham D02 (F) vs Stroke D14 (F)", "descriptive_only",
  11L, "Aged brain D02 vs D14 (pooled)", "descriptive_only",
  12L, "Aged vs Young brain (any condition)", "paper_reported_but_blocked_by_current_matrix"
)

mg_in_all <- rep("yes", nrow(comparisons))

mg_min <- mg_parent %>%
  filter(age_group == "young") %>%
  pull(mg_total_cells) %>%
  min()

mg_total_all <- sum(mg_parent$mg_total_cells)

comparison_cells <- c(
  sum(mg_parent$mg_total_cells[mg_parent$age_group == "young"]),
  sum(mg_parent$mg_total_cells[mg_parent$age_group == "young" &
                                 mg_parent$condition == "Stroke"]),
  sum(mg_parent$mg_total_cells[mg_parent$age_group == "young" &
                                 mg_parent$condition == "Sham"]) +
    sum(mg_parent$mg_total_cells[mg_parent$age_group == "young" &
                                   mg_parent$time_point == "Day 14"]),
  sum(c(329, 326)),
  sum(c(2385, 956, 170)),
  sum(c(329, 2385, 326, 956, 170)),
  sum(c(2385, 1804)),
  sum(c(326, 956, 170, 1804)),
  mg_total_all
)

feasibility_notes <- c(
  paste0("feasible_for_later_planning; raw-count-dependent methods blocked",
         " by matrix status; MAST/FindMarkers remain later method candidates",
         " requiring Phase 11 method review"),
  paste0("feasible_for_later_planning; raw-count-dependent methods blocked",
         " by matrix status; MAST/FindMarkers remain later method candidates",
         " requiring Phase 11 method review"),
  paste0("feasible_for_later_planning; caution from Phase 04",
         " (no time-matched Sham D14 baseline); raw-count-dependent methods",
         " blocked; MAST/FindMarkers remain later method candidates",
         " requiring Phase 11 method review"),
  "limitation_only; n=1 per group; replicate support inadequate for formal inference",
  "limitation_only; n=1 vs n=2; replicate support inadequate for formal inference",
  "limitation_only; sex-confounded; replicate support inadequate for formal inference",
  "limitation_only; n=1 per group; no time-matched Sham D14",
  "limitation_only; unbalanced 3 vs 1; sex-confounded",
  paste0("unresolved; Mg present but matrix blocks raw-count-dependent",
         " methods; could become feasible if raw counts obtained or",
         " method-supported alternative formally approved")
)

feasibility_tbl <- comparisons %>%
  mutate(mg_in_all_groups          = mg_in_all,
         mg_min_cells_per_sample    = c(rep(mg_min, 3), 326, 170, 170, 1804, 170, mg_min),
         mg_total_cells_comparison  = comparison_cells,
         feasibility_note           = feasibility_notes)

write_tsv(feasibility_tbl,
         file.path(base, "docs/phase08_feasible_microglia_comparisons.tsv"))

focus_status <- tribble(
  ~focus_hint,    ~status,                     ~evidence_summary, ~key_limitation,
  "microglia",    "feasible_for_later_planning",
  paste0("Paper-reported (Mg and Mg1-Mg8); metadata-detected in all 18",
         " brain samples; 24707 total cells; present in all required groups",
         " for Phase 04 approved comparisons #1 #3 and #2; all labels",
         " exact paper match"),
  paste0("Raw-count-dependent methods (pseudobulk edgeR/DESeq2) remain",
         " blocked by matrix status; MAST/FindMarkers remain later method",
         " candidates requiring Phase 11 method review and design validation;",
         " GSM7060821 has only 58 Mg cells (sparse subcluster representation);",
         " aged-brain comparisons are descriptive_only per Phase 04"),
  "astrocytes",   "limitation_only",
  paste0("Not detected in metadata labels; source-paper unsupported for",
         " focused analysis; FACS strategy targeted CD45hi leukocytes,",
         " microglia (CD45intCD11b+CX3CR1+), and EC (CD45-Ly6C+) only;",
         " astrocytes not among paper 13 brain clusters; searched all 18",
         " parent labels and 82 sub.celltype labels with no astrocyte-related",
         " match"),
  paste0("No astrocyte-focused analysis should proceed unless new validated",
         " external data or metadata evidence is introduced and a",
         " decision-log entry records the change"),
  "neurons",      "unsupported",
  paste0("Not detected in metadata labels; source-paper unsupported for",
         " focused analysis; same FACS limitation as astrocytes; Neu parent",
         " label stands for Neutrophils (not neurons); Neu1-Neu6 are",
         " neutrophil subclusters; searched all 82 sub.celltype labels",
         " with no neuron-related match"),
  paste0("No neuron-focused analysis should proceed; any use of Neu or",
         " Neu1-Neu6 in downstream phases must be documented as neutrophil",
         " analysis not neuron analysis")
)

write_tsv(focus_status,
         file.path(base, "docs/phase08_focus_hint_status.tsv"))

cat("Phase 08 tabular outputs written.\n")
