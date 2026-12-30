# Order 210: Revise galactic_map.md and console_theme.md: warm sectors on the map

- Type: spec
- Maker: analyst-1

# Order: Revise galactic_map.md and console_theme.md: warm sectors on the map

- Type: spec
- Spec: hub/specs/galactic_map.md, hub/specs/console_theme.md

## Goal
The specs say how the map shades each sector that has a live trace, how the player reads from the map how many traces it has and in how many turns the next one fades, and what the legend says.

Read first: `hub/roadmap.md` Stage 7b; `hub/decisions.md`, "The galactic map" and "Rules for sectors"; `galactic_map.md` R1, R5 and R7 to R13; `console_theme.md` R1a and R4; `scripts/ui/map_chart.gd`, `map_canvas.gd`, `map_shapes.gd`, `map_sample.gd`, `galactic_map.gd`; `scenes/galactic_map.tscn`; the tests whose names begin with `tests/test_galactic_map` and `tests/test_map`.

## Scope
- `hub/specs/galactic_map.md`
- `hub/specs/console_theme.md`

Four other orders revise other specs at the same time. Do not touch their files. `weapons.md` owns the trace rule: refer to it and do not restate it.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **State:** `GameState.sector_traces`, an `Array[Dictionary]`, each entry `{"sector": <id from Ids.SECTORS>, "turn": <int>}`, in the order made. Empty at New Game. Entries are never removed during a run; whether one is live is worked out.
- **Live:** current turn minus the entry's turn is less than `SECTOR_TRACE_TURNS` (5). A trace made on turn T is live on turns T to T+4. Turns left = 5 - (current turn - its turn), so 4 on turn T+1 and 1 on turn T+4.
- **Class:** `SectorTraces` in `scripts/sim/sector_traces.gd` (new, `RefCounted`, static functions only): `live_count(state, sector) -> int`; `detection_on_hit(state) -> int`, what a hit on the signal now on the scope would add for traces, 0 for no signal, a Hunter, an anomaly or a suppressed target; `warm_sectors(state) -> Array[Dictionary]`, one `{"sector", "count", "turns_left"}` for each sector with a live trace, in the order of `Ids.SECTORS`, where `turns_left` is that of the trace that fades next. `weapons.md` owns the rule and this class.
- **Constants** in `scripts/sim/balance.gd`: `SECTOR_TRACE_TURNS` 5, `SECTOR_TRACE_DETECTION` 10. Upgrades and Improved Cloaking do not change the 10.
- **Log line,** only when the amount is above 0: `Strike traced: sector {sector} was still warm. Detection +{amount}.`
- **Facts of a turn:** `TurnFacts.trace_detection` (int, 0 if none) and `TurnFacts.trace_sector` (id, `&""` if none), set by the strike rule on a hit that paid. The amount is the rule's full amount, also if detection was held at 100. `turn_report.md` owns `TurnFacts`.
- **No random draw** anywhere in this.

## What the specs must say
`galactic_map.md`:
- **Where the map gets it.** `MapMarks.entries(state)` and its twelve keys stay as they are. The map reads warm sectors only through `SectorTraces.warm_sectors(state)`, once at opening, and keeps the result like the entries. Give the changed signature of any function that opens or draws the map, with a default so that existing calls still work.
- **The shading.** The whole wedge of a warm sector, from the post to the rim, between its two sector lines, under the rings, the lines, the texts and all marks. The strength grows with the number of traces. At most one strike ends a turn, so 1 to 4 traces can be live on a turn the player acts in; say what a larger number, set by a test, looks like.
- **Reading it.** The hover line, when the pointer is inside the circle in a warm sector and no mark is within reach, says the sector, the number of live traces and in how many turns the next one fades, for example `Sector NE · 2 live traces · next fades in 3 turns`, with the singular forms written out. A mark within reach always comes first. In a cold sector the line stays empty. Say how the sector is found from the pointer's position, including on a line, at the exact centre and outside the rim.
- **The legend** has one more row that names the shading, with a sample. Measure the new height of the legend at 1280x720 and 1920x1080 and give it.
- Which sentences of R8, R9, R10 and R13 change. The shading tells only what the player's own strikes have done.
- Edge cases: all eight sectors warm, a warm sector under the current signal's bar and under a Hunter, New Game.
- Numbered tests for each of these, with states and entries made by hand, and a table of the existing tests that change. How the work splits into code orders, given that the trace rule is merged first.

`console_theme.md`:
- The color of the shading in R1a: another name for the palette's `AMBER`, translucent, with an opacity for 1, 2, 3 and 4 or more traces, **proposed for the owner**. Check in a temporary trial that every mark and text on the chart is still readable on the strongest shading, above all `MAP_DEVELOPING`, which is the same amber, and `MAP_STRUCK`, the dimmest. Give the contrasts measured and choose the opacities by them.
- The two map colors that R1a still calls proposed were approved by the owner on 2026-12-29 (`hub/decisions.md`). Say so.
- The style of any new node in R4, and the tests that change.

Choices left open go under "Open questions" with a default. What only the owner can judge, whether the shading reads at a glance, goes under what a person looks at.

## Done when
- The acceptance line of Stage 7b on the map is covered part by part (shaded, stronger for more traces, the number, the turns until the next one fades, the legend, translucent amber, strengths proposed) by a rule and a numbered test; a table names which.
- Every name, number and text of the shared contract that the specs use appears unchanged.
- The two files agree on names, opacities and nodes.
- The report gives the measured contrasts and sizes and how they were measured. Nothing of the trial is committed.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the two files in scope are changed, and the checks in the top-level README pass.
