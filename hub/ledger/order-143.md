# Order 143: Put the title screen and the field manual in the console theme

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/title_screen.md (R4, How to test), hub/specs/field_manual.md (R8, How to test), hub/specs/console_theme.md (R2, R4, What each screen has to change, How to test)

## Goal
The title screen and the field manual take the shared console theme. Begin Monitoring is the blue primary button, the volume's value and the version are in the console font, and both screens stand on the palette's background. Their texts, sizes, buttons and behavior do not change.

Read first: R4 of `title_screen.md`, R8 of `field_manual.md`, "Tests that exist already" in both, and R2 and R4 of `console_theme.md`. The palette and the theme are already built (order 138).

## Scope
- `scenes/title_screen.tscn`, `scenes/field_manual.tscn`
- `scripts/ui/title_screen.gd`, `scripts/ui/field_manual.gd`
- `tests/test_title_screen.gd`, `tests/test_app.gd`, `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`, `tests/test_field_manual_in_play.gd`, only where the look makes a change necessary or to add the tests below
- one new test file, `tests/test_console_title_and_manual.gd`, with its `.uid`

Another order of this plan puts the play screen in the theme. Do not touch `scenes/main_screen.tscn`, `scenes/play.tscn`, any other script in `scripts/ui/` or any other test file. On this branch the play screen still has the old look, so no test may expect the theme on its root. Do not change `scripts/ui/console_palette.gd`, `scripts/ui/console_theme.gd` or `tests/test_console_theme.gd`, nor anything in `scripts/sim/`, `scripts/audio/`, `fonts/`, `audio/`, `hub/` or `project.godot`. If the theme seems wrong, say so in the report.

## What to build
- **Title screen:**
  - `title_screen.gd` sets `ConsoleTheme.shared()` as the root's `theme` in `_init()`.
  - `Background`, a `Panel` with the variation `ScreenBackground`, is the first child of `TitleScreen`, before `Content`. It fills the window and ignores the mouse.
  - `BeginMonitoring` is a `PrimaryButton`. `VolumeValue` and `VersionLabel` are `DataLabel`. `TitleLabel`, `TaglineLabel`, `VolumeCaption`, `CreditLabel`, `FieldManualButton`, `Quit` and `VolumeSlider` have no variation.
  - `Shade` keeps its black at 0.6, the only color in the scene. All font sizes stay on the nodes.
- **Field manual:**
  - `field_manual.gd` sets `ConsoleTheme.shared()` as the root's `theme` in `_init()`. `ManualTheme` goes from the scene.
  - `Background` becomes a `Panel` with the variation `ScreenBackground`. It is still opaque and as large as the window, and it stops the mouse and the wheel as before.
  - No label and no button has a variation. `PhaseLabel` keeps the scope's color, set on the node, and `PhaseSample` stays a `ColorRect`.
- No color of the look, style box or font file is typed in a scene or a script.

## Tests
Each test can be found by its number and spec.
- **`title_screen.md`:** new T26 to T30.
- **`field_manual.md`:** new T20 to T22, in all three places where the manual can be: by itself, in the title screen and in `scenes/play.tscn` during a run. T15 as it now reads: only the helper `_layout_problem` in `test_field_manual_window.gd` changes, for `Background`.
- **`console_theme.md`**, in `tests/test_console_title_and_manual.gd`: the part of T10, T14, T18 and T19 that concerns `title_screen.tscn`, `field_manual.tscn` and, for T10, `app.tscn`. The parts about the play screen belong to the other order; their absence is not a fault of this one.
- Where a test of one spec covers one of another completely, write it once and name both numbers in its comment.
- Every other existing test of the two screens passes as it stands. Those that open the manual during a run and compare the run before and after are not touched.
- Do not delete or loosen any check. Free every node a test makes. If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- The tests named above are in the test files under their numbers and pass.
- The root of each of the two scenes has the object `ConsoleTheme.shared()` as its theme, before and after it enters the tree, and so has the manual inside the title screen and inside `scenes/play.tscn`.
- Begin Monitoring is the only primary button of the two screens.
- The contrast of each of the six labels on the title screen over the brightest shaded trace is at least 4.5 to 1. The report gives the figure.
- At 1280x720 everything on the title screen lies inside the window without overlap, and all six shapes of the manual with their names and lines are in view when it opens.
- `Color(` stands in these two scenes only once, for `Shade`. Neither holds a `Theme` or a `StyleBox`. T9 of `console_theme.md` still passes.
- Opening and closing the manual still changes nothing in a run, and the title screen still starts a run, sets the volume and quits as before.
- The report names two small temporary changes that each make a test fail, and which test: `BeginMonitoring` without its variation, and the manual without the line that sets the theme. Neither is committed.
- The report lists every existing test that was changed, with the reason.
- Both blocks of the balance check are printed and are the same as on the base branch.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
