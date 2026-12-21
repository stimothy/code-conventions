---
id: "Q0006"
area: Releases
question: Which release label and pull request type does a change get that alters only where a convention loads?
rank: R3
priority: P3
raisedBy: Scout
createdAt: 2026-12-21T22:03:57Z
---

# Release label of a scope change

## Context

The rules for adding a convention in `CLAUDE.md` choose the release label by what a change does to a project that follows the conventions.
They cover a change to what a convention says. Once the conventions are installed as rule files, as the study S0001, [Install the conventions as rule files](../study/S0001-install-conventions-as-rule-files.md#documentation-and-process), sets out, a change can also alter only a convention's scope.
The first change of the series extends those rules.

## Details

A scope change alters when a rule reaches an agent, not what the rule asks.
A regenerated seed is not a change of its own: it always travels with the change that caused it.

## Options

- **A. `release:patch` with `fix:`.** A scope change corrects where a rule loads, and makes no compliant project non-compliant.
- **B. `release:minor` with `feat:`.** A scope change alters what projects receive in a session.

The Quartermaster suggests option A, as the study does.
