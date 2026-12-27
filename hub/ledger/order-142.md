# Order 142: Put the play screen in the console theme, with the detection bands and the danger accent

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (the tree of regions, The look of each part, Sizes, R3, R5, R11, R13, How to test), hub/specs/console_theme.md (R2, R4, R5, R6, What each screen has to change, How to test)

## Goal
The play screen has the shared console look: background, panels, buttons and text in the palette, the readout, the log and the values in the console font, a detection meter that is green, amber or red, a red border on Dimensional Collapse, and the finished look of the game-over overlay. The screen still fits in 1280x720. No rule and no text changes.

Read first: "The look of each part" and "Sizes" in `main_screen.md`, its table under "These change in Stage 5", and R2, R4 to R6 and "What each screen has to change" in `console_theme.md`. The palette, the theme and the overlay are already built (orders 138 and 139).

## Scope
- `scenes/main_screen.tscn`, and `scenes/play.tscn` only if it is needed
- `scripts/ui/main_screen.gd`, `scripts/ui/status_view.gd`, `scripts/ui/action_view.gd`; `scripts/ui/play_screen.gd` and `scripts/ui/research_view.gd` only if it is needed
- `tests/test_main_screen_layout.gd`, `tests/test_play_screen.gd`, `tests/test_play_screen_manual.gd`, `tests/test_status_view.gd`, `tests/test_action_view.gd`, `tests/test_research_view.gd`, `tests/test_signal_view.gd`, `tests/test_analyzer_on_screen.gd`, `tests/test_game_over_overlay.gd`, only where the look makes a change necessary or to add the tests below
- one new test file, `tests/test_console_play_screen.gd`, with its `.uid`

Another order of this plan puts the title screen and the field manual in the theme. Do not touch `scenes/title_screen.tscn`, `scenes/field_manual.tscn`, `scripts/ui/title_screen.gd`, `scripts/ui/field_manual.gd`, `tests/test_title_screen.gd`, `tests/test_app.gd` or `tests/test_field_manual*.gd`. On this branch those screens still have the old look, which is expected. Do not change `scripts/ui/console_palette.gd`, `scripts/ui/console_theme.gd` or `tests/test_console_theme.gd`, nor anything in `scripts/sim/`, `scripts/audio/`, `fonts/`, `audio/`, `hub/` or `project.godot`. If the theme seems wrong, say so in the report.

## What to build
- **The theme.** `main_screen.gd` sets `ConsoleTheme.shared()` as the root's `theme` in `_init()`. `PlayScreen` gets it by extending that class. `ScreenTheme` goes from the scene. `SmallTheme`, which holds only the font size 12, stays.
- **`Background`:** a `Panel` with the variation `ScreenBackground`, the first child of `MainScreen`, filling the window. The order of the children is `Background`, `Content`, `GameOver`, and `FieldManual` in `play.tscn`.
- **The variations** of the table in "The look of each part", on every node it names. Nodes that it calls plain get none. The choices made in `action_view.gd` keep plain buttons, and their detail labels are `DetailLabel` at size 12.
- **Sizes.** Font size 12 on every detail label and on the four defense status lines, set on the nodes and not in the theme. `ScramblerStatus` wraps onto two lines and is at least 168 wide, with no line break in its text.
- **The detection meter.** Every redraw sets `CalmBar`, `AmberBar` or `DangerBar` by the detection shown, with `ConsolePalette.DETECTION_BAND_AMBER` and `DETECTION_BAND_RED` by name. Use the same whole number that the label shows, and do not work it out a second time. The scene has `CalmBar`. The two other bars stay plain at every value.
- **`DimensionalCollapse`** is a `DangerButton`, enabled or not. No other button is, `EmergencyCollapse` included.
- **The overlay.** The shade's color now comes with the theme. `GameOverStyle` goes, `GameOverPanel` is a plain `PanelContainer`, and a `MarginContainer` inside it gives 20 at the sides and 16 above and below. `NewGameButton` is a `PrimaryButton`. The four summary labels are `DataLabel`.
- No color, style box or font file is typed in the scene or in a script. The colors of `SignalTitle`, of the readout's text, of the ending's title, of the scope and of the spectrum stay as they are.

## Tests
Each test can be found by its number and spec.
- **`main_screen.md`:** T74 to T78 are new. T79 now also checks the shade's color, and its comment about a later order goes. T3, T11, T58 and T73 as they now read.
- **`console_theme.md`**, in `tests/test_console_play_screen.gd`: T15, T16, T17 and T20, and the play screen's part of T10 (`main_screen.tscn` and `play.tscn` only), T14, T18 and T19. T14 and T18 leave out the inside of the manual.
- Where a test of one spec covers one of the other completely, write it once and name both numbers in its comment.
- Change the existing tests in the table under "These change in Stage 5" that order 139 has not changed yet, such as the font size and the style box in `test_sizes_and_overlay`, and the nodes and children that `Background` adds.
- `test_t49_an_ending_keeps_the_position` passes as it is.
- Do not delete or loosen any other check. Free every node a test makes. If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- The tests named above are in the test files under their numbers and pass.
- With detection at 49, 50, 74 and 75 the fill of the meter is Calm, Amber, Amber and Danger, and it goes back when detection falls and at New Game.
- The minimum size of the screen is at most 1280x720 in all four cases of `console_theme.md` R6. The report gives the four figures.
- `scenes/main_screen.tscn` holds no `Color(`, no `StyleBox` and no theme other than the one with font size 12. T9 of `console_theme.md` still passes.
- T80, T81 and T84 of `main_screen.md` still pass at both window sizes: nothing behind the shade can be pressed, and during a run the overlay takes no click.
- Opening and closing the manual during a run still changes nothing in the run.
- The report names three small temporary changes that each make a test fail, and which test: a band limit moved by one, the danger accent put on a second button, and one value label without its variation. None is committed.
- The report lists every existing test that was changed, with the reason.
- Both blocks of the balance check are printed and are the same as on the base branch.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
