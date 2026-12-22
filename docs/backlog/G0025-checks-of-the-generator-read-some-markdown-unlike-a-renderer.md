---
id: "G0025"
area: Rule files
summary: "The generator's checks read a few forms of Markdown differently from a renderer: a fence line inside an HTML block, a reference definition in a list item or a quote, and a byte order mark or a trailing space at the front matter's first line."
priority: C4
foundBy: Raider
createdAt: 2026-12-22T14:45:21Z
---

# Checks of the generator read some Markdown unlike a renderer

## Impact

A link that leads out of the conventions, or front matter in a convention, could pass the check in one of these forms. Each needs a text that a reviewer of the pull request would see, and none is in the conventions today.

## Details

[Rule files](../design/0005-rule-files.md#the-generator-and-its-check) names what the checks do not follow. A line of three backticks inside an HTML block, such as a comment, `<pre>` or `<div>`, opens a fence for the check where a renderer sees none, so the check skips a real link after it. A reference definition inside a list item or a quote is not read as a link. A convention that starts with a byte order mark before `---`, or with `---` followed by a space, passes the front-matter check; whether Claude Code reads it as front matter is not known. An indented code block is read as text, so an example link in one fails the check, which fails safe. The reviews of the change that refused a fence in a list item or a quote found these; all were there before it.

## Proposed fix

Refuse a line that starts an HTML block and a byte order mark in a convention, and treat `---` followed by blanks as front matter, each with a test case, or accept them in the design doc as known limits.
