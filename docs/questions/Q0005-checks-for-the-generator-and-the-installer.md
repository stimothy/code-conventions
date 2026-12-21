---
id: "Q0005"
area: Checks
question: Does a new workflow job run the generator's check and the installer's test on every pull request, is it required, and does `shellcheck` run too?
rank: R1
priority: P3
raisedBy: Scout
createdAt: 2026-12-21T22:03:57Z
---

# Checks for the generator and the installer

## Context

The study S0001, [Install the conventions as rule files](../study/S0001-install-conventions-as-rule-files.md#checks-and-tests), gives the generator a check that the seed is current and gives the installer an end-to-end test.
Both need only Git and a POSIX shell, and both can be run locally.
The last change of the series would run them in CI, and it waits for this answer. The other changes do not.
The answer also decides what stops a stale seed before a merge. As [D0032](../decisions/2026-12-21.md#d0032-generate-the-rule-files-into-a-committed-seed) records, without a CI job only a written step stands there, and a stale seed that merges is released as a version that never installs.

## Details

The project's checks today are `Markdown lint` and `release-label`, both required.
Which checks the project has and which are required is the Commander's alone to decide.
`shellcheck` is preinstalled on GitHub's Ubuntu runners, but running it is a new tool among the project's checks.

## Options

- **A. No job.** The check and the test are run locally and in review. The installer's own refusal of a stale seed is then the only guard.
- **B. A job that is not required, and a `shellcheck` job, as in the War Table.** A failure is reported on the pull request, and GitHub does not block the merge on it. By the project's procedure, a failure around code that the change touched still stops the merge, required or not.
- **C. A required job.** A stale seed or a broken installer cannot merge, at the price of one more check to wait for on every pull request.
- **D. The seed check inside the required `Markdown lint` job.** The job already runs `npm run lint:md`, and the seed check can run beside it without a new job. A stale seed then cannot merge. It changes a required check, and it leaves the installer's test and `shellcheck` to option A or B.

The Quartermaster suggests option B together with option D: the arrangement the Commander already uses in the War Table for the installer's test and `shellcheck`, and the seed check where it blocks a stale seed from merging.
