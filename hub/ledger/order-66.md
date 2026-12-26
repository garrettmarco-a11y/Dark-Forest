# Order 66: The spectrum's ten bars, as a view of its own

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R16, T44)

## Goal
The drawing of the analyzer's spectrum exists as a finished control: give it ten levels and it draws ten bars, give it none and it draws an empty graph. It is not on the main screen yet; a later order puts it in the analyzer panel.

Read first: R16 of `hub/specs/main_screen.md`, `hub/specs/analyzer.md` R10 (where the levels come from), and `SpectrumDisplay` in `reference/decipher_minigame.py` for comparison. Where they differ, the spec wins.

## Scope
Only new files: `scripts/ui/spectrum_view.gd`, `tests/test_spectrum_view.gd`, and the `.uid` files Godot makes for them. Do not touch any existing file: other orders of this round change the rules, the readout and the tests, and one builds the scope's view.

## What to build
- **`SpectrumView`**, a `Control` with clipping on, that draws the four parts of R16 in their order inside its own rectangle.
- One method gives it the levels: ten floats, or an empty array. It keeps a copy and draws again. The levels it has now can be read.
- The static function `layout(size: Vector2, bands: Array)`, which returns the rectangle and the colour of each bar as R16 describes. The drawing uses this function, so that what is tested is what is drawn.
- A bar's colour comes from the level as given, before it is held or rounded. No number is written on the bars.
- It takes no mouse input and has no tooltip. It does not know the signal, the modulation, the attempts or the game, and refers to no file of `scripts/sim/`.
- The numbers and colours are named constants in this file, not in `balance.gd`.

## Tests
- T44 of `main_screen.md` for `layout`: the ten levels at 377x104 with their heights, widths, first and last position and colours, and the empty array. The last part of T44, on the connected screen, is left for the later order; say so in a comment.
- The smallest size the panel can give, 200x60, and a large one, 682x464: ten bars, none less than 8 wide, none overlapping another, all inside the rectangle and standing on the base line.
- Levels below 0.08 and above 1 are held for the height.
- Changing the caller's array afterwards does not change the view.
- The view in the scene tree at 377x104, with levels, with an empty array and never given any: two frames pass without a script error.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- T44 can be found by number in `tests/test_spectrum_view.gd` and passes with the spec's heights 6, 6, 24, 40, 40, 60, 60, 72, 80 and 16, give or take 1.
- `git grep -nE "signal_type|scripts/sim|randf|randi" -- scripts/ui/spectrum_view.gd` finds nothing.
- The report says whether the view was also looked at in a window, in a throwaway scene that is not committed. If no window could be opened, the report says so.
- `git diff --stat` shows only the new files.
