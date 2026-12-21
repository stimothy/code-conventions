---
id: "Q0003"
area: Installer
question: What are the installer's command and the folders it installs into called?
rank: R4
priority: P2
raisedBy: Scout
createdAt: 2026-12-21T22:03:57Z
---

# Names of the installer and its folders

## Context

The study S0001, [Install the conventions as rule files](../study/S0001-install-conventions-as-rule-files.md#target-layout), places the installed rules in a folder of their own, so that they cannot collide with a project's own rules or with the War Table's.
The change that generates the rule files and the change that adds the installer create the names.

## Details

Three names are needed: the command in `bin/`, the folder under `.claude/rules/` that holds the rule files, and the folder under `.claude/` that holds the install record and the guide.
Renaming any of them later means that every project that installed the conventions has to be migrated, so the names are the Commander's to settle first.
The question waits in the Commander's queue until the change that generates the rule files is otherwise ready to be built. Unanswered by then, the Quartermaster settles it with the suggestion below, attacked by a fresh Proofmaster.

## Options

- **A. After this repository.** `bin/code-conventions`, `.claude/rules/code-conventions/` and `.claude/code-conventions/`. The names say where the files came from and are unlikely to collide with anything a project has.
- **B. Shorter.** `bin/conventions`, `.claude/rules/conventions/` and `.claude/conventions/`. They are easier to type, but more likely to meet a folder a project already has.

The Quartermaster suggests option A.
