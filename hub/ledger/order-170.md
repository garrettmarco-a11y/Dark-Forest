# Order 170: Give each signal's trace its own frequency, amplitude and phase

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/scope.md (R1, R4, R5, R8, R14, R15, Numbers, "How to test")

## Goal
Two signals of one modulation family no longer look the same on the scope, and the six families can still be told apart. A signal looks the same every time it is shown, also when a known world returns. The title screen and the field manual look exactly as before.

Read first: the sections named above, above all R15 and "Existing tests that change with Stage 6b"; `scripts/ui/scope_trace.gd` and `scope_view.gd`; `tests/test_scope_trace.gd`, `tests/test_scope_view.gd` and `test_t56_movement_and_redraws_leave_each_other_alone` in `tests/test_analyzer_on_screen.gd`.

## Scope
- `scripts/ui/scope_trace.gd`, `scripts/ui/scope_view.gd`
- A new small script in `scripts/ui/` for `ExampleSignal`, with its `.uid`, if the spec's form needs one
- `tests/test_scope_trace.gd`, `tests/test_scope_view.gd`
- `tests/test_analyzer_on_screen.gd`: only `test_t56_movement_and_redraws_leave_each_other_alone`, and a helper it needs
- A new test file `tests/test_scope_variation.gd`, with its `.uid`, if that is cleaner

Other orders of this plan run at the same time. One makes the scope clickable: do not touch `scripts/ui/analyzer_view.gd` or any file whose name begins with `tests/test_scope_click`, and leave the scope's mouse filter as it is. One changes the rules: change nothing in `scripts/sim/`, and do not touch `scripts/ui/status_view.gd`, `tests/test_field_manual.gd` or `tests/test_play_screen.gd`. Do not change `scripts/ui/title_screen.gd`, `scripts/ui/field_manual.gd`, `scenes/` or `hub/`.

## What to build
- **The factors** (R15): `ScopeTrace.variation_for(signal_data)` with the three shares, the factors and the limits of each family, exactly as in the spec. They come from the distance and the source only. The modulation picks the row of limits.
- **The height** (R4) takes the three factors. The view works them out where it works out the seed, and only for a signal that has a trace.
- **The seed** (R5) no longer uses the range error, so a returning world is recognised.
- **Example signals** (R14) get the neutral factors, told by their class and not by comparing fields.
- No random draw, no `hash`, no clock, no turn number, and nothing that depends on a trait, the threat or whether the world is known.
- The analyzer's spectrum and its seed are not touched.

## Tests
- T1 to T7, T18, T23 and T24 as revised, and the new T29 to T36, under their numbers. T16 also covers `variation_for`.
- The seven existing tests in the spec's table change as it says. The others named under it are extended. No check is loosened or removed.
- The values in the tables of the spec are typed in the tests as given and not worked out by the code under test.
- T31 goes over many traces. Keep it as the spec limits it, and give its running time in the report.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column.
- The report gives, from T31, the least and the largest of each feature for the six families, beside the values of the spec.
- The analyzer's reader test passes unchanged at its present thresholds, and so do all tests of the title screen and the field manual.
- Both printed blocks of the balance check are the same as on the commit the order started from.
- The report names three small temporary changes that each make a test fail, and which test: the range error back in the seed, an example signal that is varied, and the limits of `COMPLEX` widened to 1.25. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
