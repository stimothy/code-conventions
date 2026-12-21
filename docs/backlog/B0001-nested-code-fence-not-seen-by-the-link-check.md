---
id: "B0001"
area: Installer
summary: The link check of the generator may not see a code fence that is indented more than three spaces inside a list item, and would then check the links inside the code. It is not tested.
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-21T23:46:43Z
---

# Nested code fence not seen by the link check

## Impact

A convention with a code block inside a nested list item could fail `scripts/build-seed.sh --check` for a link that is only text inside the code. Nothing wrong would be installed: the failure is false, and it stops a pull request until the convention is reworded. No convention has such a block today.

## Details

The link check of `scripts/build-seed.sh` reads a convention line by line and skips fenced code, as [Rule files](../design/0005-rule-files.md) describes. A Proofmaster that reviewed the generator noted, without testing it, that a fence opener indented more than three spaces, as inside a nested list item, is not taken for a fence. The expected behavior is that the lines of such a block are skipped like any other code. The actual behavior is not confirmed.

## Proposed fix

First show the fault with a test case. If it is real, either let the check accept an indented fence inside a list item, or say in the design doc that the check does not read such a fence, beside the other forms it does not read.
