---
id: "B0012"
area: Installer
summary: "When the generator's check fails for a reason in the environment, the installer still says that the seed is stale and should be regenerated."
priority: C4
foundBy: Raider
createdAt: 2026-12-22T08:32:23Z
---

# Wrong advice when the seed check cannot run

## Impact

In a sandbox whose temporary folder cannot be written, or on a full disk, the user gets advice that cannot help.

## Details

The function `check_seed` in `bin/code-conventions` takes every failure of `scripts/build-seed.sh --check` for a stale seed. Run with `TMPDIR` set to a folder that does not exist, the installer prints the generator's message that it cannot make a temporary folder, and then that the clone's seed is stale and that `scripts/build-seed.sh` should be run there and `seed/` committed. The final review of the install series found it.

## Proposed fix

Word the message as a failed check of the generator, for the reason printed above it, or give the generator an exit status of its own for a check that could not run.
