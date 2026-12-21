---
id: "Q0001"
area: Checks
question: "Must the `Markdown lint` check pass before a pull request can merge into the default branch?"
rank: R1
priority: P4
raisedBy: Quartermaster
createdAt: 2026-12-21T05:22:07Z
---

# Require the Markdown lint check

## Context

The `Markdown lint` check runs on every pull request, but the ruleset on the default branch requires no check. A pull request can therefore merge while the check fails. Only the Commander decides which checks are required.

## Details

The answer changes the ruleset in the repository's settings on GitHub. D0002 records that no check is required, so a yes replaces that part of it.

## Options

- **A. Require it (suggested).** The check is fast and has no path filter, so it never blocks a pull request by being skipped.
- **B. Leave it optional.** Failures are visible but do not stop a merge.
