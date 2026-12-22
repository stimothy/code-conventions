---
id: "G0028"
area: Rule files
summary: "The generator's link check takes about two seconds for a line of 80,000 characters, and minutes for one of several megabytes."
priority: C4
foundBy: Raider
createdAt: 2026-12-22T14:45:21Z
---

# Link check is slow on a very long line

## Impact

A pull request with such a line would make the required check run for minutes or time out. The longest line in the conventions today is far shorter, so nothing is slow now.

## Details

The function `strip_spans` in the `awk` program of `scripts/build-seed.sh` removes code spans from a line before the links are read, and its time grows faster than the line. A run on a line of 5 megabytes was stopped after three minutes. It was there before the change during whose review it was measured.

## Proposed fix

Refuse a line longer than a set length, or rewrite `strip_spans` to pass over the line once, with a test case.
