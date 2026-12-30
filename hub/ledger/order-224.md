# Order 224: Fill in the figures of the new replay recording in turn_and_endings.md

- Type: spec
- Maker: analyst-1

# Order: Fill in the figures of the new replay recording in turn_and_endings.md

- Type: spec
- Spec: hub/specs/turn_and_endings.md (R9, "The replay")

## Goal
No cell marked `PENDING: after order for the new replay recording` is left. R9 describes the recording that is in the repository, with its real figures.

The recording was made by order 220 (commit `cb59d69`) and is merged. The ledger entry holds only the order's text and not the maker's report, so take the figures from the recording itself, `tests/fixtures/play_replay.jsonl`, and not from the draft figures in the spec.

## What to do
- **The table "The recording, in figures".** For each of the seeds 8, 43, 108, 131, 152 and 271: the number of lines; the last turn, the ending, the threats remaining and the resources from the last record of that seed; and the number of strikes that paid for traces, which is the number of log lines that begin `Strike traced:`.
- **The number of lines in all.**
- **The commit the recording was made from,** as a full hash. The recording was committed in `cb59d69`, whose parent is `89593bbf82e150e04359d235c6c4664671089f26`. Confirm it: in a temporary copy of the project at that parent, with the four files of order 220 added and the recording deleted, run the recorder and compare the new file with the one in the repository, byte for byte. If they differ, say so in the report and in the spec, and name no commit that was not confirmed.
- **Row 10 of "What the recording must hold".** Find the seeds and turns on which a Hunter takes the place of a civilization, with a temporary line in a copy, and write them under the table. If there are fewer than two such games, report it and do not change the row.
- **The paragraph "From a draft build, for orientation only"** goes. What it says that is still useful, such as which seed shows which row, is replaced by what the recording shows. A statement on what happens with other values of the constants stays only if it was tried again in a copy.
- Bring into line the sentences in R9 that say a later order will fill the figures in, or that speak of making this recording as work still to come: "The order of building", the text above the table, and "How a reviewer checks the tool order". Keep them short, as a record of what was done. The rules on when a recording may be made again stay as they are.

No rule, number, policy, seed, format or test description is changed. The balance rows of R10 are not touched.

## Scope
- `hub/specs/turn_and_endings.md`

No other file. The recording and its scripts are not changed. Another order changes the field manual and its tests at the same time.

## Done when
- A search of `hub/specs/` for `PENDING: after order` finds nothing.
- Every figure in the table equals what a verifier reads from `tests/fixtures/play_replay.jsonl`. The six numbers of lines add up to the number of lines in all, which equals the number of lines of the file.
- The report says how each figure was read, and gives the result of the byte-for-byte comparison at the commit named.
- The seeds and turns of row 10 are in the spec, and the report says how they were found.
- No figure from a draft build stands beside the measured ones in R9, and no sentence there says that these figures are to come.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/turn_and_endings.md` is changed, nothing of a temporary script or copy is committed, and the checks in the top-level README pass. Their output is in the report.
