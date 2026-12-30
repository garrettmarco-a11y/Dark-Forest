# Order 215: Build the parts for the map's shading: the color, the wedge, the sector under a point and the shape

- Type: code
- Maker: builder-1

# Order: Build the parts for the map's shading: the color, the wedge, the sector under a point and the shape

- Type: code
- Spec: hub/specs/galactic_map.md (R14, R7, and "Splitting the work", step 5), hub/specs/console_theme.md (R1a)

## Goal
The pieces that a later order needs to shade warm sectors on the galactic map exist and are tested. Nothing changes on the screen yet.

## What to build
- In `scripts/ui/console_palette.gd`: `MAP_WARM`, written as another name for `AMBER`, and `MAP_WARM_OPACITIES: Array[float] = [0.10, 0.16, 0.22, 0.28]`. The strengths are the spec's proposal to the owner. Build them as they are.
- In `scripts/ui/map_chart.gd`: `wedge(sector, centre, radius)` with `WEDGE_STEPS` (32), and `sector_at(pointer, centre, radius)`, as `galactic_map.md` R14 gives them, with its rules for a point on a line, at the exact centre, on the rim and outside it.
- In `scripts/ui/map_shapes.gd`: the kind `MapShapes.WARM`, which `look()` and `draw_mark()` take with `kind`, `sector` and `count`, and with the radius as `length`.
- Read "Three traps for the builder" in `galactic_map.md`, "Files and classes", first.

This step needs nothing of the trace rule, which another order builds at the same time. Do not name `SectorTraces`, `sector_traces` or a `SECTOR_TRACE` constant in any script or test of this order.

## Not in this order
`MapCanvas`, `GalacticMap`, `MapSample`, the scene, the hover line, the legend row, and T42 to T51 of `galactic_map.md`. They come once this order and the trace rule are merged.

## Tests
- `galactic_map.md` T39, T40 and T41.
- `console_theme.md` T1 as it reads now, and T21.
- The existing tests marked "5" in the table of `galactic_map.md`, "Existing tests that change in Stage 7b", and those for the shading in `console_theme.md`, "What each screen has to change". `MAP_WARM` is not added to the table `COLORS` in `tests/test_console_theme.gd`.

## Scope
- `scripts/ui/console_palette.gd`, `scripts/ui/map_chart.gd`, `scripts/ui/map_shapes.gd`
- `tests/test_console_theme.gd`, `tests/test_map_chart.gd`, `tests/test_map_shapes.gd`

No other file. If a test outside this list fails because of the change, stop at the smallest change that keeps it passing within scope, and name it in the report.

## Done when
- The tests above exist and pass, and the checks in the top-level README pass. Their output is in the report.
- `scripts/ui/map_canvas.gd`, `scripts/ui/galactic_map.gd`, `scripts/ui/map_sample.gd` and `scenes/galactic_map.tscn` are unchanged, and every test of the map's view, layout, pointer and hover line passes unchanged.
- The amber's hex value stands in no new place, and no map script contains `Color(`.
- Both blocks of the balance check are printed and equal the Stage 6b rows of `turn_and_endings.md` R10, since this branch does not contain the trace rule. If the trace rule has been merged into the branch by then, they equal the blocks in the report of the order that built it.
- Only files in scope are changed.
