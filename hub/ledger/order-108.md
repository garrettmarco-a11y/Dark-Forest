# Order 108: The Field Manual button on the title screen opens the manual

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/title_screen.md (R4, R5, R8, R9, and the end of Open question 7)

## Goal
Field Manual on the title screen opens the manual over it, and closing the manual returns to the same title screen, with the same shape on the scope and the same volume. Nothing about the manual is interim on this screen any more.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, `hub/specs/title_screen.md` in full, `hub/specs/field_manual.md` R1, R2, R10 and its edge cases, `scripts/ui/title_screen.gd`, `scripts/ui/field_manual.gd`, `scripts/ui/app.gd`, `tests/test_app.gd`, `tests/test_app_support.gd` and `tests/test_title_screen.gd`.

## Scope
Only these files:
- `scenes/title_screen.tscn`, `scripts/ui/title_screen.gd`
- `tests/test_app.gd`, `tests/test_app_support.gd`, `tests/test_title_screen.gd`

Change nothing else. In particular leave alone `scripts/ui/app.gd` (App has nothing to do with the manual, R2), the manual's own scene and script, and everything under `audio/`, `hub/` and `scripts/sim/`. If the import changes a file under `audio/`, put it back.

**Built beside this order:** one order connects the manual to the play screen (`scenes/main_screen.tscn`, `scenes/play.tscn`, `main_screen.gd`, `play_screen.gd` and their tests), and another changes `scripts/audio/music_player.gd`. Do not touch or depend on either.

## What to build
- An instance of `scenes/field_manual.tscn` named `FieldManual`, after `Content` in the title screen, filling the window and hidden until opened (R4).
- `FieldManualButton` is enabled, always. A press hides `Content` first and then calls `open()` (R8).
- On `closed`: `Content` is shown again and `FieldManualButton` gets the focus (R8).
- While the manual is open none of the three buttons does anything, also when `pressed` is sent by code. The existing `_press` already asks `is_visible_in_tree()`.
- The cycle and the scope stand still while the manual is open and go on from where they were. `advance_cycle` already does its part; do not add a second mechanism.
- No call to the music.
- Remove the comment in `title_screen.gd` that says the button is disabled until there is a manual.

## Tests
Expected values are literals copied from the spec. The interim checks are marked in the tests with "Open question 7". Replace each with the full test:
- **T6:** the name `FieldManual` is found too.
- **T16, last part:** on a title screen just shown by Main Menu, the first click on `FieldManualButton`, marked as a double click, leaves the manual closed; the second, marked the same, opens it.
- **T20:** all of it, in place of `test_t20_field_manual_does_nothing_yet`.
- **T25:** all three buttons are pressed and the manual is closed again; `begin_requested` and `quit_requested` are sent once each.
- T5 still holds with the closed manual in the scene.

## Done when
- T6, T16, T20 and T25 are there in full, and the report names the test for each.
- No test and no script mentions an interim result or Open question 7 any more.
- T20 fails when `Content` is not hidden before `open()`, and when the focus is not given back on closing. Try each once, say so in the report, and undo it.
- `git diff --stat` shows only files within the scope, and nothing under `audio/`.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report.
