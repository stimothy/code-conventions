# Conventions

This folder holds the code conventions that the maintainer's projects share, so that they are defined once and not again in every project. People and AI agents read the same files. This page is the [index](#index) and the guide to adding a convention.

## Where a convention goes

The folder is flat, with one folder per subject:

- `general/` holds a convention that applies whatever the language, framework or tool.
- Any other convention goes in the folder of its subject, named in kebab-case, such as `typescript/`, `react/` or `github-actions/`. Whether the subject is a language, a framework or a tool makes no difference to where it goes. The index shows its kind.

A folder is created together with its first topic.

Sometimes a general convention needs a detail for one subject. The subject's file then holds only that detail and links to the general convention. Within that subject, the more specific rule wins.

## How a convention is written

Each topic has its own file, `<subject>/<topic>.md`, with the topic in kebab-case. The file has these parts:

1. An H1 with the topic.
2. One or two sentences that say what the topic covers.
3. One H2 per convention. Under it comes the rule first, in the imperative, and then the reason for it. A short good and bad example follows where it helps.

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

Every topic has a row here, `general` first and then the other subjects in alphabetical order. The kind is General, or what the subject is, such as Language, Framework or Tool. No convention has been added yet.

| Subject | Kind | Topic | Description |
| --- | --- | --- | --- |
