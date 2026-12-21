---
id: "Q0002"
area: Installer
question: Which conventions load in every session and which load by path, and with which globs?
rank: R3
priority: P2
raisedBy: Scout
createdAt: 2026-12-21T22:03:57Z
---

# Scope of each convention

## Context

A Claude Code rule file without `paths` front matter loads in every session. One with `paths` loads once Claude reads, writes or edits a matching file.
The Commander set the principle and left the decision to the Quartermaster:

> General rules should be generally scoped where specific conventions should have specific path scoped, Don't confuse conventions/general as general scope make the decision on which rules should have general scope vs path scoped.

The scope list that the first change of the series adds holds the answer.
The study S0001, [Install the conventions as rule files](../study/S0001-install-conventions-as-rule-files.md#scope), suggests one table, and the Quartermaster suggests another, so this question weighs both.
It also covers the study's separate question on the database convention.

## Details

The decision is, for each convention, whether it loads always or by path, the globs when it is by path, and whether `general/testing.md` is divided so that its rules about test files can be scoped.
A scope is cheap to change later: one line of the scope list, a regenerated seed and a release.
A glob that misses a file fails silently, because the rule is then simply absent.

## Options

- **A. The study's table.** All nine `general` conventions and `databases/queries.md` load always, and the three `web-apps` conventions load by path. The rules that load always cannot miss a language and are there before the first file is opened. The web-app rules still load by path, so they can miss a file and are not there at the start. It costs about 10,000 tokens in every session of every agent, and it scopes by folder in all but name, which the Commander warned against.
- **B. Three tiers.** A convention that shapes a decision made before any file is opened loads always: architecture, design principles, directories, naming, and the working rules of testing. A convention about how code is written inside a file loads for source files, through one shared list of source-file extensions: data objects, docblocks, file layout, types and database queries. A convention about one kind of file loads for that kind: the test-file rules of testing for test files, and the `web-apps` conventions for component, style and test files. It follows the Commander's principle and keeps code rules out of sessions that touch no code, such as a coordinating session. Its risks are a language missing from the shared list and a rule that arrives only after the first matching file is read.
- **C. Option B without dividing testing.** `general/testing.md` stays whole and loads always. It avoids a divided file at the cost of about 1,300 tokens in sessions that touch no test.

The Quartermaster suggests option B, with `databases/queries.md` scoped to the shared source-file list and left out of a project that has no database.
How `general/testing.md` is divided, by the generator or as two topics in `conventions/`, is part of what the attack on this suggestion weighs.
