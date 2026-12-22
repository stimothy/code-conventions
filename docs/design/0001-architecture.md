---
id: "0001"
title: Architecture
description: "What the project is, the parts it is made of and how a convention gets from the Commander's words into a release. Start here."
createdAt: 2026-12-21T05:09:05Z
updatedAt: 2026-12-22T06:51:28Z
---

# Architecture

This repository holds the code conventions that the Commander, its maintainer, uses across projects. Defining them here once saves defining them again in each project. The product is a set of Markdown files, which a shell script also turns into rule files for Claude Code, and an installer puts those into other projects.

## Parts

- **The conventions** are the product. They live in `conventions/`, in one flat level of folders: `general/` for what holds everywhere, and one folder for each language, framework, tool or other subject. Each file covers one topic. [The guide to the conventions](../../conventions/README.md) defines where a convention goes and how it is written, and holds the index of topics.
- **The rule files** in `seed/rules/code-conventions/` are the conventions in the form a project installs, as Claude Code rule files. `scripts/build-seed.sh` generates them from the conventions and a scope list, and they are committed. [Rule files](0005-rule-files.md) describes them.
- **The installer**, `bin/code-conventions`, copies the rule files and a guide for the project from `seed/` into a project's `.claude/`, records what it installed, and updates them when it runs again. `scripts/test-installer.sh` tests it. [Installer](0006-installer.md) describes it.
- **The records** in `docs/` hold how this repository works, what was decided, including the Commander's words behind each convention, and what is open. The [docs index](../README.md) lists them.
- **The instructions** in [CLAUDE.md](../../CLAUDE.md) tell AI agents how to work here. [CONTRIBUTING.md](../../CONTRIBUTING.md) does the same for people from outside.
- **The checks** guard every pull request. The required ones lint the Markdown, check that the seed is current and check the release label. Two more, which are not required, test the generator and the installer and run ShellCheck over the scripts. [Markdown linting](0002-markdown-linting.md) covers the formatting, and [Pull request checks](0003-pull-request-checks.md) covers every check and the whole path to the merge.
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

Other projects take in the conventions as Claude Code rule files ([D0031](../decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files)). A person clones this repository and runs `bin/code-conventions` at the top of a project, which copies `seed/rules/code-conventions/` into the project's `.claude/rules/code-conventions/` and the guide `seed/code-conventions/README.md` into `.claude/code-conventions/`, and records what it installed in `.claude/code-conventions/installed.txt`. Running it again after updating the clone updates the project. A project can leave a subject out with `--without`, such as `databases` when it has no database, and the record keeps the choice ([D0034](../decisions/2026-12-21.md#d0034-a-project-leaves-subjects-out)). The [README](../../README.md#using-the-conventions-in-a-project) shows the commands, and [Installer](0006-installer.md) describes how it decides each file and what it refuses. This repository does not install the conventions on itself ([D0036](../decisions/2026-12-21.md#d0036-installer-details)).

The diagram shows how a convention reaches a project.

```mermaid
flowchart LR
    convention["Author writes conventions/subject/topic.md"] --> generator["Generator writes seed/rules/code-conventions/subject/topic.md"]
    generator --> release["Release workflow publishes a version"]
    release --> installer["Person runs bin/code-conventions from a clone"]
    installer --> project["Installer writes .claude/rules/code-conventions/subject/topic.md in the project"]
```
