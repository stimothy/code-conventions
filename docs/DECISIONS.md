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
| [D0003](decisions/2026-12-21.md#d0003-contributor-covenant-as-the-code-of-conduct) | Repository | The code of conduct is the Contributor Covenant 2.1, and reports go to the maintainer through the email address on his GitHub profile. | Quartermaster | 2026-12-21T05:12:48Z |
| [D0004](decisions/2026-12-21.md#d0004-serenas-files-stay-out-of-the-repository) | Repository | The `.serena/` directory is ignored by Git, like the editor settings. | Quartermaster | 2026-12-21T05:12:48Z |
| [D0005](decisions/2026-12-21.md#d0005-lint-the-repositorys-markdown) | Checks | The repository's Markdown files are checked with a Markdown linter. | Commander | 2026-12-21T05:20:25Z |
| [D0006](decisions/2026-12-21.md#d0006-markdownlint-cli2-with-the-default-rules) | Checks | The linter is `markdownlint-cli2` at an exact version, installed with npm and run on every pull request. Its default rules apply except where the project's documentation rules conflict with them, and the War Table's own files are left out. | Quartermaster | 2026-12-21T05:20:25Z |
| [D0007](decisions/2026-12-21.md#d0007-require-the-lint-check-on-an-up-to-date-branch) | Checks | The default branch changes only by a squash-merged pull request whose conversations are resolved and whose `Markdown lint` check passed on an up-to-date branch. The ruleset also asks for a code owner's review, dismisses approvals after a new push, and blocks force pushes and deletion, for everyone. | Commander | 2026-12-21T05:23:38Z |
| [D0008](decisions/2026-12-21.md#d0008-dependabot-alerts-and-update-pull-requests) | Security | Dependabot alerts the maintainer to vulnerable dependencies and opens pull requests that update the project's npm packages and GitHub Actions. | Commander | 2026-12-21T05:24:21Z |
| [D0009](decisions/2026-12-21.md#d0009-follow-the-coderabbit-process) | Process | CodeRabbit reviews each pull request before it merges. Every one of its threads is validated and answered, for at most three rounds, and a pull request merges without its review when it is rate-limited. | Commander | 2026-12-21T05:31:48Z |
| [D0010](decisions/2026-12-21.md#d0010-git-pull-request-and-common-conventions) | Process | Branches, titles and commit messages follow Conventional Commits, branches are updated by rebasing, and an agent merges only through the merge gate. Dependabot's and other people's pull requests merge only on the Commander's word. | Commander | 2026-12-21T05:32:56Z |
| [D0011](decisions/2026-12-21.md#d0011-release-on-every-merge-from-the-pull-requests-label) | Releases | Every pull request needs exactly one release label, which the required `release-label` check enforces, and its merge publishes a GitHub release `vX.Y.Z`. Pull requests from Dependabot and other bots need no label and create no release. | Commander | 2026-12-21T05:52:26Z |
| [D0012](decisions/2026-12-21.md#d0012-hold-the-shared-code-conventions-in-one-folder-per-subject) | Conventions | The repository holds the code conventions the Commander shares across projects, as plain Markdown with one topic per file. General ones go in `conventions/general/`, and every other one in a folder named after its language, framework, tool or other subject. | Commander | 2026-12-21T06:00:14Z |
| [D0013](decisions/2026-12-21.md#d0013-focus-on-dry-and-solid) | Conventions | Code focuses on the DRY and SOLID principles. DRY removes duplication that would always change together, and leaves code that only happens to look similar. | Commander | 2026-12-21T06:15:30Z |
| [D0014](decisions/2026-12-21.md#d0014-docblocks-on-everything-public) | Conventions | Everything public or exported has a docblock comment in the documentation format that is the convention of its language. The docblock says what the signature cannot: the purpose, the errors and the side effects. | Commander | 2026-12-21T06:20:05Z |
