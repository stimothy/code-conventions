---
id: "G0030"
area: Conventions
summary: "File layout gives module-level variables a place but does not say where the running statements of a script go, such as a call below the function it uses."
priority: C4
foundBy: Forgemaster
createdAt: 2026-12-22T16:42:15Z
---

# File layout is silent on the running statements of a script

## Impact

A script, or a file that sets something up when it loads, has statements that run at module level and are neither constants, variables, types nor functions. File layout gives them no place, so an agent may leave them where they are or try to move them above the functions they call, which many languages do not allow. No project breaks a convention because of it.

## Details

[File layout](../../conventions/general/file-layout.md#order-the-contents-of-a-file) orders module-level values, types, class members and functions, with module-level variables after the constants and before the types, by D0059 and D0062. A statement that declares a variable below a function, such as `total = add_tax(price)`, therefore breaks the order, and a statement that declares none, such as `print(add_tax(price))`, is not named at all. When the order was written in, three examples of other conventions held such variables below a type or a function. They were changed to hold none, and no rule was added.

The Commander stated no rule on this, so none was written.

## Proposed fix

Ask the Commander whether the running statements of a script have a place, such as last in the file, and whether a variable they declare counts as a module-level variable. Then write the answer into File layout.
