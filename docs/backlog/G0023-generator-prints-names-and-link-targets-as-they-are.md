---
id: "G0023"
area: Rule files
summary: "The generator prints file names and link targets taken from the repository as they are, so characters that do not print, such as terminal escape codes, reach the terminal or a log of CI."
priority: C4
foundBy: Raider
createdAt: 2026-12-22T10:47:20Z
---

# Generator prints names and link targets as they are

## Impact

A name or a link target in a pull request can put escape codes into the output of `scripts/build-seed.sh`, on a contributor's terminal or in a log of CI. The prefix `build-seed:` on every line keeps out the workflow commands of GitHub Actions that must start a line, the `::` form. The runner's older `##[...]` form is recognized anywhere in a line, so a name such as `##[warning]x.md` under `seed/rules/` could still add an annotation or a log group to a run. That was not tried here. The commands that change a run's environment are blocked by default, and the text is visible in the pull request, so this is hardening.

## Details

The messages of `scripts/build-seed.sh` that name a convention, a stray file under `seed/rules/` or the target of a link print the name as it is. The installer `bin/code-conventions` replaces characters that do not print with `?` before it prints a path. The review of the change that made the seed check agree with the installer found it by reading; it was there before that change.

## Proposed fix

Replace characters that do not print with `?` in every name and link target the generator prints, as the installer does, and break up `##[` there as well, which is made of characters that print. Give each a test case.
