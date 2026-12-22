---
id: "S0002"
title: Close the open points of the conventions
description: "How the 27 open points that a review of the conventions found are answered and written into the conventions: the answers already given, suggested answers to twelve key decisions, drafts for the Commander to edit, the release label of each point, and the split into small changes."
createdAt: 2026-12-22T06:27:18Z
updatedAt: 2026-12-22T06:45:47Z
---

# Close the open points of the conventions

## Request

`conventions/` is this repository's product: the code conventions that the Commander's projects share, installed into those projects as Claude Code rule files. The Commander asked for a review of the conventions "for things that are missing/contradictory/etc". A Proofmaster made the review and an Assayer validated it. It is logged as the gaps [G0001](../backlog/G0001-layers-and-boundaries-in-architecture.md) to [G0008](../backlog/G0008-topics-with-no-convention.md), which hold 25 open points, and two smaller gaps found along the way, [G0009](../backlog/G0009-frontend-test-example-uses-a-backend-domain-object.md) and [G0010](../backlog/G0010-subjects-that-depend-on-each-other.md).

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

The other questions are logged, as [Questions](#questions) shows.

## Current state

### The conventions

`conventions/` holds 14 topics in three subjects: ten in `general/`, one in `databases/` and three in `web-apps/`. The [guide to the conventions](../../conventions/README.md) sets their form: an H1 with the topic, one or two sentences on what it covers, and one H2 per convention with the rule first, in the imperative, then its reason and, where it helps, a short good and bad example. The guide holds the index, with one row per topic, `general` first and then the other subjects in alphabetical order. A relative link from a convention goes only to a convention in its own subject or in `general`.

Every convention traces back to the Commander's words, recorded in [D0012](../decisions/2026-12-21.md#d0012-hold-the-shared-code-conventions-in-one-folder-per-subject) to [D0030](../decisions/2026-12-21.md#d0030-import-boundaries). Each entry says which parts are the Commander's words and which are the agents' readings, reasons and examples, "the Commander's to change". The quotations in this study come from those entries.

### Where the conventions load

Each convention has one line in [seed-sources/scopes.txt](../../seed-sources/scopes.txt), and loads in one of three tiers ([D0033](../decisions/2026-12-21.md#d0033-scope-of-each-convention)):

- **Always**, when an agent that never opens a source file would still need it, or when the choice it governs is made before the file it lands in exists. This holds `architecture`, `design-principles`, `directories`, `naming` and `testing` in `general/`.
- **For source files**, through the shared list `@source-files`, when it governs how code is written inside a file. This holds `data-objects`, `docblocks`, `file-layout`, `types` and `test-structure` in `general/`, and `databases/queries.md`.
- **For one kind of file**, with globs of its own. This holds the three web-app topics.

The rules that load always come to about 5,200 tokens in every session. A new convention needs its line in the scope list, and `scripts/build-seed.sh` then regenerates `seed/rules/`, which is committed in the same change. [Rule files](../design/0005-rule-files.md#where-each-convention-loads) lists every convention with its tier and gives the size of the rules that load always, so a new topic makes that table untrue.

### Release labels and the version

`CLAUDE.md` gives a change to the conventions its label by what it does to a project that follows them: `release:major` for "a change or removal of a convention that makes a compliant project non-compliant", `release:minor` for "a new convention", and `release:patch` for "a clarification or a change of wording". The type is `feat:` for a new, changed or removed convention and `docs:` for a clarification. A change that alters only where a convention loads is a `fix:` with `release:patch`, unless it follows a change to what the convention covers, whose label it then takes ([D0035](../decisions/2026-12-21.md#d0035-release-label-of-a-scope-change)).

Every labeled merge publishes a release of its own, counted from the highest version that exists ([Releases](../design/0004-releases.md#versions)). The highest version was `v0.19.1` when this study was written. Until the Commander declares version 1.0, a breaking change, one that makes a compliant project non-compliant, takes `release:minor` instead of `release:major` ([D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version)). Each breaking change of this series therefore raises only the minor number, such as from `v0.19.1` to `v0.20.0`.

### The open points

The table shows how the 27 points are settled. Ten are answered by the Commander, three are the Quartermaster's readings, twelve are key decisions this study suggests answers for, and two are not among the 25.

| Item | Points | How each is settled |
| --- | --- | --- |
| G0001 | 7 | Where layers sit and screen code on the server are readings. Boundaries between subtopics, what a topic exposes, adapters and DTOs, ORM entities, and shared enums and constants are key decisions. |
| G0002 | 4 | A blank line inside a part is answer 9. What a unit test mocks, the coverage mark, and where tests live are key decisions. |
| G0003 | 3 | Checking outside data is answer 7. Types in plain JavaScript and `any` to silence an error are key decisions. |
| G0004 | 2 | Kinds with no place is answer 8. What imports are sorted by is a reading. |
| G0005 | 1 | Answered by the Commander in D0045, after the Quartermaster's reading was withdrawn. |
| G0006 | 3 | A part that cannot be bound is answer 6. An ORM against bound SQL and databases that are not SQL are key decisions. |
| G0007 | 1 | Answer 5. |
| G0008 | 4 | Answers 1 to 4. |
| G0009 | 1 | An example to correct, not one of the 25. |
| G0010 | 1 | A gap in the tools, not one of the 25. |

### What the work makes untrue

- The [index of conventions](../../conventions/README.md#index), whose rows describe each topic.
- The table and the size of the rules that load always in [Rule files](../design/0005-rule-files.md#where-each-convention-loads), for every new topic and for the web-app globs.
- `seed/rules/`, which is regenerated with every change.
- [BACKLOG.md](../BACKLOG.md), the backlog files and [PROGRESS.md](../PROGRESS.md), whose item waiting on the Commander lists G0001 to G0008.
- The label that `CLAUDE.md` gives a change that makes a compliant project non-compliant, which D0044 changes until version 1.0.

The installer's guide, `seed/code-conventions/README.md`, names `databases` as the subject that a project with no database leaves out. That stays true whatever the queries group decides. The installer's test names some conventions, and no change here renames or removes one.

## Approach

### How each answer is written in

Each answer goes into the convention it belongs to, in the form the guide sets: the rule first, then its reason, then examples where they help. The Commander's meaning is kept, and nothing is widened or filled in. Where the Commander gave no reason, the change writes the plain one and the Quartermaster tells the Commander that the reason is the agents' and theirs to change, as `CLAUDE.md` asks.

The work is split so that each change touches as few convention files as it can. Changes on different convention files are built at the same time. What is already decided is built first, and a change that needs an answer waits for it. The three texts that answers 1, 2 and 8 promise are drafted [below](#drafts-for-the-commander-to-edit), for the Commander to edit before their changes are built. Every place where a draft needs a rule that the answer does not state is marked and listed as a question, not filled in.

### Alternatives weighed

- **One change per backlog item.** It closes each item in one step, but G0003 alone touches Data objects, an example in Architecture, Types and Testing, and G0008 adds three topics and changes a fourth. Items would cross the same files, so their changes could not be built side by side. It was set aside for changes cut along convention files.
- **One change for everything.** It would give one review and one release. It would also be too large to review well, and it would hold the decided work back behind twelve open questions. It was set aside. Since D0044, it would also no longer save a run of major versions.
- **The framework rule in the guide or the pointer rule.** The guide, `conventions/README.md`, is not installed into projects, and the pointer rule is installer text that names no convention. Answer 5 has to reach the agents of a project, so it becomes a general convention that loads always. Putting it into Directories, where the conflict first shows, was set aside because answer 5 also covers names, imports and formatting.
- **Folding the new topics into existing ones.** Error handling does not fit Docblocks, which is about documentation. The secrets half of answer 2 does not fit Data objects. Formatting and linting is a choice made for a whole project before any file exists, while File layout loads for source files. Each becomes a topic of its own. Naming style goes into Naming, as answer 4 says.
- **Types in plain JavaScript in a `javascript/` subject.** A subject of its own would make G0010 real at once: a TypeScript project could leave it out and lose a rule that holds for it. The suggestion keeps it in the general Types.

### Where each point goes

The table gives every point its file, its line in the scope list, and the type and label that `CLAUDE.md` and D0044 give it. The last column says whether the answer, or the suggested answer, is breaking: whether it makes a project that follows today's text non-compliant. A breaking change to an existing convention is a `feat:`, and until version 1.0 it takes `release:minor`, like a new convention, which also asks something new of every project.

| # | Point | Item | Settled by | File | Scope line | Type and label | Breaking |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | Where layers sit | G0001 | Reading, D0046 | `general/architecture.md` | Unchanged | `docs:`, patch | No, because Directories already rules out folders by kind. |
| 2 | Screen code on the server | G0001 | Reading, D0046 | `general/architecture.md` | Unchanged | `docs:`, patch | By the reading no. A project that read the text the other way, such as server components that call a service, would become non-compliant. |
| 3 | Boundaries between subtopics | G0001 | Key decision | `general/architecture.md` | Unchanged | `docs:`, patch | No, the suggestion loosens. |
| 4 | What a topic exposes | G0001 | Key decision | `general/architecture.md` | Unchanged | `feat:`, minor | Yes, a TypeScript topic imported by its files. |
| 5 | Adapters and DTOs | G0001 | Key decision | `general/architecture.md` | Unchanged | `feat:`, minor | Yes, a controller that calls a payment adapter. |
| 6 | ORM entities | G0001 | Key decision | `general/architecture.md` | Unchanged | `docs:`, patch | No. |
| 7 | Shared enums and constants | G0001 | Key decision | `general/architecture.md` | Unchanged | `docs:`, patch | No, because constants are already outside "the only thing the two share". |
| 8 | What a unit test mocks | G0002 | Key decision | `general/testing.md` | Unchanged | `feat:`, minor | Yes, unit tests that mock data objects. |
| 9 | The coverage mark | G0002 | Key decision | `general/testing.md` | Unchanged | `feat:`, minor | Yes, a project with no failing check. |
| 10 | Where tests live | G0002 | Key decision | `general/test-structure.md`, `general/directories.md` | Unchanged | `feat:`, minor | Yes, where the language leaves the choice and tests sit away from their code. |
| 11 | A blank line inside a part | G0002 | Answer 9, with the reason reworded by D0046 | `general/test-structure.md` | Unchanged | `docs:`, patch | No, it loosens. |
| 12 | Checking outside data | G0003 | Answer 7 | `general/data-objects.md`, the example in `general/architecture.md` | Unchanged | `feat:`, minor | Yes, code that casts outside data to a type. |
| 13 | Types in plain JavaScript | G0003 | Key decision | `general/types.md` | Unchanged | `feat:`, minor | Yes, a JavaScript project without written types. |
| 14 | `any` to silence an error | G0003 | Key decision | `general/testing.md`, a pointer in `general/types.md` | Unchanged | `docs:`, patch | By the suggestion no, because D0028 already forbids weakening a check. Read strictly, yes. |
| 15 | Kinds with no place | G0004 | Answer 8 | `general/file-layout.md` | Unchanged | `feat:`, minor | Yes, a file with its types below its constants. |
| 16 | What imports are sorted by | G0004 | Reading, D0046 | `general/file-layout.md` | Unchanged | `docs:`, patch | By the reading no. A project that sorts by imported name would become non-compliant. |
| 17 | Web apps beyond component frameworks | G0005 | The Commander, D0045 | The opening of `web-apps/theming.md` | Theming also loads for server templates | `feat:`, minor, with the scope | Yes, a server-rendered app without the light, dark and color-blind themes. Components and the shared theme stay as they are. |
| 18 | An ORM against bound SQL | G0006 | Key decision | `databases/queries.md` | Unchanged | `docs:`, patch | No. |
| 19 | A part that cannot be bound | G0006 | Answer 6, its reach by D0046 | `databases/queries.md` | Unchanged | `feat:`, minor | Yes, a query, raw or through a structured layer, that takes a chosen column unchecked. |
| 20 | Databases that are not SQL | G0006 | Key decision | `databases/queries.md` | Unchanged | `docs:`, patch | No, the suggestion narrows. |
| 21 | A convention against a framework | G0007 | Answer 5 | New `general/frameworks.md` | New, `always` | `feat:`, minor | No, it loosens. |
| 22 | Error handling | G0008 | Answer 1 | New `general/error-handling.md` | New, `@source-files` | `feat:`, minor | A new convention. |
| 23 | Secrets and configuration | G0008 | Answer 2 | New `general/configuration.md` | New, `always` | `feat:`, minor | A new convention. |
| 24 | Formatting and linting | G0008 | Answer 3, with the linter setup of D0045 | New `general/formatting-and-linting.md` | New, `always` | `feat:`, minor | A new convention. |
| 25 | Naming style and file names | G0008 | Answer 4, with kebab-case file names by D0045 | `general/naming.md`, a new H2 | Unchanged, `always` | `feat:`, minor | A new convention in an existing topic. |
| 26 | The frontend test example | G0009 | Correction | `web-apps/testing.md` | Unchanged | `docs:`, patch | No. |
| 27 | Subjects that depend on each other | G0010 | Not here | None | None | None | Not closed by this work. |

The tiers of the new lines follow D0033. Error handling governs how code is written inside a function, so it loads for source files. Configuration loads always, because a secret lands in files outside the list of source files, such as `.env`, YAML and workflow files, and because reading configuration in one place is a choice of placement. Formatting and linting is chosen for the whole project before any file exists, and the framework rule governs structure and placement, so both load always. Naming already loads always, and a file name is chosen before the file exists.

The new rules that load always add an estimated 2,000 tokens to the 5,200 of today, counting the three new topics, the new section of Naming and the additions to Architecture and Testing.

Points 4, 5, 8, 9, 10, 12, 13, 15, 17 and 19 are breaking. By D0044 each is a `feat:` with `release:minor` until version 1.0, so no change of this series is `release:major`. Points 2, 14 and 16 are the borderline ones: each is labeled `release:patch` because it states what the old text already meant, but a project that read the old text the other way becomes non-compliant. Built as split below, the breaking points fall into changes 9, 10, 12, 13, 14, 15 and 16.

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

- **Answer 3** becomes `general/formatting-and-linting.md` with one convention: every project uses a formatter and a linter, and the project picks the tools. By D0045 it adds that configuring the linter to fit the conventions when the project sets it up is not weakening a check, while turning a rule off to get past a failure is.
- **Answer 4** becomes a new section of Naming: follow the naming style that is customary for the language, its case style and its file names. By D0045, where a language has no settled custom for file names, they are kebab-case, as every example already is, so the examples stay as they are.
- **Answer 5** becomes `general/frameworks.md` with one convention: where a framework imposes a structure, follow it, and follow the conventions in what it leaves open. The guide's paragraph on a more specific rule winning gains a sentence that points to it. What "imposes" means is part of [Q0010](../questions/Q0010-reach-of-the-decided-answers.md).
- **Answer 6** adds to Queries that a part of a query that cannot be bound, such as a sort column the user chose, is checked against a fixed list of allowed values, with a short example. By D0046 this holds for every query, in a structured layer as well as in a raw query.
- **Answer 7** adds to Data objects that outside data is checked as it is turned into a typed object, and changes `loadInvoices` in Architecture, which today gives the response a type with `api.get<InvoiceSummary[]>`, so that it checks the response instead. The check in the example is written by hand, so that the example names no library.
- **Answer 9** adds to Test structure that a blank line may also appear inside a part, and rewords the agents' reason that "blank lines are enough to show the parts", as D0046 says.
- **The readings** of D0046 add one sentence each: in Architecture, that layers sit inside each topic and that screen code is frontend wherever it runs; and in File layout, that imports are sorted by module path.
- **The web-app answer** of D0045 rewrites the opening of Theming, so that it says the shared theme holds for React, Angular and similar frameworks, and the light, dark and color-blind themes for every web app. The openings of Components and of web-app Testing stay as they are.
- **G0009** renames the component in the example of web-app Testing, such as to `InvoiceSummaryCard`, and renders it from the shared DTO `InvoiceSummary` written as a plain object, instead of from the backend's `new Invoice(...)`. Architecture already lets the frontend use a shared DTO, so this needs none of the open answers.

## Changes

The work is split into 17 changes, numbered so that the records can name them. Each one carries the index row, the scope line, the regenerated `seed/`, the design doc and the backlog edits it makes necessary. The Quartermaster records the decisions each change writes in, as the documentation rules say. The change that closes the last point of a backlog item deletes its file and its row in `docs/BACKLOG.md`. No change is `release:major`, because D0044 gives a breaking change `release:minor` until version 1.0.

### Ready to build now

These changes need no further answer. They touch different convention files, so all eight can be built at the same time. [Q0010](../questions/Q0010-reach-of-the-decided-answers.md) may later add a sentence to change 3, on a formatter's imports.

- **1. Correct the frontend test example.** `web-apps/testing.md`, as above. Closes G0009. Title `docs: render the web-app test example from the shared DTO`, label `release:patch`.
- **2. Allow a blank line inside a part of a test.** `general/test-structure.md`, answer 9, with its reason reworded as D0046 says. Title `docs: allow a blank line inside a part of a test`, label `release:patch`.
- **3. Sort imports by module path.** `general/file-layout.md`, the reading of D0046. Title `docs: sort imports by module path`, label `release:patch`.
- **4. Say that layers sit inside each topic.** `general/architecture.md`, the reading of D0046. Title `docs: say that layers sit inside each topic`, label `release:patch`.
- **5. Follow each language's naming style.** `general/naming.md`, answer 4, with kebab-case file names where the language has no settled custom (D0045). Title `feat: follow each language's naming style`, label `release:minor`.
- **6. Add the formatting and linting convention.** New `general/formatting-and-linting.md` with its index row and an `always` line, answer 3, with the sentence on setting up a linter (D0045). Title `feat: add the formatting and linting convention`, label `release:minor`.
- **12. Check a part of a query that cannot be bound.** `databases/queries.md`, answer 6, for every query, in a structured layer too (D0046). Breaking. Title `feat: check a part of a query that cannot be bound`, label `release:minor`.
- **13. Hold the light, dark and color-blind themes for every web app.** The opening of `web-apps/theming.md`, its line in the scope list and its row in the rule files design doc (D0045). The opening says that the shared theme holds for React, Angular and similar frameworks, and the light, dark and color-blind themes for every web app. Components and web-app Testing keep their openings and their globs. Theming gains globs for server templates, such as `**/*.{blade.php,cshtml,razor,erb,twig,j2,jinja,njk,hbs,ejs,liquid}`, which are the builder's to settle and travel with this change. Breaking. Closes G0005, if the Quartermaster agrees that web-app Testing keeps its opening, as D0045 leaves it. Title `feat: hold the light, dark and color-blind themes for every web app`, label `release:minor`.

### Waiting only for Q0010

These changes wait for nothing but the reach of the decided answers, which the Quartermaster settles with an attack.

- **7. Let a framework's structure win.** New `general/frameworks.md` with its index row and an `always` line, and the sentence in the guide, answer 5. It waits for what "imposes" means. Closes G0007. Title `feat: let a framework's structure win over the conventions`, label `release:minor`.
- **9. Check outside data when it becomes a typed object.** `general/data-objects.md` and the example in `general/architecture.md`, answer 7. It waits for whether database rows are checked, and comes after change 4 because both touch Architecture. Breaking. Title `feat: check outside data when it becomes a typed object`, label `release:minor`.

### Waiting for the Commander

These changes wait for the Commander's edit of a draft and the rules in [Q0011](../questions/Q0011-rules-the-three-drafts-need.md).

- **8. Add the error-handling convention.** New `general/error-handling.md` with its index row and a `@source-files` line, answer 1. It waits for the Commander's edit of the draft and for E1 to E5. Title `feat: add the error-handling convention`, label `release:minor`.
- **10. Give every kind of member a place in a file.** `general/file-layout.md`, answer 8, with the import groups. It waits for the Commander's edit of the draft and for F1 to F7, and also for Q0010 on a formatter's imports. It comes after change 3 because both touch File layout. Breaking. Closes G0004. Title `feat: give every kind of member a place in a file`, label `release:minor`.
- **11. Add the configuration convention.** New `general/configuration.md` with its index row and an `always` line, answer 2. It waits for the Commander's edit of the draft and for S1 to S5. It links to Data objects: if change 9 has merged and gave the check a section of its own, the link takes that anchor, and otherwise change 9 moves the link when it merges. The last of changes 5, 6, 8 and 11 to merge closes G0008. Title `feat: add the configuration convention`, label `release:minor`.

### Waiting for the key decisions

These changes write in the twelve key decisions once the chain of command has settled them.

- **14. Settle the boundaries of topics and layers.** `general/architecture.md`, the architecture group in [Q0006](../questions/Q0006-boundaries-in-architecture.md), and the sentence that screen code is frontend wherever it runs, which waits for Q0010 on server-rendered templates. It comes after changes 4 and 9. Breaking. Closes G0001. Title `feat: settle the boundaries between subtopics, layers, and frontend and backend`, label `release:minor`.
- **15. Settle mocks, coverage and test files.** `general/testing.md`, `general/test-structure.md` and `general/directories.md`, the testing group in [Q0007](../questions/Q0007-mocks-coverage-and-test-files.md). It comes after change 2. Breaking. Closes G0002. Title `feat: settle what a unit test mocks, the coverage check and where tests live`, label `release:minor`.
- **16. Settle types in JavaScript and `any`.** `general/types.md` and the list in `general/testing.md`, the types group in [Q0008](../questions/Q0008-types-in-javascript-and-any.md). It comes after change 15, which also touches Testing. Breaking. It closes G0003 if change 9 has merged, and otherwise change 9 closes it. Title `feat: write types in JSDoc in plain JavaScript and count any as a weakened check`, label `release:minor`.
- **17. Settle the structured ways and the databases covered.** `databases/queries.md`, the queries group in [Q0009](../questions/Q0009-structured-ways-and-databases-covered.md). It comes after change 12. Closes G0006. Title `docs: rank the structured ways equally and keep queries to SQL databases`, label `release:patch`.

Whichever change of the series merges last also deletes this study and its index row.

### Order and building side by side

Changes on the same convention file are built one after the other. The diagram shows those orders. Every change not linked to another can be built at the same time as the rest, once what it waits for is answered.

```mermaid
flowchart LR
    c3["3 imports"] --> c10["10 kinds of members"]
    c4["4 layers"] --> c9["9 outside data"]
    c9 --> c14["14 architecture group"]
    c2["2 blank lines"] --> c15["15 testing group"]
    c15 --> c16["16 types group"]
    c12["12 query parts"] --> c17["17 queries group"]
```

Several files are shared by changes that are otherwise apart. They are handled like this:

- **The index in `conventions/README.md`.** Changes 6, 7, 8 and 11 each add a row in alphabetical order among the `general` rows, and most other changes reword their topic's row. Rows that sit next to each other conflict on a rebase. The conflict is resolved by hand, keeping both rows in index order.
- **The scope list.** Changes 6, 7 and 11 add an `always` line, and change 8 adds a `@source-files` line, each in alphabetical order within its section. Change 13 changes the line of Theming. A conflict keeps every line.
- **The generated `seed/`.** A conflict in `seed/` is never resolved by hand. After a rebase, run `scripts/build-seed.sh`, commit `seed/`, and run `scripts/build-seed.sh --check` before the change is marked ready, as `CLAUDE.md` asks.
- **[Rule files](../design/0005-rule-files.md#where-each-convention-loads).** Changes 6, 7, 8, 11 and 13 add rows to its table or change them, and each new topic that loads always changes the size it gives for those rules. A conflict keeps every row, and the size is counted again on the last rebase.
- **The backlog, progress and the ledger.** Each closing change edits `docs/BACKLOG.md`, and each change adds its decisions at the end of the day's ledger and to the registry. The Quartermaster gives each decision its ID when it records it, in the order the changes merge, so that two branches never take the same ID.

## Questions

Every question this study raised is now either settled or logged. A logged question links its file, which holds its final rank and priority, and the study's own text on each is kept as it was raised. The Commander's answers are recorded in [D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version) and [D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names), and the Quartermaster's in [D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster).

### Key decisions

The twelve key decisions fall into four groups by topic. For each point, the suggestion is the answer nearest to what the Commander has said or shown in the examples, and where nothing points either way, the one that adds least. Each says whether it rests on the Commander's words, on the examples or on judgment.

#### Architecture

- **Area:** Conventions.
- **Question:** Between which parts do the boundary rules hold, and what may each layer and the frontend import: do they hold between subtopics, how does a topic expose its way in, where do adapters for outside services sit, are DTOs and ORM entities importable by every layer, and may the frontend and the backend share enums and constants?
- **Why it is needed:** Change 14 waits for it. It closes G0001.
- **Logged as:** [Q0006](../questions/Q0006-boundaries-in-architecture.md), with rank R3 and priority P4.

**Boundaries between subtopics.** Architecture says that "Boundaries apply to topics, such as `billing` and `shipping`, to the layers inside a topic, and to the frontend and the backend." Directories splits a topic that grows too big "by the major subtopics of that topic", and says that the number of about 10 files "is a prompt to look, not a limit".

- *At every level.* Every subtopic offers a way in, and subtopics never import each other in a circle. Each split then creates a boundary, so `invoices` and `payments` that use each other have to be restructured when `billing` is split, and splitting becomes costly.
- *Only between topics at the first level organized by topic.* Code from outside a topic uses its way in, and the subtopics of one topic import each other directly. A large topic can tangle inside.
- *Only where a split was meant as a boundary.* It needs a mark that says so, and two agents can read it differently.

Suggested: only between topics at the first level organized by topic, while the layer rules hold at every level. The examples name only top-level topics, a split that Directories asks for to keep a folder small should not cost a new boundary, and the third option cannot be applied the same way by two agents. This rests on judgment and on the wording of Directories.

**What a topic exposes.** Architecture says: "Import another topic only through what it deliberately exposes, never its internal files. Expose it by whatever means the language has. This asks for no interface or port per topic." Its example uses Python's leading underscore. TypeScript and JavaScript have no such means, because a file exports what its own topic uses.

- *One entry file per topic where the language has no means.* It costs one file per topic and re-exports kept in step with the code. In TypeScript, an entry file can make a bundler or test runner load more than it needs, and makes circular imports easy to create.
- *The configuration of a boundary tool.* It needs a tool, which is a new dependency in each project, while Architecture asks for one only "where the language or a tool makes it practical". What is exposed is then not visible in the code.
- *A docblock tag such as `@internal`.* It fits Docblocks, but nothing in TypeScript checks it across topics without a tool, and an internal file is public until someone marks it.
- *Leave it to each project.* Two agents then differ.

Suggested: where the language has no means, a topic exposes what other topics may use through one entry file at its root, named as the language names one, such as `index.ts`, and other topics import only from that file. It needs no tool and shows in one place what is "deliberately" exposed, which is the Commander's choice in D0030. With the suggestion above, only topics at the first level need one. This rests on judgment.

**Adapters and DTOs in the layers.** Architecture names the ports at the edges: "a database, a payment provider, an outside API or file storage". It places only the database adapter, behind a repository, and says that "Domain objects belong to none of these layers, and each of them may import them." Its own example has `ReportArchive` use the port `FileStorage`, and the example in Design principles has `OrderService` use the port `Notifier`. Data objects defines DTOs beside domain objects.

- *The port sits in the layer that uses it, normally the service layer, and its adapter sits at the edge like the data layer, reached only through its port. Controllers never import an adapter. DTOs, like domain objects, belong to no layer.* A controller that needs an outside service goes through a service, which is one more call.
- *Adapters are a layer of their own that controllers may call.* It is shorter, but it gives a second way around the services.
- *Leave both to judgment.* Two agents then differ.

Suggested: the first. The examples already show services that own the ports of outside services, and the reason Architecture gives for its layers, that "no code can go around the business rules in a service", holds for every outside service, not only storage. DTOs are named beside domain objects in Data objects, and the backend has to import the shared DTO it fills. This rests on the examples and the text.

**ORM entities.** The repository layer "finds and saves domain objects, and hides how they are stored", and the data layer includes "the client of an ORM". The example in Queries returns `List<Customer>` straight from `shop.Customers` through the port `ICustomerDirectory`, so it treats the entity as a domain object.

- *Entities are domain objects that every layer may import.* An entity changes with its table, and an ORM's lazily loaded relations can run queries from a service.
- *Entities stay in the data layer, and repositories map them to domain objects.* It costs a second class and a mapping per entity, and the example in Queries changes.
- *Leave it to the project.* Two agents then differ.

Suggested: entities are domain objects, and the ORM's client, such as the `DbContext`, stays in the data layer as Architecture already says. The example shows it, it adds nothing, and the frontend is already kept away from database types by the shared DTOs. The cost of lazy loading is judgment.

**Shared enums and constants.** Architecture says: "Plain data types made for sharing are the only thing the two share." The Commander chose, in D0030, "Only plain data types made for sharing", and the Quartermaster recorded that importing just a type of the backend is importing backend code "unless it is a type made for sharing".

- *Share enums and constants.* Constants are values, not data types, so this goes past the Commander's words.
- *DTOs only.* A DTO whose property has an enum type cannot be typed in the frontend without a copy of the enum.
- *Enums that a shared DTO uses are shared with it, and constants are not.* A constant needed on both sides, such as a maximum length, is kept twice or sent through the API.

Suggested: the third. An enum that a shared DTO uses is part of that plain data type, and constants are not data types, which are all the Commander's words name. This rests on the words. The cost to DRY is judgment, and the frontend can get such a constant through the API instead of keeping a copy.

#### Testing

- **Area:** Conventions.
- **Question:** What does a unit test mock, is the 80% coverage mark a failing check and by which measure, and where do test files and shared test helpers live, how are they named, and do tests count toward the prompt to split a directory?
- **Why it is needed:** Change 15 waits for it. It closes G0002 together with change 2.
- **Logged as:** [Q0007](../questions/Q0007-mocks-coverage-and-test-files.md), with rank R3 and priority P4.

**What a unit test mocks.** Testing says that a unit test "mocks what it is not explicitly trying to test", in the Commander's words of D0023. Its unit test mocks `UnpaidInvoices`, where the amounts come from, while every example in Test structure uses real `Invoice`, `Payment`, `Address` and `Customer` objects. The Commander asked in D0024 for shared helpers "for things like creating common objects that are used throughout a lot of tests".

- *Domain objects, DTOs and other plain data are never mocked.* A bug in a data object then fails the tests of other code too.
- *Only what sits behind a port is mocked.* Collaborators inside the project, such as another service, then run for real, which goes against the Commander's words.
- *Everything the test is not trying to test is mocked, and the examples change.* Every test builds mocks of its data, and partly tests its own mocks.

Suggested: the first. A unit test uses real domain objects, DTOs and other plain data, built with the shared helpers where they are common, and mocks everything else that it is not trying to test. The examples, written under the Commander's words, do so, and the helpers of D0024 create common objects, which are real ones. This rests on the examples and D0024.

**The coverage mark.** Testing says: "Focus on 80% code coverage as the mark to meet, for the project as a whole." It already counts "lowering the coverage mark or leaving code out of the count to meet it" as weakening a check. The option the Commander chose in D0027 said that "an older project far below 80% fails until it catches up".

- *A failing check at 80% with a named measure.* Every project sets a threshold in its coverage tool, and an older project fails until it catches up.
- *A target only.* Nothing stops coverage from falling.
- *The measure is left to the tool.* Tools differ, and some report several measures with none as the default.

Suggested: the mark is a check, so the test run fails when the line coverage of the project as a whole is below 80%, or its statement coverage where the tool counts no lines, as Go's does. Testing already treats the mark as a check, and the Commander chose the whole project after reading that an older project fails until it catches up. Lines are counted by every common tool and are what "code coverage" usually means. That the mark fails a check rests on the text and D0027. The choice of lines rests on judgment.

**Where tests live.** Test structure says: "File a shared helper by its topic, such as with the code for products, and not in a grab bag such as `helpers/`." Its examples import `./invoice`, so the test sits beside the code. Directories prompts a look "at about 10 files in a directory". Answers 4 and 5 now point to the customs of the language and the framework.

- *State where tests and helpers live and how they are named.* Two agents then agree, but the rule fights languages and frameworks that set their own places, such as Maven's `src/test/java`.
- *Defer to the language and the framework.* It fits answers 4 and 5, but TypeScript and JavaScript leave the choice open.

Suggested: tests live and are named as the language and the framework do it, such as `_test.go` files beside the code in Go or `src/test/java` in a Maven project. Where the custom leaves the choice, as in TypeScript, a test sits beside the code it tests, as the examples show. A shared helper sits with the tests of its topic and is left out of what ships, by whatever means the build has. Tests count toward the prompt of about 10 files, as the text reads, because the number only prompts a look. This rests on answers 4 and 5, the examples and the text of Directories. Keeping helpers out of what ships is judgment.

#### Types

- **Area:** Conventions.
- **Question:** Does a plain JavaScript project write its types in JSDoc, and does using `any`, or a cast to it, to silence a type error count as weakening a check?
- **Why it is needed:** Change 16 waits for it. It closes G0003 together with change 9.
- **Logged as:** [Q0008](../questions/Q0008-types-in-javascript-and-any.md), with rank R3 and priority P4.

**Types in plain JavaScript.** Types says: "Where the language allows it, write the type out when the line does not show it, … and always write out the types of parameters, properties and return values." Docblocks names JSDoc as the format for JavaScript. The Commander's words in D0021 are "Where possible we should avoid usage of mixed/auto/any types and be explicit about the types a variable is." In D0026 the Commander twice chose to write out the types of small inline functions, against the Quartermaster's lighter suggestion, though the option said that it is "unusual".

- *Yes.* JavaScript code then carries JSDoc types on parameters, return values, properties, inline functions and variables whose line does not show the type. It is heavy and unusual, and TypeScript's checker can read it.
- *No.* A JavaScript project has no written types, and Types does not apply to it.

Suggested: yes, by the same rule as Types, written into the general Types and not into a `javascript/` subject. JSDoc makes it possible, which is the Commander's "where possible", Docblocks already names JSDoc, and D0026 shows the Commander choosing written types where they are unusual. Keeping it in `general/` keeps G0010 from becoming real. This rests on the words and on D0026.

**`any` to silence an error.** Testing says: "Never weaken, skip or change a test or another check to get past a failure", and the Commander added in D0028 that "permission to weaken a check/skip a check must be presented to the commander". Its list of weakening names lint rules and the coverage mark but not the type checker.

- *It counts, and needs the Commander's permission like any weakened check.*
- *It is only discouraged by Types.* An agent can then pass a type error by adding `any`.

Suggested: it counts, together with the counterparts of `any` in other languages that Types already includes, and it joins the list in Testing, with a pointer from Types. A type checker is a check, and `any` added to get past its error turns the check off for that value, which is what D0028 forbids without permission. This rests on the words.

#### Queries

- **Area:** Conventions.
- **Question:** Is an ORM preferred over another structured layer with bound values where a project has both, and does Queries cover databases that are not SQL?
- **Why it is needed:** Change 17 waits for it. It closes G0006 together with change 12.
- **Logged as:** [Q0009](../questions/Q0009-structured-ways-and-databases-covered.md), with rank R3 and priority P4.

**An ORM against bound SQL.** Queries asks to "Focus on querying a database through an ORM, an entity framework or another structured data access layer". The Commander's words in D0025 are "We should focus on using structured orm/pdo/entity frameworks when querying databases".

- *The ORM is preferred where the project has one.* Two agents then agree.
- *The two structured ways rank equally.* Two agents can pick differently in a project that has both, but both bind values, so the safety the convention is for is the same.

Suggested: they rank equally. The Commander named PDO beside the ORM and the entity framework. This rests on the words.

**Databases that are not SQL.** Queries opens with "How code queries a database, in any language", but every rule in it is about SQL: bound values, placeholders and raw SQL text. The tools the Commander named are all SQL tools.

- *It covers every database.* The convention then needs rules for other query languages, such as what counts as raw and what as bound in a document database, which the Commander has not stated.
- *It covers SQL databases only.* A project with a document database gets no rule on queries, though ports and typed objects still hold for it.

Suggested: SQL databases only, said in the opening sentence. This rests on the words and the rules as written. That widening would need unstated rules is judgment.

#### Reach of the decided answers

A fifth group of key decisions holds Conflicts 1, 3 and 5 below and the open point on what "imposes" means. They are the Quartermaster's to settle with an attack, not the Commander's, and the Quartermaster's suggestions are in the question file.

- **Area:** Conventions.
- **Why it is needed:** Changes 7 and 9 wait only for it. Change 10 waits for it besides Q0011, and change 14 besides Q0006. It may add a sentence to change 3.
- **Logged as:** [Q0010](../questions/Q0010-reach-of-the-decided-answers.md), with rank R3 and priority P3.

### Conflicts

`CLAUDE.md` says to ask about a conflict and not to resolve it. Each conflict below was written as a question, with the suggested rank R1, because each decides what a convention says, which `CLAUDE.md` leaves to the Commander and the chain of command places with the project's direction. How each now stands is said at its end.

1. **A formatter's imports against File layout.** Answer 3 lets the project pick its formatter, and many formatters sort and group imports in their own way. File layout asks for alphabetical order by module path within the language's groups. Which wins where the two differ, and does answer 5, written for frameworks, also cover tools such as a formatter? Now part of [Q0010](../questions/Q0010-reach-of-the-decided-answers.md).
2. **Setting up a linter against never weakening a check.** Answer 3 lets the project pick its linter, and common rule sets flag what the conventions ask for, such as written types that could be inferred, which D0021 and D0026 require. Testing counts "turning off a lint rule" as weakening a check, which needs the Commander's permission. Is configuring a linter to fit the conventions when a project sets it up a weakened check, or only turning a rule off to get past a failure? Answered in [D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names): configuring a linter to fit the conventions when a project sets it up is not weakening a check, and turning a rule off to get past a failure is. Change 6 writes it in.
3. **Checking database rows.** Answer 7 checks outside data when it is converted, and Data objects names "database rows" as outside data. Must rows from the project's own database be checked too, and does an ORM's mapping count as the check? The example in Queries returns entities without a check. Now part of [Q0010](../questions/Q0010-reach-of-the-decided-answers.md).
4. **Components and the shared theme beyond component frameworks.** The Quartermaster's reading for G0005 holds the web-app conventions for every web app. The Commander's words in D0020 limit two of them: "In languages such as React and Angular, we should focus on reusable components" and "we should create theming in similar libraries". Only light and dark themes and color blindness are stated "when building webapps", and the DOM rendering of D0023 has no limit. D0020 also records the reading that "in similar libraries" means React, Angular and similar frameworks. Do components and the shared theme hold for every web app, or only the other rules? Answered in [D0045](../decisions/2026-12-22.md#d0045-web-app-scope-linter-setup-and-file-names): components and the shared theme stay limited to component frameworks, and the light, dark and color-blind themes hold for every web app. Change 13 writes it in.
5. **Server-rendered templates and the API.** Architecture says that the frontend "calls the backend through its API and never imports backend code", the reading says that screen code is frontend wherever it runs, and the reading of G0005 brings server-rendered apps in. In Laravel, Rails, Django or ASP.NET MVC a controller hands a template its data, often ORM models, with no API call. Does the rule on the frontend and the backend hold for such templates, and does answer 5 exempt them because the framework imposes that structure? Now part of [Q0010](../questions/Q0010-reach-of-the-decided-answers.md). With D0045, server-rendered apps come in only through the light, dark and color-blind themes, but the screen-code reading still reaches them.
6. **Types before constants.** Answer 8 puts "types after imports, then module-level values", so types come before constants. The Commander's words in D0018 say "constants should be at the top of the file". Answer 8 is the later word, but the two differ. Is it confirmed that types come first? Now F1 in [Q0011](../questions/Q0011-rules-the-three-drafts-need.md).
7. **A blank line inside a part against the reason for blank lines.** Answer 9 allows a blank line inside a part. The option the Commander chose in D0022 gave as its reason that blank lines between the parts keep the structure visible, and Test structure says "Blank lines are enough to show the parts". The change rewords the agents' reason. Should anything keep the parts visible, or does the reason simply change? Settled in [D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster): the reason is reworded to fit answer 9, and nothing more is asked.

### Open points of the answers

These points were left open by answers that are otherwise decided, and were raised with the suggested rank R1, for the same reason as the conflicts. How each now stands is said at its end.

- **A part that cannot be bound in a structured layer.** Answer 6 is about raw queries, but a structured layer that takes a column name as text, such as an ORM's dynamic order by, has the same opening. Does the check against allowed values hold for every query or only for raw ones? Settled in [D0046](../decisions/2026-12-22.md#d0046-readings-of-the-conventions-by-the-quartermaster): it holds for every query.
- **What "imposes" means.** Answer 5 lets a framework win "where it imposes a structure". Laravel offers a layout by kind as its default but lets a project change it, and Rails relies on its layout to load code. Does a default that can be changed count as imposed? Now part of [Q0010](../questions/Q0010-reach-of-the-decided-answers.md).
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
- **F7.** Which import groups apply in a language that has none of its own, such as TypeScript? This is the open point on import groups above. The Quartermaster suggests packages first and then the project's own files, as the examples show.

### Release labels

The question on release labels is answered in [D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version): until the Commander declares version 1.0, a breaking change takes `release:minor`. Every change of the split is labeled that way, and the breaking points are marked in [Where each point goes](#where-each-point-goes).

## Risks and out of scope

### Risks

- **Breaking changes in minor versions.** By D0044, seven changes of the series break compliant projects under a minor version number. A project that updates from one minor version to the next can become non-compliant, so the release notes and the Quartermaster's report have to say which changes break.
- **Rules that load always cost more context.** The new topics and additions add an estimated 2,000 tokens to the 5,200 that load in every session today.
- **Suggestions become conventions.** The twelve key decisions are settled by the chain of command, so agents' choices go into the Commander's conventions. A later answer from the Commander that differs costs another change, which may be a breaking one.
- **Shared files conflict.** The index, the scope list, the rule files design doc, the backlog and the ledger are touched by many changes. A conflict in `seed/` is resolved by running the generator, and the others by keeping every row.
- **Entry files in TypeScript.** The suggested entry file per topic can slow tests and bundles and make circular imports easy. It also fits PHP poorly, where classes load by namespace and no entry file is customary.
- **Coverage as a check.** Older projects below 80% fail until they catch up, which the Commander accepted in D0027.
- **New tools in projects.** Answer 3, and a boundary tool where one is added, bring dependencies into projects that have none. Under the War Table's chain of command that is the Commander's decision in each project.
- **Examples must follow every convention.** Each new example has to meet Types, Docblocks, Naming and File layout as well, which reviewers check.
- **G0010 stays open.** No change here adds a language subject, so the gap stays as it is, and the suggestion for JSDoc keeps it from becoming real.

### New points found, not studied

- Suppression comments such as `@ts-ignore`, `# type: ignore` and `eslint-disable-next-line` are not named in the list of weakened checks.
- Docblocks reads as asking for a docblock on every exported shared test helper.
- No convention covers logging, which E3 touches.
- Types asks for a written type where the line does not show it, which rules out Go's usual `value, err := call()`.
- No convention says whether a project may add a library to check outside data, such as a schema library.

### Out of scope

- The installer, the generator, the workflows and every other tool, including the declaration of subjects that depend on each other that G0010 asks for.
- New points beyond the 27 logged ones, which are listed above in one line each.
- Logging the questions, recording the decisions and editing the backlog and progress, which are the Quartermaster's.
- Running the installer on any project.
