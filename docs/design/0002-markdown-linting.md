---
id: "0002"
title: Markdown linting
description: "How the repository's Markdown is linted, what is left out and why, and how local and CI runs give the same result."
createdAt: 2026-12-21T05:21:37Z
updatedAt: 2026-12-21T05:21:37Z
---

# Markdown linting

The repository's Markdown is checked with [markdownlint-cli2](https://github.com/DavidAnson/markdownlint-cli2), so that every file follows the same formatting rules. The same check runs on a contributor's computer and in continuous integration (CI).

## What is linted

Every Markdown file in the repository is linted, including those in dot directories such as `.github/`. A new file is covered without any setup. Two groups of files are left out:

- Files that Git ignores, such as `node_modules/` and the working copies in `.claude/worktrees/`, are not part of the repository.
- The War Table's own files, which are `.claude/agents/`, `.claude/war-table/` and `.claude/rules/documentation.md`, belong to its installer. An update replaces them, so a fix made here would be lost.

The War Table's files are excluded by path, not by leaving out all of `.claude/`. The project's own files there, such as a rule file it adds to `.claude/rules/`, are therefore linted.

## Rules

The linter's default rules apply. A rule is changed only where the [documentation rules](../../.claude/rules/documentation.md) or the fixed form of a file calls for it. [.markdownlint-cli2.jsonc](../../.markdownlint-cli2.jsonc) holds these changes, each with its reason in a comment, together with the list of what is linted.

## One version and one configuration

`package.json` names an exact version of the linter, and `package-lock.json` fixes the version of everything it needs. Local and CI runs both install from the lock file with `npm ci` and run the `lint:md` script. The script passes no arguments, because the configuration file holds every setting. A file that passes locally therefore passes in CI as well.

The [lint workflow](../../.github/workflows/lint.yml) runs on every pull request and on every push to `master`, in a job named `Markdown lint`. It has no path filter: if the job were a required check and a filter skipped it, the pull request could not be merged.

[Contributing](../../CONTRIBUTING.md#proposing-a-change) explains how to run the linter.
