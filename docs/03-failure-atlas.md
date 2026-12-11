# 03 · Failure atlas

Every rule in the [discipline template](../templates/DISCIPLINE.md) exists because something went wrong and the failure was not obvious in advance. This document is the evidence base. If a rule seems fussy, find its case here first.

Cases are real, from a system in daily production use. Names, organizations, business specifics, and absolute paths have been removed; the mechanism is exactly as it happened.

Each case follows: **symptom → the fix that made it worse → root cause → the rule → how to check you are not repeating it.**

---

## Case 01 — The check that certified itself

**Symptom.** A smoke-test ledger showed 61% failure across 307 rows. The project index said, in writing, "the ledger is the source of truth." So the pass rate was declared to be 39%, monthly throughput was judged near-idle, and two weeks were spent looking for the cause of a collapse that had not happened.

**The fix that made it worse.** Adding more instrumentation to the ledger. That just produced more fabricated failures.

**Root cause.** The test harness's ledger-writing function had no gate. When the harness ran, it *wrote its own evidence*, and the writing path included synthetic FAIL entries generated to test the FAIL path. Those synthetic entries were indistinguishable from real ones. 185 of 307 rows (61%) were manufactured by the test itself.

**Rule.** Every write path in a checker needs its own switch. A single global flag on the main function is not enough — you must enumerate *all* writes (`open(..., "a"/"w")`, every persisted state) and gate each one.

**How to check.** Run the checker with state-writing disabled and assert the evidence file changes by **0 bytes and 0 lines**. Then run the full path and assert it grows by **exactly 1**. Both directions are required: a welded-shut gate passes the first test trivially, so without the second test you cannot distinguish "correctly gated" from "never writes."

The real fix took the ledger from 307 rows to 307 rows, difference zero.

---

## Case 02 — The backup check that proved backups existed because it had just made them

**Symptom.** A backup-verification script reported 111 of 111 files as unprotected. Alarming, and wrong.

**The fix that made it worse.** The first repair changed the criterion from "current content has been snapshotted" to "a snapshot exists with an earlier mtime." That reported 27 files as correctly backed up — *all 27 of which had just been backed up by the repair run itself.*

**Root cause.** Two compounding errors.

1. The criterion was satisfiable by the act of checking. A backfill run creates the very artifact it then observes.
2. Timestamp precision. The manifest recorded seconds; `mtime` carried microseconds. A snapshot taken in the same second always compared as "earlier or equal," so freshly created backups looked pre-existing.

**Rule.** Ask of any existence check: *who wrote this record, when, and was it produced by the action being judged?* If yes, it is not independent evidence. And when comparing times, **truncate to the same precision on both sides** — never let a sub-second difference grant a false acquittal.

**How to check.** After a corrective action, the count of historical violations must be **unchanged**. If repairing caused past violations to disappear, the checker is testifying about itself.

---

## Case 03 — "All archived" measured against a list that included the files being measured

**Symptom.** An archiving audit reported 131 of 132 files correctly archived. The true figure was 7 of 47.

**Root cause.** The baseline set was the full registry, which *contains an entry for every file the audit itself created*. Comparing the registry against itself yields near-total agreement by construction.

**Rule.** When judging "has batch X been archived into target Y," the baseline may only be drawn **from target Y itself** (rows whose source is the target). Never from the union of source and target.

**How to check.** Compute both numbers. If full-set comparison and target-only comparison disagree wildly, you have found the bug rather than an archive gap.

---

## Case 04 — Concurrent writers, same counter, three collisions in one day

**Symptom.** Three trace records on the same day received the same ID (3, 4, 5), corrupting the audit trail for an entire day's work.

**Root cause.** ID allocation was "count existing entries, add one." Two sessions reading the count simultaneously both get *n*, both write *n+1*. Classic read-modify-write race, and it is invisible in single-session testing — which is how it survived to production.

**Rule.** Never allocate a sequence number by counting. Allocate inside a **file lock**, computing max+1 *and writing* within the same critical section, then re-read to confirm. Counting is a read; allocation is a read-modify-write; they are not interchangeable.

**How to check.** Launch N concurrent writers, assert N distinct IDs, and re-run — the check must be idempotent and self-cleaning.

---

## Case 05 — The dry run that certified a command that had never been run

**Symptom.** A sync script was reported as working. It then failed five consecutive times in real use.

**The fix that made it worse.** Each failure was addressed by re-reading the dry-run output, which kept looking fine.

**Root cause.** The script had copied a `--no-edit` flag from an unrelated command onto `git rebase`. The dry run did not exercise the flag. The author verified syntax, not behavior, and treated the two as equivalent.

**Rule.** A dry run, a syntax check, and a lint pass are **not** evidence that a command works. Any change to automation or a scheduled task must be followed by **one real execution with real output** — a log line, a state file, a diff.

**How to check.** Can you paste the actual run's output? If the answer is a dry run, the answer is no.

---

## Case 06 — Silent zero from a search that could not match

**Symptom.** A search for Chinese text in command output returned zero matches. The conclusion drawn was "the content is not there." It was there, 40+ times.

**Root cause.** Three independent causes, all producing an identical silent zero:

1. **Encoding.** The pipeline was not UTF-8 aware; the pattern never had a chance.
2. **Alternation dialect.** The bundled `grep` did not honor `\|` alternation in basic regex, so an alternation pattern matched literally nothing.
3. **Line endings.** CRLF endings meant anchored patterns could never match at end-of-line.

This one recurred across weeks because a zero result was read as a fact rather than as a failure to search.

**Rule.** Never treat zero matches as evidence of absence until all four causes are excluded: encoding, regex dialect, line endings, and genuine absence. Prefer a search tool that handles encoding natively over a shell pipeline.

**How to check.** When a search returns zero and you expected results, run a control pattern you know exists in the same corpus. If the control also returns zero, the instrument is broken, not the data.

---

## Case 07 — A data feed that answered 200 with the wrong number

**Symptom.** An elevation query returned 1028 m for a peak whose actual height is 2744 m. HTTP 200, well-formed JSON, plausible number.

**Root cause.** The service's coverage at that coordinate was interpolated or from a coarse tile. Correct protocol, wrong value. Nothing in the response indicated a problem.

**Rule.** A 200 is not a verification. Numeric data from an external source must be **cross-checked against a second source or a known reference value** before it enters any deliverable.

**How to check.** Keep one known-good reference point per data source. If the source cannot reproduce it, the source is not usable for that purpose — regardless of status code.

---

## Case 08 — The subagent report with five invented symbols

**Symptom.** A delegated code review returned a well-structured seven-section report. Five key symbol names in it had **zero occurrences** in the repository.

**Root cause.** Delegated analysis is summarized, not verified. A confident summary of an unread file is indistinguishable from a confident summary of a read one — from the outside.

**Rule.** Every delegated or external finding must be **spot-verified** before use: grep the symbol names, open the cited paths, check the line numbers. A self-report of "I applied your feedback" is not evidence; compare the feedback list against the diff.

**How to check.** Pick the three most load-bearing claims and verify each mechanically. If any fails, discard the whole report and redo the work — partial trust in an unverified report is how invented symbols reach production.

---

## Case 09 — Measuring against the wrong ruler

**Symptom.** A mirror-sync verification using 3-of-N spot checks reported "identical." A full comparison found the mirrors had diverged.

**Root cause.** Sampling was chosen for speed and the sample happened to hit the pages that were correct.

**Rule.** Mirror or copy verification is **per-item hash comparison**. Sampling is not a valid verification method for equality claims, at any sample size.

**How to check.** The check must produce a count: N compared, 0 differing. A percentage is not an answer.

---

## Case 10 — The instruction that was treated as a scope change

**Symptom.** A user said "rename it to X." The assistant renamed the title *and* restructured the document, dropping two sections. The work was discarded.

**Root cause.** "Change to X" was parsed as "redesign around X." The distinction between *renaming* and *repositioning* was never made explicit, and the default chosen was the expensive one.

**Rule.** "Change to X" means swap the name and top bar. Body, sections, and diagrams stay byte-identical. If a structural change is genuinely required, that is a scope change: **ask first.**

The inverse is equally binding: when a user says "X is also wrong," that is a *question*, not an instruction. Restate it and wait.

**How to check.** Before any rename task, state the diff you intend: "title and header only, N lines." If the number is large, you have misread it.

---

## Case 11 — Density never measured, so four rounds were wasted

**Symptom.** A deck was rebuilt four times. Each version looked reasonable; each was wrong in the same way.

**Root cause.** The reference was described with adjectives ("like that old courseware") instead of quantities. Without a measurable target — characters per page, figures per section, blocks per screen, rows per table — "similar style" was re-guessed every round.

**Rule.** When a reference artifact exists, **quantify it before writing**: every page's character count, figure count, table count. Copy the density, not the adjectives. If the reference cannot be quantified, offer three concrete candidates and let the user pick.

**How to check.** Write the target density as numbers in the plan. If the plan contains "similar" or "clean," it does not contain a target.

---

## What these have in common

Nine of eleven cases share one shape: **a measurement that was structurally incapable of detecting the failure it was supposed to detect**, and nobody noticed because it returned a confident number.

- Cases 01–03: the measurement read its own output.
- Case 05: the measurement never executed the thing.
- Case 06: the measurement could not match, and returned zero.
- Case 08: the measurement summarized instead of reading.
- Case 09: the measurement sampled instead of comparing.

That is the argument for having a discipline layer at all. The expensive failures are not the ones where the agent does the wrong thing. They are the ones where the agent does the wrong thing **and the check says it's fine.**
