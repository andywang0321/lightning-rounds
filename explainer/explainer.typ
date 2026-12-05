// explainer.typ — first-principles explainer. Compile from the repository root:
//   typst compile --root . explainer/explainer.typ explainer/explainer.pdf
#set document(title: "The Scoreboard Is a Random Walk", author: "Andy Wang")
#set page(
  paper: "us-letter",
  margin: (x: 1.0in, y: 0.82in),
  fill: rgb("#fbf9f4"),
)
#set text(font: "New Computer Modern", size: 10.8pt, fill: rgb("#14213d"), lang: "en")
#set par(justify: true)
#set math.equation(numbering: "(1)")

#let ink = rgb("#14213d")
#let teal = rgb("#1b998b")
#let coral = rgb("#e4572e")
#let gold = rgb("#e9c46a")
#let muted = rgb("#6c7a89")
#let paper = rgb("#fbf9f4")
#let tint-teal = rgb("#eaf3f1")
#let tint-gold = rgb("#fbf3e0")
#let hairline = rgb("#d8ddd9")

#let running-header = context [
  #set text(size: 7.4pt, fill: muted)
  #grid(columns: (1fr, auto), align: (left + bottom, right + bottom))[
    #text(tracking: 0.08em)[THE SCOREBOARD IS A RANDOM WALK]
  ][
    #text(tracking: 0.08em)[LIGHTNING ROUNDS · AN EXPLAINER]
  ]
  #v(2pt)
  #line(length: 100%, stroke: 0.4pt + hairline)
]

#set page(header: running-header, footer: context [
  #set text(size: 8pt, fill: muted)
  #grid(columns: (1fr, auto))[
    #text(size: 7.4pt)[Andy Wang · December 2026]
  ][
    #text(size: 8pt)[#counter(page).display()]
  ]
])

#let kicker(body) = text(size: 8pt, weight: "bold", fill: teal, tracking: 0.15em, upper(body))
#let chapter(num, label, title, body, subtitle: none) = {
  v(2pt)
  grid(
    columns: (auto, 1fr),
    column-gutter: 16pt,
    align: (left + top, left + top),
  )[
    #text(font: "Avenir Next", size: 40pt, weight: "bold", fill: teal)[#num]
  ][
    #v(2pt)
    #kicker(label)
    #v(3pt)
    #text(font: "Avenir Next", size: 23pt, weight: "bold")[#title]
    #if subtitle != none {
      v(4pt)
      text(size: 11pt, fill: muted, style: "italic")[#subtitle]
    }
  ]
  v(7pt)
  line(length: 100%, stroke: 0.9pt + hairline)
  v(10pt)
  body
}

#let keyidea(title, body) = block(
  width: 100%,
  fill: tint-teal,
  inset: (x: 12pt, y: 9pt),
  radius: 2pt,
)[
  #text(size: 7.8pt, weight: "bold", fill: teal, tracking: 0.12em)[#upper(title)]
  #v(3pt)
  #body
]

#let pause(body) = block(
  width: 100%,
  fill: tint-gold,
  inset: (x: 12pt, y: 8pt),
  radius: 2pt,
)[
  #text(size: 7.6pt, weight: "bold", fill: rgb("#a56a12"), tracking: 0.12em)[PAUSE AND PREDICT]
  #v(3pt)
  #body
]

#let small(body) = text(size: 8.6pt, fill: muted)[#body]

// ---------------------------------------------------------------- cover
#set page(header: none, footer: none)
#align(center)[
  #v(0.2in)
  #text(font: "Avenir Next", size: 9pt, weight: "bold", fill: teal, tracking: 0.16em)[
    LIGHTNING ROUNDS · A FIRST-PRINCIPLES EXPLAINER
  ]
  #v(0.32in)
  #text(font: "Avenir Next", size: 32pt, weight: "bold")[
    The Scoreboard Is a Random Walk
  ]
  #v(0.12in)
  #text(font: "Avenir Next", size: 13.5pt, fill: muted)[
    What badminton can teach us about probability, time, and fairness
  ]
  #v(0.2in)
  #block(width: 72%)[
    #text(size: 10.5pt, style: "italic", fill: muted)[
      A point is a step. A game is a race to an edge. A tournament is a schedule of many such races.
    ]
  ]
  #v(0.2in)
  #image("../figures/explainer_paths.png", width: 54%)
  #v(0.08in)
  #text(size: 8.2pt, fill: muted)[
    Every game is a path up and to the right. The edges are where it ends.
  ]
  #v(0.22in)
  #text(size: 9.2pt, fill: muted)[Andy Wang · December 2026]
]
#pagebreak()

// ---------------------------------------------------------------- chapter 1
#chapter("01", "The setup", "A point is a weighted coin")[
  A badminton score looks like a story about skill. Mathematically, it is a story about coin flips.

  Pick two players, $A$ and $B$. Suppose that on every rally, $A$ wins with probability $p$ and $B$
  wins with probability $q = 1-p$, independently of everything before. If $p = 0.6$, then $A$ wins
  six rallies in ten on average; if $p=0.5$, the two players are evenly matched. The whole model is
  that one sentence. Everything else in this explainer is bookkeeping.

  The bookkeeping is a grid. Put $A$'s points on the horizontal axis and $B$'s on the vertical. A
  rally moves the score one step right (A wins) or one step up (B wins). A game starts at the
  bottom-left corner and ends when the path hits an edge: in a game to $G$ points, the right edge is
  $A=G$ and the top edge is $B=G$. @fig-paths shows nine possible games to seven points.

  #figure(
    image("../figures/explainer_paths.png", width: 74%),
    caption: [
      Nine possible games to seven points. A step right is a point for A; a step up is a point for B.
      The bold path is one game that ends 7–6. Every path has its own probability, but paths that
      finish at the same score have the same probability only when $p=1/2$.
    ],
  ) <fig-paths>

  If a particular path has $a$ points for $A$ and $b$ points for $B$, its probability is
  $p^a q^b$: multiply the probability of each step. The score at the end tells you $a$ and $b$, but
  not how many paths ended there. That missing multiplicity is the first place where combinatorics
  enters. For example, a game that ends 3–1 can follow three different paths: the last point must be
  $A$'s third, and among the first three points $A$ wins two. So the probability of a 3–1 win is
  $3 p^3 q$, not $p^3 q$.

  #keyidea("The one assumption")[
    Rallies are independent and each has the same probability $p$. The length of a rally does not
    depend on the score. That is a model, not a law of nature; it is the model we can solve, and the
    one the tournament data can test.
  ]
]

// ---------------------------------------------------------------- chapter 2
#chapter("02", "One game", "A race to the edge")[
  Let $W(a,b)$ be the probability that $A$ wins from score $(a,b)$. The scoreboard has no memory: the
  chance of winning from $(a,b)$ depends only on $(a,b)$, not on how the players arrived. So $W$
  satisfies the recurrence
  $ W(a,b) = p W(a+1,b) + q W(a,b+1), $
  with boundary values $W(G,b)=1$ and $W(a,G)=0$ in a game to $G$ points. The same recurrence computes
  the expected number of rallies left, $E(a,b)$:
  $ E(a,b) = 1 + p E(a+1,b) + q E(a,b+1), $ <eq-recurrence>
  with $E=0$ on the edges. Read @eq-recurrence as: the next rally always costs one, and then the game
  continues from the new score with probability $p$ or $q$.

  The recurrence is small enough to solve by hand for a tiny game. Take $G=3$ and $p=q=1/2$. The
  possible endings are 3–0, 3–1, and 3–2, with probabilities $1/8$, $3/16$, and $3/16$. The expected
  number of points is therefore
  $ 3 dot 1/8 + 4 dot 3/16 + 5 dot 3/16 = 4.125. $
  A game to three points takes 4.125 rallies on average — more than three, because the loser usually
  gets some points in before the end.

  For a general target $G$, condition on the final score. If $A$ wins with $B$ on $k$ points, the
  last point is $A$'s $G$-th, and the first $G+k-1$ points contain exactly $G-1$ points for $A$. The
  number of such sequences is $binom(G+k-1,k)$, so
  $ Pr(A " wins") = sum_(k=0)^(G-1) binom(G+k-1,k) p^G q^k. $
  This is the negative-binomial distribution wearing a scoreboard. The same idea, with a two-point
  lead required at the end, gives the win-by-two game; the only new boundary is that the game does
  not stop at $G$ points unless the lead is two.

  #pause[
    Before reading on: why does a game to 21 take 37 rallies on average, rather than 21? Try to answer
    in terms of the grid. (The game does not end when $A$ reaches 21; it ends when $A$ reaches 21 *or*
    $B$ does. The losing path also has to be long enough to be interesting.)
  ]
]

#figure(
  image("../figures/explainer_length.png", width: 96%),
  caption: [
    Expected rallies in one game at even skill, from exact recursion. Going from 21 to 25 points adds
    about seven rallies per game. Turning on deuce adds about half a rally at 21 points: the orange
    and teal lines almost coincide.
  ],
) <fig-length>

// ---------------------------------------------------------------- chapter 3
#chapter("03", "Deuce", "The drama is a geometric series")[
  Deuce is the part of badminton that feels most consequential. It is also mathematically the most
  forgiving.

  To reach deuce in a game to $G$, both players must arrive at $G-1$ points. A path to $(G-1,G-1)$
  has $2G-2$ steps, of which $G-1$ are A-points; the number of such paths is
  $binom(2G-2,G-1)$, and each has probability $(p q)^(G-1)$. So
  $ P_"deuce" = binom(2G-2,G-1) (p q)^(G-1). $
  At even skill this is 12.5% for a game to 21, 17.6% for a game to 11, and 22.6% for a game to 7.
  Short games reach deuce more often because the deuce score is closer to the start.

  Once the score is 20–20, each pair of rallies either ends the game or returns to 20–20. The pair
  ends it with probability $p^2+q^2$ (two points for the same player); otherwise, with probability
  $2 p q$, the score returns to deuce. If $D$ is the expected number of extra rallies, then
  $ D = 2 + 2 p q D, $ so $D = 2/(p^2+q^2)$. At even skill that is exactly 4 rallies.

  Put the two facts together: deuce occurs in about one game in eight, and when it occurs it adds
  about four rallies. The expected contribution is therefore about half a rally. That is why the
  orange and teal lines in @fig-length almost touch. Deuce is a rare branch that is cheap in
  expectation — even though it is where the drama lives.

  #keyidea("Sudden death is a tail treatment")[
    Removing deuce truncates the rare long games. It barely changes the typical game. If your goal is
    to shorten the *average* match, sudden death is the wrong lever; if your goal is to cap the
    worst case, it works.
  ]
]

// ---------------------------------------------------------------- chapter 4
#chapter("04", "Sets", "A set is a restart")[
  A set is a fresh race. If $A$ wins a single game with probability $s$, then a best-of-three match
  is won by taking two of three games, and its win probability is
  $ s^2 + 2 s^2 q = s^2(1+2q). $
  The number of sets is 2 unless the first two sets are split, which happens with probability $2 s q$;
  so at even skill the expected number of sets is $2 + 2 dot (1/2) dot (1/2) = 2.5$.

  Set durations are independent of each other and of earlier results, so the expected number of
  rallies in a match is the expected number of sets times the expected number of rallies in a set:
  $ E["match rallies"] = E["sets"] dot E["game rallies"]. $
  This is the most useful equation in the whole project. It separates the two decisions: *how long
  is each race* and *how many races do we run*.

  At even skill, a race to $G$ costs roughly $1.7G$ rallies. A best-of-three match runs 2.5 races on
  average, so its total is roughly $4.25G$ rallies. That single approximation explains the whole
  table in @fig-sets: three sets of 9 cost about $4.25 times 9 = 38$ rallies, exactly the cost of one
  set to 21; three sets of 11 cost about 47, the cost of one set to 25; three sets of 15 cost about
  64, and three sets of 21 about 89. The precise numbers are 38, 47, 65, and 93.

  #figure(
    image("../figures/explainer_sets.png", width: 96%),
    caption: [
      Expected rallies per match at even skill. The two comparisons that matter for the tournament:
      three sets of 9 cost the same as one game to 21, and three sets of 11 cost the same as one game
      to 25.
    ],
  ) <fig-sets>

  #keyidea("The rule of thumb")[
    A set is not free: each set restarts the race, and a best-of-three match multiplies the per-game
    cost by 2.5. The target sets the size of the bill; the number of sets sets the multiplier.
  ]
]

// ---------------------------------------------------------------- chapter 5
#chapter("05", "Fairness", "More rallies are more evidence")[
  Where does $p$ come from? Give each player a persistent skill $theta_i$ and let
  $ p_(i j) = 1/(1+e^(-(theta_i-theta_j))). $ Equal skills give $p=1/2$; a skill gap moves $p$ away
  from one half. This is the Bradley–Terry model, the same logistic idea used in chess and many
  ranking systems.

  A match is a noisy measurement of that skill gap. More rallies give the stronger player more
  chances to show the gap; fewer rallies leave more room for luck. @fig-fairness makes the point. At
  a 60/40 rally edge, one game to 21 gives the stronger player about a 91% chance to win; three sets
  of 11 gives about 93%; three sets of 7 gives only about 88%. The differences are not enormous, but
  they are systematic, and they matter for a round-robin standings table.

  #figure(
    image("../figures/explainer_fairness.png", width: 92%),
    caption: [
      Probability that the stronger player wins the match, as a function of the per-rally edge. The
      shorter the format, the flatter the curve: skill matters less, and upsets are more common.
    ],
  ) <fig-fairness>

  There is a clean way to see why. Each rally is a small piece of evidence: if $A$ wins it, the
  log-odds in favour of $A$ move by $log(p/q)$. A match accumulates that evidence until one side
  reaches the target. Longer formats accumulate more evidence. Deuce adds only a little evidence;
  the number of sets and the target add much more. That is the trade-off: time buys discrimination,
  and the interesting design question is how to spend the time.

  #pause[
    A 60/40 rally edge is a substantial skill gap, yet even a short format gives the stronger player
    a large chance to win. Why is the match-win curve so steep near $p=0.6$? (Because a match is many
    rallies, not one; the evidence compounds.)
  ]
]

// ---------------------------------------------------------------- chapter 6
#keyidea("Three results to carry forward")[
    A game is a race; its target sets the typical number of rallies. Deuce is a rare, short branch.
    A best-of-three match multiplies the per-game cost by about 2.5. Keep those three facts in mind;
    the tournament layer adds only one more idea: an evening is a maximum, not an average.
  ]

#pagebreak()
#chapter("06", "The tournament", "An evening is a maximum, not an average")[
  A round robin with $N$ players has $N(N-1)/2$ matches: every pair meets once. With $m$ courts and
  an average match length $T$, a fluid estimate of the evening is
  $ "evening" approx (N(N-1)/2m) dot T. $
  The formula is a lower bound: matches cannot be packed perfectly, and the evening ends when the
  last court finishes. The maximum of many random match lengths is longer than the average match,
  and the gap grows with the number of matches.

  The bigger surprise is how strongly the bracket structure matters. Split 24 players into four
  pools of six and the match count falls from 276 to 60. On four courts, the simulated median falls
  from 19.2 hours to 3.8 hours. Halving the pool size roughly halves the number of matches; the
  format changes the per-match time by tens of percent, but the bracket changes the count by a factor
  of four.

  #figure(
    image("../figures/explainer_pool.png", width: 92%),
    caption: [
      Simulated tournament hours for 24 players on four courts as the pool size changes. One pool of
      24 needs 276 matches; six pools of four need 36. The curve is quadratic in pool size, not linear.
    ],
  ) <fig-pool>

  The simulation behind @fig-pool draws a skill for every player, simulates every rally of every
  match, schedules the matches on courts, and records the time the last court goes idle. Repeating
  that 1,200 times gives a distribution of possible evenings, not a single number. That is why the
  report quotes a median and a 90th percentile: the typical evening and the slow evening are
  different objects.

  #keyidea("Two scales, two levers")[
    The number of players and courts scales the evening but does not change which format is cheapest.
    The ranking of formats is invariant; the bracket size is the bigger schedule lever. This is why a
    format decision should not be asked to fix a bracket problem.
  ]
]

// ---------------------------------------------------------------- chapter 7
#chapter("07", "The answer", "Spend the rally budget on structure")[
  The tournament's question was practical: which format gives the most badminton per hour? The
  mathematics gives a sharp answer.

  At a realistic club skill mix, *three sets of 11 with deuce to 15* cost about the same typical
  evening as one set of 25 sudden death: 3.8 hours against 3.7 in the simulation, a difference
  smaller than the normal week-to-week variation. In exchange, deuce returns in roughly one match in
  five, a deciding third game in roughly one match in four, and the stronger player wins no less
  often. *Three sets of 9 with deuce to 13* cost about 3.2 hours — the same rally budget as one game
  to 21, but with the structure and the deuce finish restored.

  The recommendation in the report follows from three lessons:

  + *The target sets the bill.* A 25-point game is longer than a 21-point game, not shorter. If time
    is the constraint, lower the target or the number of sets before touching deuce.
  + *Deuce is cheap.* It is a rare, short branch. Removing it saves about 1% of rallies, not 20%.
  + *Structure is where the experience lives.* Three shorter sets cost about the same as one long set
    but give players a tactical layer and a finishing sequence they recognise.

  #block(width: 100%, fill: tint-teal, inset: (x: 14pt, y: 11pt), radius: 2pt)[
    #text(font: "Avenir Next", size: 15pt, weight: "bold")[
      The target sets the bill. \ The number of sets sets the multiplier. \ Deuce is almost free.
    ]
  ]

  #v(8pt)
  #small[
    The model assumes independent rallies, a fixed rally duration, and a single skill parameter per
    player. Those are the right assumptions for a design argument, not a substitute for a trial. The
    full report, code and simulation results are at
    #link("https://github.com/andywang0321/lightning-rounds")[github.com/andywang0321/lightning-rounds].
  ]
]

// ---------------------------------------------------------------- notes
#pagebreak()
#chapter("", "Notes", "Where the numbers come from")[
  #set par(justify: false)
  #set text(size: 9pt)
  - The scoring model and all exact means come from `src/lightning_rounds/scoring.py`, which solves the score recursion by backward induction.
  - The tournament numbers come from the simulation in `src/lightning_rounds/scenarios.py`: 24 players, four courts, four pools of six, 1,200 evenings. Skill spread is logit-normal with standard deviation 0.45.
  - The timing overlay is 20 seconds per rally, 60 seconds per match and 30 seconds per set. It is a calibration, not a measurement of a community club; the report gives a sensitivity table.
  - The official scoring facts and the 2027 change to 3×15 are from the BWF: #link("https://bwfbadminton.com/news-single/2026/04/26/key-changes-under-the-3x15-scoring-system")[Key Changes Under the 3×15 Scoring System] and the #link("https://extranet.bwf.sport/docs/document-system/81/1466/1470/Section%204.1%20-%20Laws%20of%20Badminton%20-%2026%20April%202025%20V5.0%20(2).pdf")[Laws of Badminton, v5.0].
  - The full technical report is `report/report.pdf`. The organizer proposal is `proposal/proposal.pdf`.

  #v(14pt)
  #keyidea("Three questions to carry with you")[
    + What happens if a player's chance of winning a rally changes with the score — with momentum, or
      with fatigue? The recurrence generalises: replace the constant $p$ by $p(a,b)$.
    + What happens if a rally itself takes longer when the score is close? The match-length model would
      need a second layer, but the scoreboard geometry stays the same.
    + What would a best-of-five format do to the trade-off? Run the same calculation with three sets
      needed instead of two, and watch the multiplier grow.
  ]

  #v(8pt)
  #text(size: 8pt, fill: muted)[
    A companion to the technical report and organizer proposal. The figures were generated from the
    same code as the report; every number can be rebuilt with the commands in the repository.
  ]
]
