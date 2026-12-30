# Order 236: Make the new replay recording from the rules of Stage 8, and bring its test back

- Type: tool
- Maker: builder-1

# Order: Make the new replay recording from the rules of Stage 8, and bring its test back

- Type: tool
- Spec: hub/specs/turn_and_endings.md (R9, "The replay"; T73, T74, T103)

## Goal
Six games played with the rules of Stage 8 are recorded in the repository, and a test plays them again and compares. It guards that later stages do not change play by accident.

The rule was built by order 233 (commit `5dbd87c`) and is merged. That order removed the recording of Stage 7b and its test. This is step 2 of "The order of building" in R9.

## What to build
- `tests/test_play_replay.gd` and its `.uid` file: bring them back from the git history with `git show 5dbd87c^:tests/test_play_replay.gd`, and the same for the `.uid`. T74 (b) also looks for rows 11 and 12 of "What the recording must hold". The tests of carriage returns and of short messages stay as they were.
- `tests/play_replay.gd`: the seeds become 8, 43, 108, 131, 1045 and 9603, in this order. The policy, the format, `TURN_LIMIT` and the list of fields left out do not change.
- `tests/record_play_replay.gd`: add the three checks of R9, "How the recorder knows the rules of Stage 8", before it looks for the file. The check of the field `sector_traces` stays.
- `tests/fixtures/play_replay.jsonl`: the recording, made by that script from the merged rules.
- Bring comments in these files into line where they no longer hold.

If the merged rule does not give all twelve rows with these seeds, follow R9. First look for a difference between the rule and `signals.md` R7, `archive.md` R6 and `weapons.md`. If there is one, report it and change no rule. If there is none, replace as few seeds as possible, by the lowest seeds that close the gap, and report which and why.

## Scope
- `tests/play_replay.gd`, `tests/record_play_replay.gd`, `tests/test_play_replay.gd`, with their `.uid` files
- `tests/fixtures/play_replay.jsonl`

No other file. Nothing under `scripts/`, `scenes/`, `factory/` or `hub/` is changed. A later spec order copies the figures into the spec.

## Done when
- T73, T74 and T103 exist and pass, and the checks in the top-level README pass. Their output is in the report.
- In a copy outside the repository, with the recording deleted and made again, the new file is the same byte for byte. With the recording in place, the recorder refuses with exit code 1 and the file stays as it was.
- In each of three such copies, the recorder refuses with exit code 1 and writes nothing when the recording is deleted, and T73 fails when the recording is in place: (a) `THREAT_SCORE_LIMIT` at 60; (b) `INITIAL_THREATS` at 10; (c) the second roll of taking no action made again for an uncatalogued harmless civilization. Nothing of the copies is committed.
- No file or comment of the replay speaks of an earlier stage as what play is compared with.
- The report gives the first difference from the old recording. Find it in a copy with the old recording from `5dbd87c^`, the old six seeds (8, 43, 108, 131, 152, 271) and the comparison of T73.
- The report gives, for a later spec order to copy:
  - for each seed: the number of lines, the last turn, the ending, the threats remaining, the resources, and the number of log lines that begin `Strike traced:`;
  - the number of lines in all;
  - the full hash of the commit whose rules the recording was made from;
  - for each of the twelve rows of "What the recording must hold", the seeds and turns that show it. For row 10 (a Hunter that takes the place of a civilization, in at least two games), also how they were found.
- Both blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
