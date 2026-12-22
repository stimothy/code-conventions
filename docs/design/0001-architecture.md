---
id: "0001"
title: Architecture
description: "What the project is, the parts it is made of and how a convention gets from the Commander's words into a release. Start here."
createdAt: 2026-12-21T05:09:05Z
updatedAt: 2026-12-21T23:13:19Z
---

# Architecture

This repository holds the code conventions that the Commander, its maintainer, uses across projects. Defining them here once saves defining them again in each project. The product is a set of Markdown files, which a shell script also turns into rule files for Claude Code.

## Parts

- **The conventions** are the product. They live in `conventions/`, in one flat level of folders: `general/` for what holds everywhere, and one folder for each language, framework, tool or other subject. Each file covers one topic. [The guide to the conventions](../../conventions/README.md) defines where a convention goes and how it is written, and holds the index of topics.
- **The rule files** in `seed/rules/code-conventions/` are the conventions in the form a project installs, as Claude Code rule files. `scripts/build-seed.sh` generates them from the conventions and a scope list, and they are committed. [Rule files](0005-rule-files.md) describes them.
- **The records** in `docs/` hold how this repository works, what was decided, including the Commander's words behind each convention, and what is open. The [docs index](../README.md) lists them.
- **The instructions** in [CLAUDE.md](../../CLAUDE.md) tell AI agents how to work here. [CONTRIBUTING.md](../../CONTRIBUTING.md) does the same for people from outside.
- **The checks** guard every pull request. [Markdown linting](0002-markdown-linting.md) covers the formatting, and [Pull request checks](0003-pull-request-checks.md) covers the whole path to the merge.
- **The releases** turn merged changes into numbered versions. [Releases](0004-releases.md) describes them.

The folders are flat so that nobody has to settle whether a subject is a framework or a tool before filing a convention. The index names the kind of each subject instead.

## From the Commander's words to a release

The Commander states conventions a few at a time. The agents put them into the common form without adding rules of their own. The diagram shows the path of one convention.

```mermaid
flowchart TD
    state["Commander states a convention"] --> clear{"Quartermaster: are its meaning and its place clear?"}
    clear -->|"No"| ask["Quartermaster asks the Commander"]
    ask --> clear
    clear -->|"Yes"| write["Forgemaster checks for overlaps, writes the convention, its scope line and the rule file, and updates the index"]
    write --> review["Proofmaster reviews the change"]
    review --> pr["Quartermaster opens the pull request with a release label"]
    pr --> merge["Quartermaster merges it once the merge gate is met"]
    merge --> release["Release workflow publishes the next version"]
```

The rules the agents follow on the way, including which release label a change to a convention gets, are in [CLAUDE.md](../../CLAUDE.md#adding-a-convention).

## Use in other projects

Other projects are to take in the conventions as Claude Code rule files, which an installer copies from `seed/` into a project's `.claude/` ([D0031](../decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files)). The rule files are generated and committed, but the installer does not exist yet. Until it does, a person can copy `seed/rules/code-conventions/` into a project's `.claude/rules/` by hand, as the [README](../../README.md#using-the-conventions-in-a-project) describes.
