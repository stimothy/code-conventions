---
id: "B0006"
area: Installer
summary: When the removal of a file or folder fails, the installer's run ends with only the message of `rm` or `rmdir`, and does not say that files before it may have been written and that the record was not saved.
priority: C4
foundBy: Assayer
createdAt: 2026-12-22T07:29:32Z
---

# Failing removal ends the run without the installer's message

## Impact

A person whose run stops in the middle is not told that the install record was not saved, so the next run's plan may surprise them. The exit status is still 1, and nothing is lost.

## Details

Plan a deletion in a folder that has become read-only, or make the `rmdir` of an emptied folder fail, and run `bin/code-conventions`. The shell stops at the failing `rm` or `rmdir` in `remove_file`, and only that tool's own message is printed. The same holds for the removal of the temporary record at the start of `unsafe`, which is reached only when the project changes during a run: a failure there ends the run before `unsafe` prints its own message. The expected behavior is the installer's own message, as for a failed write: files before it may have been written, and the record was not saved.

## Proposed fix

Give each `rm` and `rmdir` in `remove_file` the installer's failure message, and make the removal in `unsafe` best effort, as the removal of an installed file's temporary file already is.
