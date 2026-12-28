# Order 156: Add the known-worlds entry to the field manual

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/field_manual.md (R3, R7a, R8, "How to test", "Tests that exist already")

## Goal
The field manual has a last section, `Known worlds`, that explains what becomes of a civilization left alone. Its numbers are read from `scripts/sim/balance.gd`.

Read first: R3, R7a and R8 of `field_manual.md`, and "Tests that exist already" with its two Stage 6 tables; `scripts/ui/field_manual.gd`; `scenes/field_manual.tscn`; `scripts/sim/balance.gd` and the stage names in `scripts/sim/ids.gd`.

## Scope
- `scripts/ui/field_manual.gd`, `scenes/field_manual.tscn`
- `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`, `tests/test_field_manual_in_play.gd`, `tests/test_console_title_and_manual.gd`

Other orders of this plan run at the same time. One puts the known-worlds panel on the play screen: do not touch `scenes/main_screen.tscn`, `scenes/play.tscn`, any other script in `scripts/ui/`, or any other test of the play screen. Two write tests of the rules. Change nothing in `scripts/sim/`, `hub/` or `project.godot`.

The play screen may or may not have the known-worlds panel on your branch, depending on which order is merged first. No test of this order may expect the panel to be there or to be missing.

## What to build
- **The section** (R7a, R8): `WorldsHeading` and the texts `WorldsListed`, `WorldsThreats`, `WorldsChances`, `WorldsStages` and `WorldsReturn`, in that order, after `SourcesNote`, with the words of the spec character for character. The heading looks like the other four, the texts like the other running text, with no variation.
- **The numbers** (R3): `numbers()` returns the shown values of all eight constants as `int`. `percent(share)` is `roundi(share * 100.0)`. The growth and return chances are shown as percentages, the cost multiplier as the percentage it adds, and the detection as it is.
- **`templates()`** has 34 entries. No text in the script or the scene contains a digit or a number written as a word.

The manual still knows nothing of the run: it is given no game and no state, does not use `KnownWorlds`, and says the same on the title screen and in every run.

## Tests
- T4, T5, T6, T7, T15, T16, T17 with situation g, T18 and T22 as the spec now gives them, by changing the existing tests in the two Stage 6 tables of "Tests that exist already".
- T23 and T24 are new.
- `test_t18_variations_and_sizes_of_the_manual` in `tests/test_console_title_and_manual.gd` counts 47 labels.
- No other check is loosened or removed.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each of the six new texts, as shown in the open manual, equals the "Today" form in R7a.
- With `KNOWN_WORLD_GROWTH_CHANCE` changed to 0.29 in a temporary copy, the manual shows 29%. The report gives the result, and nothing of the copy is committed.
- At 1280x720 all six shapes are in view when the manual opens, and `WorldsReturn` is whole in view when it is scrolled to the end. The report gives the height of the page at the three window sizes.
- T17 passes in situation g: opening, scrolling and closing the manual with a returning world on the scope changes neither the state, nor the log, nor `rng.state`.
- The report lists every existing test that was changed, with the reason.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
