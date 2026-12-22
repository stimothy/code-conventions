# Progress

This file shows where work stands right now, for humans and AI agents alike.
It holds only current, unfinished work.
Work that lands leaves this file in the same pull request that lands it.
It is not a changelog or a history.

## In progress

This section lists work being done now.

- The open points that the review of the conventions found, logged as G0001 to [G0008](backlog/G0008-topics-with-no-convention.md), are being closed in the small changes of the study [S0002](study/S0002-close-the-open-points-of-the-conventions.md), after the decisions [D0042](decisions/2026-12-22.md#d0042-open-points-of-the-conventions-follow-the-chain-of-command) to [D0047](decisions/2026-12-22.md#d0047-reach-of-the-decided-answers). Seventeen changes have merged: changes 1 to 7, 9 and 12 to 20. Every key decision is written into the conventions. Changes 8, 10 and 11 wait for the Commander, and the series ends with them.
- Two changes work through the backlog side by side. One makes the seed check refuse every seed that the installer refuses and gives the generator's untested guards a test case ([B0009](backlog/B0009-seed-check-passes-a-seed-that-the-installer-refuses.md), [G0021](backlog/G0021-generator-guards-with-no-test-case.md), [B0010](backlog/B0010-rule-files-says-leaving-a-subject-out-is-still-to-come.md)). The other makes the installer find a file it cannot write before it writes anything, and corrects its messages, its guide and its design doc ([G0022](backlog/G0022-unwritable-file-is-found-only-after-writing-starts.md), [B0006](backlog/B0006-failing-removal-ends-the-run-without-the-installers-message.md), [B0007](backlog/B0007-temporary-record-that-appears-during-a-run-is-deleted.md), [B0008](backlog/B0008-installers-test-cannot-run-under-bash.md), [B0011](backlog/B0011-guide-promises-that-a-projects-own-tmp-file-is-kept.md), [B0012](backlog/B0012-wrong-advice-when-the-seed-check-cannot-run.md), [B0013](backlog/B0013-inaccuracies-in-the-installers-design-doc.md)).

## Waiting on the Commander

This section lists work that needs a decision or input from the Commander.

- The three drafts that the Commander edits, error handling, secrets and configuration, and the kinds of members in File layout, are in the study [S0002](study/S0002-close-the-open-points-of-the-conventions.md#drafts-for-the-commander-to-edit). The rules they still need are in [Q0011](questions/Q0011-rules-the-three-drafts-need.md), each with the Quartermaster's suggestion, and changes 8, 10 and 11 of the study wait for the answer.
- Six points that the key decisions left open are the Commander's to decide, in [Q0012](questions/Q0012-points-the-key-decisions-leave-to-the-commander.md), each with the answer that holds today and the Quartermaster's suggestion. No work waits for them.

## Up next

This section lists work that is ready to start, in the order it should be picked up.

- The other open defects and gaps of the [backlog](BACKLOG.md), highest priority first.

## Blocked

This section lists work that cannot start or continue because of something other than the Commander, together with what blocks it.

Nothing right now.
