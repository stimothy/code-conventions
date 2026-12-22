---
id: "B0002"
area: Installer
summary: When Git refuses a project for dubious ownership, the installer says that the project is not in a Git work tree.
priority: C4
foundBy: Raider
createdAt: 2026-12-22T02:33:57Z
---

# Misleading message for a repository Git refuses

## Impact

A person who runs the installer on a project that another user owns is told that the project is not in a Git work tree, which it is. The refusal itself is right, and nothing is written. Only the reason is wrong, so the person does not learn what to fix.

## Details

`bin/code-conventions` asks Git for the top of the project's work tree and hides Git's error output. Any failure of that call gives the message that the project is not in a Git work tree. With `GIT_TEST_ASSUME_DIFFERENT_OWNER=1`, Git exits with status 128 and the words "dubious ownership", and the installer prints its own message instead. The expected behavior is a message that names Git's reason. The line comes unchanged from the Claude War Table's installer, which behaves the same.

## Proposed fix

Show Git's own message when the call fails for a reason other than a missing work tree, or name both reasons in the installer's message. The War Table's installer needs the same fix, which is work outside this repository and so the Commander's to start.
