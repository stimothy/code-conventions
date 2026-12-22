---
id: "Q0008"
area: Conventions
question: "Does a plain JavaScript project write its types in JSDoc, and does using `any`, or a cast to it, to silence a type error count as weakening a check?"
rank: R3
priority: P4
raisedBy: Scout
createdAt: 2026-12-22T06:44:26Z
---

# Types in JavaScript and any

## Context

The review of the conventions left these points open, and by D0042 they are key decisions that the Quartermaster settles with a suggestion that a fresh Proofmaster attacks. Change 16 of the study waits for it, and that change closes G0003 together with change 9.

## Details

The study S0002 gives each point what the conventions and the Commander's recorded words say today, in [its section on this question](../study/S0002-close-the-open-points-of-the-conventions.md#types). The answer is written into the conventions and recorded as a decision. The Commander may answer first, and the Commander's answer wins.

## Options

The study lists the options of each point with what each costs a project that follows the conventions.

The Quartermaster suggests the study's answers. A plain JavaScript project writes its types in JSDoc by the same rule as Types, stated in the general Types. Using `any`, or its counterpart in another language, to get past a type error counts as weakening a check and joins the list in Testing.
