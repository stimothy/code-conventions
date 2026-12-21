---
id: "S0001"
title: Install the conventions as rule files
description: "How one command could put the conventions into a project's .claude/rules/ as Claude Code rule files, some loaded always and some by path, generated from conventions/ into a seed/ folder and kept up to date by re-running it."
createdAt: 2026-12-21T21:58:59Z
updatedAt: 2026-12-21T22:16:56Z
---

# Install the conventions as rule files

## Request

The Commander asked for an install script, modeled on the one in the Claude War Table, that puts this repository's conventions into a project's `.claude/` folder as rule files:

> I would like to get an install script built similar to ~/workspace/claude-war-table where I can install rule files into the .claude of a project. installing at the home directory is out of scope for the time being. We will likelly want to have a seed/ directory similarly like the war table where we can just copy the files over. General rules should be generally scoped where specific conventions should have specific path scoped, Don't confuse conventions/general as general scope make the decision on which rules should have general scope vs path scoped.

The goal is that one command puts the conventions held in `conventions/` into a target project's `.claude/` as rule files that Claude Code loads, so that agents working in that project follow them. A rule that applies to all work loads in every session. A rule that applies only to some files loads only when those files are in play, through the `paths` front matter of Claude Code rule files.

These points are already settled and are not reopened here:

- The installer writes into a project's `.claude/` only, never into the home directory.
- The installer is modeled on the War Table's, and a `seed/` folder whose files are copied over is the default.
- Whether a rule loads always or by path is decided rule by rule, by what the rule governs, and not by the folder it sits in. The Quartermaster makes that decision, and this study suggests it.
- The conventions keep the Commander's meaning. Nothing here changes what a convention says, and a later edit to a convention must be cheap to carry into the installed form.
- A new dependency, and a new or changed required check, are the Commander's to decide. No placeholder tooling is added, GitHub Actions are pinned to full commit SHAs, and every labeled merge publishes a release.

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

A plain-text scope list names, for every convention, the globs it is scoped to, or none for a rule that loads always. A generator script reads `conventions/` and the scope list and writes `seed/`, which mirrors what lands in a project's `.claude/`. Each convention becomes a rule file that is a byte-for-byte copy of the convention, with `paths` front matter added when it is scoped. The generated `seed/` is committed, and a check fails when it differs from what the generator would write. The installer, `bin/code-conventions`, copies `seed/` into a project's `.claude/` and records what it installed, following the War Table's installer in everything but the points named below.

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

Option B is suggested. It keeps the Commander's `seed/` folder of files that are copied as they are, it makes an edit to a convention cost one command, and its check stops a stale seed from being installed, because the installer runs it. The check stops a stale seed from merging only once a CI job runs it, which is the Commander's to decide, and until then a local run before the merge stands in for it. Its cost is a second copy of every convention in the repository, which doubles the diff that reviewers and CodeRabbit read when a convention changes.

Option A was set aside because nothing but a reviewer's eye keeps two hand-written copies of 48,000 characters equal. Option C was set aside because it puts Claude Code's `paths` front matter into the product, where GitHub shows it as a table at the top of every convention to people who do not use Claude Code, and because it would change the form of a convention that the guide to the conventions defines. It is otherwise the simplest, and it stays the fallback if a committed second copy proves a burden. Option D was set aside because the pull request would no longer show what a project receives, and because it moves the generator into the installer, which then transforms text in other projects instead of copying it.

Under option B, a rule that loads always gets no front matter at all, so its seed file is identical to its convention. A scoped rule gets only `paths`. Provenance, such as the version, lives in the record and not in the rule, so that nothing extra reaches Claude's context.

### Scope

The suggested test for each rule is when Claude needs it. A path-scoped rule arrives only once Claude reads, writes or edits a matching file. A rule that shapes a decision made before any file is touched, such as how to lay out a feature or whether to write a test first, has to load always. So does a rule whose files cannot be named by a glob that fits every language and layout, because a glob that misses a language makes the rule silently absent there, which is worse than the context it costs. A rule about one kind of file that globs can name well is scoped to it.

The suggested grain is one rule file per convention file. Only `general/testing.md` mixes rules for all work with rules about test files, and the [hard cases](#hard-cases) explain why it is still not split.

| Convention | Suggested scope | Globs | Reason |
| --- | --- | --- | --- |
| `general/architecture.md` | Always | | Ports, layers, topic boundaries and the frontend's way to the backend are decided before a file is opened, and the import rules apply in every source file of every language. |
| `general/data-objects.md` | Always | | It applies to code in any language. Scoping it to source files would need a list of every language's extensions, and a missing one would drop the rule there. |
| `general/design-principles.md` | Always | | DRY and SOLID shape design before and across files. |
| `general/directories.md` | Always | | A directory is created before any file in it exists, and often with `mkdir`, which loads no rule. It also applies to files that are not code. |
| `general/docblocks.md` | Always | | It applies to public code in any language, with the same problem as data objects. |
| `general/file-layout.md` | Always | | It applies to source files in any language, with the same problem as data objects. |
| `general/naming.md` | Always | | Names are chosen in every language and when planning. |
| `general/testing.md` | Always | | Test-driven development decides the order of all work, the pyramid and the merit of a test decide which tests to write before any test file is opened, the coverage mark applies to the whole project, and never weakening a check applies to every check, including lint and CI configuration. |
| `general/types.md` | Always | | It applies to code in any language, with the same problem as data objects. |
| `databases/queries.md` | Always | | A raw query can be written in any file, including the controllers the rule is meant to keep it out of, so a path glob misses the case the rule exists for. A project without a database [leaves the subject out](#installer-behavior). |
| `web-apps/components.md` | By path | `**/*.{jsx,tsx,vue,svelte,astro}`, `**/*.component.{ts,js,html}`, `**/components/**` | It governs the parts of a web app, which live in the component files of React, Angular, Vue and similar frameworks. |
| `web-apps/testing.md` | By path | `**/*.{test,spec}.{js,jsx,ts,tsx,mjs,cjs}`, `**/__tests__/**`, `**/*.{jsx,tsx,vue,svelte,astro}`, `**/*.component.{ts,js,html}` | It governs tests that render the DOM, which in these frameworks are JavaScript or TypeScript test files. The component globs load it before a new test file is written, and catch a test file with another name that holds markup. |
| `web-apps/theming.md` | By path | `**/*.{css,scss,sass,less,styl,pcss}`, `**/*.{jsx,tsx,vue,svelte,astro}`, `**/*.component.{ts,html}`, `**/*theme*.*`, `**/theme*/**`, `**/tailwind.config.*` | Colors are set in style sheets, in component files and in theme files. |

Every glob starts with `**/`, so it matches in a monorepo's packages as well as at the root. The rules that load always add about 40,000 characters, about 10,000 tokens, to every session in a project that installs every subject. That is the main cost of this suggestion, and the [questions](#scope-of-each-convention) offer scoping the source-file conventions instead.

### Hard cases

- **Testing.** Six of the nine conventions in `general/testing.md` govern all work: test-driven development, the pyramid, a test's merit, its quality and cost, coverage, and never weakening a check. Three govern test files: the AAA format, private helpers and shared helpers. Splitting the file would scope those three, about 5,000 characters, to test files, with globs such as `**/*.{test,spec}.*`, `**/*_test.*`, `**/*_spec.*`, `**/test_*.*`, `**/*Test.*`, `**/*Tests.*`, `**/{test,tests,spec,__tests__}/**`. The split is clean, since no link crosses between the two parts. It is still not suggested: under test-driven development every coding session writes tests, so the three rules would load in nearly every session anyway, and a new test file created with Write may be written before its rule arrives. The split would also need a generated H1 for the second file, which is text the Commander did not write. The generator can learn to split later if the context cost proves to matter.
- **Globs across languages and layouts.** Only the web-app subject is scoped, and its frameworks have well-known file extensions. Language-wide globs for "source code" were weighed and set aside for the reason in the table. A wrong or missing glob fails silently, so the scope list is reviewed like code, and the end-to-end test checks that each glob is well formed.
- **A project with no web app or no database.** The web-app rules match only web-app files, so in a project without them they never load. The database rule loads always, so a project without a database leaves the `databases` subject out when it installs. The installer remembers the choice.
- **Splitting a convention into two rule files.** It is not needed for any convention today. If a later convention needs it, the scope list can name an H2 range per rule file, and the generator gains that feature in its own change.

### Target layout

The files land in a folder of their own, named after this repository, so that they cannot collide with a project's own rules or with the War Table's `.claude/rules/documentation.md`:

| Path in the project | Source in the clone | Kind |
| --- | --- | --- |
| `.claude/rules/code-conventions/<subject>/<topic>.md` | `seed/rules/code-conventions/<subject>/<topic>.md`, generated | Owned |
| `.claude/code-conventions/README.md` | `seed/code-conventions/README.md`, written by hand | Owned |
| `.claude/code-conventions/installed.txt` | generated at install | The record |

`seed/` mirrors the project's `.claude/` folder, so installing is copying `seed/<path>` to `.claude/<path>`. The guide in `.claude/code-conventions/README.md` tells the project's people and agents what was installed, how to update it, how to keep a deviation of its own and how to remove it, as the War Table's guide does. It sits outside `.claude/rules/`, so it loads into no session. A `README.md` inside the rules folder would load as a rule, so none goes there. For the same reason, `conventions/README.md` is not installed.

The installed files keep the subject folders and the file names of `conventions/`, so every relative link between conventions resolves in the project exactly as it does here. Claude Code does not follow these links, but Claude can open them, and a person reading the file can too. The generator's check fails on a link that would not resolve in the installed layout, such as one to `conventions/README.md`. It also fails on a link from one subject into another subject other than `general`, because a project that leaves the target subject out would get a broken link. `general` cannot be left out, so links into it are always safe.

The War Table's installer only manages its own three places, and this installer only manages its folder and record, so the two can run in the same project in either order.

### Installer behavior

The installer, `bin/code-conventions`, follows the War Table's installer: the same command form, refusals, safety limits, plan output, `--dry-run`, record format and re-run decisions. It departs where the content differs:

- **Everything it installs is owned.** It has no seeds and no entry points. A rule is updated whenever the conventions change, so writing it once would defeat the purpose. The folder keeps the Commander's name `seed/`, but the guide and the design doc say plainly that, unlike the War Table's seeds, these files are kept up to date.
- **It edits no entry point and suggests no lines for one.** Rules load by themselves, so `CLAUDE.md` needs no pointer.
- **A project can leave a subject out.** `--without <subject>` leaves a subject out, and `--with <subject>` brings it back. The record keeps one `without` line per subject left out, so a plain re-run keeps the choice, and a subject that a later version adds arrives by default. `general` cannot be left out. Leaving a subject out deletes its installed files on the same terms as a file that a version no longer ships: only when it is unchanged and Git tracks it.
- **It refuses a stale seed.** Before planning, it runs the generator's check in the clone and stops when `seed/` is not what the generator would write. So a stale seed that slipped past review cannot reach a project.
- **The project's own deviations go in a file of its own.** A project that needs to depart from a convention does not edit the installed rule. It writes a rule file of its own outside `.claude/rules/code-conventions/`, which names the convention it changes. An edited installed file is still kept and reported on a re-run, as in the War Table.
- **Removal is by hand, and simple.** Everything it owns is in two folders, so removing it means deleting `.claude/rules/code-conventions/` and `.claude/code-conventions/`. The guide says so. A `--remove` option is weighed in the [questions](#removal).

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

This repository does not install the conventions on itself. It holds no code, so the code rules would only add context to sessions that edit conventions, and an agent editing a convention would read the installed copy and the source side by side. The drift that the War Table catches with its self-install is caught here by the generator's check.

The installer is suggested as a trimmed copy of the War Table's script, taken from a named War Table release and credited in its header. It keeps the War Table's safety logic, which is most of the script, and drops the seeds and entry points. Writing a new script would lose those proven limits, and sharing one script between the two repositories would mean changing the War Table, which is outside this project. The cost is that a fix to one copy has to be carried to the other by hand.

### Checks and tests

- **The generator's check**, `scripts/build-seed.sh --check`, writes nothing and fails when `seed/` differs from what it would write, when a convention has no line in the scope list or a line names no convention, when a glob holds anything but the characters a glob needs, or when a link fails the rules in [Target layout](#target-layout).
- **The installer's end-to-end test**, `scripts/test-installer.sh`, runs the installer against throwaway Git repositories, as `scripts/test-war-table.sh` does, with `HOME` set to a folder of its own. It covers a first install, a second run that changes nothing, an update, an edited file, a file a newer version drops, leaving a subject out and bringing it back, a stale seed, an invalid record, the refusals, the symbolic links, `--dry-run`, and a project that also has the War Table installed. It runs under `sh` and under `dash`.
- **Both need only Git and a POSIX shell**, so they add no dependency, and both can run locally after any change to a convention, the scope list, the generator, the installer or the guide.
- **In CI**, a new workflow job would run both on every pull request. That is a new check, which is the Commander's to decide, and so is whether it is required. The Commander's own process text for this repository quoted the War Table's arrangement, an `installer` job and a `shellcheck` job that run on every pull request and are not required, so that is the suggestion, with the installer's refusal of a stale seed as the guard behind it. `shellcheck` is preinstalled on GitHub's Ubuntu runners, but running it is still a new tool in the project's checks, so it is part of the same question.

### Documentation and process

After the series, these must say:

- **`CLAUDE.md`, "Adding a convention"**: add the convention's line to the scope list, choosing its scope by the test in this study, then run `scripts/build-seed.sh` and commit `seed/` in the same change. The release label of a change that only alters a convention's scope needs a rule, which is a [question](#release-label-of-a-scope-change). The list of the project's checks changes if CI gains a job.
- **`conventions/README.md`**: one sentence saying that the conventions are also installed into projects as Claude Code rules, with a link to the design doc. The form of a convention does not change.
- **`README.md`**: a section on installing the conventions into a project, replacing "How other projects will take in the conventions is not decided yet."
- **`CONTRIBUTING.md`**: the regeneration step for a contributor who adds or changes a convention, and the installer's check and test.
- **`docs/design/`**: a new design doc for the rule files, covering the scope list, the generator and its check, and one for the installer, after the War Table's `0022-installer.md`. [Architecture](../design/0001-architecture.md) gains the seed and the installer among its parts and replaces "Use in other projects", and [Pull request checks](../design/0003-pull-request-checks.md) gains the new job if there is one.
- **`.claude/code-conventions/README.md`** in the seed: the guide for projects.

The Quartermaster records the decisions that this study's questions lead to, as the documentation rules say.

## Changes

The changes come in this order. Each one carries the docs it makes untrue.

1. **Generate the rule files.** Adds the scope list, `scripts/build-seed.sh` with its `--check` mode, the generated `seed/rules/code-conventions/`, the design doc for the rule files, and the steps in `CLAUDE.md` and `CONTRIBUTING.md`. Until the installer exists, a person can already copy the generated files by hand. Title `feat: generate Claude Code rule files from the conventions`, label `release:minor`.
2. **Add the installer.** Adds `bin/code-conventions` with install, update, `--dry-run` and the record, the guide `seed/code-conventions/README.md`, `scripts/test-installer.sh`, the design doc for the installer, and the install section of `README.md`. It updates [Architecture](../design/0001-architecture.md) and `conventions/README.md`. Title `feat: add the installer for the conventions`, label `release:minor`.
3. **Let a project leave a subject out.** Adds `--without` and `--with`, the `without` lines of the record, the deletion of a left-out subject, and their tests, guide text and design doc text. Title `feat: let a project leave a subject out of the installed conventions`, label `release:minor`.
4. **Check the seed and test the installer in CI.** Adds the workflow job, pinned by full commit SHAs with least-privilege permissions, and updates [Pull request checks](../design/0003-pull-request-checks.md), [Architecture](../design/0001-architecture.md) and the list of checks in `CLAUDE.md`. It waits for the Commander's answer on the checks. Title `ci: check the seed and test the installer`, label `release:patch`.

Change 1 must come first, because the installer copies what it generates. Change 2 follows it. Changes 3 and 4 touch different files apart from one paragraph of Architecture, so they can be built at the same time once change 2 has merged, and the second of them rebases over the first. Whichever change of the series merges last also deletes this study and its index row. If the Commander chooses removal by command, it joins change 3, which already handles deleting a subject.

## Questions

Each question below is written so that it can be logged as it stands.

### Source of truth for the rule files

Logged as [Q0001](../questions/Q0001-source-of-truth-for-the-rule-files.md).

- **Area:** Installer.
- **Question:** How are the installed rule files produced from `conventions/`?
- **Why it is needed:** Change 1 builds it, and every later edit to a convention follows from it.
- **Options:** A, a seed written by hand, costs every edit twice and drifts. B, a seed generated by a script and committed, with a check that it is current, keeps the Commander's `seed/` and makes an edit cost one command, at the price of a second copy in the repository. C, the conventions carrying the front matter and copied as they are, needs no generator but puts Claude Code metadata into the product. D, generating at install time, has nothing to drift but hides what a project receives.
- **Suggested:** B.
- **Suggested rank and priority:** R3, P2.

### Scope of each convention

Logged as [Q0002](../questions/Q0002-scope-of-each-convention.md), which also weighs a table of the Quartermaster's.

- **Area:** Installer.
- **Question:** Which conventions load always and which by path, with which globs?
- **Why it is needed:** The scope list in change 1 holds the answer.
- **Options:** The table in [Scope](#scope), with every `general` convention and `databases/queries.md` loading always and the three web-app conventions by path, costs about 10,000 tokens per session. Scoping data objects, docblocks, file layout and types to a list of source-file extensions saves about 2,500 tokens in sessions that touch no code, but a language missing from the list silently drops those rules there. Splitting `general/testing.md` saves about 1,300 tokens in sessions that touch no test, at the cost of a generated heading and a generator feature.
- **Suggested:** The table in [Scope](#scope), unchanged.
- **Suggested rank and priority:** R3, P2.

### Scope of the database convention

Logged as part of [Q0002](../questions/Q0002-scope-of-each-convention.md).

- **Area:** Installer.
- **Question:** Does `databases/queries.md` load always, with a project that has no database leaving the subject out, or by path?
- **Why it is needed:** The Commander said that specific conventions should be path scoped, and this suggestion departs from that for one subject, so the Commander may want to settle it.
- **Options:** Loading always keeps the rule present wherever a raw query could be written, which is its purpose. Scoping it to paths such as `**/*.sql`, `**/{db,database,repositories,models,migrations}/**` and `**/*{Repository,Dao}*.*` saves about 900 tokens, but misses a raw query in a controller, the case the rule exists for.
- **Suggested:** Load always, and let a project leave the subject out.
- **Suggested rank and priority:** R4, P2.

### Names and places

Logged as [Q0003](../questions/Q0003-names-of-the-installer-and-its-folders.md).

- **Area:** Installer.
- **Question:** What are the installer's command name and the installed folders called?
- **Why it is needed:** Changes 1 and 2 create them, and renaming them later means every installed project must be migrated.
- **Options:** `bin/code-conventions`, `.claude/rules/code-conventions/` and `.claude/code-conventions/`, after this repository's name, cannot be confused with a project's own rules. A shorter name, such as `conventions`, is easier to type but more likely to collide with a folder a project already has.
- **Suggested:** `bin/code-conventions`, `.claude/rules/code-conventions/` and `.claude/code-conventions/`.
- **Suggested rank and priority:** R4, P2.

### Leaving a subject out

Logged as [Q0004](../questions/Q0004-leaving-a-subject-out.md).

- **Area:** Installer.
- **Question:** How does a project choose which subjects it installs?
- **Why it is needed:** Change 3 builds it, and it decides whether a new subject reaches a project without asking.
- **Options:** A recorded list of subjects left out lets a new subject arrive by default, which suits conventions meant to be shared. A recorded list of subjects chosen keeps a project from receiving a subject it never asked for, but a new subject then arrives nowhere until each project adds it. Either way, `general` cannot be left out.
- **Suggested:** A recorded list of subjects left out, set with `--without` and `--with`, with `general` always installed.
- **Suggested rank and priority:** R3, P3.

### A project's own deviations

- **Area:** Installer.
- **Question:** Where does a project keep a deviation from an installed convention?
- **Why it is needed:** The guide in change 2 tells projects, and it decides what the installer does with an edited rule.
- **Options:** A rule file of the project's own outside `.claude/rules/code-conventions/`, naming the convention it changes, survives every update, as the War Table's `documentation-*.md` does. Editing the installed file works until the next update, which keeps it and reports it every run.
- **Suggested:** A rule file of the project's own, with edited installed files kept and reported as in the War Table.
- **Suggested rank and priority:** R5, P3.

### Removal

- **Area:** Installer.
- **Question:** Does the installer get a `--remove` option, or is removal done by hand?
- **Why it is needed:** The guide in change 2 describes removal either way.
- **Options:** By hand is two folders to delete, and the guide says so. A `--remove` option reuses the deletion that leaving a subject out needs, and keeps edited or untracked files, at the cost of one more mode to test.
- **Suggested:** By hand, as in the War Table, with the option left for later.
- **Suggested rank and priority:** R5, P3.

### Checks for the generator and the installer

Logged as [Q0005](../questions/Q0005-checks-for-the-generator-and-the-installer.md).

- **Area:** Checks.
- **Question:** Does a new workflow job run the generator's check and the installer's test on every pull request, is it required, and does `shellcheck` run too?
- **Why it is needed:** Change 4 adds the job, and the project's checks are the Commander's to decide.
- **Options:** No job leaves the check and test to local runs and review, with the installer's refusal of a stale seed as the only guard. A job that is not required, as in the War Table, reports a failure without blocking a merge. A required job blocks a merge with a stale seed or a broken installer, and adds one more check to wait for. `shellcheck` is preinstalled on GitHub's Ubuntu runners but is a new tool in the checks.
- **Suggested:** A job that runs both, and a `shellcheck` job, neither required, as in the War Table.
- **Suggested rank and priority:** R1, P3.

### Release label of a scope change

Logged as [Q0006](../questions/Q0006-release-label-of-a-scope-change.md).

- **Area:** Releases.
- **Question:** Which release label and pull request type does a change get that alters only a convention's scope, or only the generated seed?
- **Why it is needed:** The "Adding a convention" rules in `CLAUDE.md` cover changes to what a convention says, and change 1 must extend them.
- **Options:** `release:patch` with `fix:` treats a scope change as a correction of where a rule loads, which makes no compliant project non-compliant. `release:minor` with `feat:` treats it as a change to what projects receive.
- **Suggested:** `release:patch` with `fix:` for a scope change, and no change of its own for a regenerated seed, which always travels with the change that caused it.
- **Suggested rank and priority:** R3, P3.

### Self-install

- **Area:** Installer.
- **Question:** Does this repository install the conventions on itself, as the War Table does?
- **Why it is needed:** Change 2 says either way in its design doc.
- **Options:** Not installing keeps code rules out of sessions that edit conventions, and the generator's check already catches drift. Installing would let agents here follow the conventions in the scripts, at the cost of about 10,000 tokens per session.
- **Suggested:** Do not install.
- **Suggested rank and priority:** R5, P3.

### Source of the installer's code

- **Area:** Installer.
- **Question:** Is the installer a trimmed copy of the War Table's script or a new one?
- **Why it is needed:** Change 2 builds it.
- **Options:** A trimmed copy keeps the War Table's proven safety limits, but a fix to one copy must be carried to the other. A new, smaller script is easier to read but must earn the same limits again.
- **Suggested:** A trimmed copy from a named War Table release, credited in its header.
- **Suggested rank and priority:** R5, P3.

## Risks and out of scope

### Risks

- **Rules that load always cost context.** About 10,000 tokens per session, near the size at which Claude Code warns about one large file, though spread over ten. If adherence or context suffers in practice, the fallback is the source-file scoping or the testing split in the [questions](#scope-of-each-convention).
- **A path-scoped rule can arrive late or not at all.** It does not load for a change made by a shell command, the documentation does not say whether it arrives before the first Write of a new file, and older versions had reported loading bugs. The suggested scope keeps everything that shapes a decision loaded always, so only the web-app rules carry this risk.
- **A glob fails silently.** A web-app file with an extension the scope list lacks never loads its rules. The scope list is reviewed like code, and the guide tells projects to keep their deviations in a rule of their own, which can also add globs.
- **A second copy of every convention.** Every convention edit shows twice in a diff, and CodeRabbit reviews both copies. The check keeps them equal, but the review load is real.
- **Two copies of the installer logic.** A fix to the War Table's installer, such as its logged defects about letter case on macOS and a leftover temporary record, must be carried here by hand.
- **Line endings.** As in the War Table, a project whose Git converts line endings sees every installed file as edited. The guide carries the War Table's remedy.
- **Lint in the project.** A project that lints `.claude/` with default settings sees failures in the installed rules, such as line length. The guide says to leave `.claude/rules/code-conventions/` out of its lint run.
- **Worktrees and subfolders.** A worktree has the rules only if they are committed, and a session started in a subfolder of a project has been reported to miss path-scoped rules ([#65257](https://github.com/anthropics/claude-code/issues/65257)). The guide tells projects to commit the installed files.
- **The conventions review running now.** It may edit conventions while this series is built. Under option B such an edit costs one regeneration, but a conflict in `seed/` between two branches is resolved by regenerating, never by hand.

### Out of scope

- Installing into the home directory, `~/.claude/rules/`, which the Commander put out of scope.
- A Claude Code plugin, skills, hooks or settings. The installer writes no settings file, hook or permission rule.
- Any change to what a convention says, to the form of a convention, or to `conventions/README.md` beyond the sentence named above.
- Installing the conventions for tools other than Claude Code, such as `AGENTS.md` or other agents' rule files.
- Changing the War Table or its installer.
- Fetching the conventions over the network. The installer installs the version of the clone it runs from.
