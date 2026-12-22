# Questions

This file is the log of open questions that must be answered for current or upcoming work, for humans and AI agents alike.
Each question's specification and details live in its own file in [questions/](questions/).
Only open questions are listed here. When a question is answered or withdrawn, its row and file are removed.
The ID cell of each row links to that question's file.
How questions are written and indexed is defined in [.claude/rules/documentation.md](../.claude/rules/documentation.md).

## Ranks

A question's rank says who settles it, and the ranks are explained in [the chain of command](../.claude/war-table/README.md#the-chain-of-command).

## Priorities

A question's priority says how urgently it needs an answer, and the priorities are explained in [the question priorities](../.claude/war-table/README.md#question-priorities).

## Open questions

| ID | Area | Question | Rank | Priority | Raised By | Created At |
| --- | --- | --- | --- | --- | --- | --- |
| [Q0006](questions/Q0006-boundaries-in-architecture.md) | Conventions | Between which parts do the boundary rules hold, and what may each layer and the frontend import: do they hold between subtopics, how does a topic expose its way in, where do adapters for outside services sit, are DTOs and ORM entities importable by every layer, and may the frontend and the backend share enums and constants? | R3 | P4 | Scout | 2026-12-22T06:44:26Z |
| [Q0007](questions/Q0007-mocks-coverage-and-test-files.md) | Conventions | What does a unit test mock, is the 80% coverage mark a failing check and by which measure, and where do test files and shared test helpers live, how are they named, and do tests count toward the prompt to split a directory? | R3 | P4 | Scout | 2026-12-22T06:44:26Z |
| [Q0008](questions/Q0008-types-in-javascript-and-any.md) | Conventions | Does a plain JavaScript project write its types in JSDoc, and does using `any`, or a cast to it, to silence a type error count as weakening a check? | R3 | P4 | Scout | 2026-12-22T06:44:26Z |
| [Q0009](questions/Q0009-structured-ways-and-databases-covered.md) | Conventions | Is an ORM preferred over another structured layer with bound values where a project has both, and does Queries cover databases that are not SQL? | R3 | P4 | Scout | 2026-12-22T06:44:26Z |
| [Q0010](questions/Q0010-reach-of-the-decided-answers.md) | Conventions | How far do the Commander's answers reach: does a formatter's order of imports win over File layout, what counts as a structure that a framework imposes, does the rule that the frontend calls the backend only through its API hold for templates rendered on the server, does the web-app Testing convention hold beyond component frameworks, and must rows from the project's own database be checked like other outside data? | R3 | P3 | Scout | 2026-12-22T06:44:26Z |
| [Q0011](questions/Q0011-rules-the-three-drafts-need.md) | Conventions | Which rules fill the places that the Commander's answers leave open in the three drafts: error handling, secrets and configuration, and the kinds of members in File layout? | R1 | P3 | Scout | 2026-12-22T06:44:26Z |
