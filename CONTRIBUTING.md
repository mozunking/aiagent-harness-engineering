# Contributing

The discipline layer is **deliberately hard to grow**. A pull request that adds a rule without a documented failure behind it will be declined, and that is the intended behavior.

## What we most want

**A failure case.** This is the highest-value contribution and the one most likely to be merged.

Format: copy [`templates/experience/CASE-TEMPLATE.md`](templates/experience/CASE-TEMPLATE.md) and fill every field. The two fields that decide whether it gets merged:

- **Root cause** — the *mechanism*, not "I was careless." "The check read the manifest that the check itself wrote" is a mechanism. "I made a mistake" is not.
- **Cost** — a number. Minutes, hours, batches discarded. A case without cost cannot be triaged against other cases, so it cannot justify a rule.

Cases do not need to be about this repository. They need to be about a check that lied, a measurement that could not detect its own failure, or a rule that quietly stopped being followed.

## What we will decline

| Contribution | Why it is declined |
|---|---|
| "Add memory search / embeddings" | Different problem. See [`docs/02`](docs/02-why-not-just-memory.md). |
| "Let the agent auto-promote its own cases" | Deletes the only guarantee this offers. |
| "Raise the discipline budget" | Propose the split or the merge instead. |
| "Add 30 best-practice rules" | Rules without cases are unverifiable and will rot. |
| Reformatting the whole repo | Unreviewable diff. Send one change. |

## If you disagree with a rule

Open an issue titled `rule: <the rule>` and include: the rule text, the situation where it was wrong, and what the rule should say instead. Rules have been changed this way. The bar is a counter-example, not a preference.

## If you find leaked personal or organizational information

Open an issue immediately, or email if the repository owner has one listed. It will be removed without discussion. Do not open a PR that only deletes it — a file removed in a commit is still readable in the commit before it.

## Running the checks before you submit

```bash
bash tests/smoke.sh          # clean pass + seeded failures for every script
```

The smoke suite is the same command CI runs. If you add a script, add one clean assertion and one seeded-failure assertion for it to `tests/smoke.sh` — a check that has never been seen to fail is not a check.

To try the playbook end to end:

```bash
./scripts/init.sh /tmp/ws && ./scripts/lint-discipline.sh /tmp/ws
```
