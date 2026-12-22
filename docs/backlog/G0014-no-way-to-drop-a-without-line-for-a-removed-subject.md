---
id: "G0014"
area: Installer
summary: Once a subject that a project leaves out is removed upstream, only editing the install record removes its `without` line.
priority: C4
foundBy: Forgemaster
createdAt: 2026-12-22T03:51:18Z
---

# No way to drop a without line for a removed subject

## Impact

A project keeps a `without` line for a subject that no longer exists, and every run reports it. Nothing is installed or deleted wrongly. The line only clutters the report, and the one way to remove it is to edit the record, which the record's own header says not to do.

## Details

D0034 keeps a `without` line that names a subject the clone does not have, so that a subject removed or renamed upstream, or a clone on an older version, does not undo a project's choice. It also refuses `--with` for a subject the clone does not have. Together the two leave no command that removes the line once the subject is gone for good.

## Proposed fix

Let `--with` take a subject that the record leaves out even when the clone does not have it, and remove the line with a note that the clone has no such subject. That changes one refusal of D0034, so it is a decision, and a small one to undo.
