# Changelog

## 0.2.0 — 2026-12-17

Documentation and repository-maintenance release; scripts are unchanged.

- README rebuilt for scanning: badges, two SVG diagrams (five-layer architecture, promotion flow), quickstart, script table, docs map.
- `README.zh-CN.md` — Chinese translation with the same structure.
- Repository essentials: issue templates (failure case / bug report), pull request template, `SECURITY.md`, `CODE_OF_CONDUCT.md`.
- CI (`.github/workflows/ci.yml`) runs `tests/smoke.sh`, which asserts every script passes on a clean tree and fails on a seeded violation.

## 0.1.0 — 2026-12-11

First public release.

- Five-layer model (session / experience / knowledge / procedure / discipline), with **write permission** as the layer boundary rather than content type.
- `templates/DISCIPLINE.md` — 72-line working discipline file, budget 145.
- Four executable checks: `init.sh`, `lint-discipline.sh`, `check-promotion.sh`, `check-staleness.sh`, plus `trace-ledger.sh` for race-free ID allocation.
- `docs/03-failure-atlas.md` — eleven real cases, each with mechanism and cost.
- `docs/06-entropy-and-gc.md` — applies the entropy/GC idea from the harness-engineering literature (OpenAI essay 2026, MIT-licensed concept series at `deusyu/harness-engineering`) to a layered library; adds the `lastReviewed`-is-decoration argument. See `ATTRIBUTION.md`.

### Verified

- `init.sh` creates a valid tree; refuses a non-empty target (exit 1).
- `lint-discipline.sh` exits 0 clean, 1 on: over-budget, undated case, credential pattern, absolute home path. All four tested in both directions.
- `check-staleness.sh` reports age in days; correctly flags a 285-day-old entry and a date-less entry.
- `trace-ledger.sh` allocates distinct IDs under concurrent writers.

### Known limitations

- `lint-discipline.sh` uses `grep` for secret patterns; a hit is a prompt to review, not a proof of a leak.
- No embeddings, no semantic search, by design.
- `trace-ledger.sh` uses `mkdir` as a mutex where `flock` is unavailable (macOS default). Correct, but not fast under heavy contention.
