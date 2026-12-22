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
| [B0015](backlog/B0015-installer-compares-paths-in-the-letter-case-they-were-typed.md) | Installer | Under `sh` and `bash` on macOS the installer compares paths in the letter case they were typed, so its refusal of the home folder misses a path typed in another case. | C3 | Proofmaster | 2026-12-22T15:53:04Z |
| [B0016](backlog/B0016-error-handling-examples-are-wrong-in-three-places.md) | Conventions | The examples of Error handling miss a service that cannot be reached, paste a value from the request into a URL, and call an outside service without a port. | C3 | Raider | 2026-12-22T18:28:04Z |
| [B0017](backlog/B0017-configuration-example-accepts-empty-settings.md) | Conventions | The good example of Configuration accepts an empty address and an empty, zero or negative timeout, which is what a copy of the committed `.env.example` gives. | C3 | Recruit | 2026-12-22T18:28:04Z |
| [B0018](backlog/B0018-rule-files-gives-a-stale-reason-for-web-app-testing.md) | Rule files | Rule files says that web-app Testing does not load for server templates because it holds only in React, Angular and similar frameworks, which has been untrue since it holds for every test that renders the DOM. | C4 | Proofmaster | 2026-12-22T18:28:04Z |
| [B0019](backlog/B0019-four-places-where-conventions-disagree-or-repeat-each-other.md) | Conventions | Four places in the conventions disagree with or repeat another convention: a setting kept as a constant in Docblocks, an imported database connection in Architecture, a rule on rows repeated in Queries, and a sentence in File layout that reads two ways. | C4 | Assayer | 2026-12-22T18:28:04Z |

## Gaps

| ID | Area | Gap | Priority | Found By | Created At |
| --- | --- | --- | --- | --- | --- |
| [G0010](backlog/G0010-subjects-that-depend-on-each-other.md) | Conventions | Nothing tells a project which subjects of the conventions depend on each other, so a project can leave out a subject whose rules apply to it. | C4 | Proofmaster | 2026-12-21T22:18:32Z |
| [G0013](backlog/G0013-no-tool-removes-each-guard.md) | Installer | Removing each guard of a script to see a test fail is done by hand, and nothing checks that it was done. | C4 | Forgemaster | 2026-12-22T02:33:57Z |
| [G0014](backlog/G0014-no-way-to-drop-a-without-line-for-a-removed-subject.md) | Installer | Once a subject that a project leaves out is removed upstream, only editing the install record removes its `without` line. | C4 | Forgemaster | 2026-12-22T03:51:18Z |
| [G0015](backlog/G0015-web-app-scope-lines-reach-past-their-openings.md) | Rule files | Three scope lines load a web-app rule for files that the convention's opening does not cover: Components for every `.html` file and every `components` folder, and web-app Testing for backend tests of JavaScript and TypeScript and for component files that are not tests. | C4 | Proofmaster | 2026-12-22T07:35:40Z |
| [G0016](backlog/G0016-no-way-in-for-a-topic-where-a-language-can-neither-hide-nor-re-export.md) | Conventions | Architecture gives a topic no way to expose its way in where a language can neither hide a file or symbol from another topic nor re-export from one entry file, as in PHP, in C# inside one assembly and in Rails. | C4 | Proofmaster | 2026-12-22T07:51:12Z |
| [G0017](backlog/G0017-orm-entities-that-are-not-typed-objects-and-lazy-loading.md) | Conventions | The conventions do not say what holds for an ORM entity that declares no typed properties, such as an Eloquent model, or whether reading a lazily loaded relation outside the repository layer counts as calling the data layer. | C4 | Proofmaster | 2026-12-22T07:51:12Z |
| [G0018](backlog/G0018-other-ways-to-silence-the-type-checker.md) | Conventions | The rule against turning the type checker off does not cover a cast to a specific type that silences an error, or lowering the checker's own settings. | C4 | Proofmaster | 2026-12-22T07:51:12Z |
| [G0019](backlog/G0019-size-of-the-always-loaded-rules-is-kept-by-hand.md) | Rule files | The design doc of the rule files states the size of the rules that load in every session, and nothing keeps that figure true when a convention that loads always changes. | C4 | Quartermaster | 2026-12-22T07:51:12Z |
| [G0020](backlog/G0020-rows-filled-into-a-class-by-a-layer-that-maps-no-tables.md) | Conventions | The conventions do not say whether a row that a layer such as PDO fills into a class the project declares, as with `PDO::FETCH_CLASS`, counts as checked, and the definition of such a layer in Queries suggests that it cannot fill a class at all. | C4 | Proofmaster | 2026-12-22T08:09:42Z |
| [G0024](backlog/G0024-hook-of-the-installers-test-breaks-on-an-unusual-temporary-path.md) | Installer | The hook that case 20 of the installer's test writes holds the temporary folder's path inside double quotes, so a path with a double quote, a dollar sign, a backquote or a backslash breaks the case. | C4 | Forgemaster | 2026-12-22T13:44:53Z |
| [G0025](backlog/G0025-checks-of-the-generator-read-some-markdown-unlike-a-renderer.md) | Rule files | The generator's checks read a few forms of Markdown differently from a renderer: a fence line inside an HTML block, a reference definition in a list item or a quote, and a byte order mark or a trailing space at the front matter's first line. | C4 | Raider | 2026-12-22T14:45:21Z |
| [G0026](backlog/G0026-pointer-rules-front-matter-and-links-are-not-checked.md) | Rule files | The generator checks neither the front matter nor the links of the pointer rule, so a pointer rule with `paths` front matter would load only by path, and a link in it could lead nowhere once installed. | C4 | Forgemaster | 2026-12-22T14:45:21Z |
| [G0027](backlog/G0027-installer-does-not-break-up-a-runner-command-in-a-printed-name.md) | Installer | The installer replaces characters that do not print in a path it prints, but leaves `##[`, and drops what follows a newline in a name. | C4 | Forgemaster | 2026-12-22T14:45:21Z |
| [G0028](backlog/G0028-link-check-is-slow-on-a-very-long-line.md) | Rule files | The generator's link check takes about two seconds for a line of 80,000 characters, and minutes for one of several megabytes. | C4 | Raider | 2026-12-22T14:45:21Z |
| [G0029](backlog/G0029-misleading-advice-for-a-record-that-owns-a-path-through-a-case-variant.md) | Installer | A hand-edited record that owns a path whose folder or name differs only by case from another entry gets advice to rename the installer's own folder or file. | C4 | Raider | 2026-12-22T15:53:04Z |
| [G0030](backlog/G0030-file-layout-is-silent-on-the-running-statements-of-a-script.md) | Conventions | File layout gives module-level variables a place but does not say where the running statements of a script go, such as a call below the function it uses. | C4 | Forgemaster | 2026-12-22T16:42:15Z |
| [G0031](backlog/G0031-four-points-on-the-conventions-found-and-not-answered.md) | Conventions | Four points on the conventions were found while the open points were closed and are not answered: docblocks on shared test helpers, logging, Go's short declaration under Types, and adding a library to check outside data. | C4 | Scout | 2026-12-22T16:50:28Z |
| [G0032](backlog/G0032-no-document-says-that-examples-follow-the-other-conventions.md) | Conventions | No document says that the examples of a convention follow every other convention, though the builders and reviewers of the conventions were held to it. | C3 | Proofmaster | 2026-12-22T18:28:04Z |
| [G0033](backlog/G0033-testing-asks-for-a-coverage-check-without-the-limit-on-adding-a-tool.md) | Conventions | Testing asks every project for a coverage check and does not say that adding a coverage tool to a project that has none is a new dependency. | C3 | Proofmaster | 2026-12-22T18:28:04Z |
| [G0034](backlog/G0034-seven-points-on-the-conventions-that-the-final-review-found-unanswered.md) | Conventions | The final review and the trial of the conventions found seven places where a rule cannot be applied without guessing, such as what counts as configuration and whether a secret in the environment may reach a browser build. | C3 | Raider | 2026-12-22T18:28:04Z |
| [G0035](backlog/G0035-components-row-of-the-index-lacks-its-limit.md) | Conventions | The Components row of the index does not carry the limit to React, Angular and similar frameworks that the convention's opening has. | C4 | Raider | 2026-12-22T18:28:04Z |
