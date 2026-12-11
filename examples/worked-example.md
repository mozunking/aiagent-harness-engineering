# Example: a workspace after four weeks

A concrete before/after, so the abstraction has something to land on. This is a compression of a real workspace; content is generic.

## Week 1 — empty scaffold

```
workspace/
├── DISCIPLINE.md          72 lines
├── experience/
├── knowledge/
└── procedure/
```

`lint-discipline.sh` → `72 lines, budget 145 — clean`

## Week 2 — three cases, no promotions

```
experience/
├── 2026-01-06-csv-encoding.md
├── 2026-01-08-timeout-in-tests.md
└── 2026-01-09-wrong-package-version.md
```

`check-promotion.sh` → `0/3 cases have a promotion decision` — three findings.

The fix is not to promote. It is to record the decision:

```markdown
**Promotion candidate:** no — one-off CI flake, environment-specific
```

A recorded "no" is worth as much as a "yes." It stops the same question being re-asked every week.

## Week 3 — one fact promoted, correctly

Case `2026-01-06-csv-encoding.md` was the second time the same CSV reader mangled a BOM. Two dated cases → eligible.

`knowledge/csv-bom-handling.md`:

```markdown
## CSV readers must be opened with utf-8-sig, not utf-8

**Fact:** A UTF-8 BOM at file start is read as part of the first header cell
under `encoding="utf-8"`. Use `utf-8-sig`.

**Scope:** Python `csv` module and pandas `read_csv`. Does not affect
`encoding="latin-1"` paths, which were already BOM-tolerant.

**Evidence:**
- 2026-01-06 — first occurrence, one column name gained a leading `\ufeff`
- 2026-01-15 — reproduced on a second, unrelated dataset

**Supersedes when:** pandas changes default BOM handling, or the pipeline
moves to an ingestion layer that normalizes encoding upstream.

**Verified:** 2026-01-15
```

Note what the entry contains that a note would not: a **scope** (so it isn't applied to latin-1 paths) and a **supersession trigger** (so it can expire).

## Week 4 — a procedure, after it ran twice

```markdown
## Regenerate the published index

**Preconditions:** clean tree, no background writers
**Run:**
    ./scripts/build-index.sh --clean && ./scripts/verify-index.sh
**Expect:** `entries: 214, broken: 0`, exit 0
**Idempotent:** yes — second run byte-identical (verified 2026-01-26)
**Last real run:** 2026-01-26, 214 entries
**Rollback:** `git checkout -- index/`
**Fails when:** the source tree has uncommitted renames — the index will point at old paths
```

The **"Fails when"** line is the one people omit and the one that saves the most time.

## Week 4 — readiness check

| Check | Result |
|---|---|
| `lint-discipline.sh` | 72/145 clean |
| `check-promotion.sh` | 3 findings: 1 untriaged case, 1 knowledge entry with no expiry, 1 ratio warning |
| `check-staleness.sh` | all fresh |

Three findings after four weeks is a normal, healthy number. Zero findings after four weeks usually means the checks are not running.

## The first rule promoted to discipline

By week 6, three separate CSV/encoding incidents had accumulated. One rule earned its place:

```markdown
- **Verify encoding before parsing.** A file that parses without error has not
  been verified as correctly decoded. Assert one known value against its
  expected form before trusting any downstream number.
```

Two lines. Checkable (does the code assert a known value?). Traceable to three cases. That is the bar.

Everything else stayed in `experience/`. Of eleven cases captured in six weeks, one became a fact, one became a procedure, one became a rule, and eight stayed as cases — and the eight are still doing their job, because the next person who hits the same bug finds the case and skips the hour.
