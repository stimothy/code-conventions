---
id: "0004"
title: Releases
description: "How a merge becomes a release: how the version follows from the pull request's label, and what to do when a merge gets no release."
createdAt: 2026-12-21T05:57:32Z
updatedAt: 2026-12-21T06:08:36Z
---

# Releases

Every labeled pull request that merges into `master` becomes a release of its own, without anyone creating it by hand. The repository has nothing to build, so a release is a Git tag and a GitHub release with notes that GitHub generates.

## Versions

A version has the form `vX.Y.Z` and follows [semantic versioning](https://semver.org/). The label on the pull request says which part goes up, counted from the highest version that exists:

| Label | Meaning | After `v1.2.3` |
| --- | --- | --- |
| `release:major` | A breaking change | `v2.0.0` |
| `release:minor` | A new feature | `v1.3.0` |
| `release:patch` | Everything else | `v1.2.4` |

What each label means for a change to a convention is defined in [CLAUDE.md](../../CLAUDE.md#adding-a-convention).

The first release counts from `v0.0.0`, so a first `release:minor` gives `v0.1.0`. Tags in any other form, such as `v2.0.0-rc.1`, are ignored.

## From merge to release

The [release workflow](../../.github/workflows/release.yml) runs on every push to `master`, as the diagram shows.

```mermaid
flowchart TD
    push["GitHub starts the workflow for the merged commit"] --> find{"Workflow looks for the merged pull request"}
    find -->|"Not found after 5 tries"| warn["Workflow warns and creates no release"]
    find -->|"Found"| label{"Does it have a release label?"}
    label -->|"No, and a bot opened it"| none["Workflow ends without a release"]
    label -->|"No, and a person opened it"| warn
    label -->|"Yes"| release["Workflow creates the next version's tag and release on the commit"]
```

A pull request that a bot opened, such as Dependabot, needs no release label. Without one it creates no release, and its changes become part of the next one. For everyone else, the required `release-label` check makes sure before the merge that there is exactly one label, as [Pull request checks](0003-pull-request-checks.md#required-checks) describes.

The workflow runs one at a time, so that two merges cannot take the same version. When several merges land within seconds, GitHub may cancel a waiting run, and that merge's changes are then part of the next release.

## When a merge gets no release

A run that fails, or that ends with a warning, does not hold back later merges. What to do depends on whether a later version exists by then:

- While no later version exists, correct the cause, such as a missing label, and re-run the run. It reads the labels again.
- Once a later version exists, do not re-run it. The changes of the merge are already part of that later release, and the merge gets no release of its own. A re-run would give the older commit a higher version than its place in the history.

Never re-run a run that created its release, because that would release the same commit again under a new version. A run can fail after creating its release, so check the [releases](https://github.com/stimothy/code-conventions/releases) first.

GitHub may refuse the release of a commit once a later merge has changed a workflow file. A re-run does not help then, and the changes become part of the next release.
