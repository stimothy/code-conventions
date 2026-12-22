# Conventions

This folder holds the code conventions that the maintainer's projects share, so that they are defined once and not again in every project. People and AI agents read the same files. This page is the [index](#index) and the guide to adding a convention. The conventions are also installed into projects as Claude Code rules, as [the installer's design](../docs/design/0006-installer.md) describes.

## Where a convention goes

The folder is flat, with one folder per subject:

- `general/` holds a convention that applies whatever the language, framework or tool.
- Any other convention goes in the folder of its subject, named in kebab-case, such as `typescript/`, `react/` or `github-actions/`. Whether the subject is a language, a framework, a tool or a platform makes no difference to where it goes. The index shows its kind.

A convention that holds for two subjects goes with the broader one, such as `javascript/` for a convention that also holds in TypeScript. The opening sentences of its topic name the other subject, so that people who work with that subject know it applies. When neither subject is broader, the maintainer decides.

A folder is created together with its first topic.

Sometimes a general convention needs a detail for one subject. The subject's file then holds only that detail and links to the general convention. Within that subject, the more specific rule wins. Where a framework imposes a structure, the framework wins over the conventions, as [Frameworks](general/frameworks.md) says.

## How a convention is written

Each topic has its own file, `<subject>/<topic>.md`, with the topic in kebab-case. The file has these parts:

1. An H1 with the topic.
2. One or two sentences that say what the topic covers, and any other subject it holds for.
3. One H2 per convention. Under it comes the rule first, in the imperative, and then the reason for it. A short good and bad example follows where it helps.

A relative link from a convention goes only to another convention in its own subject or in `general`, and never to this guide, because the conventions are installed into projects without this guide, and a project can leave other subjects out. Links to other sites and to a heading in the same file are not limited. Every line that opens or closes a code fence starts the line, outside any list item or quote, because `scripts/build-seed.sh` follows fences only there to tell example links from real ones, and refuses any other fence line.

A new convention also needs its line in `seed-sources/scopes.txt`, and `scripts/build-seed.sh` is run after any change to a convention, so that the rule files in `seed/rules/` stay current. Step 3 of [proposing a change](../CONTRIBUTING.md#proposing-a-change) has the details.

The example below shows the form only. It is made up, about an imaginary tea-brewing language, and is **not** one of the conventions.

````markdown
# Kettle temperatures

How temperatures are written in Teascript recipes.

## Name the unit

Write the unit after every temperature.

A bare number can be read as Celsius or Fahrenheit, and the wrong one ruins the tea.

Good:

```text
heat kettle to 80 celsius
```

Bad:

```text
heat kettle to 80
```
````

## Index

Every topic has a row here, `general` first and then the other subjects in alphabetical order. The kind is General, or what the subject is, such as Language, Framework, Tool or Platform. The topic links to its file.

| Subject | Kind | Topic | Description |
| --- | --- | --- | --- |
| `general` | General | [Architecture](general/architecture.md) | Focus on a plug-and-play architecture, with ports at the edges of your own code, so that what is plugged in can be replaced, and respect clear import boundaries between layers, between the topics at the first level organized by topic, each reached only through its way in, and between the frontend and the backend, with templates rendered on the server taking only shared data types. |
| `general` | General | [Configuration](general/configuration.md) | Keep secrets out of the repository, in the environment, a secret manager or a file that Git ignores, and read the configuration in one place into a checked, typed object that the start-up code passes in. |
| `general` | General | [Data objects](general/data-objects.md) | Represent domain objects and DTOs as typed objects with named properties, not as associative arrays or their equivalents, and check outside data as it becomes one. |
| `general` | General | [Design principles](general/design-principles.md) | Focus on DRY and SOLID when coding, with what each principle means. |
| `general` | General | [Directories](general/directories.md) | Organize directories by major topic, avoid grab bags, split a topic that grows too big into subdirectories by its major subtopics, and place and name tests as the language and its tools do, or beside their code. |
| `general` | General | [Docblocks](general/docblocks.md) | Document everything public or exported with a docblock in the format of the language, and say what the signature cannot. |
| `general` | General | [Error handling](general/error-handling.md) | Report a failure as an exception or the language's error type, never as a special value, catch an error only where the code can act on it, and never swallow one. |
| `general` | General | [File layout](general/file-layout.md) | Order imports alphabetically within the groups of the language, or where it has none within two groups, packages and then the project's own files, and order the contents of a file from constants and types to private functions. |
| `general` | General | [Formatting and linting](general/formatting-and-linting.md) | Use a formatter and a linter in every project, with the tools the project picks, and configure the linter to fit the conventions when the project sets it up. |
| `general` | General | [Frameworks](general/frameworks.md) | Where a framework imposes a structure, follow it, and follow the conventions in what it leaves open. |
| `general` | General | [Naming](general/naming.md) | Let names and well-scoped functions carry the meaning instead of comments, avoid abbreviations that are not well known, and follow each language's customary naming style, with kebab-case file names where it has no settled custom. |
| `general` | General | [Test structure](general/test-structure.md) | Write tests in the arrange, act, assert (AAA) format, lean on well-named private helpers, and share helpers for common objects. |
| `general` | General | [Testing](general/testing.md) | Work by TDD principles, follow the testing pyramid, weigh the merit, quality and cost of each test, check that a run of all the tests covers 80% of the lines in the count of each coverage tool, and never weaken a check to get past a failure. |
| `general` | General | [Types](general/types.md) | Avoid `mixed`, `auto` and `any` types where possible, be explicit about the type of a variable unless the same line already shows it, and always write out the types of parameters, properties and return values, which plain JavaScript states in the JSDoc that Docblocks asks for. |
| `databases` | Tool | [Queries](databases/queries.md) | Focus on querying any database through an ORM, an entity framework or another structured data access layer, which rank equally, rather than writing raw queries, and check a part of a query that cannot be bound against a fixed list of allowed values. |
| `web-apps` | Platform | [Components](web-apps/components.md) | Focus on reusable components instead of custom building every part of a web app built with React, Angular or a similar framework. |
| `web-apps` | Platform | [Testing](web-apps/testing.md) | Think about the time and memory of rendering the DOM in tests, and group it where possible without sacrificing quality, in every test that renders it: one render per test, with every check on that state in the same test. |
| `web-apps` | Platform | [Theming](web-apps/theming.md) | Support a light and a dark theme and a theme for each type of color blindness in every web app, and take colors from a shared theme in React, Angular and similar frameworks. |
