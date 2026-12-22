---
id: "G0007"
area: Conventions
summary: No rule settles a convention against what a framework or tool imposes.
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-21T22:07:21Z
---

# No rule for a convention against a framework

## Impact

A project on a framework with a layout by kind, such as Laravel, Rails or ASP.NET MVC, meets this at once: [Directories](../../conventions/general/directories.md) asks for folders by topic and the framework for folders by kind. The same holds for a formatter's import groups and a language's naming rules.

## Details

A review of the conventions that the Commander asked for confirmed this, and a fresh Assayer validated it. By D0042 each point below is settled by the chain of command, and the study [S0002](../study/S0002-close-the-open-points-of-the-conventions.md) says how.

- **Which wins.** [The guide to the conventions](../../conventions/README.md) says that a more specific convention wins over a general one, but nothing covers a framework or tool that has no convention here.

## Proposed fix

Each point is answered as the study S0002 sets out, and the answer is then written into the convention and recorded as a decision. The options were:

- **Which wins.** The framework or tool wins; or the conventions win and the framework is configured to fit; or decide it together with how projects take in the conventions.
