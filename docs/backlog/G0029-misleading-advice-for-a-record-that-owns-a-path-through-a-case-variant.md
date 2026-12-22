---
id: "G0029"
area: Installer
summary: "A hand-edited record that owns a path whose folder or name differs only by case from another entry gets advice to rename the installer's own folder or file."
priority: C4
foundBy: Raider
createdAt: 2026-12-22T15:53:04Z
---

# Misleading advice for a record that owns a path through a case variant

## Impact

The run is refused and nothing is written, but following the advice moves the refusal elsewhere instead of ending it. Only a record edited by hand reaches this.

## Details

With a record that owns `<rules>/GENERAL/own.md` beside the installed `<rules>/general/`, or both `<rules>/old/a.md` and `<rules>/old/A.md`, where `<rules>` is `.claude/rules/code-conventions`, on a file system that ignores case, the installer's check of exact names finds the real folder or file under the recorded name and says to rename or move it. The fault is in the record. The reader of the record refuses an owned path that is listed twice in exactly the same letters, and one that differs only by case from a path this version ships. It does not refuse two owned paths that differ from each other only by case, in a folder on the way or in the last name, nor an owned path that is not shipped and goes through a case variant of a shipped folder. After the record is read, the installer checks that the folders of owned paths no longer shipped are real folders, which does not catch this either.

## Proposed fix

Widen the record reader's check to each folder on the way and the last name of every owned path, compared with the other owned paths and with the shipped ones, so that such a record is refused as a record, with its own message and cases.
