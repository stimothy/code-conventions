---
id: "Q0002"
area: Security
question: "Should GitHub's Dependabot watch the project's dependencies for known vulnerabilities?"
rank: R1
priority: P4
raisedBy: Quartermaster
createdAt: 2026-12-21T05:22:07Z
---

# Dependabot for the project's dependencies

## Context

The Markdown linter is the project's first dependency. Dependabot is off, so nobody is told when a dependency has a known vulnerability. Security settings are the Commander's to decide.

## Details

The linter runs only during development and in checks, and nothing the project ships uses it. The answer changes the repository's settings on GitHub.

## Options

- **A. Alerts only (suggested).** The maintainer is told privately, and nothing else happens.
- **B. Alerts and automatic fixes.** Dependabot also opens pull requests that upgrade the vulnerable package, which adds pull requests to review.
- **C. Neither.**
