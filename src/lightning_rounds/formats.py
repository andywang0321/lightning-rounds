"""The candidate match formats compared in the investigation.

Names follow the scoreboard a player would see: `3 x 11 to 15` means best of three games to
11, with a win-by-two deuce capped at 15. `SD` marks sudden death (first to the target).
"""

from lightning_rounds.types import MatchFormat, ScoringRule

FORMATS: tuple[MatchFormat, ...] = (
    MatchFormat("3x21d", "3 × 21 to 30", ScoringRule(21, win_by_two=True, cap=30), 2),
    MatchFormat("3x15d", "3 × 15 to 21", ScoringRule(15, win_by_two=True, cap=21), 2),
    MatchFormat("3x11d", "3 × 11 to 15", ScoringRule(11, win_by_two=True, cap=15), 2),
    MatchFormat("3x11sd", "3 × 11 sudden death", ScoringRule(11, win_by_two=False), 2),
    MatchFormat("3x9d", "3 × 9 to 13", ScoringRule(9, win_by_two=True, cap=13), 2),
    MatchFormat("3x7d", "3 × 7 to 11", ScoringRule(7, win_by_two=True, cap=11), 2),
    MatchFormat("5x7sd", "5 × 7 sudden death", ScoringRule(7, win_by_two=False), 3),
    MatchFormat("1x21d", "1 × 21 to 30", ScoringRule(21, win_by_two=True, cap=30), 1),
    MatchFormat("1x25sd", "1 × 25 sudden death", ScoringRule(25, win_by_two=False), 1),
    MatchFormat("5x11d", "5 × 11 to 15", ScoringRule(11, win_by_two=True, cap=15), 3),
)

FORMAT_BY_KEY: dict[str, MatchFormat] = {fmt.key: fmt for fmt in FORMATS}


def get_format(key: str) -> MatchFormat:
    try:
        return FORMAT_BY_KEY[key]
    except KeyError as error:
        raise KeyError(
            f"unknown format {key!r}; known: {sorted(FORMAT_BY_KEY)}"
        ) from error
