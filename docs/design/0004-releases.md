---
id: "0004"
title: Releases
description: "How every merge becomes a release: how the version follows from the pull request's label, how merges in quick succession are kept in order, and what to do when a release fails."
createdAt: 2026-12-21T05:57:32Z
updatedAt: 2026-12-21T06:05:31Z
---

# Releases

Every pull request that merges into `master` becomes a release of its own, without anyone creating it by hand. The repository has nothing to build, so a release is a Git tag and a GitHub release with notes that GitHub generates. The exception is a pull request that Dependabot opened, which creates no release. Its changes are part of the next one.

## Versions

A version has the form `vX.Y.Z` and follows [semantic versioning](https://semver.org/). The label on the pull request says which part goes up, counted from the highest version that exists:

| Label | Meaning | After `v1.2.3` |
| --- | --- | --- |
| `release:major` | A breaking change | `v2.0.0` |
| `release:minor` | A new feature | `v1.3.0` |
| `release:patch` | Everything else | `v1.2.4` |

The first release counts from `v0.0.0`, so a first `release:minor` gives `v0.1.0`. Tags in any other form, such as `v2.0.0-rc.1`, are ignored. Before the merge, the required `release-label` check makes sure that there is exactly one label, as [Pull request checks](0003-pull-request-checks.md#required-checks) describes.

## From merge to release

The [release workflow](../../.github/workflows/release.yml) runs on every push to `master` and starts [scripts/release.sh](../../scripts/release.sh). The diagram shows what the script does with a commit.

```mermaid
flowchart TD
    push["GitHub starts the workflow for the merged commit"] --> find["Script finds the merged pull request and reads its labels"]
    find --> who{"Who opened it?"}
    who -->|"Dependabot"| none["Script ends without a release"]
    who -->|"Anyone else"| label{"Exactly one release label?"}
    label -->|"No, or no pull request found"| fail["Script fails and releases nothing"]
    label -->|"Yes"| tag["Script creates the next version's tag on the commit"]
    tag --> release["Script creates the GitHub release for the tag"]
```

The tag comes first because GitHub refuses to create a tag that exists. Creating it therefore claims the version, and two runs can never take the same one. If a run breaks off between the two steps, the tag remains, and running it again adds only the release. Running it again after a success changes nothing, because the commit already has its tag and its release.

Only the release job may write to the repository. Its token is GitHub's own for that run, and no secret is stored.

## Merges in quick succession

The workflow runs one at a time. By default, GitHub keeps only the newest waiting run and cancels the others, so the workflow asks for a queue, which holds up to 100 waiting runs. GitHub does not promise to start them in order.

The script does not depend on that order. It releases every merge that follows the highest version, oldest first, up to and including its own commit. A merge whose own run is late, failed or was cancelled is thus released by the run of the next merge, and no version ever contains less than a lower one. The very first release has no earlier version to start from, so it covers only its own commit.

## When a release fails

A failed run leaves the commit it names without a complete release, and it also holds back every later merge, so that no release is lost or out of order. The error in the run says what is wrong. Correct it, and then re-run the failed run from the Actions page or with `gh run rerun <run-id>`. If later merges have failed for the same reason, re-running the newest failed run releases them all.

Until the first release exists, nothing is held back. If the first run fails, merge nothing else until re-running it has succeeded. If it needs a repair by pull request, give that pull request the release label of the first one: its release then takes the first version and contains both, and the first run can stay failed.

- When the merged pull request has no release label or more than one, correct its labels. The script reads them again on every run, and a label can still be changed after the merge.
- When a lookup or a request to GitHub failed, running it again is enough.
- When no merged pull request belongs to a commit, or GitHub keeps refusing the tag, running it again does not help. The ruleset on `master` prevents the first case. The second could occur when a release is late and a later merge has changed a workflow file, because GitHub restricts what a workflow's token may do with those files. Creating tags by hand is not allowed, so ask the Commander, who may allow an exception for this one case. The way out is then to create exactly the tag that the error names, on the commit that it names, with the maintainer's own credentials, and to re-run the newest failed run. That run creates the release. If it stops at another commit for the same reason, that commit needs its own permission and tag.
