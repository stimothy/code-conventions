---
id: "B0008"
area: Installer
summary: The installer's test fails when it is run under `bash`, because the search path it builds for the cases without Git leaves `bash` out.
priority: C4
foundBy: Forgemaster
createdAt: 2026-12-22T07:29:32Z
---

# Installer's test cannot run under bash

## Impact

The test runs under `sh` and `dash`, locally and in CI, so no check is missing today. A run under `bash`, as G0011 proposes for Linux, fails in the cases without Git before it tests anything there.

## Details

Run `CODE_CONVENTIONS_TEST_SHELL=bash bash scripts/test-installer.sh`. The case that runs the installer without Git builds a folder of links to the tools it needs and uses it as the whole search path. The list holds `sh` and `dash` and not `bash`, so the shell under test is not found, the run exits with status 127, and the checks for the message that Git is required fail. The expected behavior is that the case passes under any shell the test is run with.

## Proposed fix

Add the shell under test to the tools that the case links.
