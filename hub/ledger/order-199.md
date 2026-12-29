# Order 199: Build the shapes of the map's marks, the legend sample and the hover texts

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/galactic_map.md (R1, R7, R8, R10; T23 to T25, T27), hub/specs/console_theme.md (R1a)

## Goal
Each kind of mark on the galactic map has its shape and its color as data, one function draws any of them, a small control shows one mark for the legend, and one function gives the hover line for any mark. Nothing on the screen changes yet.

This is the rest of part 3 of "Splitting the work" in `galactic_map.md`. The colors and `StatusView.known_world_line` (T28) are already built.

Read first: the sections named above; "Files and classes" with its two traps for the builder; `scripts/ui/console_palette.gd`, `scripts/ui/console_theme.gd`, `scripts/ui/status_view.gd`; `scripts/sim/ids.gd`; `tests/test_ids.gd`, `tests/test_sources.gd`.

## Scope
- `scripts/sim/ids.gd`: only the two new constants
- `tests/test_ids.gd`: only where the two new constants require it
- `scripts/ui/map_shapes.gd`, `scripts/ui/map_sample.gd`, `scripts/ui/galactic_map.gd` (all new), with their `.uid`
- New test files whose names begin with `tests/test_map_shapes` or `tests/test_map_hover`, with their `.uid`

Two other orders of this plan run at the same time. One builds `MapChart`, the other a record in the state. Do not use `MapChart` or `struck_worlds`, which are not there yet. Do not touch any other file in `scripts/` or `tests/`, any scene, or `hub/`.

## What to build
- `Ids.STRUCK` and `Ids.SIGNAL`, with the values `&"STRUCK"` and `&"SIGNAL"` (R1).
- **`MapShapes`**, extends `RefCounted` and is never instantiated: for each kind the points around (0, 0), whether the shape is filled, and its color, all from the table of R7. The three stages of `RETURNED` have one shape and three colors. The listening post is there too, as the legend shows it.
- **The stretched mark** is given its bearing and the length between its two ends in pixels by the caller. Where the ends lie is the business of `MapChart` (R6). The round ends reach 5 pixels beyond them.
- **The dart's direction** comes from the bearing.
- **One function draws a mark** on a given `CanvasItem` at a given point. The chart and the legend will both use it. The Hunter's number, with its box, is drawn here too. The caller says on which side it stands, as R7 has a rule for the chart and R10 puts it at the right in the legend.
- **`MapSample`**, a `Control` of 48 x 24 that draws one mark through that function, so that it can show each of the ten samples of R10.
- **`GalacticMap`** in `galactic_map.gd`, extends `Control`, for now with nothing but the static `hover_text(entry: Dictionary) -> String` of R8. For a known world it calls `StatusView.known_world_line` with `entry["world"]` and does not make the line a second time.
- Every color is a `MAP_` constant of `ConsolePalette`.
- Where the spec gives a function no name, choose one and state it in the report.

Do not build `MapMarks`, the canvas, the scene, the legend's rows, opening or closing.

## Tests
- T23, T24, T25 and T27. The entries are written by hand with the twelve keys of R1.
- `MapSample` for each of the ten samples of R10: its size is 48 x 24, it draws without an error, and it asks `MapShapes` for the shape and the color.
- Compute the contrasts of T24 in the test from the colors.
- No check of `test_ids.gd` is loosened or removed.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column.
- The eight examples of R8, the Hunter with `1 turn left`, the range `1–-2 ly` and the struck world at 104 light-years are compared letter for letter.
- A search of the three new scripts finds no color value and no random call.
- The format of the known world's line stands in `status_view.gd` only.
- The report lists the name and the arguments of every function, for the order that builds the view.
- The report names three small temporary changes that each make a test fail, and which test: the dart pointing away from the post; two kinds with the same shape; a hyphen in place of the en dash in a range. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
