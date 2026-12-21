---
id: "0001"
title: Architecture
description: "What the project is, the parts it is made of and how a convention gets from the Commander's words into a release. Start here."
createdAt: 2026-12-21T05:09:05Z
updatedAt: 2026-12-21T06:01:35Z
---

# Architecture

This repository holds the code conventions that the Commander, its maintainer, uses across projects. Defining them here once saves defining them again in each project. There is no program to build or run: the product is a set of Markdown files.

## Parts

- **The conventions** are the product. They live in `conventions/`, in one flat level of folders: `general/` for what holds everywhere, and one folder for each language, framework, tool or other subject. Each file covers one topic. [The guide to the conventions](../../conventions/README.md) defines where a convention goes and how it is written, and holds the index of topics.
- **The records** in `docs/` are about this repository, not about the projects that use the conventions. They hold how it works, what was decided, and what is open. The [docs index](../README.md) lists them.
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
    clear -->|"Yes"| write["Forgemaster checks for overlaps, writes the convention and updates the index"]
    write --> review["Proofmaster reviews the change"]
    review --> pr["Quartermaster opens the pull request with a release label"]
    pr --> merge["Quartermaster merges it once the merge gate is met"]
    merge --> release["Release workflow publishes the next version"]
```

The rules the agents follow on the way, including which release label a change to a convention gets, are in [CLAUDE.md](../../CLAUDE.md#adding-a-convention).

## Use in other projects

How other projects will take in the conventions is not decided yet. Until then, the conventions are plain Markdown that is read in this repository.
