# Design docs

Design docs describe what the system in this project is and how it works.
Both humans and AI agents read them. For the other docs, see the [docs index](../README.md).

Naming, front matter, splitting and writing conventions are defined in [.claude/rules/documentation.md](../../.claude/rules/documentation.md).

## Index

| ID | Title | Description | Created At | Updated At |
| --- | --- | --- | --- | --- |
| [0001](0001-architecture.md) | Architecture | What the project is, the parts it is made of and how they fit together. Start here. | 2026-12-21T05:09:05Z | 2026-12-21T05:09:05Z |
| [0002](0002-markdown-linting.md) | Markdown linting | How the repository's Markdown is linted, what is left out and why, how local and CI runs give the same result, and how the linter is kept up to date. | 2026-12-21T05:21:37Z | 2026-12-21T05:25:24Z |
| [0003](0003-pull-request-checks.md) | Pull request checks | What a pull request passes through before it merges: the Markdown lint and release label checks, CodeRabbit's review and the merge gate, and the script that waits for each of them. | 2026-12-21T05:38:28Z | 2026-12-21T05:57:32Z |
| [0004](0004-releases.md) | Releases | How every merge becomes a release: how the version follows from the pull request's label, how merges in quick succession are kept in order, and what to do when a release fails. | 2026-12-21T05:57:32Z | 2026-12-21T06:05:31Z |
