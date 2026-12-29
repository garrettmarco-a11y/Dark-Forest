# Order 136: Revise title_screen.md and field_manual.md: both take the shared console theme

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/title_screen.md, hub/specs/field_manual.md

## Goal
The specs of the title screen and the field manual describe both screens in the shared console theme, with nothing else about them changed.

Read first: `hub/decisions.md` ("The console look"), Stage 5 in `hub/roadmap.md`, both specs in full, `scenes/title_screen.tscn`, `scenes/field_manual.tscn`, `scripts/ui/title_screen.gd` and `scripts/ui/field_manual.gd`.

## Scope
Only `hub/specs/title_screen.md` and `hub/specs/field_manual.md`. Another order of this plan writes the new `console_theme.md`, and a third revises `main_screen.md`. Do not touch those. Refer to `console_theme.md` for what a color, font or type variation is, and do not repeat its values.

## Settled for all three orders
- **Palette:** `ConsolePalette` in `scripts/ui/console_palette.gd`. **Theme:** `ConsoleTheme.shared()` in `scripts/ui/console_theme.gd`, one `Theme` object, set as the root's `theme` by the root script of each screen, also when the scene is loaded alone. No scene file holds a color of the look. The default font size is 14 and the default font is Godot's.
- **Type variations:** `ScreenBackground` and `ShadePanel` (Panel); `DataLabel` (console font), `DetailLabel` (console font, dim) and `CaptionLabel` (default font, dim) (Label); `ConsoleText` (RichTextLabel); `PrimaryButton` and `DangerButton` (Button); `CalmBar`, `AmberBar` and `DangerBar` (ProgressBar).
- **A number inside a button label, a heading or a sentence keeps the font of that label.** A label that exists to show a value is wholly in the console font.
- **Unchanged:** the scope's own colors, the Doppler colors that the manual reads from `ScopeTrace.theme`, and the black shade at 0.6 over the title screen's scope.

## What to revise
- **`title_screen.md`:**
  - R4: a `Background` (Panel, `ScreenBackground`) as the first child of `TitleScreen`, behind `Content`. It does not catch the mouse.
  - `BeginMonitoring` is a `PrimaryButton`; `FieldManualButton` and `Quit` are ordinary buttons.
  - `VolumeValue` and `VersionLabel` are `DataLabel`. `TaglineLabel`, `VolumeCaption` and `CreditLabel` are `CaptionLabel`. `TitleLabel` is a plain label. All font sizes stay.
  - Work out again the contrast of the text over the brightest part of the trace for Text and for Dim text, since the note today is about white text. If Dim text falls below 4.5 to 1, use a plain label for that text and say so.
  - R3: the example of the version becomes `v0.5.0`. The version is still read from the project setting and typed nowhere.
  - Correct the sentence that everything uses Godot's default theme, and the difference that says colors wait for Stage 5. Gradients and letter spacing are still absent.
- **`field_manual.md`:**
  - R8: `Background` becomes a Panel with the variation `ScreenBackground`. It is still opaque, still fills the window and still catches the mouse. Its old color (26, 26, 31) is gone.
  - A stated look for every other node: headings, names, running text and `Close` keep the default font; `Close` is an ordinary button. The numbers in the manual stand inside sentences, so they keep the default font.
  - `PhaseLabel` keeps its color from the scope's theme.
  - Correct the sentence that everything uses Godot's default theme.
- **Sizes in both:** the console font is wider and the theme's buttons may have other margins. Try both screens in a temporary copy with the theme's fonts and plausible margins. Say whether the measured figures still hold and correct those that do not. At 1280x720 everything on the title screen must still be inside the window without overlap, and all six shapes with their names and lines must still be in view when the manual opens.
- **Tests in both:** keep existing numbers and give new tests new numbers at the end. The root's theme is the shared one, with the scene loaded alone and, for the manual, also when it is opened from the title screen and during a run; Begin Monitoring is a primary button and no other button on these two screens is; the font of `VolumeValue`, `VersionLabel`, one heading and one button; the background's color is the palette's. Refer to `console_theme.md` for the search for typed colors.
- A list of the existing tests in `tests/` that must change with this stage and why, such as one that expects `Background` to be a `ColorRect`. Find them by a trial or by reading.
- A Stage 5 acceptance table in each file.
- What a person should look at.

## Done when
- `git grep -n "v0.4.0" -- hub/specs/title_screen.md` finds nothing.
- Neither file says that everything uses Godot's default theme, or that console styling is still to come.
- Every label and button of both trees has a stated look, by variation or by plain type.
- No value from the palette table of `hub/decisions.md` is typed in either file.
- The contrast figures for Text and Dim text over the trace are given with the way they were worked out.
- No text shown to the player, no button's behavior, no font size and nothing about music or the scope's movement has changed.
- Opening and closing the manual still changes nothing in a run, and the tests for it are untouched.
- The report lists every test number changed or added, by file, and includes the output of the checks in the top-level README. No other file is changed or left behind.
