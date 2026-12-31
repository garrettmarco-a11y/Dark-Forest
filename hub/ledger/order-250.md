# Order 250: Make the new replay recording from the rules of Stage 8b, and bring its test back

- Type: tool
- Maker: builder-1

# Order: Make the new replay recording from the rules of Stage 8b, and bring its test back

- Type: tool
- Spec: hub/specs/turn_and_endings.md (R9, "The replay"; T73, T74, T103)

## Goal
Six games played with the rules of Stage 8b are recorded in the repository, and a test plays them again and compares. It guards that later stages do not change play by accident.

The rule was built by order 248 (commit `5a0cd16`) and is merged. That order removed the recording of Stage 8 and its test. This is step 2 of "The order of building" in R9.

## What to build
- `tests/test_play_replay.gd` and its `.uid` file: bring them back from the git history with `git show 5a0cd16^:tests/test_play_replay.gd`, and the same for the `.uid`. T74 (b) also looks for rows 13 and 14 of "What the recording must hold". The tests of carriage returns and of short messages stay as they were.
- `tests/play_replay.gd`: the seeds become 30, 43, 108, 1457, 2261 and 4494, in this order. The policy, the format, `TURN_LIMIT` and the list of fields left out do not change.
- `tests/record_play_replay.gd`: add checks 4 and 5 of R9, "How the recorder knows the rules of Stage 8 and Stage 8b", before it looks for the file. Checks 1 to 3 and the check of the field `sector_traces` stay. Check 4 looks the constants up by name, so that the script still loads on a build without them.
- `tests/fixtures/play_replay.jsonl`: the recording, made by that script from the merged rules.
- Bring comments in these files into line where they no longer hold.

If the merged rule does not give all fourteen rows with these seeds, follow R9. First look for a difference between the rule and `weapons.md` or the order of draws in R4. If there is one, report it and change no rule. If there is none, replace as few seeds as possible, by the lowest seeds that close the gap, and report which and why.

## Scope
- `tests/play_replay.gd`, `tests/record_play_replay.gd`, `tests/test_play_replay.gd`, with their `.uid` files
- `tests/fixtures/play_replay.jsonl`

No other file. Nothing under `scripts/`, `scenes/`, `factory/` or `hub/` is changed. A later spec order copies the figures into the spec. A code order works on the field manual and its tests at the same time; leave those alone.

## Done when
- T73, T74 and T103 exist and pass, and the checks in the top-level README pass. Their output is in the report.
- In a copy outside the repository, with the recording deleted and made again, the new file is the same byte for byte. With the recording in place, the recorder refuses with exit code 1 and the file stays as it was.
- In each of three such copies, the recorder refuses with exit code 1 and writes nothing when the recording is deleted, and T73 fails when the recording is in place: (a) `STRIKE_HARMLESS_THREAT_CHANCE` at 1.0; (b) the new roll taken out, so that a harmless hit adds nothing; (c) 5 internal stability taken again for a harmless hit, beside the roll. Nothing of the copies is committed.
- In a copy of the build before the rule (`5a0cd16^`) with the new recorder and `play_replay.gd` put in and the old recording deleted, the recorder refuses with its own message and exit code 1, not with a script that does not load.
- No file or comment of the replay speaks of an earlier stage as what play is compared with.
- The report gives the first difference from the old recording. Find it in a copy with the old recording from `5a0cd16^`, the old six seeds (8, 43, 108, 131, 1045, 9603) and the comparison of T73.
- The report gives, for a later spec order to copy:
  - for each seed: the number of lines, the last turn, the ending, the threats remaining, the resources, and the number of log lines that begin `Strike traced:`;
  - the number of lines in all;
  - the full hash of the commit whose rules the recording was made from;
  - for each of the fourteen rows of "What the recording must hold", the seeds, turns and record numbers that show it, counted as R9 says under "Where the recording shows them". For row 10 (a Hunter that takes the place of a civilization, in at least two games), also how they were found.
- All three blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
