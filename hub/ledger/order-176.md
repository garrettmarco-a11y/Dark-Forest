# Order 176: Bring the field manual up to date with the return rule, varied traces and the scope as a button

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/field_manual.md (R3, R4, R6, R7a, "How to test")

## Goal
The field manual says what is true after Stage 6b: when a known world returns, that signals of one kind differ in how fast and how high the trace swings, and that a click on the scope opens the analyzer. The return rule and the click are already merged, so the texts are true once they are in.

Read first: R3 to R8 and "Tests that exist already" of `field_manual.md`; `scripts/ui/field_manual.gd`; `tests/test_field_manual.gd`.

## Scope
- `scripts/ui/field_manual.gd`
- `tests/test_field_manual.gd`

Other orders of this plan run at the same time. Do not touch `scripts/sim/`, any other file in `scripts/ui/`, `scenes/`, any other test file or `hub/`.

## What to build
- **The five new texts,** character for character as in the spec: `ShapesIntro`, `AnalyzerUse`, `WorldsChances`, `WorldsStages`, `WorldsReturn`.
- **The ninth number,** `KNOWN_WORLD_ADVANCED_RETURN_CHANCE`, shown through `percent`. All nine are read from `Balance`, and no text contains a digit.
- Compare every other text with the spec. Change one only if it differs, and name it in the report.
- The layout, the example shapes and the number of texts do not change.

## Tests
- T4 to T7, T19 and T23 as revised, and the new T25, under their numbers.
- The other tests of the manual pass unchanged, in all six files that the spec names. No check is loosened or removed.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in `tests/test_field_manual.gd` and checks every value of its "Expect" column.
- The report shows `WorldsChances` as the player reads it, with 10%, 50% and 20%.
- At 1280x720 all six shapes with their names and lines are in view when the manual opens (T16).
- The report names two small temporary changes that each make a test fail, and which test: one chance typed as a digit in a text, and the two return chances exchanged. None is committed.
- Both printed blocks of the balance check are the same as on the commit the order started from.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
