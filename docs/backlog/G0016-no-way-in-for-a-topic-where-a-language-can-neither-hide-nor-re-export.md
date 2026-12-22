---
id: "G0016"
area: Conventions
summary: "Architecture gives a topic no way to expose its way in where a language can neither hide a file or symbol from another topic nor re-export from one entry file, as in PHP, in C# inside one assembly and in Rails."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T07:51:12Z
---

# No way in for a topic where a language can neither hide nor re-export

## Impact

A project in such a language follows the rule that one topic imports another only through what it deliberately exposes, but nothing marks what is exposed, so an agent cannot tell an allowed import from a forbidden one.

## Details

[D0051](../decisions/2026-12-22.md#d0051-boundaries-in-architecture) decides that a topic uses the language's means to hide a file or a symbol, or its customary mark for internal ones, and that it uses one entry file where a file can re-export what others declare. Some languages the conventions name have neither. PHP cannot hide a class from another namespace or re-export one. C#'s `internal` reaches the whole assembly. Java's package-private stops at the package, so it is lost once a topic is split into subpackages. Rails loads constants without imports. In the layout that Frameworks keeps for Laravel, a topic sits in several folders by kind and has no root for an entry file. What is wanted is a way to mark what a topic exposes in these languages that asks for no interface or port per topic, which Architecture rules out.

## Proposed fix

A naming mark for internal files or folders, in the manner of Python's underscore, is the lightest option, and it is taste, so it is the Commander's to choose. A rule checked by a static analysis tool is another, and adding the tool is a dependency in each project.
