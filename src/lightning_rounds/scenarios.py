"""Tournament scenarios, scheduling layout and makespan simulation."""

from dataclasses import dataclass
from typing import TypedDict

import numpy as np

from lightning_rounds.metrics import TimingModel
from lightning_rounds.simulate import simulate_matches
from lightning_rounds.skills import sigmoid
from lightning_rounds.tournament import (
    GroupSchedule,
    build_schedule,
    simulate_makespan,
    split_groups,
)

SPREAD = 0.45
TIMING = TimingModel()


class TournamentRow(TypedDict):
    scenario: str
    scenario_label: str
    format: str
    matches: int
    p50_hours: float
    p90_hours: float
    mean_hours: float
    prob_finish_by_deadline: float


class StructureRow(TypedDict):
    n_players: int
    n_groups: int
    players_per_pool: int
    matches: int
    p50_hours: float
    p90_hours: float


@dataclass(frozen=True, slots=True)
class Scenario:
    key: str
    label: str
    n_players: int
    n_groups: int
    courts: int
    reps: int


MAIN = Scenario("pools", "24 players · 4 pools of 6 · 4 courts", 24, 4, 4, 1_200)
SINGLE16 = Scenario(
    "single16", "16 players · one round robin · 4 courts", 16, 1, 4, 600
)
SINGLE24 = Scenario(
    "single24", "24 players · one round robin · 4 courts", 24, 1, 4, 300
)


@dataclass(frozen=True, slots=True)
class Layout:
    schedule: tuple[GroupSchedule, ...]
    pairs: np.ndarray
    round_ranges: tuple[tuple[tuple[int, int], ...], ...]

    @property
    def n_matches(self) -> int:
        return int(self.pairs.shape[0])


def layout(n_players: int, n_groups: int) -> Layout:
    groups = split_groups(list(range(n_players)), n_groups)
    schedule = build_schedule(groups)
    pairs: list[tuple[int, int]] = []
    round_ranges: list[tuple[tuple[int, int], ...]] = []
    for group in schedule:
        ranges: list[tuple[int, int]] = []
        for round_matches in group.rounds:
            start = len(pairs)
            pairs.extend(round_matches)
            ranges.append((start, len(pairs)))
        round_ranges.append(tuple(ranges))
    return Layout(schedule, np.asarray(pairs, dtype=int), tuple(round_ranges))


def _match_minutes(points: np.ndarray, sets: np.ndarray) -> np.ndarray:
    return TIMING.minutes_array(points.astype(float), sets.astype(float))


def run_tournament(
    scenario: Scenario, formats: tuple, rng: np.random.Generator
) -> dict[str, np.ndarray]:
    schedule_layout = layout(scenario.n_players, scenario.n_groups)
    skills = rng.normal(0.0, SPREAD, size=(scenario.reps, scenario.n_players))
    gaps = (
        skills[:, schedule_layout.pairs[:, 0]] - skills[:, schedule_layout.pairs[:, 1]]
    )
    probabilities = sigmoid(gaps)
    makespans: dict[str, np.ndarray] = {}
    for fmt in formats:
        sample = simulate_matches(probabilities.ravel(), fmt, rng)
        points = sample.points.reshape(scenario.reps, schedule_layout.n_matches)
        sets = sample.sets.reshape(scenario.reps, schedule_layout.n_matches)
        durations = _match_minutes(points, sets)
        result = np.empty(scenario.reps)
        for rep in range(scenario.reps):
            nested = [
                [list(durations[rep, start:stop]) for start, stop in group_ranges]
                for group_ranges in schedule_layout.round_ranges
            ]
            result[rep] = simulate_makespan(
                schedule_layout.schedule, nested, scenario.courts
            )
        makespans[fmt.key] = result
    return makespans


def summarize_tournament(
    scenario: Scenario,
    makespans: dict[str, np.ndarray],
    formats: tuple,
    deadline_minutes: float,
) -> list[TournamentRow]:
    rows: list[TournamentRow] = []
    for fmt in formats:
        values = makespans[fmt.key]
        rows.append(
            {
                "scenario": scenario.key,
                "scenario_label": scenario.label,
                "format": fmt.key,
                "matches": layout(scenario.n_players, scenario.n_groups).n_matches,
                "p50_hours": float(np.median(values)) / 60.0,
                "p90_hours": float(np.quantile(values, 0.90)) / 60.0,
                "mean_hours": float(np.mean(values)) / 60.0,
                "prob_finish_by_deadline": float(np.mean(values <= deadline_minutes)),
            }
        )
    return rows


def run_structure_experiment(
    formats: tuple, rng: np.random.Generator, reps: int = 400
) -> list[StructureRow]:
    fmt = formats[0]
    rows: list[StructureRow] = []
    for n_groups in (1, 2, 3, 4, 6):
        scenario = Scenario("structure", f"{n_groups} pools", 24, n_groups, 4, reps)
        makespans = run_tournament(scenario, (fmt,), rng)[fmt.key]
        rows.append(
            {
                "n_players": 24,
                "n_groups": n_groups,
                "players_per_pool": 24 // n_groups,
                "matches": int(layout(24, n_groups).n_matches),
                "p50_hours": float(np.median(makespans)) / 60.0,
                "p90_hours": float(np.quantile(makespans, 0.90)) / 60.0,
            }
        )
    return rows
