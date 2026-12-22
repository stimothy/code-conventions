---
id: "G0034"
area: Conventions
summary: "The final review and the trial of the conventions found seven places where a rule cannot be applied without guessing, such as what counts as configuration and whether a secret in the environment may reach a browser build."
priority: C3
foundBy: Raider
createdAt: 2026-12-22T18:28:04Z
---

# Seven points on the conventions that the final review found unanswered

## Impact

At each point two readers can apply the conventions differently. None stops a project from following the conventions as written, and one of them, a secret that reaches a browser build, can do harm if guessed wrongly.

## Details

Three reviewers read the whole series together and a first-time user tried the conventions. Fresh Assayers confirmed these points, each of which needs a rule that nobody has stated:

- **What counts as configuration.** [Configuration](../../conventions/general/configuration.md) says that configuration comes from outside the code, and not which values have to. An address of an outside service is a constant in one example and a setting in another.
- **A secret in a browser build.** Configuration lets a secret be kept in the environment. Build tools put variables with a public prefix, such as `VITE_` or `NEXT_PUBLIC_`, into the code that ships to browsers.
- **Errors that pass through.** [Docblocks](../../conventions/general/docblocks.md#say-what-the-signature-cannot) asks for the errors that code can raise. It does not say whether an error that only passes through from a function it calls counts, and the examples of Error handling do it both ways.
- **Setting up the linter in an existing project.** [Formatting and linting](../../conventions/general/formatting-and-linting.md) speaks of when the project sets up its linter. It does not say whether taking up the conventions in an existing project counts.
- **An integration test of an outside service.** [Testing](../../conventions/general/testing.md) says what an integration test does with databases and caches, and not whether a test of an adapter for an outside HTTP service calls the live service, its sandbox or a local stand-in.
- **Built-in modules among the imports.** [File layout](../../conventions/general/file-layout.md#order-imports-alphabetically) has two groups, packages and the project's own files, and does not say where a built-in module such as `node:fs` goes.
- **A class beside functions.** The order of File layout has no place for a class in a module that also holds functions. G0030 is another hole in the same list.

A new case of the logging point in G0031 was found too: a loop over a batch that logs a failed item and goes on now breaks "never swallow an error".

## Proposed fix

Settle each point through the chain of command, as D0042 says for open points of the conventions, with the Commander for what is direction or taste, and write each answer into its convention in a change of its own.
