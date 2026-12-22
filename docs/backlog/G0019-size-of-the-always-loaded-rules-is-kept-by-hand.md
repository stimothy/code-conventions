---
id: "G0019"
area: Rule files
summary: "The design doc of the rule files states the size of the rules that load in every session, and nothing keeps that figure true when a convention that loads always changes."
priority: C4
foundBy: Quartermaster
createdAt: 2026-12-22T07:51:12Z
---

# Size of the always-loaded rules is kept by hand

## Impact

The figure went stale with every change to a convention that loads always, and was corrected each time by a script that the Quartermaster keeps outside the repository. A figure that is wrong misleads whoever weighs what loading the conventions costs a session. It grew from roughly 5,200 tokens to roughly 7,300 while the open points of the conventions were closed.

## Details

[Rule files](../design/0005-rule-files.md#where-each-convention-loads) gives the size of the rule files that have no `paths`, in characters and as a rough number of tokens. A change to any of those conventions changes the figure, and `scripts/build-seed.sh --check` does not look at it. What is wanted is a figure that cannot go stale, or none.

## Proposed fix

Either the generator's check compares the figure with the seed and fails when it is off by more than the rounding, or the doc drops the figure and says how to count it. The first changes a required check, which is the Commander's to approve.
