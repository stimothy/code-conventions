---
id: "Q0006"
area: Conventions
question: "Between which parts do the boundary rules hold, and what may each layer and the frontend import: do they hold between subtopics, how does a topic expose its way in, where do adapters for outside services sit, are DTOs and ORM entities importable by every layer, and may the frontend and the backend share enums and constants?"
rank: R3
priority: P4
raisedBy: Scout
createdAt: 2026-12-22T06:44:26Z
---

# Boundaries in Architecture

## Context

The review of the conventions left these points open, and by D0042 they are key decisions that the Quartermaster settles with a suggestion that a fresh Proofmaster attacks. Change 14 of the study waits for it, and that change closes G0001.

## Details

The study S0002 gives each point what the conventions and the Commander's recorded words say today, in [its section on this question](../study/S0002-close-the-open-points-of-the-conventions.md#architecture). The answer is written into the conventions and recorded as a decision. The Commander may answer first, and the Commander's answer wins.

## Options

The study lists the options of each point with what each costs a project that follows the conventions.

The Quartermaster suggests the study's answers. The boundary rules hold between topics at the first level organized by topic, and the layer rules hold at every level. Where a language has no means to hide a file, a topic exposes its way in through one entry file at its root. The port of an outside service sits in the layer that uses it, its adapter sits at the edge and is reached only through the port, and DTOs belong to no layer. An ORM entity is a domain object, and the ORM's client stays in the data layer. An enum that a shared DTO uses is shared with it, and constants are not.
