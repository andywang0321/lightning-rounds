# Writing technical notes that teach

How to turn code, a paper, or a half-understood idea into a document a stranger can learn from.

Companions: `technical-note-template.typ` is the plain Typst skeleton. `agentic-programming-principles.md`
covers the code a note describes; several of its rules — small units, one idea per unit, evidence over claims —
are the same rules in a different medium.

---

## 0. Ask for the plan before the draft

Hand the agent this file, the template, and the task. Paste this:

> Read `writing-style-guide.md` and `technical-note-template.typ`. Write a technical note on **<topic>** for a
> reader with an undergraduate mathematics background.
>
> Before drafting, show me four things and stop: the one-sentence claim, the decomposition, the symbol table
> (when the note has more than five symbols), and the section skeleton with claim-stating headings. Wait for my reply.
>
> Then draft in Typst. Compile it, render every page to PNG, look at each image, and fix what you see before you
> send it to me. Mark each number [V] if you reproduced it and [R] if you are reporting it. Deliver the `.typ`
> file and the compiled `.pdf`.

Four things make that prompt work. The plan is cheap to reject and expensive to discover later. The claim is a
commitment you can test. The compile-and-look step is where layout defects die. The marks separate what the
reader can trust from what the agent hopes.

---

## 1. Write it in Typst, because Markdown cannot carry mathematics

Markdown is fast to type and slow to read. An agent with no math renderer writes ASCII:

```
f(x) = 1/(sqrt(2*pi)) * exp(-x^2/2)
```

Nobody reads that faster than they read the typeset formula. The same file also renders one way in an editor preview,
another way on GitHub, and a third way through pandoc, so nobody can say what the document looks like. Markdown
has no numbered theorems, no working cross-references, and no floats.

LaTeX fixes the rendering and charges you for it on every compile. A compile takes seconds to minutes, and a
missing package stops the build. The agent spends its iterations on the toolchain instead of the argument.

Typst is the middle. It compiles a 64-page note in 0.4 seconds (`typst compile`, on this machine) [V], reports an error against
a line number in plain language, and installs as one binary. Mathematics is `$ ... $` with `frac`, `sqrt`, `RR`
and `->`, so ASCII never enters the source. Numbered headings, cross-references, tables and theorem-like blocks
are built in. Two readers get the same PDF, and the source stays plain text.

Three rules follow:

- Anything a human reads to learn — a note, a report, a paper — ships as a `.typ` file with its PDF beside it.
- Markdown survives in two places: instruction files that an agent loads into its context, and plumbing that a
  code host renders in a browser (a README, a changelog).
- Neither place holds mathematics. If you are about to write an equation in Markdown, that is the signal to
  open a `.typ` file.

This guide is an instruction file, so it is Markdown. Where it shows mathematics, it shows Typst source in a
code span or a code block, which is what an agent needs to read anyway.

---

## 2. AI prose fails by compression, not by verbosity

Clark, Martin and Mahowald ([*Why is AI-generated language so hard to understand?*](https://arxiv.org/abs/2610.29162),
arXiv:2610.29162, 2026) measure six constructions in model output across chat, code and essays. Psycholinguists
link each one to slower human processing. Models use all six more than round-trip paraphrases do, where a
round-trip paraphrase is the text translated out of English and back. Against human baselines, all nine models
pair inanimate subjects with animate verbs and use low-frequency n-grams more often; most also use longer
dependencies, more stacked nouns and more reduced object relatives in conversation. [R]

| construction | what it costs the reader | write instead |
|---|---|---|
| inanimate subject with a verb that wants a person: *"the loss prefers", "the file swallows"* | it breaks the animacy cue the parser uses, so the reader reanalyses | give the actor an operation it can perform: *"the loss decreases", "the parser drops the token"* |
| denominal verb: *"calendar it", "surface a bug"* | the reader files the word as a noun, then must re-file it | use the ordinary verb: *"put it in the calendar", "show the bug"* |
| reduced object relative: dropping *that* | temporary ambiguity; the reader commits to the wrong structure first | keep it: *"the matrix **that** maps X to Y"* |
| stacked nouns: *"shared-autonomy steering adapter module"* | bracketing ambiguity: which noun modifies which | unpack it: *"a module that adapts the reversal field"* |
| long dependency: subject far from its verb | memory; the reader holds the subject open | keep them adjacent; make the parenthetical its own sentence |
| rare or unattested word pairs | surprisal; the reader pays for unpredictability | say it the boring way; the first common phrasing is right |

**The mechanism.** Human language is shaped by communicative success. It spreads information evenly and inserts
optional words — *that*, a repeated subject, a signpost — to keep the reader under capacity. Post-training on
mathematics, code and checkable rewards optimises a different objective: information density. The failure mode
is therefore **compression**, not verbosity. [R]

The fix inverts the usual advice. Be brief in *content*: few ideas, short documents. Be generous in *syntax*:
keep the function words, keep the subject, unpack the noun stack. Never make the reader do parse work to save
the writer a token.

*Scope.* The paper measures features that psycholinguists tie to processing difficulty. It does not measure
comprehension of model text. Treat these rules as well motivated, not as proved for your document.

---

## 3. Copy the mechanics, not the style

Axler's *Linear Algebra Done Right*, 3Blue1Brown and Welch Labs are rigorous and intuitive at once. Here is what
they do, mechanically.

1. **Motivate before you define.** State the question the definition answers, in the reader's words, then
   define. *"We want to pick the noise. To pick it we must run the flow backwards."* Now the reversal has a job.
   A definition with no question in front of it is a wall.
2. **Carry one concrete object.** Choose one example on the first page — one 3×3 matrix, one grid, one
   image — and use it in every section. Introduce the general case as its generalisation. 3Blue1Brown uses one
   grid. Welch Labs uses one image.
3. **Bridge both representations, in both directions.** After an equation, one sentence on what it does. After
   a verbal claim, one equation. Intuition with no algebra is a story; algebra with no intuition is
   symbol-pushing.
4. **Derive, don't cite.** Show where the formula comes from. If you cannot, say what would be needed to derive
   it, and mark the result [R].
5. **Make the reader predict.** Pose the question one sentence before the answer, and leave a gap the reader can
   fill. *"Why is the naive fix wrong?"* — pause — *"Because the field it inverts is not the field it uses."* A
   reader who guessed is a reader who remembers.
6. **Headings state claims.** "3 The composition is only approximately an inverse", not "3 Composition". A
   table of contents should read as the argument.
7. **Rigour and intuition are the same content.** Every informal claim gets a precise counterpart within a
   page. Every formal statement gets a plain reading. If you cannot write the plain version, you do not
   understand the formal one yet.

Axler supplies the discipline; 3Blue1Brown and Welch Labs supply the intuition. A note alternates: never more
than a page of apparatus without a concrete instance, never a page of intuition without a formal counterpart.

---

## 4. Fix the spine and the page-1 contract first

| artifact | spine |
|---|---|
| **Method or code walkthrough** | substrate (whatever the code moves: a field, a document tree) → the primitive → what goes wrong → the fix (definitions) → how it is used → evidence → unfinished |
| **Paper summary** | problem → why the obvious approach fails → the claim → setup and notation → method as definitions → why it works → what they measured → what they did not show → two alternatives |
| **Concept primer** | the object → why the naive definition fails → the right definition → two worked examples → one counterexample → where it appears |

If a note matches none of these, the author has not decided what it is yet.

Rules of order: each section answers the question the previous one raised. Method before evidence; evidence
before critique. Never open with related work. Put the load-bearing sentence in the note's §1, not in a conclusion.

**Page 1 carries the contract:**

- a title that names the thing, and a one-line statement of what the reader gets;
- three sentences: what the note explains, what the reader must already know, what they can do afterwards;
- the claims as a numbered list, in dependency order;
- the conventions, if any convention could be read backwards;
- the glossary, when the note has more than five symbols.

---

## 5. Blocks are the grammar of rigour

The block vocabulary is the standard one from mathematics. Use it, because it is a contract with the reader: a
bold term marks vocabulary, and the block type tells the reader what to expect and what they may assume later.

| block | means | rule |
|---|---|---|
| **Definition** | this symbol now exists | state the type first, then one sentence of intuition; never argue inside it; set the term in bold |
| **Theorem** | a claim the reader may use | statement only; no motivation, no proof inside |
| **Proposition** | a claim worth stating, not central | same rules as a theorem |
| **Lemma** | a claim that exists only to prove the next theorem | if the reader does not need it, do not name it |
| **Corollary** | a claim that follows in one step | say from which result |
| **Proof** | the check | each sentence a step; name the hypothesis you use; end with ∎ |
| **Example** | the concrete instance | within a page of every abstract statement |
| **Remark** | a consequence, or a trap | at most three sentences |
| **Argument** | plausibility you cannot prove | the honest label; say what would settle it |
| **Table** | a comparison | the last column is what it supports |
| **Code** | the procedure | under 25 lines; comments name the definition each line implements |

If you cannot prove a claim, label it *Argument* and say what evidence would settle it. Never dress a
plausibility story as a proof. A reader who finds one inflated proof stops trusting the rest.

Keep the structure in black and white. Colour is a reading aid layered on top, never the carrier of meaning; a
photocopy must still teach.

---

## 6. A sentence carries one idea

- One idea per sentence, one idea per paragraph. A sentence with two *and*s is two sentences.
- Active voice with a real actor: the module, the reader, the measurement.
- Unpack nominalisations: *"the computation of the correction"* → *"the module corrects the velocity"*.
- Gloss jargon in place, in the same sentence: *"a chunk: a list of fifty small motions"*.
- Numbers carry unit, condition and sample size in the same sentence.
- Use *we* only for a step you and the reader take together. Never for an opinion.
- At most five sentences per paragraph. A paragraph answers one question: state it first, use the last
  sentence to answer it or to raise the next one.
- Cut "there is" and "it is possible to". Both delay the subject.

| do not write | write |
|---|---|
| It is worth noting that the user module is applied only backwards. | The user module acts only backwards. |
| Due to the fact that the field is constant, the integral simplifies. | The field is constant, so the integral simplifies. |
| This paper proposes a novel and powerful framework. | The method picks the starting noise. That choice is why it works. |
| The results demonstrate significant improvements. | Success rose from 58% to 85% over 500 trials. |
| There is a risk that the bound fails for large steps. | The bound fails for large steps. |

Avoid: *it is worth noting*, *arguably*, *very*, *quite*, *novel*, *powerful*, *elegant*, *leverage* (verb),
*delve*, *significant* unless statistical.

---

## 7. State the type first, and give each symbol one meaning

- **State the type first.** `$X = RR^n$`, `$x in X$`, `$f: X times [0,1] -> X$`. A "module" or an "adapter" is a map; say
  which.
- **One symbol, one meaning.** If `$n$` counts steps, it never counts dimensions. Two similar counts get a
  sentence explaining the difference.
- **At most three new symbols per paragraph.** More, and the reader spends the paragraph tracking symbols.
- **A symbol table** on page 1 when the note uses more than five symbols. Give each symbol a type and a phrase.
- **State the convention** that could be read backwards — sign, time direction, frame — in its own paragraph,
  and say where the source disagrees.
- **Write the equation, then read it aloud in one sentence.** The reading is not decoration; it is the check
  that the equation says what you think.
- **Number only the equations you cite.** Cite with `@eq:label`, which renders as *Equation 1*.
- **Punctuation lives inside the display**, never as a comma alone on the next line.
- **Subscripts do not take arguments:** `$F_T (x,t)$`, not `$F_T(x,t)$`.

---

## 8. A number carries its provenance

Every quantitative claim carries four things: value, sample size, condition, provenance. If one is missing, say
that it is missing.

- **[V]** — you reproduced it, and the command or script and its output are in the transcript.
- **[R]** — the source reported it and you did not reproduce it. Say so in the sentence that carries the number.

A results table has four columns: *setup · what was varied · result (with N) · what it supports*. Then, in
prose, **what the table does not show**: missing baselines, missing ablations, conditions where the result
should fail, and cost. That paragraph is the part that teaches critical reading. It is not optional.

Copy numbers from the source with a locator — file, line, page, table. Never from memory. A number without a
locator is a rumour.

---

## 9. Compile, look, fix

Source correctness is not document correctness. Every layout defect in the template — a block split
across pages, a subscript broken at a line break, a widow on the last page — was found by looking at a rendered
page, never by rereading the source.

1. `typst compile note.typ note.pdf`
2. `typst compile note.typ "pg{p}.png" --ppi 110`
3. Look at every page image.
4. Fix, and recompile. Repeat.

This is the test-driven loop applied to prose. The failing test is a page that looks wrong, and you cannot see
it in the source. Compile after each section, not at the end: a ten-page note whose layout you first inspect at
the end is a rewrite.

What to look for, in order of frequency:

- a block that splits across a page break;
- a heading stranded at the foot of a page;
- a table wider than the text, or a long inline code span that overflows;
- an equation broken at a bad operator;
- two orphan lines on the last page, or a page count you did not intend;
- a subscript or superscript that collides with the line above.

---

## 10. Read it back on the page

Do this on the compiled draft, not on the source.

1. Can you state the argument in ninety seconds? If not, the spine is unclear.
2. Read it aloud. Every backtrack is a parse failure: fix the sentence, not the reader.
3. Delete the first paragraph of each section. Does it improve? Usually yes: the first paragraph often restates
   what the heading already said.
4. Does every heading state a claim?
5. Is exactly one concrete object carried through, and reused?
6. Does any sentence *assert* importance instead of showing it? Replace it with the evidence.
7. Is any number missing a mark, a sample size, or a condition?
8. Does the last page look deliberate?

---

## 11. Do not deliver until every check passes

- [ ] One-sentence claim, stated early.
- [ ] One decomposition, and every section serves it.
- [ ] Every symbol defined before use; at most three new ones per paragraph.
- [ ] Every map has a domain and a codomain; no symbol has two meanings.
- [ ] Conventions stated, if any convention could be misread.
- [ ] Every abstract statement has an example within a page.
- [ ] Every number has a mark, a sample size, and a condition.
- [ ] A "does not show" paragraph after the results.
- [ ] Three to six concrete objections, each naming what breaks and what would fix it.
- [ ] Section 2 checked: no dropped *that*, no noun stacks, no denominal verbs, no inanimate subject.
- [ ] Built in Typst, compiled, and every page inspected.
- [ ] Page count intended; last page looks finished.

Ask of your own draft: *could a strong undergraduate follow the note from page 1 with no outside reading?* If
not, the note's §1 is wrong, not the reader.

---

## Appendix A. Summarise a paper in ten steps

1. **The problem** (two paragraphs). What decision does the setting force, and what makes it hard?
2. **Why the obvious approach fails** (one paragraph). Name the naive baseline and the exact way it breaks.
3. **The claim** (one bold sentence). In your words, and testable.
4. **Setup and notation.** The paper's symbols, normalised. Say where you renamed something.
5. **The method** (about 40% of the note). Definitions and the key equation, two or three sentences each.
6. **Why it works.** Reproduce the short proof if the paper gives one; label intuition as *Argument*.
7. **What they measured.** The table, then the "does not show" paragraph.
8. **What is not shown.** Missing baselines, missing ablations, conditions under which it should fail, cost.
9. **Two or three alternatives only.** Not a literature review. Say what changes if you use the other one.
10. **Appendix: reproduction notes.** Where the code is, what to run, what broke.

For a paper with no code, everything is [R], and item 8 must say what evidence would change your mind.

---

## Appendix B. Keep the template plain so a LaTeX port stays mechanical

`technical-note-template.typ` is deliberately plain: standard page and text settings, then ordinary Typst. No
custom functions, no colour, no decoration, so a port to LaTeX stays mechanical. Typst has no official LaTeX
exporter, so treat that port as work, and keep the source in the subset a converter can carry.

- Keep mathematics in `$ ... $`, use `table` sparingly, and prefer `raw` blocks for code.
- Write a *Definition* as a bold lead-in (`*Definition 1 (name).*`), not as a custom function. Bold lead-ins
  survive conversion; custom functions do not.
- For personal reading copies only, the Axler-style boxes are a nine-line addition:

```typst
#let boxed(fill, rule, body) = block(
  breakable: false, width: 100%, inset: (x: 9pt, y: 6pt), radius: 2pt,
  fill: fill, stroke: 0.5pt + rule, above: 1.02em, below: 1.02em, body,
)
#let defn(nr, name, body) = boxed(rgb("#fdf7e0"), rgb("#e2d3a2"))[
  *Definition #nr* (#name). #body]
#let thm(nr, name, body) = boxed(rgb("#e8f0fb"), rgb("#b3c8e5"))[
  *Theorem #nr* (#name). #body]
```

Use them for notes you read yourself. Do not put them in a manuscript that has to become LaTeX.

Build and inspect:

```bash
typst compile note.typ note.pdf
typst compile note.typ "pg{p}.png" --ppi 110   # then look at every image
```

The template is the shape of a finished note: page 1 as a claim list with conventions and glossary, definitions
numbered and typed, a theorem kept with its proof, a results table that names what it supports, and three
concrete objections. One result fills about ten pages that way. A first draft usually fills seventeen, and the
cut is coverage, never an argument.
