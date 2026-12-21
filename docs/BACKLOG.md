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
| [B0001](backlog/B0001-nested-code-fence-not-seen-by-the-link-check.md) | Installer | The link check of the generator may not see a code fence that is indented more than three spaces inside a list item, and would then check the links inside the code. It is not tested. | C4 | Proofmaster | 2026-12-21T23:46:43Z |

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
| [G0011](backlog/G0011-generator-untested-on-linux.md) | Installer | The generator and its test have run only on macOS, under its `sh` and under `dash`, with the macOS `awk` and `find`. They are not tested on Linux or with other builds of `awk`. | C3 | Assayer | 2026-12-21T23:46:43Z |
