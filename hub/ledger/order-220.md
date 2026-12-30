# Order 220: Make the new replay recording from the rules of Stage 7b, with its test

- Type: tool
- Maker: builder-1

# Order: Make the new replay recording from the rules of Stage 7b, with its test

- Type: tool
- Spec: hub/specs/turn_and_endings.md (R9, "The replay"; T73, T74, T103)

## Goal
Six games played with the rules of Stage 7b are recorded in the repository, and a test plays them again and compares. It guards that later stages do not change play by accident.

The trace rule is merged (order 214), and that order removed the old replay of Stage 5. This is step 2 of "The order of building" in R9.

## What to build
The four files of the table in R9, with `.uid` files for the three scripts:
- `tests/play_replay.gd`: the seeds (8, 43, 108, 131, 152 and 271), the policy, the plain form, the one list of fields left out (`log_entries` only) and the function that returns the lines.
- `tests/record_play_replay.gd`: writes the recording and quits. It refuses, with an error and exit code 1 and without writing, in the three cases R9 names.
- `tests/fixtures/play_replay.jsonl`: the recording, made by that script from the merged rules.
- `tests/test_play_replay.gd`: T73, T74 and T103, and the tests of carriage returns and of short messages from the old test file, unchanged in what they check.

The old files can be read from the git history, at the parent of the commit of order 214: `git show 62233cc^:tests/stage_5_replay.gd`, and in the same way `tests/record_stage_5_replay.gd` and `tests/test_stage_5_replay.gd`. The list of changed wordings and the tests of T89 and of what counts as sparing do not come back. Names and comments say what the replay guards now.

If the merged rule does not give all ten rows of "What the recording must hold", follow R9: first look for a difference between the rule and `weapons.md` R17. If there is one, report it and change no rule. If there is none, replace as few seeds as possible as R9 says, and report which and why.

## Scope
- `tests/play_replay.gd`, `tests/record_play_replay.gd`, `tests/test_play_replay.gd`, with their `.uid` files
- `tests/fixtures/play_replay.jsonl`

No other file. Nothing under `scripts/`, `scenes/`, `factory/` or `hub/` is changed. A later spec order copies the figures from the report into the spec.

## Done when
- T73, T74 and T103 exist and pass, and the checks in the top-level README pass. Their output is in the report.
- In a copy outside the repository, with the recording deleted and made again, the new file is the same byte for byte. With the recording in place the recorder refuses with exit code 1 and the file stays as it was.
- In such a copy, `SECTOR_TRACE_TURNS` set to 4, and then to 6, makes T73 fail. Nothing of the copy is committed.
- No file or comment of the replay speaks of Stage 5 as what play is compared with.
- The report gives, for a later spec order to copy: for each seed the number of lines, the last turn, the ending, the threats remaining, the resources and the number of strikes that paid for traces; the number of lines in all; the full hash of the commit whose rules the recording was made from; and the seeds and turns of row 10, a Hunter that takes the place of a civilization, in at least two games, with how they were found.
- Both blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
