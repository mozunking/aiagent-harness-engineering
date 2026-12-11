# 02 · Why not just use a memory tool

Fair question. If `mem0` has 30k stars, a benchmark suite, and a five-minute install, why maintain files by hand?

Because they solve different problems. Memory tools answer **"how do I retrieve the right chunk?"** This playbook answers **"what is my agent allowed to believe, and who signed off?"**

## The comparison

| Dimension | Vector/graph memory (mem0, Zep, Letta) | This playbook |
|---|---|---|
| **Unit** | Chunk or entity | Case, fact, procedure, rule |
| **Write authority** | LLM decides (extract-then-consolidate) | Agent writes cases only; human promotes |
| **Storage** | DB (vector / graph / SQLite) | Plain files under version control |
| **Retrieval** | Embedding + rerank | Path lookup, then read |
| **Failure mode** | Confident recall of something never true | Stale or missing — visible, diffable |
| **Audit** | Opaque; needs tracing infra | `git log` and a trace ledger |
| **Setup** | Service + credentials | `git clone` |
| **Scales to** | Millions of memories | Low thousands, single operator |
| **Best at** | Conversational recall over large corpora | Enforcing process on one long-running workflow |

## Pick by failure mode, not by feature list

This is the only selection criterion that has held up.

**Choose a memory tool when** the corpus is large, the queries are fuzzy, and being occasionally wrong is tolerable because a human reads the output anyway. A support bot recalling "this customer prefers email" — fine. Wrong answers are cheap.

**Choose this playbook when** the output drives an irreversible action, a compliance artifact, or a decision someone will be asked to defend. Then a *confidently wrong* memory is far worse than a *missing* one, and you need every stored belief traceable to a dated source.

The asymmetry matters:

- Missing memory → the agent asks, or does less. Recoverable.
- Fabricated memory → the agent asserts and acts. Often not recoverable.
- Unauditable memory → you cannot tell which of the two happened.

A system that optimizes retrieval recall while leaving write authority with the model is optimizing the wrong variable for the second case.

## Where they compose

They are not exclusive. A common arrangement:

```
retrieval corpus  →  memory tool (vector, many small facts, fuzzy recall)
process authority →  this playbook (few files, strict writes, hard rules)
```

Use the memory tool to *find* things. Use the playbook to decide what the agent is *allowed to treat as settled*. Never let the retrieval tier write into the authority tier without a human in between — that is exactly how a plausible hallucination becomes a standing rule.

## The cost of plain files

Be clear-eyed. Files under git give you audit and diffability. They do not give you:

- **Semantic search.** At a few thousand documents, path-and-grep starts to creak. Mitigation: keep a hand-maintained index with one-line descriptions; it is more accurate than embeddings for this size and costs nothing to read.
- **Concurrency.** Two sessions writing the same file lose data. Mitigation: distinct filenames per session, and a lock for shared counters (see the trace-ledger script).
- **Automatic consolidation.** You will do the promotion by hand. That is the feature, not the bug — but it is real work, budget maybe fifteen minutes a week.

If those costs are unacceptable, use a memory tool and accept the different failure mode. Do not adopt this and then automate the promotion step, because that deletes the only guarantee it offers.
