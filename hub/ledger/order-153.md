# Order 153: Record six Stage 5 games and test that a game without sparing still plays the same

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R9, "The Stage 5 replay"; tests T73 and T74)

## Goal
The repository holds a recording of six whole games played by the Stage 5 rules, and a test plays the same games again and compares them line by line. This is the proof for the Stage 6 acceptance line that a game in which nothing is spared plays exactly as before.

Read first: "The Stage 5 replay" in `turn_and_endings.md` R9, in full, and T73 and T74; `scripts/sim/game_state.gd` (`snapshot()`), `signal_data.gd` and `turn.gd`; `tests/test_full_run.gd` for how a policy plays without a scene; `tests/run_tests.gd` for how tests are found.

## Scope
Only new files, with their `.uid` where Godot makes one:
- `tests/stage_5_replay.gd`
- `tests/record_stage_5_replay.gd`
- `tests/test_stage_5_replay.gd`
- `tests/fixtures/stage_5_replay.jsonl`

No existing file is changed. Another order of this plan builds the rules of known worlds in `scripts/sim/` and changes existing tests. Do not touch `scripts/`, `scenes/`, `hub/` or any existing test. The spec gives these four files to the first order that changes the rules; in this plan they are this order's.

## What to build
Everything about the recording is settled in R9: the seeds 2, 3, 5, 11, 12 and 24, the policy, the records and their keys, the fields left out, the plain form of each value, the format of a line, and what each file does. Follow it to the letter.

- **Make the recording from commit `c6e3af9`,** as R9 describes: copy that commit with `git archive` to a new folder outside the repository, put the first two files into its `tests/`, run the import and the recorder there, and copy the result back. Do this even if `scripts/sim/` on your branch is still the same. Delete the folder afterwards.
- **The recorder refuses** if `GameState` has a field `known_worlds`: an error, exit code 1, and the file untouched.
- **The code must work with both builds.** `GameState.known_worlds` and `SignalData.known_world` may or may not exist on your branch, depending on which order is merged first. No script may name them in a way that fails to load or run without them. T73 checks, when the field exists, that `known_worlds` is empty after every action and `known_world` is 0 for every signal that was on the scope. When it does not exist, T73 leaves out that check only and still compares every line.
- **The recording is never made again to get a failing test to pass.** Say so in a comment at the top of the recorder.
- If the policy spares a civilization in one of the six games, the function stops and reports the seed and the turn. Then the policy was built wrongly; do not look for another seed.

## Tests
- T73 and T74 under their numbers in `tests/test_stage_5_replay.gd`.
- T74 (a): the comparison reports a changed digit in one `rng_state` with its seed, record and key, a missing last line, and one line too many.
- T74 (b): the recording holds at least one of each event the spec lists.
- A failing comparison names the first difference in one short message. It does not print whole lines of the recording.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- `tests/fixtures/stage_5_replay.jsonl` has 163 lines, each ending with one line feed and none with a carriage return, also after a fresh checkout on Windows. T73 must not depend on how git treats line ends: if a checkout can add carriage returns, the reader removes them, and the report says so.
- Making the recording a second time from `c6e3af9` gives the same file, byte for byte. The report gives the commands and the checksum of both.
- What the recording holds agrees with "What the recording holds" in R9. The report names any difference.
- The recorder's refusal was tried in a temporary copy whose `GameState` has a field `known_worlds`: exit code 1 and the file unchanged. In the same copy, with that field an empty list and `known_world` 0 on every signal, T73 passes. With one entry put on the list, T73 fails. The report gives the results. Nothing of the copy is committed.
- The report names two small temporary changes to a rule that each make T73 fail, for example one more draw in a turn and a changed income. Neither is committed.
- Both blocks of the balance check are printed. On a branch without the rules of known worlds they equal the Stage 5 rows of `turn_and_endings.md` R10.
- No existing file is changed.
