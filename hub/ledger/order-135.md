# Order 135: Revise main_screen.md for the console look, the detection bands and the game-over overlay

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/main_screen.md

## Goal
`main_screen.md` describes the play screen in the shared console theme, the detection meter with three bands, the danger accent on Dimensional Collapse, and a game-over overlay that covers the screen and shows a run summary.

Read first: `hub/decisions.md` ("The console look"), Stage 5 in `hub/roadmap.md`, `main_screen.md` in full, `scenes/main_screen.tscn`, `scenes/play.tscn`, `scripts/ui/status_view.gd` and `scripts/ui/action_view.gd`.

## Scope
Only `hub/specs/main_screen.md`. Another order of this plan writes the new `console_theme.md`, and a third revises `title_screen.md` and `field_manual.md`. Do not touch those. Refer to `console_theme.md` for what a color, font or type variation is, and do not repeat its values.

## Settled for all three orders
- **Palette:** `ConsolePalette` in `scripts/ui/console_palette.gd`, with `DETECTION_BAND_AMBER` (50) and `DETECTION_BAND_RED` (75). **Theme:** `ConsoleTheme.shared()` in `scripts/ui/console_theme.gd`, one `Theme` object, set as the root's `theme` by the root script of each screen, also when the scene is loaded alone. No scene file holds a color of the look. The default font size is 14 and the default font is Godot's.
- **Type variations:** `ScreenBackground` and `ShadePanel` (Panel); `DataLabel` (console font), `DetailLabel` (console font, dim) and `CaptionLabel` (default font, dim) (Label); `ConsoleText` (RichTextLabel, console font, with the bold console font for bold text); `PrimaryButton` and `DangerButton` (Button); `CalmBar`, `AmberBar` and `DangerBar` (ProgressBar). A plain ProgressBar has a neutral fill in Dim text.
- **A number inside a button label, a heading or a sentence keeps the font of that label.** So the price on an upgrade button and the turns in `SignalTitle` are in the default font. A label that exists to show a value is wholly in the console font.
- **Detection bands** go by the detection shown, after its fraction is dropped and it is held to 0 to 100: below 50 `CalmBar`, from 50 `AmberBar`, from 75 `DangerBar`.
- **Only `DimensionalCollapse` carries the danger accent.** `EmergencyCollapse` does not; list that as an open question.
- **Unchanged:** the scope's and the spectrum's own colors, the colors inside the readout's text, the colors of `SignalTitle`, and `#88ff88` and `#ff8888` for the ending's title.

## What to revise
- **The tree.** `MainScreen` gets a first child `Background` (Panel, `ScreenBackground`) that fills the window. `GameOver` moves out of `Content`, because `Content` has a margin and the shade must reach the window's edges: it becomes a child of `MainScreen` after `Content` and before `FieldManual`. It holds `GameOverShade` (Panel, `ShadePanel`), which fills the window, and `GameOverPanel`, centred on it. Go through every rule and test that says "button of `Content`" or "everything below", and correct it for New Game and Main Menu.
- **Which part has which variation:** a table for every label, text area, button and bar. Header labels, the three `ValueLabel`s and the defense status lines are `DataLabel`; the detail labels under buttons are `DetailLabel`; `Readout` and `LogText` are `ConsoleText`; `NewGameButton` is `PrimaryButton`. Decide the rest from the rules above, and include the choice buttons and labels that `action_view.gd` makes in code.
- **R3:** the bands of the detection meter. The other two meters do not change color.
- **R5:** the danger accent, enabled or not.
- **R11, the overlay:** the shade covers the whole window and takes every click and turn of the wheel, so nothing behind it can be pressed, hovered or scrolled. This replaces the rule that the log can still be scrolled after an ending. Say what the keyboard can reach. The title has font size 32 and the body 14. Under the text is `GameOverSummary` with four `DataLabel`s, in this order: `SummaryTurn` `Turn: {n}`, `SummaryDetection` `Detection Level: {n}%`, `SummaryInternal` `Internal Stability: {n}%`, `SummaryResources` `Resources: {1 decimal}`. The values are rounded and held as R3 does. They are read from the state; no new counter is kept. During a run nothing of the overlay is visible and it takes no clicks.
- **R13:** the four summary labels are empty in the layout scene, which still holds no digit. The theme is there when the layout scene is run alone.
- **Sizes.** The console font is wider than the default font. Build a trial in a temporary copy with the theme's fonts and plausible margins, measure again, and replace the figures that change: the minimum size of the screen, what each part gets, how many lines of the readout are visible, and whether the suppression line and the two intel blocks still fit without scrolling. The screen must still fit in 1280x720 with the analyzer open and Special Projects shown. If it does not, give the smallest remedy that keeps the layout, such as font size 12 for `DetailLabel`s, and say so. Where the readout can no longer show what a test requires, correct the text and the test, and say what the player sees. `console_theme.md` has the final margins; say that the figures are orientation and that the tests check the fit.
- The sentence that everything uses Godot's default theme, the differences from the prototype that are no longer true (at least 1, 8 and 12), and the steps for a person (at least step 10).
- **Tests.** Keep existing numbers and give new tests new numbers at the end: the root's theme for `main_screen.tscn` and `play.tscn`; the font of the readout, the log, one number label, one heading and one button; the meter's fill at 49, 50, 74 and 75; the accent on `DimensionalCollapse` enabled and disabled, and on no other button; the overlay covering the window at 1280x720 and 1920x1080; a real click at the position of an action button after an ending, which changes nothing; the same click during a run, which works; the title's size against the body's; the four summary lines against the state for a victory and a defeat; and the overlay gone after New Game.
- A list of the existing tests in `tests/` that must change with this stage and why, found by a trial or by reading them. Include those that read `Content/GameOver`, a font size or a default color.
- A Stage 5 acceptance table.

## Done when
- `main_screen.md` no longer says that the area around `GameOverPanel` lets the mouse through, that the log can be scrolled after an ending, or that everything uses Godot's default theme.
- Every label, text area, button and bar in the tree has a stated look, by variation or by plain type.
- No value from the palette table of `hub/decisions.md` is typed in `main_screen.md`.
- The four summary lines are given word for word, and R3's formats are unchanged.
- The new measurements are given with the way they were made, and the screen fits in 1280x720.
- Each Stage 5 acceptance line that concerns the play screen has a test in the table.
- No rule of the simulation, no label of a button and no text of an ending has changed.
- The report lists every test number changed or added, and includes the output of the checks in the top-level README. No other file is changed or left behind.
