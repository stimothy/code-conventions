# Backlog

This file is the log of open defects and gaps, for humans and AI agents alike.
A defect (`B`) is something that does not work as intended. A gap (`G`) is something missing that is needed.
Each item's details live in its own file in [backlog/](backlog/).
Only open items are listed here. When an item is fixed, or will not be fixed, its row and file are removed.
The ID cell of each row links to that item's file.
This log can be read by anyone who can read the project, so an undisclosed security vulnerability never goes here: it is reported to the Commander privately.
How the backlog is written and indexed is defined in [.claude/rules/documentation.md](../.claude/rules/documentation.md).

## Priorities

An item's priority reflects how important it is and how much it affects the project or its users, and the priorities are explained in [the backlog priorities](../.claude/war-table/README.md#backlog-priorities).

## Defects

| ID | Area | Defect | Priority | Found By | Created At |
| --- | --- | --- | --- | --- | --- |
| [B0001](backlog/B0001-link-check-does-not-follow-fences-in-list-items.md) | Installer | The link check of the generator follows code fences only at the top level of a file, so inside a list item or a quote it can skip a real link or fail on an example link. | C4 | Proofmaster | 2026-12-22T00:38:21Z |
| [B0005](backlog/B0005-name-that-differs-only-by-case-taken-for-an-installed-path.md) | Installer | On a file system that ignores letter case, the installer takes a file or folder whose name differs only by case from an installed path for that path, and its plan lists the same file once to update and once to leave. | C4 | Assayer | 2026-12-22T07:29:32Z |
| [B0006](backlog/B0006-failing-removal-ends-the-run-without-the-installers-message.md) | Installer | When the removal of a file or folder fails, the installer's run ends with only the message of `rm` or `rmdir`, and does not say that files before it may have been written and that the record was not saved. | C4 | Assayer | 2026-12-22T07:29:32Z |
| [B0007](backlog/B0007-temporary-record-that-appears-during-a-run-is-deleted.md) | Installer | If a file appears at the path of the temporary record between the installer's removal of an old one and its creation of the new one, the creation fails and the installer then deletes that file, which the run did not make. | C4 | Assayer | 2026-12-22T07:29:32Z |
| [B0008](backlog/B0008-installers-test-cannot-run-under-bash.md) | Installer | The installer's test fails when it is run under `bash`, because the search path it builds for the cases without Git leaves `bash` out. | C4 | Forgemaster | 2026-12-22T07:29:32Z |
| [B0009](backlog/B0009-seed-check-passes-a-seed-that-the-installer-refuses.md) | Installer | `scripts/build-seed.sh --check` passes seeds that the installer refuses: one that holds carriage returns, a subject whose name starts with `_` or `-`, a subject named `overview.md.tmp`, and a guide that is a symbolic link. | C3 | Raider | 2026-12-22T07:29:32Z |
| [B0010](backlog/B0010-rule-files-says-leaving-a-subject-out-is-still-to-come.md) | Rule files | The design doc of the rule files says that a later change to the installer is to offer leaving the database subject out, but the installer's `--without` option already does. | C4 | Proofmaster | 2026-12-22T08:32:23Z |
| [B0011](backlog/B0011-guide-promises-that-a-projects-own-tmp-file-is-kept.md) | Installer | The guide and the installer's design doc say that only the temporary files of an interrupted run are removed, but the installer removes any file at exactly such a path, whoever wrote it. | C4 | Proofmaster | 2026-12-22T08:32:23Z |
| [B0012](backlog/B0012-wrong-advice-when-the-seed-check-cannot-run.md) | Installer | When the generator's check fails for a reason in the environment, the installer still says that the seed is stale and should be regenerated. | C4 | Raider | 2026-12-22T08:32:23Z |
| [B0013](backlog/B0013-inaccuracies-in-the-installers-design-doc.md) | Installer | The installer's design doc leaves out that an update drops access control lists and extended attributes, says that creating a temporary file never goes through a symbolic link, and speaks of four fixes without saying which. | C4 | Proofmaster | 2026-12-22T08:32:23Z |

## Gaps

| ID | Area | Gap | Priority | Found By | Created At |
| --- | --- | --- | --- | --- | --- |
| [G0004](backlog/G0004-kinds-of-members-and-import-order-in-file-layout.md) | Conventions | File layout has no place for several kinds of members, and does not say what imports are sorted by. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0008](backlog/G0008-topics-with-no-convention.md) | Conventions | Four topics that a shared set of code conventions normally covers have no convention: error handling, secrets and configuration, formatting and linting, and naming style with file names. | C3 | Proofmaster | 2026-12-21T22:07:21Z |
| [G0010](backlog/G0010-subjects-that-depend-on-each-other.md) | Conventions | Nothing tells a project which subjects of the conventions depend on each other, so a project can leave out a subject whose rules apply to it. | C4 | Proofmaster | 2026-12-21T22:18:32Z |
| [G0011](backlog/G0011-generator-untested-on-linux.md) | Installer | The generator, the installer and their tests run in CI on GitHub's Ubuntu runner, under its `sh`, which is `dash`, with its one `awk` and GNU `find`. They are not tested with both `mawk` and `gawk`, with BusyBox, with `bash` as `sh` on Linux, or on other systems. | C3 | Assayer | 2026-12-21T23:46:43Z |
| [G0013](backlog/G0013-no-tool-removes-each-guard.md) | Installer | Removing each guard of a script to see a test fail is done by hand, and nothing checks that it was done. | C4 | Forgemaster | 2026-12-22T02:33:57Z |
| [G0014](backlog/G0014-no-way-to-drop-a-without-line-for-a-removed-subject.md) | Installer | Once a subject that a project leaves out is removed upstream, only editing the install record removes its `without` line. | C4 | Forgemaster | 2026-12-22T03:51:18Z |
| [G0015](backlog/G0015-web-app-scope-lines-reach-past-their-openings.md) | Rule files | Three scope lines load a web-app rule for files that the convention's opening does not cover: Components for every `.html` file and every `components` folder, and web-app Testing for backend tests of JavaScript and TypeScript and for component files that are not tests. | C4 | Proofmaster | 2026-12-22T07:35:40Z |
| [G0016](backlog/G0016-no-way-in-for-a-topic-where-a-language-can-neither-hide-nor-re-export.md) | Conventions | Architecture gives a topic no way to expose its way in where a language can neither hide a file or symbol from another topic nor re-export from one entry file, as in PHP, in C# inside one assembly and in Rails. | C4 | Proofmaster | 2026-12-22T07:51:12Z |
| [G0017](backlog/G0017-orm-entities-that-are-not-typed-objects-and-lazy-loading.md) | Conventions | The conventions do not say what holds for an ORM entity that declares no typed properties, such as an Eloquent model, or whether reading a lazily loaded relation outside the repository layer counts as calling the data layer. | C4 | Proofmaster | 2026-12-22T07:51:12Z |
| [G0018](backlog/G0018-other-ways-to-silence-the-type-checker.md) | Conventions | The rule against turning the type checker off does not cover a cast to a specific type that silences an error, or lowering the checker's own settings. | C4 | Proofmaster | 2026-12-22T07:51:12Z |
| [G0019](backlog/G0019-size-of-the-always-loaded-rules-is-kept-by-hand.md) | Rule files | The design doc of the rule files states the size of the rules that load in every session, and nothing keeps that figure true when a convention that loads always changes. | C4 | Quartermaster | 2026-12-22T07:51:12Z |
| [G0020](backlog/G0020-rows-filled-into-a-class-by-a-layer-that-maps-no-tables.md) | Conventions | The conventions do not say whether a row that a layer such as PDO fills into a class the project declares, as with `PDO::FETCH_CLASS`, counts as checked, and the definition of such a layer in Queries suggests that it cannot fill a class at all. | C4 | Proofmaster | 2026-12-22T08:09:42Z |
| [G0021](backlog/G0021-generator-guards-with-no-test-case.md) | Rule files | Five guards and parsing rules of `scripts/build-seed.sh` can be removed without any test failing, and the design doc of the rule files does not name them as untested, which the rule in `CLAUDE.md` asks. | C4 | Assayer | 2026-12-22T08:32:23Z |
| [G0022](backlog/G0022-unwritable-file-is-found-only-after-writing-starts.md) | Installer | The installer finds a file or folder that it cannot write only when it writes, so the run stops part way through. | C4 | Raider | 2026-12-22T08:32:23Z |
