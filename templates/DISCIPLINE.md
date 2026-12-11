# WORKING AGREEMENTS

> **This file is the discipline layer.** Agent: read it at the start of every task.
> **Budget: 145 lines.** CI fails above this. If a rule must be added, split or merge first — see `docs/04-promotion-workflow.md`.
>
> Replace the examples below with your own. Delete what does not apply — an unused rule costs context on every task, forever.

---

## 0. Before starting (run for every task)

- **Ask before assuming.** If a requirement, format, data source, or scope is ambiguous, resolve it first. One question at a time, each with 2–3 concrete options and the cost of each. Never proceed on a default you invented. The rule is *ask wrongly once beats rework for a round*.
- **Get a reference, not an adjective.** "Like that old report" is not a specification. Get a file name and page number, or three candidates to choose from. Then **measure it**: characters per page, figures per section, rows per table. Without numbers, expect rework.
- **State the plan before producing.** Three documents, each confirmed, before any deliverable: overall approach → detailed spec → implementation/design. Exceptions: pure lookup, typo fix, one-off script, single-point fix under 30 minutes.
- **Name the file format explicitly.** A deck, a document, and a spreadsheet are not interchangeable, and markdown is a working note, not a deliverable. Getting this wrong invalidates all content downstream.

## 1. Evidence

- **Verify before asserting.** Any claim about file contents, API behavior, versions, paths, or numbers requires a command run or a document read. Mark conclusions **verified** or **unverified** — never blend them.
- **Zero matches is not absence.** Before concluding "it isn't there," exclude: encoding, regex dialect, line endings. Run a control pattern you know matches. If the control fails, the instrument is broken.
- **A 200 is not a verification.** External data must be cross-checked against a second source or a known reference value before entering a deliverable.
- **Never count by eye.** Line counts, item counts, section counts: read them from a command, and re-read after writing. Do not trust a truncated listing to judge whether a directory is empty.
- **Delegated findings get spot-verified.** Pick the three most load-bearing claims in any subagent or external report and check each mechanically. One failure invalidates the report.

## 2. Checks and measurements

- **A check may not cite its own output.** If the evidence a test reads was produced by the action being tested, it is void. Ask: who wrote this record, when, and was it a byproduct of the thing being judged?
- **Every write path in a checker needs its own gate.** One global switch is insufficient. Enumerate all writes, then assert: with gating on, evidence changes by **0 lines**; with the normal path, by **exactly 1**.
- **Repairing must not erase history.** After a corrective action, the count of prior violations must be unchanged. If repairs made past violations disappear, the checker is testifying about itself.
- **Compare baseline against the target set only.** Judging "is X archived into Y" must draw its baseline from Y, never from the union of X and Y.
- **Equality claims require per-item comparison.** Sampling cannot verify that two trees match, at any sample size. Report "N compared, 0 differing."
- **Truncate timestamps to the same precision on both sides.** Sub-second differences must never grant a clean verdict.

## 3. Execution

- **Allocate sequence numbers inside a lock.** Never count-then-write. Compute max+1 and write in the same critical section, then re-read to confirm.
- **Dry runs, syntax checks, and linters are not evidence that something works.** Any change to automation or a scheduled task requires one real execution, with the output pasted.
- **Do not write to a shared file in parallel sessions.** Distinct filename per session; a lock for anything shared.
- **Never poll with a sleep loop.** Long work goes to the background and gets a completion signal. Independent tasks run concurrently. Large files are located by pattern, then read in sections.
- **Read exit codes immediately.** Do not read `$?` after another statement, and do not pipe a command whose exit code you need.

## 4. Changes

- **Back up before modifying, with a timestamp, preserving structure.** Give the rollback command in the same message.
- **Verify a complete file list before deleting anything.** Truncated output has caused near-misses. If the verified list contradicts the premise of the deletion, stop and report.
- **Pre-check every anchor before a batch replace.** Assert the count at each site, write once, then assert the old value now appears zero times.
- **Idempotent patches.** Running twice must produce byte-identical output. Existing target → skip and log; missing anchor → fail loudly.
- **When the same logic exists in two places, test both against one fixture.** Duplicate implementations drift silently.

## 5. Checks that fail

- **Suspect the evidence chain before suspecting the code.** A red result means either the artifact is wrong or the requirement changed. Requirement changes must be registered explicitly, with what changed and why — never a relaxed assertion.
- **Self-test the ruler.** Before trusting a checker's verdict, confirm it can fail: inject a known defect and verify it reports red.
- **Report the number, not the adjective.** "Passed" is not a result. "145 lines, budget 145" is.

## 6. Delivery

- **Lead with the conclusion.** First sentence: done or not, the key number, the file path. No preamble.
- **Every section gets an informative heading.** A heading that could sit above any section is not a heading.
- **State verification level:** verified / unverified / known defects. Never say "it's live" without having seen it render.
- **Interface work gets seen.** Screenshot or render before claiming completion; check the printed output too if you claim it prints.
- **Separate delivery from archive.** Name what was produced and where it went.

## 7. Closure

- **Every task leaves a trace, including small ones.** No exceptions for "it was trivial."
- **Write the log before ending the session.** Even "nothing new, because X."
- **Promote only with human sign-off.** The agent writes cases. It does not write facts or rules.

---

*Everything above traces to a documented failure. See `docs/03-failure-atlas.md` before removing a rule — the case is usually worse than the rule is annoying.*
