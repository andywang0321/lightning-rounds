// technical-note-template.typ — plain Typst: no custom functions, no colour, no decoration.
// Compiles as-is. The plain subset keeps a port to LaTeX mechanical. Replace the prose; keep the order.
//   typst compile technical-note-template.typ
// The rules this skeleton encodes: writing-style-guide.md

#set document(title: "A title that states the finding", author: "AUTHOR")
#set page(paper: "us-letter", margin: 1in, numbering: "1")
#set text(font: "New Computer Modern", size: 11pt, lang: "en")
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.15em, below: 0.55em)
#set math.equation(numbering: "(1)")
#set raw(theme: none)
#show raw.where(block: true): set text(font: "DejaVu Sans Mono", size: 9pt)
#set table(stroke: none, inset: (x: 7pt, y: 3pt))

#align(center)[
  #text(size: 17pt, weight: "bold")[A title that states the finding]
  #v(3pt)
  #text(11.5pt)[What the reader gets, in one line]
  #v(2pt)
  #text(9pt)[AUTHOR · 2026]
]

#v(10pt)

// The opening paragraph is a contract: what, what is assumed, what the reader can do after.
This note explains HOW_ONE_THING_WORKS. It assumes the reader knows THE_PREREQUISITE. After @sec-fix
the reader can STATE_THE_CAPABILITY.

// Claims in dependency order. Each one is a sentence the reader may accept or reject.
+ A first claim that needs nothing before it.
+ A second claim that follows from the first.
+ The reframing that organises the rest of the note.

// Conventions: anything a careful reader could get backwards.
*Conventions.* Time runs forwards, the step size is positive, and the sign of a vector gives its direction of
motion. The source writes the update with the opposite sign, and this note follows the source everywhere else.

// Glossary: six symbols are in play here; omit it when the note uses five or fewer.
#table(
  columns: (auto, auto, 1fr),
  table.header([*symbol*], [*type*], [*meaning*]),
  table.hline(stroke: 0.8pt),
  [$X$], [$RR^n$], [state space; $n$ is the dimension, never the step count],
  [$f$], [$X -> X$], [the field: one direction per state],
  [$h$], [$RR_(>0)$], [step size, in seconds],
  [$N$], [$NN$], [number of steps; $k$ runs from $0$ to $N - 1$],
  [$L$], [$RR_(>0)$], [Lipschitz constant of $f$; the theorem needs $L h < 1$],
  table.hline(stroke: 0.8pt),
)

= The object is a map on the state space <sec-object>

// A definition states the type first, then one sentence of intuition. It argues about nothing.
*Definition 1 (field).* A *field* on $X$ is a map $f: X -> X$. The field assigns one direction to each state.

// An example within a page of every definition, with numbers small enough to check by hand.
*Example 1.* On $X = RR^2$, let $f(x) = (-x_2, x_1)$. At $x = (1, 0)$ the field is $(0, 1)$: a quarter turn.

= Naive stepping leaves the field behind

// Number the equation because the text cites it. "@eq-update" renders as "Equation 1".
$ x_(k+1) = x_k + h f(x_k), quad k = 0, dots, N - 1. $ <eq-update>

@eq-update advances the state by a short step along the field. The step is short when $h$ is small.

= The reverse step is not the inverse field <sec-fix>

*Definition 2 (reverse step).* The *reverse step* of @eq-update maps $x_(k+1)$ back to $x_k$ by stepping
along $-f$. It inverts the update, not the field.

// A theorem travels with its proof. A proof split across a page break is a layout defect.
#block(breakable: false)[
  *Theorem 1 (the composition is only approximately an inverse).* Let $f$ be Lipschitz with constant $L$, and
  let $L h < 1$. Then one reverse step followed by one forward step differs from the identity by at most
  $L h + O(h^2)$.

  // Proof is italic by convention; definitions and results are bold. One step per sentence.
  _Proof._ Each sentence is one step the reader can check, and the first names the hypothesis it uses.

  $ norm(g compose f - id) <= L h + O(h^2). $ <eq-bound>

  // One sentence that reads the equation aloud. This is the check that it says what you think.
  @eq-bound sends the error to zero with $h$, which is why the composition is an approximation and not an
  inverse. $square$
]

*Remark.* The condition $L h < 1$ is the hypothesis a reader skips. Test the method on a stiff field, where
$L h > 1$, and the composition stops contracting.

= One field family supports the bound

#table(
  columns: (auto, 1fr, auto, 1.2fr),
  table.header([*setup*], [*varied*], [*result*], [*what it supports*]),
  table.hline(stroke: 0.8pt),
  [smooth], [$h$: $10^(-3)$ to $10^(-1)$, $N = 3$], [$4.1 times 10^(-3) -> 3.9 times 10^(-5)$ [V]], [the bound's first term],
  [stiff], [$h = 10^(-1)$, $N = 3$], [$0.31$ [R]], [the condition $L h < 1$],
  table.hline(stroke: 0.8pt),
)

= What the numbers do not show

// This paragraph is not optional. It is where the reader learns to read the table.
The table covers one field family, three seeds, and no comparison against the exact inverse. It cannot separate
the bound from the constant in front of it.

= Three objections

+ *The bound is loose for smooth fields.* It is. A tighter constant needs a second derivative, which the proof
  does not assume.
+ *One step size is not a sweep.* Correct: the stiff row holds $h$ fixed. A sweep is the next experiment.
+ *The reverse step needs an invertible field.* It does not. It needs a Lipschitz field, and @sec-fix shows why.

#heading(numbering: none)[Appendix: reproduction notes]

#table(
  columns: (auto, 1fr),
  table.header([*item*], [*value*]),
  table.hline(stroke: 0.8pt),
  [code], [`src/field.py`, function `step`],
  [command], [`pytest tests/test_step.py -q`],
  [seeds], [`0, 1, 2`],
  table.hline(stroke: 0.8pt),
)

```python
def step(x, h, f):
    return x + h * f(x)
```

Every number marked [V] came from `pytest tests/test_step.py -q` on seeds 0 to 2. The stiff row is [R]: it
comes from the source table and was not reproduced here.
