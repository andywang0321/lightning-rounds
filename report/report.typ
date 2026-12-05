// report.typ — main report. Compile from the repository root:
//   typst compile --root . report/report.typ report/report.pdf
#set document(title: "Deuce and set play are nearly free; long targets are what cost time", author: "Andy Wang")
#set page(paper: "us-letter", margin: (x: 0.8in, y: 0.75in), numbering: "1")
#set text(font: "New Computer Modern", size: 9.6pt, lang: "en")
#set par(justify: true, leading: 0.57em)
#set heading(numbering: "1.1")
#show heading: set text(font: "Avenir Next", weight: "bold", size: 10.8pt)
#show heading: set block(above: 0.9em, below: 0.35em)
#set math.equation(numbering: "(1)")
#show figure.caption: set text(size: 8pt, fill: rgb("#44515c"))
#show figure: set block(breakable: false)
#set table(stroke: none, inset: (x: 4pt, y: 2pt))

#align(center)[
  #text(font: "Avenir Next", size: 16pt, weight: "bold")[
    Deuce and set play are nearly free; long targets are what cost time
  ]
  #v(2pt)
  #text(font: "Avenir Next", size: 9.6pt)[
    A point-level model and simulation of match formats for a weekly badminton round robin
  ]
  #v(2pt)
  #text(size: 8.4pt)[Andy Wang · December 2026]
  #v(1pt)
  #text(size: 8.2pt)[Code and results: #link("https://github.com/andywang0321/lightning-rounds")[github.com/andywang0321/lightning-rounds]]
]

This report chooses a match format for a time-constrained community badminton round robin. It models
each rally as a Bernoulli trial, builds games and best-of-$N$ matches from rallies, and simulates a
full court schedule. The reader needs only elementary probability. After the results they can estimate
the rallies and hours of a format and choose among the tested set. Values marked [V] come from the
accompanying Python experiment (`uv run python -m lightning_rounds`, seed 2026); [R] marks published
values that were not re-measured here. Numbers in §2–§4 are [V] unless marked [R].

+ A match costs *rallies*. The target score sets most of the bill; deuce adds little.
+ At equal skill, 3×11 to 15 needs 47 rallies against 44 for 1×25 sudden death; at club skill spread
  the two cost within 3% of the same time, and 3×11 restores deuce and set play.
+ Three sets of 9 to 13 are about 14% faster than the current format and still give three sets and deuce.
+ The ranking of the tested formats does not depend on the number of players or courts; pool size is
  the bigger tournament lever.

*Conventions.* “$3 times 11$ to 15” means best of three games to 11, win by two, capped at 15. “SD”
means sudden death. $p$ is the chance the stronger player wins a rally. Minutes use 20 s per rally,
60 s per match and 30 s per set; Appendix D varies those.

= Match time is rallies, not scoreboard points

A game is a race: the first player to reach $G$ points wins, and a win-by-two game additionally needs a
two-point lead until a cap $c$ ends it. With point-win probability $p$, the chance $W(a,b)$ that the
player at $a$ points beats the player at $b$, and the expected remaining rallies $E(a,b)$, satisfy
$W(a,b) = p W(a+1,b) + (1-p) W(a,b+1)$ and
$E(a,b) = 1 + p E(a+1,b) + (1-p) E(a,b+1)$, with terminal states fixed by the rule. The recursion is
exact and cheap.

Deuce is rare because it requires both players to reach $G-1$; its probability is the following [V]:
$ P_"deuce" = binom(2G-2, G-1) (p q)^(G-1) . $
Once at deuce, the expected extra rallies are $2/(p^2+q^2)$, which is 4 at even skill; deuce therefore
adds roughly $4 P_"deuce"$ rallies. That is small at 21 and larger only when the target is short.

A match is a best-of-$K$ race of independent games. Its win probability and expected set count follow
from the negative-binomial race, and
$ E["rallies"] = E["set count"] dot E["rallies per game"] . $
A set's duration is independent of the outcomes of earlier sets. A full round robin has
$M = N(N-1)/2$ matches and $S = max(ceil(M \/ m), N-1)$ slots on $m$ courts, so
$ T approx S (tau E["rallies"] + s_m + (E["set count"]-1) s_s) . $
Since $S$ depends on $N$ and $m$ but not on the format, the ranking of formats by mean time is
independent of players and courts; those variables scale the bill. Appendix A gives the formulas and
the cap handling.

Skill is persistent: player $i$ has a logit skill $theta_i ~ N(0, sigma^2)$ and
$ p_(i j) = 1/(1+e^(-(theta_i - theta_j))) . $
With $sigma = 0.45$ a random pair spans roughly $p in [0.35, 0.65]$. Persistence is irrelevant to
*total duration*: a round robin sums one independent match per pair, so only the marginal distribution
of $p$ matters. It matters for fairness and for the story a player tells about a bad week.

#figure(
  image("../figures/fig_match_duration.png", width: 94%),
  caption: [
    Left: expected rallies per match when the two players are equal (hollow marker) and when the stronger
    player wins 65% of rallies (filled marker). Right: match minutes over a mixed club
    ($sigma_theta = 0.45$); white dot = median, dark tick = P90. [V]
  ],
) <fig:rallies>

= Deuce costs little; targets and sets cost a lot

@fig:rallies separates the two levers. At equal skill, one set to 21 needs 37.2 rallies; one set to 25
needs 44.4, 19% more. The current stopgap is therefore *slower* than the standard game it replaced.
Three sets of 11 need 47.0 rallies, 26% more than one set to 21 and 6% more than one set to 25; three
sets of 9 need 38.0, the same rally budget as one set to 21 but with three sets and deuce instead of one
set.

Deuce is cheap in expectation. Replacing 3×11 sudden death with 3×11 to 15 adds 1.3 rallies at equal
skill (2.8%) and 0.1 minutes at a mixed club; replacing 1×21 sudden death with 1×21 to 30 adds 0.3
rallies. What sudden death buys is a shorter worst case, not a shorter evening. What costs time is the
target and the number of races: a third set restarts the race and adds about half a target, which is
why three sets of 11 are longer than one set of 21, and three sets of 21 are far longer than three sets
of 15.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    align: (left, center, center, center, center, center),
    table.header(
      [*format*], [*rallies* \ even / 65%], [*minutes* \ median (P90)], [*deuce* \ matches],
      [*upset* \ at 60/40], [*sets*],
    ),
    table.hline(stroke: 0.8pt),
    [3×21 to 30], [93 / 66], [26.3 (38.7)], [12%], [2.4%], [2.20],
    [3×15 to 21], [65 / 48], [19.3 (28.0)], [17%], [4.5%], [2.23],
    [3×11 to 15], [47 / 36], [14.6 (20.7)], [22%], [7.2%], [2.25],
    [3×11 sudden death], [46 / 36], [14.5 (20.3)], [0%], [8.1%], [2.26],
    [3×9 to 13], [38 / 30], [12.3 (17.3)], [26%], [9.1%], [2.27],
    [3×7 to 11], [29 / 23], [10.0 (14.0)], [31%], [11.7%], [2.29],
    [1×21 to 30], [37 / 32], [12.2 (14.3)], [6%], [9.1%], [1.00],
    [1×25 sudden death], [44 / 38], [14.3 (16.7)], [0%], [7.8%], [1.00],
    table.hline(stroke: 0.8pt),
  ),
  caption: [
    Match-level results. Rallies are exact; minutes, P90 and deuce share are 40,000 Monte Carlo
    matches at $sigma_theta = 0.45$; “upset” is the chance a 60% rally player loses. All values [V].
    Five-set formats are omitted: 5×7 sudden death costs 15.0 minutes (P90 21.3) and 5×11 to 15 costs
    22.7 minutes (P90 33.0).
  ],
) <tab:formats>

= At club strength, three sets of 11 cost the time of one set to 25

Simulating 24 players in four round-robin pools of six on four courts (60 matches, 1,200 simulated
evenings) gives @fig:tournament. The current 1×25 sudden death finishes at a median 3.66 h (P90 3.77).
Three sets of 11 to 15 finish at 3.76 h (P90 3.97): 2.7% slower at the median and 5% slower at P90, but
with deuce in 22% of matches and a deciding third set in half of evenly matched ones. Three sets of 9 to
13 finish at 3.16 h (P90 3.34), 14% faster than the current format. Three sets of 7 to 11 finish at
2.57 h, but with 11.7% upsets at a 60/40 rally edge and sets that many players will find too short.

Fairness does not collapse at these lengths: at a 60/40 rally edge the current format produces 7.8%
upsets, 3×11 to 15 produces 7.2%, and 3×9 to 13 and 1×21 to 30 both produce 9.1%. The rally budget, not
the arrangement, sets the discrimination. Repeating the simulation as a 16-player and as a 24-player
single round robin gives the same ranking; only the schedule friction changes.

#figure(
  image("../figures/fig_tournament.png", width: 92%),
  caption: [
    Left: simulated tournament hours for 24 players in four pools of six on four courts (1,200 evenings;
    dot = median, tick = P90, dashed = 3.5 h booking). Right: the same 3×11 to 15 format with 24 players
    split into different pool sizes. [V]
  ],
) <fig:tournament>

= Pool size is the bigger lever

In the same experiment, 24 players in one round-robin pool need 276 matches and 19.2 h; four pools of
six need 60 matches and 3.76 h; six pools of four need 36 matches and 2.31 h. Pool size enters the match
count quadratically, while the format changes match time by tens of percent. If the hall is the binding
constraint, reorganising the brackets buys more than any scoring change. The cost is competitive: a
four-player pool gives each player only three matches, and standings become noisier. The estimate
$T approx (M\/m)(tau R + s_m + (E[N]-1)s_s)$ is a lower bound; friction is 2–3% when pools give the
scheduler many independent matches, and up to 17% for a synchronised 24-player single round robin.

= Practical scorecard

*Recommended: 3×11 to 15.* Three sets are familiar, the scoreboard keeps one target, and the cap at
15 holds the longest set to 29 points. Deuce appears in about 22% of club matches (38% if the club is
evenly matched), the deciding set in half. Time is within a few percent of the current format; the tail
is longer, so book four hours rather than 3.8 for a 24-player, four-court evening.

*If time must fall: 3×9 to 13.* It is the same rally budget as one set to 21 but restores both set
strategy and deuce, at 12.3 minutes per match. Nine-point sets feel short and a quarter of matches
contain a deuce; that is the price of finishing a 24-player evening in 3.3 h at P90.

*Minimal change: 1×21 to 30.* It is 15% faster than the current 1×25 sudden death, restores deuce and
the familiar 21-point rhythm, and BWF keeps 3×21 as an approved alternate system after the 2027 switch
[R]. It does not restore set strategy, and a single bad start is fatal.

*Avoid.* 1×25 sudden death is the slowest one-set format in typical play, has no deuce, and its target
matches neither the 21-point nor the 15-point habit; its only advantage, a bounded worst case, does not
survive the P90 comparison with 1×21. 3×15 to 21 is the official format from January 2027 [R] and the
closest preparation for next season, but at 19.3 minutes per match it needs 5.0 h for this field. Five-set
formats add changeovers and scoring mistakes without buying time: 5×7 sudden death is no faster than
3×11 to 15, and 5×11 to 15 (the BWF's 2021 proposal) is 59% slower and was rejected [R]. 3×11 sudden
death saves 2% of rallies and gives up deuce: a poor trade. 3×7 to 11 is the emergency option.

= What this analysis does not show

Absolute minutes rest on an elite calibration (about 33-minute 3×21 matches [R]); amateur dead time may
be longer, so rallies are more portable than minutes. Set overhead is the main uncertainty: at 60 s per
set 3×11 to 15 is 7% slower than 1×25 sudden death, at 20 s it is faster (Appendix D). The skill spread
$sigma_theta=0.45$ is assumed, not measured. Deuce and deciding-set frequencies are proxies for
enjoyment, not measured enjoyment, and the model omits warm-up, rest, and finals.

= Recommendation

#block(
  fill: rgb("#eef4f5"),
  inset: (x: 9pt, y: 5pt),
  radius: 2pt,
  width: 100%,
)[
  Adopt *3×11 to 15* for the weekly event. It removes the 25-point compromise and gives back deuce and
  set play at essentially the current time. Book four hours at P90 for this field; if the hall gives
  only 3.5 hours, move to *3×9 to 13* or split into six pools of four. Retire 1×25 sudden death and do
  not adopt 3×15 for this event yet.
]

#pagebreak()
#heading(numbering: none)[References]
#set text(size: 8.5pt)
#set par(leading: 0.55em)
+ Badminton World Federation. _Laws of Badminton_, v5.0, 26 April 2025, Law 7.
  #link("https://extranet.bwf.sport/docs/document-system/81/1466/1470/Section%204.1%20-%20Laws%20of%20Badminton%20-%2026%20April%202025%20V5.0%20(2).pdf")
+ Badminton World Federation. “Key Changes Under the 3×15 Scoring System,” 26 April 2026.
  #link("https://bwfbadminton.com/news-single/2026/04/26/key-changes-under-the-3x15-scoring-system")
+ Badminton World Federation. “Badminton Scoring System Remains Unchanged,” 22 May 2021.
  #link("https://bwfbadminton.com/news-single/2021/05/22/badminton-scoring-system-remains-unchanged/")
+ Esposito, F., Pugliese, L., et al. “Physiological profile and energy expenditure of high level
  badminton players.” Università degli Studi di Milano / BWF, 2016.
  #link("https://development.bwfbadminton.com/wp-content/uploads/2016/08/Final_Esposito-et-al._Universit%c3%a0-degli-Studi-di-Milano.pdf")

#heading(numbering: none)[Appendix A: derivation]

Write $s = W(0,0)$ for one game. A best-of-$K$ match ends after $j$ sets when the winner takes the
last set and exactly $K-1$ of the preceding $j-1$ sets:
$ P_"match" = sum_(j=K)^(2K-1) binom(j-1, K-1) s^K (1-s)^(j-K) . $
The expected set count follows from $E[N] = sum_(j>=0) Pr(N > j)$, where the match is still alive
after $j$ sets when neither side has $K$ wins:
$ E[N] = K + sum_(j=K)^(2K-2) sum_(i=0)^(K-1) binom(j,i) s^i (1-s)^(j-i) . $ For a capped win-by-two game the recursion in §1 is evaluated
over scores $0 <= a,b <= c$; a state is terminal when a side reaches $c$, or when a side has $G$ points
and leads by two. For a sudden-death game the terminal set is $a=G$ or $b=G$. The deuce-reach
probability is unchanged by the cap because the path to $(G-1,G-1)$ never visits the cap. A cap of 30
in a 21-point game therefore changes only the tail beyond 29–29; the no-cap formulas in §1 are accurate
to well under one rally for the formats tested.

#heading(numbering: none)[Appendix B: reproduction]

#set text(size: 8.5pt)
#table(
  columns: (auto, 1fr),
  table.header([*item*], [*value*]),
  table.hline(stroke: 0.8pt),
  [code], [`src/lightning_rounds/` (scoring, simulate, tournament, metrics, figures)],
  [run], [`uv run python -m lightning_rounds`],
  [tests], [`uv run pytest -q` (22 tests)],
  [lint], [`uv run ruff check src tests` and `ty check src`],
  [figures], [`uv run python -m lightning_rounds.figures`],
  [seeds], [`2026` for every generator; 1,200 tournament evenings per scenario],
  [environment], [Python 3.15.2, NumPy 2.5.5, Matplotlib 3.11.2, Seaborn 0.13.2],
  [report], [`typst compile --root . report/report.typ report/report.pdf`],
  table.hline(stroke: 0.8pt),
)

The exact game law is checked against 20,000 simulated matches in `tests/test_scoring.py`; the
round-robin scheduler is checked to meet each pair once and not to start a round early in
`tests/test_tournament.py`. `results/match_metrics.csv` and `results/tournament_summary.csv` hold every
number printed here; `results/metadata.json` records the versions and seed.

#heading(numbering: none)[Appendix C: external check]

Esposito et al. found that 5×11 reduced rallies from 105±8 to 90±6 while total match duration stayed
near 32 minutes (1987±388 s versus 1910±193 s) [R]. Our model reproduces the rally reduction (5×11 to
15 predicts 61 rallies against 74 for 3×21 at a mixed club) but under-predicts the dead time that 5×11
adds. That is why this report ranks formats by rallies and treats minutes as a calibrated overlay.

#heading(numbering: none)[Appendix D: sensitivity]

#set text(size: 8.5pt)
Tournament hours at P50 for the main scenario under alternative timing assumptions. Rows vary the
seconds per rally; columns the seconds per set change. The match-level conclusion is stable; the only
close comparison is 3×11 to 15 against 1×25 sudden death, which crosses near 20 s per set.

#table(
  columns: (auto, auto, auto, auto, auto, auto),
  align: (left, center, center, center, center, center),
  table.header([*τ (s/rally)*], [*set (s)*], [*1×25 SD*], [*3×11–15*], [*3×9–13*], [*1×21–30*]),
  table.hline(stroke: 0.8pt),
  [15], [0], [2.82], [2.77], [2.32], [2.41],
  [15], [30], [2.82], [2.93], [2.48], [2.41],
  [20], [0], [3.68], [3.61], [3.00], [3.13],
  [20], [30], [3.68], [3.77], [3.17], [3.13],
  [20], [60], [3.68], [3.93], [3.33], [3.13],
  [25], [60], [4.53], [4.77], [4.02], [3.85],
  table.hline(stroke: 0.8pt),
)
