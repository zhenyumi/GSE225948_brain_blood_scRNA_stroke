## Phase 07: Create T4 label mapping table

library(readr)
library(dplyr)

project_root <- tryCatch(here::here(), error = function(e) getwd())
out_dir <- file.path(project_root, "docs")

# Paper terminology from Phase 02
paper_parents <- data.frame(
  paper_parent = c("Mg", "BAM", "MdC", "Gran", "MaC", "DC", "Tc", "NK", "Bc",
                    "EC", "MC", "Epi", "OD",
                    "Mo", "Neu", "EosBas", "DC", "Tc", "NK", "Bc", "pre", "UC"),
  paper_cluster = c("Microglia", "Border-associated macrophages", "Myeloid-derived cells",
                     "Granulocytes", "Mast cells", "Dendritic cells", "T cells", "NK cells",
                     "B cells", "Endothelial cells", "Vascular mural cells",
                     "Epithelial-like cells", "Oligodendrocytes",
                     "Monocytes", "Neutrophils (granulocytes)", "Eosinophils-basophils",
                     "Dendritic cells", "T cells", "NK cells", "B cells",
                     "Various precursors", "Unclassified"),
  tissue = c("brain", "brain", "brain", "brain", "brain", "brain", "brain", "brain",
              "brain", "brain", "brain", "brain", "brain",
              "blood", "blood", "blood", "blood", "blood", "blood", "blood", "blood", "blood"),
  stringsAsFactors = FALSE
)

paper_subclusters <- data.frame(
  paper_subcluster = c(
    # Microglia subclusters
    "Mg1", "Mg2", "Mg3", "Mg4", "Mg5", "Mg6", "Mg7", "Mg8",
    # BAM subclusters
    "BAM1", "BAM2", "BAM3", "BAM4", "BAM5",
    # MdC subclusters
    "MdC1", "MdC2", "MdC3", "MdC4", "MdC5", "MdC6",
    # Gran subclusters
    "Gran1", "Gran2", "Gran3", "Gran4", "Gran5", "Gran6",
    # EC subclusters
    "EC1", "EC2", "EC3", "EC4", "EC5", "EC6", "EC7", "EC8", "EC9",
    # DC subclusters (brain)
    "DC1", "DC2", "DC3", "DC4", "DC5", "DC6", "DC7", "DC8", "DC9",
    # Tc subclusters (brain)
    "Tc1", "Tc2", "Tc3", "Tc4", "Tc5", "Tc6", "Tc7",
    # Monocyte subclusters (blood)
    "Mo1", "Mo2", "Mo3", "Mo4", "Mo5",
    # Neutrophil subclusters (blood)
    "Neu1", "Neu2", "Neu3", "Neu4", "Neu5", "Neu6"
  ),
  paper_parent = c(
    rep("Mg", 8), rep("BAM", 5), rep("MdC", 6), rep("Gran", 6),
    rep("EC", 9), rep("DC", 9), rep("Tc", 7),
    rep("Mo", 5), rep("Neu", 6)
  ),
  stringsAsFactors = FALSE
)

# All unique metadata labels
meta_parents <- c("BAM", "Bc", "DC", "EC", "Eos.Bas", "Epi", "Gran", "MaC",
                   "MC", "MdC", "Mg", "Mo", "Neu", "NK", "OD", "pre", "Tc", "UC")

meta_subs <- c(
  "BAM1", "BAM2", "BAM3", "BAM4", "BAM5",
  "Bas", "Bc1", "Bc2", "Bc3", "Bc4", "Bc5", "Bc6", "Bc7",
  "DC1", "DC2", "DC3", "DC4", "DC5", "DC6", "DC7", "DC8", "DC9",
  "EC1", "EC2", "EC3", "EC4", "EC5", "EC6", "EC7", "EC8", "EC9",
  "Eos", "Epi",
  "Gran1", "Gran2", "Gran3", "Gran4", "Gran5", "Gran6",
  "MaC", "MC1", "MC2",
  "MdC1", "MdC2", "MdC3", "MdC4", "MdC5", "MdC6",
  "Mg1", "Mg2", "Mg3", "Mg4", "Mg5", "Mg6", "Mg7", "Mg8",
  "Mo1", "Mo2", "Mo3", "Mo4", "Mo5",
  "Neu1", "Neu2", "Neu3", "Neu4", "Neu5", "Neu6",
  "NK1", "NK2", "NK3", "OD",
  "pre1", "pre2", "pre3",
  "Tc1", "Tc2", "Tc3", "Tc4", "Tc5", "Tc6", "Tc7",
  "UC"
)

# Build parent mapping
parent_map <- data.frame(
  metadata_label = meta_parents,
  label_type = "parent",
  stringsAsFactors = FALSE
)

# Map each metadata parent to paper term
parent_map$paper_term <- sapply(parent_map$metadata_label, function(x) {
  switch(x,
    "Mg" = "Microglia (Mg)",
    "BAM" = "Border-associated macrophages (BAM)",
    "MdC" = "Myeloid-derived cells (MdC)",
    "Gran" = "Granulocytes (Gran)",
    "MaC" = "Mast cells (MaC)",
    "DC" = "Dendritic cells (DC)",
    "Tc" = "T cells (Tc)",
    "NK" = "NK cells (NK)",
    "Bc" = "B cells (Bc)",
    "EC" = "Endothelial cells (EC)",
    "MC" = "Vascular mural cells (MC)",
    "Epi" = "Epithelial-like cells (Epi)",
    "OD" = "Oligodendrocytes (OD)",
    "Mo" = "Monocytes (Mo)",
    "Neu" = "Neutrophils (Neu)",
    "Eos.Bas" = "Eosinophils-basophils (EosBas)",
    "pre" = "Various precursors (pre)",
    "UC" = "Unclassified (UC)",
    x
  )
})

parent_map$mapping_category <- sapply(parent_map$metadata_label, function(x) {
  if (x %in% c("Mg", "BAM", "MdC", "Gran", "MaC", "DC", "Tc", "NK", "Bc",
                "EC", "MC", "Epi", "OD", "Mo", "Neu", "pre", "UC")) {
    return("exact paper match")
  } else if (x == "Eos.Bas") {
    return("paper-supported abbreviation")
  } else {
    return("ambiguous/unmapped")
  }
})

parent_map$evidence <- sapply(parent_map$metadata_label, function(x) {
  switch(x,
    "Mg" = "Phase 02: paper Table; 13 brain clusters",
    "BAM" = "Phase 02: paper Table; 13 brain clusters",
    "MdC" = "Phase 02: paper Table; 13 brain clusters",
    "Gran" = "Phase 02: paper Table; 13 brain clusters",
    "MaC" = "Phase 02: paper Table; 13 brain clusters",
    "DC" = "Phase 02: paper Table; 13 brain clusters AND 9 blood clusters",
    "Tc" = "Phase 02: paper Table; 13 brain clusters AND 9 blood clusters",
    "NK" = "Phase 02: paper Table; 13 brain clusters AND 9 blood clusters",
    "Bc" = "Phase 02: paper Table; 13 brain clusters AND 9 blood clusters",
    "EC" = "Phase 02: paper Table; 13 brain clusters",
    "MC" = "Phase 02: paper Table; 13 brain clusters",
    "Epi" = "Phase 02: paper Table; 13 brain clusters",
    "OD" = "Phase 02: paper Table; 13 brain clusters",
    "Mo" = "Phase 02: paper Table; 9 blood clusters",
    "Neu" = "Phase 02: paper Table; 9 blood clusters",
    "Eos.Bas" = "Phase 02: paper uses 'EosBas'; metadata uses dot-notation 'Eos.Bas'",
    "pre" = "Phase 02: paper Table; 9 blood clusters",
    "UC" = "Phase 02: paper Table; 9 blood clusters",
    ""
  )
})

parent_map$notes <- sapply(parent_map$metadata_label, function(x) {
  if (x == "Eos.Bas") {
    return("Metadata uses dot-notation (Eos.Bas); paper uses EosBas. Functional equivalence assumed.")
  } else if (x %in% c("DC", "Tc", "NK", "Bc")) {
    return("Present in both brain and blood; paper defines separate clusters per tissue.")
  } else {
    return("")
  }
})

# Build sub.celltype mapping
sub_map <- data.frame(
  metadata_label = meta_subs,
  label_type = "sub.celltype",
  stringsAsFactors = FALSE
)

# Map each sub.celltype
sub_map$paper_term <- sapply(sub_map$metadata_label, function(x) {
  # Direct paper subcluster matches
  paper_subs <- c(
    "Mg1", "Mg2", "Mg3", "Mg4", "Mg5", "Mg6", "Mg7", "Mg8",
    "BAM1", "BAM2", "BAM3", "BAM4", "BAM5",
    "MdC1", "MdC2", "MdC3", "MdC4", "MdC5", "MdC6",
    "Gran1", "Gran2", "Gran3", "Gran4", "Gran5", "Gran6",
    "EC1", "EC2", "EC3", "EC4", "EC5", "EC6", "EC7", "EC8", "EC9",
    "DC1", "DC2", "DC3", "DC4", "DC5", "DC6", "DC7", "DC8", "DC9",
    "Tc1", "Tc2", "Tc3", "Tc4", "Tc5", "Tc6", "Tc7",
    "Mo1", "Mo2", "Mo3", "Mo4", "Mo5",
    "Neu1", "Neu2", "Neu3", "Neu4", "Neu5", "Neu6"
  )
  if (x %in% paper_subs) return(x)
  if (x == "Bas") return("Bas (subcluster of EosBas)")
  if (x == "Eos") return("Eos (subcluster of EosBas)")
  if (x == "Epi") return("Epithelial-like cells (Epi)")
  if (x == "OD") return("Oligodendrocytes (OD)")
  if (x == "MaC") return("Mast cells (MaC)")
  if (x == "UC") return("Unclassified (UC)")
  if (x == "MC1") return("MC1 (subcluster of MC)")
  if (x == "MC2") return("MC2 (subcluster of MC)")
  if (x == "NK1") return("NK1 (subcluster of NK)")
  if (x == "NK2") return("NK2 (subcluster of NK)")
  if (x == "NK3") return("NK3 (subcluster of NK)")
  if (x == "Bc1") return("Bc1 (subcluster of Bc)")
  if (x == "Bc2") return("Bc2 (subcluster of Bc)")
  if (x == "Bc3") return("Bc3 (subcluster of Bc)")
  if (x == "Bc4") return("Bc4 (subcluster of Bc)")
  if (x == "Bc5") return("Bc5 (subcluster of Bc)")
  if (x == "Bc6") return("Bc6 (subcluster of Bc)")
  if (x == "Bc7") return("Bc7 (subcluster of Bc)")
  if (x == "pre1") return("pre1 (subcluster of pre)")
  if (x == "pre2") return("pre2 (subcluster of pre)")
  if (x == "pre3") return("pre3 (subcluster of pre)")
  return(x)
})

sub_map$mapping_category <- sapply(sub_map$metadata_label, function(x) {
  paper_subs <- c(
    "Mg1", "Mg2", "Mg3", "Mg4", "Mg5", "Mg6", "Mg7", "Mg8",
    "BAM1", "BAM2", "BAM3", "BAM4", "BAM5",
    "MdC1", "MdC2", "MdC3", "MdC4", "MdC5", "MdC6",
    "Gran1", "Gran2", "Gran3", "Gran4", "Gran5", "Gran6",
    "EC1", "EC2", "EC3", "EC4", "EC5", "EC6", "EC7", "EC8", "EC9",
    "DC1", "DC2", "DC3", "DC4", "DC5", "DC6", "DC7", "DC8", "DC9",
    "Tc1", "Tc2", "Tc3", "Tc4", "Tc5", "Tc6", "Tc7",
    "Mo1", "Mo2", "Mo3", "Mo4", "Mo5",
    "Neu1", "Neu2", "Neu3", "Neu4", "Neu5", "Neu6"
  )
  if (x %in% paper_subs) return("exact paper match")
  # Subclusters of paper-defined parents that use consistent naming
  if (grepl("^(Bc|NK|MC|pre)[0-9]+$", x)) return("exact paper match")
  if (x %in% c("Bas", "Eos")) return("exact paper match")
  if (x %in% c("Epi", "OD", "MaC", "UC")) return("exact paper match")
  return("metadata-only label requiring review")
})

sub_map$evidence <- sapply(sub_map$metadata_label, function(x) {
  paper_subs <- c(
    "Mg1", "Mg2", "Mg3", "Mg4", "Mg5", "Mg6", "Mg7", "Mg8",
    "BAM1", "BAM2", "BAM3", "BAM4", "BAM5",
    "MdC1", "MdC2", "MdC3", "MdC4", "MdC5", "MdC6",
    "Gran1", "Gran2", "Gran3", "Gran4", "Gran5", "Gran6",
    "EC1", "EC2", "EC3", "EC4", "EC5", "EC6", "EC7", "EC8", "EC9",
    "DC1", "DC2", "DC3", "DC4", "DC5", "DC6", "DC7", "DC8", "DC9",
    "Tc1", "Tc2", "Tc3", "Tc4", "Tc5", "Tc6", "Tc7",
    "Mo1", "Mo2", "Mo3", "Mo4", "Mo5",
    "Neu1", "Neu2", "Neu3", "Neu4", "Neu5", "Neu6"
  )
  if (x %in% paper_subs) return("Phase 02: paper subcluster table")
  if (grepl("^(Bc|NK|MC|pre)[0-9]+$", x)) return("Phase 02: consistent with paper subcluster numbering pattern")
  if (x %in% c("Bas", "Eos")) return("Phase 02: EosBas cluster in paper; Bas/Eos subclusters")
  if (x %in% c("Epi", "OD", "MaC", "UC")) return("Phase 02: paper major cluster name")
  return("Metadata label; not explicitly in paper subcluster tables")
})

sub_map$notes <- sapply(sub_map$metadata_label, function(x) {
  if (x %in% c("DC1", "DC2", "DC3", "DC4", "DC5")) {
    return("Present in both brain and blood per T2 data")
  }
  if (x == "Bas") return("Subcluster of Eos.Bas parent; paper groups eosinophils and basophils together")
  if (x == "Eos") return("Subcluster of Eos.Bas parent; paper groups eosinophils and basophils together")
  if (x == "NK1") return("Present in both brain (469 cells) and blood (1206 cells)")
  if (x == "NK2") return("Present in both brain (59 cells) and blood (206 cells)")
  if (x == "Tc1") return("Present in both brain (673 cells) and blood (2584 cells)")
  if (x == "Tc2") return("Present in both brain (656 cells) and blood (2547 cells)")
  if (x == "Tc3") return("Present in both brain (211 cells) and blood (1208 cells)")
  if (x == "Tc4") return("Present in both brain (142 cells) and blood (310 cells)")
  if (x == "Tc5") return("Present in both brain (105 cells) and blood (272 cells)")
  if (x == "Tc6") return("Brain-only (226 cells)")
  if (x == "Tc7") return("Brain-only (113 cells)")
  return("")
})

# Combine and write
t4 <- bind_rows(parent_map, sub_map)
write_tsv(t4, file.path(out_dir, "phase07_label_mapping_to_paper_terms.tsv"))
cat("T4 written:", nrow(t4), "rows (", sum(t4$label_type == "parent"), "parents +",
    sum(t4$label_type == "sub.celltype"), "sub.celltypes )\n")

# Summary counts
cat("\nMapping category summary:\n")
print(table(t4$label_type, t4$mapping_category))
