# Order 204: Open the galactic map from the play screen: the Map button and the M key

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R18a, R18, Layout, Sizes, R2, R12, R13, edge cases 49 to 54; T2, T34, T39, T40, T65, T76, T109 to T120, T123 to T125), hub/specs/galactic_map.md (R11; the rest of T34), hub/specs/console_theme.md (the Stage 7 table of existing tests, rows "the play screen"; T14, T18, T20)

## Goal
During a run the player opens the galactic map with a `Map` button beside `Field Manual` or with the M key, sees the marks of the run, and comes back with Close, M or Escape. Opening and closing change nothing in the run. The map cannot be opened after an ending or while the field manual is open.

This is part 2 of "The work of Stage 7 on this screen" in `main_screen.md`. `MapMarks.entries(state)` and the finished view `scenes/galactic_map.tscn` with `open_with(entries)` are already merged.

Read first: the sections named above; "These change in Stage 7" and "Real input" in `main_screen.md`; `scripts/ui/play_screen.gd`, `main_screen.gd`, `status_view.gd`, `galactic_map.gd`; `scripts/sim/map_marks.gd`; `scenes/play.tscn`, `scenes/main_screen.tscn`; `tests/test_play_screen_manual.gd` for how the same rules are tested for the manual; `tests/test_galactic_map_support.gd`.

## Scope
- `scenes/main_screen.tscn`: only `MapButton`, and what the header needs so that the spare width is to its left
- `scenes/play.tscn`: only the instance of `GalacticMap`
- `scripts/ui/main_screen.gd`, `scripts/ui/play_screen.gd`
- `scripts/ui/status_view.gd`: only the enabled state of `MapButton`
- `scripts/ui/galactic_map.gd`: only `open(state)` and the comments about it
- Existing tests, only where the button, the key or the instance requires it: `tests/test_main_screen_layout.gd`, `test_game_over_overlay.gd`, `test_play_screen.gd`, `test_console_play_screen.gd`, `test_console_title_and_manual.gd`, `test_play_screen_manual.gd`, `test_main_scope_size.gd`, `test_galactic_map_pointer.gd`, `test_galactic_map_view.gd`, `test_galactic_map_support.gd`
- New test files whose names begin with `tests/test_play_screen_map`, with their `.uid`

Do not touch `scripts/sim/`, `scripts/ui/field_manual.gd`, `scenes/field_manual.tscn`, the tests of the field manual (`tests/test_field_manual*.gd`), or `hub/`. If another existing test fails because of this change, make the smallest change that keeps its check as strict, and name it in the report.

## What to build
- **`GalacticMap.open(state: GameState)`** calls `MapMarks.entries(state)` once and hands the result to `open_with`. While the map is open it does nothing. It does not keep the state. The comments that speak of a later order are brought up to date.
- **`MapButton`**, a plain `Button` with the text `Map`, directly to the left of `FieldManualButton`, by "Sizes". `FieldManualButton` does not move. It is disabled exactly while the game is over.
- **`GalacticMap`** in `scenes/play.tscn`, with a unique name, as the sixth and last child of `MainScreen`, after `FieldManual`. It is not in `scenes/main_screen.tscn`.
- **Opening** in the order of R18a: close the turn report, hide `Content`, open the map with the state of the run. **Closing:** on `closed` show `Content` and give `MapButton` the focus. Neither calls a method of `Game` nor asks for a redraw.
- **The key M** in `_unhandled_key_input` of `play_screen.gd`, through the same guarded function as a press on the button, so there is no second list of conditions. A repeat (`echo`) opens nothing, nor does M with Ctrl, Alt or the Windows key. A press that opens the map is marked as handled.
- **The double-click rule** of R18 is shared by the manual and the map: one flag, not two.
- The play screen reads neither `MapMarks` nor `struck_worlds`, and calls neither `bearing(` nor `sector(` (T125).

The field manual's text about the map is a later order. Do not write it here.

## Tests
- T109 to T120 and T123 to T125 of `main_screen.md`, new. Where the spec says real input, use `push_input` on the root as it describes.
- T2, T34, T39, T40, T65 and T76 are extended as the table "These change in Stage 7" says, the rows marked "the map" and the rows of tests that passed in the trial included. T96 gets the step of T123.
- `console_theme.md`: `GalacticMap` in `play.tscn` beside `FieldManual` in T14; `MapButton` in `LOOKS`; `_outside_manual` leaves out the map too. T20 still passes.
- The part of T34 of `galactic_map.md` marked `LATER ORDER:` in `tests/test_galactic_map_pointer.gd`: with `open(state)`, `snapshot()`, the log and the generator's `state` are equal before and after. The comment goes.
- A test that `open(state)` shows exactly the entries of `MapMarks.entries(state)`, and that a second `open` while the map is open changes nothing.
- No check is loosened or removed. If the specs contradict each other, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column.
- T111 compares the snapshot, the log, `rng.state` and the number of redraws before and after, in every situation of T34 but game over, for the key and for the button.
- At 1280x720 and 1920x1080 `MapButton` lies wholly in `Header`, 24 to the left of `FieldManualButton`, and the rectangle of `Scope` and the least size of the screen are no larger than "Sizes" allows. The report gives the measured figures.
- `test_t69_places_of_the_button_and_the_manual`, `test_t92_longest_line_fits` and the tests of the Known Worlds panel pass unchanged.
- The Stage 5 replay test passes with its fixture unchanged, and both printed blocks of the balance check are in the report and unchanged (5 and 79 wins of 200).
- A search finds no `LATER ORDER:` left in `tests/` or `scripts/`.
- The report names six small temporary changes that each make a test fail, and which test: M opening the map after an ending; a repeated M opening it; the focus going back to another control than `MapButton`; the turn report left open; the double-click flag not set when the map closes; a redraw asked for on closing. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed, apart from an existing test named in the report by the rule above.
