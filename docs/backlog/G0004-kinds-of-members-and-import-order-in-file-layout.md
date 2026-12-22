---
id: "G0004"
area: Conventions
summary: File layout has no place for several kinds of members, and does not say what imports are sorted by.
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-21T22:07:21Z
---

# Kinds of members and import order in file layout

## Impact

Agents that follow [File layout](../../conventions/general/file-layout.md) must guess where common members go, so files in one project end up ordered differently.

## Details

A review of the conventions that the Commander asked for confirmed this, and a fresh Assayer validated it. By D0042 each point below is settled by the chain of command, and the study [S0002](../study/S0002-close-the-open-points-of-the-conventions.md) says how.

- **Kinds with no place.** The order has no place for types and interfaces, module-level variables, static members, getters and setters, several classes in one file, or nested types. For a module without classes it is not said whether "public" means exported.
- **What imports are sorted by.** It is not said what imports are sorted by, though every example fits sorting by module path, or which groups apply in a language such as TypeScript that has no official grouping.

## Proposed fix

Each point is answered as the study S0002 sets out, and the answer is then written into the convention and recorded as a decision. The options were:

- **Kinds with no place.** Add the missing kinds to the order and say that in a module public means exported; or leave unlisted kinds to the custom of the language and say so.
- **What imports are sorted by.** Sort by module path, with named groups for languages that have none; or leave the groups to the project's formatter.
