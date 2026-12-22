# Progress

This file shows where work stands right now, for humans and AI agents alike.
It holds only current, unfinished work.
Work that lands leaves this file in the same pull request that lands it.
It is not a changelog or a history.

## In progress

This section lists work being done now.

- The series that installs the conventions into a project as Claude Code rule files has merged, from [D0031](decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files) to the checks in CI of [D0041](decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer). The whole series is reviewed once more, and each confirmed finding is logged in the backlog.
- Four logged items of the installer are fixed in one change that waits for its pull request: an update that replaces a file whole ([B0004](backlog/B0004-installer-writes-through-the-existing-file.md)), Git's own reason when Git refuses a project ([B0002](backlog/B0002-misleading-message-for-a-repository-git-refuses.md)), the advice to use a terminal only where the installer would ask ([B0003](backlog/B0003-report-suggests-a-terminal-for-a-file-never-asked-about.md)) and the removal of a leftover temporary file ([G0012](backlog/G0012-leftover-temporary-record-not-reported.md)). Its reviews found that on a file system that ignores letter case a run deleted a project's own file whose name differs from a temporary name only by case, which the released installer also does with a file named like its temporary record. The change stops such a run before anything is written or deleted, and its third review found no serious finding left.
- The open points that the review of the conventions found, logged as [G0001](backlog/G0001-layers-and-boundaries-in-architecture.md) to [G0008](backlog/G0008-topics-with-no-convention.md), are being closed in the small changes of the study [S0002](study/S0002-close-the-open-points-of-the-conventions.md), after the decisions [D0042](decisions/2026-12-22.md#d0042-open-points-of-the-conventions-follow-the-chain-of-command) to [D0047](decisions/2026-12-22.md#d0047-reach-of-the-decided-answers). Eight changes have merged. The three changes that waited only for D0047 are built and in review: a framework's structure, the check of outside data, and web-app Testing for every test that renders the DOM. The order of imports under a formatter and templates rendered on the server follow them.

## Waiting on the Commander

This section lists work that needs a decision or input from the Commander.

- The three drafts that the Commander edits, error handling, secrets and configuration, and the kinds of members in File layout, are in the study [S0002](study/S0002-close-the-open-points-of-the-conventions.md#drafts-for-the-commander-to-edit). The rules they still need are in [Q0011](questions/Q0011-rules-the-three-drafts-need.md), each with the Quartermaster's suggestion, and changes 8, 10 and 11 of the study wait for the answer.

## Up next

This section lists work that is ready to start, in the order it should be picked up.

- The key decisions on the conventions that are still open are the Quartermaster's to settle, each with a suggestion that a fresh Proofmaster attacks: [Q0006](questions/Q0006-boundaries-in-architecture.md), [Q0007](questions/Q0007-mocks-coverage-and-test-files.md), [Q0008](questions/Q0008-types-in-javascript-and-any.md) and [Q0009](questions/Q0009-structured-ways-and-databases-covered.md).

## Blocked

This section lists work that cannot start or continue because of something other than the Commander, together with what blocks it.

Nothing right now.
