---
id: "B0015"
area: Installer
summary: "Under `sh` and `bash` on macOS the installer compares paths in the letter case they were typed, so its refusal of the home folder misses a path typed in another case."
priority: C3
foundBy: Proofmaster
createdAt: 2026-12-22T15:53:04Z
---

# Installer compares paths in the letter case they were typed

## Impact

When the home folder is typed in another letter case than `HOME` holds, the installer does not refuse it and prints a full plan; it would then install into the home folder if that is the top level of a Git work tree. Elsewhere a project path typed in another case is refused with the message that it is not the top level of its Git work tree, which misleads. The refusal of the checkout the installer runs from compares paths the same way and may be passed likewise; nobody has tried it, because the installer is never run on this repository. The person who runs the installer types the path, so this is a guard that fails, not a way in for anyone else.

## Details

`physical` in `bin/code-conventions` runs `cd -P` and `pwd -P`, which resolve links but keep the letter case that was typed under `sh` and `bash` on a file system that ignores case; `dash` gives the stored case. The refusals of the home folder and of the installer's own checkout compare the results as text. Two reviewers of the change that refused names differing only by case confirmed the home-folder example. The War Table's installer has the same defect logged, and [Installer](../design/0006-installer.md#departures-from-the-war-tables-installer) names it as still in this copy.

## Proposed fix

Compare paths in the letter case the file system stores, such as by taking them from `git rev-parse --show-toplevel`, or by comparing with letter case folded where a probe shows that the file system ignores it. Give each refusal a case that types the path in another case, skipped where case is kept apart.
