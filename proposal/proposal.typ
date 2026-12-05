// proposal.typ — organizer-facing proposal. Compile from the repository root:
//   typst compile --root . proposal/proposal.typ proposal/proposal.pdf
#set document(title: "Bring back deuce and three-set badminton without lengthening the evening", author: "Andy Wang")
#set page(paper: "us-letter", margin: (x: 0.85in, y: 0.75in), numbering: "1")
#set text(font: "Avenir Next", size: 10pt, lang: "en")
#set par(justify: true, leading: 0.62em)
#set heading(numbering: none)
#show heading: set text(font: "Avenir Next", weight: "bold", size: 12pt)
#show heading: set block(above: 0.95em, below: 0.35em)
#show figure.caption: set text(size: 8.2pt, fill: rgb("#44515c"))
#show figure: set block(breakable: false)
#set table(stroke: none, inset: (x: 4pt, y: 2.2pt))

#align(left)[
  #text(font: "Avenir Next", size: 18pt, weight: "bold", fill: rgb("#1c2b3a"))[
    Bring back deuce and three-set badminton — without lengthening the evening
  ]
  #v(2pt)
  #text(size: 10.2pt, fill: rgb("#44515c"))[
    A short proposal for the organizers of the weekly round-robin tournament
  ]
  #v(2pt)
  #text(size: 8.6pt)[Andy Wang · December 2026 · #link("https://github.com/andywang0321/lightning-rounds")[github.com/andywang0321/lightning-rounds]]
]

#v(6pt)

#block(
  fill: rgb("#eef4f5"),
  inset: (x: 10pt, y: 8pt),
  radius: 2pt,
  width: 100%,
)[
  *Decision requested.* Approve a three-week trial of *best-of-three games to 11, win by two points,
  cap at 15*, starting on the next tournament night. Keep one set to 21 as the fallback. After three
  weeks we compare finish times and player feedback, then decide whether to adopt it for the season.
]

= Why the current format is not working

Over the past weeks we shortened matches three times: three games to 15, then one game to 25, then
sudden death. The last step was meant to bring matches under control, but it has not worked. A
25-point game is not shorter than a 21-point game: at our typical skill mix it takes about 14.3
minutes per match, against 12.2 minutes for one set to 21. Sudden death saves almost nothing — deuce
was only a few extra rallies — while removing the part of the game players enjoy most.

The result is a format that is longer than a standard game, has no deuce, no three-set strategy, and
a target score that suits neither players used to 21 nor players preparing for 15. The 25-point
compromise has taken away the two things players ask for most, and it has not bought us the time we
intended.

= The proposal

We play *best of three games to 11*. A game is won by the first player to reach 11, but a player must
lead by two. If the score reaches 10–10, play continues until one player leads by two. If it reaches
14–14, the next point wins the game 15–14. The first player to win two games wins the match; a third
game is played only at 1–1. Examples: 11–7, 12–10, 15–14.

#figure(
  image("../figures/fig_proposal.png", width: 82%),
  caption: [
    Estimated finish time for a 24-player evening on four courts, four pools of six. Bars are typical
    (median) evenings; thin lines are slow evenings (1 in 10). The proposed format is the same length
    as the current one.
  ],
) <fig:proposal>

= What it costs, and what we get back

The proposed format costs about *20 seconds per match* compared with the current one — 3.8 hours
instead of 3.7 for the evening — which is within the normal variation of an evening. It gives back deuce — roughly one match in five has at
least one deuce, and nearly two in five when the players are evenly matched — and a deciding third
game in half of evenly matched matches. Standings are slightly fairer than now.

If time is the hard constraint, *3×9 to 13* is about 15% faster and keeps both deuce and three sets.
The bigger lever is pool size: 24 players in one round-robin pool need about 19 hours, while four
pools of six need about 3.8 hours. Moving to smaller pools buys far more time than any scoring change.

#pagebreak()
*The alternatives at a glance.* The table compares the realistic options for our 24-player,
four-court evening.

#table(
  columns: (auto, auto, auto, auto, auto, 1fr),
  align: (left, center, center, center, center, left),
  table.header(
    [*format*], [*per match*], [*evening*], [*deuce?*], [*3 sets?*], [*when to use*],
  ),
  table.hline(stroke: 0.8pt),
  [Current: 1×25 sudden death], [14.3 min], [3.7 h], [no], [no], [retire],
  [*Proposed: 3×11 to 15*], [*14.6 min*], [*3.8 h*], [*yes*], [*yes*], [*recommended*],
  [3×9 to 13], [12.3 min], [3.2 h], [yes], [yes], [if the hall gives only 3.5 h],
  [3×7 to 11], [10.0 min], [2.6 h], [yes], [yes], [emergency only; sets feel short],
  [1×21 to 30], [12.2 min], [3.1 h], [yes], [no], [fallback for 21-point players],
  [3×15 to 21], [19.3 min], [5.0 h], [yes], [yes], [official from 2027; too long for us now],
  table.hline(stroke: 0.8pt),
)

= How the trial would run

- *Before the first night.* Announce the change, print simple scorecards with 11-point games and the
  15 cap, and brief the scorekeepers for five minutes. No new equipment or software is needed.
- *Weeks 1–3.* Play every match in the proposed format. Record start and finish times on one shared
  sheet, tick matches that reach deuce and matches that reach a third game, and ask players three
  questions: prefer / neutral / dislike; too short / about right / too long; comments.
- *Week 4.* Review the numbers. The trial succeeds if 9 in 10 evenings finish within four hours, at
  least 70% of players prefer it or are neutral, and scoring disputes do not increase. If it succeeds,
  adopt it for the season. If it is too slow, move to 3×9 to 13; if players dislike it, return to
  1×21, which is still faster than the current format.
- *Exit.* The change is reversible every week. Nothing is permanent until the review.

= Questions the organizers will ask

*Isn't 11 too short?* Three games of 11 use about the same total rallies as one game to 25, and deuce
is back. If it still feels short, 3×9 is faster, not longer; 3×11 is the middle option.

*Why not move to 15, the official format from January 2027?* We should prepare for 15, but 3×15 takes
about 19 minutes per match and roughly five hours for our field. It becomes practical when the field
or the pools shrink. The proposed format keeps the three-game structure and deuce rules that the 15
switch will use.

*Will the standings be fair?* Slightly fairer than the current 25-point sudden death. The shortest
options, 3×7 and 3×9, produce more upsets; 3×11 keeps close to the current level.

*What if players prefer 21?* One set to 21 is faster than the current format and familiar. It can be
the fallback, but it gives up three-set strategy. This is exactly the trade the trial lets players
judge.

*Is a club allowed to use this?* Yes. The BWF keeps 3×21 as an approved alternate system after the
2027 switch, and national associations, clubs and leagues may choose an approved alternate scoring
system for domestic competitions.

= Recommendation

Approve the three-week trial of *3×11 to 15*, name a scorekeeper lead, set the trial dates, and print
the scorecards. If the trial meets the three success criteria, adopt the format for the season; if
not, we will have measured the alternatives and can move to 3×9 or back to 1×21 with evidence rather
than guesswork.

#v(6pt)
#text(size: 8.2pt, fill: rgb("#5a6773"))[
  The times and deuce frequencies in this proposal come from a computer simulation of 1,200 tournament
  evenings and 40,000 matches, using our club's typical skill spread. The full assumptions, methods and
  sensitivity checks are in the technical report (`report/report.pdf`). The BWF facts are cited there.
]
