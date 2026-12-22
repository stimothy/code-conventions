---
id: "G0033"
area: Conventions
summary: "Testing asks every project for a coverage check and does not say that adding a coverage tool to a project that has none is a new dependency."
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-22T18:28:04Z
---

# Testing asks for a coverage check without the limit on adding a tool

## Impact

An agent that follows Testing in a project with no coverage tool may add one unasked. D0052 says the convention gives no leave for that.

## Details

[Testing](../../conventions/general/testing.md) says to have a check that fails when a run of all the tests covers less than 80% of the lines. D0052 decided that check and said that a coverage tool is a dependency, which the convention gives no leave to add. The convention holds the first half only. [Formatting and linting](../../conventions/general/formatting-and-linting.md) has the same kind of limit for its tools.

## Proposed fix

Add one sentence to Testing that says so, in the words of D0052.
