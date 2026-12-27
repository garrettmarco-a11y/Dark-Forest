# Order 139: Build the game-over overlay with its shade and run summary

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (the tree of regions, Sizes, R2, R11, R12, R13, How to test)

## Goal
At an ending a shade covers the whole play screen and stops every click, with the message centred on it: a larger title, the text, four lines of run summary, and New Game and Main Menu. During a run nothing of it is visible and it takes no clicks.

Read first: `main_screen.md`, above all R11, "Sizes", R13, edge cases 34 to 36, tests T79 to T84, and the table under "These change in Stage 5". The spec already describes the finished stage. This order builds only the overlay's part of it.

## Scope
- `scenes/main_screen.tscn`
- `scripts/ui/main_screen.gd`, `scripts/ui/play_screen.gd`, `scripts/ui/status_view.gd`
- `tests/test_main_screen_layout.gd`, `tests/test_play_screen.gd`, `tests/test_play_screen_manual.gd`, `tests/test_status_view.gd`, `tests/test_analyzer_on_screen.gd`
- one new test file for the overlay, if that is clearer

Another order of this plan creates `scripts/ui/console_palette.gd`, `scripts/ui/console_theme.gd` and `tests/test_console_theme.gd`. Do not create or name those files or their classes: they are not on this branch.

## What to build
- **The tree.** `GameOver` moves out of `Content` and becomes a child of `MainScreen` after `Content`. In `scenes/play.tscn` it must come before `FieldManual`. It holds `GameOverShade` (a `Panel`) and `GameOverPanel`, centred. `GameOver` and the shade have the rectangle of the whole window, and the margin of `Content` does not touch them.
- **The mouse.** The shade stops every click, turn of the wheel and movement of the pointer. The container that centres the panel lets the mouse through to the shade.
- **The keyboard.** After an ending no control in `Content` can have the focus. No button has it when the message appears. Tab then goes to New Game, Main Menu, and around. After New Game `Content` can be reached again. R11 says how this was done in the trial.
- **The title** has font size 32. The text keeps 14. Their words and the title's two colors do not change. Both keep a fixed least width ("Sizes" says why).
- **`GameOverSummary`** under the text, with `SummaryTurn`, `SummaryDetection`, `SummaryInternal` and `SummaryResources`, word for word as in R11. They are read from the state at every redraw, with the same rounding and limits as the header and the meters. Share that code with the header and the meters, and do not write it twice. No new counter is kept. The four labels are empty in the scene.

## Left for the next order
The theme arrives separately, and the play screen takes it in a later order. So in this order:
- Set `theme_type_variation` to `ShadePanel` on `GameOverShade`. Until the theme is there Godot draws its default panel, which is expected. Do not type a shade color, and give no other node a variation.
- `GameOverPanel` keeps the style box it has in the scene, and the scene keeps `ScreenTheme`.
- Do not add `Background`, and do not change fonts, bars, the look of buttons or the sizes of detail labels.

## Tests
- T79 to T84 under their numbers. In T79 leave out only the shade's color, with a comment that it comes with the theme.
- T80, T81 and T84 use real input, as "Setting up" and "Real input" describe. T81 proves that T80's click is aimed at a button that works.
- T2, T3 and T13's overlay parts: the new nodes are found in their places, everything in the overlay lies inside the window at 1280x720 and 1920x1080, and the minimum size of the screen is at most 1280x720.
- Change the existing tests named in the spec's table that the overlay makes wrong. The fixture's `buttons()` walks `Content` and `GameOver`. `Background` is not there yet, so `MainScreen` has two children in the layout scene, and hiding `Content` while `GameOver` is hidden leaves nothing visible.
- `test_t49_an_ending_keeps_the_position` passes as it is.
- Do not delete or loosen any other check. If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- T79 to T84 are in the test files under their numbers and pass at both window sizes where the spec asks for both.
- After an ending a real click at the place of an action button changes nothing in the snapshot, the generator's state or the number of redraws, also when that button is enabled by code.
- The four summary lines equal the state for a victory and for a defeat, and agree with the header and the meters.
- New Game and Main Menu work as before, and opening and closing the manual during a run still changes nothing.
- The report names two small temporary changes that each make a test fail, and which test: the shade letting the mouse through, and one summary value read wrongly. Neither is committed.
- The report lists every existing test that was changed, with the reason.
- Both blocks of the balance check are printed and are the same as on the base branch.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed. Nothing in `scripts/sim/`, `fonts/`, `audio/` or `project.godot` is changed.
