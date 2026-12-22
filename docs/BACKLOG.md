# Backlog

This file is the log of open defects and gaps, for humans and AI agents alike.
A defect (`B`) is something that does not work as intended. A gap (`G`) is something missing that is needed.
Each item's details live in its own file in [backlog/](backlog/).
Only open items are listed here. When an item is fixed, or will not be fixed, its row and file are removed.
The ID cell of each row links to that item's file.
This log can be read by anyone who can read the project, so an undisclosed security vulnerability never goes here: it is reported to the Commander privately.
How the backlog is written and indexed is defined in [.claude/rules/documentation.md](../.claude/rules/documentation.md).

## Priorities

An item's priority reflects how important it is and how much it affects the project or its users, and the priorities are explained in [the backlog priorities](../.claude/war-table/README.md#backlog-priorities).

## Defects

| ID | Area | Defect | Priority | Found By | Created At |
| --- | --- | --- | --- | --- | --- |
| [B0001](backlog/B0001-link-check-does-not-follow-fences-in-list-items.md) | Installer | The link check of the generator follows code fences only at the top level of a file, so inside a list item or a quote it can skip a real link or fail on an example link. | C4 | Proofmaster | 2026-12-22T00:38:21Z |
| [B0002](backlog/B0002-misleading-message-for-a-repository-git-refuses.md) | Installer | When Git refuses a project for dubious ownership, the installer says that the project is not in a Git work tree. | C4 | Raider | 2026-12-22T02:33:57Z |
| [B0003](backlog/B0003-report-suggests-a-terminal-for-a-file-never-asked-about.md) | Installer | For a kept file that is a symbolic link or not a regular file, the installer's report says to run again in a terminal to be asked, but it never asks about such a file. | C4 | Assayer | 2026-12-22T02:33:57Z |
| [B0004](backlog/B0004-installer-writes-through-the-existing-file.md) | Installer | The installer updates a file by writing through it, so a copy that fails half way leaves a partial file, and a hard link to the file made outside the project changes with it. | C4 | CodeRabbit | 2026-12-22T03:19:15Z |

## Gaps

| ID | Area | Gap | Priority | Found By | Created At |
| --- | --- | --- | --- | --- | --- |
| [G0001](backlog/G0001-layers-and-boundaries-in-architecture.md) | Conventions | Architecture leaves open where layers sit, how far the boundary rules reach, and what the frontend and the backend may share. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0002](backlog/G0002-mocks-coverage-and-test-files-in-testing.md) | Conventions | Testing leaves open what a unit test mocks, whether the 80% coverage mark is enforced, and where test files live. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0003](backlog/G0003-checking-outside-data-and-the-limits-of-types.md) | Conventions | Data objects does not say whether outside data is checked when it becomes a typed object, and Types leaves two cases open. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0004](backlog/G0004-kinds-of-members-and-import-order-in-file-layout.md) | Conventions | File layout has no place for several kinds of members, and does not say what imports are sorted by. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0005](backlog/G0005-web-app-conventions-limited-to-component-frameworks.md) | Conventions | The web-app conventions open by limiting themselves to React, Angular and similar frameworks, which the Commander's words do not. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0006](backlog/G0006-open-cases-in-database-queries.md) | Conventions | Queries leaves open whether an ORM is preferred over another structured layer with bound values, how a raw query handles parts that cannot be bound, and whether it covers databases that are not SQL. | C4 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0007](backlog/G0007-no-rule-for-a-convention-against-a-framework.md) | Conventions | No rule settles a convention against what a framework or tool imposes. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0008](backlog/G0008-topics-with-no-convention.md) | Conventions | Four topics that a shared set of code conventions normally covers have no convention: error handling, secrets and configuration, formatting and linting, and naming style with file names. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0009](backlog/G0009-frontend-test-example-uses-a-backend-domain-object.md) | Conventions | The example in the web-app testing convention renders a frontend component with the `Invoice` domain object of the backend examples, under the name Architecture uses for a shared DTO. | C4 | Assayer | 2026-12-21T22:18:32Z |
| [G0010](backlog/G0010-subjects-that-depend-on-each-other.md) | Conventions | Nothing tells a project which subjects of the conventions depend on each other, so a project can leave out a subject whose rules apply to it. | C4 | Proofmaster | 2026-12-21T22:18:32Z |
| [G0011](backlog/G0011-generator-untested-on-linux.md) | Installer | The generator, the installer and their tests have run only on macOS, under its `sh` and under `dash`, with the macOS `awk` and `find`. They are not tested on Linux or with other builds of those tools. | C3 | Assayer | 2026-12-21T23:46:43Z |
| [G0012](backlog/G0012-leftover-temporary-record-not-reported.md) | Installer | A temporary record left behind by an interrupted run is skipped in silence and never reported. | C4 | Assayer | 2026-12-22T02:33:57Z |
| [G0013](backlog/G0013-no-tool-removes-each-guard.md) | Installer | Removing each guard of a script to see a test fail is done by hand, and nothing checks that it was done. | C4 | Forgemaster | 2026-12-22T02:33:57Z |
| [G0014](backlog/G0014-no-way-to-drop-a-without-line-for-a-removed-subject.md) | Installer | Once a subject that a project leaves out is removed upstream, only editing the install record removes its `without` line. | C4 | Forgemaster | 2026-12-22T03:51:18Z |
