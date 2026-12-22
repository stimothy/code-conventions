---
id: "B0013"
area: Installer
summary: "The installer's design doc leaves out that an update drops access control lists and extended attributes, says that creating a temporary file never goes through a symbolic link, and speaks of four fixes without saying which."
priority: C4
foundBy: Proofmaster
createdAt: 2026-12-22T08:32:23Z
---

# Inaccuracies in the installer's design doc

## Impact

A reader of the document that D0049 calls the full description is misled on three small points. A file that can be written only through an access control list is replaced without the list, and every later update then refuses it.

## Details

All three are in [Installer](../design/0006-installer.md), and the final review of the install series found them.

- The paragraph on how a file is replaced does not mention that access control lists and extended attributes are lost, which D0049 states. What follows for a file that is writable only through such a list was found by reading and was not run.
- The same paragraph, and a comment in `bin/code-conventions` above the creation of the temporary file, say that the creation fails rather than going through a symbolic link. Under `sh` and `dash`, a creation with `set -C` opens an existing link to a file that is not regular, such as `/dev/null`. Nothing is written through it, but a link to a FIFO would make the run hang. It can happen only when the project changes during the run.
- "The four fixes above" stands under a list of thirteen. The four are the last ones, from the change that hardened how files are replaced.

## Proposed fix

Add a clause on access control lists and extended attributes. Say that the creation fails on an existing regular file and that the new file is checked for a link right after it is made. Name the four fixes, as the script's header does.
