# Decisions

This file is the registry of the project's standing decisions, for humans and AI agents alike.
It lists only standing decisions. A decision that is replaced or removed leaves the registry, but its ledger entry stays and records what happened.
Each decision's full record lives in its daily ledger in [decisions/](decisions/README.md). The ID cell of each row links to that decision's section in its ledger.
Before changing something a standing decision covers, check here first. Changing a standing decision means recording a new decision that replaces it.
How decisions are recorded is defined in [.claude/rules/documentation.md](../.claude/rules/documentation.md).

## Standing decisions

| ID | Area | Decision | Decided By | Created At |
| --- | --- | --- | --- | --- |
| [D0001](decisions/2026-12-21.md#d0001-prepare-the-repository-for-the-public) | Repository | The repository carries the usual community files and the War Table files, the Commander is its only code owner, its default branch is protected by a ruleset, and vulnerabilities are reported privately through GitHub. | Commander | 2026-12-21T05:12:48Z |
| [D0002](decisions/2026-12-21.md#d0002-shape-of-the-default-branch-ruleset) | Repository | The ruleset requires a pull request with resolved conversations and blocks force pushes and deletion, for everyone. It requires no approval and no status check. | Quartermaster | 2026-12-21T05:12:48Z |
| [D0003](decisions/2026-12-21.md#d0003-contributor-covenant-as-the-code-of-conduct) | Repository | The code of conduct is the Contributor Covenant 2.1, and reports go to the maintainer through the email address on his GitHub profile. | Quartermaster | 2026-12-21T05:12:48Z |
| [D0004](decisions/2026-12-21.md#d0004-serenas-files-stay-out-of-the-repository) | Repository | The `.serena/` directory is ignored by Git, like the editor settings. | Quartermaster | 2026-12-21T05:12:48Z |
