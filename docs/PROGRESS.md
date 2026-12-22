# Progress

This file shows where work stands right now, for humans and AI agents alike.
It holds only current, unfinished work.
Work that lands leaves this file in the same pull request that lands it.
It is not a changelog or a history.

## In progress

This section lists work being done now.

- The series that installs the conventions into a project as Claude Code rule files is being built, as the study [S0001](study/S0001-install-conventions-as-rule-files.md) sets out. Its decisions so far are recorded from [D0031](decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files) to [D0041](decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer). The testing convention is divided into two topics, the rule files are generated into `seed/rules/`, the installer `bin/code-conventions` puts them into a project, and a project can leave a subject out with `--without`. Only the last change is left, the checks in CI that D0041 decided, and it is being built. The series ends with it: the study is deleted then, and the whole series is reviewed and tried once more.
- Four logged items of the installer are being fixed in one change: an update that replaces a file whole ([B0004](backlog/B0004-installer-writes-through-the-existing-file.md)), Git's own reason when Git refuses a project ([B0002](backlog/B0002-misleading-message-for-a-repository-git-refuses.md)), the advice to use a terminal only where the installer would ask ([B0003](backlog/B0003-report-suggests-a-terminal-for-a-file-never-asked-about.md)) and the removal of a leftover temporary file ([G0012](backlog/G0012-leftover-temporary-record-not-reported.md)). Its review confirmed ten findings, the worst that on a file system that ignores letter case a run deleted a project's own file whose name differs from a temporary name only by case. The released installer does the same with a file named like its temporary record. The fixes are being built and reviewed again before the change is pushed.

## Waiting on the Commander

This section lists work that needs a decision or input from the Commander.

- The review of the conventions confirmed open points that only the Commander can settle, because they decide what a convention says. They are logged as [G0001](backlog/G0001-layers-and-boundaries-in-architecture.md), [G0002](backlog/G0002-mocks-coverage-and-test-files-in-testing.md), [G0003](backlog/G0003-checking-outside-data-and-the-limits-of-types.md), [G0004](backlog/G0004-kinds-of-members-and-import-order-in-file-layout.md), [G0005](backlog/G0005-web-app-conventions-limited-to-component-frameworks.md), [G0006](backlog/G0006-open-cases-in-database-queries.md), [G0007](backlog/G0007-no-rule-for-a-convention-against-a-framework.md) and [G0008](backlog/G0008-topics-with-no-convention.md), each with its options. The Quartermaster sorted the 25 points into 4 that the Commander's recorded words already answer, 7 with one plainly sound answer and 14 that are a choice of direction or taste, and asked whether it may settle the first 11 itself and bring the other 14. That question is not answered yet.

## Up next

This section lists work that is ready to start, in the order it should be picked up.

Nothing right now.

## Blocked

This section lists work that cannot start or continue because of something other than the Commander, together with what blocks it.

Nothing right now.
