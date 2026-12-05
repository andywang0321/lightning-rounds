"""Exhibits for the MBB-style client deck.

Run: `uv run python -m lightning_rounds.deck_figures` (after `lightning_rounds`).
"""

import matplotlib.pyplot as plt

from lightning_rounds.plotstyle import (
    CURRENT,
    HIGHLIGHT,
    INK,
    MUTED,
    RESULTS,
    read_rows,
    save,
    style,
)

WHITE = "#ffffff"
LIGHT = "#eef4f5"


def _deck_style() -> None:
    style()
    plt.rcParams.update(
        {
            "axes.titlesize": 12.5,
            "axes.labelsize": 11.5,
            "xtick.labelsize": 10.5,
            "ytick.labelsize": 11.5,
            "figure.dpi": 160,
        }
    )


def figure_diagnosis() -> None:
    """Slide 3: current 25-point sudden death vs the standard 21-point game."""
    _deck_style()
    fig, ax = plt.subplots(figsize=(7.0, 3.2))
    labels = ["Standard 21-point game\n(with deuce)", "Current 25-point\nsudden death"]
    values = [12.2, 14.3]
    colours = [MUTED, CURRENT]
    bars = ax.barh([0, 1], values, color=colours, height=0.52, edgecolor="white")
    for bar, value in zip(bars, values, strict=True):
        ax.text(
            value + 0.22,
            bar.get_y() + bar.get_height() / 2,
            f"{value:.1f} min",
            va="center",
            fontsize=12,
            color=INK,
            fontweight="semibold",
        )
    ax.set_yticks([0, 1], labels)
    ax.invert_yaxis()
    ax.set_xlim(0, 16.5)
    ax.set_xlabel("typical minutes per match")
    ax.grid(axis="y", visible=False)
    ax.axvline(12.2, color=MUTED, linewidth=0.8, linestyle=(0, (2, 2)), alpha=0.6)
    fig.tight_layout(pad=0.4)
    save(fig, "deck_diagnosis.png")


def figure_deuce_cost() -> None:
    """Slide 4: the share of match length added by restoring deuce."""
    _deck_style()
    fig, ax = plt.subplots(figsize=(7.0, 3.0))
    labels = ["3×11 to 15", "1×21 to 30"]
    added = [2.8, 0.8]
    bars = ax.barh([0, 1], added, color=HIGHLIGHT, height=0.5, edgecolor="white")
    for bar, value in zip(bars, added, strict=True):
        ax.text(
            value + 0.08,
            bar.get_y() + bar.get_height() / 2,
            f"+{value:.1f}%",
            va="center",
            fontsize=12,
            color=HIGHLIGHT,
            fontweight="semibold",
        )
    ax.set_yticks([0, 1], labels)
    ax.invert_yaxis()
    ax.set_xlim(0, 4.0)
    ax.set_xlabel("extra rallies when deuce is restored (% of match)")
    ax.grid(axis="y", visible=False)
    ax.text(
        0.99,
        0.04,
        "Deuce costs less than 3% of match length",
        transform=ax.transAxes,
        ha="right",
        fontsize=9.5,
        color=MUTED,
    )
    fig.tight_layout(pad=0.4)
    save(fig, "deck_deuce_cost.png")


def figure_recommendation() -> None:
    """Slide 5: tournament evening length, current vs proposed, with P90 tails."""
    _deck_style()
    rows = {
        "1x25sd": ("Current\n1×25 sudden death", CURRENT),
        "3x11d": ("Proposed\n3×11 to 15", HIGHLIGHT),
    }
    labels = [value[0] for value in rows.values()]
    p50 = [3.66, 3.76]
    p90 = [3.77, 3.97]
    colours = [value[1] for value in rows.values()]
    fig, ax = plt.subplots(figsize=(7.0, 3.2))
    ax.barh([0, 1], p50, color=colours, height=0.5, edgecolor="white")
    ax.hlines([0, 1], p50, p90, color=colours, linewidth=2.0, alpha=0.35)
    ax.scatter(p90, [0, 1], color=colours, s=26, marker="|", linewidths=2.0, zorder=4)
    for index, value in enumerate(p50):
        ax.text(
            max(value, p90[index]) + 0.1,
            index,
            f"{value:.1f} h",
            va="center",
            fontsize=12,
            color=INK,
            fontweight="semibold",
        )
    ax.set_yticks([0, 1], labels)
    ax.invert_yaxis()
    ax.set_xlim(0, 5.0)
    ax.set_xlabel("hours to finish a 24-player evening")
    ax.grid(axis="y", visible=False)
    fig.tight_layout(pad=0.4)
    save(fig, "deck_recommendation.png")


def figure_pool_lever() -> None:
    """Appendix/exhibit: pool size vs tournament hours."""
    _deck_style()
    parsed = read_rows("structure.csv")
    sizes = [int(row["players_per_pool"]) for row in parsed]
    hours = [float(row["p50_hours"]) for row in parsed]
    fig, ax = plt.subplots(figsize=(7.0, 3.2))
    bars = ax.bar(
        [str(size) for size in sizes],
        hours,
        color=[HIGHLIGHT if size == 6 else "#9fc6d4" for size in sizes],
        width=0.58,
        edgecolor="white",
    )
    for bar, hour in zip(bars, hours, strict=True):
        ax.text(
            bar.get_x() + bar.get_width() / 2,
            hour + 0.4,
            f"{hour:.1f} h",
            ha="center",
            fontsize=10.5,
            color=INK,
        )
    ax.set_xlabel("players per round-robin pool (24 players total)")
    ax.set_ylabel("tournament hours (median)")
    ax.set_ylim(0, 23)
    ax.grid(axis="x", visible=False)
    ax.text(3, 5.0, "four pools of six", ha="center", fontsize=10, color=HIGHLIGHT)
    fig.tight_layout(pad=0.4)
    save(fig, "deck_pool_lever.png")


def main() -> None:
    figure_diagnosis()
    figure_deuce_cost()
    figure_recommendation()
    figure_pool_lever()
    print("wrote deck exhibits to", RESULTS.parent / "figures")


if __name__ == "__main__":
    main()
