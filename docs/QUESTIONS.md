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
| [Q0001](questions/Q0001-source-of-truth-for-the-rule-files.md) | Installer | How are the rule files that a project installs produced from `conventions/`? | R3 | P2 | Scout | 2026-12-21T22:03:57Z |
| [Q0002](questions/Q0002-scope-of-each-convention.md) | Installer | Which conventions load in every session and which load by path, and with which globs? | R3 | P2 | Scout | 2026-12-21T22:03:57Z |
| [Q0003](questions/Q0003-names-of-the-installer-and-its-folders.md) | Installer | What are the installer's command and the folders it installs into called? | R4 | P2 | Scout | 2026-12-21T22:03:57Z |
| [Q0004](questions/Q0004-leaving-a-subject-out.md) | Installer | How does a project choose which subjects of the conventions it installs? | R3 | P3 | Scout | 2026-12-21T22:03:57Z |
| [Q0005](questions/Q0005-checks-for-the-generator-and-the-installer.md) | Checks | Does a new workflow job run the generator's check and the installer's test on every pull request, is it required, and does `shellcheck` run too? | R1 | P3 | Scout | 2026-12-21T22:03:57Z |
| [Q0006](questions/Q0006-release-label-of-a-scope-change.md) | Releases | Which release label and pull request type does a change get that alters only where a convention loads? | R3 | P3 | Scout | 2026-12-21T22:03:57Z |
