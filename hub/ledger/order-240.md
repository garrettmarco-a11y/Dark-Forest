# Order 240: Fill in the figures of the Stage 8 replay recording in turn_and_endings.md

- Type: spec
- Maker: analyst-1

# Order: Fill in the figures of the Stage 8 replay recording in turn_and_endings.md

- Type: spec
- Spec: hub/specs/turn_and_endings.md (R9, "The replay")

## Goal
No cell of `turn_and_endings.md` is left `PENDING`. R9 says what the merged recording holds and where it shows it.

The recording was made by order 236 (commit `9c6e69c`) and is merged. Its ledger entry holds only the order's text and not the figures, so read them from `tests/fixtures/play_replay.jsonl`. Do not take them from the draft that R9 mentions.

Read first: R9 from "The replay" to "How a reviewer checks the tool order"; `tests/play_replay.gd`; `tests/record_play_replay.gd`; `tests/test_play_replay.gd`; `tests/fixtures/play_replay.jsonl`.

## What to do
**The table "The recording, in figures":** for each of the seeds 8, 43, 108, 131, 1045 and 9603, fill in the number of lines, the last turn, the ending, the threats remaining, the resources, and the number of log lines that begin `Strike traced:`. All but the counts come from the last record of the seed. Count with a temporary script, not by eye.

**The line below it:**
- The number of lines in all.
- The full hash of the commit the recording was made from. Order 236 branched from `e0248d144c795de3ffbe2ed24aadd2ec3d38eb4d`, whose rules are those of order 233 (`5dbd87cad3889029a25a5a287b1a0575d474db10`). Confirm with `git log` and `git diff` that nothing under `scripts/` differs between the two, and name both in the spec.

**The table "Where the recording shows them":** for each of the twelve rows of "What the recording must hold", give seeds and turns that show it.
- Rows 1 to 9, 11 and 12 are read from the file, by the description in the column "How it is seen in the file". Say in one sentence whether the turn given is that of the record before the action or of the record after it, and keep to it in all rows.
- Row 10 (a Hunter that takes the place of a civilization on the turn it arrives, in at least two games) is not in the file. Find it with a temporary line in a copy outside the repository, and check that the copy still plays the recorded games.

**The text around the tables:**
- Replace the sentence that says a later spec order puts the figures here by where they were read from and when.
- The paragraph "For orientation, from the draft" has served its purpose. Remove it, or keep only what is not now said by the tables. No figure of a draft may stand beside the measured ones as if it were a result.
- Keep "How the seeds were chosen", marked as resting on a draft.
- Bring any other sentence of this file into line that still speaks of the recording or its figures as to come. "The order of building" stays as the record of how it was done, and so do the rules on when a recording may be made again.

**If the recording does not show one of the twelve rows,** write in that row what was found, change nothing else to make it fit, and report it. Do not make the recording again.

No rule, number, policy, seed, numbered test or balance row is changed.

## Scope
- `hub/specs/turn_and_endings.md` only.

Nothing under `tests/`, `scripts/` or `scenes/` is changed, and nothing of a temporary script or copy is committed.

## Done when
- `grep -rn "PENDING:" hub/specs/` finds nothing. (`CHOICE_PENDING` is the name of an outcome and stays.)
- The six rows of figures and the number of lines in all equal what a script counts in `tests/fixtures/play_replay.jsonl`, and the six numbers of lines add up to the total. The report gives the script's output.
- Each of the twelve rows names at least one seed and turn that a verifier can look up in the file. Row 10 names at least two games, and the report says how they were found, with the temporary line used.
- The commit named is confirmed as above, with the output of the commands in the report.
- No sentence in the file still says that these figures are to come.
- The Stage 8 balance rows of R10 and all rows of earlier stages are unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the file in scope is changed, and the checks in the top-level README pass, T73, T74 and T103 included. Their output is in the report.
