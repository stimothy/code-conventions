---
id: "G0008"
area: Conventions
summary: "Four topics that a shared set of code conventions normally covers have no convention: error handling, secrets and configuration, formatting and linting, and naming style with file names."
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-21T22:07:21Z
---

# Topics with no convention

## Impact

Without a convention each project settles these alone, which is what the shared conventions exist to avoid. Error handling matters most, because [Docblocks](../../conventions/general/docblocks.md) already makes the errors part of every public contract.

## Details

A review of the conventions that the Commander asked for confirmed this, and a fresh Assayer validated it. By D0042 each point below is settled by the chain of command, and the study [S0002](../study/S0002-close-the-open-points-of-the-conventions.md) says how.

- **Error handling.** No convention covers exceptions against returned values, where errors are caught, or swallowing them.
- **Secrets and configuration.** No convention covers where configuration and secrets are kept and how code reads them.
- **Formatting and linting.** No convention covers whether a project uses a formatter and a linter, or which.
- **Naming style and file names.** [Naming](../../conventions/general/naming.md) covers what a name says, but not its case style or how files are named.

## Proposed fix

Each point is answered as the study S0002 sets out, and the answer is then written into the convention and recorded as a decision. The options were:

- **Error handling.** The Commander states a convention; or leaves it to each language's subject.
- **Secrets and configuration.** The Commander states a convention; or leaves it out.
- **Formatting and linting.** The Commander states a convention; or leaves it to each language's subject.
- **Naming style and file names.** The Commander states a convention; or leaves it to each language's subject.
