# -*- coding: utf-8 -*-
"""Build Supplementary Figure S2: DAG of the assumed causal structure (Methods 4.4)."""
import os

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyArrowPatch

OUT = os.path.dirname(os.path.abspath(__file__))

plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 10.5})

fig, ax = plt.subplots(figsize=(12.5, 7.0))
fig.subplots_adjust(left=0.02, right=0.98, top=0.97, bottom=0.16)
ax.set_xlim(0, 13)
ax.set_ylim(0, 7.2)
ax.axis("off")

BOX = dict(boxstyle="round,pad=0.38", fc="#eef2f7", ec="#1f4e79", lw=1.3)
BOX_D = dict(boxstyle="round,pad=0.38", fc="#fdf3e7", ec="#d95f02", lw=1.3, linestyle="--")
BOX_O = dict(boxstyle="round,pad=0.38", fc="#e8f0ec", ec="#1e7d4f", lw=1.3)


def node(x, y, text, style=BOX):
    ax.text(x, y, text, ha="center", va="center", fontsize=10.5, bbox=style, zorder=3)
    return (x, y)


def arrow(p, q, dashed=False, color="#444444", rad=0.0):
    a = FancyArrowPatch(p, q, arrowstyle="-|>", mutation_scale=13,
                        lw=1.2, color=color, linestyle="--" if dashed else "-",
                        connectionstyle=f"arc3,rad={rad}", zorder=2,
                        shrinkA=22, shrinkB=22)
    ax.add_patch(a)


# nodes
ses = node(1.5, 6.0, "SES\n(education, income,\nrace/ethnicity)")
age = node(1.3, 4.6, "Age")
sex = node(1.3, 3.0, "Sex")
smk = node(3.3, 1.0, "Smoking")
cmm = node(5.2, 5.0, "Cardiometabolic\nmultimorbidity\n(diabetes, hypertension,\nobesity)")
acc = node(7.0, 1.6, "Eye-care access\n& utilisation\n(insurance, eye\nexaminations)", BOX_D)
lens = node(8.6, 6.2, "Lens opacity\n(cataract)")
det = node(10.1, 2.4, "Detection &\ntreatment\nthreshold", BOX_D)
sur = node(11.8, 4.8, "History of\ncataract\nsurgery", BOX_O)

# confounding paths (solid)
arrow((2.1, 5.8), (4.3, 5.15))                     # SES -> CMM
arrow((1.75, 4.7), (4.2, 5.0))                     # Age -> CMM
arrow((1.75, 4.85), (8.0, 6.05), rad=0.10)         # Age -> lens opacity
arrow((1.75, 4.5), (11.3, 4.7), rad=-0.18)         # Age -> surgery (below CMM)
arrow((1.75, 3.15), (4.25, 4.75), rad=0.15)        # Sex -> CMM
arrow((1.75, 2.95), (11.3, 4.5), rad=-0.12)        # Sex -> surgery
arrow((3.6, 1.2), (4.7, 4.3), rad=0.15)            # Smoking -> CMM
arrow((3.7, 1.15), (8.1, 5.9), rad=-0.15)          # Smoking -> lens opacity

# exposure -> outcome paths (solid)
arrow((6.3, 5.35), (8.05, 6.05))                   # CMM -> lens opacity
arrow((9.6, 5.95), (11.45, 5.05))                  # lens opacity -> surgery

# ascertainment / uptake paths (dashed = sensitivity rungs M6-M7)
arrow((5.9, 4.3), (6.5, 2.35), dashed=True, color="#d95f02")    # CMM -> access
arrow((8.1, 1.7), (9.5, 2.3), dashed=True, color="#d95f02")     # access -> detection
arrow((10.5, 2.9), (11.5, 4.25), dashed=True, color="#d95f02")  # detection -> surgery
arrow((8.1, 1.85), (11.35, 4.4), dashed=True, color="#d95f02", rad=-0.15)  # access -> surgery

# legend (below the graph)
fig.text(0.02, 0.105, "Solid arrows: confounding paths (primary model adjusts age spline, sex, education, smoking; SES also reaches the outcome through access and disease onset).",
         fontsize=9.5, color="#222222")
fig.text(0.02, 0.065, "Dashed arrows: ascertainment / uptake paths (insurance, eye examinations \u2014 sensitivity rungs M6\u2013M7 only, never the primary model).",
         fontsize=9.5, color="#d95f02")
fig.text(0.02, 0.025, "Race/ethnicity and income enter as sensitivity rungs M4\u2013M5. The DAG reflects the assumptions stated in Methods 4.4 of the main text.",
         fontsize=9.5, color="#555555")

fig.savefig(os.path.join(OUT, "FigS2_v4_DAG.pdf"), bbox_inches="tight")
fig.savefig(os.path.join(OUT, "FigS2_v4_DAG.png"), dpi=220, bbox_inches="tight")
plt.close(fig)
print("done")
