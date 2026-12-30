# Order 218: Shade the warm sectors on the galactic map, with their hover line and legend row

- Type: code
- Maker: builder-1

# Order: Shade the warm sectors on the galactic map, with their hover line and legend row

- Type: code
- Spec: hub/specs/galactic_map.md (R14, R5, R8 to R13, and "Splitting the work", step 6), hub/specs/console_theme.md (R1a, R4)

## Goal
The galactic map shades each sector that has a live trace, stronger for more traces. Pointing at a free place in such a sector tells how many live traces it has and in how many turns the next one fades. The legend names the shading.

The trace rule (`SectorTraces`, order 214) and the parts for the shading (`MAP_WARM`, `MAP_WARM_OPACITIES`, `MapChart.wedge`, `MapChart.sector_at`, `MapShapes.WARM`, order 215) are merged. Use them as they are.

## What to build
- `GalacticMap.open(state)` reads `SectorTraces.warm_sectors(state)` once and hands it on. `GalacticMap.open_with` and `MapCanvas.show_entries` get the second argument `warm_sectors`, with an empty default, so that existing calls still work.
- `MapCanvas` draws one wedge for each warm sector before the rings, through `MapShapes.draw_mark`, so it lies under everything else.
- The signal `MapCanvas.pointed(entry, warm)` as R14 gives it. A mark within reach always comes first. In a cold sector and outside the circle the line is empty.
- `GalacticMap.warm_text(warm)`, static, with the four forms of R14, for example `Sector NE · 2 live traces · next fades in 3 turns`.
- The eleventh legend row, `LegendWarm`, with its sample and the text `Warm sector, stronger for more live traces`. The layout is that of R12.
- Read "Three traps for the builder" in `galactic_map.md`, "Files and classes", first.

The map changes no rule, makes no random draw and adds no log line.

## Tests
- `galactic_map.md` T42 to T51, and T29, T31 and T36 as they read now.
- The existing tests marked "6" in the table "Existing tests that change in Stage 7b" of `galactic_map.md`, changed only as that table says.
- Every other test of the map and of the play screen passes unchanged.

## Scope
- `scripts/ui/galactic_map.gd`, `scripts/ui/map_canvas.gd`
- `scenes/galactic_map.tscn`
- `tests/test_galactic_map_*.gd`, and new test files whose names begin with `tests/test_galactic_map`, with their `.uid` files

No other file. Other orders change the readout, the turn report and the replay test at the same time. If a test outside this list fails because of the change, name it in the report and do not change it.

## Done when
- The tests above exist and pass, and the checks in the top-level README pass. Their output is in the report.
- Of the map's scripts only `galactic_map.gd` names `SectorTraces`, once, for `warm_sectors`. None names `sector_traces` or a `SECTOR_TRACE` constant (T51).
- `scripts/ui/console_palette.gd`, `map_chart.gd`, `map_shapes.gd` and `map_sample.gd` are unchanged, and so is everything under `scripts/sim/`.
- At 1280x720 and at 1920x1080 the legend with eleven rows, the chart and the hover line lie inside the window and do not overlap (T36). The report gives the legend's height at both sizes beside the figure in the spec.
- Both blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
