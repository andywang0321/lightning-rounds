"""Tournament figures for the report and appendix."""

import matplotlib.pyplot as plt
import numpy as np

from lightning_rounds.plotstyle import (
    CURRENT,
    FAMILY_COLOURS,
    HIGHLIGHT,
    INK,
    MUTED,
    SHORT,
    family,
    read_rows,
    save,
    style,
)


def figure_tournament() -> None:
    style()
    rows = [
        row for row in read_rows("tournament_summary.csv") if row["scenario"] == "pools"
    ]
    rows.sort(key=lambda row: float(row["p50_hours"]))
    structure = read_rows("structure.csv")

    fig, (left, right) = plt.subplots(
        1, 2, figsize=(7.2, 3.0), gridspec_kw={"width_ratios": [1.0, 0.95]}
    )
    y = np.arange(len(rows))
    p50 = np.array([float(row["p50_hours"]) for row in rows])
    p90 = np.array([float(row["p90_hours"]) for row in rows])
    colors = [
        CURRENT if row["format"] == "1x25sd" else FAMILY_COLOURS[family(row["format"])]
        for row in rows
    ]
    left.hlines(y, p50, p90, color=colors, linewidth=2.0, alpha=0.45)
    left.scatter(p50, y, color=colors, s=38, zorder=3)
    left.scatter(p90, y, color=colors, s=16, zorder=3, marker="|", linewidths=1.6)
    left.axvline(3.5, color=INK, linestyle=(0, (3, 3)), linewidth=1.0, alpha=0.6)
    left.text(
        3.52, len(rows) - 0.4, "3.5 h hall booking", fontsize=7.2, color=INK, va="top"
    )
    left.set_yticks(y, [SHORT[row["format"]] for row in rows])
    left.set_xlim(0, 7.6)
    left.set_xlabel("tournament hours (median dot, P90 tick)")
    left.set_title("24 players, four pools of six, four courts", loc="left")
    left.grid(axis="y", visible=False)

    pool_sizes = np.array([int(row["players_per_pool"]) for row in structure])
    hours = np.array([float(row["p50_hours"]) for row in structure])
    matches = np.array([int(row["matches"]) for row in structure])
    bars = right.bar(
        np.arange(len(pool_sizes)),
        hours,
        color=[
            FAMILY_COLOURS["best-of-3"] if size >= 6 else HIGHLIGHT
            for size in pool_sizes
        ],
        alpha=0.85,
        width=0.62,
    )
    for bar, hour, match in zip(bars, hours, matches, strict=True):
        right.text(
            bar.get_x() + bar.get_width() / 2,
            hour + 0.45,
            f"{hour:.1f} h\n{match} matches",
            ha="center",
            va="bottom",
            fontsize=6.8,
            color=INK,
        )
    right.set_xticks(np.arange(len(pool_sizes)), [f"{size}" for size in pool_sizes])
    right.set_xlabel("players per round-robin pool")
    right.set_ylabel("tournament hours (median)")
    right.set_title("Pool size is the bigger lever (3×11–15)", loc="left")
    right.set_ylim(0, 23)
    right.grid(axis="x", visible=False)
    fig.tight_layout(pad=1.0)
    save(fig, "fig_tournament.png")


def figure_proposal() -> None:
    """Plain-language version of the tournament result for the organizer proposal."""
    style()
    rows = [
        row for row in read_rows("tournament_summary.csv") if row["scenario"] == "pools"
    ]
    chosen = ["1x25sd", "3x11d", "3x9d", "3x7d", "1x21d", "3x15d"]
    by_key = {row["format"]: row for row in rows}
    rows = [by_key[key] for key in chosen]
    labels = {
        "1x25sd": "Current: one set to 25, sudden death",
        "3x11d": "Proposed: three sets of 11, deuce to 15",
        "3x9d": "Alternative: three sets of 9, deuce to 13",
        "3x7d": "Alternative: three sets of 7, deuce to 11",
        "1x21d": "Alternative: one set to 21, deuce to 30",
        "3x15d": "Alternative: three sets of 15, deuce to 21",
    }
    colours = {
        "1x25sd": CURRENT,
        "3x11d": HIGHLIGHT,
        "3x9d": "#5aa9c9",
        "3x7d": "#8fc3d8",
        "1x21d": "#e8a07e",
        "3x15d": "#b9a7c9",
    }
    fig, ax = plt.subplots(figsize=(7.2, 3.0))
    y = np.arange(len(rows))
    p50 = np.array([float(row["p50_hours"]) for row in rows])
    p90 = np.array([float(row["p90_hours"]) for row in rows])
    ax.hlines(
        y,
        p50,
        p90,
        color=[colours[row["format"]] for row in rows],
        linewidth=2.2,
        alpha=0.35,
    )
    bars = ax.barh(
        y,
        p50,
        color=[colours[row["format"]] for row in rows],
        height=0.58,
        alpha=0.95,
        edgecolor="white",
        linewidth=0.8,
    )
    for bar, row in zip(bars, rows, strict=True):
        ax.text(
            float(row["p50_hours"]) + 0.08,
            bar.get_y() + bar.get_height() / 2,
            f"{float(row['p50_hours']):.1f} h",
            va="center",
            fontsize=8.6,
            color=INK,
            fontweight="semibold",
        )
    ax.set_yticks(y, [labels[row["format"]] for row in rows])
    ax.invert_yaxis()
    ax.set_xlim(0, 6.2)
    ax.set_xlabel("time to finish a 24-player evening (hours)")
    ax.set_title(
        "A typical evening is the same length as now", loc="left", fontsize=11.5, pad=18
    )
    ax.text(
        0.0,
        1.0,
        "Four courts, four pools of six; bars are medians, thin lines are slow evenings (1 in 10).",
        transform=ax.transAxes,
        fontsize=7.6,
        color=MUTED,
        va="bottom",
    )
    ax.grid(axis="y", visible=False)
    fig.tight_layout(pad=0.8)
    save(fig, "fig_proposal.png")
