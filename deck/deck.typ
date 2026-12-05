// deck.typ — MBB-style client deck. Compile from the repository root:
//   typst compile --root . deck/deck.typ deck/deck.pdf
#set document(title: "Match-format review — restoring deuce and set play", author: "Andy Wang")
#set page(width: 13.333in, height: 7.5in, margin: (x: 0.58in, y: 0.42in))
#set text(font: "Avenir Next", size: 10.5pt, fill: rgb("#1c2b3a"), lang: "en")
#set par(justify: false)

#let ink = rgb("#1c2b3a")
#let accent = rgb("#1B998B")
#let coral = rgb("#C0392B")
#let blue = rgb("#2E86AB")
#let muted = rgb("#7a8a99")
#let hairline = rgb("#dde3e8")
#let light = rgb("#eef4f5")
#let pale = rgb("#f6f9fa")
#let repo = "github.com/andywang0321/lightning-rounds"

#let kicker(label) = text(size: 8pt, weight: "bold", fill: accent, tracking: 0.14em, upper(label))
#let action-title(text-body) = text(size: 21pt, weight: "bold", fill: ink)[#text-body]
#let source-line(text-body) = text(size: 7.2pt, fill: muted)[Source: #text-body]
#let deck-footer = context [
  #line(length: 100%, stroke: 0.4pt + hairline)
  #v(2pt)
  #grid(columns: (1fr, auto), align: (left + bottom, right + bottom))[
    #text(size: 7.1pt, fill: muted)[Lightning Rounds · Match-format review · Confidential — for discussion]
  ][
    #text(size: 7.2pt, fill: muted)[#counter(page).display() / #counter(page).final().first()]
  ]
]

#let slide(tag, title, body, source: none, takeaway: none) = {
  set text(font: "Avenir Next", size: 10.5pt, fill: ink)
  set par(justify: false, leading: 0.68em)
  grid(columns: (1fr, auto), align: (left + top, right + top))[
    #kicker(tag)
  ][
    #text(size: 7.6pt, fill: muted, tracking: 0.08em)[MATCH-FORMAT REVIEW · DECEMBER 2026]
  ]
  v(3pt)
  action-title(title)
  v(6pt)
  line(length: 100%, stroke: 0.7pt + hairline)
  v(8pt)
  block(width: 100%, height: 4.15in)[
    #align(horizon)[
      #block(width: 100%)[#body]
    ]
  ]
  v(6pt)
  if takeaway != none {
    block(width: 100%, fill: light, inset: (x: 9pt, y: 4pt), radius: 2pt)[
      #text(size: 9.4pt, weight: "semibold")[#takeaway]
    ]
    v(4pt)
  }
  if source != none { source-line(source) }
  pagebreak(weak: true)
}

// ---------------------------------------------------------------- title slide
#set page(footer: none)
#block(width: 100%)[
  #grid(rows: (auto, auto))[
    #grid(columns: (1fr, auto), align: (left + top, right + top))[
      #text(size: 9.5pt, weight: "bold", fill: accent, tracking: 0.12em)[LIGHTNING ROUNDS]
    ][
      #text(size: 7.6pt, fill: muted, tracking: 0.08em)[MATCH-FORMAT REVIEW · DECEMBER 2026]
    ]
  ][
    #v(0.9in)
    #block(width: 82%)[
      #text(size: 8.5pt, weight: "bold", fill: accent, tracking: 0.14em)[RECOMMENDATION]
      #v(6pt)
      #text(size: 33pt, weight: "bold")[
        Restoring deuce and three-set play — without adding court time
      ]
      #v(10pt)
      #text(size: 14pt, fill: muted)[
        A match-format decision for the weekly round-robin tournament
      ]
      #v(12pt)
      #line(length: 2.2in, stroke: 2.5pt + accent)
    ]
    #v(0.55in)
    #block(fill: pale, inset: (x: 10pt, y: 6pt), radius: 2pt, width: 82%)[
      #text(size: 10pt)[
        *The ask:* approve a three-week trial of best-of-three games to 11, win by two, cap 15.
      ]
    ]
    #v(0.35in)
  ][
    #grid(columns: (1fr, auto), align: (left + bottom, right + bottom))[
      #text(size: 8.2pt, fill: muted)[
        Prepared for the tournament organizers · Andy Wang · December 2026
      ]
    ][
      #text(size: 8.2pt, fill: muted)[#link("https://github.com/andywang0321/lightning-rounds")[#repo]]
    ]
  ]
]
#pagebreak()
#set page(footer: deck-footer)

// ---------------------------------------------------------------- executive summary
#slide("Executive summary", "Adopt 3×11 to 15 for a three-week trial; it restores deuce and set play at no material cost",
  source: "Team analysis; 1,200 simulated tournament evenings and 40,000 matches at club skill mix. Full method in appendix.")[
  #grid(columns: (0.92fr, 1.08fr), column-gutter: 22pt)[
    #block(fill: light, inset: (x: 12pt, y: 10pt), radius: 2pt, width: 100%)[
      #text(size: 8pt, weight: "bold", fill: accent, tracking: 0.12em)[THE RECOMMENDATION]
      #v(4pt)
      #text(size: 14pt, weight: "bold")[
        Best-of-three games to 11, win by two, cap 15 — for a three-week trial
      ]
      #v(7pt)
      #text(size: 9.6pt)[
        Three games are familiar. Only the target and the cap change. The format gives players back deuce and
        the tactical layer of a three-set match without adding a material amount to the evening.
      ]
      #v(8pt)
      #text(size: 8.6pt, fill: muted)[
        Decision requested: approve the format, the trial dates and a scorekeeper lead.
      ]
    ]
  ][
    #v(0pt)
    #grid(rows: (auto, auto, auto), row-gutter: 11pt)[
      #grid(columns: (auto, 1fr), column-gutter: 10pt)[
        #text(size: 15pt, weight: "bold", fill: accent)[01]
      ][
        #text(size: 10pt)[
          *The current format is slower than the 21-point game it replaced.* The time rationale for 25-point
          sudden death has failed.
        ]
      ]
      #grid(columns: (auto, 1fr), column-gutter: 10pt)[
        #text(size: 15pt, weight: "bold", fill: accent)[02]
      ][
        #text(size: 10pt)[
          *The single-set, sudden-death format bought a 1–3% rally saving and cost deuce and set strategy.*
          The trade was poor value for players.
        ]
      ]
      #grid(columns: (auto, 1fr), column-gutter: 10pt)[
        #text(size: 15pt, weight: "bold", fill: accent)[03]
      ][
        #text(size: 10pt)[
          *3×11 is time-neutral and slightly fairer than the status quo.* A short trial converts this into
          observed court time and player preference.
        ]
      ]
    ]
  ]
  #v(10pt)
  #block(width: 100%, fill: pale, inset: (x: 10pt, y: 6pt), radius: 2pt)[
    #text(size: 9pt)[
      *Decision today:* approve the format, confirm the trial dates and name a scorekeeper lead. The first
      trial night is the next tournament night.
    ]
  ]
]

// ---------------------------------------------------------------- diagnosis 1
#slide("Diagnosis", "The current 25-point sudden death is 17% slower than the 21-point game it replaced",
  source: "Team analysis; typical club skill mix; 40,000 simulated matches. Timing: 20 s/rally, 60 s/match, 30 s/set.",
  takeaway: "The format adopted to save time is not saving time.")[
  #grid(columns: (1.2fr, 0.8fr), column-gutter: 24pt)[
    #image("../figures/deck_diagnosis.png", width: 100%)
  ][
    #block[
      #text(size: 26pt, weight: "bold", fill: coral)[+17%]
      #v(2pt)
      #text(size: 9.2pt, fill: muted)[longer than the standard 21-point game]
      #v(12pt)
      #grid(rows: (auto, auto, auto), row-gutter: 8pt)[
        #text(size: 9.6pt)[*25 vs 21 points.* The target alone adds about seven rallies per match.]
        #text(size: 9.6pt)[*Sudden death.* Removes deuce, which was worth only about 1% of rallies.]
        #text(size: 9.6pt)[*Net effect.* More time, less of the game players value.]
      ]
    ]
  ]
  #v(8pt)
]

// ---------------------------------------------------------------- diagnosis 2
#slide("Diagnosis", "The single-set format traded away deuce and set strategy for a 1–3% rally saving",
  source: "Team analysis; exact scoring laws; 40,000 simulated matches at club skill mix.",
  takeaway: "Deuce and set play cost less than 3% of match length; removing them was not a time decision.")[
  #grid(columns: (0.8fr, 1.2fr), column-gutter: 24pt)[
    #grid(rows: (auto, auto, auto), row-gutter: 9pt)[
      #block(fill: pale, inset: 9pt, radius: 2pt, width: 100%)[
        #text(size: 24pt, weight: "bold", fill: coral)[0%]
        #v(1pt)
        #text(size: 8.6pt, fill: muted)[of current matches contain a deuce]
      ]
      #block(fill: pale, inset: 9pt, radius: 2pt, width: 100%)[
        #text(size: 24pt, weight: "bold", fill: coral)[1 set]
        #v(1pt)
        #text(size: 8.6pt, fill: muted)[versus three sets in the proposed format]
      ]
      #text(size: 9.2pt)[
        Player feedback names the same losses: no three-set tactics, no deuce finish, and a 25-point rhythm
        that suits neither the 21-point nor the 15-point habit.
      ]
    ]
  ][
    #image("../figures/deck_deuce_cost.png", width: 100%)
  ]
  #v(8pt)
]

// ---------------------------------------------------------------- recommendation
#slide("Recommendation", "Three sets of 11 restore deuce and set play at today's court time",
  source: "Team analysis; 1,200 simulated evenings for 24 players in four pools of six on four courts; P90 = 1-in-10 slow evening.",
  takeaway: "Same typical evening; more of what players value.")[
  #grid(columns: (1.05fr, 0.95fr), column-gutter: 24pt)[
    #image("../figures/deck_recommendation.png", width: 100%)
  ][
    #grid(rows: (auto, auto, auto, auto), row-gutter: 9pt)[
      #block(fill: pale, inset: 9pt, radius: 2pt, width: 100%)[
        #text(size: 17pt, weight: "bold", fill: accent)[1 in 5]
        #v(1pt)
        #text(size: 8.6pt, fill: muted)[matches contain a deuce]
      ]
      #block(fill: pale, inset: 9pt, radius: 2pt, width: 100%)[
        #text(size: 17pt, weight: "bold", fill: accent)[1 in 4]
        #v(1pt)
        #text(size: 8.6pt, fill: muted)[matches reach a third game; 1 in 2 when evenly matched]
      ]
      #block(fill: pale, inset: 9pt, radius: 2pt, width: 100%)[
        #text(size: 17pt, weight: "bold", fill: accent)[7.2%]
        #v(1pt)
        #text(size: 8.6pt, fill: muted)[upset rate at a 60/40 rally edge, vs 7.8% today]
      ]
      #text(size: 8.6pt)[
        Scoreboard changes are limited to the target (11) and the cap (15). Best-of-three, serve and change of
        ends stay the same.
      ]
    ]
  ]
  #v(8pt)
]

// ---------------------------------------------------------------- options
#slide("Options", "3×11 to 15 is the best fit; 3×9 is the only credible faster alternative",
  source: "Team analysis; BWF Laws of Badminton v5.0 (2025); BWF 3×15 announcement (2026).",
  takeaway: "Approve 3×11; hold 3×9 in reserve; revisit 3×15 when pool size falls.")[
  #table(
    columns: (auto, auto, auto, auto, auto, 1fr),
    align: (left, center, center, center, center, left),
    inset: (x: 6pt, y: 5pt),
    table.header(
      [*option*], [*typical evening*], [*deuce*], [*three sets*], [*upset rate*], [*role*],
    ),
    table.hline(stroke: 0.8pt),
    [Current: 1×25 sudden death], [3.7 h], [no], [no], [7.8%], [Retire: slower than 21, only one set],
    table.cell(fill: rgb("#e8f4f3"))[*Proposed: 3×11 to 15*],
    table.cell(fill: rgb("#e8f4f3"), align: center)[*3.8 h*],
    table.cell(fill: rgb("#e8f4f3"), align: center)[*yes*],
    table.cell(fill: rgb("#e8f4f3"), align: center)[*yes*],
    table.cell(fill: rgb("#e8f4f3"), align: center)[*7.2%*],
    table.cell(fill: rgb("#e8f4f3"))[*Recommended: best balance*],
    [3×9 to 13], [3.2 h], [yes], [yes], [9.1%], [Faster fallback if hall is 3.5 h],
    [3×7 to 11], [2.6 h], [yes], [yes], [11.7%], [Emergency only; sets feel short],
    [1×21 to 30], [3.1 h], [yes], [no], [9.1%], [Fallback for 21-point players],
    [3×15 to 21], [5.0 h], [yes], [yes], [4.5%], [Official 2027; too long for us now],
    table.hline(stroke: 0.8pt),
  )
  #v(8pt)
  #block(fill: pale, inset: (x: 10pt, y: 7pt), radius: 2pt, width: 100%)[
    #text(size: 9.2pt)[
      *The bigger schedule lever is pool size, not scoring.* 24 players in one round-robin pool need 19.2 h
      on four courts; four pools of six need 3.8 h. Reorganising brackets buys more than any format change.
    ]
  ]
  #v(6pt)
]

// ---------------------------------------------------------------- implementation
#slide("Implementation", "A three-week trial with pre-agreed criteria makes the change reversible",
  source: "Team analysis; proposed trial design. No new equipment or software required.",
  takeaway: "Three weeks of evidence; revert to 1×21 if the criteria are missed.")[
  #grid(columns: (1fr, 1fr, 1fr), column-gutter: 14pt)[
    #block(width: 100%, fill: pale, inset: 11pt, radius: 2pt)[
      #line(length: 1.2in, stroke: 2.5pt + accent)
      #v(5pt)
      #text(size: 8pt, weight: "bold", fill: accent)[BEFORE FIRST NIGHT]
      #v(4pt)
      #text(size: 13pt, weight: "bold")[Prepare]
      #v(6pt)
      #text(size: 9.1pt)[
        Announce the format. Print scorecards with the 11-point target and the 15 cap. Brief scorekeepers
        for five minutes.
      ]
      #v(5pt)
      #text(size: 8.2pt, fill: muted)[Owner: organizer lead]
    ]
  ][
    #block(width: 100%, fill: pale, inset: 11pt, radius: 2pt)[
      #line(length: 1.2in, stroke: 2.5pt + accent)
      #v(5pt)
      #text(size: 8pt, weight: "bold", fill: accent)[THREE TOURNAMENT NIGHTS]
      #v(4pt)
      #text(size: 13pt, weight: "bold")[Run]
      #v(6pt)
      #text(size: 9.1pt)[
        Play every match in 3×11. Log start and finish times. Tick matches with a deuce and matches that reach
        a third game. Run a three-question player survey.
      ]
      #v(5pt)
      #text(size: 8.2pt, fill: muted)[Owner: scorekeeper lead]
    ]
  ][
    #block(width: 100%, fill: pale, inset: 11pt, radius: 2pt)[
      #line(length: 1.2in, stroke: 2.5pt + accent)
      #v(5pt)
      #text(size: 8pt, weight: "bold", fill: accent)[WEEK 4]
      #v(4pt)
      #text(size: 13pt, weight: "bold")[Decide]
      #v(6pt)
      #text(size: 9.1pt)[
        Review actual court time and player feedback against the success criteria. Adopt, move to 3×9, or
        revert to 1×21.
      ]
      #v(5pt)
      #text(size: 8.2pt, fill: muted)[Owner: organizers]
    ]
  ]
  #v(10pt)
  #text(size: 9pt, weight: "bold")[Success criteria, agreed before the trial]
  #v(4pt)
  #grid(columns: (1fr, 1fr, 1fr), column-gutter: 12pt)[
    #block(fill: light, inset: 8pt, radius: 2pt, width: 100%)[
      #text(size: 15pt, weight: "bold", fill: accent)[9 in 10]
      #v(1pt)
      #text(size: 8.2pt, fill: muted)[evenings finish within four hours]
    ]
  ][
    #block(fill: light, inset: 8pt, radius: 2pt, width: 100%)[
      #text(size: 15pt, weight: "bold", fill: accent)[≥70%]
      #v(1pt)
      #text(size: 8.2pt, fill: muted)[of players prefer the format or are neutral]
    ]
  ][
    #block(fill: light, inset: 8pt, radius: 2pt, width: 100%)[
      #text(size: 15pt, weight: "bold", fill: accent)[No increase]
      #v(1pt)
      #text(size: 8.2pt, fill: muted)[in scoring disputes]
    ]
  ]
  #v(7pt)
]

// ---------------------------------------------------------------- risks
#slide("Risks", "Operational risks are manageable before the first night",
  source: "Team analysis; proposed trial design.",
  takeaway: "No irreversible change; operational risks are contained by the trial design.")[
  #table(
    columns: (1.3fr, 0.75fr, 0.65fr, 1.8fr, 0.9fr),
    align: (left, center, center, left, left),
    inset: (x: 6pt, y: 3.5pt),
    table.header([*risk*], [*likelihood*], [*impact*], [*mitigation*], [*owner*]),
    table.hline(stroke: 0.8pt),
    [Scorekeepers misapply the 15 cap], [Medium], [Low], [One-page card with 14–14 example; five-minute briefing], [Scorekeeper lead],
    [Players reject the 11-point target], [Medium], [Medium], [Three-week trial; player survey; 1×21 fallback], [Organizer lead],
    [Evening overruns], [Low], [Medium], [Book four hours at P90; review actual times weekly; 3×9 backup], [Organizer lead],
    [Standings seen as less fair], [Low], [Low], [Publish simulation result: upsets slightly lower than today], [Player rep],
    table.hline(stroke: 0.8pt),
  )
  #v(7pt)
  #block(fill: pale, inset: 9pt, radius: 2pt, width: 100%)[
    #text(size: 8pt, weight: "bold", fill: accent)[WHAT WOULD CHANGE OUR MIND]
    #v(3pt)
    #text(size: 9pt)[
      Actual P90 above 4.5 h, fewer than 10% of matches with a deuce, or player support below 50%.
      The trial can be stopped or reversed at any week; no permanent rule change is made before the review.
    ]
  ]
  #v(8pt)
]

// ---------------------------------------------------------------- decision
#slide("Decision", "Decision: approve the trial and measure actual court time from week one",
  source: "Team analysis; technical report and code at github.com/andywang0321/lightning-rounds.",
  takeaway: "The ask is a three-week trial, not a permanent rule change.")[
  #grid(columns: (0.9fr, 1.1fr), column-gutter: 24pt)[
    #block(fill: light, inset: (x: 12pt, y: 10pt), radius: 2pt, width: 100%)[
      #text(size: 8pt, weight: "bold", fill: accent, tracking: 0.12em)[WHAT WE NEED TODAY]
      #v(6pt)
      #grid(rows: (auto, auto, auto), row-gutter: 8pt)[
        #text(size: 10pt)[*1.* Approve 3×11 to 15 for a three-week trial.]
        #text(size: 10pt)[*2.* Confirm the trial start date and scorekeeper lead.]
        #text(size: 10pt)[*3.* Agree the success criteria and review date.]
      ]
      #v(10pt)
      #text(size: 8.8pt, fill: muted)[
        If approved, the first trial night is the next tournament night; no new equipment is needed.
      ]
    ]
  ][
    #block[
      #text(size: 8pt, weight: "bold", fill: accent)[NEXT STEPS]
      #v(5pt)
      #text(size: 9.6pt)[*This week* — organizers approve the trial and print scorecards.]
      #linebreak()
      #v(4pt)
      #text(size: 9.6pt)[*Next three tournament nights* — scorekeepers log times and run the player survey.]
      #linebreak()
      #v(4pt)
      #text(size: 9.6pt)[*Week 4* — organizers review the evidence and decide: adopt, move to 3×9, or revert to 1×21.]
    ]
  ]
  #v(10pt)
  #grid(columns: (1fr, 1fr, 1fr), column-gutter: 10pt)[
    #block(fill: pale, inset: 7pt, radius: 2pt, width: 100%)[
      #text(size: 8pt, weight: "bold", fill: accent)[NO NEW EQUIPMENT]
      #v(2pt)
      #text(size: 8.4pt, fill: muted)[Scorecards and existing scoreboards are enough.]
    ]
  ][
    #block(fill: pale, inset: 7pt, radius: 2pt, width: 100%)[
      #text(size: 8pt, weight: "bold", fill: accent)[5-MINUTE BRIEFING]
      #v(2pt)
      #text(size: 8.4pt, fill: muted)[One page for scorekeepers, with the 14–14 example.]
    ]
  ][
    #block(fill: pale, inset: 7pt, radius: 2pt, width: 100%)[
      #text(size: 8pt, weight: "bold", fill: accent)[ONE TIMESHEET]
      #v(2pt)
      #text(size: 8.4pt, fill: muted)[Start and finish times on a single shared sheet.]
    ]
  ]
]

// ---------------------------------------------------------------- appendix
#slide("Appendix", "Method, assumptions and sources behind the recommendation",
  source: "Full technical report: report/report.pdf · code and results: github.com/andywang0321/lightning-rounds")[
  #grid(columns: (1fr, 1fr), column-gutter: 26pt)[
    #block[
      #text(size: 8pt, weight: "bold", fill: accent)[METHOD]
      #v(4pt)
      #text(size: 9pt)[
        • Exact backward-induction laws for each scoring rule.#linebreak()
        • 40,000 simulated matches per format for distributions.#linebreak()
        • 1,200 simulated tournament evenings per scenario.#linebreak()
        • 24 players, four courts, four pools of six; circle-method schedule with court-level queueing.#linebreak()
        • Skill spread calibrated as logit-normal, σ = 0.45; equal-skill results also checked.#linebreak()
        • Timing overlay: 20 s per rally, 60 s per match, 30 s per set; sensitivity in the report.
      ]
    ]
  ][
    #block[
      #text(size: 8pt, weight: "bold", fill: accent)[SOURCES]
      #v(4pt)
      #text(size: 9pt)[
        • BWF, _Laws of Badminton_, v5.0 (2025), Law 7.#linebreak()
        • BWF, “Key Changes Under the 3×15 Scoring System” (2026).#linebreak()
        • BWF, “Badminton Scoring System Remains Unchanged” (2021).#linebreak()
        • Esposito et al., “Physiological profile and energy expenditure of high level badminton players” (2016).#linebreak()
        • Full citations: report/report.pdf, References.
      ]
    ]
  ]
  #v(10pt)
  #block(fill: pale, inset: 10pt, radius: 2pt, width: 100%)[
    #text(size: 8.4pt)[
      *What the numbers do not show.* Absolute minutes depend on the timing overlay; rallies are the more
      portable unit. Deuce frequency and deciding-set frequency are proxies for enjoyment, not measured
      enjoyment. The trial is designed to replace both with observed data.
    ]
  ]
]
