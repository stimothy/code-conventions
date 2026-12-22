---
id: "B0014"
area: Rule files
summary: "A NUL byte in a convention hides the rest of its line from the generator's link check under the `awk` of macOS."
priority: C4
foundBy: Raider
createdAt: 2026-12-22T10:47:20Z
---

# NUL byte hides a link from the link check

## Impact

A link that leads out of the conventions, or that does not resolve once installed, can pass the generator's check on macOS and ship in a rule file. The text still goes through a reviewed pull request, and the `awk` of the Ubuntu runner in CI may read the line whole.

## Details

Append a line that holds a NUL byte and, after it, a link that leads out of the conventions, such as `../../../../out.md`, to a convention, and run `scripts/build-seed.sh` and `scripts/build-seed.sh --check` on macOS. Both exit 0. The `awk` there stops reading a line at the NUL byte, so the link check never sees the link, while the generation copies the whole line. GNU `awk` and `mawk` were not tried. The review of the change that made the seed check agree with the installer found it; it was there before that change.

## Proposed fix

Refuse a convention and a pointer rule that hold a NUL byte, in both modes, with a test case of its own, and name the refusal in [Rule files](../design/0005-rule-files.md).
