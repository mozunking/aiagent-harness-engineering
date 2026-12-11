# 04 · Promotion workflow

The five layers only pay off if facts move between them under control. This is the operating procedure.

## The state machine

A piece of information has exactly one legal path from "session noise" to "standing rule":

```
  session observation
        │  agent writes freely, dated
        ▼
   [experience/]  ──────────────────────────────┐
        │  cite 2+ dated occurrences             │ disproven
        │  human reviews                         │ keep, mark superseded
        ▼                                        ▼
   [knowledge/]  or  [procedure/]          [experience/, status: retired]
        │  crosses task boundaries
        │  human reviews + line budget check
        ▼
   [DISCIPLINE.md]  ── over budget? → split, merge, then (last) delete
```

Nothing moves right without a human. The agent's only sanctioned write is appending to `experience/`.

## Step 1 — Capture (agent, freely)

When a task ends, append a case. Not a summary — a case.

```markdown
## 2026-03-14 — Image export ignored DPI hint in headless mode

**Doing:** exporting A4 diagrams to PNG via headless Chrome
**Expected:** 300 dpi based on `deviceScaleFactor`
**Observed:** 96 dpi, document scaled but not raster density
**Root cause:** DPI is a print concept; headless screenshot uses device pixels
**Workaround:** render at 3.125× and post-resize
**Cost of unawareness:** 40 min, two wrong deliverable batches
```

Required fields: **date, task, expected, observed, cause, workaround, cost.** The cost field is what makes triage possible later — it is the only thing that lets you rank one case above another.

Rules:
- Filename begins with the date. `2026-03-14-image-dpi.md`. Sorting is the index.
- One case per file. Merging cases destroys the citation trail.
- Never rewrite an old case to match a new conclusion. Add a new case that cites the old one.

## Step 2 — Triage (human, weekly)

Scan the week's cases and ask one question per case:

| Question | Action |
|---|---|
| Will this happen again in a different task? | Candidate for promotion |
| Is it a one-off environment quirk? | Leave in `experience/`, it stays findable |
| Does it contradict an existing knowledge entry? | **Supersede**, do not append |
| Does it prove a rule is wrong? | Retire the rule, keep the case |

The default is *leave it*. Promotion is expensive because every promoted fact becomes something you must maintain and defend. A library of 400 well-dated cases with 30 promoted facts is healthier than 400 facts.

## Step 3 — Promote to knowledge (human only)

Promotion means: **this is now true, and I will act on it without re-checking.**

Requirements:
1. **Two or more dated cases** supporting it, or one case plus an external authoritative source.
2. A stated **scope** — the conditions under which it holds. A fact without scope becomes a superstition.
3. A stated **supersession trigger** — what would make it false.

```markdown
## Headless screenshot DPI

**Fact:** Headless Chrome screenshot density follows `deviceScaleFactor`,
not any print DPI setting. To get 300 dpi at A4 width, set the factor to 3.125.

**Scope:** Chrome/Edge headless, screenshot path only. PDF export honors print DPI.
**Evidence:** 2026-03-14 (case), 2026-04-02 (reproduced on Edge)
**Supersedes when:** browser changes the `deviceScaleFactor` semantics, or the
  screenshot API gains a native DPI parameter.
**Verified:** 2026-04-02
```

**Never delete a superseded fact.** Mark it `status: superseded` with a pointer to the replacement and the date. Old decisions were made on old facts; the audit trail must explain them.

## Step 4 — Promote to procedure (human only)

A procedure is a knowledge entry plus **executable, idempotent steps** that have *actually run twice*.

```markdown
## Rebuild the published site

**Preconditions:** clean working tree, credentials in keyring
**Run:**
    ./scripts/build.sh --clean && ./scripts/verify.sh
**Expect:** verify exits 0, prints "pages: N, broken links: 0"
**Idempotent:** yes — second run produces byte-identical output
**Last real run:** 2026-03-20, N=47
```

Two non-negotiables:
- **Idempotent.** Running it twice must not change the result. Anything else is a script you are afraid to re-run.
- **Verified by real execution.** Not a dry run. See [Case 05](03-failure-atlas.md).

## Step 5 — Promote to discipline (human only, budgeted)

This is the highest bar, and the layer most projects get wrong by letting it grow.

A rule reaches `DISCIPLINE.md` only if **all** hold:

1. Violating it caused real, documented damage.
2. It is expressible in **two lines or fewer**.
3. It is **checkable** — mechanically, or by a stated human procedure.
4. It applies across task types, not to one workflow.

Then the budget applies:

```bash
./scripts/lint-discipline.sh .
# DISCIPLINE.md: 145 lines, budget 145 — OK
```

Over budget, you must resolve in this order:

1. **Split** — move a coherent topic into `experience/<topic>.md` and leave a pointer. Preferred.
2. **Merge** — combine same-family rules into one numbered rule.
3. **Delete disproven** — remove rules the atlas has falsified.
4. **Delete to fit** — *discouraged.* A file that hits the number by losing its evidence is worse than an oversized file.

The ordering exists because the natural instinct under a budget is to delete the least-recently-used rule, which is exactly the rule whose evidence you have forgotten.

## Anti-patterns

| Anti-pattern | Why it fails | Instead |
|---|---|---|
| Agent auto-promotes its own cases | Fabricated facts become standing rules | Human gate; see `03` |
| Summarizing the case library | Loses failed approaches — the highest-value content | Keep raw, abstract with citations |
| Rules appended without budget | Passes 1000 lines, model ignores the middle | Enforce the budget in CI |
| Promoting on first occurrence | One-off quirks become doctrine | Require 2+ cases |
| Facts without scope | True conditionally, applied universally | Always write the scope line |
| Replacing instead of superseding | Cannot explain historical decisions | Supersede with date and pointer |

## When the workflow itself is wrong

If you find yourself promoting many facts per week, the layers are probably mis-split — you are storing observations in `knowledge/`. If you promote almost nothing for months, either the capture step is too coarse or the promotion bar is too high for your domain. Both are tuning problems, and both are visible in the count. Track how many cases exist versus how many are promoted; a healthy ratio is roughly **10 cases : 1 fact : 1 procedure : 0.2 rules**.
