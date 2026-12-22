---
id: "Q0007"
area: Conventions
question: "What does a unit test mock, is the 80% coverage mark a failing check and by which measure, and where do test files and shared test helpers live, how are they named, and do tests count toward the prompt to split a directory?"
rank: R3
priority: P4
raisedBy: Scout
createdAt: 2026-12-22T06:44:26Z
---

# Mocks, coverage and test files

## Context

The review of the conventions left these points open, and by D0042 they are key decisions that the Quartermaster settles with a suggestion that a fresh Proofmaster attacks. Change 15 of the study waits for it, and that change closes G0002.

## Details

The study S0002 gives each point what the conventions and the Commander's recorded words say today, in [its section on this question](../study/S0002-close-the-open-points-of-the-conventions.md#testing). The answer is written into the conventions and recorded as a decision. The Commander may answer first, and the Commander's answer wins.

## Options

The study lists the options of each point with what each costs a project that follows the conventions.

The Quartermaster suggests the study's answers. A unit test uses real domain objects, DTOs and other plain data, and mocks everything else that it is not trying to test. The coverage mark is a failing check at 80% of the lines of the project as a whole, or of the statements where the tool counts no lines. Tests live and are named as the language and the framework do it, and beside their code where the custom leaves the choice. A shared helper sits with the tests of its topic and is left out of what ships, and tests count toward the prompt of about 10 files.
