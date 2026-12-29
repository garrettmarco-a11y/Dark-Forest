# Order 214: Build the trace rule: a successful strike leaves a trace in its sector and pays for the live ones

- Type: code
- Maker: builder-1

# Order: Build the trace rule: a successful strike leaves a trace in its sector and pays for the live ones

- Type: code
- Spec: hub/specs/weapons.md (R17, and R6, R8 to R13), hub/specs/turn_and_endings.md (R2 to R6, R9, R10), hub/specs/reconnaissance.md (R13), hub/specs/turn_report.md (R3, the two fields only), hub/specs/known_worlds.md (K34)

## Goal
The rule of triangulation (Stage 7b) is in the simulation, with its tests. A strike that hits anything but a Hunter or a suppressed target pays 10 detection for each trace already live in the target's sector, and then leaves a trace there. Nothing on the screen changes, apart from the new line in the event log.

## What to build
- `scripts/sim/sector_traces.gd`: class `SectorTraces` with `live_count`, `detection_on_hit` and `warm_sectors`, as `weapons.md` R17 gives them.
- `GameState.sector_traces`, in `snapshot()` and emptied by New Game.
- `SECTOR_TRACE_TURNS` (5) and `SECTOR_TRACE_DETECTION` (10) in `scripts/sim/balance.gd`.
- The steps on a hit in the order of `weapons.md` R17, for the Relativistic Strike, the Dimensional Collapse and the emergency collapse, with the log line `Strike traced: sector {sector} was still warm. Detection +{amount}.` when the amount is above 0.
- `TurnFacts.trace_detection` and `TurnFacts.trace_sector`, set by the strike rule.
- No random draw is added or moved.

## The old replay goes
`turn_and_endings.md` R9, "The order of building", step 1: delete `tests/stage_5_replay.gd`, `tests/record_stage_5_replay.gd` and `tests/test_stage_5_replay.gd` with their `.uid` files, and `tests/fixtures/stage_5_replay.jsonl`. Make no new recording and add no `play_replay` file: a later tool order does that. Name in the report the tests in the deleted test file that R9 and the table "Existing tests that change for Stage 7b" say are to move to the new file (carriage returns, short messages), so that the later order can take them from the git history.

## Tests
- `weapons.md` T97 to T117.
- `turn_and_endings.md` T97 to T102, and T1, T2 and T37 as they read now. Both specs use the numbers T97 to T102, so put the spec's name in a comment beside each.
- `reconnaissance.md` T3 as it reads now, with a live trace in the sector.
- The existing tests listed in `weapons.md`, "Existing tests that change for the traces", and in `turn_and_endings.md`, "Existing tests that change for Stage 7b". No other test is weakened or removed. If another test fails because of the rule, change it only as far as the rule asks and name it in the report.
- `known_worlds.md` K34: the rows for fixed seeds 1 and 11 stay digit for digit. For fixed seed 27 and sensible seeds 1, 5 and 27, put the values of this build into the test. Take "Stage 5" out of the names of the test and its constant.

## Scope
- `scripts/sim/`
- `tests/`, except `tests/test_console_theme.gd`, `tests/test_map_chart.gd`, `tests/test_map_shapes.gd` and `tests/test_field_manual*.gd`

Nothing under `scripts/ui/`, `scenes/`, `hub/`, `factory/`, `audio/`, `fonts/` or `reference/`. Another order builds the map's shading parts at the same time in `scripts/ui/`. The readout's sector line, the turn report's line, the map and the manual are later orders.

## Done when
- Every numbered test above exists and passes, and the checks in the top-level README pass. Their output is in the report.
- The four old replay files and the three `.uid` files are gone, and nothing under `tests/` or `scripts/` loads them or names them.
- Of the constants in `balance.gd`, only the two new ones are added and no other value changes.
- The policies, their constants, the seeds and the limits in `tests/test_full_run.gd` are unchanged. Both blocks of the balance check are printed, and two runs print the same. No number is tuned to restore old counts.
- In a temporary copy of this build with `SECTOR_TRACE_DETECTION` set to 0, the two blocks equal the Stage 6b rows of `turn_and_endings.md` R10. The report says so. The copy is not committed.
- The report gives, for a later spec order to copy: both printed blocks in full, and for each of the four measured K34 games every column of the table in `known_worlds.md` and the number of `Strike traced` lines (at least one in each game). The list of known worlds is empty at the end of each of the four.
- Only files in scope are changed.
