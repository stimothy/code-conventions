---
id: "G0031"
area: Conventions
summary: "Four points on the conventions were found while the open points were closed and are not answered: docblocks on shared test helpers, logging, Go's short declaration under Types, and adding a library to check outside data."
priority: C4
foundBy: Scout
createdAt: 2026-12-22T16:50:28Z
---

# Four points on the conventions found and not answered

## Impact

Each point is a place where a convention says nothing, or says something its writer may not have meant. A project that meets one has to guess, and two projects can guess differently. None stops a project from following the conventions as they are written.

## Details

The series that closed the 27 open points of the conventions found these points on the way. They were outside that series, so nobody studied or answered them:

- **Docblocks on shared test helpers.** [Docblocks](../../conventions/general/docblocks.md) reads as asking for a docblock on every exported helper that tests share.
- **Logging.** No convention covers logging. [Error handling](../../conventions/general/error-handling.md#never-swallow-an-error) touches it only by saying that logging an error and carrying on swallows it.
- **Go's short declaration.** [Types](../../conventions/general/types.md) asks for a written type where the line does not show it, which rules out Go's usual `value, err := call()`.
- **A library to check outside data.** No convention says whether a project may add a library, such as a schema library, to check outside data as [Data objects](../../conventions/general/data-objects.md#use-typed-objects-not-associative-arrays) asks.

Each is a question of what the conventions should say, which is the Commander's to answer.

## Proposed fix

Put the four points to the Commander, each with what holds today and a suggested answer, and write each answer into its convention in a change of its own.
