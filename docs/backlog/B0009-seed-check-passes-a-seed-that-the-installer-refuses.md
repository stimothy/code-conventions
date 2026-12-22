---
id: "B0009"
area: Installer
summary: `scripts/build-seed.sh --check` passes a seed file that holds carriage returns, while the installer refuses to install from such a seed.
priority: C4
foundBy: Raider
createdAt: 2026-12-22T07:29:32Z
---

# Seed check passes a seed that the installer refuses

## Impact

The required check in CI could let a seed merge that no project can install. `.gitattributes` makes Git strip carriage returns on commit, so they can arrive only through GitHub's web editor or API, or in a pull request that also changes `.gitattributes`.

## Details

Add carriage returns to a file under `seed/rules/` and run `scripts/build-seed.sh --check`. It reports the seed as current, because its comparison strips carriage returns on purpose, so that a checkout with Windows line endings does not count as stale. `bin/code-conventions` then refuses that seed, as [Installer](../design/0006-installer.md#a-stale-seed-is-refused) describes. The expected behavior is that the two agree: a clone that the check calls current is one the installer installs from.

## Proposed fix

Make the check report a carriage return in any file under `seed/rules/` and in the guide, at least when it runs in CI. That changes the generator and the reason behind the stripping, which [Rule files](../design/0005-rule-files.md#keeping-the-seed-current) describes.
