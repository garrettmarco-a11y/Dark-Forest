# Order 254: Fill in the figures of the Stage 8b replay recording in turn_and_endings.md

- Type: spec
- Maker: analyst-1

# Order: Fill in the figures of the Stage 8b replay recording in turn_and_endings.md

- Type: spec
- Spec: hub/specs/turn_and_endings.md (R9, "The replay")

## Goal
No cell or line of `turn_and_endings.md` is left `PENDING`. R9 says what the merged recording holds and where it shows it.

The recording was made by order 250 (commit `d8e91e8`) and is merged. Its ledger entry holds only the order's text and not the figures, so read them from `tests/fixtures/play_replay.jsonl`. Do not take them from the draft that R9 mentions.

Read first: R9 from "The replay" to "How a reviewer checks the tool order"; `tests/play_replay.gd`; `tests/record_play_replay.gd`; `tests/test_play_replay.gd`; `tests/fixtures/play_replay.jsonl`; `hub/ledger/order-240.md` for how Stage 8 did it.

## What to do
**The table "The recording, in figures":** for each of the seeds 30, 43, 108, 1457, 2261 and 4494, fill in the number of lines, the last turn, the ending, the threats remaining, the resources, and the number of log lines that begin `Strike traced:`. All but the two counts come from the last record of the seed. Count with a temporary script, not by eye.

**The lines below it:**
- The number of lines in all.
- The full hash of the commit the recording was made from. Order 250 branched from `2fe52b818289bda540754dacbeb965a0e4cb2ec0`, whose rules are those of order 248 (`5a0cd16c56be65252bda369b3590220f7d01f783`). Confirm with `git log` and `git diff` that nothing under `scripts/` differs between the two, and name both in the spec.

**The table "Where the recording shows them":** for each of the fourteen rows of "What the recording must hold", give the seeds and turns that show it, with the record number in its game behind each turn. Count as the paragraph above the table says: the turn is that of the record after the action, and records are counted from 1.
- Rows 1 to 9 and 11 to 14 are read from the file by a temporary script, by the description in the column "How it is seen in the file". Where a row is shown many times, give at least one place for each seed that shows it, and say that these are examples.
- Row 2 asks for a Hunter in every game, so it names all six seeds.
- Row 4 names both endings, and row 8 both ends of the 5 turns.
- Row 10 is not in the file. Find it as R9 says: in a copy outside the repository, with a temporary line in `Hunters.maybe_arrive` that looks at the signal on the scope before the Hunter takes its place. The copy must still play all lines of the recording. Give at least two games.

**The text around the tables:**
- Bring into line every sentence in the file that says these figures are still to come, or that the recording or its test is still to be made or brought back. Look at least at "The order of building", "The recording, in figures", the notes on which tests are missing between the two steps, the table "Existing tests that change for Stage 8b", the Stage 8b acceptance table and the open question on the replay's policy.
- What tells the history of the two steps stays, told as done, with the numbers of orders 248 and 250.
- The paragraph "How the seeds were chosen" and its table of draft rows stay, and stay marked as a draft. If the merged recording shows a row for other seeds than the draft table says, say so in one sentence beside it and in the report.

If one of the fourteen rows cannot be found in the merged recording, write that in its cell and in the report as a fault. Do not change the list of rows to fit.

No rule, policy, seed, format, number or test description is changed.

## Scope
- `hub/specs/turn_and_endings.md`

No other file. The recording is not made again, and nothing in `tests/` or `scripts/` is changed.

## Done when
- A search of `hub/specs/` for `PENDING: after` finds nothing. (The outcome `CHOICE_PENDING` is a name in the game and stays.)
- The table of figures equals what a script reads from `tests/fixtures/play_replay.jsonl`, and the six counts of lines add up to the number of lines in all, which is the number of lines of the file.
- Every seed, turn and record number given for rows 1 to 9 and 11 to 14 shows its row when looked up in the file. The report gives, for each of these rows, one record that a verifier can look up.
- The report says how the places of row 10 were found, with the temporary line used and its output, and that the copy still played all lines of the recording.
- The spec names the full hash of the commit the recording was made from, and the report shows that `scripts/` is the same there as at the commit of order 248.
- No sentence of the file still says that the recording, its test or its figures are to come, and no draft figure stands as a result.
- The balance rows of R10 and the text of earlier stages' results are unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/turn_and_endings.md` is changed, nothing of a temporary script or copy is committed, and the checks in the top-level README pass. Their output is in the report.
