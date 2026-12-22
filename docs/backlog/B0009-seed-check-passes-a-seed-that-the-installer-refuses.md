---
id: "B0009"
area: Installer
summary: "`scripts/build-seed.sh --check` passes seeds that the installer refuses: one that holds carriage returns, a subject whose name starts with `_` or `-`, a subject named `overview.md.tmp`, and a guide that is a symbolic link."
priority: C3
foundBy: Raider
createdAt: 2026-12-22T07:29:32Z
---

# Seed check passes a seed that the installer refuses

## Impact

The required check in CI can let a seed merge, and a release ship, that no project can install, or that installs once and then refuses every later run. Everyone who updates to that release meets a refusal and has to go back to the release before it. The files under `seed/rules/` are marked as generated, so GitHub collapses them in a diff, and a reviewer is unlikely to see such a seed.

## Details

The expected behavior is that the two agree: a clone that the check calls current is one the installer installs from. Four cases are known where they do not.

- **Carriage returns.** Add carriage returns to a file under `seed/rules/` and run `scripts/build-seed.sh --check`. It reports the seed as current, because its comparison strips carriage returns on purpose, so that a checkout with Windows line endings does not count as stale. `bin/code-conventions` then refuses that seed, as [Installer](../design/0006-installer.md#a-stale-seed-is-refused) describes. `.gitattributes` makes Git strip the pair of a carriage return and a line feed on commit, but leaves a lone carriage return alone.
- **A subject whose name starts with `_` or `-`.** The generator's check of a subject name allows any first character, and the installer's needs a letter or a digit. With a subject `_shared`, the check says that the seed is current, and a dry run of the installer stops because the name is not a plain subject name. The case of `-` was found by reading and was not run.
- **A subject named `overview.md.tmp`.** The check passes and the first install works. The second run stops, because it takes the subject's folder for the temporary file of the pointer rule and refuses to touch what is not a regular file. The installer refuses a name that ends in `.tmp` only for a file, not for a folder.
- **A guide that is a symbolic link.** The generator never looks at the guide `seed/code-conventions/README.md`, so the check passes, and the installer stops because the guide is missing or is not a regular file.

The final review of the install series found the last three and confirmed them in a scratch clone.

## Proposed fix

Make the generator refuse a subject that does not start with a letter or a digit, any part of a path that ends in `.tmp` in any letter case, and a guide that is not a regular file, each with a test case of its own. Make the check report a carriage return in any file under `seed/rules/` and in the guide, at least when it runs in CI. That changes the generator and the reason behind the stripping, which [Rule files](../design/0005-rule-files.md#keeping-the-seed-current) describes.
