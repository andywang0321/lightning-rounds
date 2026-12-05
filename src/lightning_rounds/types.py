"""Frozen value types shared by the scoring, simulation and reporting modules."""

from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class ScoringRule:
    """How one game is won.

    `win_by_two` games require a two-point lead but stop at `cap`; sudden-death games end the
    moment a player reaches `target`. The cap of a win-by-two game must be at least its target.
    """

    target: int
    win_by_two: bool
    cap: int | None = None

    def __post_init__(self) -> None:
        if self.target < 1:
            raise ValueError("target must be positive")
        if self.win_by_two:
            if self.cap is None:
                raise ValueError("a win-by-two rule needs a cap")
            if self.cap < self.target:
                raise ValueError("cap cannot be below target")
        elif self.cap is not None:
            raise ValueError("a sudden-death rule does not use a cap")

    @property
    def max_points(self) -> int:
        bound = self.cap if self.win_by_two else self.target
        assert bound is not None
        return 2 * bound - 1


@dataclass(frozen=True, slots=True)
class MatchFormat:
    """A best-of-N match and the rule used for each game."""

    key: str
    name: str
    rule: ScoringRule
    sets_to_win: int

    @property
    def max_sets(self) -> int:
        return 2 * self.sets_to_win - 1

    @property
    def family(self) -> str:
        return f"best-of-{self.max_sets}"


@dataclass(frozen=True, slots=True)
class GameLaw:
    win_probability: float
    expected_points: float
    deuce_probability: float


@dataclass(frozen=True, slots=True)
class MatchLaw:
    win_probability: float
    expected_points: float
    expected_sets: float
    expected_game_points: float
    decider_probability: float
    game: GameLaw
