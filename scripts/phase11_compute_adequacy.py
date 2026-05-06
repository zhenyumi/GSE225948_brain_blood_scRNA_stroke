#!/usr/bin/env python3
"""Phase 11: Compute per-comparison × parent adequacy tiers."""
import csv
from collections import defaultdict

INPUT = "docs/phase07_label_counts_by_sample.tsv"
OUTPUT = "docs/phase11_comparison_adequacy.tsv"

# --- 1. Read TSV and aggregate n_cells by GSM + parent ---
agg = defaultdict(lambda: defaultdict(int))  # agg[gsm][parent] = sum n_cells
with open(INPUT) as f:
    reader = csv.DictReader(f, delimiter="\t")
    for row in reader:
        gsm = row["GSM"]
        parent = row["parent"]
        n = int(row["n_cells"])
        agg[gsm][parent] += n

# --- 2. Define comparison groups ---
young_brain_sham  = ["GSM7060815","GSM7060816","GSM7060817","GSM7060818"]
young_brain_d02   = ["GSM7060819","GSM7060820","GSM7060821","GSM7060822"]
young_brain_d14   = ["GSM7060823","GSM7060824","GSM7060825","GSM7060826"]

young_blood_sham  = ["GSM7060833","GSM7060834","GSM7060835","GSM7060836"]
young_blood_d02   = ["GSM7060837","GSM7060838","GSM7060839","GSM7060840"]
young_blood_d14   = ["GSM7060841","GSM7060842","GSM7060843"]

# --- 3. Define comparisons ---
comparisons = [
    ("brain_ShamD02_vs_StrokeD02",  "brain", young_brain_sham, young_brain_d02),
    ("brain_ShamD02_vs_StrokeD14",  "brain", young_brain_sham, young_brain_d14),
    ("brain_StrokeD02_vs_StrokeD14","brain", young_brain_d02,  young_brain_d14),
    ("blood_ShamD02_vs_StrokeD02",  "PB",    young_blood_sham, young_blood_d02),
    ("blood_ShamD02_vs_StrokeD14",  "PB",    young_blood_sham, young_blood_d14),
    ("blood_StrokeD02_vs_StrokeD14","PB",    young_blood_d02,  young_blood_d14),
]

# --- 4. Tissue compatibility ---
brain_only = {"Mg","MdC","EC","Epi","Gran","BAM","MC","MaC","OD"}
blood_only = {"Neu","Mo","Eos.Bas","pre","UC"}
shared     = {"Bc","DC","NK","Tc"}

all_parents = sorted(brain_only | blood_only | shared)

# --- 5. Compute adequacy per comparison × parent ---
rows = []
for comp_id, tissue, group1_gsms, group2_gsms in comparisons:
    for parent in all_parents:
        # tissue compatibility filter
        if tissue == "brain" and parent in blood_only:
            continue
        if tissue == "PB" and parent in brain_only:
            continue

        # cells per sample in each arm
        g1_cells = [agg[g].get(parent, 0) for g in group1_gsms]
        g2_cells = [agg[g].get(parent, 0) for g in group2_gsms]

        n_cells_g1 = sum(g1_cells)
        n_cells_g2 = sum(g2_cells)
        n_samples_g1 = sum(1 for c in g1_cells if c > 0)
        n_samples_g2 = sum(1 for c in g2_cells if c > 0)
        min_per_sample_g1 = min(g1_cells) if g1_cells else 0
        min_per_sample_g2 = min(g2_cells) if g2_cells else 0

        # adequacy tier
        # Block: either arm < 10 cells OR < 2 samples with label
        blocked = (n_cells_g1 < 10 or n_cells_g2 < 10 or
                   n_samples_g1 < 2 or n_samples_g2 < 2)
        # Warning: either arm < 50 cells OR exactly 2 samples with label
        warning = (not blocked and
                   (n_cells_g1 < 50 or n_cells_g2 < 50 or
                    n_samples_g1 == 2 or n_samples_g2 == 2))
        if blocked:
            tier = "method_review_only"
        elif warning:
            tier = "approved_with_warnings"
        else:
            tier = "approved_for_phase11b"

        # Derive group labels from comparison_id
        parts = comp_id.split("_")
        g1_label = parts[1] if len(parts) > 1 else "g1"
        g2_label = parts[3] if len(parts) > 3 else "g2"

        rows.append({
            "comparison_id": comp_id,
            "tissue": tissue,
            "parent": parent,
            "group1": g1_label,
            "group2": g2_label,
            "n_cells_group1": n_cells_g1,
            "n_cells_group2": n_cells_g2,
            "n_samples_group1_with_label": n_samples_g1,
            "n_samples_group2_with_label": n_samples_g2,
            "min_cells_per_sample_group1": min_per_sample_g1,
            "min_cells_per_sample_group2": min_per_sample_g2,
            "adequacy_tier": tier,
        })

# --- 6. Write output TSV ---
fields = ["comparison_id","tissue","parent","group1","group2",
          "n_cells_group1","n_cells_group2",
          "n_samples_group1_with_label","n_samples_group2_with_label",
          "min_cells_per_sample_group1","min_cells_per_sample_group2",
          "adequacy_tier"]
with open(OUTPUT, "w", newline="") as f:
    w = csv.DictWriter(f, fieldnames=fields, delimiter="\t", extrasaction="ignore")
    w.writeheader()
    for r in rows:
        w.writerow(r)

# --- 7. Summary ---
tier_counts = defaultdict(int)
for r in rows:
    tier_counts[r["adequacy_tier"]] += 1

print(f"Total rows: {len(rows)}")
print(f"Output: {OUTPUT}")
print()
print("Adequacy tier summary:")
for tier in ["approved_for_phase11b","approved_with_warnings","method_review_only"]:
    print(f"  {tier}: {tier_counts.get(tier, 0)}")
print()

# Show rows by comparison
print(f"{'comparison_id':<35} {'tissue':<6} {'approved':<10} {'warnings':<10} {'blocked':<10}")
print("-" * 75)
for comp_id, tissue, _, _ in comparisons:
    a = sum(1 for r in rows if r["comparison_id"]==comp_id and r["adequacy_tier"]=="approved_for_phase11b")
    w = sum(1 for r in rows if r["comparison_id"]==comp_id and r["adequacy_tier"]=="approved_with_warnings")
    b = sum(1 for r in rows if r["comparison_id"]==comp_id and r["adequacy_tier"]=="method_review_only")
    print(f"{comp_id:<35} {tissue:<6} {a:<10} {w:<10} {b:<10}")
