# Agent Harness Playbook

**A discipline-first playbook for making an AI agent get better at its job across sessions — without fine-tuning, without a vector database, and without letting it grade its own homework.**

Most "agent memory" projects answer *where do I store things*. This one answers *what is allowed to move where, and what evidence is required at each step.*

> **Part of the harness-engineering family.** `Agent = Model + Harness`. This repository covers one slice of the harness: the memory-and-governance layer. It complements — and does not replace — the broader reading in [`walkinglabs/learn-harness-engineering`](https://github.com/walkinglabs/learn-harness-engineering) and [`deusyu/harness-engineering`](https://github.com/deusyu/harness-engineering). Start with those; they are broader and better sourced than this.
>
> **What came from where:** see [`ATTRIBUTION.md`](ATTRIBUTION.md). It lists every borrowed concept with its source and license, and states plainly which five things are original. Read it before deciding this is worth your time.

---

## The problem nobody solves

Your agent is brilliant on Monday and a stranger on Tuesday. You paste the same conventions again. You explain the same three constraints. It repeats the same mistake you corrected two weeks ago.

The standard fixes fail in specific, predictable ways:

- **Bigger context does not fix it.** LongMemEval (arXiv:2410.10813) shows a ~30% accuracy drop on long histories with long context alone. Retrieval beats stuffing.
- **Auto-summarization makes it worse.** Recursive summarization compounds loss — technical detail and *the failed approaches* evaporate first, which is exactly the knowledge that prevents repeats.
- **Agents that grade themselves lie.** Give a checker write access to its own evidence file and you get green checkmarks with no meaning. We have production scars from this (see [`docs/03-failure-atlas.md`](docs/03-failure-atlas.md)).
- **Rules grow without bound.** The common advice is "keep AGENTS.md short." Nobody enforces it. Files reach 2,000 lines, load cost balloons, and the model starts ignoring the middle.

This playbook is the enforcement layer. It is opinionated, it has hard numbers, and every rule carries a case where it was violated.

---

## The core idea: three layers, defined by write permission

Most systems define layers by *content type*. That is why they drift. Define them by **who may write, and how a fact is allowed to move between them** instead.

```mermaid
flowchart LR
    S["Session<br/>ephemeral"] -->|"on task completion<br/>append only"| E["Experience<br/>dated, case-based"]
    E -->|"needs human sign-off<br/>2+ occurrences"| K["Knowledge<br/>stable facts"]
    E -->|"needs human sign-off<br/>reproducible steps"| P["Procedure<br/>executable"]
    K -->|"read at task start"| S
    P -->|"read at task start"| S
    D["Discipline<br/>hard budget: 145 lines"] -.->|"constrains all writes"| S
```

| Layer | Answers | Write rule | Growth policy |
|---|---|---|---|
| **Session** | What am I doing right now | Agent, freely | Discarded |
| **Experience** | What happened, and what broke | Agent, append-only, must be dated | Unbounded, but must be cited to be promoted |
| **Knowledge** | What is true (a value, a path, a version) | **Human only** | Superseded, never silently overwritten |
| **Procedure** | How to do it again | **Human only**, after it ran twice | Idempotent, replayable |
| **Discipline** | What is never allowed | **Human only** | Hard line budget, enforced by CI |

Two rules make this work, and they are the whole point:

1. **An agent may write Experience. It may not write Knowledge or Procedure.** Promotion requires a human. This single constraint kills most hallucinated-memory failure modes.
2. **Discipline has a line budget.** When it overflows you merge or split — you never just append. We run 145 lines and a CI check fails the build above it.

---

## Quickstart (15 minutes)

```bash
git clone https://github.com/mozunking/aiagent-harness-engineering.git
cd aiagent-harness-engineering
./scripts/init.sh ~/my-agent-workspace
```

That creates a working five-layer skeleton. Then:

```bash
./scripts/lint-discipline.sh ~/my-agent-workspace   # line budget + forbidden patterns
./scripts/check-promotion.sh ~/my-agent-workspace   # untriaged cases, facts with no expiry
./scripts/check-staleness.sh ~/my-agent-workspace   # the lastReviewed field, enforced
```

None of them needs an API key. None calls a model. They are plain shell, because a governance check that requires an LLM to run is a check that will stop being run.

### What each script defends

| Script | Prevents |
|---|---|
| `init.sh` | Blank-page paralysis; also refuses to overwrite a non-empty target |
| `lint-discipline.sh` | Rules growing without bound; secrets and home paths in a public repo |
| `check-promotion.sh` | Cases that are never triaged; facts that can never expire |
| `check-staleness.sh` | A `lastReviewed` field that no one reads |
| `trace-ledger.sh` | Duplicate task IDs from a read-modify-write race |

Each one has been tested in **both directions** — passing on a clean tree, failing on a seeded violation. A check that has never been seen to fail is not a check.

---

## What actually makes this different

Read the [comparison table](docs/02-why-not-just-memory.md) for the long version. The four claims worth checking:

**1. Hard budget with a mandated order of resolution.** Overflow is resolved by *split → merge → delete-disproven*, in that order. Deleting to hit the number is explicitly the last resort, because a file that fits but dropped its evidence is worse than one that doesn't fit.

**2. Checks may not cite their own output.** Any check whose input is a byproduct of the thing being checked is invalid. Concretely: if a "was this file backed up?" test reads a manifest that the backup step itself wrote, it will report 100% pass forever. We shipped that bug twice ([case 01](docs/03-failure-atlas.md)).

**3. Every conclusion carries a trace number.** Task IDs are allocated inside a file lock, never by counting entries, because counting races. The trace log is append-only and audited against an independently produced list — copying the claimed list is treated as *no evidence at all*.

**4. Decay is treated as the default, not the exception.** A field nobody reads is decoration. A rule nobody checks is a preference. Every mechanism here has a script that fails when it stops being honored, including the staleness of the mechanisms themselves — see [entropy and garbage collection](docs/06-entropy-and-gc.md).

None of those four are memory features. They are governance features, and they are what actually stop the decay.

## Read in this order

| # | Document | Read it if |
|---|---|---|
| 01 | [Landscape](docs/01-landscape.md) | You want to know what already exists before building |
| 02 | [Why not just a memory tool](docs/02-why-not-just-memory.md) | You are choosing between this and mem0/Zep |
| 03 | [Failure atlas](docs/03-failure-atlas.md) | You want the evidence behind each rule |
| 04 | [Promotion workflow](docs/04-promotion-workflow.md) | You are actually going to run this daily |
| 05 | [Sanitization](docs/05-sanitization.md) | You are publishing your own version |
| 06 | [Entropy and GC](docs/06-entropy-and-gc.md) | Your library has been running for months |
| — | [Worked example](examples/worked-example.md) | You learn better from a concrete before/after |

---

## Who this is for

- You drive an agent daily on real work and are tired of re-teaching it.
- You have a `CLAUDE.md` / `AGENTS.md` that has quietly become 800 lines.
- You tried an auto-memory tool and found it confidently recalling things that were never true.
- You need an audit trail, because someone will eventually ask *why did it do that*.

It is **not** for you if you want a drop-in vector store. Use [mem0](https://github.com/mem0ai/mem0) or [Zep](https://github.com/getzep/graphiti) for that. This is the layer above: what your agent is permitted to believe.

---

## Provenance

Extracted from a working system that has run daily on a single machine since 2025, currently at 50 experience files, 1399 knowledge documents, 162 procedures, and 11 expert packs — with a 145-line discipline file that CI refuses to let grow.

The cases in the failure atlas are real. Names, organizations, paths and business specifics are removed; the mechanism is intact. See [`docs/05-sanitization.md`](docs/05-sanitization.md) for exactly what was removed and why.

## License

MIT for code and templates. Documentation is CC BY 4.0.

## Contributing

The most useful thing you can send is a **failure case**: a rule you added because something went wrong, with the evidence that proved it. See [CONTRIBUTING.md](CONTRIBUTING.md). We are not collecting more rules — the discipline layer is deliberately hard to grow.
