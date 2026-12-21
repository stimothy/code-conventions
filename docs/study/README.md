# Design studies

Design studies are written before the work they study begins, and each one is merged to the default branch before that work starts.
Work that spans more than one pull request needs a study, and work that fits in one pull request needs none.
Both humans and AI agents read them. For the other docs, see the [docs index](../README.md).

Naming, front matter and writing conventions are defined in [.claude/rules/documentation.md](../../.claude/rules/documentation.md).
A study sets out a request, what exists today, the approach, the split into small changes and the decisions the work needs. It leaves when its series lands, in the last pull request of that series.

## Index

| ID | Title | Description | Created At | Updated At |
| --- | --- | --- | --- | --- |
| [S0001](S0001-install-conventions-as-rule-files.md) | Install the conventions as rule files | How one command will put the conventions into a project's .claude/rules/ as Claude Code rule files, some loaded always and some by path, generated from conventions/ into a committed seed/ folder and kept up to date by re-running it. | 2026-12-21T21:58:59Z | 2026-12-21T22:29:33Z |
