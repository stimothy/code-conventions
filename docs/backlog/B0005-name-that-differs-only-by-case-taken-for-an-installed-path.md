---
id: "B0005"
area: Installer
summary: On a file system that ignores letter case, the installer takes a file or folder whose name differs only by case from an installed path for that path, and its plan lists the same file once to update and once to leave.
priority: C4
foundBy: Assayer
createdAt: 2026-12-22T07:29:32Z
---

# Name that differs only by case taken for an installed path

## Impact

A person on macOS or Windows who renamed an installed file or folder to another letter case sees a plan that contradicts itself. No content is lost, because the installer overwrites only a file whose content matches the hash it recorded.

## Details

On a file system that ignores letter case, such as the default one of macOS, rename the installed `general/naming.md` to `NAMING.md`, or the folder `general/` to `General/`, and run a newer version of `bin/code-conventions`. The checks that a path exists and that its folders are real take the variant for the installer's own path. The plan then says both `update` for `naming.md` and `leave` for `NAMING.md`, and the update replaces the content of `NAMING.md`, which keeps its name. A folder variant gets the same mixed plan for each file in it. The expected behavior is that the installer never takes a name that differs only by case for its own path: it stops before writing and names the file or folder to rename. The installer already does so for its temporary files, as [Installer](../design/0006-installer.md#how-it-writes-a-file) describes.

## Proposed fix

Check the exact name of every part of every shipped and recorded path against the listing of its folder, as the installer does for a temporary file, and refuse a variant. The War Table's installer probably needs the same fix.
