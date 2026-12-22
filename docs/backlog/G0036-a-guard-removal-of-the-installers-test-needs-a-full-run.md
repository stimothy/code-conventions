---
id: "G0036"
area: Installer
summary: "A guard removal of the installer's test needs a full run of the test, and one removal was not run for the change to the installer's writes."
priority: C3
foundBy: Quartermaster
createdAt: 2026-12-22T19:14:38Z
---

# A guard removal of the installer's test needs a full run

## Impact

`CLAUDE.md` asks that each guard a change to a script adds or touches is removed alone, to see its case fail. `scripts/test-installer.sh` cannot run chosen cases, so every removal costs a full run of about a thousand cases, under each shell. A change with several guards takes about an hour of runs, which is why the Commander let one change merge without all of them, as D0064 records. A rule that costs this much is at risk of being left out again.

## Details

For the change to the installer's writes, which D0063 decides, these were not run on the final code:

- the removal of the record's check before its open, which by reading fails a case that existed before;
- the installer's test in full on macOS after the last fixes, under any shell, and in full under `bash` at any point. The hosted check ran it in full under `dash` on Ubuntu.

Several full runs side by side also disturb each other on macOS: under load, a test of `/dev/fd` sometimes tells nothing for an ordinary file, as D0065 describes.

## Proposed fix

Let `scripts/test-installer.sh` run only the cases named on its command line, and say so in its header and in the installer's design document. Then run the removal named above, and the test under `bash`. A count of the cases that ran keeps a run of chosen cases from being taken for a full one.
