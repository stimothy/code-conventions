---
id: "B0011"
area: Installer
summary: "The guide and the installer's design doc say that only the temporary files of an interrupted run are removed, but the installer removes any file at exactly such a path, whoever wrote it."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T08:32:23Z
---

# Guide promises that a project's own .tmp file is kept

## Impact

A project that keeps a file of its own at one of the installer's temporary paths, such as `databases/queries.md.tmp` in the rules folder with the databases subject left out, loses it without being asked. If Git does not track the file, it cannot be restored.

## Details

The guide `seed/code-conventions/README.md` says that a file the command never installed is left as it is, and [Installer](../design/0006-installer.md) says that no file of the project's is ever taken for a temporary file. In the final review of the install series, an install with `--without databases` was followed by an untracked file written at that path and a second run: the plan printed that it removes a file left over from an interrupted run, and the file was deleted. The behavior is the one D0049 and D0050 decided. Only the two texts are wrong.

## Proposed fix

Say in the guide that any file at exactly such a path is removed without asking, so a project keeps no file of its own there. Narrow the sentence in Installer to names that differ only by case or hold other characters.
