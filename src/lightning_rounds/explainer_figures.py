"""Figures for the first-principles explainer.

Run: `uv run python -m lightning_rounds.explainer_figures`.
"""

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.patches import Rectangle

from lightning_rounds.formats import get_format
from lightning_rounds.scoring import ScoringRule, game_law, match_law

PAPER = "#fbf9f4"
INK = "#14213d"
TEAL = "#1b998b"
CORAL = "#e4572e"
GOLD = "#e9c46a"
MUTED = "#6c7a89"
GRID = "#dfe5e3"


def _style() -> None:
    plt.rcParams.update(
        {
            "font.family": "Avenir Next",
            "figure.facecolor": PAPER,
            "axes.facecolor": PAPER,
            "axes.edgecolor": INK,
            "axes.labelcolor": INK,
            "text.color": INK,
            "xtick.color": INK,
            "ytick.color": INK,
            "axes.spines.top": False,
            "axes.spines.right": False,
            "axes.grid": False,
            "font.size": 10.5,
            "axes.titlesize": 12.5,
            "axes.labelsize": 11,
        }
    )


def _save(fig: plt.Figure, name: str) -> None:
    fig.savefig(f"figures/{name}", dpi=300, bbox_inches="tight", facecolor=PAPER)
    plt.close(fig)


def figure_paths() -> None:
    """Cover figure: monotone paths on a small scoreboard."""
    _style()
    rng = np.random.default_rng(5)
    target = 7
    fig, ax = plt.subplots(figsize=(6.4, 5.4))
    for x in range(target + 1):
        ax.plot([x, x], [0, target], color=GRID, lw=0.75, zorder=0)
        ax.plot([0, target], [x, x], color=GRID, lw=0.75, zorder=0)
    ax.add_patch(Rectangle((target, 0), 0.7, target, color=TEAL, alpha=0.08, lw=0))
    ax.add_patch(Rectangle((0, target), target, 0.7, color=CORAL, alpha=0.08, lw=0))
    for _ in range(9):
        a = b = 0
        xs, ys = [0], [0]
        while a < target and b < target:
            if rng.random() < 0.52:
                a += 1
            else:
                b += 1
            xs.append(a)
            ys.append(b)
        colour = TEAL if a == target else CORAL
        ax.plot(xs, ys, color=colour, lw=1.1, alpha=0.32, zorder=2)
    # one highlighted path
    ax.plot([0, 1, 2, 3, 4, 5, 6, 7], [0, 1, 1, 2, 3, 4, 5, 6], color=TEAL, lw=3.0, zorder=3)
    ax.scatter([7], [6], s=55, color=TEAL, zorder=4)
    ax.text(7.12, 6.1, "A wins here", color=TEAL, fontsize=10, va="center")
    ax.text(6.1, 7.12, "B wins here", color=CORAL, fontsize=10, ha="right")
    ax.set_xlim(-0.4, target + 1.6)
    ax.set_ylim(-0.4, target + 1.0)
    ax.set_xticks(range(0, target + 1, 2))
    ax.set_yticks(range(0, target + 1, 2))
    ax.set_xlabel("points won by A")
    ax.set_ylabel("points won by B")
    ax.set_title("Every game is a path across the scoreboard", loc="left", fontsize=14, color=INK)
    ax.set_aspect("equal")
    _save(fig, "explainer_paths.png")


def figure_length() -> None:
    """Expected rallies for a game: sudden death vs win by two."""
    _style()
    targets = np.arange(5, 26)
    sudden = np.array([game_law(ScoringRule(int(g), win_by_two=False), 0.5).expected_points for g in targets])
    deuce = np.array(
        [game_law(ScoringRule(int(g), win_by_two=True, cap=int(g) + 9), 0.5).expected_points for g in targets]
    )
    fig, ax = plt.subplots(figsize=(7.0, 3.9))
    ax.fill_between(targets, sudden, deuce, color=CORAL, alpha=0.10)
    ax.plot(targets, sudden, color=TEAL, lw=2.8, label="sudden death")
    ax.plot(targets, deuce, color=CORAL, lw=2.8, label="win by two")
    for g in (11, 21, 25):
        ax.scatter(g, sudden[g - 5], color=TEAL, s=35, zorder=4)
        ax.scatter(g, deuce[g - 5], color=CORAL, s=35, zorder=4)
        ax.annotate(f"G={g}", (g, deuce[g - 5]), xytext=(0, 9), textcoords="offset points", ha="center", fontsize=8.5, color=MUTED)
    ax.annotate(
        "deuce adds ~0.5 rallies at G=21",
        xy=(21, deuce[16] + 0.4),
        xytext=(12.0, 42.5),
        fontsize=9,
        color=CORAL,
        arrowprops={"arrowstyle": "-", "color": CORAL, "lw": 0.8},
    )
    ax.set_xlabel("target points G")
    ax.set_ylabel("expected rallies in a game")
    ax.set_xlim(4, 26)
    ax.set_ylim(5, 50)
    ax.legend(frameon=False, loc="upper left")
    ax.set_title("A longer target costs rallies; deuce costs almost none", loc="left")
    _save(fig, "explainer_length.png")


def figure_sets() -> None:
    """Expected match rallies for the formats, sorted, with the two key comparisons."""
    _style()
    rows = [
        ("1×11 sudden death", 18.8, TEAL),
        ("1×21 win by 2", 37.2, CORAL),
        ("3×9 win by 2", 38.0, TEAL),
        ("1×25 sudden death", 44.4, CORAL),
        ("3×11 win by 2", 47.0, TEAL),
        ("3×15 win by 2", 65.3, TEAL),
        ("3×21 win by 2", 93.1, TEAL),
    ]
    labels = [row[0] for row in rows]
    values = [row[1] for row in rows]
    colours = [row[2] for row in rows]
    fig, ax = plt.subplots(figsize=(7.0, 4.2))
    bars = ax.barh(range(len(rows)), values, color=colours, height=0.58, alpha=0.9, edgecolor=PAPER, linewidth=1.2)
    for bar, value in zip(bars, values, strict=True):
        ax.text(value + 1.4, bar.get_y() + bar.get_height() / 2, f"{value:.0f}", va="center", fontsize=10, color=INK)
    ax.set_yticks(range(len(rows)), labels)
    ax.invert_yaxis()
    ax.set_xlim(0, 108)
    ax.set_xlabel("expected rallies per match, equal players")
    ax.grid(axis="y", visible=False)
    ax.text(52, 2, "3×9 ≈ one game to 21", fontsize=9, color=TEAL, va="center")
    ax.text(62, 4, "3×11 ≈ one game to 25", fontsize=9, color=TEAL, va="center")
    ax.set_title("Splitting a target into sets changes the bill", loc="left")
    _save(fig, "explainer_sets.png")


def figure_fairness() -> None:
    """Match win probability against rally win probability for several formats."""
    _style()
    p = np.linspace(0.5, 0.8, 151)
    formats = [
        ("1×21", "1x21d", CORAL),
        ("3×11", "3x11d", TEAL),
        ("3×9", "3x9d", GOLD),
        ("3×7", "3x7d", MUTED),
    ]
    fig, ax = plt.subplots(figsize=(7.0, 4.0))
    for label, key, colour in formats:
        win = np.array([match_law(get_format(key), float(q)).win_probability for q in p])
        ax.plot(p, win, color=colour, lw=2.5, label=label)
    ax.axvline(0.6, color=INK, lw=0.8, ls=(0, (2, 2)), alpha=0.4)
    ax.text(0.602, 0.52, "60 / 40 rally edge", fontsize=8.5, color=MUTED)
    ax.set_xlim(0.5, 0.8)
    ax.set_ylim(0.5, 1.0)
    ax.set_xlabel("chance the stronger player wins a rally, p")
    ax.set_ylabel("chance the stronger player wins the match")
    ax.set_title("Shorter formats are noisier: skill matters less", loc="left")
    ax.legend(frameon=False, loc="upper left")
    _save(fig, "explainer_fairness.png")


def figure_pool() -> None:
    """Tournament hours against pool size."""
    import csv

    _style()
    with open("results/structure.csv", newline="", encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle))
    sizes = [int(row["players_per_pool"]) for row in rows]
    hours = [float(row["p50_hours"]) for row in rows]
    matches = [int(row["matches"]) for row in rows]
    fig, ax = plt.subplots(figsize=(7.0, 3.8))
    ax.plot(range(len(sizes)), hours, color=TEAL, lw=2.8, marker="o", ms=7, zorder=3)
    for index, (hour, match) in enumerate(zip(hours, matches, strict=True)):
        ax.text(index, hour + 0.8, f"{hour:.1f} h", ha="center", fontsize=9.5, color=INK)
        ax.text(
            index + (0.16 if index == 0 else 0),
            1.0,
            f"{match} matches",
            ha="left" if index == 0 else "center",
            fontsize=8,
            color=MUTED,
        )
    ax.set_xticks(range(len(sizes)), [str(size) for size in sizes])
    ax.set_xlabel("players per round-robin pool (24 players total)")
    ax.set_ylabel("hours to finish the evening")
    ax.set_ylim(0, 23)
    ax.set_title("Pool size is quadratic; format is linear", loc="left")
    _save(fig, "explainer_pool.png")


def main() -> None:
    figure_paths()
    figure_length()
    figure_sets()
    figure_fairness()
    figure_pool()
    print("wrote explainer figures to figures/")


if __name__ == "__main__":
    main()
