---
id: "S0002"
title: Close the open points of the conventions
description: "How the 27 open points that a review of the conventions found are answered and written into the conventions: the answers already given, the twelve key decisions as settled, drafts for the Commander to edit, the release label of each point, and the split into small changes."
createdAt: 2026-12-22T06:27:18Z
updatedAt: 2026-12-22T08:01:01Z
---

# Close the open points of the conventions

## Request

`conventions/` is this repository's product: the code conventions that the Commander's projects share, installed into those projects as Claude Code rule files. The Commander asked for a review of the conventions "for things that are missing/contradictory/etc". A Proofmaster made the review and an Assayer validated it. It is logged as the gaps G0001 to [G0008](../backlog/G0008-topics-with-no-convention.md), which hold 25 open points, and two smaller gaps found along the way, G0009 and [G0010](../backlog/G0010-subjects-that-depend-on-each-other.md).

The goal is that two agents who follow the conventions make the same choice at each of these points, and that every answer is written into the convention it belongs to, in the Commander's meaning. Each backlog item leaves the log with the change that closes its last point.

These points are settled and are not reopened here. Of the 25 points the Commander said: "Bring me only the ones that the chain of command says should" ([D0042](../decisions/2026-12-22.md#d0042-open-points-of-the-conventions-follow-the-chain-of-command)). The Quartermaster ranked them and brought nine, and the Commander answered each with option A ([D0043](../decisions/2026-12-22.md#d0043-answers-to-nine-open-points-of-the-conventions)):

1. **Error handling** (G0008). The Quartermaster drafts a general convention for the Commander to edit: failures are exceptions or the language's error type, caught only where code can act on them, never swallowed.
2. **Secrets and configuration** (G0008). The Quartermaster drafts one for the Commander to edit: no secret in the repository, and configuration read in one place into a typed object.
3. **Formatting and linting** (G0008). Every project uses a formatter and a linter, and the project picks the tools.
4. **Naming style and file names** (G0008). Follow each language's customary style, and say so in Naming.
5. **A convention against a framework** (G0007). The framework wins where it imposes a structure, and the conventions hold in what it leaves open.
6. **A query part that cannot be bound, such as a sort column** (G0006). Check it against a fixed list of allowed values.
7. **Outside data becoming a typed object** (G0003). It is checked when it is converted, and the TypeScript example changes from a cast to a check.
8. **Members with no place in File layout** (G0004). The Quartermaster adds the missing kinds for the Commander to edit: types after imports, then module-level values, statics before instance members, getters and setters with the methods of their visibility, and "public" meaning exported in a module.
9. **A blank line inside arrange, act or assert** (G0002). Allowed.

The Quartermaster decided three points alone, as readings of what the Commander's recorded words already say ([D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster)):

- Screen code that runs on the server is frontend (G0001), which the Commander's last answer in [D0030](../decisions/2026-12-21.md#d0030-import-boundaries) implies.
- Layers sit inside each topic (G0001), because Directories already rules out top-level folders by kind.
- Imports are sorted by module path (G0004), which every example already fits.

A fourth reading, that every web-app convention holds for every web app (G0005), is withdrawn. The Commander settled that point instead, as below.

The remaining twelve points are key decisions that the Quartermaster settles by suggesting an answer, which a fresh Proofmaster then attacks. This study suggests an answer to each, drafts the three texts that answers 1, 2 and 8 promise, gives every point its file, scope and release label, lists the conflicts it found, and splits the work into small changes. It decides and builds nothing.

Since the study was first written, these questions it raised have been settled:

- **Release labels.** A breaking change takes `release:minor` until the Commander declares version 1.0 ([D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version)). No change of this series is `release:major`.
- **Web apps.** Components and the shared theme stay limited to React, Angular and similar frameworks, as the Commander's words in D0020 say. The light and dark themes and the color-blind themes hold for every web app ([D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names)).
- **Setting up a linter.** Configuring a linter to fit the conventions when a project sets it up is not weakening a check. Turning a rule off to get past a failure is ([D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names)).
- **File names.** Where a language has no settled custom for file names, they are kebab-case, as every example already is ([D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names)).
- **A part that cannot be bound.** The check against a fixed list of allowed values holds for every part of a query that cannot be bound, in a structured layer too, because answer 6 has no limit to raw queries ([D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster)).
- **The reason for blank lines.** The reason Test structure gives for blank lines is reworded to fit answer 9, and nothing more is asked ([D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster)).
- **The reach of the decided answers.** Five points on how far the answers reach are settled by the Quartermaster with a Proofmaster's attack ([D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers)). A project sets its formatter and linter up to order imports as File layout says. A framework imposes the layout of files when it requires it or documents it as its default. A template rendered on the server takes only shared data types from its controller. Web-app Testing holds for every test that renders the DOM. A mapping the project declares is the check of a database row. Three of them differ from the suggestions, as [Reach of the decided answers](#reach-of-the-decided-answers) says.
- **The key decisions.** The twelve key decisions are settled by the Quartermaster with a fresh Proofmaster's attack, in four groups: the boundaries in Architecture ([D0051](../decisions/2026-12-22.md#d0051-boundaries-in-architecture)), mocks, the coverage check and where tests live ([D0052](../decisions/2026-12-22.md#d0052-mocks-the-coverage-check-and-where-tests-live)), types in JSDoc and turning the type checker off ([D0053](../decisions/2026-12-22.md#d0053-types-in-jsdoc-and-turning-the-type-checker-off)), and the structured ways and the databases that Queries covers ([D0054](../decisions/2026-12-22.md#d0054-structured-ways-rank-equally-and-queries-covers-every-database)). Several differ from the suggestions, as [Key decisions](#key-decisions) says. Six points they leave open are the Commander's, logged as [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md), and four gaps they leave open are logged as [G0016](../backlog/G0016-no-way-in-for-a-topic-where-a-language-can-neither-hide-nor-re-export.md) to [G0019](../backlog/G0019-size-of-the-always-loaded-rules-is-kept-by-hand.md).

The questions still open are logged, as [Questions](#questions) shows.

## Current state

### The conventions

`conventions/` held 14 topics in three subjects when the study was first written, and holds 16 now: twelve in `general/`, one in `databases/` and three in `web-apps/`. The [guide to the conventions](../../conventions/README.md) sets their form: an H1 with the topic, one or two sentences on what it covers, and one H2 per convention with the rule first, in the imperative, then its reason and, where it helps, a short good and bad example. The guide holds the index, with one row per topic, `general` first and then the other subjects in alphabetical order. A relative link from a convention goes only to a convention in its own subject or in `general`.

Since the study was first written, changes 1 to 7, 9, 12 to 14 and 17 to 20 of the [split](#changes) have merged. The blank line inside a part, the order of imports by module path and the tools set up to follow it, the layers inside each topic, each language's naming style, the check of a part that cannot be bound, the check of outside data, the web-app test example rendered from the shared DTO, templates rendered on the server taking only shared data types, the themes for every web app and web-app Testing for every test that renders the DOM are in the conventions as they stand. So are two new topics in `general/`, Formatting and linting and Frameworks. G0001, G0005, G0006, G0007 and G0009 are closed.

Every convention traces back to the Commander's words, recorded in [D0012](../decisions/2026-12-21.md#d0012-hold-the-shared-code-conventions-in-one-folder-per-subject) to [D0030](../decisions/2026-12-21.md#d0030-import-boundaries). Each entry says which parts are the Commander's words and which are the agents' readings, reasons and examples, "the Commander's to change". The quotations in this study come from those entries.

### Where the conventions load

Each convention has one line in [seed-sources/scopes.txt](../../seed-sources/scopes.txt), and loads in one of three tiers ([D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention)):

- **Always**, when an agent that never opens a source file would still need it, or when the choice it governs is made before the file it lands in exists. This holds `architecture`, `design-principles`, `directories`, `formatting-and-linting`, `frameworks`, `naming` and `testing` in `general/`.
- **For source files**, through the shared list `@source-files`, when it governs how code is written inside a file. This holds `data-objects`, `docblocks`, `file-layout`, `types` and `test-structure` in `general/`, and `databases/queries.md`.
- **For one kind of file**, with globs of its own. This holds the three web-app topics.

The rules that load always came to about 5,200 tokens in every session when the study was first written, and to roughly 7,300 as [Rule files](../design/0005-rule-files.md#where-each-convention-loads) gives them now. A new convention needs its line in the scope list, and `scripts/build-seed.sh` then regenerates `seed/rules/`, which is committed in the same change. [Rule files](../design/0005-rule-files.md#where-each-convention-loads) lists every convention with its tier and gives the size of the rules that load always, so a new topic makes that table untrue, and any change to a convention that loads always makes the size untrue. Nothing checks that size, which is kept by hand, as [G0019](../backlog/G0019-size-of-the-always-loaded-rules-is-kept-by-hand.md) logs.

### Release labels and the version

`CLAUDE.md` gives a change to the conventions its label by what it does to a project that follows them: `release:major` for "a change or removal of a convention that makes a compliant project non-compliant", `release:minor` for "a new convention", and `release:patch` for "a clarification or a change of wording". The type is `feat:` for a new, changed or removed convention and `docs:` for a clarification. A change that alters only where a convention loads is a `fix:` with `release:patch`, unless it follows a change to what the convention covers, whose label it then takes ([D0035](../decisions/2026-12-21.md#d0035-release-label-of-a-scope-change)).

Every labeled merge publishes a release of its own, counted from the highest version that exists ([Releases](../design/0004-releases.md#versions)). The highest version was `v0.19.1` when this study was written. Until the Commander declares version 1.0, a breaking change, one that makes a compliant project non-compliant, takes `release:minor` instead of `release:major` ([D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version)). Each breaking change of this series therefore raises only the minor number, such as from `v0.19.1` to `v0.20.0`.

### The open points

The table shows how the 27 points are settled. Ten are answered by the Commander, three are the Quartermaster's readings, twelve are key decisions that the Quartermaster settled with a fresh Proofmaster's attack in D0051 to D0054, and two are not among the 25. D0047 settles how far four of the answers and readings reach, and the reach of G0005 for web-app Testing.

| Item | Points | How each is settled |
| --- | --- | --- |
| G0001 | 7 | Where layers sit and screen code on the server are readings, and D0047 settles what screen code on the server may take. Boundaries between subtopics, what a topic exposes, adapters and DTOs, ORM entities, and shared enums and constants are key decisions, settled in D0051. |
| G0002 | 4 | A blank line inside a part is answer 9. What a unit test mocks, the coverage mark, and where tests live are key decisions, settled in D0052. |
| G0003 | 3 | Checking outside data is answer 7, with database rows by D0047. Types in plain JavaScript and `any` to silence an error are key decisions, settled in D0053. |
| G0004 | 2 | Kinds with no place is answer 8. What imports are sorted by is a reading, and D0047 has the project's tools set up to follow it. |
| G0005 | 1 | Answered by the Commander in D0045 for Theming, after the Quartermaster's reading was withdrawn, and by D0047 for web-app Testing. Closed by change 18. |
| G0006 | 3 | A part that cannot be bound is answer 6. An ORM against bound SQL and databases that are not SQL are key decisions, settled in D0054. |
| G0007 | 1 | Answer 5, with what "imposes" means by D0047. Closed by change 7. |
| G0008 | 4 | Answers 1 to 4. |
| G0009 | 1 | An example to correct, not one of the 25. Corrected by change 1, which closed it. |
| G0010 | 1 | A gap in the tools, not one of the 25. |

### What the work makes untrue

- The [index of conventions](../../conventions/README.md#index), whose rows describe each topic.
- The table and the size of the rules that load always in [Rule files](../design/0005-rule-files.md#where-each-convention-loads), for every new topic, for the web-app globs, and for every change to a convention that loads always, such as Architecture, Directories and Testing in changes 14 and 15.
- `seed/rules/`, which is regenerated with every change.
- [BACKLOG.md](../BACKLOG.md), the backlog files and [PROGRESS.md](../PROGRESS.md), whose item waiting on the Commander lists G0001 to G0008.
- The label that `CLAUDE.md` gives a change that makes a compliant project non-compliant, which D0044 changes until version 1.0.

The installer's guide, `seed/code-conventions/README.md`, names `databases` as the subject that a project with no database leaves out. That stays true under D0054, which has Queries cover every database. The installer's test names some conventions, and no change here renames or removes one.

## Approach

### How each answer is written in

Each answer goes into the convention it belongs to, in the form the guide sets: the rule first, then its reason, then examples where they help. The Commander's meaning is kept, and nothing is widened or filled in. Where the Commander gave no reason, the change writes the plain one and the Quartermaster tells the Commander that the reason is the agents' and theirs to change, as `CLAUDE.md` asks.

The work is split so that each change touches as few convention files as it can. Changes on different convention files are built at the same time. What is already decided is built first, and a change that needs an answer waits for it. The three texts that answers 1, 2 and 8 promise are drafted [below](#drafts-for-the-commander-to-edit), for the Commander to edit before their changes are built. Every place where a draft needs a rule that the answer does not state is marked and listed as a question, not filled in.

### Alternatives weighed

- **One change per backlog item.** It closes each item in one step, but G0003 alone touches Data objects, an example in Architecture, Types and Testing, and G0008 adds three topics and changes a fourth. Items would cross the same files, so their changes could not be built side by side. It was set aside for changes cut along convention files.
- **One change for everything.** It would give one review and one release. It would also be too large to review well, and it would hold the decided work back behind twelve open questions. It was set aside. Since D0044, it would also no longer save a run of major versions.
- **The framework rule in the guide or the pointer rule.** The guide, `conventions/README.md`, is not installed into projects, and the pointer rule is installer text that names no convention. Answer 5 has to reach the agents of a project, so it becomes a general convention that loads always. Putting it into Directories, where the conflict first shows, was set aside because answer 5 also covers names, imports and formatting.
- **Folding the new topics into existing ones.** Error handling does not fit Docblocks, which is about documentation. The secrets half of answer 2 does not fit Data objects. Formatting and linting is a choice made for a whole project before any file exists, while File layout loads for source files. Each becomes a topic of its own. Naming style goes into Naming, as answer 4 says.
- **Types in plain JavaScript in a `javascript/` subject.** A subject of its own would make G0010 real at once: a TypeScript project could leave it out and lose a rule that holds for it. D0053 writes it into the general Types and Docblocks.

### Where each point goes

The table gives every point its file, its line in the scope list, and the type and label that `CLAUDE.md` and D0044 give it. The last column says whether the answer is breaking: whether it makes a project that follows today's text non-compliant. A breaking change to an existing convention is a `feat:`, and until version 1.0 it takes `release:minor`, like a new convention, which also asks something new of every project.

| # | Point | Item | Settled by | File | Scope line | Type and label | Breaking |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Where layers sit | G0001 | Reading, D0046 | `general/architecture.md` | Unchanged | `docs:`, patch | No, because Directories already rules out folders by kind. |
| 2 | Screen code on the server | G0001 | Reading, D0046, its reach by D0047 | `general/architecture.md` | Unchanged | `feat:`, minor | Yes, a template rendered on the server that its controller hands ORM entities, or server screen code that calls a service. |
| 3 | Boundaries between subtopics | G0001 | Key decision, D0051 | `general/architecture.md` | Unchanged | `docs:`, patch | No, it loosens: the rules between topics no longer hold between subtopics. |
| 4 | What a topic exposes | G0001 | Key decision, D0051 | `general/architecture.md` | Unchanged | `feat:`, minor | Yes, a TypeScript or JavaScript topic that other topics import by its files, and, as the review of change 14 found, a Python topic that exposes its way in through `__init__.py` without a leading underscore on its internal modules and names. A language that can neither hide nor re-export, such as PHP, is not decided ([G0016](../backlog/G0016-no-way-in-for-a-topic-where-a-language-can-neither-hide-nor-re-export.md)). |
| 5 | Adapters and DTOs | G0001 | Key decision, D0051 | `general/architecture.md` | Unchanged | `feat:`, minor | D0051 names no break here. Read strictly, code other than start-up code and tests that imports an adapter itself, instead of its port, no longer complies. |
| 6 | ORM entities | G0001 | Key decision, D0051 | `general/architecture.md` | Unchanged | `feat:`, minor | Borderline, by D0051: a service that calls `save()` on an active-record model. An entity that is not a typed object, and lazy loading, stay open ([G0017](../backlog/G0017-orm-entities-that-are-not-typed-objects-and-lazy-loading.md)). |
| 7 | Shared enums and constants | G0001 | Key decision, D0051 | `general/architecture.md` | Unchanged | `docs:`, patch | No, because constants are already outside "the only thing the two share", and an enum defined in backend code was already backend code. |
| 8 | What a unit test mocks | G0002 | Key decision, D0052 | `general/testing.md` | Unchanged | `feat:`, minor | Yes, unit tests that mock domain objects or DTOs. |
| 9 | The coverage mark | G0002 | Key decision, D0052 | `general/testing.md` | Unchanged | `feat:`, minor | Yes, a project with no coverage check or one below the mark. |
| 10 | Where tests live | G0002 | Key decision, D0052 | `general/directories.md`, `general/test-structure.md` | Unchanged | `feat:`, minor | Yes, a TypeScript or JavaScript project that keeps its tests in a separate tree. |
| 11 | A blank line inside a part | G0002 | Answer 9, with the reason reworded by D0046 | `general/test-structure.md` | Unchanged | `docs:`, patch | No, it loosens. |
| 12 | Checking outside data | G0003 | Answer 7, with database rows by D0047 | `general/data-objects.md`, the example in `general/architecture.md`, the sentence on rows in `databases/queries.md` | Unchanged | `feat:`, minor | Yes, code that casts outside data to a type, a database row included. |
| 13 | Types in plain JavaScript | G0003 | Key decision, D0053 | `general/types.md`, `general/docblocks.md` | Unchanged | `feat:`, minor | Yes, a plain JavaScript project whose docblocks carry no types. |
| 14 | Turning the type checker off | G0003 | Key decision, D0053 | `general/testing.md`, `general/types.md` | Unchanged | `docs:`, patch | No: D0053 calls it a clarification, because it names acts that D0028 already rules out. A cast to a specific type and a lowered setting of the checker stay open ([G0018](../backlog/G0018-other-ways-to-silence-the-type-checker.md)). |
| 15 | Kinds with no place | G0004 | Answer 8 | `general/file-layout.md` | Unchanged | `feat:`, minor | Yes, a file with its types below its constants. |
| 16 | What imports are sorted by | G0004 | Reading, D0046, with the tools set up to follow it by D0047 | `general/file-layout.md`, `general/formatting-and-linting.md` | Unchanged | `docs:`, patch for the reading, and `feat:`, minor for the tools | By the reading no. A project that sorts by imported name would become non-compliant. Setting the tools up is breaking, as its review found: a project whose formatter can sort imports but has that turned off, with the order kept by hand, no longer complies. |
| 17 | Web apps beyond component frameworks | G0005 | The Commander, D0045, and D0047 for Testing | The openings of `web-apps/theming.md` and `web-apps/testing.md` | Theming also loads for server templates, and Testing for the names that set a test that renders the DOM apart | `feat:`, minor, with the scope | Yes, a server-rendered app without the light, dark and color-blind themes, and a test of any web app that shares one render between tests. Components and the shared theme stay as they are. |
| 18 | An ORM against bound SQL | G0006 | Key decision, D0054 | `databases/queries.md` | Unchanged | `docs:`, patch | No, it allows what the text already allowed. |
| 19 | A part that cannot be bound | G0006 | Answer 6, its reach by D0046 | `databases/queries.md` | Unchanged | `feat:`, minor | Yes, a query, raw or through a structured layer, that takes a chosen column unchecked. |
| 20 | Databases that are not SQL | G0006 | Key decision, D0054 | `databases/queries.md` | Unchanged | `feat:`, minor | It asks nothing the opening did not already claim. By D0054 it may be breaking for a project that pastes values into a query that is not SQL and read the SQL wording as not meant for it, and the pull request says so. |
| 21 | A convention against a framework | G0007 | Answer 5, with what "imposes" means by D0047 | New `general/frameworks.md` | New, `always` | `feat:`, minor | Yes: a project that moved a framework's folders inside folders by topic no longer complies. |
| 22 | Error handling | G0008 | Answer 1 | New `general/error-handling.md` | New, `@source-files` | `feat:`, minor | A new convention. |
| 23 | Secrets and configuration | G0008 | Answer 2 | New `general/configuration.md` | New, `always` | `feat:`, minor | A new convention. |
| 24 | Formatting and linting | G0008 | Answer 3, with the linter setup of D0045 | New `general/formatting-and-linting.md` | New, `always` | `feat:`, minor | A new convention. |
| 25 | Naming style and file names | G0008 | Answer 4, with kebab-case file names by D0045 | `general/naming.md`, a new H2 | Unchanged, `always` | `feat:`, minor | A new convention in an existing topic. |
| 26 | The frontend test example | G0009 | Correction, merged as change 1 | `web-apps/testing.md` | Unchanged | `docs:`, patch | No. |
| 27 | Subjects that depend on each other | G0010 | Not here | None | None | None | Not closed by this work. |

The tiers of the new lines follow D0033. Error handling governs how code is written inside a function, so it loads for source files. Configuration loads always, because a secret lands in files outside the list of source files, such as `.env`, YAML and workflow files, and because reading configuration in one place is a choice of placement. Formatting and linting is chosen for the whole project before any file exists, and the framework rule governs structure and placement, so both load always. Naming already loads always, and a file name is chosen before the file exists.

The new rules that load always were estimated to add 2,000 tokens to the 5,200 counted when the study was first written, counting the three new topics, the new section of Naming and the additions to Architecture and Testing. With the changes merged so far they come to roughly 7,300, and changes 14 and 15 add to Architecture, Directories and Testing, which load always. The figure in Rule files is counted again by hand with each of them ([G0019](../backlog/G0019-size-of-the-always-loaded-rules-is-kept-by-hand.md)). Web-app Testing reaching every test that renders the DOM adds nothing to the rules that load always, because it stays a rule for one kind of file.

Points 2, 4, 8, 9, 10, 12, 13, 15, 16, 17, 19 and 21 are breaking. By D0044 each is a `feat:` with `release:minor` until version 1.0, so no change of this series is `release:major`. Point 2 became breaking with D0047, which lets a template rendered on the server take only shared data types and never ORM entities, as D0047 itself says it asks more of a project. Points 16 and 21 became breaking in review: setting the tools up to order imports asks more of a project whose formatter could sort imports and did not, and a framework's default layout is required where it was only allowed to give way. Points 5, 6 and 20 are the borderline ones. D0051 calls point 6 borderline for a service that calls `save()` on an active-record model, and names no break for point 5, though read strictly it makes code that imports an adapter itself non-compliant. D0054 says that point 20 may be breaking for a project that pastes values into a query that is not SQL. Point 14 is no longer borderline: D0053 calls it a clarification, because D0028 already rules out the acts it names. Built as split below, the breaking points fall into changes 7, 9, 10, 12, 13, 14, 15, 16, 18, 19 and 20, and change 17 may be breaking as D0054 says.

Point 27, G0010, is a gap in the tools: before the first language subject is added, the scope list or the installer has to say which subject needs which. The brief leaves the tools out, and no change here adds a language subject, so G0010 stays open after this work.

### Drafts for the Commander to edit

The three drafts are written in the form the guide sets, with their examples. Each keeps to its answer. `[Writer's reason]` marks a reason the Commander did not give, which is the agents' and the Commander's to change. `[Writer's reading]` marks a sentence that follows from the answer but is not in its words. `[Open …]` marks a place that needs a rule the answer does not state, listed under [Rules the drafts need](#rules-the-drafts-need). The markers are removed when the Commander has answered.

#### Error handling

The draft is `conventions/general/error-handling.md`.

````markdown
# Error handling

How code reports a failure and where it handles one, in any language.

## Report a failure as an error

Report a failure by throwing an exception, or with the error type of the language where the language reports failures that way, such as `error` in Go or `Result` in Rust. Do not report a failure with a special value such as `null`, `-1` or `false`. [Writer's reading] [Open E1] [Open E5]

A failure reported as an error cannot be taken for a result, and it carries what went wrong to the code that can handle it. A special value has to be checked by every caller, and a caller that forgets goes on with it. [Writer's reason] [Docblocks](docblocks.md#say-what-the-signature-cannot) asks for the errors that code can raise to be named in its docblock.

In the examples, the exchange rate service cannot be reached. The good version throws an error. The bad version returns `-1`, which a caller can take for a rate. [Open E1: the bad version stands only if a special value is ruled out.]

Good, in TypeScript:

```typescript
/**
 * Loads how many cents of a currency one euro buys today.
 *
 * @throws {@link ExchangeRateUnavailableError} if the exchange rate service cannot be reached.
 */
export async function loadExchangeRate(currency: string): Promise<number> {
  const response: Response = await fetch(`${EXCHANGE_RATE_SERVICE}/rates/${currency}`);
  if (!response.ok) {
    throw new ExchangeRateUnavailableError(currency);
  }

  return exchangeRateFrom(await response.json());
}
```

Bad:

```typescript
/** Loads how many cents of a currency one euro buys today, or -1 if the exchange rate service cannot be reached. */
export async function loadExchangeRate(currency: string): Promise<number> {
  const response: Response = await fetch(`${EXCHANGE_RATE_SERVICE}/rates/${currency}`);
  if (!response.ok) {
    return -1;
  }

  return exchangeRateFrom(await response.json());
}
```

## Catch an error only where the code can act on it

Catch an error only where the code can act on it, such as by answering the user or by trying again. Everywhere else, let it pass on to the caller. [Open E2]

Code that cannot act on an error can only hide it or pass it on unchanged, so a catch there adds code and does nothing for the failure. The code that can act knows what the failure means for the user. [Writer's reason]

In the good version, the controller can tell the customer that prices cannot be shown, so it catches the error there. In the bad version, the service catches the error only to throw it again.

Good, in TypeScript, in the controller that answers the request:

```typescript
import { ExchangeRateUnavailableError } from "./exchange-rate-unavailable-error";
import { Price } from "./price";
import { PriceListRequest } from "./price-list-request";
import { pricesIn } from "./price-list-service";

/** Answers a request for the price list in the customer's currency. */
export async function showPriceList(request: PriceListRequest): Promise<Response> {
  try {
    const prices: Price[] = await pricesIn(request.currency);

    return Response.json(prices);
  } catch (error: unknown) {
    if (error instanceof ExchangeRateUnavailableError) {
      return new Response("Prices in your currency cannot be shown right now.", { status: 503 });
    }

    throw error;
  }
}
```

Bad, in the service that works out the prices:

```typescript
/**
 * Works out the price list in a currency.
 *
 * @throws {@link ExchangeRateUnavailableError} if the exchange rate service cannot be reached.
 */
export async function pricesIn(currency: string): Promise<Price[]> {
  try {
    const rate: number = await loadExchangeRate(currency);

    return catalog.prices().map((price: Price): Price => price.convertedAt(rate));
  } catch (error: unknown) {
    throw error;
  }
}
```

## Never swallow an error

Never swallow an error: never catch one and carry on as if nothing had failed. [Open E3]

A swallowed error hides the failure. The code goes on with missing or wrong data, and when something breaks later, the cause is lost. [Writer's reason]

Good, in TypeScript, where the code cannot act on a failed save and lets it pass on:

```typescript
await archive.add(report);
```

Bad:

```typescript
try {
  await archive.add(report);
} catch (error: unknown) {}
```
````

The draft leaves out error types of a project's own, such as one class per failure, because the answer does not mention them. The examples use them, as the examples of Docblocks and Test structure already do with `SessionExpiredError` and `OverpaymentError`.

#### Secrets and configuration

The draft is `conventions/general/configuration.md`. The name of the topic is the writer's choice, and its opening sentence names secrets, so that the index row shows both.

````markdown
# Configuration

How code keeps its secrets and reads its configuration, in any language.

## Keep secrets out of the repository

Never put a secret in the repository, in any file. A secret is anything that grants access, such as a password, an API key, a token or a private key. [Writer's definition] [Open S1] [Open S2] [Open S3]

Everyone who can read the repository, now or later, can read a secret in it, and the secret stays in the history after it is deleted from the files. [Writer's reason]

Bad, in a committed `config.yaml`:

```yaml
payment:
  apiKey: "a1b2c3d4e5f6"
```

[Open S1: a good example follows once it is said where a secret is kept instead.]

## Read configuration in one place

Read the configuration in one place, and turn it there into a typed object for the rest of the code. Configuration comes from outside the code, so it is checked as it is turned into that object, as [Data objects](data-objects.md#use-typed-objects-not-associative-arrays) says. [Writer's reading of answers 2 and 7] [Open S4] [Open S5]

One place shows every setting the software needs and the type of each. A missing or malformed setting is found where it is read, not where some code first uses it, and a renamed setting changes in one place. [Writer's reason]

In the good version, `readConfiguration` is the only code that reads the environment. In the bad version, two files read the same setting, one without a check and one with a default of its own.

Good, in TypeScript:

```typescript
/** The settings the shop reads when it starts. */
export interface ShopConfiguration {
  /** The address the database is reached at. */
  databaseUrl: string;
  /** How long a user can be idle before they have to sign in again. */
  sessionTimeoutMinutes: number;
}

/**
 * Reads the settings of the shop from its environment.
 *
 * @throws {@link ConfigurationError} if a setting is missing or malformed.
 */
export function readConfiguration(environment: Record<string, string | undefined>): ShopConfiguration {
  const databaseUrl: string | undefined = environment.DATABASE_URL;
  const sessionTimeoutMinutes: number = Number(environment.SESSION_TIMEOUT_MINUTES);
  if (databaseUrl === undefined || !Number.isInteger(sessionTimeoutMinutes)) {
    throw new ConfigurationError("DATABASE_URL and SESSION_TIMEOUT_MINUTES must be set.");
  }

  return { databaseUrl, sessionTimeoutMinutes };
}
```

Bad:

```typescript
// session.ts
const timeoutMinutes: number = Number(process.env.SESSION_TIMEOUT_MINUTES);

// invoice-reminder.ts
const idleMinutes: number = parseInt(process.env.SESSION_TIMEOUT_MINUTES ?? "30");
```
````

The link to Data objects points at the convention as it stands. If the change for answer 7 gives the check a section of its own, the link takes that section's anchor, so the change for answer 2 is built after it.

#### Kinds of members in File layout

The draft replaces the section "Order the contents of a file" in `conventions/general/file-layout.md`. The section on imports is not part of the draft.

````markdown
## Order the contents of a file

Order the contents of a file like this:

1. Types [Open F1] [Open F6]
2. Module-level values, such as constants [Open F2]
3. Class properties
4. Constructors
5. Public functions
6. Protected functions
7. Private functions

Functions include methods. Getters and setters are functions, and go with the other functions of their visibility. Imports stay above the types, because many languages expect them first.

A constant that belongs to a class goes at the top of that class, and the rest of the class follows in the same order. In a class, static members come before instance members, so static properties come before instance properties. [Open F3] [Open F4] [Open F5]

In a module, public means exported and private means not exported. [Writer's reading: a module has no protected members.]

When every file has the same order, a reader knows where to look for each part. What the code works with and what it offers to other code come first, and the details of how it works come last. The functions run from the most visible to the least visible.

Good, in TypeScript:

```typescript
import { CartItem } from "./cart-item";

/** Whether an order pays for its delivery. */
export type DeliveryCharge = "free" | "charged";

/** The order value, in cents, from which delivery is free. */
export const FREE_DELIVERY_MINIMUM = 5000;

/** The items a customer has chosen but not yet ordered. */
export class ShoppingCart {
  /** The most items that one cart can hold. */
  static readonly MAXIMUM_ITEMS = 100;

  private items: CartItem[];

  /** Restores the cart from the items saved on the last visit. */
  constructor(savedItems: CartItem[]) {
    this.items = savedItems;
  }

  /** The number of items the customer has chosen. */
  get itemCount(): number {
    return this.items.length;
  }

  /** Tells whether the customer pays for delivery. */
  deliveryCharge(): DeliveryCharge {
    return this.totalPrice() >= FREE_DELIVERY_MINIMUM ? "free" : "charged";
  }

  private totalPrice(): number {
    // ...
  }
}
```

Good, in a TypeScript module without classes, where the exported function is public and the other one private:

```typescript
const TAX_RATE = 0.2;

/** Adds the sales tax to a price. */
export function priceWithTax(priceInCents: number): number {
  return priceInCents + taxInCents(priceInCents);
}

function taxInCents(priceInCents: number): number {
  return Math.round(priceInCents * TAX_RATE);
}
```

Bad:

```typescript
import { CartItem } from "./cart-item";

/** The items a customer has chosen but not yet ordered. */
export class ShoppingCart {
  private totalPrice(): number {
    // ...
  }

  /** Tells whether the customer pays for delivery. */
  deliveryCharge(): DeliveryCharge {
    return this.totalPrice() >= FREE_DELIVERY_MINIMUM ? "free" : "charged";
  }

  /** Restores the cart from the items saved on the last visit. */
  constructor(savedItems: CartItem[]) {
    this.items = savedItems;
  }

  private items: CartItem[];
}

/** The order value, in cents, from which delivery is free. */
export const FREE_DELIVERY_MINIMUM = 5000;

/** Whether an order pays for its delivery. */
export type DeliveryCharge = "free" | "charged";
```
````

The index row of File layout changes with it, to say that the contents run from types to private functions.

### The other answers in their conventions

The decided answers that need no draft are written in by their changes as follows.

- **Answer 3** becomes `general/formatting-and-linting.md` with one convention: every project uses a formatter and a linter, and the project picks the tools. By D0045 it adds that configuring the linter to fit the conventions when the project sets it up is not weakening a check, while turning a rule off to get past a failure is. Change 6 builds it as such and says nothing about imports.
- **A formatter's imports**, by D0047, go into both conventions that meet there. File layout's section on imports says that the project sets up its formatter, and any linter rule that orders imports, to sort and group them as the section says, and that where the tool the project picked cannot be set up that way, the tool's order wins and the section holds in what the tool leaves open. Its reason, that keeping the language's groups lets the usual formatters do the ordering, already fits. Formatting and linting gains that setting up the formatter this way, like the linter, is not weakening a check, and links to the section. This is change 19, not part of change 6, which was already in review then, nor of change 10, which waits for the Commander.
- **Answer 4** becomes a new section of Naming: follow the naming style that is customary for the language, its case style and its file names. By D0045, where a language has no settled custom for file names, they are kebab-case, as every example already is, so the examples stay as they are.
- **Answer 5** becomes `general/frameworks.md` with one convention: where a framework imposes a structure, follow it, and follow the conventions in what it leaves open. The guide's paragraph on a more specific rule winning gains a sentence that points to it. By D0047, a framework imposes a structure when it requires it or when it is the framework's documented default layout, where layout means where files and folders go and how they are named. Any other documented habit of a framework counts as imposed only where the framework requires it. The convention says so, with D0047's example: a Laravel, Rails or ASP.NET MVC project keeps the framework's folders by kind, with topics inside them, and the layer rules still hold in it. Directories and the sentence in Architecture that layers sit inside each topic give way there, and the new convention names both, so that no change has to add a pointer to Architecture, which changes 9, 20 and 14 hold.
- **Answer 6** adds to Queries that a part of a query that cannot be bound, such as a sort column the user chose, is checked against a fixed list of allowed values, with a short example. By D0046 this holds for every query, in a structured layer as well as in a raw query.
- **Answer 7** adds to Data objects that outside data is checked as it is turned into a typed object, and changes `loadInvoices` in Architecture, which today gives the response a type with `api.get<InvoiceSummary[]>`, so that it checks the response instead. The check in the example is written by hand, so that the example names no library. By D0047, rows from a database are outside data too. Where the data access layer itself builds the typed object from a mapping that the project declares, as an ORM or an entity framework does for its entities, that mapping is the check, also when the query was raw. Where the layer hands the code a row as an associative array or another untyped value, or gives it a type only by a cast or a generic, the adapter checks the row as it turns it into a typed object. Data objects says this beside its list of outside data, and the sentence in Queries on rows returned as associative arrays widens to rows typed by a cast or a generic, with a link to Data objects. The examples in Queries stay as they are, because Entity Framework builds `Customer` from its mapping in both, the raw one included.
- **Answer 9** adds to Test structure that a blank line may also appear inside a part, and rewords the agents' reason that "blank lines are enough to show the parts", as D0046 says.
- **The readings** of D0046 add one sentence each: in Architecture, that layers sit inside each topic, which change 4 wrote in, and in File layout, that imports are sorted by module path, which change 3 wrote in. The third, that screen code is frontend wherever it runs, goes in with the templates decision below.
- **Templates rendered on the server**, by D0047, go into the section of Architecture on reaching the backend through its API. Its opening says today that the frontend "calls the backend through its API", which a template rendered on the server does not do, so it is reworded: screen code is frontend wherever it runs and never calls backend code. Screen code that fetches its own data reaches the backend through its API. A template, or other screen code, that a controller or action renders on the server uses only the data that its controller or action hands it, as plain data types made for sharing and never the database's own types, such as ORM entities, and holds no query and no business rule. The controller or action is backend, and the layer rules hold for it. The section keeps its heading, because web-app Testing links to its anchor. Its examples keep the API example, as change 9 leaves it, and gain a pair for a template rendered on the server: in the good version a controller hands the template a list of the shared `InvoiceSummary`, and in the bad version it hands the template the ORM entity `Invoice`. A framework whose view takes a typed model, such as ASP.NET Core MVC with a Razor view and its `@model` line, fits best. Laravel's `view()` takes the template's data as an associative array, which would put the example against Data objects, so it is avoided. The good version needs a service that fills the shared type, as the frontend example already implies, so the controller does not reach past the service layer. This is change 20.
- **The web-app answer** of D0045 rewrites the opening of Theming, so that it says the shared theme holds for React, Angular and similar frameworks, and the light, dark and color-blind themes for every web app. The opening of Components stays as it is. Change 13 builds it.
- **Tests of screens**, by D0047, rewrite the opening of web-app Testing, so that it covers every test that renders the DOM, whatever the web app is built with, instead of tests "in React, Angular and similar frameworks". The rule on rendering once per test was written for a component test that renders one state. An end-to-end test that the convention now covers, such as one in a browser that loads one page after another, renders a DOM on every page, and read literally it would break the rule or be split into tests that share nothing but setup. The rule therefore keeps the option the Commander chose in D0023, "One render per test, with every check on that state in the same test", and gains one sentence for such a test: a page that a step of the flow loads counts as no render of its own, as the state after a click in a component test counts as none. That sentence is the Quartermaster's reading, recorded in D0048, and the Commander's to change. A first wording, one render of each state that a test checks, was withdrawn in review, because it let one component test render several states. The examples stay in React. Its line in the scope list gains globs only for names that set a test that renders the DOM apart, such as the folders of Cypress, Playwright and Rails system tests, as D0048 records. Globs for the test files of every language were weighed and dropped, because a backend's tests render no DOM and a scope never reaches further than the convention's opening (D0035). This is change 18, and it closes G0005.
- **G0009** renamed the component in the example of web-app Testing to `InvoiceSummaryCard`, and renders it from the shared DTO `InvoiceSummary` written as a plain object, instead of from the backend's `new Invoice(...)`. Change 1 wrote it in and closed G0009.

## Changes

The work is split into 20 changes, numbered so that the records can name them. Changes 18 to 20 were added when D0047 was recorded, and the others keep their numbers. Each one carries the index row, the scope line, the regenerated `seed/`, the design doc and the backlog edits it makes necessary. The Quartermaster records the decisions each change writes in, as the documentation rules say. The change that closes the last point of a backlog item deletes its file and its row in `docs/BACKLOG.md`. No change is `release:major`, because D0044 gives a breaking change `release:minor` until version 1.0, and the pull request of each breaking change says that it is breaking.

### Merged

- **1. Correct the frontend test example.** `web-apps/testing.md`, as above. Closed G0009. Title `docs: render the web-app test example from the shared DTO`, label `release:patch`.
- **2. Allow a blank line inside a part of a test.** `general/test-structure.md`, answer 9, with its reason reworded as D0046 says. Title `docs: allow a blank line inside a part of a test`, label `release:patch`.
- **3. Sort imports by module path.** `general/file-layout.md`, the reading of D0046. Title `docs: sort imports by module path`, label `release:patch`.
- **4. Say that layers sit inside each topic.** `general/architecture.md`, the reading of D0046. Title `docs: say that layers sit inside each topic`, label `release:patch`.
- **5. Follow each language's naming style.** `general/naming.md`, answer 4, with kebab-case file names where the language has no settled custom (D0045). Title `feat: follow each language's naming style`, label `release:minor`.
- **6. Add the formatting and linting convention.** New `general/formatting-and-linting.md`, answer 3, with the sentence on setting up a linter (D0045), and a sentence in the list of weakened checks in `general/testing.md` that points to it. Title `feat: add the formatting and linting convention`, label `release:minor`.
- **7. Let a framework's structure win.** New `general/frameworks.md` and a sentence in the guide, answer 5, with what "imposes" means by D0047. Closed G0007. Breaking, as its review found: a project that moved a framework's folders inside folders by topic no longer complies. Title `feat: let a framework's structure win over the conventions`, label `release:minor`.
- **9. Check outside data when it becomes a typed object.** `general/data-objects.md`, the example in `general/architecture.md` and the sentence on rows in `databases/queries.md`, answer 7, with database rows by D0047. Breaking. Title `feat: check outside data when it becomes a typed object`, label `release:minor`.
- **12. Check a part of a query that cannot be bound.** `databases/queries.md`, answer 6, for every query, in a structured layer too (D0046). Breaking. Title `feat: check a part of a query that cannot be bound`, label `release:minor`.
- **13. Hold the light, dark and color-blind themes for every web app.** The opening of `web-apps/theming.md` and its globs for server templates (D0045). Breaking. Title `feat: hold the light, dark and color-blind themes for every web app`, label `release:minor`.
- **18. Hold web-app Testing for every test that renders the DOM.** The opening of `web-apps/testing.md`, its rule on rendering once, and its globs (D0047, D0048). Closed G0005. Breaking. Title `feat: hold web-app testing for every test that renders the DOM`, label `release:minor`.
- **19. Set the tools up to order imports as File layout says.** The section on imports in `general/file-layout.md` and a sentence in `general/formatting-and-linting.md` (D0047). Breaking, as its review found: a project whose formatter can sort imports but has that turned off must now set it up. Title `feat: set up the formatter and the linter to order imports as File layout says`, label `release:minor`.
- **20. Hand a template rendered on the server only shared data types.** The section of `general/architecture.md` on reaching the backend through its API and its examples, by D0047 and the reading of D0046 that screen code is frontend wherever it runs. Breaking. Title `feat: hand a template rendered on the server only shared data types`, label `release:minor`.

### Ready to build now

These changes write the key decisions D0051 to D0054 into the conventions, and need no further answer. Changes 14 and 17 have merged since, and changes 15 and 16 are built. Each one below says what it writes, in the decision's own words where the words are the rule, and what it writes nothing on. Where the decision does not say in which section or file a rule goes, the study suggests one, and the builder may place it otherwise without changing the rule. Each new rule follows the guide's form, with its reason, and a reason that the decision does not give is the agents' and the Commander's to change, as `CLAUDE.md` asks. Changes 14, 15 and 17 touch different convention files and can be built at the same time. Change 16 comes after change 15, because both edit the paragraph of Testing that lists the ways to weaken a check, as [Order and building side by side](#order-and-building-side-by-side) says.

- **14. Settle the boundaries of topics and layers.** By [D0051](../decisions/2026-12-22.md#d0051-boundaries-in-architecture). It touches `conventions/general/architecture.md`, its row in the index in `conventions/README.md`, the size of the rules that load always in `docs/design/0005-rule-files.md`, and `seed/`. Architecture keeps its line in the scope list, `always`. It writes these rules:
  - **Where the rules between topics hold**, in the opening section "Respect import boundaries", where "Boundaries apply to topics" sits. The two rules between topics, that one topic imports another only through what it deliberately exposes and that topics do not import each other in a circle, hold between topics at the first level that is organized by topic. Between the subtopics of one topic they do not hold. The layer rules hold at every level. A topic that a framework spreads over its folders by kind, such as `app/Models/Billing/` and `app/Http/Controllers/Billing/`, is one topic, with a link to [Frameworks](../../conventions/general/frameworks.md).
  - **How a topic exposes its way in**, in "Import a topic only through its public way in", in place of "Expose it by whatever means the language has". Where a language can hide a file or a symbol from another topic of the same project, or has a customary mark for internal ones, as Python's leading underscore is, a topic uses it. Where it has neither and one file can re-export what others declare, as in TypeScript and JavaScript, a topic exposes its way in through one entry file at its root, and other topics import only that file. The sentence "This asks for no interface or port per topic" and the Python example stay. The change writes nothing for a language that has neither, such as PHP, which D0051 leaves undecided and [G0016](../backlog/G0016-no-way-in-for-a-topic-where-a-language-can-neither-hide-nor-re-export.md) logs. D0051 names no file name for the entry file, so the rule names none. An example may use `index.ts`, which is the custom in TypeScript, and says that the name is the example's.
  - **Adapters for outside services**, in "Reach each layer through the one above it", beside the paragraph that makes the repository interface the database's port. The port of an outside service other than the database sits in the layer that calls it, and any layer may own one. The database's port stays the repository interface. The adapter of such a service belongs to no layer: it imports its port, domain objects and DTOs and nothing else from the layers, and only start-up code and tests import the adapter itself. The change writes nothing that bars a controller from using such a port, because D0051 does not.
  - **DTOs**, in the same section, beside the sentence that domain objects belong to no layer. DTOs belong to no layer, and every layer may import them. The rules between topics still hold for another topic's DTO.
  - **ORM entities**, in the same section. An ORM entity that is a typed object as Data objects asks is a domain object, and each backend layer may import it. The ORM's client is the data layer, and only the repository layer calls it: its context or session, a query that has not run, and in an active-record ORM the entity's own query and persistence methods. The frontend, a template included, never takes an entity, which the section on the frontend already says. The change writes nothing on whether a controller may hold an entity, which is K1 of [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md), and must not add the sentence that a controller does not import an entity, which the Proofmaster struck as a rule the Commander did not state. It writes nothing on an entity that is not a typed object, such as an Eloquent model, or on reading a lazily loaded relation outside the repository layer, which [G0017](../backlog/G0017-orm-entities-that-are-not-typed-objects-and-lazy-loading.md) logs.
  - **Enums and constants**, in "Reach the backend from the frontend through its API", beside "Plain data types made for sharing are the only thing the two share". An enum that a shared DTO uses is shared with it. It is defined with the shared types, not in backend code, and is never the database's own enum. Constants are not shared: a value that both sides need reaches the frontend through the API.

  Its index row can say that the boundaries between topics hold at the first level organized by topic, through each topic's way in. The change closes G0001, deleting its file and its row in `docs/BACKLOG.md`, and leaves G0016 and G0017 open. It is breaking for a TypeScript or JavaScript topic that other topics import by its files, and borderline for a service that calls `save()` on an active-record model and for code other than start-up code and tests that imports an adapter itself, as D0051 says, so by D0044 it takes `release:minor` and its pull request says that it is breaking. Title `feat: settle where the boundaries of topics hold and what each layer may import`, label `release:minor`.
- **15. Settle mocks, coverage and test files.** By [D0052](../decisions/2026-12-22.md#d0052-mocks-the-coverage-check-and-where-tests-live). It touches `conventions/general/testing.md`, `conventions/general/directories.md` and `conventions/general/test-structure.md`, their rows in the index in `conventions/README.md` where they change, the size of the rules that load always in `docs/design/0005-rule-files.md`, and `seed/`. No line in the scope list changes. Where tests live is chosen before the test file exists, so by D0033 it goes into Directories, which loads always, and not into Test structure, which loads for source files. It writes these rules:
  - **What a unit test mocks**, in the definition of a unit test in "Follow the testing pyramid" in Testing. A unit test uses real domain objects and DTOs, and mocks everything else that it is not trying to test. Whatever reaches an edge is still mocked, also when a domain object could reach it. The reason rests on the shared helpers of D0024, which create common objects that are real ones. The examples stay as they are.
  - **The coverage check**, in "Focus on 80% code coverage" in Testing, whose heading stays, because the list of weakened checks links to its anchor. The 80% mark is a check: the project has a check that fails when a run of all its tests covers less than 80% of the lines of the project as a whole, or of the statements where the tool counts no lines. What is counted is the code the project wrote, set when the check is set up. The change writes no leave to add a coverage tool to a project, because D0052 gives none: adding a dependency stays the Commander's in each project.
  - **What is counted**, in the paragraph of "Never weaken a check to get past a failure" that lists the ways to weaken a check, where "leaving code out of the count to meet it" sits today. Leaving generated or third-party code and the tests themselves out when the check is set up is not weakening a check. Changing the count to get past a failure is. This sits beside the sentence on configuring a linter, which it follows.
  - **Where tests live and how they are named**, in Directories, in a section of its own. Tests live and are named as the language, its build and test tools and the framework do it, and this wins over Directories. Inside a separate test tree the tests are organized by the topics of the code. Where there is no settled custom, a test sits beside the code it tests, and a test of more than one file sits with its topic. There a test file carries the name of the file it tests and the suffix the project's test tool documents, with one suffix across the project.
  - **Tests and the size of a directory**, in "Split a topic that grows too big" in Directories. Test files count toward the prompt of about 10 files in a directory. A language whose tests sit beside their code so reaches the prompt sooner than one with a separate test tree, and a test moves with its code when a directory is split.
  - **Shared test helpers**, in "Share helpers for common objects" in Test structure, in place of "File a shared helper by its topic, such as with the code for products". A shared helper sits with the tests of its topic. The link to Directories and the ban on a grab bag such as `helpers/` stay.

  The change writes nothing on how the mark is met where a project has more than one coverage tool, which suffix TypeScript and JavaScript test files take beyond the one the test tool documents, or whether tests and helpers stay out of what ships, which are K2, K3 and K4 of [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md). The rows of Testing and Directories in the index change, Testing's to say that 80% line coverage of a run of all the tests is a check, and Directories' to say where tests live. It closes G0002, deleting its file and its row in `docs/BACKLOG.md`. It is breaking for a project whose unit tests mock data objects, for a project with no coverage check or one below the mark, and for a TypeScript or JavaScript project that keeps its tests in a separate tree, so by D0044 it takes `release:minor` and its pull request says that it is breaking. It could be split into the Testing half and the half in Directories and Test structure, which share no convention file and could then be built side by side, but D0052 is one decision and closes one backlog item, so the study keeps it whole. Title `feat: settle what a unit test mocks, the coverage check and where tests live`, label `release:minor`.
- **16. Settle types in JavaScript and turning the type checker off.** By [D0053](../decisions/2026-12-22.md#d0053-types-in-jsdoc-and-turning-the-type-checker-off). It touches `conventions/general/types.md`, `conventions/general/docblocks.md` and `conventions/general/testing.md`, their rows in the index in `conventions/README.md` where they change, the size of the rules that load always in `docs/design/0005-rule-files.md`, because Testing loads always, and `seed/`. No line in the scope list changes. It comes after change 15. It writes these rules:
  - **Plain JavaScript**, in "Be explicit about types" in Types, where "Where the language allows it" sits. Types holds where the language has a place to write a type. Plain JavaScript has none, so where Docblocks already asks for a docblock, the JSDoc states the types of parameters, return values and properties, because the signature cannot. Nothing asks that a tool checks those types.
  - **The same rule from Docblocks**, in "Say what the signature cannot", with a link to Types: in plain JavaScript, the JSDoc states the types of parameters, return values and properties.
  - **Turning the type checker off**, in the paragraph of Testing that lists the ways to weaken a check. Turning the type checker off for a value or a line, to get past an error it reports, is weakening a check and needs the Commander's permission. That covers giving the value the type `any` or a counterpart that stops the checking, casting to one, and a comment that suppresses the error, such as `@ts-ignore`. Giving a value whose type is really not known a type that must be checked before use, such as `unknown`, and then checking it, is not weakening.
  - **A pointer from Types** to that paragraph of Testing: an `any` that gets past no error remains a matter of Types.

  The change writes nothing on JSDoc types beyond docblocks, on what is not public, on inline functions or on local variables, which is K5 of [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md). It writes nothing on a cast to a specific type that silences the checker, on a lowered setting of the checker, or on which counterparts of `any` stop the checking, and leaves the sentence of Types "Their counterparts in other languages count too" as it stands, which [G0018](../backlog/G0018-other-ways-to-silence-the-type-checker.md) logs. The row of Types in the index can say that plain JavaScript states its types in JSDoc. It closes G0003, whose check of outside data change 9 wrote in, deleting its file and its row in `docs/BACKLOG.md`. It is breaking for a plain JavaScript project whose docblocks carry no types, and the second point is a clarification, as D0053 says, so by D0044 it takes `release:minor` and its pull request says that it is breaking. Title `feat: write types in JSDoc in plain JavaScript and count turning the type checker off as a weakened check`, label `release:minor`.
- **17. Settle the structured ways and the databases covered.** By [D0054](../decisions/2026-12-22.md#d0054-structured-ways-rank-equally-and-queries-covers-every-database). It touches `conventions/databases/queries.md`, its row in the index in `conventions/README.md` if it changes, and `seed/`. Queries keeps its line in the scope list, `@source-files`, and the size of the rules that load always does not change. It writes these rules, in "Focus on structured data access":
  - **No order among the structured ways.** Queries sets no order among the structured ways: an ORM, an entity framework and another structured layer that binds its values rank equally, and a project that has more than one chooses. SQL with bound values through such a layer is structured, not a raw query.
  - **Every database.** Queries covers every database, as its opening says. For any query language, code goes through a structured layer where there is one, values from outside are bound or passed as typed values and never pasted into the query, and a part that cannot be bound is checked against allowed values. The definitions, the named tools and the examples stay SQL, and the convention says so. The opening, "How code queries a database, in any language", stays.

  The change writes nothing that limits Queries to SQL, which is K6 of [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md) and the Commander's alone. It closes G0006, whose part that cannot be bound change 12 wrote in, deleting its file and its row in `docs/BACKLOG.md`. By D0054 the first point allows what the text already allowed, and the second asks nothing that the opening did not already claim, but the second rewords rules that were written for SQL so that they hold for any query language, and a project that pastes values into a query that is not SQL could read the old wording as not meant for it. The Quartermaster therefore gives it `feat:` with `release:minor`, as for the other changes that reviews found breaking, and its pull request says that it may be breaking for such a project. Title `feat: rank the structured ways equally and hold queries for every database`, label `release:minor`.

### Waiting for the Commander

These changes wait for the Commander's edit of a draft and the rules in [Q0011](../questions/Q0011-rules-the-three-drafts-need.md).

- **8. Add the error-handling convention.** New `general/error-handling.md` with its index row and a `@source-files` line, answer 1. It waits for the Commander's edit of the draft and for E1 to E5. Title `feat: add the error-handling convention`, label `release:minor`.
- **10. Give every kind of member a place in a file.** `general/file-layout.md`, answer 8, with the import groups. It waits for the Commander's edit of the draft and for F1 to F7. Change 19, which also touched File layout's section on imports, has merged. Breaking. Closes G0004. Title `feat: give every kind of member a place in a file`, label `release:minor`.
- **11. Add the configuration convention.** New `general/configuration.md` with its index row and an `always` line, answer 2. It waits for the Commander's edit of the draft and for S1 to S5. It links to Data objects, where change 9 wrote the check into "Use typed objects, not associative arrays" without a section of its own, so the link keeps that anchor. Changes 5 and 6 have merged, so the last of changes 8 and 11 to merge closes G0008. Title `feat: add the configuration convention`, label `release:minor`.

Whichever change of the series merges last also deletes this study and its index row.

### Order and building side by side

Changes on the same convention file are built one after the other. Five changes have not merged: changes 15 and 16, which are ready, and changes 8, 10 and 11, which wait for Q0011. Of these, only changes 15 and 16 share a convention file: both edit `general/testing.md`, and in it the same paragraph of "Never weaken a check to get past a failure", which lists the ways to weaken a check. Change 15 changes what it says about the count of coverage, and change 16 adds turning the type checker off. They are built one after the other. Neither needs the other, so either may go first, and the study keeps change 15 first. Change 14 touches only Architecture and change 17 only Queries, and the changes they used to wait for, 9 and 20, have merged, so both can be built at once and beside changes 15 and 16. None of changes 8, 10 and 11 edits a convention file that changes 14 to 17 edit. None of the four needs a further split or another order: change 15 could be split, as it says, but that is not needed to build the others side by side.

The diagram shows the one order among the changes that have not merged. Every change not linked to another can be built at the same time as the rest, once what it waits for is answered.

```mermaid
flowchart LR
    subgraph ready["Ready to build"]
        c14["14 architecture group"]
        c15["15 testing group"] --> c16["16 types group"]
        c17["17 queries group"]
    end
    subgraph waiting["Waiting for Q0011"]
        c8["8 error handling"]
        c10["10 kinds of members"]
        c11["11 configuration"]
    end
```

Several files are shared by changes that are otherwise apart. They are handled like this:

- **The index in `conventions/README.md`.** Changes 8 and 11 each add a row in alphabetical order among the `general` rows, and changes 10 and 14 to 17 reword their topics' rows. Rows that sit next to each other conflict on a rebase: Architecture, which change 14 rewords, sits next to the place of change 11's Configuration row, Directories and Docblocks, of changes 15 and 16, sit next to each other and to the place of change 8's Error handling row, and Types, of change 16, sits next to Queries, of change 17. The conflict is resolved by hand, keeping both rows in index order.
- **The scope list.** Change 11 adds an `always` line, and change 8 adds a `@source-files` line, each in alphabetical order within its section. Changes 14 to 17 change no line. A conflict keeps every line.
- **The generated `seed/`.** A conflict in `seed/` is never resolved by hand. After a rebase, run `scripts/build-seed.sh`, commit `seed/`, and run `scripts/build-seed.sh --check` before the change is marked ready, as `CLAUDE.md` asks.
- **[Rule files](../design/0005-rule-files.md#where-each-convention-loads).** Changes 8 and 11 add rows to its table. Changes 11, 14, 15 and 16 change a convention that loads always, so each changes the size it gives for those rules, in the same sentence, which conflicts on a rebase. The size is counted again on the last rebase of each, by hand while [G0019](../backlog/G0019-size-of-the-always-loaded-rules-is-kept-by-hand.md) is open, and a conflict keeps every row.
- **The backlog, progress and the ledger.** Each closing change edits `docs/BACKLOG.md`, and each change adds its decisions at the end of the day's ledger and to the registry. The Quartermaster gives each decision its ID when it records it, in the order the changes merge, so that two branches never take the same ID.

## Questions

Every question this study raised is now either settled or logged. A logged question links its file, which holds its final rank and priority, and the study's own text on each is kept as it was raised. The Commander's answers are recorded in [D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version) and [D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names), and the Quartermaster's in [D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster), [D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers) and D0051 to D0054. Two questions are still open, both in the Commander's queue: the rules the three drafts need, [Q0011](../questions/Q0011-rules-the-three-drafts-need.md), and the points the key decisions leave to the Commander, [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md).

### Key decisions

The twelve key decisions fell into four groups by topic, each logged as a question with rank R3 and priority P4. The study suggested for each point the answer nearest to what the Commander had said or shown in the examples, and where nothing pointed either way, the one that adds least. The Quartermaster settled each group with that suggestion as a fresh Proofmaster's attack changed it, and the two agreed in the first round each time. Where the decision differs from the suggestion, the paragraph says so and why. Each decision is the Commander's to change, and the six points that the attacks found to be direction or taste are logged for the Commander as [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md), with rank R1 and priority P4. No change waits for them.

#### Architecture

- **Area:** Conventions.
- **Question:** Between which parts do the boundary rules hold, and what may each layer and the frontend import: do they hold between subtopics, how does a topic expose its way in, where do adapters for outside services sit, are DTOs and ORM entities importable by every layer, and may the frontend and the backend share enums and constants?
- **Settled in:** [D0051](../decisions/2026-12-22.md#d0051-boundaries-in-architecture), which answered Q0006. Change 14 writes it in and closes G0001. It leaves open the way in for a language that can neither hide nor re-export ([G0016](../backlog/G0016-no-way-in-for-a-topic-where-a-language-can-neither-hide-nor-re-export.md)), entities that are not typed objects and lazy loading ([G0017](../backlog/G0017-orm-entities-that-are-not-typed-objects-and-lazy-loading.md)), and, for the Commander, whether a controller may hold an entity (K1 of Q0012).

**Boundaries between subtopics.** Architecture says that "Boundaries apply to topics, such as `billing` and `shipping`, to the layers inside a topic, and to the frontend and the backend." Directories splits a topic that grows too big "by the major subtopics of that topic", and says that the number of about 10 files "is a prompt to look, not a limit". The options were the rules between topics at every level, only between topics at the first level organized by topic, or only where a split was meant as a boundary. At every level, each split would create a boundary, so `invoices` and `payments` that use each other would have to be restructured when `billing` is split. Only where a split was meant as a boundary needs a mark that two agents can read differently.

Decided as suggested: the way in and the ban on circles hold between topics at the first level that is organized by topic, and not between the subtopics of one topic, while the layer rules hold at every level. D0051 adds that a topic that a framework spreads over its folders by kind is one topic.

**What a topic exposes.** Architecture says: "Import another topic only through what it deliberately exposes, never its internal files. Expose it by whatever means the language has. This asks for no interface or port per topic." Its example uses Python's leading underscore. TypeScript and JavaScript have no such means, because a file exports what its own topic uses. The options were one entry file per topic where the language has no means, the configuration of a boundary tool, a docblock tag such as `@internal`, or leaving it to each project. A boundary tool is a new dependency in each project and hides what is exposed from the code. Nothing checks a docblock tag across topics without a tool. Leaving it to each project lets two agents differ.

The suggestion was one entry file at the topic's root wherever the language has no means. The Proofmaster showed that this cannot be carried out in PHP, in C# inside one assembly or in Rails, and that the word "hide" made the convention's own Python example wrong. Decided instead: a topic uses the language's means to hide a file or a symbol, or its customary mark for internal ones, as Python's leading underscore is. Where the language has neither and one file can re-export what others declare, as in TypeScript and JavaScript, the topic exposes its way in through one entry file at its root. A language with neither, such as PHP, is not decided, and G0016 logs it.

**Adapters and DTOs in the layers.** Architecture names the ports at the edges: "a database, a payment provider, an outside API or file storage". It places only the database adapter, behind a repository, and says that "Domain objects belong to none of these layers, and each of them may import them." Its own example has `ReportArchive` use the port `FileStorage`, and the example in Design principles has `OrderService` use the port `Notifier`. Data objects defines DTOs beside domain objects. The options were the port in the layer that uses it with the adapter at the edge, adapters as a layer of their own that controllers may call, which gives a second way around the services, or leaving both to judgment.

The suggestion was the first, with the port normally in the service layer and controllers never importing an adapter. The Proofmaster showed that a port "in the layer that uses it" would move the repository interface, which is the database's port, into the service layer. Decided instead: the port of an outside service other than the database sits in the layer that calls it, and any layer may own one, while the database's port stays the repository interface. The adapter of such a service belongs to no layer: it imports its port, domain objects and DTOs and nothing else from the layers, and only start-up code and tests import the adapter itself. Nothing bars a controller from using such a port. DTOs belong to no layer, and every layer may import them, as suggested, and the rules between topics still hold for another topic's DTO.

**ORM entities.** The repository layer "finds and saves domain objects, and hides how they are stored", and the data layer includes "the client of an ORM". The example in Queries returns `List<Customer>` straight from `shop.Customers` through the port `ICustomerDirectory`, so it treats the entity as a domain object. The options were entities as domain objects that every layer may import, entities kept in the data layer with repositories mapping them to domain objects, which costs a second class and a mapping per entity, or leaving it to the project. After the suggestion was written, two points were raised against it: with an active-record ORM, such as Laravel's Eloquent, Rails' Active Record or Django's models, the entity carries the query methods itself, and [D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers) already keeps entities out of templates.

Decided as suggested, with both points met: an ORM entity that is a typed object as Data objects asks is a domain object, and each backend layer may import it. The ORM's client is the data layer, and only the repository layer calls it: its context or session, a query that has not run, and in an active-record ORM the entity's own query and persistence methods. The frontend, a template included, never takes an entity. The Quartermaster also suggested that a controller does not import an entity. The Proofmaster struck it as a new rule, because the Commander's words in D0030 bar a controller only from the data layer and let every layer import domain objects. Whether a controller may hold an entity is K1 of Q0012. An entity that is not a typed object, such as an Eloquent model, and reading a lazily loaded relation outside the repository layer are G0017.

**Shared enums and constants.** Architecture says: "Plain data types made for sharing are the only thing the two share." The Commander chose, in D0030, "Only plain data types made for sharing". The options were sharing enums and constants, which goes past the Commander's words because constants are values and not data types, DTOs only, which leaves a DTO whose property has an enum type untyped in the frontend, or sharing the enums that a shared DTO uses and not constants.

Decided as suggested, the third: an enum that a shared DTO uses is shared with it. D0051 adds that it is defined with the shared types, not in backend code, and is never the database's own enum. Constants are not shared: a value that both sides need reaches the frontend through the API.

#### Testing

- **Area:** Conventions.
- **Question:** What does a unit test mock, is the 80% coverage mark a failing check and by which measure, and where do test files and shared test helpers live, how are they named, and do tests count toward the prompt to split a directory?
- **Settled in:** [D0052](../decisions/2026-12-22.md#d0052-mocks-the-coverage-check-and-where-tests-live), which answered Q0007. Change 15 writes it in and closes G0002, whose blank line inside a part change 2 wrote in. It leaves to the Commander how the mark is met with more than one coverage tool, the suffix of TypeScript and JavaScript test files, and whether tests and helpers stay out of what ships (K2, K3 and K4 of Q0012).

**What a unit test mocks.** Testing says that a unit test "mocks what it is not explicitly trying to test", in the Commander's words of D0023. Its unit test mocks `UnpaidInvoices`, where the amounts come from, while every example in Test structure uses real `Invoice`, `Payment`, `Address` and `Customer` objects. The Commander asked in D0024 for shared helpers "for things like creating common objects that are used throughout a lot of tests". The options were never mocking domain objects, DTOs and other plain data, mocking only what sits behind a port, which goes against the Commander's words because collaborators inside the project would run for real, or mocking everything and changing the examples, so that every test partly tests its own mocks.

Decided as suggested, the first: a unit test uses real domain objects and DTOs, and mocks everything else that it is not trying to test. D0052 adds that whatever reaches an edge is still mocked, also when a domain object could reach it.

**The coverage mark.** Testing says: "Focus on 80% code coverage as the mark to meet, for the project as a whole." It already counts "lowering the coverage mark or leaving code out of the count to meet it" as weakening a check. The option the Commander chose in D0027 said that "an older project far below 80% fails until it catches up". The options were a failing check at 80% with a named measure, a target only, which lets coverage fall, or leaving the measure to the tool, which differs between tools.

The suggestion was that the test run fails below 80% of the lines, or of the statements where the tool counts no lines. The Proofmaster showed that a threshold on "the project's test run" would fail every partial run, such as the single test that test-first work runs, and that the suggestion did not say what is counted. Decided instead: the project has a check that fails when a run of all its tests covers less than 80% of the lines of the project as a whole, or of the statements where the tool counts no lines. What is counted is the code the project wrote, set when the check is set up. Leaving generated or third-party code and the tests themselves out then is not weakening a check, and changing the count to get past a failure is. The decision gives no leave to add a coverage tool to a project.

**Where tests live.** Test structure says: "File a shared helper by its topic, such as with the code for products, and not in a grab bag such as `helpers/`." Its examples import `./invoice`, so the test sits beside the code. Directories prompts a look "at about 10 files in a directory". Answers 4 and 5 point to the customs of the language and the framework. The options were stating where tests and helpers live, which fights languages and frameworks that set their own places, such as Maven's `src/test/java`, or deferring to the language and the framework, which leaves TypeScript and JavaScript open.

The suggestion deferred to the language and the framework, put a test beside its code where the custom leaves the choice, and left helpers out of what ships. The Proofmaster showed that "the language and the framework" did not cover a build tool's layout such as Maven's, that a separate test tree is a folder by kind, which Directories rules out, and that leaving helpers out of what ships rests on no word of the Commander's. Decided instead: tests live and are named as the language, its build and test tools and the framework do it, and this wins over Directories. Inside a separate test tree the tests are organized by the topics of the code. Where there is no settled custom, a test sits beside the code it tests, a test of more than one file sits with its topic, and a test file carries the name of the file it tests and the suffix the project's test tool documents, with one suffix across the project. A shared helper sits with the tests of its topic. Test files count toward the prompt of about 10 files, as suggested.

#### Types

- **Area:** Conventions.
- **Question:** Does a plain JavaScript project write its types in JSDoc, and does using `any`, or a cast to it, to silence a type error count as weakening a check?
- **Settled in:** [D0053](../decisions/2026-12-22.md#d0053-types-in-jsdoc-and-turning-the-type-checker-off), which answered Q0008. Change 16 writes it in and closes G0003, whose check of outside data change 9 wrote in. It leaves open a cast to a specific type that silences the checker and a lowered setting of the checker ([G0018](../backlog/G0018-other-ways-to-silence-the-type-checker.md)), and, for the Commander, JSDoc types beyond docblocks (K5 of Q0012).

**Types in plain JavaScript.** Types says: "Where the language allows it, write the type out when the line does not show it, … and always write out the types of parameters, properties and return values." Docblocks names JSDoc as the format for JavaScript. The Commander's words in D0021 are "Where possible we should avoid usage of mixed/auto/any types and be explicit about the types a variable is." In D0026 the Commander twice chose to write out the types of small inline functions. The options were yes, which puts JSDoc types on every parameter, return value, property, inline function and variable whose line does not show the type, or no, so that a JavaScript project has no written types.

The suggestion was yes, by the same rule as Types, written into the general Types and not into a `javascript/` subject. The Proofmaster showed that asking JSDoc types of every function and variable is a new rule: D0021 reaches a language that has a place to write a type, and D0014 limits docblocks to what is public. Decided instead: Types holds where the language has a place to write a type. Plain JavaScript has none, so where Docblocks already asks for a docblock, the JSDoc states the types of parameters, return values and properties, because the signature cannot. Nothing asks that a tool checks them. It stays in `general/`, as suggested, which keeps G0010 from becoming real.

**`any` to silence an error.** Testing says: "Never weaken, skip or change a test or another check to get past a failure", and the Commander added in D0028 that "permission to weaken a check/skip a check must be presented to the commander". Its list of weakening names lint rules and the coverage mark but not the type checker. The options were that it counts and needs the Commander's permission like any weakened check, or that it is only discouraged by Types, which lets an agent pass a type error by adding `any`.

The suggestion was that it counts, together with "its counterpart in another language", such as `object` or `dynamic`. The Proofmaster agreed in substance, and showed that `object` is the wrong counterpart, because in C#, Java and Python it keeps the checking on, as `unknown` does in TypeScript, and that a suppression comment is the same act. Decided: turning the type checker off for a value or a line, to get past an error it reports, is weakening a check and needs the Commander's permission. That covers giving the value the type `any` or a counterpart that stops the checking, casting to one, and a comment that suppresses the error, such as `@ts-ignore`. Giving a value whose type is really not known a type that must be checked before use, such as `unknown`, and then checking it, is not weakening. An `any` that gets past no error remains a matter of Types.

#### Queries

- **Area:** Conventions.
- **Question:** Is an ORM preferred over another structured layer with bound values where a project has both, and does Queries cover databases that are not SQL?
- **Settled in:** [D0054](../decisions/2026-12-22.md#d0054-structured-ways-rank-equally-and-queries-covers-every-database), which answered Q0009. Change 17 writes it in and closes G0006, whose part that cannot be bound change 12 wrote in. Whether to limit Queries to SQL is the Commander's alone (K6 of Q0012).

**An ORM against bound SQL.** Queries asks to "Focus on querying a database through an ORM, an entity framework or another structured data access layer". The Commander's words in D0025 are "We should focus on using structured orm/pdo/entity frameworks when querying databases". The options were that the ORM is preferred where the project has one, or that the structured ways rank equally, which lets two agents pick differently but keeps the same safety, because both bind values.

Decided as suggested: Queries sets no order among the structured ways. An ORM, an entity framework and another structured layer that binds its values rank equally, and a project that has more than one chooses. SQL with bound values through such a layer is structured, not a raw query, which follows from the Commander naming PDO.

**Databases that are not SQL.** Queries opens with "How code queries a database, in any language", but every rule in it is about SQL: bound values, placeholders and raw SQL text. The tools the Commander named are all SQL tools. The options were that it covers every database, which seemed to need rules for other query languages that the Commander has not stated, or SQL databases only, which leaves a project with a document database without a rule on queries.

The suggestion was SQL databases only. The Proofmaster showed that the Commander's words in D0025 are "when querying databases", with no limit to SQL, that the SQL in the convention comes from the definitions and examples, which the agents wrote, and that a limit would leave injection into a document, search or graph database with no convention. Decided instead: Queries covers every database. For any query language, code goes through a structured layer where there is one, values from outside are bound or passed as typed values and never pasted into the query, and a part that cannot be bound is checked against allowed values. The definitions, the named tools and the examples stay SQL, and the convention says so.

#### Reach of the decided answers

A fifth group of key decisions held Conflicts 1, 3 and 5 below and the open point on what "imposes" means, and it was logged as Q0010, with rank R3 and priority P3, together with one more point, whether web-app Testing holds beyond component frameworks. The Quartermaster settled it with a fresh Proofmaster's attack in [D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers). The Proofmaster agreed with the suggestions on what "imposes" means, limited to the layout of files, and on tests of screens. Three decisions differ from what was suggested, each on the Commander's own recorded words:

- **A formatter's imports.** The suggestion was that the formatter wins wherever it differs from File layout. Instead the project sets up its formatter and linter to order imports as File layout says, and the tool wins only where it cannot be set up that way. Change 19 writes it in.
- **Templates rendered on the server.** The suggestion was that the rule on the API holds only where the frontend and the backend are separate programs. Instead such a template is frontend wherever it runs, takes only shared data types from its controller or action and never ORM entities, and has no test of separate programs. Change 20 writes it in.
- **Rows from the project's own database.** The suggestion drew the line at whether a query was raw. Instead the line follows who builds the typed object: a mapping the project declares is the check, also for a raw query, and a row typed only by a cast or a generic is checked by its adapter. Change 9 writes it in.

What "imposes" means goes into change 7, and tests of screens into change 18.

### Conflicts

`CLAUDE.md` says to ask about a conflict and not to resolve it. Each conflict below was written as a question, with the suggested rank R1, because each decides what a convention says, which `CLAUDE.md` leaves to the Commander and the chain of command places with the project's direction. How each now stands is said at its end.

1. **A formatter's imports against File layout.** Answer 3 lets the project pick its formatter, and many formatters sort and group imports in their own way. File layout asks for alphabetical order by module path within the language's groups. Which wins where the two differ, and does answer 5, written for frameworks, also cover tools such as a formatter? Settled in [D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers): the project sets up its formatter, and any linter rule that orders imports, to sort and group imports as File layout says, which is not weakening a check, and where the tool cannot be set up that way, its order wins. Change 19 writes it in.
2. **Setting up a linter against never weakening a check.** Answer 3 lets the project pick its linter, and common rule sets flag what the conventions ask for, such as written types that could be inferred, which D0021 and D0026 require. Testing counts "turning off a lint rule" as weakening a check, which needs the Commander's permission. Is configuring a linter to fit the conventions when a project sets it up a weakened check, or only turning a rule off to get past a failure? Answered in [D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names): configuring a linter to fit the conventions when a project sets it up is not weakening a check, and turning a rule off to get past a failure is. Change 6 writes it in.
3. **Checking database rows.** Answer 7 checks outside data when it is converted, and Data objects names "database rows" as outside data. Must rows from the project's own database be checked too, and does an ORM's mapping count as the check? The example in Queries returns entities without a check. Settled in [D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers): rows are outside data, a mapping the project declares, through which the data access layer builds the typed object, is the check, also for a raw query, and a row handed over untyped or typed only by a cast or a generic is checked by its adapter. Change 9 writes it in.
4. **Components and the shared theme beyond component frameworks.** The Quartermaster's reading for G0005 holds the web-app conventions for every web app. The Commander's words in D0020 limit two of them: "In languages such as React and Angular, we should focus on reusable components" and "we should create theming in similar libraries". Only light and dark themes and color blindness are stated "when building webapps", and the DOM rendering of D0023 has no limit. D0020 also records the reading that "in similar libraries" means React, Angular and similar frameworks. Do components and the shared theme hold for every web app, or only the other rules? Answered in [D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names): components and the shared theme stay limited to component frameworks, and the light, dark and color-blind themes hold for every web app. Change 13 writes it in.
5. **Server-rendered templates and the API.** Architecture says that the frontend "calls the backend through its API and never imports backend code", the reading says that screen code is frontend wherever it runs, and the reading of G0005 brings server-rendered apps in. In Laravel, Rails, Django or ASP.NET MVC a controller hands a template its data, often ORM models, with no API call. Does the rule on the frontend and the backend hold for such templates, and does answer 5 exempt them because the framework imposes that structure? Settled in [D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers): such a template is frontend, calls no backend code, uses only the data its controller or action hands it, as shared data types and never ORM entities, and holds no query and no business rule. The controller or action is backend, and answer 5 does not exempt the template, because a framework's habits other than the layout of files count as imposed only where the framework requires them. Change 20 writes it in.
6. **Types before constants.** Answer 8 puts "types after imports, then module-level values", so types come before constants. The Commander's words in D0018 say "constants should be at the top of the file". Answer 8 is the later word, but the two differ. Is it confirmed that types come first? Now F1 in [Q0011](../questions/Q0011-rules-the-three-drafts-need.md).
7. **A blank line inside a part against the reason for blank lines.** Answer 9 allows a blank line inside a part. The option the Commander chose in D0022 gave as its reason that blank lines between the parts keep the structure visible, and Test structure says "Blank lines are enough to show the parts". The change rewords the agents' reason. Should anything keep the parts visible, or does the reason simply change? Settled in [D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster): the reason is reworded to fit answer 9, and nothing more is asked.

### Open points of the answers

These points were left open by answers that are otherwise decided, and were raised with the suggested rank R1, for the same reason as the conflicts. How each now stands is said at its end.

- **A part that cannot be bound in a structured layer.** Answer 6 is about raw queries, but a structured layer that takes a column name as text, such as an ORM's dynamic order by, has the same opening. Does the check against allowed values hold for every query or only for raw ones? Settled in [D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster): it holds for every query.
- **What "imposes" means.** Answer 5 lets a framework win "where it imposes a structure". Laravel offers a layout by kind as its default but lets a project change it, and Rails relies on its layout to load code. Does a default that can be changed count as imposed? Settled in [D0047](../decisions/2026-12-22.md#d0047-reach-of-the-decided-answers): a framework imposes a structure when it requires it or when it is the framework's documented default layout of files and folders and their names, and another documented habit only where the framework requires it. Change 7 writes it in.
- **Import groups.** G0004 also asks which groups apply in a language that has none of its own, such as TypeScript. The reading on module paths does not answer it. The example in web-app Testing already puts packages before the project's own files, in two groups. Now F7 in [Q0011](../questions/Q0011-rules-the-three-drafts-need.md).
- **Naming custom.** Answer 4 follows each language's customary style, but some languages have no settled custom for file names. TypeScript projects use both `invoice-service.ts` and `InvoiceService.ts`, and React projects often name a component file in PascalCase, while every example here, including the React component `text-field.tsx`, uses kebab-case. Where the custom is not settled, what holds, and do the examples change? Answered in [D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names): such file names are kebab-case, so the examples stay as they are. Change 5 writes it in.

### Rules the drafts need

Each point marks a place in a draft where the answer does not state a rule. They block changes 8, 10 and 11. They are logged together as [Q0011](../questions/Q0011-rules-the-three-drafts-need.md), with rank R1 and priority P3, in the Commander's queue with the Quartermaster's suggested fill-ins. The drafts keep their markers until the Commander answers.

**Error handling (change 8):**

- **E1.** What counts as a failure? May an expected outcome, such as no invoice with that number or a declined card, be a normal return value, such as `null`, an empty result or a result object, or must it be an error? Is the writer's reading confirmed that a special value such as `null`, `-1` or `false` never reports a failure?
- **E2.** What counts as acting on an error? The draft names answering the user and trying again as examples. Is wrapping an error in another one that adds context, such as an adapter that turns a provider's error into the error of its port, acting on it?
- **E3.** Is logging an error and carrying on a way of swallowing it? May code log an error and pass it on, which can log one failure many times?
- **E4.** Does a project define error types of its own? The draft says nothing and its examples use them. This needs an answer only if the Commander wants a rule.
- **E5.** In a language that has both exceptions and an error type, such as Swift or Kotlin, which one reports a failure?

**Secrets and configuration (change 11):**

- **S1.** Where is a secret kept instead, such as in the environment, a secret manager or a local file that Git ignores, and how does code get it?
- **S2.** May the repository hold a template that names the settings without their values, such as `.env.example`, and made-up secrets for tests?
- **S3.** What happens when a secret was committed: must it be replaced?
- **S4.** How does the rest of the code get the typed object: passed in by the start-up code that connects the parts, as Architecture describes, or imported from the one place?
- **S5.** May settings that are not secret be committed, such as a file per environment?

**File layout (change 10):**

- **F1.** Types come before constants, which differs from the Commander's words in D0018, as Conflict 6 asks. The Quartermaster suggests constants first and then types, as D0018 says.
- **F2.** Where do module-level variables go: before, after or among the constants?
- **F3.** Where do static methods go: with the other statics before the constructor, or first among the functions of their visibility?
- **F4.** Where does each class go when a file holds several, and where do classes go among a module's functions?
- **F5.** Where does a type declared inside a class go?
- **F6.** Which kinds count as types: interfaces, type aliases, enums? An enum in TypeScript is also a value.
- **F7.** Which import groups apply in a language that has none of its own, such as TypeScript? This is the open point on import groups above. The Quartermaster suggests packages first and then the project's own files, as the examples show. By D0047 the project's formatter and linter are then set up to those groups too, which change 19 asks in general terms.

### Release labels

The question on release labels is answered in [D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version): until the Commander declares version 1.0, a breaking change takes `release:minor`. Every change of the split is labeled that way, and the breaking points are marked in [Where each point goes](#where-each-point-goes).

## Risks and out of scope

### Risks

- **Breaking changes in minor versions.** By D0044, eleven changes of the series break compliant projects under a minor version number, seven of them already merged, and change 17 may break a project that pastes values into a query that is not SQL. A project that updates from one minor version to the next can become non-compliant, so the release notes and the Quartermaster's report have to say which changes break.
- **Rules that load always cost more context.** The new topics and additions were estimated to add 2,000 tokens to the 5,200 that loaded in every session when the study was first written. They come to roughly 7,300 with the changes merged so far, and changes 11, 14, 15 and 16 add more. The figure in Rule files is kept by hand ([G0019](../backlog/G0019-size-of-the-always-loaded-rules-is-kept-by-hand.md)).
- **Suggestions become conventions.** The twelve key decisions are settled by the chain of command in D0051 to D0054, so agents' choices go into the Commander's conventions. A later answer from the Commander that differs, such as on the six points of [Q0012](../questions/Q0012-points-the-key-decisions-leave-to-the-commander.md), costs another change, which may be a breaking one.
- **Shared files conflict.** The index, the scope list, the rule files design doc, the backlog and the ledger are touched by many changes. A conflict in `seed/` is resolved by running the generator, and the others by keeping every row.
- **Entry files in TypeScript.** The entry file per topic that D0051 asks of TypeScript and JavaScript can slow tests and bundles and make circular imports easy. A test that imports a topic's entry file loads everything the file re-exports, which costs the memory and CPU time that D0023 asks tests to mind. D0051 asks no entry file of PHP, where classes load by namespace and none is customary, and leaves such languages open as [G0016](../backlog/G0016-no-way-in-for-a-topic-where-a-language-can-neither-hide-nor-re-export.md).
- **Coverage as a check.** Older projects below 80% fail until they catch up, which the Commander accepted in D0027.
- **New tools in projects.** Answer 3, a coverage tool for the check of D0052, and a boundary tool where one is added, bring dependencies into projects that have none. D0052 gives no leave to add a coverage tool. Under the War Table's chain of command that is the Commander's decision in each project.
- **Examples must follow every convention.** Each new example has to meet Types, Docblocks, Naming and File layout as well, which reviewers check. The example of a template rendered on the server in change 20 also has to meet Data objects, which is why a framework whose views take an associative array is avoided.
- **Mappers that take a generic.** D0047 counts a mapping the project declares as the check of a row, and not a type given "only by a cast or a generic". Libraries such as Dapper's `Query<T>`, PDO's `FETCH_CLASS` or Go's `sqlx` build a typed object from a class or struct the project declares, but are called with a generic or a class name and check little or nothing. Change 9 drew the line: the layer builds the object itself when it constructs an object of a class that the project declares and fills it from the row, and a generic that only names the type of a row that the layer returns as it is does not.
- **Rendering once in a test that loads several pages.** Change 18 words the rule on rendering once so that it reads sensibly for an end-to-end test. A wording that lets each page count as its own render, or one that splits a flow into tests, could move the rule away from the option the Commander chose in D0023, so the Quartermaster reports the wording to the Commander as the agents' reading.
- **G0010 stays open.** No change here adds a language subject, so the gap stays as it is, and D0053 keeps JSDoc in the general Types, which keeps it from becoming real.

### New points found, not studied

- Suppression comments such as `@ts-ignore`, `# type: ignore` and `eslint-disable-next-line` are not named in the list of weakened checks. D0053 now names a comment that suppresses a type error, which change 16 writes in.
- Docblocks reads as asking for a docblock on every exported shared test helper.
- No convention covers logging, which E3 touches.
- Types asks for a written type where the line does not show it, which rules out Go's usual `value, err := call()`.
- No convention says whether a project may add a library to check outside data, such as a schema library.

### Out of scope

- The installer, the generator, the workflows and every other tool, including the declaration of subjects that depend on each other that G0010 asks for.
- New points beyond the 27 logged ones, which are listed above in one line each.
- Logging the questions, recording the decisions and editing the backlog and progress, which are the Quartermaster's.
- Running the installer on any project.
