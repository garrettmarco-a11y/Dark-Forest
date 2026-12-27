# Order 138: Build the console palette and the shared theme

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/console_theme.md (R1, R2, R3, R5, How to test)

## Goal
The thirteen colors, the two detection bands and the one shared theme exist in code, with tests, ready for the screens to use. No screen uses them yet, so the game looks and plays as before.

Read first: `hub/specs/console_theme.md` in full, and "The console look" in `hub/decisions.md`.

## Scope
Only these new files, and the `.uid` files Godot makes for them:
- `scripts/ui/console_palette.gd`
- `scripts/ui/console_theme.gd`
- `tests/test_console_theme.gd`

Two other orders of this plan run at the same time. One changes `scenes/main_screen.tscn`, `scripts/ui/status_view.gd` and the tests of the play screen. The other corrects R4, R6 and some tests of `console_theme.md`, but not R1, R2, R3, R5 or the tests named below. Do not touch any scene, any existing script or any existing test. Do not change anything under `fonts/`, `audio/` or `scripts/sim/`, nor `project.godot`.

## What to build
- **`ConsolePalette`** (R1, R5): the thirteen colors and `DETECTION_BAND_AMBER` (50) and `DETECTION_BAND_RED` (75), and no other constant.
- **`ConsoleTheme.shared()`** (R2): static, no arguments. It builds the theme on the first call and returns the same object every time. Default font size 14, no default font, and no font size set for any type.
- **Every type and variation of R3**, with the boxes, colors, fonts and margins given there: panels, labels, `ConsoleText`, the three kinds of button with the focus ring, the four kinds of bar, the scroll bars and the slider. Colors come from `ConsolePalette`. The two font files are loaded from `fonts/`.
- Both classes extend `RefCounted` and are never instantiated. There is no `.tres` file and no autoload.

The screens set the theme in later orders. Do not add `_init()` to them here.

## Tests
T1 to T9 and T11 to T13 of the spec, under their numbers, in `tests/test_console_theme.gd`. These are the ones marked **A**.
- Expected colors are written in the test as literals, as the spec says.
- The color search is one function. T8 proves it with all the samples of the spec, and T9 uses it on every script and scene.
- Leave out T10 and T14 to T20. They need the screens.
- Free every node a test makes.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- T1 to T9 and T11 to T13 are in `tests/test_console_theme.gd` under their numbers and pass.
- All tests that existed before pass unchanged.
- Both blocks of the balance check are printed and are the same as on the base branch.
- The report names two small temporary changes that each make a test fail, and which test: one palette value changed by one step, and one palette color typed as a literal in another script. Neither is committed.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
