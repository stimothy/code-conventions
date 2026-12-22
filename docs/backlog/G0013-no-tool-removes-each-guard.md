---
id: "G0013"
area: Installer
summary: Removing each guard of a script to see a test fail is done by hand, and nothing checks that it was done.
priority: C4
foundBy: Forgemaster
createdAt: 2026-12-22T02:33:57Z
---

# No tool removes each guard

## Impact

A guard of the generator or the installer can lose its test case, or be added without one, and no check notices. Reviews found such guards three times in this series, and each time the fix was to remove every guard by hand and add the missing cases.

## Details

[CLAUDE.md](../../CLAUDE.md) now holds the rule that every guard and refusal of a script has a test case of its own, and that each guard a change adds or touches is removed once to see its case fail. That is a written rule, which is the weakest way to keep a mistake from coming back. The Forgemaster of the installer removed 143 guards and decisions one at a time, each in a throwaway copy, with a test that takes two and a half minutes a run.

## Proposed fix

A script that applies a list of removals one at a time to a throwaway copy and reports each one that no case catches would make the rule mechanical. Whether it then runs as a check in CI is the Commander's to decide, with question Q0005.
