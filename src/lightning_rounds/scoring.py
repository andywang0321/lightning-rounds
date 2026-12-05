"""Exact laws for a badminton game and a best-of-N match.

A game is a race to `target` points. In a `win_by_two` game the winner must also lead by two,
and `cap` ends the game once reached. A match is a best-of-`2 * sets_to_win - 1` race of
independent games, so its laws follow from the game's win probability and point count.
"""

from math import comb

import numpy as np

from lightning_rounds.types import GameLaw, MatchFormat, MatchLaw, ScoringRule


def _terminal(rule: ScoringRule, a: int, b: int) -> bool | None:
    """Return True if A has won, False if B has won, None if the game continues."""
    if rule.win_by_two:
        cap = rule.cap
        assert cap is not None
        if a == cap or b == cap:
            return a > b
        if a >= rule.target and a - b >= 2:
            return True
        if b >= rule.target and b - a >= 2:
            return False
        return None
    if a == rule.target:
        return True
    if b == rule.target:
        return False
    return None


def _score_bound(rule: ScoringRule) -> int:
    if rule.win_by_two:
        assert rule.cap is not None
        return rule.cap
    return rule.target


def game_law(rule: ScoringRule, p: float) -> GameLaw:
    """Win probability and expected points for one game, by backward induction."""
    if not 0.0 <= p <= 1.0:
        raise ValueError("p must be in [0, 1]")
    bound = _score_bound(rule)
    n = bound + 1
    win = np.zeros((n, n), dtype=float)
    points = np.zeros((n, n), dtype=float)
    for total in range(2 * bound, -1, -1):
        for a in range(n):
            b = total - a
            if b < 0 or b >= n:
                continue
            outcome = _terminal(rule, a, b)
            if outcome is not None:
                win[a, b] = 1.0 if outcome else 0.0
                continue
            win[a, b] = p * win[a + 1, b] + (1.0 - p) * win[a, b + 1]
            points[a, b] = 1.0 + p * points[a + 1, b] + (1.0 - p) * points[a, b + 1]
    deuce = 0.0
    if rule.win_by_two:
        deuce = comb(2 * rule.target - 2, rule.target - 1) * (p * (1.0 - p)) ** (
            rule.target - 1
        )
    return GameLaw(
        win_probability=float(win[0, 0]),
        expected_points=float(points[0, 0]),
        deuce_probability=deuce,
    )


def expected_game_points(rule: ScoringRule, p: float) -> float:
    return game_law(rule, p).expected_points


def _undecided_probability(
    sets_to_win: int, set_win_probability: float, sets_played: int
) -> float:
    """Probability that neither side has won `sets_to_win` sets after `sets_played` sets."""
    s = set_win_probability
    q = 1.0 - s
    low = max(0, sets_played - (sets_to_win - 1))
    high = min(sets_to_win - 1, sets_played)
    return sum(
        comb(sets_played, i) * s**i * q ** (sets_played - i)
        for i in range(low, high + 1)
    )


def match_law(fmt: MatchFormat, p: float) -> MatchLaw:
    """Laws of a best-of-N match given the point win probability p."""
    game = game_law(fmt.rule, p)
    wins_needed = fmt.sets_to_win
    set_prob = game.win_probability
    q = 1.0 - set_prob
    max_sets = 2 * wins_needed - 1
    expected_sets = wins_needed + sum(
        _undecided_probability(wins_needed, set_prob, j)
        for j in range(wins_needed, max_sets)
    )
    win_probability = sum(
        comb(j - 1, wins_needed - 1) * set_prob**wins_needed * q ** (j - wins_needed)
        for j in range(wins_needed, max_sets + 1)
    )
    decider = comb(2 * wins_needed - 2, wins_needed - 1) * (set_prob * q) ** (
        wins_needed - 1
    )
    return MatchLaw(
        win_probability=win_probability,
        expected_points=expected_sets * game.expected_points,
        expected_sets=expected_sets,
        expected_game_points=game.expected_points,
        decider_probability=decider,
        game=game,
    )
