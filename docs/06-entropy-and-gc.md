# 06 · Entropy and garbage collection

*This chapter owes its central idea to the emerging harness-engineering literature. The problem statement — that agents reproduce existing patterns, including bad ones — and the "encode taste, then automate the sweep" framing are attributed to the OpenAI harness-engineering essay (February 2026, Ryan Lopopolo) and to the independently published concept series at [`deusyu/harness-engineering`](https://github.com/deusyu/harness-engineering) (**MIT licensed** — concept 3 covers mechanical enforcement, concept 6 covers entropy and garbage collection; MIT permits reuse with attribution, which this paragraph provides).*

*What is original here is narrow and should be read as such: the application of that idea to a **layered personal library** rather than a codebase, and two specific mechanisms — the `lastReviewed`-is-decoration argument and the naming of a staleness check with teeth (`scripts/check-staleness.sh`). Where this chapter restates a borrowed idea, it says so in the text; where a paragraph has no citation, it is describing work done in this repository. If you are looking for the source material, read `deusyu/harness-engineering` first — it is broader and better sourced than this chapter.*

## The problem: agents reproduce existing patterns, including bad ones

An agent working in your repository will imitate what it finds. That is the mechanism behind most of its usefulness — and it is also how decay propagates.

Over months, a layered library accumulates:

- Three slightly different versions of the same rule, each written when someone forgot the previous one existed
- Facts that were true about a tool two versions ago, still stated in the present tense
- Procedures that no longer run, retained "just in case"
- Cases that describe a symptom nobody has seen since the fix shipped
- Duplicate concepts under different names, because two sessions solved the same problem independently

None of these announce themselves. Each individual entry looks fine. The library gets *quieter* as it rots, not noisier, because nothing forces a contradiction to surface.

## What does not work

**Periodic manual cleanup.** Set aside Friday for cleanup and you will skip it the first busy week and never return. Cleanup loses to delivery every single time, because cleanup has no visible payoff today and delivery has a deadline.

**Write-only discipline.** "Just be careful what you add" fails because the person adding is not the person who will be harmed by the duplication, and the duplication is invisible at write time.

**Adding a rule about cleanliness.** A rule in the discipline layer saying "keep the library tidy" is not checkable, so it belongs to the category of rules that quietly stop being followed.

## What works: encode the taste, then automate the sweep

Two mechanisms, and they serve different purposes.

### Mechanism 1 — Golden rules (encode taste as a check)

Take a reviewer comment you have made more than once and turn it into a mechanical rule. The path is always the same:

```
human review comment  →  doc sentence  →  lint rule  →  applied to everything, forever
```

The last arrow is the whole value. Once a preference is a check, it applies to every future write without anyone remembering it.

In this playbook, the encoded tastes are:

| Taste | Encoded as |
|---|---|
| Discipline files grow without bound | `scripts/lint-discipline.sh` fails above the budget |
| Facts never expire | `check-promotion.sh` flags entries with no supersession trigger |
| Cases never get triaged | `check-promotion.sh` flags cases with no promotion decision |
| Evidence files get polluted by tests | gated writes, asserted in both directions |
| Sequence numbers collide | `trace-ledger.sh` allocates inside a critical section |

Each of those was a human noticing the same problem twice. The rule exists so nobody has to notice it a third time.

### Mechanism 2 — Background sweep (make the sweep cheap enough to survive)

The sweep has to be affordable enough that it actually happens. In practice:

1. Run the linters on a schedule, not by willpower. A pre-commit hook and a weekly job.
2. Default the sweep output to **proposals**, not edits. A cleanup that requires judgment to approve is fine; a cleanup that rewrites your library unattended is a data-loss event waiting for a bad day.
3. Keep the diff small. Ten small cleanup commits beat one quarterly rewrite, for the same reason paying interest daily beats a debt restructuring.

The technical-debt analogy is exact: **daily small repayment versus one painful restructuring.** The restructuring is what people actually do, and it is why libraries get abandoned rather than maintained.

## The specific sweep this playbook recommends

Run weekly. Every step is mechanical; none needs a model.

| Check | Command | Action on finding |
|---|---|---|
| Discipline over budget | `lint-discipline.sh` | Split a topic out first. Merge second. Delete disproven last. |
| Knowledge with no expiry | `check-promotion.sh` | Add a supersession trigger, or demote to a case |
| Cases never triaged | `check-promotion.sh` | Decide: retire, keep, or promote |
| Stale `lastReviewed` | (see below) | Re-read the entry; refresh the date or retire it |
| Duplicate concepts | manual, 5 min | Merge, leave a pointer, never duplicate the text |

## The staleness check that most systems forget

Here is a gap worth calling out explicitly, because it survives in otherwise well-run systems:

> **A `lastReviewed` field that no script reads is decoration.**

It is common to see a frontmatter block like:

```yaml
---
type: lesson
lastReviewed: 2026-03-14
reviewCadence: monthly
---
```

...on a file nobody has opened in eight months. The field creates a *feeling* of governance while providing none, which is worse than not having it, because it stops anyone from asking the question.

The fix is a check with teeth:

```bash
# fail if any entry is past its review window
for f in experience/*.md knowledge/*.md procedure/*.md; do
  d=$(grep -m1 'lastReviewed:' "$f" | grep -oE '[0-9]{4}-[0-9]{2}-[0-9]{2}')
  [ -z "$d" ] && { echo "MISSING lastReviewed: $f"; continue; }
  age=$(( ( $(date +%s) - $(date -j -f %Y-%m-%d "$d" +%s 2>/dev/null || date -d "$d" +%s) ) / 86400 ))
  [ "$age" -gt 90 ] && echo "STALE ($age days): $f"
done
```

Then the rule becomes real: *an entry not reviewed in 90 days is either re-dated or retired.* Re-dating without re-reading is the only way to defeat it, which is why the check prints the age rather than a boolean — a number invites the question, a checkbox does not.

## What to delete, and what never to delete

**Delete or retire:**

- Rules falsified by a later case. Retire with a date and a pointer to the case that killed them.
- Procedures for tools you no longer use.
- Facts whose supersession trigger has fired.
- Duplicate concepts — after merging the text, not by dropping one.

**Never delete:**

- **Cases.** Even a case about a tool you abandoned documents a *reasoning pattern*. They cost almost nothing to keep (a few KB) and they are the only thing that can explain a historical decision.
- **Superseded facts.** Mark `status: superseded` with a pointer and a date. Someone made a real decision on that fact; the audit trail has to be able to say what it was.
- **Rules whose evidence you have forgotten.** The instinct to delete the least-recently-used rule is exactly backwards — you have forgotten it *because* it is working silently.

## The order matters

Under budget pressure, resolve in this order:

1. **Split** — move a coherent topic into its own file, leave a pointer. Costs nothing, loses nothing.
2. **Merge** — combine same-family rules into one numbered entry.
3. **Retire disproven** — remove entries the case file has falsified.
4. **Delete to fit** — last resort.

A file that hits its line budget by dropping its evidence is worse than a file that is nine lines over, because the next person cannot tell which rule still has teeth.

## How to tell you have a rot problem

Three signals, all measurable:

- **Promotion ratio.** Cases ÷ promoted facts. Healthy is roughly 10:1. If it inverts, you are promoting observations into facts and the knowledge layer is becoming a diary.
- **Duplicate rate.** Search for two files describing the same concept. Above about five percent, writing is outpacing reading.
- **Stale rate.** Entries past their review window. This should never exceed where it is today, and no check that runs is worth less than no check at all.

Track the three numbers monthly. They are the honest answer to "is this library still alive," and none of them can be satisfied by writing more documents.
