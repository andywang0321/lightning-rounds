"""Executable specification for round-robin scheduling and the court scheduler."""

import numpy as np
import pytest

from lightning_rounds.formats import get_format
from lightning_rounds.scoring import game_law
from lightning_rounds.simulate import simulate_games, simulate_matches
from lightning_rounds.tournament import (
    build_schedule,
    round_robin_rounds,
    simulate_makespan,
    split_groups,
    total_matches,
)


def test_total_matches_counts_every_pair() -> None:
    assert total_matches(8) == 28
    assert total_matches(24) == 276


def test_circle_schedule_meets_every_pair_once() -> None:
    players = list(range(8))
    rounds = round_robin_rounds(players)
    pairs = [pair for round_matches in rounds for pair in round_matches]
    assert len(pairs) == 28
    assert len(set(pairs)) == 28
    assert len(rounds) == 7
    for round_matches in rounds:
        seen = [player for pair in round_matches for player in pair]
        assert len(seen) == len(set(seen)) == 8


def test_odd_group_uses_byes_without_dropping_matches() -> None:
    rounds = round_robin_rounds(list(range(7)))
    pairs = [pair for round_matches in rounds for pair in round_matches]
    assert len(pairs) == 21
    assert len(set(pairs)) == 21


def test_split_groups_balances_players() -> None:
    groups = split_groups(list(range(10)), 3)
    sizes = sorted(len(group) for group in groups)
    assert sizes == [3, 3, 4]
    assert sorted(player for group in groups for player in group) == list(range(10))


def test_scheduler_respects_court_and_round_limits() -> None:
    schedule = build_schedule([list(range(4))])
    durations = [[[10.0, 10.0], [10.0, 10.0], [10.0, 10.0]]]
    assert simulate_makespan(schedule, durations, courts=2) == pytest.approx(30.0)


def test_scheduler_uses_more_courts_to_finish_sooner() -> None:
    schedule = build_schedule([list(range(8))])
    durations = [[[10.0] * 4 for _ in range(7)]]
    slow = simulate_makespan(schedule, durations, courts=1)
    fast = simulate_makespan(schedule, durations, courts=4)
    assert slow == pytest.approx(280.0)
    assert fast < slow


def test_multi_group_schedule_has_expected_match_count() -> None:
    groups = split_groups(list(range(12)), 3)
    schedule = build_schedule(groups)
    assert sum(group.n_matches for group in schedule) == 3 * 6


def test_game_sample_bounds() -> None:
    rng = np.random.default_rng(0)
    p = np.full(5_000, 0.55)
    sample = simulate_games(p, get_format("3x11d").rule, rng)
    assert sample.points.min() >= 11
    assert sample.points.max() <= 29
    expected = game_law(get_format("3x11d").rule, 0.55).win_probability
    assert sample.wins.mean() == pytest.approx(expected, abs=0.02)


def test_match_sample_set_bounds() -> None:
    rng = np.random.default_rng(0)
    p = np.full(5_000, 0.55)
    sample = simulate_matches(p, get_format("3x7d"), rng)
    assert set(np.unique(sample.sets)).issubset({2, 3})
    assert sample.sets.min() >= 2
    assert sample.sets.max() <= 3


def test_simulation_is_reproducible() -> None:
    fmt = get_format("3x21d")
    first = simulate_matches(np.full(100, 0.5), fmt, np.random.default_rng(11))
    second = simulate_matches(np.full(100, 0.5), fmt, np.random.default_rng(11))
    assert np.array_equal(first.points, second.points)
