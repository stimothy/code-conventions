# CLAUDE.md

This file is the entry point for AI agents. Read it fully before changing anything.

This project is worked on with the Claude War Table, a team of Claude agents led by the Commander. The Commander starts work by launching the Quartermaster with `claude --agent quartermaster`.

- Read [docs/README.md](docs/README.md), the docs index, to find your way around the project's documentation.
- Read [.claude/war-table/README.md](.claude/war-table/README.md) for how the War Table works.
- Read [.claude/rules/documentation.md](.claude/rules/documentation.md) before editing `CLAUDE.md`, `AGENTS.md`, `README.md` or anything under `docs/`.
- Do not invent build or test commands.

The project adds its own commands and rules below this line.

- Install the linter with `npm ci --ignore-scripts`. It needs Node.js 22 or later.
- Run `npm run lint:md` after changing any Markdown file, and fix what it reports. `npm run lint:md:fix` applies the automatic fixes. Never change quoted words to satisfy the linter: before running the automatic fixes, put an HTML comment holding `markdownlint-disable` before a quote it reports and one holding `markdownlint-restore` after it. Do not end with `markdownlint-enable`, which also turns on the rules the project turned off.
- Read [docs/design/0002-markdown-linting.md](docs/design/0002-markdown-linting.md) before changing `.markdownlint-cli2.jsonc` or the lint workflow.

## Adding a convention

`conventions/` is this repository's product: the code conventions the Commander's projects share.

- Follow [conventions/README.md](conventions/README.md) for where a convention goes and how it is written.
- Keep the Commander's meaning. Never invent, widen or fill in a rule the Commander did not state.
- When the Commander gives no reason for a rule, write the plain one, and tell the Commander that the reason is yours and theirs to change.
- If it is unclear what a rule means, whether it is general or specific, or which subject it belongs to, ask the Commander through the Quartermaster. Do not guess.
- Before writing, search `conventions/` for a convention that overlaps or conflicts with the new one. Extend one that overlaps instead of repeating it, and ask about a conflict.
- Update the [index](conventions/README.md#index) in the same change.
- Choose the release label by what the change does to a project that follows the conventions:
  - `release:major`: a change or removal of a convention that makes a compliant project non-compliant.
  - `release:minor`: a new convention.
  - `release:patch`: a clarification or a change of wording.
- Give the pull request the type `feat:` for a new, changed or removed convention, and `docs:` for a clarification or a change of wording.
- The Quartermaster records each convention the Commander adds, changes or removes as a decision, as `.claude/rules/documentation.md` says. Conventions that belong to one topic and were stated together may share an entry. Its Details link to the convention instead of repeating it. A clarification the Commander did not decide needs no entry.

## Rules for working in this repository

- Pin GitHub Actions to full commit SHAs with a `# vX.Y.Z` comment. Use least-privilege permissions.
- Add no placeholder tooling (`package.json` and the like) until it is needed.
- Report security issues through private vulnerability reporting ([SECURITY.md](SECURITY.md)), never in public issues, pull requests or discussions.
- The repo is public: never commit secrets, credentials or tokens.
- Put temp files outside the repo.

## Git and pull requests

Git remotes and pull requests belong to the Quartermaster: it pushes, opens and merges pull requests, and runs the [CodeRabbit process](#coderabbit-process). No other agent pushes, or opens, changes or merges a pull request. A Forgemaster commits only to the branch of its change.

- Work on a branch and open a pull request. Name the branch `<type>/<short-kebab-summary>`, with the Conventional Commits type of the pull request title, such as `docs/record-initial-decisions`. Never push to `master` (a ruleset blocks it) and never force-push it.
- Open the pull request as a draft with the template in `.github/PULL_REQUEST_TEMPLATE.md`, and set its release label at once with `gh pr create --draft --label <label>`. The `release-label` check skips drafts and runs when the pull request is marked ready, so the label must be there by then. Mark it ready for review when its turn comes.
- Use Conventional Commits (`feat:`, `fix:`, `docs:`, `chore:`, `ci:`) for pull request titles and commit messages. Squash merge only.
- The required checks, and the project's only checks of its own, are `Markdown lint` and `release-label`.
- If a pull request stays blocked because its newest `release-label` run was cancelled, remove the label and add it again, as one command in the background: `gh pr edit <n> --remove-label <label> && sleep 2 && gh pr edit <n> --add-label <label>`. A cancelled run that is not the newest is harmless.
- Give every pull request exactly one release label: `release:major` (breaking), `release:minor` (feature) or `release:patch` (everything else). For a convention, choose it as [Adding a convention](#adding-a-convention) says. Set it with `gh pr edit <n> --add-label <label>`, also on pull requests from other people. Pull requests opened by a bot, such as Dependabot, need none: leave them unlabeled, and they create no release.
- Releases are automatic on merge. Never create tags or releases by hand. Re-run a `Release` run only while its merge has no release and no later version exists: read [docs/design/0004-releases.md](docs/design/0004-releases.md#when-a-merge-gets-no-release) first.
- Update a branch from `master` by rebasing: `git fetch origin && git rebase origin/master`, then `git push --force-with-lease`. Never merge `master` into a branch and never use plain `--force`.
- The ruleset requires 0 approvals, but `CODEOWNERS` (`* @stimothy`) stands for this rule: the Commander decides whether a pull request from anyone else is valid, and approves it before it merges.
- Dependabot pull requests upgrade dependencies, which is R1. Merge them only on the Commander's instruction.
- Run every wait in the background through `scripts/wait-for-pr.sh`, which polls with backoff: 5 seconds first, doubling each time, capped at 1 minute. Never wait with a foreground `sleep`. The script's header describes its modes and exit codes.

**Merge gate.** Merge your own pull request only when all of these hold:

- you are acting for the Commander;
- every required check passes;
- every review thread is resolved;
- CodeRabbit is not requesting changes;
- the branch is up to date with `master`;
- the CodeRabbit process below is done.

Confirm the gate with `scripts/wait-for-pr.sh <n> ready`, then merge with `gh pr merge <n> --squash`. Never use `--admin`. If `ready` prints `fail` for a check that is not required, handle the failure as "When a check fails" in `.claude/agents/quartermaster.md` says.

**After the merge.** Clean up as the last step:

1. In the main checkout, fast-forward the local `master`: with `git pull --ff-only` when it is on `master`, or with `git fetch origin master:master` when it is on another branch, where a pull would leave `master` behind. Never discard uncommitted changes there. If the fast-forward cannot run cleanly, stop and tell the Commander.
2. Remove the change's worktree with `git worktree remove <path>`.
3. Delete its local branch. `git branch -d` refuses it, because the merge was squashed. First confirm that the pull request is merged and that the branch has no commit that was not in it: `gh pr view <n> --json state,headRefOid` shows `MERGED`, and `git merge-base --is-ancestor <branch> <headRefOid>` succeeds. Then run `git branch -D <branch>`. GitHub deletes the remote branch on merge.

### CodeRabbit process

CodeRabbit is on the free tier and rate-limited. For each pull request:

1. After marking the pull request ready for review, run `scripts/wait-for-pr.sh <n> coderabbit` in the background. CodeRabbit skips drafts, so do not run it earlier. It waits up to about 30 minutes for CodeRabbit's first comment, not counting its notice that it skipped the draft. `reviewing` means a review is coming: wait until it has finished with `scripts/wait-for-pr.sh <n> checks`. `rate-limited`, or a timeout, means treat the pull request as rate-limited.
2. When rate-limited, CodeRabbit's status check is skipped and does not block the pull request. Merge once the rest of the merge gate is met (`scripts/wait-for-pr.sh <n> ready`).
3. A review with no findings is approved by CodeRabbit automatically. With findings, it usually requests changes.
4. Read every thread. Validate each comment critically and never accept it blindly. Fix the valid ones, commit and push. Reply to every thread with the fix and its commit SHA, or with why it was declined.
5. Never resolve a CodeRabbit thread yourself, except after its third round (step 6). CodeRabbit reads your replies, answers with an emoji or a reply, and resolves a thread itself when it deems it resolved. After replying, wait for that with `scripts/wait-for-pr.sh <n> answered`.
6. A pushback reply from CodeRabbit is a new review round on that thread: validate it again, fix it if valid, and reply. Go at most 3 rounds per thread. After the third, reply that the thread is being bypassed, resolve it so that the merge gate can pass, and tell the Commander.
7. CodeRabbit does not remove its change request on its own. If it is still requesting changes once all its threads are resolved, post a pull request comment with exactly `@coderabbitai approve`. A review with no findings is already approved and needs none. After posting it, wait with `scripts/wait-for-pr.sh <n> approved`, confirm the merge gate with `scripts/wait-for-pr.sh <n> ready`, then merge.
8. Never request another full review: no `@coderabbitai review` or `@coderabbitai full review`. CodeRabbit does not re-review on push.
