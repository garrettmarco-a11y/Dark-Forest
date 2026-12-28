# Order 157: Test known worlds in the turn: order of draws, broadcasting, returns and endings

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R4 to R6, R9, tests T75 to T88), with hub/specs/known_worlds.md (R5 to R7, R14)

## Goal
The tests T75 to T88 of `turn_and_endings.md` are in the repository and pass. They prove the Stage 6 acceptance lines on the order of random draws, on broadcasting before the ending check, and on victory being unchanged while a world still broadcasts. The rules themselves were built by order 152, which left these tests for a later plan.

Read first: "Known worlds in the turn" in `turn_and_endings.md`, with the description of "a threat" and "a harmless world" above the table; the table of rolls in R4; `scripts/sim/turn.gd` and `known_worlds.gd`; `tests/helpers.gd`, `tests/test_known_worlds_support.gd`, `tests/test_known_worlds_turn.gd` and `tests/test_turn.gd`.

## Scope
- New test files whose names begin with `tests/test_turn_known_worlds`, with their `.uid`
- `scripts/sim/turn.gd` and `scripts/sim/known_worlds.gd`, only if a test shows that a rule differs from the spec

Other orders of this plan run at the same time: the play screen's panel, the field manual, and the tests of archive, weapons and signals. Change no existing test or helper file, and nothing in `scripts/ui/`, `scenes/`, `hub/`, `tests/fixtures/`, `scripts/sim/balance.gd` or any other script in `scripts/sim/`. Use the existing helpers as they are; a helper that is missing goes into the new files.

## What to build
- T75 to T88, each found by its number. Several may share a test function if its comment names them all.
- Where a test in `tests/test_known_worlds*.gd` already checks part of a case, still write the case as the table gives it. Do not move or delete the older test.
- Fix the outcome the way the table says: a seed found by its draws, or a seed found by the result. A search for a seed has a limit and fails with a clear message when it finds none.
- T76, T78 and T79 replay the draws on a second generator that is written from the table of rolls in R4, not by calling the rules.
- If a test fails because the rules differ from the spec, make the smallest correction in the two scripts of the scope, and describe the fault and what a player would have seen of it in the report. If the fault is in another file, leave the rules alone, put a comment that begins `RULE FAULT:` with the test number where the case would stand, and describe it in the report. Do not write a test that accepts wrong behaviour.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each of T75 to T88 is found in the new files by its number, and its test checks every value in the "Expect" column.
- T73 and T74, the Stage 5 replay, pass unchanged.
- Both printed blocks of the balance check equal the Stage 6 rows of R10, digit for digit.
- The report names four small temporary changes to the rules that each make one of the new tests fail, and which: broadcasting moved after the ending check, one draw more when no threat is alive, the pick of the returning world not rolled when there is only one, and victory withheld while a world broadcasts. None is committed.
- The report says how long the whole test run takes before and after.
- No file outside the scope is changed.
