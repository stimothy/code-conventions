---
id: "B0007"
area: Installer
summary: If a file appears at the path of the temporary record between the installer's removal of an old one and its creation of the new one, the creation fails and the installer then deletes that file, which the run did not make.
priority: C4
foundBy: Assayer
createdAt: 2026-12-22T07:29:32Z
---

# Temporary record that appears during a run is deleted

## Impact

Only a project that changes while the installer runs is affected: a file that something else created at `installed.txt.tmp` in that instant is deleted. No test covers it, because it needs a race.

## Details

In `write_record`, the installer removes an old temporary record, then creates the new one exclusively. If another program creates a file at that path in between, the creation fails, as it should, and the `rm -f` that follows the failure deletes the other program's file. The expected behavior is that the installer removes the temporary record only when this run created it.

## Proposed fix

Run that `rm -f` only when the run has marked the temporary record as its own. The installer already has such a mark for the files it replaces, the variable `PUT_TMP`: set it in `write_record` right after the exclusive creation, clear it after the move, and use it for that `rm -f`. The second flag `TMP_MADE`, which does the same job, can then go.
