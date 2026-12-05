"""Analytic summary metrics for each match format.

Everything here is computed from the exact laws in `scoring.py`; Monte Carlo is used only
where a distribution (not an expectation) is required.
"""

from dataclasses import dataclass

import numpy as np
from numpy.polynomial.hermite_e import hermegauss

from lightning_rounds.formats import MatchFormat
from lightning_rounds.scoring import game_law, match_law


@dataclass(frozen=True, slots=True)
class TimingModel:
    """Wall-clock conversion. `seconds_per_point` covers the rally and the dead time after it."""

    seconds_per_point: float = 20.0
    seconds_per_match: float = 60.0
    seconds_per_set: float = 30.0

    def minutes(self, points: float, sets: float) -> float:
        return (
            points * self.seconds_per_point / 60.0
            + self.seconds_per_match / 60.0
            + max(sets - 1.0, 0.0) * self.seconds_per_set / 60.0
        )

    def minutes_array(self, points: np.ndarray, sets: np.ndarray) -> np.ndarray:
        return (
            points * self.seconds_per_point / 60.0
            + self.seconds_per_match / 60.0
            + np.maximum(sets - 1.0, 0.0) * self.seconds_per_set / 60.0
        )


@dataclass(frozen=True, slots=True)
class FormatMetrics:
    key: str
    name: str
    points_even: float
    points_typical: float
    sets_typical: float
    minutes_typical: float
    separation_edge: float
    upset_rate: float


def _typical_grid(spread: float, n_nodes: int = 41) -> tuple[np.ndarray, np.ndarray]:
    """Quadrature for the point-win probability of a random pair of players."""
    if spread == 0.0:
        return np.array([0.5]), np.array([1.0])
    nodes, weights = hermegauss(n_nodes)
    probabilities = 1.0 / (1.0 + np.exp(-spread * np.sqrt(2.0) * nodes))
    return probabilities, weights / np.sqrt(2.0 * np.pi)


def typical_average(fmt: MatchFormat, spread: float) -> tuple[float, float]:
    """Expected points and sets for a random pairing under the logistic skill model."""
    probabilities, weights = _typical_grid(spread)
    points = np.array([match_law(fmt, float(p)).expected_points for p in probabilities])
    sets = np.array([match_law(fmt, float(p)).expected_sets for p in probabilities])
    return float(np.dot(weights, points)), float(np.dot(weights, sets))


def separation_edge(fmt: MatchFormat, target_probability: float = 0.75) -> float:
    """Point-win probability at which the better player wins the match with `target_probability`."""
    low, high = 0.5, 0.999
    for _ in range(60):
        mid = (low + high) / 2.0
        if match_law(fmt, mid).win_probability < target_probability:
            low = mid
        else:
            high = mid
    return (low + high) / 2.0


def format_metrics(
    fmt: MatchFormat, spread: float, timing: TimingModel
) -> FormatMetrics:
    even = match_law(fmt, 0.5)
    typical_points, typical_sets = typical_average(fmt, spread)
    return FormatMetrics(
        key=fmt.key,
        name=fmt.name,
        points_even=even.expected_points,
        points_typical=typical_points,
        sets_typical=typical_sets,
        minutes_typical=timing.minutes(typical_points, typical_sets),
        separation_edge=separation_edge(fmt),
        upset_rate=1.0 - match_law(fmt, 0.6).win_probability,
    )


def all_format_metrics(
    formats: tuple[MatchFormat, ...],
    spread: float,
    timing: TimingModel,
) -> list[FormatMetrics]:
    return [format_metrics(fmt, spread, timing) for fmt in formats]


def game_deuce_probability(fmt: MatchFormat) -> float:
    return game_law(fmt.rule, 0.5).deuce_probability
