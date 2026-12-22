---
id: "G0022"
area: Installer
summary: "The installer finds a file or folder that it cannot write only when it writes, so the run stops part way through."
priority: C4
foundBy: Raider
createdAt: 2026-12-22T08:32:23Z
---

# Unwritable file is found only after writing starts

## Impact

A project with one read-only installed file ends up with rules from two versions. Every later run stops at the same file until someone makes it writable. Nothing is lost, and the message names the remedy.

## Details

The function `put_file` in `bin/code-conventions` refuses a destination that is not writable only after the run has begun to apply its plan, and `check_plan` never checks whether a path can be written. [Installer](../design/0006-installer.md) describes this stop, so it is the decided behavior and no broken promise. The final review of the install series found it by running an update over a read-only file.

## Proposed fix

In `check_plan`, before anything is written, refuse an existing target that is not writable, or whose nearest existing folder is not, with a test case of its own.
