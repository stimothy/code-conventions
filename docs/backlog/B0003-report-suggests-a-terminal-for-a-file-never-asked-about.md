---
id: "B0003"
area: Installer
summary: For a kept file that is a symbolic link or not a regular file, the installer's report says to run again in a terminal to be asked, but it never asks about such a file.
priority: C4
foundBy: Assayer
createdAt: 2026-12-22T02:33:57Z
---

# Report suggests a terminal for a file never asked about

## Impact

A person follows the report's advice, runs the installer again in a terminal, and is not asked about the file. The file is kept either way, so nothing is lost, but the advice wastes a run.

## Details

When a run without a terminal keeps files, the report of `bin/code-conventions` ends with the advice to run again in a terminal to be asked. The installer asks only about a regular file that was edited or that it did not write. A symbolic link or another special file at an installed path is kept and never asked about, and the advice is printed for it as well. The expected behavior is that the advice appears only when a question would follow. The line comes unchanged from the Claude War Table's installer.

## Proposed fix

Print the advice only when at least one kept file is one the installer would ask about, and say for the others that they are removed by hand. The War Table's installer needs the same fix.
