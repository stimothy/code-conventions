---
id: "G0024"
area: Installer
summary: "The hook that case 20 of the installer's test writes holds the temporary folder's path inside double quotes, so a path with a double quote, a dollar sign, a backquote or a backslash breaks the case."
priority: C4
foundBy: Forgemaster
createdAt: 2026-12-22T13:44:53Z
---

# Hook of the installer's test breaks on an unusual temporary path

## Impact

`scripts/test-installer.sh` fails one case for a reason that is not the installer's when `TMPDIR` names a folder with one of those characters. Such a folder is rare, and an apostrophe or a space does no harm.

## Details

Case 20 writes a script `fsmonitor.sh` that runs `touch` on a path under the test's temporary folder, and writes that path into the script inside double quotes. The shell reads a double quote, a dollar sign, a backquote or a backslash in the path as its own. The other stand-ins of the test take their paths from the environment since the change that made the installer find what it cannot write first. The Forgemaster of that change left this one, because a hook that read the path from the environment would pass silently if Git ran it without that variable.

## Proposed fix

Write the path into the hook quoted for the shell, with every apostrophe in it escaped, or let the hook fail loudly when the variable is missing, and run the test once with such a `TMPDIR`.
