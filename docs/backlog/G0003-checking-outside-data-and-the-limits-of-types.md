---
id: "G0003"
area: Conventions
summary: Data objects does not say whether outside data is checked when it becomes a typed object, and Types leaves two cases open.
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-21T22:07:21Z
---

# Checking outside data and the limits of types

## Impact

Code can follow [Data objects](../../conventions/general/data-objects.md) with a cast that gives outside data a type without checking it, which is the failure the convention exists to prevent.

## Details

A review of the conventions that the Commander asked for confirmed this, and a fresh Assayer validated it. By D0042 each point below is settled by the chain of command, and the study [S0002](../study/S0002-close-the-open-points-of-the-conventions.md) says how.

- **Checking outside data.** "Turn it into a typed object" does not say whether the data is checked as it comes in. The TypeScript example uses a cast or generic, which checks nothing.
- **Plain JavaScript.** [Types](../../conventions/general/types.md) and [Docblocks](../../conventions/general/docblocks.md) do not say whether a plain JavaScript project writes its types in JSDoc.
- **`any` to silence an error.** It is not said whether using `any`, or a cast to it, to silence a type error counts as weakening a check.

## Proposed fix

Each point is answered as the study S0002 sets out, and the answer is then written into the convention and recorded as a decision. The options were:

- **Checking outside data.** Outside data is checked when it is converted; or a conversion without a check is enough; or validation becomes a convention of its own.
- **Plain JavaScript.** Yes; or no.
- **`any` to silence an error.** It counts, and needs the Commander's permission like any weakened check; or it is only discouraged by Types.
