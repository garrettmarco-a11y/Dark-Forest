# Order 105: The launch scene and the title screen, with music following the player

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/title_screen.md (all of it, with the interim results for the manual in Open question 7)

## Goal
The game launches into a title screen with the scope alive behind it and the title track playing. Begin Monitoring starts a run and its music, Main Menu on the game-over message returns to the title, Quit ends the game, and the slider sets and keeps the volume.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, `hub/specs/title_screen.md` in full, `hub/specs/music.md` R1, R4, R7 and R10, `hub/specs/scope.md` R6, R12 and R14, `scripts/audio/music_player.gd`, `scripts/ui/scope_view.gd`, `scripts/ui/scope_trace.gd`, `scripts/ui/play_screen.gd` and `tests/test_music_support.gd`.

## Scope
Only these files:
- `scenes/app.tscn`, `scripts/ui/app.gd`, `scenes/title_screen.tscn`, `scripts/ui/title_screen.gd` (new)
- `project.godot`: only the line `run/main_scene`
- `scripts/sim/balance.gd` and `tests/test_balance.gd`: only `TITLE_SCOPE_SECONDS`
- `tests/test_play_screen.gd`: only the changes named under "Tests that exist already" in the spec
- new test files `tests/test_app*.gd` and `tests/test_title_screen*.gd`
- the `.uid` files Godot makes for the new scripts

Change nothing under `audio/` or `hub/`, and nothing in `scenes/play.tscn`, `scenes/main_screen.tscn`, the other scripts, `tests/helpers.gd`, `tests/run_tests.gd` or any other test. If the import changes a file under `audio/`, put it back. `config/version` stays as it is. Add no autoload.

**Built beside this order:** another order makes `scenes/field_manual.tscn` and `scripts/ui/field_manual.gd`. Do not create, load or name either file here. A later order connects the manual.

## What to build
- **`App`** (R1, R2): one `MusicPlayer` named `Music` and exactly one screen, readable as `current_screen`. `music`, `generator` and `quit_action` can be set before it enters the tree. Follow the order of steps in R1 and R2. It adds the player in `_ready`, not in `_enter_tree` (`music.md` R1).
- **`TitleScreen`** (R3 to R7, R9): the texts, layout, buttons, slider, focus and the scope's cycle. The version is read from the project settings. `advance_cycle` works out the number of shapes by division.
- **`TITLE_SCOPE_SECONDS`** is 8, with the numbers "for the interface".
- **The second half of a double click** after a change of screen is dropped, as in R2.
- `tests/test_sources.gd` (T57 of `main_screen.md`) allows the word `signal_type` in the two scope files only. Use another name in the new scripts.

**What waits, and what does not.** Open question 7 has two parts.
- *The manual does not exist yet:* the first part holds. There is no node `FieldManual`, R8 waits, and `FieldManualButton` is shown and disabled. T6, T16, T20 and T25 have the interim results of its table.
- *`main_menu_requested` exists since order 102:* the second part no longer holds. Connect the signal. T14, T19, T22, T24 and the Main Menu parts of T16 and T25 are built in full.

## Tests
Expected values are literals copied from the spec.
- Cover T1 to T25, with the interim results named above. Mark each interim check with a comment that points to Open question 7, so that the next order finds it.
- Every test that puts `App` in the tree gives it a `MusicPlayer` with its own `settings_path` in a test folder and a replaced `output_step`, a generator, and a `quit_action` that counts. The folder is emptied before and after.
- In `tests/test_play_screen.gd` the fixture loads `res://scenes/play.tscn` directly, `MAIN_SCENE_SETTING` goes, and T1 is renamed as the spec says. It keeps all it checks.

## Done when
- `run/main_scene` is `res://scenes/app.tscn`, and it is the only line of `project.godot` that differs.
- Each of T1 to T25 has a test, and the report names it and lists what waits for the manual.
- `scenes/play.tscn` loaded by itself still starts a run.
- New Game after an ending makes no call to the music; Main Menu calls `play_title` once.
- No test plays sound that could be heard, waits in real time, quits the test run, or reads or writes `user://settings.cfg`. The report says how this was checked.
- T16 fails when the dropping of the double click is taken out of `App`, and T9 fails when the time left over after a change of shape is thrown away. Try each once, say so in the report, and undo it.
- `git diff --stat` shows nothing under `audio/`.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
