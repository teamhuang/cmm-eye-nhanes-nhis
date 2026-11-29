# -*- coding: utf-8 -*-
"""Build v3 Figure 1 (composition forest) and Figure 3 (robustness ladder).

All inputs are estimates already reported in the manuscript (Tables 2-5; Sections 2.2-2.5);
no data are re-analysed here. Style matches the existing v3 Figure 2 (bar chart).

Layout: row labels and OR annotations are drawn INSIDE each axes at the left/right
edges (extra x-range is reserved), so panels cannot collide.
"""
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D

OUT = os.path.dirname(os.path.abspath(__file__))

NAVY = "#1f4e79"
BLUE = "#2e6da4"
GREY = "#b0b7bd"
GREEN = "#1e7d4f"
ORANGE = "#d95f02"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 11,
    "axes.linewidth": 1.0,
})


def fmt_ci(orv, lo, hi):
    return f"{orv:.2f} ({lo:.2f}\u2013{hi:.2f})"


def forest_panel(ax, rows, xlim, xticks):
    n = len(rows)
    ax.set_xlim(*xlim)
    ax.set_ylim(n - 0.4, -0.8)
    ax.set_xscale("log")
    ax.set_xticks(xticks)
    ax.set_xticklabels([f"{t:g}" for t in xticks])
    ax.minorticks_off()
    ax.axvline(1.0, color="#888888", lw=0.9, ls="--", zorder=1)
    for s in ("top", "right", "left"):
        ax.spines[s].set_visible(False)
    ax.set_yticks([])
    ax.tick_params(axis="x", labelsize=10)

    x_left = xlim[0] * (xlim[1] / xlim[0]) ** 0.010   # just inside left edge
    x_right = xlim[1] * (xlim[0] / xlim[1]) ** 0.010  # just inside right edge

    for i, row in enumerate(rows):
        if row[0] == "header":
            if row[1]:
                ax.text(x_left, i, row[1], ha="left", va="center",
                        fontsize=10.5, fontweight="bold", color="#222222")
            continue
        _, label, orv, lo, hi, color, marker = row
        ax.text(x_left, i, label, ha="left", va="center", fontsize=10,
                fontweight="bold" if label.startswith(("CMM3", "Fixed", "Random")) else "normal")
        ax.plot([lo, hi], [i, i], color=color, lw=1.6, solid_capstyle="round", zorder=2)
        ax.plot([orv], [i], marker, color=color, markersize=6.5,
                markeredgewidth=1.2 if marker in "o" else 0,
                markerfacecolor=color if marker in "oD" else "none",
                markeredgecolor=color, zorder=3)
        ax.text(x_right, i, fmt_ci(orv, lo, hi), ha="right", va="center",
                fontsize=9.5, color="#333333")


def count_row(orv, lo, hi):
    return ("data", "CMM3, per condition", orv, lo, hi, NAVY, "D")


def adj_row(label, orv, lo, hi, dia):
    return ("data", label, orv, lo, hi, BLUE if dia else GREY, "o")


def sat_row(label, orv, lo, hi, dia):
    return ("data", "   " + label, orv, lo, hi, BLUE if dia else GREY, "o")


nhanes_rows = [
    ("header", "Count model"),
    count_row(1.19, 1.04, 1.36),
    ("header", "Mutually adjusted components"),
    adj_row("Diabetes (D)", 2.23, 1.72, 2.90, True),
    adj_row("Hypertension (H)", 0.97, 0.73, 1.28, False),
    adj_row("Obesity (O)", 0.88, 0.70, 1.12, False),
    ("header", "Saturated model vs no condition"),
    sat_row("Diabetes only", 2.50, 1.47, 4.26, True),
    sat_row("Hypertension only", 1.00, 0.70, 1.42, False),
    sat_row("Obesity only", 0.87, 0.63, 1.20, False),
    sat_row("Diabetes + hypertension", 1.82, 1.07, 3.11, True),
    sat_row("Diabetes + obesity", 1.99, 1.30, 3.04, True),
    sat_row("Hypertension + obesity", 0.88, 0.56, 1.37, False),
    sat_row("All three", 1.99, 1.08, 3.66, True),
]

nhis_rows = [
    ("header", "Count model"),
    count_row(1.35, 1.27, 1.43),
    ("header", "Mutually adjusted components"),
    adj_row("Diabetes (D)", 1.89, 1.65, 2.16, True),
    adj_row("Hypertension (H)", 1.25, 1.12, 1.40, False),
    adj_row("Obesity (O)", 1.09, 0.98, 1.22, False),
    ("header", "Saturated model vs no condition"),
    sat_row("Diabetes only", 1.58, 1.10, 2.28, True),
    sat_row("Hypertension only", 1.17, 1.02, 1.33, False),
    sat_row("Obesity only", 0.97, 0.79, 1.19, False),
    sat_row("Diabetes + hypertension", 2.27, 1.83, 2.83, True),
    sat_row("Diabetes + obesity", 1.68, 1.07, 2.64, True),
    sat_row("Hypertension + obesity", 1.33, 1.14, 1.56, False),
    sat_row("All three", 2.66, 2.16, 3.27, True),
]

pooled_rows = [
    ("header", "Pooled (descriptive, k = 2)"),
    ("data", "Fixed effect", 1.32, 1.25, 1.39, ORANGE, "D"),
    ("data", "Random effects\n(Hartung\u2013Knapp)", 1.28, 0.35, 4.76, ORANGE, "d"),
    ("header", "I\u00b2 = 66%"),
]

fig = plt.figure(figsize=(14.0, 5.8))
gs = fig.add_gridspec(1, 3, width_ratios=[1.0, 1.0, 0.62], wspace=0.22,
                      left=0.03, right=0.985, top=0.88, bottom=0.20)
ax_a = fig.add_subplot(gs[0, 0])
ax_b = fig.add_subplot(gs[0, 1])
ax_c = fig.add_subplot(gs[0, 2])

XMAIN = (0.115, 12.0)
forest_panel(ax_a, nhanes_rows, XMAIN, [0.5, 1, 2, 4])
forest_panel(ax_b, nhis_rows, XMAIN, [0.5, 1, 2, 4])
forest_panel(ax_c, pooled_rows, (0.13, 10.0), [0.5, 1, 2, 5])

ax_a.set_xlabel("Odds ratio (log scale)", fontsize=10.5)
ax_b.set_xlabel("Odds ratio (log scale)", fontsize=10.5)
ax_c.set_xlabel("Odds ratio (log scale)", fontsize=10.5)
ax_a.set_title("a   NHANES 2005\u20132008 (n = 6,031; 791 events)",
               loc="left", fontsize=11.5, fontweight="bold")
ax_b.set_title("b   NHIS 2023 (n = 17,613; 4,059 events)",
               loc="left", fontsize=11.5, fontweight="bold")
ax_c.set_title("c   CMM3, pooled", loc="left", fontsize=11.5, fontweight="bold")

handles = [
    Line2D([], [], marker="D", ls="", color=NAVY, markersize=6.5, label="Count model"),
    Line2D([], [], marker="o", ls="", color=BLUE, markersize=6.5, label="Diabetes-containing composition"),
    Line2D([], [], marker="o", ls="", color=GREY, markersize=6.5, label="Diabetes-free composition"),
    Line2D([], [], marker="D", ls="", color=ORANGE, markersize=6.5, label="Pooled (fixed / random)"),
]
fig.legend(handles=handles, loc="lower center", ncol=4, frameon=False,
           fontsize=9.5, bbox_to_anchor=(0.5, 0.015))

fig.savefig(os.path.join(OUT, "Fig1_v3_composition_forest.pdf"))
fig.savefig(os.path.join(OUT, "Fig1_v3_composition_forest.png"), dpi=220)
plt.close(fig)

# ---------------------------------------------------------------- Figure 3
rob_rows = [
    ("header", "NHANES 2005\u20132008 (n = 6,031 unless noted)"),
    ("data", "Measured hypertension (primary)", 1.19, 1.04, 1.36, "#1f4e79", "o"),
    ("data", "Self-told hypertension (BPQ020)", 1.24, 1.07, 1.43, "#1f4e79", "o"),
    ("data", "Treat-aware hypertension", 1.23, 1.06, 1.43, "#1f4e79", "o"),
    ("data", "Fully self-reported CMM3 (n = 5,844)", 1.27, 1.10, 1.48, "#1f4e79", "o"),
    ("data", "Age \u2265 45 restriction (n = 5,235)", 1.18, 1.03, 1.36, "#1f4e79", "o"),
    ("data", "IPW completion weighting", 1.18, 1.03, 1.36, "#1f4e79", "o"),
    ("header", "NHIS 2023 (n = 17,613)"),
    ("data", "Surgery history (primary)", 1.35, 1.27, 1.43, GREEN, "o"),
    ("data", "Composite outcome (diagnosis or surgery)", 1.40, 1.33, 1.47, GREEN, "o"),
]

fig2 = plt.figure(figsize=(9.2, 4.8))
ax = fig2.add_axes([0.03, 0.16, 0.94, 0.72])
forest_panel(ax, rob_rows, (0.82, 2.1), [1.0, 1.1, 1.2, 1.3, 1.4, 1.5])
ax.set_xlabel("CMM3 \u2192 cataract-surgery history, odds ratio (log scale)", fontsize=10.5)
ax.set_title("Ascertainment, selection and outcome robustness (post hoc exploratory)",
             loc="left", fontsize=11.5, fontweight="bold")

fig2.savefig(os.path.join(OUT, "Fig3_v3_robustness_ladder.pdf"))
fig2.savefig(os.path.join(OUT, "Fig3_v3_robustness_ladder.png"), dpi=220)
plt.close(fig2)

print("done")
