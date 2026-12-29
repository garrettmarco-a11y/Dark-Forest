# Order 194: Add the map's colors to the palette and make the Known Worlds panel's line one function

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/console_theme.md (R1a; T1, T8, T9), hub/specs/galactic_map.md (R8, "The panel's line is written once"; T28), hub/specs/main_screen.md (R19)

## Goal
Two pieces that the galactic map will use are ready: its twelve colors as named constants beside the palette, and one function that makes the line of a known world. Nothing on the screen looks or reads differently.

This is a share of part 3 of "Splitting the work" in `galactic_map.md`. The shapes, the legend, the hover line and the view come in later orders.

Read first: the sections named above; the table under "For Stage 7" in `console_theme.md`; `scripts/ui/console_palette.gd`, `scripts/ui/status_view.gd`; `tests/test_console_theme.gd`, `tests/test_main_known_worlds_panel.gd`.

## Scope
- `scripts/ui/console_palette.gd`, `scripts/ui/status_view.gd`
- `tests/test_console_theme.gd`, `tests/test_status_view.gd`, `tests/test_main_known_worlds_panel.gd`

Other orders of this plan run at the same time. Do not touch `scripts/sim/`, `scripts/ui/readout_format.gd`, any scene, any other test file, or `hub/`.

## What to build
- **The colors:** the twelve constants of R1a in a group of their own after the palette. Ten are written as another name of a palette color, for example `const MAP_QUIET := TEXT`. Only `MAP_SIGNAL` and `MAP_HUNTER` have a value of their own.
- **The line:** `StatusView.known_world_line(entry: Dictionary) -> String`, static, takes one entry of `KnownWorlds.panel_entries` and returns the line of `main_screen.md` R19. `show_known_worlds` calls it for each world. The panel's text, its `No known worlds.` and its scrolling stay as they are.

Do not add `Ids.STRUCK` or `Ids.SIGNAL`, a map script or a map scene.

## Tests
- `console_theme.md` T1, T8 and T9, changed as its table for Stage 7 says for "the map's colors": the two new values in `COLORS`, and the ten other names in a second table with the color each stands for. `MIN_SCENES` stays 5, as the map's scene comes later.
- `galactic_map.md` T28: the function for the entries of a quiet, a returned and a destroyed world, and the panel's text with the same three, which is the three lines joined.
- Every present test of the panel passes unchanged. No check is loosened or removed.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- The twelve names, and what each stands for or its value, are those of R1a, checked by a test.
- The two new values stand once in `console_palette.gd` and in no other script and no scene.
- A search of `scripts/` finds the format of the known world's line in one place only.
- The report names two small temporary changes that each make a test fail, and which test: `MAP_STRUCK` set to another palette color, and a changed separator in `known_world_line`. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
