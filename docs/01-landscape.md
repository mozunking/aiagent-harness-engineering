# 01 · Why layered memory is not the innovation

Read this first if you are deciding whether to adopt the playbook. It saves you from rebuilding what already exists.

## The taxonomy was settled in 2023

CoALA — *Cognitive Architectures for Language Agents* (Sumers, Yao, Narasimhan, Griffiths; [arXiv:2309.02427](https://arxiv.org/abs/2309.02427), TMLR 2024) — split agent memory into four types, and the field adopted it as lingua franca:

- **Working** — active context for the current decision cycle
- **Episodic** — what happened, timestamped
- **Semantic** — stable de-temporalized facts
- **Procedural** — how to do things

Every serious system since aligns to it: Letta/MemGPT, Zep, mem0, A-MEM, and the vendor platforms. If your contribution is "I split my notes into facts, cases, and skills," **you have re-derived CoALA.** That is fine, but it is not a novelty claim, and a repository built on it will be read as a rearrangement of existing parts.

The playbook's five layers map onto CoALA with two additions:

| Playbook layer | CoALA equivalent | Note |
|---|---|---|
| Session | Working | — |
| Experience | Episodic | — |
| Knowledge | Semantic | — |
| Procedure | Procedural | — |
| **Discipline** | *(no equivalent)* | Constraints on the other four |
| *(project registry)* | *(no equivalent)* | Physical artifact routing |

So two of the layers are genuinely outside the taxonomy. That is where any real claim has to live.

## What the field itself lists as unsolved

A 2026 survey of memory in software engineering agents (*Memory-Aware Software Engineering Agents*, OpenReview) analyzed ten production harnesses across twenty dimensions and concluded:

- No production harness ships **episodic memory** or **temporal versioning** natively.
- Automated memory generation exists in five harnesses, but **none distinguishes factual from experiential knowledge**.
- Context compaction is **lossy** — "technical details, intermediate reasoning steps, and failed-approach information are discarded."
- Evaluation is immature; gated/deterministic writes versus autonomous self-editing is **unsettled**.

Those four bullets are the opening. The playbook takes a position on all four:

| Gap | Playbook position |
|---|---|
| No episodic store | Experience layer is append-only, dated, never summarized destructively |
| Factual vs experiential conflated | Separate layers with **different write permissions** |
| Lossy compaction | Raw case preserved; abstractions must cite back to it |
| Gated vs self-editing writes | **Gated.** Agent writes cases, human promotes to knowledge |
| Weak evaluation | Checks must not cite their own output; trace log audited against an independent list |

## What the community already has

Checked 2026-12-11 via GitHub API. This is not a claim of completeness — it is the competitive floor you should assume.

| Repository | Stars | What it covers |
|---|---|---|
| `agentsmd/agents.md` | 25,957 | The AGENTS.md format itself |
| `rohitg00/agentmemory` | 30,874 | Persistent memory for coding agents |
| `muratcankoylan/Agent-Skills-for-Context-Engineering` | 18,511 | Context-engineering skill collection |
| `Picrew/awesome-agent-harness` | 2,026 | Harness link collection |
| `eugeniughelbur/obsidian-second-brain` | 5,639 | Markdown-backed cross-session memory |
| `boshu2/agentops` | 467 | "DevOps discipline for AI coding agents" |
| `Taiizor/agents-md-cookbook` | 31 | Tested AGENTS.md templates + linter |

And two that are structurally closest to a personal layered library, both 2026, both nearly invisible:

| Repository | Stars | Overlap |
|---|---|---|
| `lsk-star/ai-workspace` | 1 | Personal knowledge space, AGENTS.md routing, knowledge index, write-back loop |
| `erduo1998-cell/agent-knowledge-loop` | 7 | Knowledge / skill / workflow tiers, provisional≠accepted≠public governance |

**Read that last table carefully.** Two projects with the same architecture as a personal layered library, both well built, both at 1 and 7 stars. Layer count is not what attracts attention. Governance mechanism is harder to copy and easier to argue about — that is the only defensible ground.

## What is left to claim

Three things, and the playbook claims only these:

**1. A hard line budget on the constraint layer, with mandated resolution order.**
The community advises "write short." Nobody enforces it with a failing check and a prescribed merge-before-delete order. Enforcement converts advice into a constraint.

**2. The self-certification prohibition, stated as a general rule.**
"Any check whose input is produced by the thing being checked is void." This is a real methodological rule with real production casualties, and it does not appear as an explicit principle in the memory literature, which focuses on retrieval quality rather than on whether the measurement is honest.

**3. Write permission as the layer boundary.**
Not "facts go here, cases go there," but "the agent may write cases and may not write facts." This is a one-line constraint that eliminates an entire failure class, and it is cheap to copy once stated — which is the point of publishing it.

Everything else in this repository is engineering detail in service of those three.
