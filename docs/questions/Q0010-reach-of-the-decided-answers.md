---
id: "Q0010"
area: Conventions
question: "How far do the Commander's answers reach: does a formatter's order of imports win over File layout, what counts as a structure that a framework imposes, does the rule that the frontend calls the backend only through its API hold for templates rendered on the server, does the web-app Testing convention hold beyond component frameworks, and must rows from the project's own database be checked like other outside data?"
rank: R3
priority: P3
raisedBy: Scout
createdAt: 2026-12-22T06:44:26Z
---

# Reach of the decided answers

## Context

The study S0002 found five places where an answer of D0043 meets a convention as it stands and the two can be read against each other. They refine answers that the Commander has given, so by D0042 they are key decisions that the Quartermaster settles with a suggestion that a fresh Proofmaster attacks. Changes 9, 10 and 13 of the study wait for them, and changes 3, 6 and 7 may gain a sentence from them.

## Details

The study describes each under [Conflicts for the Commander](../study/S0002-close-the-open-points-of-the-conventions.md#conflicts-for-the-commander) and [Open points of the answers](../study/S0002-close-the-open-points-of-the-conventions.md#open-points-of-the-answers). The Commander may answer first, and the Commander's answer wins.

- **A formatter's imports against File layout.** Answer 3 lets a project pick its formatter, and many formatters sort and group imports in their own way, while File layout asks for an order of its own.
- **What "imposes" means.** Answer 5 lets a framework win "where it imposes a structure". Laravel offers a layout by kind as a default that a project can change, and Rails relies on its layout to load code.
- **Templates rendered on the server.** Architecture says that the frontend calls the backend through its API and never imports backend code, and D0046 reads screen code as frontend wherever it runs. In Laravel, Rails, Django or ASP.NET MVC a controller hands a template its data with no API call.
- **Tests of screens in a web app that is not built from components.** The web-app Testing convention opens by limiting itself to React, Angular and similar frameworks, while the Commander's words on rendering a screen to test it, recorded in D0023, name no framework, and D0045 settled only components and the themes. G0005 stays open for this point.
- **Rows from the project's own database.** Answer 7 checks outside data when it becomes a typed object, and Data objects names database rows as outside data. The example in Queries returns ORM entities without a check.

## Options

- **A formatter's imports.** The formatter wins where it differs; or File layout wins and the formatter is configured to fit; or File layout wins always.
- **What "imposes" means.** A structure counts as imposed when the framework requires it or when it is the framework's documented default; or only when the framework cannot be configured otherwise.
- **Templates rendered on the server.** The rule on the API holds only where the frontend and the backend are separate programs, and a template rendered on the server is the view of its controller; or the rule holds for every template.
- **Tests of screens.** The convention holds for every web app whose screens can be rendered in a test; or it stays limited to component frameworks.
- **Rows from the project's own database.** The mapping of an ORM or another structured layer counts as the check, and a row read by a raw query is checked as it becomes a typed object; or every row is checked by the project's own code; or rows of the project's own database are not outside data.

The Quartermaster suggests the first option of each. A formatter the project picked is a tool of the kind G0007 named beside frameworks, so it wins where it sorts or groups imports differently, and File layout holds in what it leaves open. A framework's documented default counts as imposed, because the Commander accepted answer 5 on the reason that fighting a framework's layout costs more than it gives. A template rendered on the server gets its data from its controller, as the framework imposes, and holds no query and no business rule of its own. The web-app Testing convention holds for every web app, because D0023 names no framework. An ORM's mapping gives a row its type from the schema, which is the check answer 7 asks for.
