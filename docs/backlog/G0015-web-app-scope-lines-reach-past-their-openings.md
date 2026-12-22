---
id: "G0015"
area: Rule files
summary: "Three scope lines load a web-app rule for files that the convention's opening does not cover: Components for every `.html` file and every `components` folder, and web-app Testing for backend tests of JavaScript and TypeScript and for component files that are not tests."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T07:35:40Z
---

# Web-app scope lines reach past their openings

## Impact

A session that works on a file the convention does not cover still loads the rule, which costs context and can lead an agent to apply a rule where it does not hold. Nothing is missed, so no project breaks a convention because of it.

## Details

A scope never reaches further than the convention's opening sentences say the convention covers, by D0035, as [Rule files](../design/0005-rule-files.md#where-each-convention-loads) describes. Reviews of the changes to Theming and to web-app Testing found three places in `seed-sources/scopes.txt` where a line reaches further:

- Components holds for React, Angular and similar frameworks, and its line also names `**/*.html` and `**/components/**`, which match a static page and a folder of any language.
- Web-app Testing holds for tests that render the DOM, and its line names `**/*.{test,spec}.{js,jsx,ts,tsx,mjs,cjs}` and `**/__tests__/**`, which also match the tests of a backend written in JavaScript or TypeScript.
- The same line names the component files themselves, such as `**/*.{jsx,tsx,vue,svelte,astro}`, which are not tests.

The same line also reaches too short: it names no `mts` or `cts` ending, so a test such as `invoice.test.mts` does not load web-app Testing by its name. The review of the change that set the suffix `.test` found it.

Rule files names the second of these among its known misses. What is wanted is either a line that stays within its opening, or a recorded decision that these names are accepted as they are.

## Proposed fix

Narrow each line to names that mostly hold what the convention covers, and accept the files that then load nothing as known misses, as was done for the folders of end-to-end tests. For the tests of JavaScript and TypeScript no name sets a test that renders the DOM apart, so accepting the reach there may be the better choice. A change to where a convention loads is a `fix:` with `release:patch`.
