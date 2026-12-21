---
id: "Q0004"
area: Installer
question: How does a project choose which subjects of the conventions it installs?
rank: R3
priority: P3
raisedBy: Scout
createdAt: 2026-12-21T22:03:57Z
---

# Leaving a subject out

## Context

Not every project has a web app or a database, and a rule that loads for source files would load in such a project for nothing.
The study S0001, [Install the conventions as rule files](../study/S0001-install-conventions-as-rule-files.md#installer-behavior), lets a project leave a subject out.
The third change of the series builds it.

## Details

The decision is what the installer records, and so whether a subject that a later version adds reaches a project without the project asking for it.

## Options

- **A. A recorded list of subjects left out.** A new subject arrives by default on the next run, which suits conventions that are meant to be shared. A project turns one off with `--without` and on again with `--with`.
- **B. A recorded list of subjects chosen.** A project never receives a subject it did not ask for, but a new subject arrives nowhere until each project adds it.

In both options `general` cannot be left out.
The Quartermaster suggests option A, as the study does.
