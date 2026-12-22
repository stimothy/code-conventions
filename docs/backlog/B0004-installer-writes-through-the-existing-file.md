---
id: "B0004"
area: Installer
summary: The installer updates a file by writing through it, so a copy that fails half way leaves a partial file, and a hard link to the file made outside the project changes with it.
priority: C4
foundBy: CodeRabbit
createdAt: 2026-12-22T03:19:15Z
---

# Installer writes through the existing file

## Impact

Nothing that the project wrote is lost: the content at risk is the installed version of a rule file, which is in Git and in the clone. But after a copy that fails half way, such as on a full disk, the project holds a partial rule file, the record is not saved, and the next run reports the file as edited and keeps it until someone says to overwrite it. And a person who made a hard link to an installed file outside the project, such as for a backup, finds the linked file changed by an update, although the installer says that it writes only inside the project.

## Details

`bin/code-conventions` updates an installed file with `cp` onto the existing file, as the Claude War Table's installer does. A review comment on the pull request that added the installer raised both cases, and both were reproduced: a `cp` stopped by a file size limit left 1,024 of 1,329 bytes and exited without saving the record, and a hard link outside the project changed along with the update. The expected behavior is that an update replaces the file whole or not at all, and touches nothing outside the project. [Installer](../design/0006-installer.md) states the limit.

## Proposed fix

Copy into a temporary file in the same folder and move it over the destination. The temporary file is created with `set -C`, has a name of plain characters that does not end in `.md`, so that Claude Code never loads it as a rule, is checked like any destination right before the move, and is removed when the copy fails. One effect needs a decision: the new file takes its mode from the umask, so a file that the project made read-only would be replaced where today the write is refused. The War Table's installer needs the same change, which is work outside this repository and so the Commander's to start.
