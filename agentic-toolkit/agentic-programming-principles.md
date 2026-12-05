# Agentic programming principles

Rules for building software with AI agents. They keep a codebase legible to a model with a small context, safe
for several agents to touch at once, and debuggable by a human who was not there when it was written.

Companion: `writing-style-guide.md` covers the prose an agent writes around the code, and
`technical-note-template.typ` covers the document that carries the result.

**The through-line.** Four properties keep a codebase workable: units small enough to hold in a context,
boundaries explicit enough to change in one place, changes small enough to undo, and claims cheap enough to
check. Every rule below applies one of them to a specific decision.

**How to read this.** Part I binds before you write code. Parts II and III bind while you work. The review
questions bind before you merge.

---

## Part I. Shape of the code

A file you can read, a unit you can test alone, a boundary you can replace.

### 1. Readability is the constraint, not the polish

An agent will produce code that passes the test and cannot be read. The test is the floor. Readability is what
lets the next agent, or you in three weeks, change the code instead of rewriting it.

Keep four budgets:

| unit | budget | what overflow means |
|---|---|---|
| file | 300 lines | two ideas, or one idea with dead weight |
| function | 30 lines and 4 parameters | two steps, or inputs the signature hides |
| nesting | 3 levels | the control flow is doing the work of a named function |
| module surface | one screen | the module has no name |

These are caps, not targets. If you exceed one, put the reason in the pull request, not in a comment.

### 2. Types and names document; comments explain why

A reader should learn the contract from the signature. Annotate every public parameter and return type. If a
parameter or a return type is `Any` where a concrete type belongs, the design is unfinished.

Name a function with the verb it performs at the call site (`apply_reversal(state, t)`, not `process(state, t)`).
Name a value with what it holds and in what unit (`dt_seconds`, `n_steps`).

Then write almost no comments. A comment that restates the next line will drift out of date, and the reader
will trust it anyway. Keep the ones that state a precondition, a unit, or a reason that is not visible in the
code. Delete docstrings that enumerate parameters; the signature already did that.

### 3. Keep functions pure and state explicit

A pure function returns a value and touches nothing outside its arguments: no clock, no seed, no file, no
network, no global. That buys the property the rest of this file depends on. You can test it with one line, and
you can fix it without a debugger.

Pass time, identifiers and randomness in as arguments. Keep mutable state with one owner, and prefer frozen
values and composition to class hierarchies. The same computation, twice:

```python
def staleness(record: Record) -> timedelta:
    return datetime.now() - record.updated_at

def staleness_at(now: datetime, record: Record) -> timedelta:
    return now - record.updated_at
```

The first version reads a clock it was not given. A test must wait for that clock, fake it, or sleep. The second
takes one value and returns one value, so the test is `staleness_at(t0, record)` compared with a literal.

Code should read like a sentence at the call site: `velocity = field(state) * dt_seconds`. If you have to
reconstruct the sentence from the body, rename until you do not.

### 4. A function holds one level of abstraction

A use case reads like a sentence: each line is one step, and each step names something the layer below
provides. Do not interleave orchestration with bit-twiddling. If a function needs a paragraph to explain, it is
two functions.

Avoid one-use helpers that only move a line. Abstraction earns its cost when a second caller appears, or when
the name carries a rule the reader would otherwise have to infer.

### 5. Expected failure is a value

Return `Result`, `Outcome`, or a nullable domain type for anything the caller must handle: a missing record, an
unavailable service, an unresolved case. Reserve exceptions for bugs.

Make "unknown" and "unavailable" first-class states, not an empty string and not `-1`. A caller that cannot
tell "no answer" from "error" will silently do the wrong thing.

### 6. Ports and adapters, one composition root

Depend on a narrow protocol, not on a concrete tool. An adapter implements the protocol. Exactly one place in
the program constructs the real objects.

The rule has a test: if swapping a vendor touches more than one file, the boundary is in the wrong place.

### 7. Keep the dependency surface small

Standard library first. Each new dependency is an explicit decision, recorded where the next reader will find
it. Keep heavy or optional integrations behind lazy imports and adapters.

Fewer dependencies mean a smaller attack surface, a smaller context cost when an agent reads the project, and
fewer upgrades that break the build.

---

## Part II. The loop

One failing test at a time.

### 8. The failing test comes first

Test-driven development was expensive when a human paid for every test. An agent changes the price. For an agent,
the test is the cheapest artifact to produce and the only acceptance criterion it cannot argue with.

So: write the failing test, watch it fail for the intended reason, then implement. A test that passes before the
code exists has tested nothing.

### 9. Tests are the executable specification

The suite defines done, so the task you hand to an agent includes the tests. Keep the core offline and
deterministic: fake at the ports, and exercise the real integration at the edges.

Enforce architecture in tests too — import boundaries, purity, file budgets, the command surface. A convention
that is not a test is a suggestion, and an agent will treat it as one.

A subagent that cannot run the suite cannot finish the task. Give it the command and the expected output.

### 10. Ship vertical slices that run

Plan in phases, and make each phase a thin path that works end to end. Every branch leaves the main line
buildable and tested.

No half-wired commands. No "it will work after the next pull request". Merge when a real path works, not when
the scaffolding exists.

---

## Part III. Parallel work

Design once, implement in pieces.

### 11. Your context is the scarce resource

The lead holds the design. Subagents hold the implementation detail. A subagent's context is disposable; throw
it away when the task ends. Yours is not: every file you read in full is context you cannot spend on the next
design decision.

So delegate the reading, and keep the judgment. The lead should know the interface and the acceptance test, not
the inside of the worker's loop.

### 12. The lead designs, workers implement

Run one bounded task per subagent, on its own branch or worktree. The brief contains five things:

1. The failing tests, or the acceptance criterion they encode.
2. The interface it must satisfy.
3. The files it may edit.
4. The files it must not edit.
5. The command that proves it is done.

Two workers, two branches, one writer per file. A worker that must change a shared surface reports the change
instead of making it.

### 13. Freeze interfaces before you parallelise

Define the shared types, the ports and the composition points first, and commit them. Then disjoint packages
can move at once.

A merge conflict is a design failure, not bad luck: it means two workers owned one surface. Fix the ownership,
not the conflict.

### 14. Verify the artifact, not the message

"Done" from an agent is a claim. Read the diff. Run the suite yourself. Run the real command. Open the output
file, query the database, trigger the failure path.

A summary costs one sentence to write and one command to falsify. Run the command.

### 15. Separate claims from evidence; fail closed

Borrow the marks from the writing guide, because they solve the same problem:

- **[V]** — you reproduced it, and the command or script and its output are in the transcript.
- **[R]** — an agent, a README, or a source reported it, and nobody checked.

A reviewer only upgrades [R] to [V]. It never accepts a [V] that has no command behind it. For a safety or
correctness property, an unrun check is a failure, not a pass: withhold rather than assume.

Never let an unaudited result cross a boundary that requires an audit. Record provenance for generated and
remote answers, and keep advisory output visibly advisory.

### 16. Additive and reversible; isolate the destructive step

Prefer a new field, a migration, a compatibility shim and a small revert to a big-bang rewrite.

Isolate what cannot be undone — force-push, cutover, publish, delete — into its own step, with a backup and an
agreed rollback. Before any risky change, answer one question: what is the undo? The answer is a command, not
a hope.

### 17. The repository is the memory

Context ends; the repository does not. Keep the working agreement, the phase plan, the decision record and the
runbook in the repo, as files.

Exact commands, expected output and non-goals are part of the deliverable. Documentation describes the code
that exists. A runbook is not polish.

### 18. Grant the least privilege that works

Secrets arrive from the environment and never enter a log, a prompt, or the repository. Private data stays
inside its boundary, and you write that boundary down.

An external service that fails returns a value. The core loop still works without it, and the failure is
stated rather than swallowed.

---

## Review in six questions

Ask them in this order, because the first failure makes the rest moot.

| question | ask this of the diff | a bad answer looks like |
|---|---|---|
| **Legible** | can a new reader find the boundary in one place? | three files implement one rule |
| **Local** | how far does this change ripple? | the diff touches unrelated modules |
| **Testable** | can the unit be tested without the world? | the test needs a database, a clock, or the network |
| **Reversible** | what is the undo? | "revert and hope" |
| **Provable** | which command and output demonstrate it? | "tests pass", with no command |
| **Scoped** | what is explicitly out of scope? | the diff does something nobody asked for |

A diff is ready to merge when the failing test exists and now passes, the proving command is in the transcript
with a [V], no dependency arrived without a reason, the budgets in §1 hold, the docs describe the code that
exists, and any destructive step is separate and named.

Ask these six questions of an illegible change and the first one already fails. That is why readability is the
constraint, and why it is a budget rather than a preference.
