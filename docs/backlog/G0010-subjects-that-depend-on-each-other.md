---
id: "G0010"
area: Conventions
summary: Nothing tells a project which subjects of the conventions depend on each other, so a project can leave out a subject whose rules apply to it.
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-21T22:18:32Z
---

# Subjects that depend on each other

## Impact

A TypeScript project that leaves a `javascript` subject out, because it has no JavaScript, would lose rules that hold for it. No such subject exists yet, so nothing is affected today.

## Details

[The guide to the conventions](../../conventions/README.md) puts a convention that holds for two subjects with the broader one, such as `javascript/` for one that also holds in TypeScript. The installer lets a project leave a subject out, as D0034 records, and the generator's check forbids a link from one subject into another except into `general`. So neither the installer nor a link shows that one subject needs another. The Proofmaster that attacked D0034 raised it.

## Proposed fix

Before the first language subject is added, decide how a dependency between subjects is declared, such as a line in the scope list that the installer reads to refuse or warn. Until then the installer's guide carries a warning: it says that subjects can depend on each other and gives the example, but it cannot name which subject needs which.

The warning's example reads as if a `javascript` subject exists: a first-time user who tried the conventions looked for it. Until a language subject exists, the guide can say that none does yet.
