# Order 158: Test known worlds in archive, weapons and signals: sparing, striking and reading a world that returns

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/archive.md (tests T30 to T37), hub/specs/weapons.md (tests T79 to T93) and hub/specs/signals.md (tests T30 to T37), with hub/specs/known_worlds.md (R3, R8 to R11)

## Goal
The known-worlds tests of the three specs are in the repository and pass. They prove the Stage 6 acceptance lines on adding a world, on a strike on a returning world, on taking no action on one, and on its new reading. The rules themselves were built by order 152, which left these tests for a later plan.

Read first: in each of the three specs the "How to test" section, with what it says about setting up known worlds, and the tests named above; R4, R5, R11 and R12 of `weapons.md`; R6 of `archive.md`; R13 of `signals.md`; `tests/helpers.gd`, `tests/test_known_worlds_support.gd` and `tests/test_known_worlds_acting.gd`.

## Scope
- New test files `tests/test_archive_known_worlds.gd`, `tests/test_weapons_known_worlds.gd` and `tests/test_signals_known_worlds.gd`, with their `.uid`. The one for weapons may be split in two if it grows long.
- `scripts/sim/archive.gd`, `strikes.gd`, `weapon_math.gd` and `signals.gd`, only if a test shows that a rule differs from the spec

Other orders of this plan run at the same time: the play screen's panel, the field manual, and the tests of the turn. Change no existing test or helper file, and nothing in `scripts/ui/`, `scenes/`, `hub/`, `scripts/sim/balance.gd`, `scripts/sim/turn.gd`, `scripts/sim/known_worlds.gd` or any other script in `scripts/sim/`. Use the existing helpers as they are; a helper that is missing goes into the new files.

## What to build
- `archive.md` T30 to T37, `weapons.md` T79 to T93 and `signals.md` T30 to T37, each found by the name of its spec and its number, since the numbers overlap. Several may share a test function if its comment names them all.
- Where a test in `tests/test_known_worlds*.gd` already checks part of a case, still write the case as the table gives it. Do not move or delete the older test.
- Costs, chances and effectiveness that a table of the spec gives are typed in the test as the spec gives them. They are not worked out from `Balance`.
- A search for a seed has a limit and fails with a clear message when it finds none.
- If a test fails because the rules differ from the spec, make the smallest correction in the four scripts of the scope, and describe the fault and what a player would have seen of it in the report. If the fault is in another file, leave the rules alone, put a comment that begins `RULE FAULT:` with the test number where the case would stand, and describe it in the report. Do not write a test that accepts wrong behaviour.
- If two specs contradict each other, `known_worlds.md` wins for what a known world is and does. Put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each of the 31 tests is found in the new files by its spec and number, and its test checks every value in the "Expect" column.
- The Stage 5 replay (`tests/test_stage_5_replay.gd`) passes unchanged.
- Both printed blocks of the balance check equal the Stage 6 rows of `turn_and_endings.md` R10, digit for digit.
- The report names four small temporary changes to the rules that each make one of the new tests fail, and which: the higher cost applied to reconnaissance too, the higher cost left out of the emergency collapse, an escalation roll made on a returning world, and an advanced world that is not powerful. None is committed.
- No file outside the scope is changed.
