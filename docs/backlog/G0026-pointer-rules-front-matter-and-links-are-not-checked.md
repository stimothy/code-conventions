---
id: "G0026"
area: Rule files
summary: "The generator checks neither the front matter nor the links of the pointer rule, so a pointer rule with `paths` front matter would load only by path, and a link in it could lead nowhere once installed."
priority: C4
foundBy: Forgemaster
createdAt: 2026-12-22T14:45:21Z
---

# Pointer rule's front matter and links are not checked

## Impact

The pointer rule is one file, written by hand and seldom changed, and it holds neither today. A change that added `paths` to it would stop it from loading in every session without any check noticing.

## Details

The pointer rule `seed-sources/overview.md` is copied to `seed/rules/code-conventions/overview.md` with only its carriage returns removed. The generator refuses a fence line that does not start the line and a NUL byte in it, and reads nothing else of it, as [Rule files](../design/0005-rule-files.md#the-generator-and-its-check) says. A test case now holds that the pointer rule may carry front matter and a relative link.

## Proposed fix

Decide whether the pointer rule may hold front matter at all. If not, refuse it; and check its relative links against the installed layout, in which it sits one folder above the subjects.
