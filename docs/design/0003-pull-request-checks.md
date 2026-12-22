---
id: "0003"
title: Pull request checks
description: "What a pull request passes through before it merges: the Markdown lint and release label checks, the checks of the scripts that are not required, CodeRabbit's review and the merge gate, and the script that waits for each of them."
createdAt: 2026-12-21T05:38:28Z
updatedAt: 2026-12-22T07:07:06Z
---

# Pull request checks

Every change reaches `master` through a squash-merged pull request. Before it merges, it passes two required checks, a review by [CodeRabbit](https://coderabbit.ai) where one is available, and the merge gate. Two more checks test the scripts and report without blocking the merge. This document explains how these fit together. The rules the agents follow are in [CLAUDE.md](../../CLAUDE.md#git-and-pull-requests).

## Required checks

A ruleset on `master` makes GitHub refuse the merge until both required checks have passed on a branch that contains the latest `master`:

- `Markdown lint` checks the formatting of the Markdown files, and runs `scripts/build-seed.sh --check`, so that a pull request whose seed is not current cannot merge ([D0041](../decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer)). [Markdown linting](0002-markdown-linting.md) describes the job, and [Rule files](0005-rule-files.md#keeping-the-seed-current) describes the seed check.
- `release-label` checks that the pull request has exactly one release label, which decides the version of the release that its merge creates. [Releases](0004-releases.md) describes the labels and what happens after the merge.

The [release label workflow](../../.github/workflows/release-label.yml) runs when a pull request is opened, reopened, pushed to or marked ready for review, and when a label is added or removed. While the pull request is a draft, the workflow skips its job. It always succeeds for a pull request that a bot opened, such as Dependabot. It checks out no code and needs no access to the repository, so it works in the same way for a pull request from a fork.

Each run judges the labels as they were when it was triggered, and on a pull request that is ready, a newer run cancels an older one. After a label changes, wait for the new run. Re-running an old one judges the old labels again.

Drafts are skipped because of that cancelling. Opening a ready pull request with its label starts two runs at the same moment, one for the opening and one for the label. Sometimes the newer run is the one that is cancelled, and GitHub then keeps the pull request blocked although the other run passed. The project opens its pull requests as drafts, so the label is already in place when marking the pull request ready starts a single run. Runs on a draft never cancel each other or wait for each other, because a cancelled one would show as a failed check on the draft. A pull request that was never a draft can still get stuck in this way, and so can one whose labels change quickly after it is ready. [CLAUDE.md](../../CLAUDE.md#git-and-pull-requests) has the remedy.

## Checks that are not required

The [scripts workflow](../../.github/workflows/scripts.yml) runs two more jobs on every pull request ([D0041](../decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer)). Neither is a required check: GitHub reports a failure on the pull request and does not block the merge on it.

- `generator and installer` runs the generator's check `scripts/build-seed.sh --check`, the generator's test `scripts/test-build-seed.sh` and the installer's test `scripts/test-installer.sh`. [Rule files](0005-rule-files.md#the-test) and [Installer](0006-installer.md#how-the-installer-is-tested) describe the tests.
- `shellcheck` runs [ShellCheck](https://www.shellcheck.net), which comes installed on GitHub's Ubuntu runners, over `bin/code-conventions` and the scripts in `scripts/`.

`generator and installer` runs on GitHub's Ubuntu runner, under its `sh`, which is `dash`, and with its `awk`. So the tests run the generator and the installer on Linux with one shell and one `awk`, not with every one a person may use. Like the lint workflow, the workflow has no path filter. Unlike it, a newer run on the same pull request cancels an older one, which is harmless because neither check is required.

A failure is not ignored because it does not block. By the project's procedure, a failure around code that the change touched still stops the merge, and [CLAUDE.md](../../CLAUDE.md#git-and-pull-requests) says how the Quartermaster handles a failure of a check that is not required.

## CodeRabbit

CodeRabbit is an AI reviewer that comments on pull requests. Three of its habits shape the process:

- It does not review drafts. It posts a notice that it skipped the draft, and edits that same comment once the pull request is ready for review. The project opens its pull requests as drafts, so the wait for CodeRabbit begins when a pull request is marked ready.
- It is on the free tier, which limits how many reviews it gives. Over the limit, it posts a notice instead of a review. Its review is not a required check, so the pull request can then merge without it.
- It keeps its own request for changes until it is asked to approve, even when all its threads are resolved.

The diagram shows the path of a pull request from the moment it is marked ready. The Quartermaster is the agent that runs the process.

```mermaid
flowchart TD
    ready["Quartermaster marks the pull request ready"] --> first{"What does CodeRabbit post?"}
    first -->|"Rate-limit notice, or nothing in time"| gate["Quartermaster confirms the merge gate"]
    first -->|"Review without findings"| gate
    first -->|"Review with findings"| reply["Quartermaster has valid findings fixed and replies to every thread"]
    reply --> answer{"How does CodeRabbit answer?"}
    answer -->|"Pushes back, up to 3 rounds"| reply
    answer -->|"Still pushes back after round 3"| bypass["Quartermaster replies that the thread is bypassed, resolves it and tells the Commander"]
    answer -->|"Resolves its threads"| approve["Quartermaster asks CodeRabbit to approve if it still requests changes"]
    bypass --> approve
    approve --> gate
    gate --> merge["Quartermaster squash merges"]
```

## Merge gate

The merge gate is the list of conditions under which an agent may merge, defined in [CLAUDE.md](../../CLAUDE.md#git-and-pull-requests). GitHub enforces part of it through the ruleset: the required checks, the up-to-date branch and the resolved threads. The rest, such as an open change request from CodeRabbit, is for the agent to respect.

## The wait script

[scripts/wait-for-pr.sh](../../scripts/wait-for-pr.sh) waits for one condition on a pull request, so that an agent can work on something else meanwhile. It only reads from GitHub. Each mode answers one question:

| Mode | Question |
| --- | --- |
| `coderabbit` | Is CodeRabbit reviewing the pull request, or is it rate-limited? |
| `checks` | Have all the checks finished, and did they pass? CodeRabbit shows a check of its own while it reviews. |
| `answered` | Has CodeRabbit answered every thread it opened, by resolving it, replying or reacting? |
| `approved` | Has CodeRabbit approved? |
| `ready` | Does what GitHub knows of the merge gate hold? |

A mistaken `rate-limited` would let a pull request merge without its review. The script therefore looks for the marker CodeRabbit puts in its notices, not for the words alone, and never gives that answer once CodeRabbit has submitted a review. The markers and headings are CodeRabbit's own and may change. The script would then answer `reviewing` for a notice it no longer recognized.

GitHub counts a skipped check as passed, and so does the script, because CodeRabbit's check is skipped when it is rate-limited. The exception is `release-label`. Just after a pull request is marked ready, GitHub may still show the check that was skipped on the draft, because the new run is not registered yet. On a pull request that is not a draft, `checks` and `ready` therefore treat a skipped `release-label` as pending. On a draft it counts as passed, so that `checks` can finish there.

The script's header describes its results, exit codes, timeouts and limits.
