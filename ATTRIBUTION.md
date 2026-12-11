# Attribution and prior work

This repository sits inside an active field. Almost none of the *ideas* are new; what is new is a specific combination applied to a personal layered library, plus a few mechanisms. This file states exactly what came from where, so that a reader can go to the primary source instead of trusting a summary.

If you are evaluating whether this is worth your time, read this file before the README. It is deliberately unflattering.

---

## Concepts borrowed

| Concept | Source | License | What this repo adds |
|---|---|---|---|
| Four-type memory taxonomy (working / episodic / semantic / procedural) | CoALA — Sumers, Yao, Narasimhan, Griffiths, [arXiv:2309.02427](https://arxiv.org/abs/2309.02427), TMLR 2024 | Academic paper, cite-only | A fifth layer (discipline) and the observation that write permission, not content type, should be the boundary |
| `Agent = Model + Harness`; repository as system of record; map-not-manual; mechanical enforcement; agent readability; entropy and garbage collection | OpenAI harness-engineering essay, February 2026 (Ryan Lopopolo) | Published essay, cite-only | Application to a layered library; see the note below on which parts are restated |
| Concept series expanding the above, six concepts plus two extensions | [`deusyu/harness-engineering`](https://github.com/deusyu/harness-engineering) | **MIT** | `docs/06` follows its entropy/GC structure; the `lastReviewed`-as-decoration argument and `check-staleness.sh` are not in the upstream series |
| Harness reading list and broader course material | [`walkinglabs/learn-harness-engineering`](https://github.com/walkinglabs/learn-harness-engineering) | MIT | Nothing — listed as recommended reading only, no content reproduced |
| Context engineering as a discipline; progressive disclosure | [`muratcankoylan/Agent-Skills-for-Context-Engineering`](https://github.com/muratcankoylan/Agent-Skills-for-Context-Engineering) | MIT | Nothing directly; informed the "keep the discipline file short" argument |
| Memory systems as retrievable stores | mem0 ([arXiv:2504.19413](https://arxiv.org/abs/2504.19413)), Zep/Graphiti ([arXiv:2501.13956](https://arxiv.org/abs/2501.13956)), MemGPT/Letta ([arXiv:2310.08560](https://arxiv.org/abs/2310.08560)) | Papers + OSS | A different problem: write authority rather than retrieval quality |
| Evaluation weakness as an open problem | *Memory-Aware Software Engineering Agents* survey (OpenReview), 2026 | Cite-only | A concrete position (checks may not cite their own output) rather than a survey |

## What is actually original here

Being precise, because vagueness here is how projects overstate themselves:

1. **Write permission as the layer boundary.** Not "facts go here, cases go there" but "the agent may append cases and may not write facts." One line, eliminates a failure class.
2. **A hard line budget with a mandated resolution order** (split → merge → retire-disproven → delete). The community advises brevity; this enforces it and prescribes the order.
3. **The self-certification prohibition stated as a general rule**, with production cases. The survey names evaluation as immature; this states a specific rule and shows two occasions where breaking it produced a 61% false-failure rate.
4. **`check-staleness.sh` and the `lastReviewed`-is-decoration argument.** A field no script reads is worse than no field, because it stops anyone from asking.
5. **The five scripts themselves**, as runnable artifacts rather than prose.

That is five items. Everything else in these pages is either borrowed, standard practice, or engineering detail.

## Deliberate non-claims

- **This is not a memory system.** It does not retrieve, embed, or rank. See `docs/02`.
- **This is not a harness framework.** It does not wrap a model, manage tools, or run sandboxes. It governs what an agent is allowed to treat as settled.
- **The layer count is not a contribution.** Five versus four versus seven is arbitrary; the enforcement mechanisms are the contribution.
- **No benchmark numbers are claimed.** There is no evaluation here beyond "each script was seen to fail on a seeded violation." That is a correctness check, not a performance claim.

## Quote and reuse

Code and templates are MIT — use them, no permission needed. Documentation is CC BY 4.0 — quote it, attribute it.

If you copy `docs/06` wholesale, keep this file's attribution with it. The upstream essay and concept series did the harder work of identifying the problem in the first place, and they are where a reader should be sent.

## Corrections

If any sentence in this repository restates someone else's idea without credit, that is a defect, not a citation style. Open an issue titled `attribution: <file>` and it will be fixed or the paragraph removed.
