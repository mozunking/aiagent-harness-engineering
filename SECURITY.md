# Security Policy

## What this repository is

This repository contains shell scripts and Markdown documentation. It does not run a service, process untrusted input, or ship credentials.

## Reporting a sensitive leak

If you find credentials, personal data or organizational information in this repository:

1. Open a [GitHub Security Advisory](https://docs.github.com/en/code-security/security-advisories) (private) if available, **or** open an issue with the title `security: possible leak` and **do not paste the sensitive value** into the issue.
2. Include the file path and line number only.
3. Maintainers will remove the content and rotate anything exposed.

## Using the scripts

- `lint-discipline.sh` uses `grep` regex patterns for common secret formats and absolute home paths. A clean result is a prompt to review, not a proof of safety. Always review your own diff before publishing.
- Never commit real credentials, customer data, private library contents, or absolute local paths to a public workspace.

## Supported versions

Only the `main` branch receives fixes.
