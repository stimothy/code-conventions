---
id: "0003"
title: Pull request checks
description: "What a pull request passes through before it merges: the Markdown lint and release label checks, CodeRabbit's review and the merge gate, and the script that waits for each of them."
createdAt: 2026-12-21T05:38:28Z
updatedAt: 2026-12-21T05:57:32Z
---

# Pull request checks

Every change reaches `master` through a squash-merged pull request. Before it merges, it passes two required checks, a review by [CodeRabbit](https://coderabbit.ai) where one is available, and the merge gate. This document explains how these fit together. The rules the agents follow are in [CLAUDE.md](../../CLAUDE.md#git-and-pull-requests).

## Required checks

A ruleset on `master` makes GitHub refuse the merge until both required checks have passed on a branch that contains the latest `master`:

- `Markdown lint` checks the formatting of the Markdown files. [Markdown linting](0002-markdown-linting.md) describes it.
- `release-label` checks that the pull request has exactly one release label, which decides the version of the release that its merge creates. [Releases](0004-releases.md) describes the labels and what happens after the merge.

The [release label workflow](../../.github/workflows/release-label.yml) runs when a pull request is opened, reopened or pushed to, and when a label is added or removed. It always succeeds for a pull request that Dependabot opened, whoever triggered the run. It is an ordinary check with read-only access that checks out no code, so it works in the same way for a pull request from a fork.

One commit can have several runs of this check, such as one from the opening and one from the label. GitHub counts the newest run of a workflow for a required check. Each run reads the labels from GitHub at the moment it runs, not from the event that started it, so the newest run always judges the current labels. The runs do not cancel each other, because a cancelled run that happened to be the newest would block the merge.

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

The script's header describes its results, exit codes, timeouts and limits.
