"""Round-robin scheduling and a court-level makespan simulation."""

import heapq
from collections import deque
from dataclasses import dataclass

Pair = tuple[int, int]


@dataclass(frozen=True, slots=True)
class GroupSchedule:
    """One round-robin group: rounds of disjoint matches in a fixed order."""

    rounds: tuple[tuple[Pair, ...], ...]

    @property
    def n_matches(self) -> int:
        return sum(len(round_matches) for round_matches in self.rounds)


def round_robin_rounds(players: list[int]) -> tuple[tuple[Pair, ...], ...]:
    """Circle-method schedule: every pair meets once, every player plays once per round."""
    if len(players) < 2:
        raise ValueError("a group needs at least two players")
    rotation: list[int | None] = list(players)
    if len(rotation) % 2 == 1:
        rotation.append(None)
    n = len(rotation)
    rounds: list[tuple[Pair, ...]] = []
    for _ in range(n - 1):
        pairs = []
        for i in range(n // 2):
            first = rotation[i]
            second = rotation[n - 1 - i]
            if first is not None and second is not None:
                pairs.append((min(first, second), max(first, second)))
        rounds.append(tuple(pairs))
        rotation = [rotation[0], rotation[-1], *rotation[1:-1]]
    return tuple(rounds)


def build_schedule(groups: list[list[int]]) -> tuple[GroupSchedule, ...]:
    return tuple(GroupSchedule(round_robin_rounds(group)) for group in groups)


def total_matches(n_players: int) -> int:
    return n_players * (n_players - 1) // 2


def split_groups(players: list[int], n_groups: int) -> list[list[int]]:
    if n_groups < 1:
        raise ValueError("n_groups must be positive")
    if n_groups > len(players):
        raise ValueError("cannot have more groups than players")
    groups: list[list[int]] = [[] for _ in range(n_groups)]
    for index, player in enumerate(players):
        groups[index % n_groups].append(player)
    return groups


def simulate_makespan(
    schedule: tuple[GroupSchedule, ...],
    durations: list[list[list[float]]],
    courts: int,
) -> float:
    """Play the schedule on `courts` identical courts and return the finish time.

    A group's next round is released only when every match of its current round has
    finished. Courts are filled greedily in release order, so this is the wall-clock
    behaviour of a real court board rather than an idealised fluid schedule.
    """
    if courts < 1:
        raise ValueError("courts must be positive")
    n_groups = len(schedule)
    next_round = [0] * n_groups
    unfinished = [len(group.rounds[0]) if group.rounds else 0 for group in schedule]
    ready: deque[tuple[int, int, int]] = deque()
    for group_index, group in enumerate(schedule):
        if group.rounds:
            ready.extend(
                (group_index, 0, match) for match in range(len(group.rounds[0]))
            )
    free_courts = list(range(courts))
    heapq.heapify(free_courts)
    busy: list[tuple[float, int, int, int]] = []
    time = 0.0
    remaining = sum(group.n_matches for group in schedule)
    makespan = 0.0
    while remaining > 0:
        while free_courts and ready:
            group_index, round_index, match_index = ready.popleft()
            court = heapq.heappop(free_courts)
            finish = time + durations[group_index][round_index][match_index]
            heapq.heappush(busy, (finish, court, group_index, round_index))
            makespan = max(makespan, finish)
            remaining -= 1
        if not busy:
            raise RuntimeError("schedule is blocked with no match in play")
        time, court, group_index, round_index = heapq.heappop(busy)
        heapq.heappush(free_courts, court)
        unfinished[group_index] -= 1
        if unfinished[group_index] == 0:
            next_round[group_index] += 1
            new_round = next_round[group_index]
            group = schedule[group_index]
            if new_round < len(group.rounds):
                matches = group.rounds[new_round]
                unfinished[group_index] = len(matches)
                ready.extend(
                    (group_index, new_round, match) for match in range(len(matches))
                )
    return makespan
