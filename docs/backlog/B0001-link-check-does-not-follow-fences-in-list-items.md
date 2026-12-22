---
id: "B0001"
area: Installer
summary: The link check of the generator follows code fences only at the top level of a file, so inside a list item or a quote it can skip a real link or fail on an example link.
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T00:38:21Z
---

# Link check does not follow fences in list items

## Impact

A convention could carry a relative link that the check never reads, and the rule file installed into a project would then hold a broken link, or a link into a subject the project left out. Nothing else is at risk: the link is plain Markdown in a rule file. No convention has such a fence today, and a reviewer sees the link in the pull request. In the other direction, an example link in such a place fails `scripts/build-seed.sh --check` wrongly, and the convention has to be reworded.

## Details

The link check of `scripts/build-seed.sh` reads a convention line by line. It opens and closes a code fence only on a line indented at most three spaces, and it reads a code span only on one line, as [Rule files](../design/0005-rule-files.md) describes. A Markdown renderer follows the list items and quotes that hold a fence, and the check does not, so the two can disagree about where code ends. The expected behavior is that the check reads every link a renderer shows and no link inside code. The actual behavior, shown in review:

- A fence opened on a list marker line, such as a dash, a space and three backticks, is not seen as opened. Its closing line then opens a fence for the check, which skips the links after it.
- A fence inside a list item that is closed deeper than three spaces, or never closed before its item ends, stays open for the check, which skips the links after it.
- A fence indented four spaces or more inside a nested list item is read as text, so an example link in it fails the check.
- A code span that continues over a line break is not seen, so on the next line the check can pair the backticks differently from a renderer.

A first attempt to follow these cases was reviewed and taken out again, because ending a fence at a less indented line made the check skip a link that it caught before.

## Proposed fix

Either track the containers of Markdown, list items and quotes, in the check, which is most of a Markdown parser in `awk`, or read the links from a real parser, which would be a new dependency and so the Commander's to decide. A cheaper step is to let the check fail on any fence line that is not at the top level, so that such a convention is reworded instead of half read.
