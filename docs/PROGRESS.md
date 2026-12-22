# Progress

This file shows where work stands right now, for humans and AI agents alike.
It holds only current, unfinished work.
Work that lands leaves this file in the same pull request that lands it.
It is not a changelog or a history.

## In progress

This section lists work being done now.

- The series that installs the conventions into a project as Claude Code rule files is being built, as the study [S0001](study/S0001-install-conventions-as-rule-files.md) sets out. Its decisions so far are recorded from [D0031](decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files) to [D0041](decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer). The testing convention is divided into two topics, the rule files are generated into `seed/rules/`, the installer `bin/code-conventions` puts them into a project, and a project can leave a subject out with `--without`. Only the last change is left, the checks in CI that D0041 decided, and it is being built. The series ends with it: the study is deleted then, and the whole series is reviewed and tried once more.
- Four logged items of the installer are being fixed in one change: an update that replaces a file whole ([B0004](backlog/B0004-installer-writes-through-the-existing-file.md)), Git's own reason when Git refuses a project ([B0002](backlog/B0002-misleading-message-for-a-repository-git-refuses.md)), the advice to use a terminal only where the installer would ask ([B0003](backlog/B0003-report-suggests-a-terminal-for-a-file-never-asked-about.md)) and the removal of a leftover temporary file ([G0012](backlog/G0012-leftover-temporary-record-not-reported.md)). Its review confirmed ten findings, the worst that on a file system that ignores letter case a run deleted a project's own file whose name differs from a temporary name only by case. The released installer does the same with a file named like its temporary record. The fixes are being built and reviewed again before the change is pushed.
- The open points that the review of the conventions found, logged as [G0001](backlog/G0001-layers-and-boundaries-in-architecture.md) to [G0009](backlog/G0009-frontend-test-example-uses-a-backend-domain-object.md), are being closed in the 17 small changes of the study [S0002](study/S0002-close-the-open-points-of-the-conventions.md), after the decisions [D0042](decisions/2026-12-22.md#d0042-open-points-of-the-conventions-follow-the-chain-of-command) to [D0046](decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster). The changes that need no further answer are built first.

## Waiting on the Commander

This section lists work that needs a decision or input from the Commander.

- The three drafts that the Commander edits, error handling, secrets and configuration, and the kinds of members in File layout, are in the study [S0002](study/S0002-close-the-open-points-of-the-conventions.md#drafts-for-the-commander-to-edit). The rules they still need are in [Q0011](questions/Q0011-rules-the-three-drafts-need.md), each with the Quartermaster's suggestion, and changes 8, 10 and 11 of the study wait for the answer.

## Up next

This section lists work that is ready to start, in the order it should be picked up.

- The key decisions on the conventions are the Quartermaster's to settle, each with a suggestion that a fresh Proofmaster attacks: first [Q0010](questions/Q0010-reach-of-the-decided-answers.md), which three changes wait for, then [Q0006](questions/Q0006-boundaries-in-architecture.md), [Q0007](questions/Q0007-mocks-coverage-and-test-files.md), [Q0008](questions/Q0008-types-in-javascript-and-any.md) and [Q0009](questions/Q0009-structured-ways-and-databases-covered.md).

## Blocked

This section lists work that cannot start or continue because of something other than the Commander, together with what blocks it.

Nothing right now.
