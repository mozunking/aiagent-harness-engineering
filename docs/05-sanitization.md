# 05 · Sanitization

This repository is extracted from a working private system. Everything here was reviewed against a concrete removal list before publication. This document states what was removed, why, and how you can verify the repository is clean.

## What was removed

| Category | Removed | Reason |
|---|---|---|
| **Organizations and programs** | Employer names, internal platform names, project codenames, program phase markers | Employer-confidential; identifying |
| **Business specifics** | Real financial figures, metric definitions, internal business rules, client identities | Commercially sensitive |
| **People** | Colleagues, counterparties, family members, children | Privacy; children especially |
| **Identity** | Personal name, job title, reporting lines, city | Not needed to explain any mechanism |
| **Paths** | Absolute home paths, usernames in paths | Trivially identifying |
| **Credentials** | Tokens, API keys, endpoint URLs with embedded auth | Would be a disclosure, not a leak risk |
| **Internal assets** | Private expert packs, internal skill definitions, private knowledge documents | Third-party or confidential content |

## What was deliberately kept

- **The mechanism of every failure.** The value of the failure atlas is that the bug is reproducible in the abstract. Removing the mechanism would leave a list of platitudes.
- **Costs and durations.** "40 minutes, two wrong batches" carries the argument. Anecdotes without cost cannot be triaged.
- **Rule text, verbatim.** Rules were written to be terse; paraphrasing them changes their meaning.
- **The structural shape of the system.** Five layers, write permissions, budget numbers.

## The principle used

> Remove the identifiers. Keep the mechanism. Keep the cost.

A case that says "a project lost two weeks" is still useful and reveals nothing. A case that says "the Q4 treasury program lost two weeks because the regulator's platform rejected the payload" reveals a business context that was never part of the lesson.

## How the check ran

Three gates, all required, in order:

**Gate 1 — Package, then inspect.** Files were bundled into an isolated archive with VCS, dependencies, build artifacts, caches, and certificates excluded, then unpacked into a clean directory. The published tree is that unpacked tree, not the source tree.

**Gate 2 — Sensitive-pattern scan, zero tolerance.** Scanned for:

- Hard credentials: `ghp_`, `gho_`, `github_pat_`, `sk-`, `AKIA`, `Bearer `, `-----BEGIN … PRIVATE KEY`, `.env`, `*.pem`, `*.key`, `*.p12`, connection strings with embedded passwords
- Internal information: private IP ranges, internal domain names, organization and project codenames, real business data, phone numbers, ID numbers, email addresses, absolute home paths (`/Users/<name>`, `/home/<name>`)
- China-specific identifiers: 18-digit ID numbers, mobile numbers, unified social credit codes

Result required: **zero hits**. Any hit stops publication, gets reported with file and line, gets fixed, and the package is rebuilt and rescanned from scratch.

**Gate 3 — Runs.** Every script in `scripts/` was executed in a clean directory with no pre-existing state. Required: `--help` works, the initializer produces a valid tree, the linters exit 0 on a clean tree and exit non-zero on a seeded violation. Both directions tested — a linter that never fails is worthless.

## What you should still verify yourself

I can only claim the scan above ran. You should assume:

1. **Names of open-source projects and papers are accurate as of 2026-12-11** — stars and links change.
2. **No employer-specific content survived** — if you find any, open an issue and it will be removed immediately, no discussion.
3. **The cases are representative, not exhaustive.** Eleven cases were selected from a larger set for having a crisp mechanism and a non-obvious conclusion. Cases that were merely "I was careless" were dropped, because they teach nothing transferable.

## If you are adapting this for your own organization

The same three gates apply, plus one more that matters at organizational scale: **scan the git history, not just the working tree.** A file deleted in commit 40 is still readable in commit 39. If a credential ever existed in history, it must be **revoked and rotated**, not merely removed — removal does not un-disclose it.

Practical order for an internal fork:

1. Start from a fresh `git init`. Do not fork with history.
2. Copy only the documentation and templates you need.
3. Run the sensitive-pattern scan over the *entire* tree.
4. Wire the scan into CI so it runs on every push, not once.
5. Keep the default branch private until a human has read every document end to end.

Step 5 is not bureaucracy. Automated scanning catches patterns. It does not catch "this paragraph describes our undisclosed strategy in my own words."
