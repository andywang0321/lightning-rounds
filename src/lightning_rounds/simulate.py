"""Vectorised Monte Carlo for games and matches.

The simulator draws one Bernoulli rally at a time until every row has finished its game. A
match runs one game per set until one side has won `sets_to_win`; only sets actually played
are counted, so abandoned hypothetical sets consume no randomness beyond their own draws.
"""

from dataclasses import dataclass

import numpy as np

from lightning_rounds.types import MatchFormat, ScoringRule

_CHUNK = 16_384


@dataclass(frozen=True, slots=True, eq=False)
class GameSample:
    points: np.ndarray
    wins: np.ndarray
    deuce: np.ndarray


@dataclass(frozen=True, slots=True, eq=False)
class MatchSample:
    points: np.ndarray
    sets: np.ndarray
    win_a: np.ndarray
    deuce_sets: np.ndarray


def simulate_games(
    probabilities: np.ndarray,
    rule: ScoringRule,
    rng: np.random.Generator,
) -> GameSample:
    """Simulate one game per entry of `probabilities` (the chance player A wins a rally)."""
    p = np.asarray(probabilities, dtype=float)
    if p.ndim != 1:
        raise ValueError("probabilities must be one-dimensional")
    n = p.size
    points = np.empty(n, dtype=np.int16)
    wins = np.empty(n, dtype=bool)
    deuce = np.empty(n, dtype=bool)
    target = rule.target
    bound = rule.cap if rule.win_by_two else rule.target
    assert bound is not None
    for start in range(0, n, _CHUNK):
        stop = min(start + _CHUNK, n)
        block = p[start:stop]
        draws = rng.random((block.size, rule.max_points)) < block[:, None]
        score_a = np.cumsum(draws, axis=1, dtype=np.int16)
        score_b = np.arange(1, rule.max_points + 1, dtype=np.int16) - score_a
        if rule.win_by_two:
            finished = (
                ((score_a >= target) & (score_a - score_b >= 2))
                | ((score_b >= target) & (score_b - score_a >= 2))
                | (score_a == bound)
                | (score_b == bound)
            )
        else:
            finished = (score_a == target) | (score_b == target)
        first = finished.argmax(axis=1)
        rows = np.arange(block.size)
        final_a = score_a[rows, first]
        final_b = score_b[rows, first]
        points[start:stop] = first + 1
        wins[start:stop] = final_a > final_b
        deuce[start:stop] = (
            rule.win_by_two & (final_a >= target - 1) & (final_b >= target - 1)
        )
    return GameSample(points=points, wins=wins, deuce=deuce)


def simulate_matches(
    probabilities: np.ndarray,
    fmt: MatchFormat,
    rng: np.random.Generator,
) -> MatchSample:
    """Simulate one best-of-N match per entry of `probabilities`."""
    p = np.asarray(probabilities, dtype=float)
    n = p.size
    total_points = np.zeros(n, dtype=np.int32)
    sets = np.zeros(n, dtype=np.int8)
    deuce_sets = np.zeros(n, dtype=np.int8)
    wins_a = np.zeros(n, dtype=np.int8)
    wins_b = np.zeros(n, dtype=np.int8)
    active = np.arange(n)
    needed = fmt.sets_to_win
    for _ in range(fmt.max_sets):
        active = active[(wins_a[active] < needed) & (wins_b[active] < needed)]
        if active.size == 0:
            break
        game = simulate_games(p[active], fmt.rule, rng)
        total_points[active] += game.points
        sets[active] += 1
        deuce_sets[active] += game.deuce
        wins_a[active] += game.wins
        wins_b[active] += ~game.wins
    return MatchSample(
        points=total_points,
        sets=sets,
        win_a=wins_a > wins_b,
        deuce_sets=deuce_sets,
    )
