# Order 202: Build the galactic map's view: the scene, the canvas, the legend, the hover line and closing

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/galactic_map.md (R5, R7 to R12; T29 to T33, T35 to T38, and part of T34), hub/specs/console_theme.md (R4 "The galactic map"; the Stage 7 table of existing tests that change; T9, T10, T14, T18)

## Goal
`scenes/galactic_map.tscn` is the finished full-window view: the chart with its marks, the legend, the hover line and a Close button, in the console theme. It opens with a list of entries and closes by its button, by M and by Escape. It is not yet part of the play screen, so the player sees no change.

This is part 4 of "Splitting the work" in `galactic_map.md`, apart from `open(state)`. `MapChart`, `MapShapes`, `MapSample`, `GalacticMap.hover_text` and the map's colors are already merged.

Read first: the sections named above; "Files and classes" with its two traps for the builder; R1 for the keys of an entry; `scripts/ui/map_chart.gd`, `map_shapes.gd`, `map_sample.gd`, `galactic_map.gd`, `field_manual.gd`, `console_theme.gd`; `scenes/field_manual.tscn`; `tests/test_field_manual_window.gd` for how a window, keys and the mouse are tested; `tests/test_map_hover.gd`.

## Scope
- `scenes/galactic_map.tscn` (new)
- `scripts/ui/map_canvas.gd` (new), with its `.uid`
- `scripts/ui/galactic_map.gd`
- `scripts/ui/map_chart.gd`, `map_shapes.gd`, `map_sample.gd`: only if a test of this order shows a fault in one of them. Name the fault in the report.
- `tests/test_console_theme.gd`: only `MIN_SCENES`, from 5 to 6
- `tests/test_console_title_and_manual.gd`: only what the Stage 7 table of `console_theme.md` lists with "the map's scene"
- New test files whose names begin with `tests/test_galactic_map`, with their `.uid`

Another order of this plan runs at the same time and builds `MapMarks` in `scripts/sim/`. Do not use `MapMarks`, which is not there yet. Do not touch `scripts/sim/`, `scenes/play.tscn`, `scenes/main_screen.tscn`, `scripts/ui/play_screen.gd`, any other test file, or `hub/`.

## What to build
- **`MapCanvas`**, a `Control`: draws the chart in the order of R5 and then the marks in the order given, through `MapShapes.draw_mark`. Places come from `MapChart` and are worked out at each drawing. It finds the mark under the pointer with `MapChart.mark_at`. The side of the Hunter's number follows R7.
- **The scene and its layout** by R12, with the node names, types and font sizes of the specs. It is hidden in the scene file.
- **The legend** by R10, filled at the first opening and kept.
- **The hover line** by R8, with the existing `hover_text`.
- **Opening.** The spec's `open(state)` takes the entries from `MapMarks`. In this order build `open_with(entries: Array[Dictionary])`, which does everything else in R11: the legend the first time, keeping the entries, the empty hover line, the drawing, showing, and the focus. A later order adds `open(state)`, which only calls `MapMarks.entries(state)` and hands the result on. Say this in one comment at `open_with`.
- **Closing, the keys and the focus** by R11, with the signal `closed`. A key is marked as handled before `close()` is called, and a repeated key is handled and ignored.

Do not build the `Map` button or anything on the play screen.

## Tests
- T29 to T33 and T35 to T38, with `open_with` in place of `open`. The entries are written by hand with the twelve keys of R1.
- Of T34: open, move the pointer over every mark, click on each with every button. The map stays open, the entries are unchanged, and a button placed behind the map was not pressed. The comparison of the run's state belongs to the later order; mark its place with a comment that begins `LATER ORDER:`.
- The map's part of T10 and T14 of `console_theme.md` in the existing test file. `GalacticMap` inside `play.tscn` belongs to the later order.
- No check is loosened or removed.
- If the specs contradict each other, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column, apart from the part of T34 left to the later order.
- At 1280x720 and at 1920x1080 nothing visible lies outside the window or over another part, and the chart's radius is 282 and 462.
- Before the first opening the only texts in the scene are `Galactic Map` and `Close`.
- A search of the scene and of the map's scripts finds no color value and no random call.
- The report names five small temporary changes that each make a test fail, and which test: a key with `echo` closing the map; `closed` sent before the map is hidden; the legend filled again at the second opening; the hover line kept when the pointer leaves a mark; the chart not drawn again after a change of size. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
