---
id: "Q0012"
area: Conventions
question: "Which way does the Commander decide the six points that the key decisions D0051 to D0054 left open: controllers and ORM entities, coverage with more than one tool, the suffix of test files, tests in what ships, JSDoc types beyond docblocks, and whether Queries is limited to SQL?"
rank: R1
priority: P4
raisedBy: Proofmaster
createdAt: 2026-12-22T07:51:12Z
---

# Points the key decisions leave to the Commander

## Context

The Quartermaster settled four key decisions on the conventions, each after an attack by a fresh Proofmaster: [D0051](../decisions/2026-12-22.md#d0051-boundaries-in-architecture), [D0052](../decisions/2026-12-22.md#d0052-mocks-the-coverage-check-and-where-tests-live), [D0053](../decisions/2026-12-22.md#d0053-types-in-jsdoc-and-turning-the-type-checker-off) and [D0054](../decisions/2026-12-22.md#d0054-structured-ways-rank-equally-and-queries-covers-every-database). The attacks found six points that are direction or taste, which no word of the Commander's settles. Each decision took the smallest answer and left the point to the Commander. No work waits for these answers: the changes that write the four decisions into the conventions go on with what is decided.

## Details

Each point has a state that holds today, by the decision named, and the Commander may change it. An answer that asks more of a project is breaking, and its change takes `release:minor` until version 1.0 by [D0044](../decisions/2026-12-22.md#d0044-breaking-changes-before-the-first-major-version).

## Options

**K1. Controllers and ORM entities** (D0051).

- **A.** A controller may hold an entity, as every backend layer may, and maps it to the shared type it hands on. Only the repository layer calls the entity's query and persistence methods. This is what holds today, and it leaves Rails and Laravel a workable path.
- **B.** The service hands the controller shared types, and a controller never holds an entity. Services then fill every type a screen or an API takes.
- **C.** Active-record models stay behind the repository, which maps them to plain domain objects. This is the strictest and asks the most of a Rails or Laravel project.

**K2. The coverage mark where a project has more than one coverage tool**, such as a backend and a frontend in two languages (D0052).

- **A.** Each tool's count meets the mark.
- **B.** The counts are combined where the tools allow it, and otherwise each meets the mark.
- **C.** Not decided, as today: the project chooses.

**K3. The suffix of test files in TypeScript and JavaScript**, where no custom is settled (D0052).

- **A.** `.test`, as in `invoice.test.ts`.
- **B.** `.spec`, as in `invoice.spec.ts`.
- **C.** The suffix that the project's test tool documents, with one suffix across the project, as today.

**K4. Tests and test helpers in what a project ships** (D0052).

- **A.** No rule, as today.
- **B.** Tests and their helpers are left out of what the project ships, by the means its build has.

**K5. JSDoc types in plain JavaScript beyond docblocks** (D0053).

- **A.** JSDoc states the types only where Docblocks asks for a docblock, on what is public, as today.
- **B.** JSDoc states every type that Types asks for, also on what is not public, on inline functions and on local variables.
- **C.** As B, and a tool checks the types, which adds TypeScript to the project as a dependency.

**K6. The databases that Queries covers** (D0054).

- **A.** Every database, as the Commander's words in D0025 say and as holds today, with examples in SQL.
- **B.** SQL databases only.

The Quartermaster suggests A for K1, K2, K4, K5 and K6: each is the answer closest to the Commander's recorded words, or the one that asks least where they are silent. For K3 it suggests A, so that every project uses the same suffix, and this is taste.
