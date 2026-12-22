---
id: "G0012"
area: Installer
summary: A temporary record left behind by an interrupted run is skipped in silence and never reported.
priority: C4
foundBy: Assayer
createdAt: 2026-12-22T02:33:57Z
---

# Leftover temporary record not reported

## Impact

A project can carry a stray `.claude/code-conventions/installed.txt.tmp` after a run that was interrupted while it saved the record. Nobody is told, and the file may be committed with the rest.

## Details

The installer writes the record to a temporary file beside it and then moves it into place. Its scan for files that it never wrote leaves that temporary file out, so that a run does not report its own working file. When a run is interrupted between the two steps, the file stays, and later runs that do not change the record never mention it. A run that does change the record removes it and writes a new one. The Claude War Table's installer has a logged defect about the same leftover file, whose details were not read for this change.

## Proposed fix

Report a temporary record found at the start of a run as left over from an interrupted run, and remove it or say how. Decide it together with the War Table's defect, so that the two installers stay alike.
