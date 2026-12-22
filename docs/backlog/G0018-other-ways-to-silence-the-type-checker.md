---
id: "G0018"
area: Conventions
summary: "The rule against turning the type checker off does not cover a cast to a specific type that silences an error, or lowering the checker's own settings."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T07:51:12Z
---

# Other ways to silence the type checker

## Impact

An agent that may not use `any` or a suppression comment to get past a type error can still cast the value to the type it wants, or lower a setting of the checker, and the conventions do not call either weakening a check.

## Details

[D0053](../decisions/2026-12-22.md#d0053-types-in-jsdoc-and-turning-the-type-checker-off) names `any` and its counterparts, a cast to one, and a comment that suppresses the error. A cast to a specific type, such as `value as Invoice`, `as unknown as Invoice` or the non-null `!` of TypeScript, also silences the checker, and Data objects covers it only for outside data. Lowering the checker's settings, such as `strict` in TypeScript or the level of PHPStan, matches turning off a lint rule, which Testing lists, but is not named. Types also says that the counterparts of `any` count, which read strictly catches `unknown`, `object` and Go's `any`, though those keep the checking on.

## Proposed fix

Extend the list in Testing with both acts, and say in Types which counterparts stop the checking. Whether a cast to a specific type is always weakening, or only when it gets past an error, needs the Commander's answer.
