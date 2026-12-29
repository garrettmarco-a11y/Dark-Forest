# Order 206: Add the section on the galactic map to the field manual

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/field_manual.md (R1, R3, R7b, R8, R10; T4, T5, T7, T12, T15, T16, T18, T22, T26 to T29; "Tests that exist already", the tables for Stage 7)

## Goal
The field manual ends with a section "The galactic map": a heading and five short texts that say how to open the map, what the chart is, what the marks mean and what the map does not tell. This is the last open acceptance line of Stage 7: "The field manual explains the map and its markers in a few lines."

The map, its `Map` button and the M key are already merged, so everything the texts speak of is there.

Read first: the sections named above; "What each statement rests on"; `scripts/ui/field_manual.gd`; `scenes/field_manual.tscn`; `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`, `tests/test_console_title_and_manual.gd`; `tests/test_play_screen_map_support.gd` for a play screen with the `Map` button.

## Scope
- `scripts/ui/field_manual.gd`
- `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`
- `tests/test_console_title_and_manual.gd`: only the number of labels in the manual
- If the new tests need a file of their own: new test files whose names begin with `tests/test_field_manual_map`, with their `.uid`

Do not touch `scenes/`, `scripts/sim/`, any other script in `scripts/ui/`, any other test file, or `hub/`. If another existing test fails because of this change, make the smallest change that keeps its check as strict, and name it in the report.

## What to build
- The six entries of R7b in `templates()`, after `WorldsReturn` and in the order of the spec: `MapHeading`, `MapOpening`, `MapSpace`, `MapWorlds`, `MapSignal`, `MapLimits`. The texts are taken letter for letter from the table of R7b. `templates()` then has 40 entries.
- The six nodes as the last children of `Page`, each named by its key, made in the same way as the section on known worlds. The heading has font size 18 like the other five, the texts have 14. No variation and no color of their own.
- The section has no number and no placeholder. `numbers()` keeps its nine keys.
- The manual still knows nothing of the run or of the map: it uses no class, scene or constant of the map.
- The manual still handles neither Escape nor M. All other texts of the manual stay as they are.

## Tests
- T26 to T29, new. The six texts are written out in the test and not read from the script.
- T29 reads the texts of `MapButton` and `FieldManualButton` from the play screen, and the labels from `Ids.WEAPON_LABELS`.
- T28 uses real input, as "Setting up" describes.
- Changed as the first Stage 7 table under "Tests that exist already" says: `test_t4_every_text` (54 texts), `test_t5_numbers_and_templates` (40 templates), `test_t22_labels_and_close_in_each_place` and `test_t18_variations_and_sizes_of_the_manual` (53 labels).
- Extended as the second table says: `test_t7_numbers_are_not_typed_again`, `test_t18_knows_nothing_of_a_run` (`GalacticMap`, `MapMarks`, `struck_worlds`), `test_t15_layout_at_three_sizes` (six names), `test_t12_keys_scroll_and_close_keeps_the_focus` (the key M after Escape), `test_t16_what_is_in_view` (`MapLimits` at the end).
- No check is loosened or removed. If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.
- If a text of R7b says something that is not true of the map as it is built, build the text as the spec has it and name the difference in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each of T26 to T29 is found in the test files and checks every value of its "Expect" column, and each of the nine existing tests named above has the change the spec gives for it.
- The six texts in `field_manual.gd` equal the table of R7b letter for letter.
- At 1280x720 all six shapes are still wholly in view when the manual opens, and after End the whole section on the map is in view. The report gives the measured height of `Page` at 1280x720, 1920x1080 and 2560x1440 beside the figures of R8 (1853, 1569, 1477); a difference is reported and is not a failure.
- T17, which compares a run before and after the manual was open, passes unchanged.
- The Stage 5 replay test passes with its fixture unchanged, and both printed blocks of the balance check are in the report and unchanged (5 and 79 wins of 200).
- The report names four small temporary changes that each make a test fail, and which test: two of the texts in the other order; a digit put into `MapSpace`; the section placed before the one on known worlds; the manual closing on M. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed, apart from an existing test named in the report by the rule above.
