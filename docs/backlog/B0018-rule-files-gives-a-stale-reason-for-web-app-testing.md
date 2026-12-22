---
id: "B0018"
area: Rule files
summary: "Rule files says that web-app Testing does not load for server templates because it holds only in React, Angular and similar frameworks, which has been untrue since it holds for every test that renders the DOM."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T18:28:04Z
---

# Rule files gives a stale reason for web-app Testing

## Impact

A reader of the design document learns a reach of web-app Testing that the convention no longer has. Nothing loads wrongly because of it.

## Details

[Rule files](../design/0005-rule-files.md#where-each-convention-loads) gives one reason for two conventions: Components and web-app Testing do not load for server templates because they hold only in React, Angular and similar frameworks. That is still true of Components. By D0047 and D0048 web-app Testing holds for every test that renders the DOM, so its reason is another one: a template is not a test.

## Proposed fix

Give web-app Testing its own reason in that sentence.
