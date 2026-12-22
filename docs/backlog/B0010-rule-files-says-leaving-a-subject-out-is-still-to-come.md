---
id: "B0010"
area: Rule files
summary: "The design doc of the rule files says that a later change to the installer is to offer leaving the database subject out, but the installer's `--without` option already does."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T08:32:23Z
---

# Rule files says leaving a subject out is still to come

## Impact

A reader of the design doc of the rule files is told that an option the installer already has does not exist yet.

## Details

The sentence is in the section of [Rule files](../design/0005-rule-files.md) on where each convention loads, where it speaks of a project without a database. It was written before the installer gained `--without` and was not updated with it. [Installer](../design/0006-installer.md), the README and the guide all describe the option. The final review of the install series found it.

## Proposed fix

Say there that a project without a database leaves that subject out with `--without databases`, as Installer describes, by D0034.
