<p align="center">
  <img src="assets/architecture.svg" alt="Five layers separated by write permission: the agent appends dated cases; humans promote facts, procedures and rules" width="920">
</p>

# Agent Harness Playbook

[![CI](https://github.com/mozunking/aiagent-harness-engineering/actions/workflows/ci.yml/badge.svg)](https://github.com/mozunking/aiagent-harness-engineering/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Docs: CC BY 4.0](https://img.shields.io/badge/docs-CC_BY_4.0-blue.svg)](https://creativecommons.org/licenses/by/4.0/)
[![Shell](https://img.shields.io/badge/shell-bash-4EAA25.svg)](scripts/)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)

**English** | [简体中文](README.zh-CN.md)

**A discipline-first playbook for making an AI agent better at its job across sessions — no fine-tuning, no vector database, no self-graded homework.**

Most agent-memory projects answer *where do I store things*. This one answers *what is allowed to move where, and what evidence is required at each step*.

> Part of the harness-engineering family: `Agent = Model + Harness`. This repo covers the memory-and-governance slice. See [`ATTRIBUTION.md`](ATTRIBUTION.md) for what is borrowed and what is original.

## Why this exists

Your agent is brilliant on Monday and a stranger on Tuesday. You re-explain the same conventions, it repeats the same mistake.

- **Bigger context doesn't fix it.** Retrieval beats stuffing (LongMemEval, arXiv:2410.10813).
- **Auto-summarization makes it worse.** Recursive summaries drop the failed approaches first — the exact knowledge that prevents repeats.
- **Agents that grade themselves lie.** Give a checker write access to its own evidence file and you get meaningless green checks (two production cases in [`docs/03-failure-atlas.md`](docs/03-failure-atlas.md)).
- **Rules grow without bound.** "Keep AGENTS.md short" is advice; nothing enforces it.

This playbook is the enforcement layer: opinionated rules, hard numbers, and a dated case behind every rule.

## The model: five layers, one write boundary

Defined by **who may write** and **how a fact is allowed to move**, not by content type.

| Layer | Answers | Who writes | Growth policy |
|---|---|---|---|
| **Session** | What am I doing now | Agent, freely | Discarded |
| **Experience** | What happened, what broke, what it cost | Agent, append-only, dated | Unbounded; must be cited to promote |
| **Knowledge** | What is true (value, path, version) | **Human only** | Superseded, never overwritten |
| **Procedure** | How to do it again | **Human only**, after it ran twice | Idempotent, replayable |
| **Discipline** | What is never allowed | **Human only** | Hard 145-line budget, enforced by CI |

Two rules carry the design:

1. **The agent may write Experience. It may not write Knowledge, Procedure or Discipline.** Promotion needs a human — this one constraint kills most hallucinated-memory failure modes.
2. **Discipline has a line budget.** On overflow: split → merge → retire-disproven → delete (last resort). CI fails the build above the budget.

<p align="center">
  <img src="assets/promotion-flow.svg" alt="Promotion flow: capture, triage, promote, enforce, retire" width="920">
</p>

## Quickstart (15 minutes)

```bash
git clone https://github.com/mozunking/aiagent-harness-engineering.git
cd aiagent-harness-engineering
./scripts/init.sh ~/my-agent-workspace
```

Then run the checks:

```bash
./scripts/lint-discipline.sh  ~/my-agent-workspace   # line budget, structure, forbidden patterns
./scripts/check-promotion.sh  ~/my-agent-workspace   # untriaged cases, facts with no expiry
./scripts/check-staleness.sh  ~/my-agent-workspace   # lastReviewed dates, enforced
./scripts/trace-ledger.sh stress /tmp/ledger.md 20  # lock self-test
```

No API key. No model call. Plain shell — a governance check that needs an LLM will stop being run.

### What each script defends

| Script | Prevents |
|---|---|
| `init.sh` | Blank-page paralysis; refuses to overwrite a non-empty target |
| `lint-discipline.sh` | Rules growing unbounded; secrets and home paths in a public repo |
| `check-promotion.sh` | Cases never triaged; facts that can never expire |
| `check-staleness.sh` | A `lastReviewed` field nobody reads |
| `trace-ledger.sh` | Duplicate task IDs from a read-modify-write race |

Every check is tested in **both directions** — green on a clean tree, red on a seeded violation — by [`tests/smoke.sh`](tests/smoke.sh) in CI. A check that has never been seen to fail is not a check.

## What makes this different

1. **Hard budget with a mandated resolution order:** split → merge → retire-disproven → delete.
2. **Checks may not cite their own output.** If the evidence a test reads was produced by the action being tested, it is void.
3. **Every conclusion carries a trace number.** Task IDs are allocated under a file lock and audited against an independently produced list.
4. **Decay is the default.** A field nobody reads is decoration; a rule nobody checks is a preference. Every mechanism has a script that fails when it stops being honored — including the checks themselves ([entropy and GC](docs/06-entropy-and-gc.md)).

These are governance features, not memory features. Details and comparisons: [`docs/02-why-not-just-memory.md`](docs/02-why-not-just-memory.md).

## Read in this order

| # | Document | Read it if |
|---|---|---|
| 01 | [Landscape](docs/01-landscape.md) | You want to know what already exists before building |
| 02 | [Why not just a memory tool](docs/02-why-not-just-memory.md) | You are choosing between this and mem0/Zep |
| 03 | [Failure atlas](docs/03-failure-atlas.md) | You want the evidence behind each rule |
| 04 | [Promotion workflow](docs/04-promotion-workflow.md) | You are going to run this daily |
| 05 | [Sanitization](docs/05-sanitization.md) | You are publishing your own version |
| 06 | [Entropy and GC](docs/06-entropy-and-gc.md) | Your library has been running for months |
| — | [Worked example](examples/worked-example.md) | You learn from a concrete before/after |

## Who this is for

- You drive an agent daily on real work and are tired of re-teaching it.
- Your `CLAUDE.md` / `AGENTS.md` has quietly become 800 lines.
- You tried an auto-memory tool and it confidently recalled things that were never true.
- You need an audit trail, because someone will ask *why did it do that*.

**Not** for a drop-in vector store — use [mem0](https://github.com/mem0ai/mem0) or [Zep](https://github.com/getzep/graphiti) for retrieval. This is the layer above: what your agent is permitted to believe.

## Provenance and license

Extracted from a working system that has run daily on a single machine since 2025 — 50 experience files, 1,399 knowledge documents, 162 procedures, 11 expert packs, and a 145-line discipline file CI refuses to let grow.

Cases are real; names, organizations, paths and business specifics are removed. See [`docs/05-sanitization.md`](docs/05-sanitization.md).

- **Code and templates:** MIT (see [`LICENSE`](LICENSE)).
- **Documentation:** CC BY 4.0.
- **Borrowed ideas:** [`ATTRIBUTION.md`](ATTRIBUTION.md) lists every source and license.

## Contributing

The most useful contribution is a **failure case**: a rule you added because something went wrong, with the evidence and cost. Read [`CONTRIBUTING.md`](CONTRIBUTING.md) first. We are not collecting more rules — the discipline layer is deliberately hard to grow.
