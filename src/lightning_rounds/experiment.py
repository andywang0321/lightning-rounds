"""Run the empirical study and write reproducible result files.

Usage: `uv run python -m lightning_rounds` (or `uv run lightning-rounds`).
"""

import csv
import json
import platform
import sys
from collections.abc import Mapping, Sequence
from dataclasses import asdict
from pathlib import Path
from typing import TypedDict

import numpy as np

from lightning_rounds.formats import FORMATS
from lightning_rounds.metrics import FormatMetrics, TimingModel, format_metrics
from lightning_rounds.scenarios import (
    MAIN,
    SINGLE16,
    SINGLE24,
    SPREAD,
    TournamentRow,
    run_structure_experiment,
    run_tournament,
    summarize_tournament,
)
from lightning_rounds.simulate import simulate_matches
from lightning_rounds.skills import sigmoid

SEED = 2026
TIMING = TimingModel()


class MatchMetricRow(TypedDict):
    key: str
    name: str
    points_even: float
    points_typical: float
    sets_typical: float
    minutes_typical: float
    minutes_p50: float
    minutes_p90: float
    minutes_p99: float
    deuce_match_share: float
    decider_share: float
    separation_edge: float
    upset_rate: float


DEADLINE_MINUTES = 210.0
MATCH_SAMPLES = 40_000
ROOT = Path(__file__).resolve().parents[2]
RESULTS = ROOT / "results"
FIGURES = ROOT / "figures"


def run_match_experiment(
    rng: np.random.Generator,
) -> tuple[list[MatchMetricRow], dict[str, np.ndarray]]:
    z = rng.normal(size=MATCH_SAMPLES)
    probabilities = sigmoid(SPREAD * np.sqrt(2.0) * z)
    rows: list[MatchMetricRow] = []
    distributions: dict[str, np.ndarray] = {}
    for fmt in FORMATS:
        sample = simulate_matches(probabilities, fmt, rng)
        minutes = TIMING.minutes_array(
            sample.points.astype(float), sample.sets.astype(float)
        )
        distributions[fmt.key] = minutes.astype(np.float32)
        analytic: FormatMetrics = format_metrics(fmt, SPREAD, TIMING)
        rows.append(
            {
                "key": fmt.key,
                "name": fmt.name,
                "points_even": analytic.points_even,
                "points_typical": analytic.points_typical,
                "sets_typical": analytic.sets_typical,
                "minutes_typical": analytic.minutes_typical,
                "minutes_p50": float(np.median(minutes)),
                "minutes_p90": float(np.quantile(minutes, 0.90)),
                "minutes_p99": float(np.quantile(minutes, 0.99)),
                "deuce_match_share": float(np.mean(sample.deuce_sets > 0)),
                "decider_share": float(np.mean(sample.sets == fmt.max_sets)),
                "separation_edge": analytic.separation_edge,
                "upset_rate": analytic.upset_rate,
            }
        )
    return rows, distributions


def _save_arrays(path: Path, arrays: dict[str, np.ndarray]) -> None:
    # numpy's stub types **kwds too narrowly for a dict of arrays.
    np.savez_compressed(path, **arrays)  # ty: ignore[invalid-argument-type]


def _write_csv(path: Path, rows: Sequence[Mapping[str, object]]) -> None:
    if not rows:
        raise ValueError("refusing to write an empty table")
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(rows[0].keys())
        for row in rows:
            writer.writerow(list(row.values()))


def _metadata() -> dict[str, object]:
    return {
        "seed": SEED,
        "spread": SPREAD,
        "timing": asdict(TIMING),
        "deadline_minutes": DEADLINE_MINUTES,
        "match_samples": MATCH_SAMPLES,
        "n_formats": len(FORMATS),
        "scenarios": [asdict(MAIN), asdict(SINGLE16), asdict(SINGLE24)],
        "python": sys.version.split()[0],
        "platform": platform.platform(),
        "numpy": np.__version__,
        "commands": {
            "experiment": "uv run python -m lightning_rounds",
            "tests": "uv run pytest -q",
            "figures": "uv run python -m lightning_rounds.figures",
            "report": "typst compile --root . report/report.typ report/report.pdf",
        },
    }


def main() -> None:
    RESULTS.mkdir(exist_ok=True)
    FIGURES.mkdir(exist_ok=True)
    rng = np.random.default_rng(SEED)
    match_rows, distributions = run_match_experiment(rng)
    _write_csv(RESULTS / "match_metrics.csv", match_rows)
    _save_arrays(RESULTS / "match_distributions.npz", distributions)

    tournament_rows: list[TournamentRow] = []
    scenario_arrays: dict[str, dict[str, np.ndarray]] = {}
    for scenario in (MAIN, SINGLE16, SINGLE24):
        makespans = run_tournament(scenario, FORMATS, rng)
        scenario_arrays[scenario.key] = makespans
        tournament_rows.extend(
            summarize_tournament(scenario, makespans, FORMATS, DEADLINE_MINUTES)
        )
    _write_csv(RESULTS / "tournament_summary.csv", tournament_rows)
    flat_arrays = {
        f"{scenario}_{fmt}": values
        for scenario, arrays in scenario_arrays.items()
        for fmt, values in arrays.items()
    }
    _save_arrays(RESULTS / "tournament_makespans.npz", flat_arrays)

    structure_rows = run_structure_experiment((FORMATS[2],), rng)
    _write_csv(RESULTS / "structure.csv", structure_rows)
    (RESULTS / "metadata.json").write_text(
        json.dumps(_metadata(), indent=2), encoding="utf-8"
    )

    print("\nMatch metrics (typical skill mix):")
    for row in match_rows:
        print(
            f"  {row['key']:7} {row['points_typical']:5.1f} rallies  "
            f"{row['minutes_typical']:5.1f} min  P90 {row['minutes_p90']:4.1f}  "
            f"deuce {100 * row['deuce_match_share']:4.1f}%  sets {row['sets_typical']:.2f}"
        )
    print("\nTournament (main scenario):")
    for row in tournament_rows:
        if row["scenario"] == MAIN.key:
            print(
                f"  {row['format']:7} P50 {row['p50_hours']:4.2f} h  "
                f"P90 {row['p90_hours']:4.2f} h  on-time {100 * row['prob_finish_by_deadline']:3.0f}%"
            )
    print("\nStructure sweep (24 players, 4 courts, 3 x 11 to 15):")
    for row in structure_rows:
        print(
            f"  {row['n_groups']} pools of {row['players_per_pool']:2d}: "
            f"{row['matches']:3d} matches, P50 {row['p50_hours']:.2f} h"
        )


if __name__ == "__main__":
    main()
