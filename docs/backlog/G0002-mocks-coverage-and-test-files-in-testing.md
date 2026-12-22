---
id: "G0002"
area: Conventions
summary: Testing leaves open what a unit test mocks, whether the 80% coverage mark is enforced, and where test files live.
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-21T22:07:21Z
---

# Mocks coverage and test files in testing

## Impact

Agents that follow [Testing](../../conventions/general/testing.md) and [Test structure](../../conventions/general/test-structure.md) can write unit tests with very different amounts of mocking, and can place test files and shared helpers in different places.

## Details

A review of the conventions that the Commander asked for confirmed this, and a fresh Assayer validated it. By D0042 each point below is settled by the chain of command, and the study [S0002](../study/S0002-close-the-open-points-of-the-conventions.md) says how.

- **What a unit test mocks.** A unit test "mocks what it is not explicitly trying to test", but the examples use real data objects and nothing says why.
- **The coverage mark.** It is not said whether 80% is enforced by a failing check or is a target, or which measure counts: lines, statements or branches.
- **Where tests live.** Nothing says where test files live or how they are named. "With the code" can put shared test helpers among the files that ship, and it is unclear whether tests count toward the prompt to split a directory at about 10 files.
- **Blank lines inside a part.** Arrange, act and assert are separated by blank lines, and it is not said whether a blank line may appear inside one part.

## Proposed fix

Each point is answered as the study S0002 sets out, and the answer is then written into the convention and recorded as a decision. The options were:

- **What a unit test mocks.** Domain objects and plain data are never mocked; or only what sits behind a port is mocked; or everything is mocked and the examples change.
- **The coverage mark.** A failing check at 80% with a named measure; or a target only; or the measure is left to the project's tool.
- **Where tests live.** State where tests and helpers live and how they are named, and whether tests count toward the prompt; or defer to the language or framework.
- **Blank lines inside a part.** Allowed; or not allowed.
