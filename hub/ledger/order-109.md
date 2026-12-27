# Order 109: The Field Manual button during a run, which changes nothing in the run

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R18; also the tree of regions, Sizes, R2, R11, R12, R13 and edge cases 27 to 33)

## Goal
A Field Manual button at the right end of the play screen's header opens the manual over the run. Closing it returns to exactly the same run: no turn, no random draw, no log line, and every text, panel and scroll position as it was.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, the parts of `hub/specs/main_screen.md` named above with its "How to test", `hub/specs/field_manual.md` R1, R2, R10 and its edge cases, `scripts/ui/play_screen.gd`, `scripts/ui/main_screen.gd`, `scripts/ui/status_view.gd`, `scripts/ui/field_manual.gd`, `scripts/ui/app.gd` (its `_input` does the same dropping of a double click after a change of screen), `tests/test_play_screen.gd` and `tests/test_field_manual_in_play.gd`.

## Scope
Only these files:
- `scenes/main_screen.tscn`, `scenes/play.tscn`
- `scripts/ui/main_screen.gd`, `scripts/ui/play_screen.gd`, and `scripts/ui/status_view.gd` if the button's enabled state fits best there
- `tests/test_play_screen.gd`, `tests/test_main_screen_layout.gd`, `tests/test_analyzer_on_screen.gd`, `tests/test_status_view.gd`
- a new test file `tests/test_play_screen_manual.gd` with its `.uid`, if the new tests are better kept apart

Change nothing else: not the manual's own scene and script, not `app.gd`, nothing in `scripts/sim/`, `audio/`, `hub/` or `project.godot`. If the import changes a file under `audio/`, put it back.

**Built beside this order:** one order connects the manual to the title screen (`title_screen.tscn`, `title_screen.gd`, `test_app.gd`, `test_app_support.gd`, `test_title_screen.gd`), and another changes `scripts/audio/music_player.gd`. Do not touch or depend on either.

## What to build
- **`FieldManualButton`** in `Header` of the layout scene, text `Field Manual`, its right edge at the right edge of `Header`, which is 28 high. In the layout scene by itself it is shown and enabled and does nothing.
- **`FieldManual`**, an instance of `scenes/field_manual.tscn`, added in `scenes/play.tscn` only, beside `Content`, filling the window.
- **Enabled** exactly while the game is not over. After an ending it stays shown and is disabled; New Game enables it again.
- **Opening:** `Content` is hidden, then `open()` is called. **Closing:** on `closed`, `Content` is shown and the button gets the focus. Neither calls an action of the rules or asks for a redraw, so the press must not go through `_act`.
- **The double click:** the first press of a mouse button after the manual was opened or closed is dropped in `_input` if it is marked as a double click. Every other press goes through. The mouse wheel is not a press, as in `app.gd`.
- **Edge case 33:** if the manual is opened in the same frame as a press that added a readout block or a log line, both are scrolled to the right place after closing.

## Tests
Expected values are literals copied from the spec.
- T62 (the part on `FieldManualButton`), T63, T64, T65, T66, T67 and T69 in full.
- T2, T33, T34, T39 and T40 get what the spec now says about the button and the manual.
- The spec's table "Tests that exist already" names the present tests that change with the new button. Some of them were already changed for Main Menu by order 102. T58 may need 145 where it has 150. Change only what the new button makes necessary, and list each change with its reason.
- A test that walks over hidden buttons leaves out everything inside `FieldManual`.
- T67 uses real input: set the root window to 1280x720 first and set its size back.

## Done when
- Each test named above exists, and the report names it.
- In every situation of T63 the snapshot, the number of log entries, the generator's `state` and the number of redraws are equal before and after.
- At 1280x720 everything still fits with Special Projects shown. The report gives the measured minimum size of the screen beside the spec's figure.
- T67 fails when the dropping of the double click is taken out, and T63 fails when opening goes through `_act`. Try each once, say so in the report, and undo it.
- `scenes/play.tscn` loaded by itself still starts a run, and `scenes/main_screen.tscn` by itself still shows no digit and has no node `FieldManual`.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
