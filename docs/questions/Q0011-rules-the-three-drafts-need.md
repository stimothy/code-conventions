---
id: "Q0011"
area: Conventions
question: "Which rules fill the places that the Commander's answers leave open in the three drafts: error handling, secrets and configuration, and the kinds of members in File layout?"
rank: R1
priority: P3
raisedBy: Scout
createdAt: 2026-12-22T06:44:26Z
---

# Rules the three drafts need

## Context

Answers 1, 2 and 8 of D0043 are drafts that the Commander edits before they become conventions. The study S0002 holds the drafts under [Drafts for the Commander to edit](../study/S0002-close-the-open-points-of-the-conventions.md#drafts-for-the-commander-to-edit), and each marks the places where the answer does not state a rule. What a convention says there is the Commander's to state. Changes 8, 10 and 11 of the study wait for this answer.

## Details

The Quartermaster put the points to the Commander on 2026-12-22, each with a suggested rule, to be accepted as they stand or changed. The study lists them in full under [Rules the drafts need](../study/S0002-close-the-open-points-of-the-conventions.md#rules-the-drafts-need).

## Options

The Quartermaster suggests these rules.

**Error handling:**

- **E1.** An expected outcome, such as no invoice with that number, may be a normal return value. A failure is an error, never a special value such as `-1`.
- **E2.** Wrapping an error in another one that adds context counts as acting on it.
- **E3.** Logging an error and carrying on counts as swallowing it.
- **E4.** The convention states no rule on a project's own error types.
- **E5.** Where a language has both exceptions and an error type, its custom decides.

**Secrets and configuration:**

- **S1.** A secret is kept in the environment, in a secret manager or in a local file that Git ignores.
- **S2.** A template that names the settings without their values, such as `.env.example`, and made-up secrets for tests may be committed.
- **S3.** A secret that was committed is replaced, because the history keeps it.
- **S4.** The typed configuration object is passed in by the start-up code and not imported.
- **S5.** Settings that are not secret may be committed.

**File layout:**

- **F1.** Constants come first and types after them, as the Commander's words in D0018 say, "constants should be at the top of the file". Answer 8 as the Quartermaster worded it put types first.
- **F2.** Module-level variables follow the constants.
- **F3.** Static methods come first among the functions of their visibility.
- **F4 and F5.** Several classes in one file, and a type declared inside a class, are left to the custom of the language.
- **F6.** Interfaces, type aliases and enums count as types.
- **F7.** Imports go in two groups, packages first and then the project's own files, as the examples show.
