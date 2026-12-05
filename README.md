# Lightning rounds

Match-format design for a time-constrained community badminton round robin.

The weekly event has outgrown its schedule. Three games to 15, then one game to 25, then sudden
death all compressed the match, but the last two removed deuce and the three-set strategic layer that
players value. This project asks a narrower question: which scoring format gives the most badminton
per hour? It answers with a point-level probability model, an exact game/match law, and a Monte Carlo
tournament simulation. The technical report states the analysis; the two-page proposal in `proposal/` is the version to hand
to the organizers; the explainer in `explainer/` is the first-principles version for a general reader.

**Headline result.** At a realistic club skill spread, **three sets of 11 with deuce to 15 cost the
same time as one set to 25 sudden death** (3.76 h vs 3.66 h median for 24 players in four pools of six
on four courts), while restoring deuce in 22% of matches and a deciding third set in half. **Three sets
of 9 with deuce to 13** are about 14% faster (3.16 h) and keep both features. One set to 21 is also
faster than the current stopgap, but drops set play. Pool size is a larger lever than format: the same
24 players need 19.2 h in one pool and 3.76 h in four pools of six.

## Quick start

Requires [uv](https://docs.astral.sh/uv/) and Python 3.15 (uv can fetch it).

```bash
uv sync
uv run pytest -q                      # 22 tests
uv run python -m lightning_rounds     # metrics + tournament results -> results/
uv run python -m lightning_rounds.figures   # figures/ (needs results/)
uv run python -m lightning_rounds.deck_figures   # deck exhibit versions
uv run python -m lightning_rounds.explainer_figures   # explainer figures
typst compile --root . report/report.typ report/report.pdf
typst compile --root . proposal/proposal.typ proposal/proposal.pdf
typst compile --root . deck/deck.typ deck/deck.pdf
typst compile --root . explainer/explainer.typ explainer/explainer.pdf
```

If you run inside a sandbox that blocks `~/.cache`, keep the caches in the repository:

```bash
export UV_CACHE_DIR="$PWD/.uv-cache" MPLCONFIGDIR="$PWD/.cache/mpl"
```

## What is here

| path | contents |
|---|---|
| `src/lightning_rounds/scoring.py` | exact game law by backward induction; exact match win probability and expected set count |
| `src/lightning_rounds/formats.py` | the ten candidate formats |
| `src/lightning_rounds/simulate.py` | vectorised Monte Carlo for games and best-of-N matches |
| `src/lightning_rounds/skills.py` | persistent logit skill model (`p_ij = logistic(θ_i − θ_j)`) |
| `src/lightning_rounds/tournament.py` | circle-method round robin and a court-level makespan simulator |
| `src/lightning_rounds/metrics.py` | expected rallies, minutes, separation edge, upset rate |
| `src/lightning_rounds/scenarios.py` | the tournament scenarios, layouts and makespan experiment |
| `src/lightning_rounds/experiment.py` | experiment driver; writes `results/` |
| `src/lightning_rounds/figures.py`, `tournament_figures.py` | Seaborn figures |
| `tests/` | executable specification for the laws, scheduler and simulator |
| `report/report.typ`, `report/report.pdf` | the three-page technical report and its appendix |
| `proposal/proposal.typ`, `proposal/proposal.pdf` | the two-page organizer-facing proposal |
| `deck/deck.typ`, `deck/deck.pdf`, `deck/storyboard.md`, `deck/design-notes.md` | the 10-slide MBB-style client deck, its ghost-deck storyline and design rationale |
| `explainer/explainer.typ`, `explainer/explainer.pdf` | the first-principles explainer: The Scoreboard Is a Random Walk |

Results are written to `results/` and are deterministic: seed 2026, 1,200 simulated evenings per main
scenario, 40,000 simulated matches per format for the distributions. `results/metadata.json` records
versions and parameters.

## Model in one paragraph

A rally is a Bernoulli trial: the stronger player wins it with probability `p`. A game is a race to
`G` points; a win-by-two game needs a two-point lead until a cap `c` ends it. The probability of
winning a game and the expected rallies in it solve a two-dimensional backward recursion over the
score. Deuce is rare because both players must reach `G−1`, and its expected extension is
`2/(p²+q²)` rallies. A match is a best-of-K race of independent games, so expected rallies are
expected set count times expected game rallies. A tournament with `N` players has `N(N−1)/2` matches;
on `m` courts the makespan is approximately `ceil(M/m)` match-slots times the mean match, plus fixed
per-match and per-set overhead. The exact ranking argument is in the report: the number of players and
courts scale time but do not change which format is cheapest.

**Skills.** Each player gets one persistent logit skill for the tournament; a match's point-win
probability is `logistic(θ_i − θ_j)` with `σθ = 0.45`. Persistence is realistic and matters for
standings, but total tournament duration depends only on the marginal distribution of matchup `p`,
because a round robin sums one independent match per pair. The experiment also reports equal-skill
numbers, which bracket the other end.

**Timing.** Minutes use 20 s per rally (elite 3×21 matches are about 33 minutes for ~105 rallies),
60 s per match and 30 s per set. These are calibrated overlays, not measurements of a community club.
Rallies are the portable unit; Appendix D of the report gives the sensitivity band, including the
crossover where 3×11 to 15 becomes slower than 1×25 sudden death.

## Which assumptions were added

The prompt left three choices open:

1. **Persistent skill rather than a fresh random `p` per match.** A club pair meets once, and a player
   who is strong in round 1 is strong in round 5. This also makes the fairness question meaningful.
2. **Fixed per-set and per-match overhead.** Without them, a five-set format looks artificially cheap.
   They are parameters, not fitted constants.
3. **A single-night simulation with round-robin pools and a court-level scheduler.** Player rest,
   warm-up and finals are omitted; the report says so.

## Writing choices: what was kept from the style guide and what was dropped

Kept: claim-stating headings; definitions before use; every quantitative claim carries a provenance
mark ([V] for reproduced, [R] for reported and not re-checked); exact values beside simulated ones;
a "what the numbers do not show" section; a compiled PDF inspected page by page. The report leads with
the decision, not the method, because the reader is a tournament organiser rather than a mathematics
student.

Dropped or adapted: the page-1 glossary of six symbols (a three-page report cannot afford it, so
notation is introduced where used and the full derivation sits in the appendix); the requirement that
every abstract statement have a worked example within a page (the running example is the 24-player,
four-court evening, used throughout); Axler-style block boxes (the report uses one tinted
recommendation box, and the argument does not depend on colour); and the "derive, don't cite" rule for
literature numbers, where the BWF rules and the Esposito study are necessarily reported [R] rather than
reproduced. The style guide's insistence on short sentences and one idea per paragraph was kept.

## Limitations

- Timing calibration comes from elite matches; a community point may be shorter or the dead time
  longer. The ranking by rallies is robust; the absolute minutes are less so.
- Deuce frequency and deciding-set frequency are proxies for enjoyment, not measured enjoyment.
- The scheduler models court and round constraints, not warm-up, rest between a player's matches, or
  knockout finals.
- `σθ = 0.45` is an assumption. Equal-skill values are reported alongside the mixed-club values.

## Tooling

Runtime dependencies are deliberately few: `numpy`, `matplotlib`, `seaborn`. Development uses
`pytest`, `ruff` and Astral's `ty` (installed separately; `ty` is not a PyPI dependency here).
The package targets Python 3.15 and is built with `uv_build`.
