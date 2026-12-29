# Order 198: Build the maths of the galactic map's chart

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/galactic_map.md (R5, R6, R9; T18 to T22, T26)

## Goal
`MapChart` turns a bearing and a distance into a point on the chart, gives the rings, the sector lines and the names with their places, gives the two ends of the stretched mark, and finds the mark under the pointer. It draws nothing, and nothing on the screen changes yet.

This is part 2 of "Splitting the work" in `galactic_map.md`.

Read first: the sections named above; "Files and classes" with its two traps for the builder; R1 for the keys of an entry; R12 for the sizes of the chart; `Ids.SECTORS` in `scripts/sim/ids.gd`; `tests/test_sources.gd`.

## Scope
- `scripts/ui/map_chart.gd` (new), with its `.uid`
- New test files whose names begin with `tests/test_map_chart`, with their `.uid`

Two other orders of this plan run at the same time. One builds the shapes of the marks and adds ids, the other a record in the state. Do not touch any existing file, `scripts/sim/`, any scene, or `hub/`.

## What to build
- `MapChart` extends `RefCounted`, is never instantiated and has only constants and static functions.
- The constants `RING_DISTANCES`, `RIM_MARGIN`, `STRETCH_MIN_LENGTH` and `HIT_RADIUS` with the values of the spec. They stay here and not in `balance.gd`.
- `MapChart.point(bearing, distance, centre, radius) -> Vector2` by the formula of R5. Bearing and distance may be fractions, and a distance above 100 is on the rim.
- The centre and the radius for a canvas of a given size.
- The bearings of the eight sector lines, and the eight names with their bearings, taken from `Ids.SECTORS`.
- The places of the sector names (14 pixels outside the rim) and of the four distances (on the line at 22.5 degrees), so that the later drawing code only has to draw them.
- The two ends of a `SIGNAL` that is not `sharp`, by the three steps of R6.
- `MapChart.mark_at(entries, pointer, centre, radius) -> int` by R9.
- Where the spec gives a function no name, choose one and state it in the report.

It takes entries as plain dictionaries with the keys of R1. Do not build `MapMarks`, a shape, a canvas or a scene, and do not add an id. In the tests write the entries by hand, with the kinds as literals such as `&"SIGNAL"`.

## Tests
- T18 to T22 and T26, with the figures of the spec as literals.
- Also: a mark beyond the rim is found at the rim, where it is drawn; an empty list of entries gives -1.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column.
- All five rows of the table in R6 are checked within 0.1 pixel.
- A search of `map_chart.gd` finds no color value, no drawing call and no random call.
- The report lists the name and the arguments of every function, for the order that builds the view.
- The report names four small temporary changes that each make a test fail, and which test: the bearing growing counterclockwise; no clamp at 100 light-years; the stretched mark found before a sharp one; the earlier of two equally near marks found. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No existing file is changed.
