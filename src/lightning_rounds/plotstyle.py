"""Shared plot styling for the report figures."""

import csv
from pathlib import Path

import matplotlib.pyplot as plt
import seaborn as sns

from lightning_rounds.formats import get_format

ROOT = Path(__file__).resolve().parents[2]
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"

INK = "#1c2b3a"
MUTED = "#7a8a99"
GRID = "#dde3e8"
FAMILY_COLOURS = {
    "best-of-1": "#E4572E",
    "best-of-3": "#2E86AB",
    "best-of-5": "#6C5B7B",
}
HIGHLIGHT = "#1B998B"
CURRENT = "#C0392B"

SHORT = {
    "3x21d": "3×21–30",
    "3x15d": "3×15–21",
    "3x11d": "3×11–15",
    "3x11sd": "3×11 sudden death",
    "3x9d": "3×9–13",
    "3x7d": "3×7–11",
    "5x7sd": "5×7 sudden death",
    "1x21d": "1×21–30",
    "1x25sd": "1×25 sudden death",
    "5x11d": "5×11–15",
}


def style() -> None:
    sns.set_theme(
        style="whitegrid",
        context="paper",
        font="Avenir Next",
        rc={
            "axes.edgecolor": INK,
            "axes.labelcolor": INK,
            "text.color": INK,
            "xtick.color": INK,
            "ytick.color": INK,
            "grid.color": GRID,
            "grid.linewidth": 0.7,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.titleweight": "semibold",
            "axes.titlesize": 10.5,
            "axes.labelsize": 9.5,
            "xtick.labelsize": 8.5,
            "ytick.labelsize": 8.5,
            "legend.fontsize": 8.5,
            "figure.dpi": 140,
        },
    )


def read_rows(name: str) -> list[dict[str, str]]:
    with (RESULTS / name).open(newline="", encoding="utf-8") as handle:
        return list(csv.DictReader(handle))


def family(key: str) -> str:
    return get_format(key).family


def save(fig: plt.Figure, name: str) -> None:
    fig.savefig(FIGURES / name, dpi=300, bbox_inches="tight", facecolor="white")
    plt.close(fig)
