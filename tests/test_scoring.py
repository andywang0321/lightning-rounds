"""Executable specification for the exact game and match laws."""

import numpy as np
import pytest

from lightning_rounds.formats import FORMATS, get_format
from lightning_rounds.scoring import ScoringRule, game_law, match_law
from lightning_rounds.simulate import simulate_matches


def test_sudden_death_is_symmetric_at_even_skill() -> None:
    law = game_law(ScoringRule(11, win_by_two=False), 0.5)
    assert law.win_probability == pytest.approx(0.5)
    assert law.deuce_probability == 0.0


def test_deuce_is_symmetric_at_even_skill() -> None:
    law = game_law(ScoringRule(21, win_by_two=True, cap=30), 0.5)
    assert law.win_probability == pytest.approx(0.5)


def test_deuce_extends_the_game() -> None:
    deuce = game_law(ScoringRule(21, win_by_two=True, cap=30), 0.5)
    sudden = game_law(ScoringRule(21, win_by_two=False), 0.5)
    assert deuce.expected_points > sudden.expected_points
    assert deuce.deuce_probability > 0.10


def test_sure_win_finishes_at_target() -> None:
    law = game_law(ScoringRule(11, win_by_two=False), 1.0)
    assert law.win_probability == 1.0
    assert law.expected_points == 11.0


def test_capped_deuce_stops_at_cap() -> None:
    law = game_law(ScoringRule(7, win_by_two=True, cap=11), 0.5)
    # A game that reaches 10-10 cannot run past 21 points.
    assert law.deuce_probability > 0.0
    assert law.expected_points < 2 * 11


def test_invalid_rules_are_rejected() -> None:
    with pytest.raises(ValueError):
        ScoringRule(11, win_by_two=True, cap=None)
    with pytest.raises(ValueError):
        ScoringRule(11, win_by_two=True, cap=9)
    with pytest.raises(ValueError):
        ScoringRule(11, win_by_two=False, cap=15)


def test_match_expectation_is_sets_times_game() -> None:
    fmt = get_format("3x11d")
    law = match_law(fmt, 0.55)
    game = game_law(fmt.rule, 0.55)
    assert law.expected_points == pytest.approx(
        law.expected_sets * game.expected_points
    )
    assert 2.0 <= law.expected_sets <= 3.0


def test_best_of_three_reaches_a_decider_half_the_time() -> None:
    law = match_law(get_format("3x11d"), 0.5)
    assert law.expected_sets == pytest.approx(2.5)
    assert law.decider_probability == pytest.approx(0.5)
    assert law.win_probability == pytest.approx(0.5)


def test_best_of_five_expectation_at_even_skill() -> None:
    law = match_law(get_format("5x7sd"), 0.5)
    assert law.expected_sets == pytest.approx(4.125)
    assert law.decider_probability == pytest.approx(0.375)


def test_sweep_at_certain_win() -> None:
    law = match_law(get_format("3x7d"), 1.0)
    assert law.expected_sets == pytest.approx(2.0)
    assert law.expected_points == pytest.approx(2 * 7.0)
    assert law.win_probability == pytest.approx(1.0)


def test_format_registry_is_consistent() -> None:
    keys = [fmt.key for fmt in FORMATS]
    assert len(keys) == len(set(keys))
    for fmt in FORMATS:
        assert fmt.sets_to_win >= 1
        assert fmt.rule.target >= 7


def test_expected_points_match_monte_carlo() -> None:
    rng = np.random.default_rng(7)
    fmt = get_format("3x11d")
    p = np.full(20_000, 0.6)
    sample = simulate_matches(p, fmt, rng)
    analytic = match_law(fmt, 0.6)
    assert sample.points.mean() == pytest.approx(analytic.expected_points, rel=0.01)
    assert sample.win_a.mean() == pytest.approx(analytic.win_probability, abs=0.01)
    assert sample.sets.mean() == pytest.approx(analytic.expected_sets, abs=0.02)
