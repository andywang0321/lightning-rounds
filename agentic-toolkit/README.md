# agentic-toolkit

Three files for working with coding agents. One premise ties them together: small units, explicit boundaries, and
claims that cost less to check than to trust.

| file | hand it to an agent when |
|---|---|
| [`agentic-programming-principles.md`](agentic-programming-principles.md) | the task is code: plan it, implement it, review it, merge it |
| [`writing-style-guide.md`](writing-style-guide.md) | the task is a document: a note, a report, a paper |
| [`technical-note-template.typ`](technical-note-template.typ) | the agent is writing that document and needs a skeleton that compiles |

## The four commitments

1. **Small units.** A function, a file, a paragraph, a claim. If a unit needs a paragraph to explain, it is two
   units.
2. **Explicit boundaries.** Types and interfaces in code; definitions and type-first notation in prose. A reader
   should never have to guess what a name holds.
3. **Checkable truth.** A test for code, a provenance mark for a number, a compiled page for a document. The
   check is the specification.
4. **The artifact over the report.** Run the command, open the PDF. A summary costs one sentence to write and
   one command to falsify.

## How the parts fit

The code comes first, so `agentic-programming-principles.md` comes first. The writing guide describes the
document that carries the result, and it borrows the code guide's evidence marks: **[V]** means you reproduced
it and the command and its output are recorded, **[R]** means someone reported it and nobody checked. A reader
who learns one set of marks uses both files.

The two guides are Markdown because an agent loads them into its context and neither renders mathematics. The
template is Typst because a human reads the output: every reader gets the same PDF, and the source stays plain
text.

## Using it

For code work, give the agent the principles file and the task. For a document, give it the writing guide, the
template, and the prompt in §0 of the guide.

```bash
typst compile technical-note-template.typ   # produces the PDF beside it
```
