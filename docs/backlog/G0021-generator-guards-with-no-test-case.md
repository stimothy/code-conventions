---
id: "G0021"
area: Rule files
summary: "Five guards and parsing rules of `scripts/build-seed.sh` can be removed without any test failing, and the design doc of the rule files does not name them as untested, which the rule in `CLAUDE.md` asks."
priority: C4
foundBy: Assayer
createdAt: 2026-12-22T08:32:23Z
---

# Generator guards with no test case

## Impact

These can break unnoticed. If the skip of conventions under a linked subject folder is lost, `scripts/build-seed.sh --check` prints text from files outside the repository onto the terminal or into a log of CI.

## Details

In the final review of the install series, each of these was removed alone from `scripts/build-seed.sh`, and `scripts/test-build-seed.sh` still passed all 89 cases:

- the skip of conventions that sit under a subject folder which is a symbolic link. Without it, the check printed a line that named a link target taken from a file outside the repository;
- the skip when the pattern for conventions matches nothing;
- the `rm -f` before the `cp` that writes a rule file;
- the exemption of links that begin with `//`;
- the stripping of `<` and `>` from the target of a reference definition.

A mistake in the last four fails loudly or adds a false message, and lets no broken link through. `CLAUDE.md` asks that every guard of a script has a test case of its own, and that the script's design doc, here [Rule files](../design/0005-rule-files.md), names what no case tests.

## Proposed fix

In the existing case with a linked subject folder, give the file outside a relative link and assert that the output does not name it. Add an assertion to the case with no conventions, and fixture lines for a `//` link and a reference definition in angle brackets. For the `rm -f`, add a case or name it as untested in Rule files.
