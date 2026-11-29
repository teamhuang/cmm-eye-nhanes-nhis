from pathlib import Path
import argparse

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.ticker import MultipleLocator
import pandas as pd

ROOT = Path(__file__).resolve().parents[1]
CELLS = ["none", "D", "H", "O", "DH", "DO", "HO", "DHO"]
LABELS = ["None", "D", "H", "O", "D+H", "D+O", "H+O", "D+H+O"]
NAVY = "#1f4e79"
GREY = "#a9b3bd"

plt.rcParams.update({
    "font.family": "DejaVu Sans",
    "font.size": 7.5,
    "axes.linewidth": 0.8,
    "pdf.fonttype": 42,
    "ps.fonttype": 42,
})


def input_path():
    local = ROOT / "analysis" / "output" / "v2t_std_cells_1000.csv"
    published = ROOT / "outputs" / "v2t_std_cells_1000.csv"
    return local if local.exists() else published


def draw_panel(ax, rows, title, panel, ymax):
    values = rows.set_index("cell").loc[CELLS]
    x = list(range(len(CELLS)))
    colors = [NAVY if "D" in cell else GREY for cell in CELLS]
    ax.bar(x, values["std_prev_pct"], width=0.72, color=colors,
           yerr=[values["std_prev_pct"] - values["lo"],
                 values["hi"] - values["std_prev_pct"]],
           error_kw={"ecolor": "#222222", "elinewidth": 0.9,
                     "capsize": 2.5, "capthick": 0.9}, zorder=3)
    ax.set_xlim(-0.6, 7.6)
    ax.set_ylim(0, ymax)
    ax.set_xticks(x)
    ax.set_xticklabels(LABELS)
    ax.yaxis.set_major_locator(MultipleLocator(10))
    ax.set_xlabel("Cardiometabolic composition", labelpad=5, fontsize=8)
    ax.set_title(title, fontsize=8.5, pad=14)
    ax.text(0.0, 1.035, panel, transform=ax.transAxes,
            fontsize=9, fontweight="bold", va="bottom")
    ax.grid(axis="y", color="#dedede", linewidth=0.6, zorder=0)
    ax.set_axisbelow(True)
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    ax.tick_params(axis="both", length=3, pad=3)

    for first, last, label in [(1, 2, "count 1"), (3, 5, "count 2")]:
        ax.plot([first, first, last, last], [0.955, 0.982, 0.982, 0.955],
                transform=ax.get_xaxis_transform(), color="#333333",
                linewidth=0.7, clip_on=False)
        ax.text((first + last) / 2, 0.995, label,
                transform=ax.get_xaxis_transform(), ha="center", va="bottom",
                fontsize=7, color="#333333")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--output-dir", type=Path, default=Path(__file__).resolve().parent)
    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)

    data = pd.read_csv(input_path())
    fig, axes = plt.subplots(1, 2, figsize=(7.27, 3.745))
    fig.subplots_adjust(left=0.07, right=0.988, top=0.84, bottom=0.21, wspace=0.15)

    draw_panel(axes[0], data[data["tag"] == "nhanes_cataract"],
               "NHANES 2005–2008", "a", 45)
    axes[0].set_ylabel("Standardised prevalence of cataract surgery (%)", labelpad=5, fontsize=8)
    draw_panel(axes[1], data[data["tag"] == "nhis_cataract"],
               "NHIS 2023", "b", 30)

    handles = [
        Line2D([], [], marker="s", linestyle="", color=GREY, markersize=7,
               label="Diabetes-free"),
        Line2D([], [], marker="s", linestyle="", color=NAVY, markersize=7,
               label="Diabetes-containing"),
    ]
    fig.legend(handles=handles, loc="lower center", ncol=2, frameon=False,
               bbox_to_anchor=(0.5, 0.015), fontsize=8, handletextpad=0.5,
               columnspacing=1.5)

    stem = args.output_dir / "Fig2_v3_standardised_prevalence"
    fig.savefig(stem.with_suffix(".pdf"))
    fig.savefig(stem.with_suffix(".png"), dpi=600)
    plt.close(fig)


if __name__ == "__main__":
    main()
