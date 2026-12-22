---
id: "G0027"
area: Installer
summary: "The installer replaces characters that do not print in a path it prints, but leaves `##[`, and drops what follows a newline in a name."
priority: C4
foundBy: Forgemaster
createdAt: 2026-12-22T14:45:21Z
---

# Installer does not break up a runner command in a printed name

## Impact

A file name in a project could add an annotation or a log group to a run of GitHub Actions that runs the installer, or be shown cut short. The installer is normally run by a person in a terminal, where `##[` does nothing.

## Details

`bin/code-conventions` cleans a path with `sed 's/[^ -~]/?/g'`, which leaves the printing characters `##[`, the older form of a workflow command that the runner recognizes anywhere in a line. Where it prints with `sed -n ... p`, only the first line of a name that holds a newline is kept. The generator `scripts/build-seed.sh` prints `##[` as `#?[` and a newline as `?` since the change that cleaned its printed names.

## Proposed fix

Print names in the installer as the generator does, with a test case for `##[` and for a newline.
