---
id: "B0019"
area: Conventions
summary: "Four places in the conventions disagree with or repeat another convention: a setting kept as a constant in Docblocks, an imported database connection in Architecture, a rule on rows repeated in Queries, and a sentence in File layout that reads two ways."
priority: C4
foundBy: Assayer
createdAt: 2026-12-22T18:28:04Z
---

# Four places where conventions disagree or repeat each other

## Impact

Each is small, and none makes a rule impossible to follow. An agent that reads two conventions together meets an example that the other convention would not write, or one rule in two wordings.

## Details

The final review found these, and a fresh Assayer confirmed each as polish:

- **Docblocks.** An example of [Docblocks](../../conventions/general/docblocks.md) exports `SESSION_TIMEOUT_MINUTES = 30` as a constant, and [Configuration](../../conventions/general/configuration.md) reads the same value as a setting.
- **Architecture.** Two examples of [Architecture](../../conventions/general/architecture.md) import a ready `database`, which would have had to read the configuration itself or import it, and Configuration asks that the start-up code pass it in.
- **Queries.** [Queries](../../conventions/databases/queries.md) restates the rule of [Data objects](../../conventions/general/data-objects.md#use-typed-objects-not-associative-arrays) on rows from a database, with less precision.
- **File layout.** [File layout](../../conventions/general/file-layout.md#order-the-contents-of-a-file) says that the rest of a class follows in the same order, and then that where a type declared inside a class goes is left to the custom of the language.

## Proposed fix

Use another constant in the Docblocks example, hand the connection in by the start-up code in Architecture, keep only the link in Queries, and except types declared in a class from the same order in File layout. None changes a rule.
