---
id: "S0001"
title: Install the conventions as rule files
description: "How one command will put the conventions into a project's .claude/rules/ as Claude Code rule files, some loaded always and some by path, generated from conventions/ into a committed seed/ folder and kept up to date by re-running it."
createdAt: 2026-12-21T21:58:59Z
updatedAt: 2026-12-21T22:21:31Z
---

# Install the conventions as rule files

## Request

The Commander asked for an install script, modeled on the one in the Claude War Table, that puts this repository's conventions into a project's `.claude/` folder as rule files:

> I would like to get an install script built similar to ~/workspace/claude-war-table where I can install rule files into the .claude of a project. installing at the home directory is out of scope for the time being. We will likelly want to have a seed/ directory similarly like the war table where we can just copy the files over. General rules should be generally scoped where specific conventions should have specific path scoped, Don't confuse conventions/general as general scope make the decision on which rules should have general scope vs path scoped.

The goal is that one command puts the conventions held in `conventions/` into a target project's `.claude/` as rule files that Claude Code loads, so that agents working in that project follow them. A rule that applies to all work loads in every session. A rule that applies only to some files loads only when those files are in play, through the `paths` front matter of Claude Code rule files.

These points are already settled and are not reopened here:

- The installer writes into a project's `.claude/` only, never into the home directory.
- The installer is modeled on the War Table's, and a `seed/` folder whose files are copied over is the default.
- Whether a rule loads always or by path is decided rule by rule, by what the rule governs, and not by the folder it sits in. The Quartermaster makes that decision ([D0031](../decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files)).
- The conventions keep the Commander's meaning. Nothing here changes what a convention says, and a later edit to a convention must be cheap to carry into the installed form.
- A new dependency, and a new or changed required check, are the Commander's to decide. No placeholder tooling is added, GitHub Actions are pinned to full commit SHAs, and every labeled merge publishes a release.
- The rule files are generated from `conventions/` into a committed `seed/`, and a check that the installer also runs fails when the seed is not current ([D0032](../decisions/2026-12-21.md#d0032-generate-the-rule-files-into-a-committed-seed)).
- Each convention loads always, for source files or for one kind of file, `general/testing.md` is divided in two, and a short pointer rule loads always ([D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention)).
- A project leaves subjects out with `--without`, and a subject that a later version adds arrives by default and is announced ([D0034](../decisions/2026-12-21.md#d0034-a-project-leaves-subjects-out)).
- A change that alters only where a convention loads, or only repairs a stale seed, is a `fix:` with `release:patch`, and renaming or removing a subject is a `feat:` with `release:major` ([D0035](../decisions/2026-12-21.md#d0035-release-label-of-a-scope-change)).
- The installer is a trimmed copy of the War Table's, a project keeps its deviations in a rule file of its own, removal is by hand, and this repository does not install the conventions on itself ([D0036](../decisions/2026-12-21.md#d0036-installer-details)).

## Current state

### The conventions

`conventions/` holds 13 topics in three subjects: nine in `general/`, one in `databases/` and three in `web-apps/`. Each file has an H1, a sentence or two on what it covers, and one H2 per convention with its rule, its reason and examples. The [guide to the conventions](../../conventions/README.md) sets that form and holds the index. Together the files hold about 48,000 characters, of which `general/` holds about 36,000. The largest are `general/testing.md`, about 11,000 characters in 243 lines, and `general/architecture.md`, about 8,300 characters.

The conventions link to each other with relative links, often to an anchor, such as `design-principles.md#focus-on-solid` within `general/` and `../general/data-objects.md#use-typed-objects-not-associative-arrays` from `databases/`. Every link today goes either within a subject or from a subject to `general/`. No convention links to `conventions/README.md`, and none of the files has front matter.

### How the conventions reach other projects today

They do not. [Architecture](../design/0001-architecture.md#use-in-other-projects) and the [README](../../README.md) say that how other projects take in the conventions is not decided yet. D0012 recorded the Commander's answer "decide later" to that question. This work decides it, so it makes both passages untrue.

### The repository's tooling and checks

The repository has no program. Its tooling is the Markdown linter, installed with npm, and `scripts/wait-for-pr.sh`. Its only checks are the required `Markdown lint` and `release-label` jobs, described in [Pull request checks](../design/0003-pull-request-checks.md). `CLAUDE.md` says that these are "the project's only checks of its own". The linter covers every Markdown file that Git does not ignore, except the War Table's installed files, which `.markdownlint-cli2.jsonc` leaves out by path. Every labeled merge publishes a release `vX.Y.Z`, as [Releases](../design/0004-releases.md) describes, so the tip of `master` normally carries a tag. The repository has no `.gitattributes`.

### The War Table's installer, the model

The War Table's installer is `bin/war-table`, a POSIX `sh` script of about 1,200 lines that needs only Git and standard tools. A person clones the War Table once, puts the command on their PATH and runs `war-table [--dry-run] [<project>]` at the top of a project's Git work tree. Its design is in the War Table's `docs/design/0022-installer.md`, and this repository holds the result in `.claude/war-table/installed.txt`, `.claude/agents/` and `.claude/rules/documentation.md`. The choices that matter here are these:

- **Two kinds of files.** Owned files, such as the agents and `.claude/rules/documentation.md`, are copied from fixed folders of the clone and updated on every run. Seeds, from `seed/`, are written once when missing and are the project's own from then on. So in the War Table, `seed/` means "written once", while the files it keeps up to date come from `agents/` and `.claude/`.
- **The record.** `.claude/war-table/installed.txt` holds `version`, from `git describe --tags --always` in the clone with `-dirty` for local changes, `commit`, one `owned` line per file with the Git hash of what was installed, and one `seed` line per seed path handled. It is committed in the project, validated before use, and rewritten only when its content changes.
- **Re-runs.** An owned file that is unchanged since it was installed is overwritten. An edited file, or one the installer never wrote, is kept and reported, unless a person on a terminal says to overwrite it. A file that a newer version no longer ships is deleted only when it is unchanged and Git tracks it. An identical file is adopted into the record.
- **Safety.** It refuses the home directory, `/` and a folder that is not the top of a work tree, stops when one of its folders is a symbolic link, writes only a fixed list of paths, runs nothing from the project, prints a plan first and has `--dry-run`.
- **No uninstall.** Removal is by hand, from the `owned` lines of the record. The War Table logs this as a gap.
- **Project additions.** The project keeps its own additions to the installed rule in `.claude/rules/documentation-*.md`, which the installer never touches.
- **Checks.** `war-table --check` checks the shipped files, and `scripts/test-war-table.sh` installs into throwaway repositories and checks the results. A workflow job named `installer` runs both on every pull request, and a `shellcheck` job lints the scripts. Neither job is required. The Commander quoted that arrangement when stating this repository's process rules (D0010).

### Claude Code rule files

Claude Code's documentation on [memory and rules](https://code.claude.com/docs/en/memory#organize-rules-with-clauderules) and [the `.claude` directory](https://code.claude.com/docs/en/claude-directory) says the following, as read on the date of this study:

- Rules are Markdown files in `.claude/rules/`. "All `.md` files are discovered recursively", so rules can sit in subfolders.
- A rule without `paths` front matter is "loaded at launch with the same priority as `.claude/CLAUDE.md`".
- A rule with `paths` "loads when Claude uses the Read, Write, or Edit tool on a matching file", and also when Claude views a matching file with a single-file Bash read such as `cat` ([tools reference](https://code.claude.com/docs/en/tools-reference#edit-tool-behavior)). It does not load when Claude changes a file with a shell command such as `sed -i`. The documentation does not say whether a rule triggered by a Write reaches Claude before or after that write.
- `paths` takes a YAML list or a comma-separated string of globs, relative to the folder that holds the rule's `.claude` folder. `**/*.ts` matches anywhere below it, and brace expansion such as `**/*.{ts,tsx}` works within a budget of 1,000 expanded patterns per rule. There is no negation.
- `paths` is the only front matter field Claude Code reads. Any other field is ignored without an error, and the front matter is removed before the rule is loaded. Front matter that does not parse makes the rule load as if it had no `paths`.
- A path-scoped rule over a per-file limit, 40,000 characters with a 200K context window, reaches Claude only in part. Files that load at launch raise a warning in `/status` past that size per file, and also past a combined limit that the page does not quantify. The page advises keeping each instruction file under 200 lines.
- Markdown links in a rule are not followed. Only `@` imports in `CLAUDE.md` files are expanded.
- Symbolic links in `.claude/rules/` work, but a link that leads outside the working folder is treated as an external import: it needs approval, and even then only rules without `paths` load. That rules out linking the rules to a clone of this repository instead of copying them.
- Rules are guidance, not enforcement.

GitHub issues on Claude Code have reported path-scoped rules that did not load on a Write ([#23478](https://github.com/anthropics/claude-code/issues/23478)), that did not load in some front matter forms ([#17204](https://github.com/anthropics/claude-code/issues/17204)), or that did not load at all ([#16853](https://github.com/anthropics/claude-code/issues/16853), [#22170](https://github.com/anthropics/claude-code/issues/22170)). These reports are against older versions, and the current documentation describes the behavior above. The War Table's own `.claude/rules/documentation.md` uses a quoted YAML list of globs, which is the form this study assumes.

## Approach

### Overview

A plain-text scope list names, for every convention, the globs it is scoped to, or none for a rule that loads always. A POSIX shell script, `scripts/build-seed.sh`, reads `conventions/` and the scope list and writes `seed/`, which mirrors what lands in a project's `.claude/`. Each rule file holds its convention's text unchanged and adds only `paths` front matter, and only when the rule is scoped. The generated `seed/` is committed, and its check fails when it differs from what the generator would write. The installer, `bin/code-conventions`, copies `seed/` into a project's `.claude/` and records what it installed, following the War Table's installer in everything but the points named below.

The diagram shows the path of one convention from this repository into a project.

```mermaid
flowchart LR
    convention["conventions/subject/topic.md"] --> generator["Generator: adds the front matter"]
    scopes["Scope list: globs per topic"] --> generator
    generator --> seed["seed/rules/code-conventions/subject/topic.md, committed"]
    seed --> installer["Installer: copies and records"]
    installer --> target["Project: .claude/rules/code-conventions/subject/topic.md"]
```

### Source of truth

`conventions/` stays the only place a convention is written. Four ways of producing the installed files were weighed. The table compares them on what an edit to a convention costs, what stops the two copies drifting apart, and the other points that decide between them.

| | A. Seed written by hand | B. Seed generated and committed | C. Conventions carry the front matter | D. Generated at install time |
| --- | --- | --- | --- | --- |
| **An edit to a convention** | Made twice, by hand | Made once, then one command | Made once | Made once |
| **What stops drift** | Review alone | A check that the seed is current | Nothing to drift | Nothing to drift |
| **What a project gets is visible in the diff** | Yes | Yes | Yes | No, only its inputs |
| **The conventions stay free of Claude Code metadata** | Yes | Yes | No | Yes |
| **A `seed/` folder that is copied over** | Yes | Yes | No | No |
| **A convention can be split into two rule files** | Yes | Yes | No | Yes |

Option B is decided ([D0032](../decisions/2026-12-21.md#d0032-generate-the-rule-files-into-a-committed-seed)). A rule file holds its convention's text unchanged, the whole file or the part the scope list names, and adds only `paths` front matter, and only when the rule is scoped. `seed/` is committed, and `seed/rules/` is never edited by hand. B was chosen for three reasons. It keeps the `seed/` folder that the Commander leaned to. A pull request shows the generated front matter and globs, where a fault of the generator would otherwise be silent in a project. And it can later be turned into generating at install time without migrating any project, because the installed layout and the record are the same. Its cost is a second copy of every convention in the repository, which doubles the diff that reviewers and CodeRabbit read when a convention changes.

Option A was set aside because nothing but a reviewer's eye keeps two hand-written copies of 48,000 characters equal. Option D has nothing to drift and stays the alternative if the second copy proves a burden. Option C would change the form of a convention, which D0012 set as plain Markdown, and would repeat the shared list of source files in several conventions. The War Table's own kept-up-to-date rule does carry its `paths` at the source, so "like the War Table" does not point to option B alone: in the War Table a seed is written once, while the files in this `seed/` are kept up to date.

The installer runs the generator's check in its clone and refuses to install from a stale seed, so a stale seed never reaches a project. That refusal acts only after the release, so without a CI job a stale seed can merge and be released as a version that never installs, which the next version repairs. Until the Commander settles [Q0005](../questions/Q0005-checks-for-the-generator-and-the-installer.md), the guard before the merge is a written step in `CLAUDE.md`, like the Markdown linter's: run `scripts/build-seed.sh --check` after the last rebase onto `master` and before a pull request that touches `conventions/`, the scope list, the generator or `seed/` is marked ready, also on a branch that predates the seed. It is the Forgemaster's step when building and the Quartermaster's when rebasing. It is not a required check, which only the Commander can make it.

Under option B, a rule that loads always gets no front matter at all, so its seed file is identical to its convention. A scoped rule gets only `paths`. Provenance, such as the version, lives in the record and not in the rule, so that nothing extra reaches Claude's context.

### Scope

The scope of each convention is decided ([D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention)), in three tiers. A convention loads always when an agent that never opens a source file would still need it, or when the choice it governs is made before the file it lands in exists: structure, placement, names, the order of work, which tests to write, and a failed check. A convention about how code is written inside a file loads for source files, through one shared list of source-file extensions that the scope list names once. A convention about one kind of file loads for that kind.

The shared list of source files is `**/*.{ts,tsx,mts,cts,js,jsx,mjs,cjs,vue,svelte,astro,php,py,rb,go,rs,java,kt,kts,groovy,scala,cs,fs,fsx,vb,swift,dart,c,h,cc,cpp,cxx,hh,hpp,hxx,m,mm,zig,hs,clj,ex,exs,erl,ml,lua,pl,r,jl,gd,sh,bash,zsh,ps1,sql}`.

| Convention | Loads | Globs |
| --- | --- | --- |
| `general/architecture.md` | Always | |
| `general/design-principles.md` | Always | |
| `general/directories.md` | Always | |
| `general/naming.md` | Always | |
| `general/testing.md`, after the division | Always | |
| The pointer rule, which is not a convention | Always | |
| `general/data-objects.md` | For source files | The shared list |
| `general/docblocks.md` | For source files | The shared list |
| `general/file-layout.md` | For source files | The shared list |
| `general/types.md` | For source files | The shared list |
| `general/test-structure.md`, new from the division | For source files | The shared list |
| `databases/queries.md` | For source files | The shared list |
| `web-apps/components.md` | For one kind of file | `**/*.{jsx,tsx,vue,svelte,astro}`, `**/*.component.{ts,js,html}`, `**/components/**`, `**/*.html` |
| `web-apps/testing.md` | For one kind of file | `**/*.{test,spec}.{js,jsx,ts,tsx,mjs,cjs}`, `**/__tests__/**`, `**/*.{jsx,tsx,vue,svelte,astro}`, `**/*.component.{ts,js,html}` |
| `web-apps/theming.md` | For one kind of file | `**/*.{css,scss,sass,less,styl,pcss}`, `**/*.{jsx,tsx,vue,svelte,astro}`, `**/*.component.{ts,html}`, `**/*theme*.*`, `**/theme*/**`, `**/tailwind.config.*`, `**/*.html` |

Every glob starts with `**/`, so it matches in a monorepo's packages as well as at the root. The rules that load always come to about 5,200 tokens per session, against about 10,000 when this study first suggested loading all of `general/` and the database convention always. A scope is cheap to change: one line of the scope list, a regenerated seed and a release.

### Hard cases

- **Testing.** `general/testing.md` is divided in `conventions/` into two topics, word for word, by a change of its own before the rest of the series. The working rules stay in `general/testing.md`: test-driven development, the testing pyramid, the merit of a test, its quality and cost, the coverage mark, and never weakening a check. The arrange, act, assert format, private helpers and shared helpers move to `general/test-structure.md` ([D0036](../decisions/2026-12-21.md#d0036-installer-details) names it). The rules about the structure of a test load for source files and not for test files only, because a builder who works test-first writes a new test file before a rule scoped to test files could arrive, and because some languages keep tests inside source files. Since the division is made in `conventions/`, the generator needs no feature to split a file.
- **The database convention.** It loads for every source file, because a query can be written in any of them, including the controllers the rule is meant to keep it out of. The subject is made specific by leaving it out when a project with no database installs, not by its globs.
- **A rule that loads by path can be silently absent.** That happens for a language missing from the shared list, for a file with no extension, for a change seen only as a diff, for the first file of a new project, for an edit made by a shell command, and after a conversation is compacted. A project cannot add globs to an installed rule. So one short pointer rule loads always, as [Target layout](#target-layout) describes. It says that the conventions in the folder load when a matching file is read, and that an agent that writes or reviews code without having seen them reads them first.
- **Known misses.** React written in `.js` files outside a `components` folder does not load the web-app rules, because `**/*.js` would load them in every backend JavaScript project. Generated or vendored files match the shared list, which is harmless. The design doc for the rule files names both.
- **Two facts not confirmed.** Whether Claude Code matches globs with case, and whether `**/` reaches into dot folders, is not confirmed. The design doc says so until it is.
- **A project with no web app or no database.** The web-app rules match only web-app files, so in a project without them they never load. A project without a database leaves the `databases` subject out when it installs, and the installer remembers the choice.

### Target layout

The files land in a folder of their own, named after this repository, so that they cannot collide with a project's own rules or with the War Table's `.claude/rules/documentation.md`:

| Path in the project | Source in the clone | Kind |
| --- | --- | --- |
| `.claude/rules/code-conventions/<subject>/<topic>.md` | `seed/rules/code-conventions/<subject>/<topic>.md`, generated | Owned |
| `.claude/rules/code-conventions/<pointer>.md` | `seed/rules/code-conventions/<pointer>.md`, written by hand and copied in by the generator | Owned |
| `.claude/code-conventions/README.md` | `seed/code-conventions/README.md`, written by hand | Owned |
| `.claude/code-conventions/installed.txt` | generated at install | The record |

`seed/` mirrors the project's `.claude/` folder, so installing is copying `seed/<path>` to `.claude/<path>`. The guide in `.claude/code-conventions/README.md` tells the project's people and agents what was installed, how to update it, how to keep a deviation of its own and how to remove it, as the War Table's guide does. It sits outside `.claude/rules/`, so it loads into no session.

Every Markdown file inside the rules folder loads as a rule, so no `README.md` goes there, and `conventions/README.md` is not installed. The one file there that is not a convention is the pointer rule of [D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention), which is meant to load in every session. It is installer text written by hand, not generated from a convention, and it names no files. It sits at the top of `.claude/rules/code-conventions/`, beside the subject folders, belongs to no subject, and is owned and updated like the rule files. Its file name is chosen by the change that writes it. Because `seed/rules/` is never edited by hand and is marked as generated, the pointer's text is kept in a hand-written source outside `seed/`, and the generator copies it in unchanged, so that the check covers it too, as [D0036](../decisions/2026-12-21.md#d0036-installer-details) records. The generator's check must accept it as the one rule file with no line in the scope list, and the record's validation already allows it, because it lies under `.claude/rules/code-conventions/`.

The installed files keep the subject folders and the file names of `conventions/`, so every relative link between conventions resolves in the project exactly as it does here. Claude Code does not follow these links, but Claude can open them, and a person reading the file can too. The generator's check fails on a link that would not resolve in the installed layout, such as one to `conventions/README.md`. It also fails on a link from one subject into another subject other than `general`, because a project that leaves the target subject out would get a broken link. `general` cannot be left out, so links into it are always safe.

The War Table's installer only manages its own three places, and this installer only manages its folder and record, so the two can run in the same project in either order.

### Installer behavior

The installer, `bin/code-conventions`, follows the War Table's installer: the same command form, refusals, safety limits, plan output, `--dry-run`, record format and re-run decisions. It departs where the content differs:

- **Everything it installs is owned.** It has no seeds and no entry points. A rule is updated whenever the conventions change, so writing it once would defeat the purpose. The folder keeps the Commander's name `seed/`, but the guide and the design doc say plainly that, unlike the War Table's seeds, these files are kept up to date.
- **It edits no entry point and suggests no lines for one.** Rules load by themselves, and the pointer rule sits in the rules folder, so `CLAUDE.md` needs no line about the conventions.
- **A project can leave a subject out** ([D0034](../decisions/2026-12-21.md#d0034-a-project-leaves-subjects-out)). `--without <subject>` leaves a subject out, and `--with <subject>` brings it back. The record keeps one `without` line per subject left out, so a plain re-run keeps the choice. Leaving a subject out deletes its installed files on the same terms as a file that a version no longer ships: only when it is unchanged and Git tracks it.
- **A new subject arrives by default and is announced.** When a run would install a subject that the previous record neither owns files of nor lists as `without`, the plan names the subject as new, says which of its rules load always, meaning they have no `paths`, prints the globs of the others, and prints the `--without <subject>` that leaves it out. `--dry-run` shows the same.
- **Unknown and invalid subjects.** A `without` line that names a subject the clone does not have is valid, kept and reported, so that a subject removed or renamed upstream, or a clone on an older version, does not break an installation or undo a choice. `--without` or `--with` on the command line for a subject the clone does not have is refused, and so are `--without general` and the same subject given to both in one run. `general` cannot be left out. The guide warns that subjects can depend on each other, such as a TypeScript project on a `javascript` subject.
- **It refuses a stale seed.** Before planning, it runs the generator's check in the clone and stops when `seed/` is not what the generator would write. So a stale seed cannot reach a project.
- **The project's own deviations go in a file of its own** ([D0036](../decisions/2026-12-21.md#d0036-installer-details)). A project that departs from a convention does not edit the installed rule. It writes a rule file of its own outside `.claude/rules/code-conventions/`, which names the convention it changes. An installed file that a project edited is kept and reported on a re-run, as in the War Table.
- **Removal is by hand** ([D0036](../decisions/2026-12-21.md#d0036-installer-details)). Everything it owns is in two folders, so removing it means deleting `.claude/rules/code-conventions/` and `.claude/code-conventions/`, which the guide names. A `--remove` option is left for later.

The record has the War Table's form, with the `without` lines added and no `seed` lines. The following is a shortened example, with made-up values:

```text
# The code conventions' install record, written by code-conventions. Do not edit it.
version v0.18.0
commit 0123456789abcdef0123456789abcdef01234567
without databases
owned 3b18e512dba79e4c8300dd08aeb37f8e728b8dad .claude/code-conventions/README.md
owned c217e2aa6ebc3a89f916abbb368b25738233478a .claude/rules/code-conventions/general/architecture.md
```

The record's validation allows owned paths only under `.claude/rules/code-conventions/` and the guide, so a tampered record cannot make the installer overwrite or delete anything else.

The installed version is the clone's `git describe --tags --always`. Every labeled merge here publishes a release, so the tip of `master` normally carries a tag, and a clone on `master` then records a clean version such as `v0.18.0`. A merge that creates no release, such as a bot's pull request without a label or a release run that failed, leaves the tip without a tag, and a clone on it records the last release with a commit count and hash. A merge that changes no rule, such as a CI change, still moves the version, so a re-run then changes only the record's `version` and `commit` lines. That matches the War Table, keeps the record honest about which release was installed, and costs one line in a diff. A project that wants a fixed version checks out a release tag in the clone.

The installer is run from a clone, as `bin/code-conventions [--dry-run] [--without <subject>]... [--with <subject>]... [<project>]`, with the project defaulting to the current folder. Running it on another project is work outside this repository, so this repository's agents run it on another project only when the Commander asks.

This repository does not install the conventions on itself ([D0036](../decisions/2026-12-21.md#d0036-installer-details)). It holds almost no code, and the generator's check already catches a stale seed, the drift that the War Table catches with its self-install.

The installer is a trimmed copy of the War Table's script, taken from a named War Table release and credited in its header ([D0036](../decisions/2026-12-21.md#d0036-installer-details)). It keeps that script's safety limits, which are most of the script, and drops the seeds and entry points. A fix to one copy has to be carried to the other by hand.

### Checks and tests

- **The scope list** names the shared list of source files once, and each convention's line refers to it instead of repeating it. Its separator between globs cannot be a comma, because brace globs such as `**/*.{ts,tsx}` contain commas.
- **The generator's check**, `scripts/build-seed.sh --check`, writes nothing and fails when `seed/` differs from what it would write, when a convention has no line in the scope list or a line names no convention, when a glob holds anything but the characters a glob needs, or when a link fails the rules in [Target layout](#target-layout). It compares content in a way that Git's conversion of line endings cannot upset, so that a clone that converts them does not see a current seed as stale.
- **Generated files on GitHub.** `seed/rules/**` is marked as generated in `.gitattributes`, so that GitHub collapses the second copy of a convention in a diff.
- **The installer's end-to-end test**, `scripts/test-installer.sh`, runs the installer against throwaway Git repositories, as `scripts/test-war-table.sh` does, with `HOME` set to a folder of its own. It covers a first install, a second run that changes nothing, an update, an edited file, a file a newer version drops, leaving a subject out and bringing it back, the announcement of a new subject in a run and in `--dry-run`, a `without` line for a subject the clone does not have, the refusal of `--without` or `--with` for a subject the clone does not have, of `--without general` and of the same subject given to both, a stale seed, an invalid record, the other refusals, the symbolic links, `--dry-run`, and a project that also has the War Table installed. It runs under `sh` and under `dash`.
- **Both need only Git and a POSIX shell**, so they add no dependency, and both can run locally after any change to a convention, the scope list, the generator, the installer or the guide.
- **In CI**, whether a workflow job runs them is the Commander's to decide, which [Q0005](../questions/Q0005-checks-for-the-generator-and-the-installer.md) asks. Until it is settled, the written step in [Source of truth](#source-of-truth) stands before the merge, and the installer's refusal of a stale seed stands behind it.

### Documentation and process

After the series, these must say:

- **`CLAUDE.md`, "Adding a convention"**: add the convention's line to the scope list, choosing its scope by the tiers of [D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention), then run `scripts/build-seed.sh` and commit `seed/` in the same change. `seed/rules/` is never edited by hand. The label rule of [D0035](../decisions/2026-12-21.md#d0035-release-label-of-a-scope-change) joins the release labels. A change that alters only where a convention loads is a `fix:` with `release:patch`, and a scope never reaches further than the convention's opening sentences say it covers. A scope change that follows a change to what a convention covers travels with that change and takes its label, and so does a regenerated seed. A pull request that only repairs a stale seed is a `fix:` with `release:patch`. Renaming or removing a subject is a `feat:` with `release:major`.
- **`CLAUDE.md`, the checks**: the written step of [D0032](../decisions/2026-12-21.md#d0032-generate-the-rule-files-into-a-committed-seed), to run `scripts/build-seed.sh --check` after the last rebase onto `master` and before a pull request that touches `conventions/`, the scope list, the generator or `seed/` is marked ready. The sentence that calls `Markdown lint` and `release-label` "the project's only checks of its own" needs rewording once the generator's check exists, and again if CI gains a job.
- **`conventions/README.md`**: one sentence saying that the conventions are also installed into projects as Claude Code rules, with a link to the design doc. The division of testing adds an index row for `general/test-structure.md` and rewords the row of `general/testing.md`.
- **`README.md`**: a section on installing the conventions into a project, replacing "How other projects will take in the conventions is not decided yet."
- **`CONTRIBUTING.md`**: the regeneration step for a contributor who adds or changes a convention, and the installer's check and test.
- **`docs/design/`**: a new design doc for the rule files, covering the scope list, the generator and its check, and one for the installer, after the War Table's `0022-installer.md`. [Architecture](../design/0001-architecture.md) gains the seed and the installer among its parts and replaces "Use in other projects", and [Pull request checks](../design/0003-pull-request-checks.md) gains the new job if there is one.
- **`.claude/code-conventions/README.md`** in the seed: the guide for projects.

The Quartermaster records the decisions that this study's questions lead to, as the documentation rules say.

## Changes

The changes come in this order. Each one carries the docs it makes untrue.

1. **Divide the testing convention into two topics.** Moves the three conventions about the structure of a test, the arrange, act, assert format, private helpers and shared helpers, word for word into `conventions/general/test-structure.md`, with its own H1 and opening sentence. It rewords the opening sentence of `general/testing.md` and its index row in `conventions/README.md`, adds the index row of the new topic, and names the new topic in the opening of `conventions/web-apps/testing.md`. No rule changes. Title `docs: divide the testing convention into two topics`, label `release:patch`.
2. **Generate the rule files.** Adds the scope list from the table in [Scope](#scope), `scripts/build-seed.sh` with its `--check` mode, the generated `seed/rules/code-conventions/`, the pointer rule, `.gitattributes`, and the design doc for the rule files with its known misses. In `CLAUDE.md` it adds the steps of "Adding a convention", the written step before a pull request is marked ready, the label rule of D0035, and the rewording of the sentence on the project's checks, and it adds the regeneration step to `CONTRIBUTING.md`. Until the installer exists, a person can already copy the generated files by hand. Title `feat: generate Claude Code rule files from the conventions`, label `release:minor`.
3. **Add the installer.** Adds `bin/code-conventions` with install, update, `--dry-run` and the record, the guide `seed/code-conventions/README.md`, `scripts/test-installer.sh`, the design doc for the installer, and the install section of `README.md`. It updates [Architecture](../design/0001-architecture.md) and `conventions/README.md`. Title `feat: add the installer for the conventions`, label `release:minor`.
4. **Let a project leave a subject out.** Adds `--without` and `--with`, the `without` lines of the record, the deletion of a left-out subject, the announcement of a new subject, the handling of unknown subjects, and their tests, guide text and design doc text. Title `feat: let a project leave a subject out of the installed conventions`, label `release:minor`.
5. **Check the seed and test the installer in CI.** Adds what the Commander chooses in [Q0005](../questions/Q0005-checks-for-the-generator-and-the-installer.md), pinned by full commit SHAs with least-privilege permissions, and updates [Pull request checks](../design/0003-pull-request-checks.md), [Architecture](../design/0001-architecture.md), the sentence on the project's checks and the written step in `CLAUDE.md`. It waits for that answer. Title `ci: check the seed and test the installer`, label `release:patch`.

Change 1 must come first, because the scope list of change 2 names the new topic. Change 2 comes next, because the installer copies what it generates, and change 3 follows it. Changes 4 and 5 touch different files apart from one paragraph of Architecture, so they can be built at the same time once change 3 has merged, and the second of them rebases over the first. Whichever change of the series merges last also deletes this study and its index row.

## Questions

Only Q0003 and Q0005 are open, and each is logged as its own file. The other questions this study raised are settled, and each names its decision.

### Source of truth for the rule files

Settled by [D0032](../decisions/2026-12-21.md#d0032-generate-the-rule-files-into-a-committed-seed).

### Scope of each convention

Settled by [D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention).

### Scope of the database convention

Settled by [D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention).

### Names and places

Logged as [Q0003](../questions/Q0003-names-of-the-installer-and-its-folders.md).

- **Area:** Installer.
- **Question:** What are the installer's command name and the installed folders called?
- **Why it is needed:** Changes 2 and 3 create them, and renaming them later means every installed project must be migrated.
- **Options:** `bin/code-conventions`, `.claude/rules/code-conventions/` and `.claude/code-conventions/`, after this repository's name, cannot be confused with a project's own rules. A shorter name, such as `conventions`, is easier to type but more likely to collide with a folder a project already has.
- **Suggested:** `bin/code-conventions`, `.claude/rules/code-conventions/` and `.claude/code-conventions/`.
- **Suggested rank and priority:** R4, P2.

### Leaving a subject out

Settled by [D0034](../decisions/2026-12-21.md#d0034-a-project-leaves-subjects-out).

### A project's own deviations

Settled by [D0036](../decisions/2026-12-21.md#d0036-installer-details).

### Removal

Settled by [D0036](../decisions/2026-12-21.md#d0036-installer-details).

### Checks for the generator and the installer

Logged as [Q0005](../questions/Q0005-checks-for-the-generator-and-the-installer.md).

- **Area:** Checks.
- **Question:** Does a new workflow job run the generator's check and the installer's test on every pull request, is it required, and does `shellcheck` run too?
- **Why it is needed:** Change 5 adds what is chosen, and the project's checks are the Commander's to decide. The answer also decides what stops a stale seed before a merge: without a CI job only the written step stands there, and a stale seed that merges is released as a version that never installs.
- **Options:** A, no job, leaves the check and the test to local runs and review, with the installer's refusal of a stale seed as the only mechanical guard. B, a job that is not required and a `shellcheck` job, as in the War Table, reports a failure without GitHub blocking the merge, though by the project's procedure a failure around code the change touched still stops it. C, a required job, keeps a stale seed or a broken installer from merging, at the price of one more check to wait for. D, the seed check inside the required `Markdown lint` job, keeps a stale seed from merging without a new job, but changes a required check and leaves the installer's test and `shellcheck` to A or B. `shellcheck` is preinstalled on GitHub's Ubuntu runners but is a new tool in the checks.
- **Suggested:** B together with D.
- **Suggested rank and priority:** R1, P3.

### Release label of a scope change

Settled by [D0035](../decisions/2026-12-21.md#d0035-release-label-of-a-scope-change).

### Self-install

Settled by [D0036](../decisions/2026-12-21.md#d0036-installer-details).

### Source of the installer's code

Settled by [D0036](../decisions/2026-12-21.md#d0036-installer-details).

## Risks and out of scope

### Risks

- **Rules that load always cost context.** They come to about 5,200 tokens per session. A scope is cheap to change, one line of the scope list and a release, if adherence or context suffers in practice.
- **A rule that loads by path can arrive late or not at all.** It does not load for a change made by a shell command, the documentation does not say whether it arrives before the first Write of a new file, and older versions had reported loading bugs. It is also absent for a file with no extension, for a change seen only as a diff and after a conversation is compacted. The pointer rule, which loads always, tells an agent that has not seen the conventions to read them first.
- **A language missing from the shared list.** Its source files load none of the rules scoped to the shared list, and a project cannot add globs to an installed rule. The pointer rule covers the gap until the list gains the language, which is a scope change with `release:patch`.
- **A glob fails silently.** A web-app file with an extension the scope list lacks never loads its rules, and the known misses are named in the design doc. The scope list is reviewed like code.
- **A stale seed can be released.** Until a CI job checks the seed, a stale seed that slips past the written step merges and is released as a version that never installs, because the installer refuses it. The next version repairs it, with a `fix:` and `release:patch`.
- **A second copy of every convention.** Every convention edit shows twice in a diff, and CodeRabbit reviews both copies. The check keeps them equal, and `.gitattributes` collapses the generated copy on GitHub, but the review load is real.
- **Two copies of the installer logic.** A fix to the War Table's installer, such as its logged defects about letter case on macOS and a leftover temporary record, must be carried here by hand.
- **Line endings.** As in the War Table, a project whose Git converts line endings sees every installed file as edited. The guide carries the War Table's remedy.
- **Lint in the project.** A project that lints `.claude/` with default settings sees failures in the installed rules, such as line length. The guide says to leave `.claude/rules/code-conventions/` out of its lint run.
- **Worktrees and subfolders.** A worktree has the rules only if they are committed, and a session started in a subfolder of a project has been reported to miss path-scoped rules ([#65257](https://github.com/anthropics/claude-code/issues/65257)). The guide tells projects to commit the installed files.
- **The conventions review running now.** It may edit conventions while this series is built. Under option B such an edit costs one regeneration, but a conflict in `seed/` between two branches is resolved by regenerating, never by hand.

### Out of scope

- Installing into the home directory, `~/.claude/rules/`, which the Commander put out of scope.
- A Claude Code plugin, skills, hooks or settings. The installer writes no settings file, hook or permission rule.
- Any change to what a convention says. The division of testing moves conventions word for word and changes no rule.
- Installing the conventions for tools other than Claude Code, such as `AGENTS.md` or other agents' rule files.
- Changing the War Table or its installer.
- Fetching the conventions over the network. The installer installs the version of the clone it runs from.
