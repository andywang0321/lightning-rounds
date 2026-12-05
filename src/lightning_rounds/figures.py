"""Match-level figures. Run: `uv run python -m lightning_rounds.figures`."""

import matplotlib.pyplot as plt
import numpy as np
import seaborn as sns

from lightning_rounds.formats import get_format
from lightning_rounds.plotstyle import (
    CURRENT,
    FAMILY_COLOURS,
    FIGURES,
    INK,
    MUTED,
    RESULTS,
    SHORT,
    family,
    read_rows,
    save,
    style,
)
from lightning_rounds.scoring import match_law


def figure_match_duration() -> None:
    style()
    fig, (left, right) = plt.subplots(
        1, 2, figsize=(7.2, 3.0), gridspec_kw={"width_ratios": [1.05, 1.0]}
    )
    keys = ["3x21d", "3x15d", "3x11sd", "3x11d", "1x25sd", "1x21d", "3x9d", "3x7d"]
    keys.sort(key=lambda key: -match_law(get_format(key), 0.5).expected_points)
    even = np.array([match_law(get_format(key), 0.5).expected_points for key in keys])
    mismatch = np.array(
        [match_law(get_format(key), 0.65).expected_points for key in keys]
    )
    positions = np.arange(len(keys))
    for index, key in enumerate(keys):
        colour = FAMILY_COLOURS[family(key)]
        emphasis = key in {"3x11d", "1x25sd", "3x9d"}
        left.plot(
            [even[index], mismatch[index]],
            [index, index],
            color=colour,
            linewidth=2.4 if emphasis else 1.3,
            alpha=0.9 if emphasis else 0.5,
            solid_capstyle="round",
            zorder=2,
        )
        left.scatter(
            even[index],
            index,
            s=42 if emphasis else 28,
            facecolor="white",
            edgecolor=colour,
            linewidth=1.6,
            zorder=3,
        )
        left.scatter(
            mismatch[index], index, s=42 if emphasis else 28, color=colour, zorder=3
        )
        left.annotate(
            f"{even[index]:.0f}–{mismatch[index]:.0f}",
            xy=(max(even[index], mismatch[index]), index),
            xytext=(6, 0),
            textcoords="offset points",
            va="center",
            fontsize=6.8,
            color=colour,
        )
    left.set_yticks(positions, [SHORT[key] for key in keys])
    left.invert_yaxis()
    left.set_xlim(18, 108)
    left.set_xlabel("rallies per match")
    left.set_ylabel("")
    left.set_title("Rallies fall as the skill gap grows", loc="left")
    left.grid(axis="y", visible=False)

    distributions = np.load(RESULTS / "match_distributions.npz")
    order = ["3x21d", "3x15d", "3x11d", "3x9d", "3x7d", "1x21d", "1x25sd", "5x7sd"]
    long = {
        "minutes": np.concatenate([distributions[key] for key in order]),
        "format": np.concatenate(
            [np.full(distributions[key].size, SHORT[key]) for key in order]
        ),
        "family": np.concatenate(
            [np.full(distributions[key].size, family(key)) for key in order]
        ),
    }
    order_labels = [SHORT[key] for key in order]
    sns.violinplot(
        data=long,
        x="minutes",
        y="format",
        hue="family",
        order=order_labels,
        hue_order=list(FAMILY_COLOURS),
        palette=FAMILY_COLOURS,
        cut=0,
        density_norm="width",
        inner=None,
        linewidth=0.7,
        saturation=0.9,
        legend=False,
        ax=right,
    )
    for index, key in enumerate(order):
        values = distributions[key]
        right.scatter(
            float(np.median(values)),
            index,
            color="white",
            edgecolor=INK,
            s=18,
            zorder=4,
            linewidth=0.8,
        )
        right.scatter(float(np.quantile(values, 0.90)), index, color=INK, s=9, zorder=4)
    right.set_xlim(0, 46)
    right.set_xlabel("minutes per match")
    right.set_ylabel("")
    right.set_title("Match duration distribution at a mixed club", loc="left")
    right.text(
        0.98,
        0.02,
        "white dot = median, dark tick = P90",
        transform=right.transAxes,
        ha="right",
        fontsize=6.8,
        color=MUTED,
    )
    right.grid(axis="y", visible=False)
    fig.tight_layout(pad=1.0)
    save(fig, "fig_match_duration.png")


def figure_fairness() -> None:
    style()
    rows = read_rows("match_metrics.csv")
    fig, ax = plt.subplots(figsize=(3.6, 2.7))
    for row in rows:
        key = row["key"]
        x = float(row["minutes_typical"])
        y = 100.0 * float(row["upset_rate"])
        colour = CURRENT if key == "1x25sd" else FAMILY_COLOURS[family(key)]
        ax.scatter(x, y, color=colour, s=34, zorder=3, edgecolor="white", linewidth=0.6)
        if key in {"1x25sd", "3x11d", "3x9d", "3x7d", "3x15d", "1x21d", "3x21d"}:
            offset = (5, -16) if key == "1x25sd" else (4, 3)
            ax.annotate(
                SHORT[key],
                (x, y),
                xytext=offset,
                textcoords="offset points",
                fontsize=6.6,
                color=colour,
            )
    ax.set_xlabel("minutes per match")
    ax.set_ylabel("upset rate at a 60/40 rally edge (%)")
    ax.set_title("Shorter formats trade time for more upsets", loc="left")
    ax.set_xlim(7, 28)
    fig.tight_layout(pad=0.6)
    save(fig, "fig_fairness.png")


def main() -> None:
    from lightning_rounds.tournament_figures import figure_proposal, figure_tournament

    figure_match_duration()
    figure_fairness()
    figure_tournament()
    figure_proposal()
    print("wrote figures to", FIGURES)


if __name__ == "__main__":
    main()
