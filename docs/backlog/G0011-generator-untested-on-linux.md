---
id: "G0011"
area: Installer
summary: The generator, the installer and their tests have run only on macOS, under its `sh` and under `dash`, with the macOS `awk` and `find`. They are not tested on Linux or with other builds of those tools.
priority: C3
foundBy: Assayer
createdAt: 2026-12-21T23:46:43Z
---

# Generator untested on Linux

## Impact

A person who runs `scripts/build-seed.sh` on Linux, and the CI jobs that [D0041](../decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer) decided, uses `awk`, `find` and a shell that the generator has never run with. A difference between builds could make the check fail wrongly, or pass when it should not.

## Details

The Forgemaster and the three reviews ran the generator and its test cases on macOS only, under `sh`, which is bash in POSIX mode there, and under `dash`. The script is written for POSIX `sh` and standard tools, and `shellcheck` reports nothing, but no reviewer could run it with `mawk`, `gawk` or BusyBox, or with GNU `find`, because none is installed on the machine. One fault this could hide is an `awk` that rejects one of the programs: the generator now stops with an error in that case, which was shown with a fake `awk`, not with a real one.

The installer `bin/code-conventions` and its test `scripts/test-installer.sh` have the same limit: every run of them, by the Forgemaster and by each reviewer, was on macOS under `sh` and `dash`.

## Proposed fix

Run `sh scripts/test-build-seed.sh` on a Linux machine with at least `mawk` and `gawk`, and run it again with `BUILD_SEED_TEST_SHELL=dash dash scripts/test-build-seed.sh`, which also runs the generator under `dash`. Run `sh scripts/test-installer.sh` and `CODE_CONVENTIONS_TEST_SHELL=dash dash scripts/test-installer.sh` there too. The CI job on a GitHub runner that [D0041](../decisions/2026-12-22.md#d0041-checks-for-the-generator-and-the-installer) decided runs the generator's check and test and the installer's test on every pull request, with the one shell and the one `awk` that the runner has. The runs with `mawk`, `gawk` and `dash` are not part of that decision, and stay proposed work.
