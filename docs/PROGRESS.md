# Progress

This file shows where work stands right now, for humans and AI agents alike.
It holds only current, unfinished work.
Work that lands leaves this file in the same pull request that lands it.
It is not a changelog or a history.

## In progress

This section lists work being done now.

- The series that installs the conventions into a project as Claude Code rule files is being built, as the study [S0001](study/S0001-install-conventions-as-rule-files.md) sets out. Its decisions so far are recorded from [D0031](decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files) to [D0036](decisions/2026-12-21.md#d0036-installer-details). The change that divides the testing convention into two topics comes first, and the change that generates the rule files follows it.

## Waiting on the Commander

This section lists work that needs a decision or input from the Commander.

- The review of the conventions confirmed open points that only the Commander can settle, because they decide what a convention says. They are logged as [G0001](backlog/G0001-layers-and-boundaries-in-architecture.md), [G0002](backlog/G0002-mocks-coverage-and-test-files-in-testing.md), [G0003](backlog/G0003-checking-outside-data-and-the-limits-of-types.md), [G0004](backlog/G0004-kinds-of-members-and-import-order-in-file-layout.md), [G0005](backlog/G0005-web-app-conventions-limited-to-component-frameworks.md), [G0006](backlog/G0006-open-cases-in-database-queries.md), [G0007](backlog/G0007-no-rule-for-a-convention-against-a-framework.md) and [G0008](backlog/G0008-topics-with-no-convention.md), each with its options.
- The names of the installer and of the folders it installs into, in [Q0003](questions/Q0003-names-of-the-installer-and-its-folders.md), wait in the Commander's queue until the change that generates the rule files is otherwise ready to be built. Unanswered by then, the Quartermaster settles them with the suggestion in the question.
- Whether CI checks the seed and tests the installer, in [Q0005](questions/Q0005-checks-for-the-generator-and-the-installer.md), is the Commander's alone to decide. Only the last change of the series waits for it, but until it is answered nothing mechanical stops a stale seed from merging.

## Up next

This section lists work that is ready to start, in the order it should be picked up.

Nothing right now.

## Blocked

This section lists work that cannot start or continue because of something other than the Commander, together with what blocks it.

Nothing right now.
