# Design docs

Design docs describe what the system in this project is and how it works.
Both humans and AI agents read them. For the other docs, see the [docs index](../README.md).

Naming, front matter, splitting and writing conventions are defined in [.claude/rules/documentation.md](../../.claude/rules/documentation.md).

## Index

| ID | Title | Description | Created At | Updated At |
| --- | --- | --- | --- | --- |
| [0001](0001-architecture.md) | Architecture | What the project is, the parts it is made of and how a convention gets from the Commander's words into a release. Start here. | 2026-12-21T05:09:05Z | 2026-12-22T06:51:28Z |
| [0002](0002-markdown-linting.md) | Markdown linting | How the repository's Markdown is linted, what is left out and why, how local and CI runs give the same result, and how the linter is kept up to date. | 2026-12-21T05:21:37Z | 2026-12-22T06:51:28Z |
| [0003](0003-pull-request-checks.md) | Pull request checks | What a pull request passes through before it merges: the Markdown lint and release label checks, the checks of the scripts that are not required, CodeRabbit's review and the merge gate, and the script that waits for each of them. | 2026-12-21T05:38:28Z | 2026-12-22T07:07:06Z |
| [0004](0004-releases.md) | Releases | How a merge becomes a release: how the version follows from the pull request's label, and what to do when a merge gets no release. | 2026-12-21T05:57:32Z | 2026-12-21T06:08:36Z |
| [0005](0005-rule-files.md) | Rule files | How the conventions become Claude Code rule files in a committed seed/: the scope list and where each convention loads, the generator and its check, and what keeps the seed current. | 2026-12-21T22:41:14Z | 2026-12-22T10:37:19Z |
| [0006](0006-installer.md) | Installer | How the code-conventions command installs the rule files into a project and updates them there: what it writes, the install record, how a re-run decides for each file, the subjects a project leaves out, its refusals and safety limits, how it is tested, and where it departs from the War Table's installer. | 2026-12-22T00:04:41Z | 2026-12-22T13:17:50Z |
