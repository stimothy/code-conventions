---
id: "0006"
title: Installer
description: "How the code-conventions command installs the rule files into a project and updates them there: what it writes, the install record, how a re-run decides for each file, the subjects a project leaves out, its refusals and safety limits, how it is tested, and where it departs from the War Table's installer."
createdAt: 2026-12-22T00:04:41Z
updatedAt: 2026-12-22T07:23:02Z
---

# Installer

The conventions reach a project through one command, `bin/code-conventions`. A person clones this repository once and runs the command at the top of a project's Git work tree. It copies the [rule files](0005-rule-files.md) from `seed/` into the project's `.claude/`, together with a guide for the project, and records what it installed and from which version. Running it again is how a project is updated: a re-run brings the project up to the version of the clone it runs from, and leaves everything else alone.

The installer works at the project level only. It never writes to the home directory, to `~/.claude/` or anywhere else outside the project, apart from the temporary folder that the generator's check makes and removes ([D0031](../decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files)). It installs for Claude Code only: not as a Claude Code plugin or skills, and nothing for other tools, such as `AGENTS.md` or other agents' rule files. It updates an installed file by writing through it, not by replacing it, so a hard link to that file made outside the project changes with it, and a copy that fails half way leaves a partial file, which the next run reports as edited. It is a trimmed copy of the Claude War Table's installer, `bin/war-table` at release `v1.0.2`, credited in its header ([D0036](../decisions/2026-12-21.md#d0036-installer-details)). It keeps that script's command form, refusals, safety limits, plan, `--dry-run`, record and re-run decisions, and [Departures from the War Table's installer](#departures-from-the-war-tables-installer) lists what differs. A fix to one copy has to be carried to the other by hand.

## The command

The command takes these forms, and no other flag:

- `bin/code-conventions [--dry-run] [--without <subject>]... [--with <subject>]... [<project>]` installs or updates the conventions in `<project>`, which defaults to the current folder. With `--dry-run`, it prints the plan, asks nothing and writes nothing. `--without` leaves a subject out and `--with` brings one back, each as often as needed, as [Leaving a subject out](#leaving-a-subject-out) describes.
- `bin/code-conventions --help` prints the usage.

It exits with 0 on success, 1 when it refuses or fails, and 2 for a usage error. There is no command to remove the conventions: removal is by hand, as [Removal](#removal) describes.

The command is a POSIX `sh` script that needs only Git and standard tools, such as `cp`, `cmp`, `sed`, `awk`, `find`, `sort` and `readlink`. Because macOS's `/bin/sh` is Bash in POSIX mode and accepts constructs that a stricter shell rejects, it is also tested under `dash`. It may be reached through a symbolic link on the PATH, so it follows the links to its own file and takes the clone as the folder above `bin/`. It installs the version that clone holds, fetches nothing and makes no network request. `.gitattributes` keeps it at Unix line endings in every checkout of the clone, like the scripts in `scripts/`, because a shell cannot run a script whose lines end in a carriage return. It keeps `seed/` at Unix line endings too, so that every clone ships the same bytes. In a clone whose Git converts line endings, the installer would otherwise copy files with carriage returns into a project and record their hashes, every other checkout of that project would then see each installed file as edited, and the generator's check, which ignores carriage returns, would not notice. A clone checked out before the attribute existed keeps its carriage returns after a pull, so the installer refuses a seed that holds one, as [A stale seed is refused](#a-stale-seed-is-refused) describes.

The project is resolved to a physical path. The command refuses, with a message and exit status 1, a path that is not a folder, a folder that is not the top level of a Git work tree, the root folder `/`, and the home directory, also when it is reached through a symbolic link. It also refuses the clone it runs from, which is what a run from the clone's top folder with no project would install into, because this repository does not install the conventions on itself ([D0036](../decisions/2026-12-21.md#d0036-installer-details)). It does not refuse a Git worktree of that clone or another clone of this repository, which [CLAUDE.md](../../CLAUDE.md) tells agents never to install into. Such a run would also leave the clone with untracked files, so that every later install from it recorded its version as `-dirty`. Requiring Git means that every change the installer makes shows up in `git status`, where it can be reviewed, committed or undone.

## What it writes

The list of what is written, and where, comes only from the clone. `seed/` mirrors the project's `.claude/`, so each file is copied from `seed/<path>` to `.claude/<path>`. The installer copies only `seed/rules/code-conventions/` and the guide, never anything else of `seed/`, so that nothing reaches a project that the table does not name. The generator's check covers the rules folder, and the guide is written by hand and reviewed like any other file.

| Path in the project | Source in the clone | Kind |
| --- | --- | --- |
| `.claude/rules/code-conventions/<subject>/<topic>.md` | `seed/rules/code-conventions/<subject>/<topic>.md`, generated | Owned |
| `.claude/rules/code-conventions/overview.md`, the pointer rule | `seed/rules/code-conventions/overview.md`, generated | Owned |
| `.claude/code-conventions/README.md`, the guide | `seed/code-conventions/README.md`, written by hand | Owned |
| `.claude/code-conventions/installed.txt` | generated at install | The record |

Every file it installs is owned: it is copied as it is and updated on every run. Unlike the War Table's seeds, nothing is written once and left to the project, because a rule that was never updated would go stale as the conventions change. The folder keeps the name `seed/` all the same ([D0031](../decisions/2026-12-21.md#d0031-install-the-conventions-as-rule-files)). The guide tells the project's people and agents what was installed, how to update it, how to leave a subject out, how to depart from a convention, how to remove it, the remedy for converted line endings, and to leave both installed folders out of the project's Markdown lint. It sits outside `.claude/rules/`, so it loads into no session.

Rules load by themselves, so the installer writes no entry point and suggests no line for `CLAUDE.md` or `AGENTS.md`. It never writes a settings file, a hook or a permission rule, and it never touches anything outside its two folders, such as the War Table's `.claude/rules/documentation.md`, `.claude/agents/` and `.claude/war-table/`. So the two installers can run in the same project in either order.

### A stale seed is refused

Before it plans anything, the installer runs `scripts/build-seed.sh --check` in its clone and stops, writing nothing, when the check fails ([D0032](../decisions/2026-12-21.md#d0032-generate-the-rule-files-into-a-committed-seed)). It prints the generator's own messages. So a seed that is not what the generator would write, or sources the generator finds not valid, never reach a project. `--dry-run` stops in the same way.

Then it lists the files under `seed/rules/code-conventions/`, which it reads one name per line. So before it reads the list, it stops when any of `seed/`, `seed/rules/`, `seed/rules/code-conventions/` or `seed/code-conventions/` is a symbolic link, or when anything under the rules folder is a symbolic link, is not a regular file or folder, or has a name with a character other than letters, digits, `.`, `_` and `-`. A name holding a newline could otherwise name another path. These guards repeat some of the generator's, so that the installer does not rely on another script for its own safety. It also stops when the name of a subject folder there, which a project can name on the command line and in its record, does not start with a letter or a digit. The guide must be a regular file too. Last, it stops, writing nothing, when any file it ships, a rule file or the guide, holds a carriage return, and names the first such file. The generator's check ignores carriage returns on purpose, but the installer copies the seed's bytes and records their hashes. A clone checked out with Windows line endings before `.gitattributes` kept `seed/` at Unix line endings keeps those files after a pull, because Git does not rewrite a file it sees as unchanged. The message therefore says to check the seed out again in the clone with `git rm -r -q --cached -- seed && git checkout HEAD -- seed`, which writes every file of the seed anew under the new attribute. `--dry-run` stops in the same way.

## The record

The record, `.claude/code-conventions/installed.txt`, is plain text that a person can read and a `sh` script can parse with standard tools. It has the War Table's form without `seed` lines, and with `without` lines added. The following is a shortened example.

```text
# The code conventions' install record, written by code-conventions from
# github.com/stimothy/code-conventions. Do not edit it.
# version and commit name the version of the conventions installed. Each
# without line is a subject the project leaves out. Each owned line is a file
# code-conventions owns, with the git hash of the content it installed.
version v0.18.0
commit 0123456789abcdef0123456789abcdef01234567
without databases
owned 3b18e512dba79e4c8300dd08aeb37f8e728b8dad .claude/code-conventions/README.md
owned c217e2aa6ebc3a89f916abbb368b25738233478a .claude/rules/code-conventions/general/architecture.md
```

- Lines starting with `#` are comments. The header names the repository, because the folder names alone do not lead to it ([D0037](../decisions/2026-12-21.md#d0037-names-of-the-installer-and-its-folders)).
- `version` and `commit` come first, as [Updating and the recorded version](#updating-and-the-recorded-version) describes.
- Each `without` line names a subject the project leaves out, in order of name ([D0034](../decisions/2026-12-21.md#d0034-a-project-leaves-subjects-out)). A record that leaves nothing out has none.
- Each `owned` line holds the Git hash of the content the installer wrote, a space and the path, in order of path. The hash comes from `git hash-object --no-filters`, computed in the project's repository, so no filter of the project's runs. Where both files are at hand, the installer compares their bytes with `cmp` instead.

The record is committed in the project. It holds no time of the run, and the installer rewrites it only when its content differs, so running the same version twice leaves `git status` clean. A run that changes only the version rewrites only the record's first lines. The installer saves the record whole, by writing the new one beside it as `installed.txt.tmp`, created anew for each save, and moving it over the old one, so a failed save leaves the old record.

The record is the boundary for updates and deletions, so the installer validates it before using it for anything. Every line must have one of the forms above. Every path must be relative, must hold no `.` or `..` component, and must use only letters, digits, `.`, `_`, `-` and `/`. An owned path must lie under `.claude/rules/code-conventions/`, matched with its trailing slash, or be the guide's path. So a tampered record cannot make the installer write or delete anything else, the record itself is never owned, and a project's own file beside the folder, such as `.claude/rules/code-conventions-local.md`, is never taken for an installed one. An owned path that differs from a file this version ships only by case is refused, because on a file system that ignores case it would name that file. A path listed twice is refused, and so is a hash that is not 40 or 64 hexadecimal digits. A `without` line must name a plain subject: letters, digits, `.`, `_` and `-`, starting with a letter or a digit. It must not name `general`, and it must not name a subject twice. A `without` line for a subject this version does not ship is valid, because a subject only ever leaves out the files below its own folder, so such a line leaves nothing out. If the record fails, the run stops with an error before anything is written or deleted. An older installer refuses a record with a line it does not know, such as one a newer version adds, because refusing is the safe side, and its message says to update the clone and run it again ([D0039](../decisions/2026-12-22.md#d0039-details-of-the-installer)).

In a project whose Git converts line endings when it checks files out, the record and the installed files arrive with carriage returns. The installer then refuses the record and would see every installed file as edited. Its message names the remedy, which the guide repeats: stop Git converting the files under `.claude/`, usually with the line `.claude/** -text` in the project's `.gitattributes`, commit, or save outside the two installed folders, any change made in them that should be kept, check those two folders out again with `git rm -r -q --cached -- .claude/rules/code-conventions .claude/code-conventions && git checkout HEAD -- .claude/rules/code-conventions .claude/code-conventions`, and run the installer again. A plain `git checkout` of the folders is not enough, because Git rewrites only the files it sees as changed and leaves the others with their carriage returns. Removing the folders from the index first makes it write every file again, and it touches nothing outside the two folders, neither the project's own files nor an untracked file in them.

## How a re-run decides

On each run, the installer decides for each file this run installs as the following diagram shows. A file is "as installed" when its hash matches the one in the record.

```mermaid
flowchart TD
    start(["Installer: takes the next file this run installs"])
    exists{"Installer: does the project have the file?"}
    regular{"Installer: is it a regular file?"}
    same{"Installer: is it byte-identical to what it would write?"}
    owned{"Installer: does its hash match the record?"}
    write["Installer: writes it and records its hash"]
    adopt["Installer: records it"]
    leave["Installer: keeps it and reports it"]
    ask{"Person: overwrite it?"}
    start --> exists
    exists -->|"no"| write
    exists -->|"yes"| regular
    regular -->|"no, such as a link"| leave
    regular -->|"yes"| same
    same -->|"yes"| adopt
    same -->|"no"| owned
    owned -->|"yes"| write
    owned -->|"no: edited, or never installed"| ask
    ask -->|"yes"| write
    ask -->|"no, or no terminal to ask on"| leave
```

- **A file as installed** is overwritten with this version. One that is already identical is not rewritten.
- **An identical file** that is missing from the record, or recorded with an older hash, is adopted into the record without asking, because nothing is lost.
- **A file the project edited, or one at an installed path that the installer never wrote**, is kept unless the person says to overwrite it. The installer asks only when both its input and its output are a terminal. With none, such as when an agent runs it, it keeps the file. It reports every kept file with the path of this version's copy, so the person can compare them. The record keeps the old hash of a kept file, or no line for one it never installed, so the next run asks again. A project that departs from a convention writes a rule file of its own outside the installed folder instead, which names the convention it changes, as the guide says ([D0036](../decisions/2026-12-21.md#d0036-installer-details)).
- **A file the record owns that this run does not install**, such as the rule file of a convention that was removed or of a subject that is left out, is deleted only when it is as installed, is a regular file, and Git tracks it, so that anything the installer deletes without asking can be restored from Git. A file counts as tracked when its path is in the project's Git index. Otherwise the file is kept and reported, and the record keeps its line, so it is reported on every run until the person deletes it, or, for a file Git does not track, until Git tracks it and a run deletes it. When a deletion leaves a folder empty, such as the folder of a subject that was removed, the installer removes that folder too.
- **A file in the two installed folders that this run does not install and the record does not own**, such as one this version does not ship or one of a subject left out, is left as it is and reported, apart from the record and its temporary file. A Markdown file under `.claude/rules/code-conventions/` loads as a rule like the installed ones, so the report says to move a rule of the project's own out of that folder. An entry whose name holds a character other than letters, digits, `.`, `_` and `-` is never read by name: the installer counts it once, neither reads nor reports anything below it, and prints the `find` command that lists such entries.
- **A lost record** means the installer cannot tell what it installed. Every file is then adopted when identical, and kept when not.

### A folder copied by hand

Before the installer existed, the [README](../../README.md) told people to copy `seed/rules/code-conventions/` into a project by hand. A first run on such a folder finds no record and applies the rules above. Each copied file that is identical to the version installed is adopted, each one that differs, such as a copy of an older version, is kept and reported, and each file of the copy that this version no longer ships is left and reported. The guide is written. Nothing of the copy is overwritten or deleted without a person saying so on a terminal. The guide therefore says that the simplest way to start clean is to save any change made to the folder, delete it, and then run the installer.

## Leaving a subject out

A project leaves a subject of the conventions out with `--without <subject>`, and brings it back with `--with <subject>` ([D0034](../decisions/2026-12-21.md#d0034-a-project-leaves-subjects-out)). A subject is a folder of `seed/rules/code-conventions/`, such as `databases` or `web-apps`, and its files are the files below that folder. The pointer rule, `overview.md`, lies beside the subject folders and belongs to no subject, and neither does the guide, so both are always installed. `general` cannot be left out, and the generator relies on that: a convention may link into `general` from any subject, but into no other subject than its own, so leaving a subject out never breaks a link.

- **The choice is recorded.** The record keeps one `without` line for each subject left out: those its last record leaves out and those given to `--without`, less those given to `--with`. So a plain re-run keeps the choice, and `--with` undoes it. `--with` for a subject that is not left out changes nothing.
- **A subject left out is not installed.** Its files that an earlier run installed are decided as files this version no longer ships, as [How a re-run decides](#how-a-re-run-decides) describes: each one is deleted only when it is as installed, is a regular file, and Git tracks it, and is otherwise kept, reported and left in the record. The plan says that its subject is left out. A file of such a subject that the record does not own is left and reported.
- **The plan shows the choice.** It has a line for each subject left out, saying whether it is left out from now on or as before, and a line for each subject brought back. `--dry-run` shows the same and writes nothing, the record included.
- **A new subject is announced.** When the run installs a subject that the last record neither owns a file of nor leaves out, the plan names it as new, gives for each of its rules either that it loads always, because it has no `paths` front matter, or the globs it loads for, and prints the `--without <subject>` that leaves it out. A new subject is installed by default, so a subject that a later version adds reaches every project and shows as an announced extra rule. A first install has no record, so it announces every subject but `general`, which cannot be left out: that is where a person chooses the subjects, and `--dry-run` shows the choice before anything is written.
- **A subject the clone does not have** stays left out when the record names it. The plan reports it, and the record keeps it, so a subject removed or renamed upstream, or a clone on an older version, neither stops the run nor undoes the choice. Only the record can name such a subject: on the command line, it is refused.

The command refuses, as a usage error with exit status 2 and before anything is written, `--without general`, a subject given to both `--without` and `--with` in one run, a subject that is not a plain name, `--without` or `--with` with no subject after it, and a subject the clone does not have, for which its message lists the clone's subjects. `--dry-run` refuses the same.

Subjects can depend on each other, such as a project in TypeScript on a `javascript` subject, so the guide warns a project to leave a subject out only when none of its code needs it.

A `without` line is new in this version of the record. An installer released before it refuses a record that holds one, with the message that says to update the clone ([D0039](../decisions/2026-12-22.md#d0039-details-of-the-installer)). So once a project leaves a subject out, every clone that updates it must be at this version or later. The guide says so.

## Updating and the recorded version

To update a project, a person runs `git pull` in the clone and runs the installer again in the project. Every labeled merge to `master` publishes a release, as [Releases](0004-releases.md) describes, so the tip of `master` is normally the latest release. A person who wants a fixed version checks out a release tag in the clone instead.

The record's first lines name the version installed:

- `version` holds the clone's `git describe --tags --always`, which is the release tag, or the tag with the commits since it, followed by `-dirty` when `git status` in the clone shows any change, including untracked files.
- `commit` holds the full commit the clone is on.
- Both are `unknown` when the clone is not a Git checkout of its own, or when either holds a character other than letters, digits, `.`, `_`, `+` and `-`.

## Safety

The installer writes into other projects on the Commander's machine, so it holds to these limits.

- **It must know the home directory.** `HOME` must be set to the absolute path of an existing folder, or the run stops, so that the refusal of the home directory can never be skipped.
- **It writes only into real folders of its own.** Before it reads, writes or deletes anything in the project, it stops when any of `.claude`, `.claude/rules`, `.claude/rules/code-conventions` or `.claude/code-conventions` is a symbolic link, wherever it leads. It also stops when any folder on the way to a path it ships, a path of a subject left out included, to a path the record owns, or to the record, is a symbolic link or is not a folder. Each file it will write or delete must be a regular file or missing, never a symbolic link. One path that fails stops the whole run before anything is written. A symbolic link at an installed path is kept and reported, so the installer never writes through a link, and it never deletes one.
- **It checks again before it writes.** After any question it asks, and before it writes or deletes anything, it makes the plan again and stops, with nothing written or deleted, unless the project is still as it was when it printed the plan. A file it means to create must still be missing then.
- **It writes only the files the clone ships**, at the paths the clone gives, and the record.
- **It never overwrites a file it did not install, or that was edited since, without asking.** With no terminal to ask on, it keeps the file.
- **It deletes only files that are as installed and that Git tracks**, listed in a record it has validated.
- **It trusts the record.** Within its two folders, the installer overwrites or deletes what the record says it installed, when the file still matches. So a change to the record deserves the same review as a change to code, as the guide says.
- **It runs nothing from the project.** It runs the generator's check from its own clone, sources nothing, and treats every file in the project as data. The Git commands it runs in the project only read, turn off `core.fsmonitor` and hash with `--no-filters`, so the project's Git configuration cannot make them start a file system monitor or a clean filter. It unsets Git's environment variables such as `GIT_DIR`, so that Git looks only at the repositories named on its command line, and `GIT_ICASE_PATHSPECS`, so that the check that Git tracks a file cannot match another file whose name differs only in case.
- **It prints what it will do before it writes**, and `--dry-run` stops there. The plan has a line for every file the run writes, deletes, adopts, keeps or leaves, a line for every subject left out or brought back, the announcement of every new subject, and a count of the files already up to date. It does not show the rewrite of the record itself, so a dry run can say there is nothing to do where a real run still rewrites the record's version lines.

Running the installer on another project is work outside this repository, so this repository's agents run it on another project only when the Commander asks, as [CLAUDE.md](../../CLAUDE.md) says. The names of its folders are fixed once the first project installs, because the installer finds an earlier installation by the record's path ([D0037](../decisions/2026-12-21.md#d0037-names-of-the-installer-and-its-folders)).

## Removal

There is no `--remove` option ([D0036](../decisions/2026-12-21.md#d0036-installer-details)). Everything the installer owns is in two folders, so removing the conventions from a project means deleting `.claude/rules/code-conventions/` and `.claude/code-conventions/` and committing the change, as the guide says. A rule file of the project's own beside them, such as `.claude/rules/code-conventions-local.md`, is the project's to update or remove.

## Departures from the War Table's installer

The installer keeps the War Table's structure and most of its code. It departs where the content differs or where this repository's lessons ask for more:

- **No seeds and no entry points.** Everything it installs is owned, so it has no `seed` lines, no handled list and no install-time placeholder. It writes no `CLAUDE.md` or `AGENTS.md`, prints no lines to add to one and no line for a `README.md`, and has no warning about agent names or about an incomplete install.
- **No `--check`, and the clone is refused.** The War Table installs itself into its own clone and checks that copy. This repository does not install the conventions on itself ([D0036](../decisions/2026-12-21.md#d0036-installer-details)), so the installer refuses the clone it runs from as a project. The generator's check, which the installer runs, stands in for the War Table's check of its shipped files and of its own installed copies.
- **A stale seed is refused**, as [A stale seed is refused](#a-stale-seed-is-refused) describes.
- **Where the files come from.** The War Table copies owned files from fixed folders of its clone. This installer copies whatever lies under `seed/rules/code-conventions/`, at any depth, and the guide, so it first proves every name there plain.
- **No symbolic link on the way.** The War Table follows a `docs/` folder that is a link inside the project. Every path this installer handles lies under `.claude/`, and its subject folders are nested, so it refuses a symbolic link at any folder on the way to any path it reads, writes or deletes.
- **Files it never installed are reported.** The War Table looks only at the paths it ships. This installer also reports every other file in its two folders, because a Markdown file there loads as a rule.
- **An emptied folder is removed**, because a removed subject would otherwise leave an empty folder.
- **The record's validation** allows owned paths only under the rules folder and at the guide's path, and its header names this repository.
- **Subjects a project leaves out.** The War Table has no subjects. This installer records the subjects a project leaves out in `without` lines, and announces a subject the record does not know, as [Leaving a subject out](#leaving-a-subject-out) describes.
- **Removal** deletes two folders, where the War Table's guide deletes each file on an `owned` line.

The War Table's installer at that release has logged defects of its own, such as one about letter case on macOS and one about a leftover temporary record. They are in this copy too until a fix is carried over.

## How the installer is tested

`scripts/test-installer.sh` runs the installer against throwaway Git repositories and prints a pass or fail line for each case. It makes every repository under one temporary folder, sets `HOME` to a folder under it for the whole run, removes the folder at the end, and runs the installer with no terminal. Cases that need another version of the conventions copy the installer, the generator and the sources into a throwaway clone and change them there, then run the generator.

It covers a first install, a second run that changes nothing, an update after a convention changed, after one was removed and after a subject was removed, an adopted identical file, an edited installed file, a file the installer never wrote at an installed path and elsewhere in its folders, a project's own `.claude/rules/code-conventions-local.md`, a folder copied by hand before the first run, a stale seed and sources the generator finds not valid, an invalid and a tampered record, a record line from a newer version, each refusal and usage error, its own clone as the project, a project path that is missing or cannot be entered, a clone it will not install from, a run without Git on the PATH, symbolic links at each of its folders, at a subject folder, at a rule file, at a dropped file, at the record and at the temporary record, a file or folder where the other belongs, `--dry-run`, a project that also has the War Table's files, the recorded version and its `-dirty` mark, a copy of the clone inside another repository and a clone with no commit, a project path with a space reached through an absolute link to the installer, a relative link to it, the installer found on the PATH by a bare name under a shell that looks a script up there, such as macOS `sh` (under `dash`, which does not, that case is skipped), an unreadable record, an unreadable installed file or folder, a dropped file that is already gone, names it cannot show, a dropped file that Git does not track or ignores, `GIT_DIR` set to another repository, a project whose Git configuration names a file system monitor, `GIT_ICASE_PATHSPECS` set with a dropped file's upper-case sibling in the index, the seed's line endings in a checkout whose Git converts them, and a clone whose rule file or guide holds a carriage return. For subjects, it covers each refusal of `--without` and `--with`, with `--dry-run` too, a clone whose subject folder has a name that is not plain, tampered `without` lines, a `without` line for a subject the clone does not have, a subject left out on a first install and on a later run, with its files unchanged, edited, untracked or put back by hand, a symbolic link at the folder of a subject left out, `--with` bringing a subject back, a plain re-run keeping the choice, a subject given again or twice and subjects given out of order, each recorded once and in order, a subject left out that a later version removed, a carriage return in a seed file of a subject left out, the announcement of a new subject with its rules that load always and the globs of the others, also for a subject whose name starts another's, no announcement of a subject already installed or left out, and `--dry-run` for each. Each guard and decision of the installer was removed from it once, alone, and a case of its own was seen to fail without it, apart from these, which no case tests:

- the checks that act only when the project changes during a run: the second plan after a question and the check of it right before the writes, the check before writing that a new file is still missing, the creation of the temporary record with `set -C`, which fails rather than write into a file that appeared after the old one was removed, the checks of the record's paths right before it is saved, and the message any of these checks gives once files may have been written, which says that the record was not saved;
- what happens on a terminal: the question, the answer, and overwriting a file when the answer is yes;
- lines that no test run can reach: the fallbacks for a `git describe --always` that fails, for `readlink` failing on a link that leads to the installer, for an installer whose folder cannot be resolved to a physical path, for an installer in the root folder `/`, for a folder that Git names but that cannot be entered, for `awk` failing while it checks the record or reads the front matter of a rule, for a `mv` that fails to save the record, and for a folder that cannot be listed after a deletion, and the limit on links that lead to the installer;
- checks that another check repeats: the refusal of an absolute or an empty path in the record, which the refusal of `//` in a path repeats, as in the War Table's script, and the early return for a clone in no Git repository, which the check for its commit repeats;
- lines kept as they are in the War Table's script, so that the two stay alike, though another line repeats each: the check of the plan at the end of making it, which the check right before the writes repeats in every run that writes, the test that a file has a recorded hash before the two are compared, which the comparison repeats because a file's hash is never empty, and the `ask` action among those whose recorded hash goes into the new record, which no plan holds once the questions are answered;
- the settings that keep Git from starting a program, which are tested only for `git ls-files`, and `LC_ALL`.

It does not cover asking on a terminal, or a change to the project while the installer waits for an answer or between its plan and its writes, because it runs with no terminal. It does not cover a project whose Git converts line endings on checkout, apart from a record with carriage returns. Whether it runs on a file system that ignores case depends on the computer it runs on.

It runs under `sh` with `sh scripts/test-installer.sh`, and under `dash` with `CODE_CONVENTIONS_TEST_SHELL=dash dash scripts/test-installer.sh`. The `generator and installer` job, which is not required, also runs it on every pull request on GitHub's Ubuntu runner, whose `sh` is `dash` ([D0041](../decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer)). [Pull request checks](0003-pull-request-checks.md#checks-that-are-not-required) describes the job.

## What this rests on

The layout depends on what Claude Code does with a project's files today, and it may change.

- Every Markdown file under `.claude/rules/`, at any depth, loads as a rule, by its `paths` front matter or always.
- A symbolic link in `.claude/rules/` that leads outside the working folder is treated as an external import: it needs approval, and even then only rules without `paths` load. So the installer copies the rule files into the project, and does not link them to the clone.
- `.claude/code-conventions/` is not among the folders Claude Code reads, so the guide and the record load into no session.
- The rule files are written for this repository's Markdown lint settings, which turn off the line-length rule. A project that lints `.claude/` with default settings sees failures in files it does not own, the guide among them, so the guide says to leave both installed folders, `.claude/rules/code-conventions/` and `.claude/code-conventions/`, out of the project's lint run.

The sources are [Claude Code: memory](https://code.claude.com/docs/en/memory#organize-rules-with-clauderules) and [the `.claude` directory](https://code.claude.com/docs/en/claude-directory).
