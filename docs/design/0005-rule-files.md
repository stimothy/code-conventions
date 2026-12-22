---
id: "0005"
title: Rule files
description: "How the conventions become Claude Code rule files in a committed seed/: the scope list and where each convention loads, the generator and its check, and what keeps the seed current."
createdAt: 2026-12-21T22:41:14Z
updatedAt: 2026-12-22T18:42:02Z
---

# Rule files

The conventions are meant to reach other projects as [Claude Code rule files](https://code.claude.com/docs/en/memory#organize-rules-with-clauderules), so that the agents working there follow them. A rule file is a Markdown file in a project's `.claude/rules/`. Claude Code loads one without front matter in every session, and one with `paths` front matter only when a file that matches one of its globs is read or edited. A rule is guidance, not enforcement.

`conventions/` stays the only place a convention is written. A generator, `scripts/build-seed.sh`, turns each convention into a rule file in `seed/rules/code-conventions/`, which is committed. `seed/` mirrors what lands in a project's `.claude/`, so `seed/rules/code-conventions/` becomes the project's `.claude/rules/code-conventions/`. The [installer](0006-installer.md), `bin/code-conventions`, copies it there together with a guide for the project, and records what it installed.

The diagram shows the path of one convention into the seed.

```mermaid
flowchart LR
    convention["Author writes conventions/subject/topic.md"] --> generator["Generator adds the front matter"]
    scopes["Author adds its line to seed-sources/scopes.txt"] --> generator
    generator --> seed["Generator writes seed/rules/code-conventions/subject/topic.md"]
    seed --> commit["Author commits seed/ with the convention"]
```

## The seed

The generator writes one rule file for each convention, at `seed/rules/code-conventions/<subject>/<topic>.md`, with the subject folders and file names of `conventions/`. A rule file holds its convention's text unchanged, except that a carriage return at the end of a line is removed, so that it has Unix line endings. When the convention loads by path, the generator puts `paths` front matter in front of it, as a YAML list of quoted globs followed by a blank line, and adds nothing else. `paths` is the only front matter field Claude Code reads, and front matter that does not parse makes the rule load as if it had no `paths`, so front matter in this form that failed to parse would make a scoped rule load in every session. When the convention loads always, the rule file is identical to the convention in a checkout with Unix line endings. `conventions/README.md` is the guide to the conventions, not a convention, and is not copied.

Beside the subject folders lies the pointer rule, `seed/rules/code-conventions/overview.md`. It is not a convention, and it loads always. It says that the conventions in the folder load when a matching file is read, and that an agent that writes or reviews code without having seen them reads them first. It names no files, so that it never needs to change when a convention is added. It is written by hand in `seed-sources/overview.md`, and the generator copies it unchanged in the same way, so that everything under `seed/rules/` is generated and the check covers the pointer rule too.

`seed/rules/` is never edited by hand: an edit there is lost on the next run, and the check reports it. `.gitattributes` marks `seed/rules/**` as generated, so that GitHub collapses the second copy of a convention in a diff. The seed was chosen over generating the files at install time because it keeps a `seed/` folder that is copied over, because a pull request shows the front matter and globs that a project will get, and because it can still become generation at install time later without moving any installed file ([D0032](../decisions/2026-12-21.md#d0032-generate-the-rule-files-into-a-committed-seed)). A seed written by hand was turned down because nothing but a reviewer's eye would keep two hand-written copies of the conventions, then about 48,000 characters, equal. Its cost is a second copy of every convention, which every edit to a convention shows twice.

The names `seed/rules/code-conventions/` and `.claude/rules/code-conventions/` are fixed once the first project installs, because the installer finds an earlier installation by them ([D0037](../decisions/2026-12-21.md#d0037-names-of-the-installer-and-its-folders)). This repository does not install the conventions on itself ([D0036](../decisions/2026-12-21.md#d0036-installer-details)).

## The scope list

[seed-sources/scopes.txt](../../seed-sources/scopes.txt) gives each convention its scope. It is plain text, read line by line:

- A blank line, or one that starts with `#`, is ignored.
- `define <name> <glob>...` names a list of globs once, such as the shared list of source files, `source-files`.
- `<subject>/<topic>.md always` makes the convention load in every session, with no front matter.
- `<subject>/<topic>.md <glob>...` makes it load when a file that matches one of the globs is read or edited. A glob written as `@<name>` stands for every glob of that definition, in order.

The fields of a line are separated by spaces, not commas, because a brace glob such as `**/*.{ts,tsx}` holds commas. Every convention has exactly one line. The pointer rule has none, because it always loads. A glob is relative to the project's root, and holds only letters, digits and the characters `. _ - / * { } ,`, which is all a glob of this list needs and keeps the quoted YAML simple. The globs of a line become the items of the `paths` list in the order they are written. Claude Code's globs have no negation, and it expands braces only up to 1,000 patterns per rule.

## Where each convention loads

Each convention loads in one of three ways, decided rule by rule and not by its folder ([D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention)):

- **Always**, when an agent that never opens a source file would still need it, or when the choice it governs is made before the file it lands in exists: structure, placement, names, the order of work, which tests to write, and a failed check.
- **For source files**, when it governs how code is written inside a file. These conventions share one list of source-file extensions, which the scope list defines once as `source-files`.
- **For one kind of file**, when it governs that kind, such as stylesheets.

| Convention | Loads | Globs |
| --- | --- | --- |
| `general/architecture.md` | Always | |
| `general/configuration.md` | Always | |
| `general/design-principles.md` | Always | |
| `general/directories.md` | Always | |
| `general/formatting-and-linting.md` | Always | |
| `general/frameworks.md` | Always | |
| `general/naming.md` | Always | |
| `general/testing.md` | Always | |
| The pointer rule, `overview.md` | Always | |
| `general/data-objects.md` | For source files | `source-files` |
| `general/docblocks.md` | For source files | `source-files` |
| `general/error-handling.md` | For source files | `source-files` |
| `general/file-layout.md` | For source files | `source-files` |
| `general/types.md` | For source files | `source-files` |
| `general/test-structure.md` | For source files | `source-files` |
| `databases/queries.md` | For source files | `source-files` |
| `web-apps/components.md` | For one kind of file | Component files, files in a `components` folder, and HTML |
| `web-apps/testing.md` | For one kind of file | Test files of JavaScript and TypeScript, `__tests__` folders, component files, Cypress files and folders, `playwright` folders, and the folders of browser tests in Rails, RSpec and Laravel Dusk |
| `web-apps/theming.md` | For one kind of file | Stylesheets, component files, theme files and folders, the Tailwind configuration, HTML, and server-side templates |

The scope list holds the exact globs. Every glob starts with `**/`, so it matches in the packages of a monorepo as well as at the root. The rules that load always come to about 39,500 characters, roughly 9,500 tokens, in every session.

The working rules of testing load always, because which tests to write is decided before a test file exists. Configuration loads always, because a secret lands in files outside the list of source files, such as `.env`, YAML and workflow files, and because reading the configuration in one place is a choice of placement. The structure of a test loads for every source file and not for test files only, because an agent working test-first writes a new test file before a rule scoped to test files could arrive, and because some languages keep tests inside source files. The database convention loads for every source file, because a query can be written in any of them, including the controllers it is meant to keep queries out of. A project without a database leaves that subject out with `--without databases`, as the [installer](0006-installer.md#leaving-a-subject-out) describes ([D0034](../decisions/2026-12-21.md#d0034-a-project-leaves-subjects-out)). Theming also loads for the templates of a web app rendered on the server, such as Blade, Razor, ERB, Twig, Jinja and Handlebars, because its light, dark and color-blind themes hold in every web app ([D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names)). Components does not, because it holds only in React, Angular and similar frameworks. Web-app Testing does not either, because it holds for tests that render the DOM, and a template is not a test.

A scope is cheap to change: one line of the scope list, a regenerated seed and a release. That is the remedy if, in practice, the rules that load always cost too much context or agents follow the rules less well than they should. A change that alters only where a convention loads is a `fix:` with `release:patch`, and a scope never reaches further than the convention's opening sentences say it covers ([D0035](../decisions/2026-12-21.md#d0035-release-label-of-a-scope-change)).

### Why the pointer rule loads always

A rule with `paths` loads when Claude uses the Read, Write or Edit tool on a matching file, or views one with a single-file Bash read such as `cat`. It does not load when Claude changes a file with a shell command such as `sed -i`, and Claude Code's documentation does not say whether a rule triggered by a Write reaches Claude before or after that write. GitHub issues have also reported path-scoped rules that did not load on a Write ([#23478](https://github.com/anthropics/claude-code/issues/23478)), in some forms of front matter ([#17204](https://github.com/anthropics/claude-code/issues/17204)), or at all ([#16853](https://github.com/anthropics/claude-code/issues/16853), [#22170](https://github.com/anthropics/claude-code/issues/22170)). These reports are against older versions, and the current documentation describes the behavior above.

A rule that loads by path can be silently absent: for a language missing from the shared list, for a file with no extension, for a change seen only as a diff, for the first file of a new project, for an edit made by a shell command, and after a conversation is compacted. A project cannot add globs to an installed rule. The pointer rule, which loads in every session, tells an agent in any of these cases to read the conventions it has not seen.

### Known misses and facts not confirmed

Four misses are known and accepted:

- React written in `.js` files outside a `components` folder does not load the web-app rules, because `**/*.js` would load them in every backend JavaScript project.
- A server-side template whose extension does not set it apart, such as a plain `.php`, `.tmpl`, `.erb`, `.eex`, `.j2`, `.jinja` or `.mustache` file, does not load Theming, because those extensions also name code and files that are not pages. ERB, EEx and Jinja templates load it when their names end in `.html` followed by the template's extension, such as `*.html.erb`, `*.html.eex` or `*.html.j2`.
- Outside the `.test` and `.spec` files of JavaScript and TypeScript and `__tests__` folders, which load it whatever they render, a test that renders the DOM loads web-app Testing only where its name sets it apart from a test that renders none. A folder such as `e2e` or a file such as `*.e2e.ts` often holds a backend's tests of its API, and a test in a browser written in another language, such as with Selenium in a `test_*.py` or `*Test.java` file, is named like every other test of that language. A glob for these would load the rule for tests that render no DOM, further than its opening says it covers.
- Generated or vendored files match the shared list of source files, so the rules scoped to it also load for them. That is harmless.

Two facts about Claude Code are not confirmed: whether it matches globs with regard to letter case, and whether `**/` reaches into folders whose names start with a dot. Until both are confirmed, a scoped rule may stay absent for a file whose extension is written in capitals, such as `App.TSX`, or for a file in a folder such as `.storybook/`. A session started in a subfolder of a project has also been reported to miss path-scoped rules ([#65257](https://github.com/anthropics/claude-code/issues/65257)).

## The generator and its check

`scripts/build-seed.sh` is a POSIX `sh` script that needs only standard tools. Run without arguments, it first checks the sources, then builds every rule file in a temporary folder, and then brings `seed/rules/` in line with it: it writes each rule file that is missing or differs, and removes every other file under `seed/rules/`, such as the rule file of a convention that was removed. A file that is already current is not written again, so a second run changes nothing. When the sources are not valid, it writes nothing.

`scripts/build-seed.sh --check` writes nothing in the repository. It exits with status 1, naming each fault, when:

- a source is a symbolic link, at any level: `conventions/`, any entry at the top of it such as a subject folder, a convention, `seed-sources/`, the scope list or the pointer rule, because a link could bring in text from outside the repository;
- `conventions/`, the pointer rule or the scope list is missing, `conventions/` holds no convention, a convention is not a plain file, or its name holds a character other than letters, digits, `.`, `_` and `-`;
- the name of a subject does not start with a letter or a digit, or ends in `.tmp`, in any letter case;
- two subjects, or two conventions of a subject, have names that differ only in letter case, or a subject has the pointer rule's name `overview.md` in any letter case, because the two would be one path on a file system that ignores case, such as on macOS and Windows;
- a convention or the pointer rule holds a carriage return that does not end a line;
- a convention or the pointer rule holds a line that opens or closes a code fence anywhere but at the start of the line, such as in a list item or a quote, as [Agreement with the installer](#agreement-with-the-installer) describes;
- a convention, the pointer rule or the scope list holds a NUL byte, or the scope list holds any other control character than a tab or a newline once its carriage returns are removed;
- a convention starts with front matter of its own, which would override the scope list;
- a definition in the scope list has no glob, a name that is not in lower-case kebab-case, or the name of an earlier definition;
- a convention has no line in the scope list or a second one, a line names no convention or gives no scope, or a line uses a name that is not defined;
- a glob holds a character other than those listed in [The scope list](#the-scope-list);
- a link in a convention would not resolve once installed;
- a link goes from one subject into another subject other than `general`;
- a file under `seed/rules/` is missing, differs byte for byte from what the generator would write, such as by holding a carriage return, or has no source;
- `seed/` or `seed/rules/` is a symbolic link, `seed/rules` is not a folder, or anything under `seed/rules/` is a symbolic link, is neither a file nor a folder, or has a name with a character other than letters, digits, `.`, `_` and `-`;
- `seed/code-conventions/` is a symbolic link, or the guide `seed/code-conventions/README.md` is missing, is not a plain file or holds a carriage return.

The generator reads the names under `seed/rules/` one per line and removes the files that have no source by those names. A name holding a newline could then name another path, a symbolic link could lead out of the repository, and reading something that is neither a file nor a folder, such as a FIFO, could wait for ever. So in both modes the generator compares and removes nothing while any of them is there, and such a file is removed by hand. It writes a rule file by removing the old one first, so that a hard link to it made elsewhere keeps its content.

A name or a link target in a pull request could otherwise put escape codes into the generator's output, on a contributor's terminal or in a log of CI. So every message that names a file, a glob or a link target taken from the repository prints it on one line, with each character that does not print replaced by `?`, as the [installer](0006-installer.md) prints a path. A newline in a name counts as such a character, and so does every byte outside ASCII, because the generator runs with `LC_ALL=C`. The messages also print `##[` as `#?[`. It is made of characters that print, but the runner of GitHub Actions takes it for a command anywhere in a line, while its `::` commands must start a line, and no message starts with a name. The lines that report a rule file written or removed print their names as they are, because the checks have proven those names plain before.

### Agreement with the installer

The [installer](0006-installer.md#a-stale-seed-is-refused) runs the check in its clone before it reads the seed, and then checks the seed itself. The check refuses everything the installer refuses in a seed, so a clone that the check calls current is one the installer installs from, and a release that passed the required check in CI can be installed. The installer's rules on a seed and the generator's that match them are these:

- A subject's name holds only letters, digits, `.`, `_` and `-`, and starts with a letter or a digit. The generator checks the name of every convention and the first character of its subject.
- No shipped path ends in `.tmp`, in any letter case, because the installer writes each file through a temporary file of that name. The installer checks the names of files. The generator refuses a subject whose name ends in `.tmp`, in any letter case, because the installer's temporary file of the pointer rule, `overview.md.tmp`, would otherwise be a subject's folder in a project. Every other name in a shipped path ends in `.md`.
- `seed/`, `seed/rules/`, `seed/rules/code-conventions/` and `seed/code-conventions/` are folders, not symbolic links, and everything under the rules folder is a file or a folder with a plain name. The generator checks each of these, and the folder `seed/rules/code-conventions/` as an entry under `seed/rules/`.
- The rules folder holds at least one rule file. The generator always writes the pointer rule there.
- The guide is a plain file. The generator does not write it, but checks it in both modes.
- No shipped file holds a carriage return. The generator compares the rule files byte for byte with what it writes, which never holds one, and checks the guide.

Both refuse more than this: the installer stops in a project whose files are not safe to write, and the generator refuses every file under `seed/rules/` that it would not write. The generator also refuses a seed that could be installed on one file system and not on another. Two shipped paths that differ only in letter case would be one path on a file system that ignores case, so a seed that passes the check in CI on Linux could not be installed on macOS or Windows.

Claude Code does not follow a Markdown link in a rule, but Claude can open the file it names and a person can follow it, so a link must resolve where the rule is installed. The installed folder holds the conventions without their guide, so a relative link in a convention must lead to another convention. A link to `conventions/README.md`, to a file outside `conventions/` or to a file that does not exist fails the check, and so does an absolute path. Links to other sites, links to a heading of the same file, and text in code blocks and code spans are not checked. The pointer rule is not a convention, so neither its links nor its front matter are checked: it is in no subject, which the rules for links are written for, it has no line in the scope list whose paths front matter could override, and it is written to name no files. A reviewer checks it by eye. The check reads the file line by line, with `awk`. The `awk` of macOS stops reading a line at a NUL byte, so the checks would not see what follows one, such as a link, while the rule file holds the whole line. GNU `awk` and `mawk` were not tried. So both modes refuse a NUL byte in a convention and in the pointer rule. The generator finds it with `tr`, which reads every byte. The check reads only inline links, whose target ends at the first space, tab or closing parenthesis, and reference definitions written on one line. It does not read raw HTML such as `<a href>`, a link split over two lines, a target with spaces inside the parentheses, or a reference definition inside a quote or a list item. A reviewer checks such links by eye.

The check tells code from text as follows:

- On one line, a code span runs from a run of backticks to the next run of the same length. A backtick after a backslash opens none, and a run with no closing run on its line stays text, so on one line the check reads as text whatever it cannot place in a span.
- A fence opens on a line indented at most three spaces that starts with three or more backticks or tildes. A backtick fence whose info string holds a backtick is not a fence. The fence closes on a line indented at most three spaces that holds only a run of the same character, at least as long as the opening run.

The check follows fences only as lines at the top level of the file, because following the list items and quotes that hold a fence would take most of a Markdown parser in `awk`. Inside a list item or a quote it could take code for text and fail on an example link, or take text for code and skip a real link, such as after a fence opened on a list marker line or never closed before its list item ends. So both modes refuse a convention or the pointer rule that holds a line that would open or close a fence after anything at the start of the line: spaces, a tab, the marker of a list item, which is `-`, `*`, `+` or a number followed by `.` or `)`, and then a space or a tab, or the marker of a quote, `>`, in any mix. The fence there is a run of three or more tildes, or of three or more backticks with no backtick after it on the line. A fence that the check has opened and that closes after indentation is refused as well. Every line that opens or closes a fence then starts the line, and there the check reads it as a renderer does. [The guide to the conventions](../../conventions/README.md#how-a-convention-is-written) gives the rule to an author.

The refusal is wider than the cases the check reads wrongly, because the check cannot tell a list item from the top level:

- A fence indented one to three spaces is still a fence at the top level, and the check reads it correctly there, but it is also how a fence is written in a list item, where the check cannot tell where the fence ends.
- A line indented four spaces or more is no fence at the top level, where it is code in an indented code block or text in a paragraph, but it is one in a nested list item.
- A closing line indented one to three spaces closes a fence at the top level correctly, and is refused so that the rule stays one: a fence line starts the line.

Two lines look alike and are not refused. A line such as ``- ```a`b``` `` holds a code span, because a run of backticks with a backtick after it opens no fence. A line inside a fence that the check has opened is code, so an example of a fence in a list item is written inside a top-level fence of more backticks, as the guide to the conventions does.

Three things are still not read as a renderer reads them. A code span that continues over a line break is not seen, so on the next line the check can pair the backticks differently from a renderer, and then fail on an example link or skip a real one. An indented code block is read as text, so an example link in one fails the check. A fence line inside an HTML block, such as a comment that starts with `<!--`, opens a fence for the check where a renderer sees none, so the check can skip a real link after it. A reviewer checks the links in such places by eye, and an example link in a convention is written in a code span on one line or in a fence at the top level.

A link into another subject fails because a project that leaves that subject out, as the [installer](0006-installer.md#leaving-a-subject-out) lets it, would get a broken link. `general` cannot be left out, so a link into it is always safe. The check looks at the file a link leads to, not at the heading it names.

### Line endings

On a computer where Git converts line endings, such as Windows with `core.autocrlf=true`, the conventions and the pointer rule are checked out with a carriage return at the end of every line. `.gitattributes` keeps `seed/` at Unix line endings in every checkout, because the [installer](0006-installer.md) copies the seed's bytes into a project and records their hashes, so a seed with carriage returns would make every other checkout of that project see each installed file as edited. The installer therefore refuses a seed that holds a carriage return. It also keeps every `.sh` file at Unix line endings, because a shell cannot run a script whose lines end in a carriage return.

The generator removes the carriage return at the end of each line of the conventions and the pointer rule, so a rule file always has Unix line endings, and a checkout with Windows line endings of a current seed passes the check. The check compares byte for byte, so a rule file with a carriage return fails it, as the installer would refuse it, and a run of the generator writes the file again. The guide is not generated, so the generator refuses it in both modes when it holds a carriage return. Such a seed is found in a clone that Git checked out with Windows line endings before `.gitattributes` kept `seed/` at Unix line endings, because Git does not rewrite a file it sees as unchanged. The message then says to check the seed out again with `git rm -r -q --cached -- seed && git checkout HEAD -- seed`, as the installer's does. A carriage return that does not end a line of a convention or the pointer rule is refused in both modes, because removing it would join two lines, and the checks would read other text than the rule file holds, such as front matter hidden behind a carriage return on the first line, or a link whose brackets a carriage return parts. The scope list is read only after all its carriage returns are removed, so its checks read the text that is used, and a carriage return inside one of its lines is removed without a message. The generation uses only what the check of the scope list read from it, so a NUL byte there could hide nothing from the check, but the `awk` of macOS would read the line only up to it and another `awk` might read it whole, so one list would give different globs on different systems. The scope list is therefore refused in both modes when it holds a NUL byte, rather than having the byte removed like a carriage return, which would join the text on both sides of it without a message. For the same reason it is refused when it holds any other control character than a tab or a newline once its carriage returns are removed, such as a vertical tab or a form feed. The `awk` of macOS splits the fields of a line only at spaces and tabs, but whether every `awk`, such as the `mawk` of Ubuntu, does the same is not known, so the same line could pass on one system and be refused on another. The generator finds these characters with `tr`, not with `awk`.

### The test

`scripts/test-build-seed.sh` tests the generator. It copies the generator into throwaway folders with small conventions, a scope list and a pointer rule of its own, so that it never depends on the real conventions. It covers a first run and a second run that changes nothing, the exact front matter of a scoped rule, an unscoped rule that equals its convention, the pointer rule, each fault and each refusal listed above, a failure of `awk` itself, a rule file that is a hard link, the links that are not checked or are read without their angle brackets, a subject folder that is a symbolic link whose files must not be read, a pattern for conventions that matches nothing, a convention that is a symbolic link to nothing, a subject whose name starts with a digit, which is accepted, fence lines inside a top-level fence and a code span after a list marker, which are not refused, a pointer rule with front matter and a relative link, which is accepted, names, globs and link targets that hold characters that do not print, a newline or `##[`, and an unknown argument that holds them, each printed cleaned on one line, a Git checkout with `core.autocrlf=true`, and an older one whose `.gitattributes` left the seed to be converted. It runs under `sh`, and under `dash` with `BUILD_SEED_TEST_SHELL=dash dash scripts/test-build-seed.sh`.

No case tests the fallback for a repository whose folder cannot be found, or that the generator exits 1 on a signal and removes its temporary folder, because a test run cannot reach the one or time the other. The cases of two subjects or two conventions whose names differ only in letter case need a file system that tells the two names apart. They run in CI on Linux and are skipped, with a line that says so, on a file system that ignores case, as macOS's and Windows's usually do, so there the refusal is not tested. The case of a NUL byte in a convention fails without the refusal on macOS because its `awk` then passes the link after the byte, and on Linux because the message it looks for is missing, whatever that `awk` reads.

## Keeping the seed current

The required `Markdown lint` job runs `scripts/build-seed.sh --check` on every pull request, so a pull request whose seed is not current cannot merge ([D0041](../decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer)). The `generator and installer` job, which is not required, runs the check again together with the generator's test and the installer's test. [Pull request checks](0003-pull-request-checks.md) describes both jobs. Both run on GitHub's Ubuntu runner, with its `sh`, which is `dash`, and its `awk`, so they do not show that the generator works with every shell and `awk`.

The check also stays a written step in [CLAUDE.md](../../CLAUDE.md#git-and-pull-requests), because it is cheap and finds a stale seed before the push: `scripts/build-seed.sh --check` runs after the last rebase onto `master` and before a pull request that touches `conventions/`, `seed-sources/`, `scripts/build-seed.sh` or `seed/` is marked ready, also on a branch that predates the seed. It is the Forgemaster's step when building and the Quartermaster's when rebasing.

A seed that was stale before the required job ran the check may already be released. The [installer](0006-installer.md#a-stale-seed-is-refused) runs the check in its clone and refuses to install from a stale seed, so that such a version never reaches a project, and the next version repairs it with a `fix:` and `release:patch`. Two branches that both change a convention can conflict in `seed/`. Such a conflict is resolved by running the generator, never by editing the seed by hand.
