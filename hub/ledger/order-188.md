# Order 188: Revise known_worlds.md, weapons.md and turn_and_endings.md: the distance as last read and the record of struck worlds

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/known_worlds.md, hub/specs/weapons.md, hub/specs/turn_and_endings.md

## Goal
The specs say what the run records for the galactic map: the distance at which each known world was last read, and each civilization struck on first contact. No rule reads these records, and the game plays exactly as before.

Read first: Stage 7 in `hub/roadmap.md`; "The galactic map" in `hub/decisions.md`; `known_worlds.md` R2 to R4, R8, R10, R11 and R13; `weapons.md` R8, R9 and R12; `turn_and_endings.md` R2, R3, R9 and R10; `scripts/sim/known_world.gd`, `known_worlds.gd`, `strikes.gd`, `archive.gd` and `game_state.gd`; `tests/stage_5_replay.gd`.

## Scope
Only the three specs named above. Four other orders of this plan run at the same time and write `galactic_map.md` with `console_theme.md`, and revise `signals.md`; `main_screen.md`; and `field_manual.md`. Do not touch those files.

## Settled for all five orders
- **Bearing:** `SignalData.bearing()`, 0 to 359, worked out from the signal's own data. `signals.md` owns it. It is the same at every return, so a known world's record stores no bearing: it is that of its `signal_data`.
- **Verified range:** the range of the signal on the scope is verified once a Stealth Probe has succeeded on it or the analyzer has verified it. A failed probe and a Quantum Spy do not verify it.
- **Distance as read:** `KnownWorlds.read_distance(state)` for the signal on the scope: its `distance` if the range is verified, otherwise `distance + range_error`, at least 1. No upper limit: the chart draws anything above 100 on its rim.
- **On a known world:** the field `KnownWorld.read_distance`. It is set when the world is added, when it returns, and again when a returning world is left alone or destroyed, so that what was verified during that visit counts. In between it does not change.
- **Struck worlds:** `GameState.struck_worlds`, an array in the order struck, empty at New Game. Each entry is `{"bearing": int, "distance": int, "turn": int}`, with the distance as read at the strike.
- The map gets all this through `MapMarks.entries(state)`, which `galactic_map.md` owns.

## What to revise
- **`known_worlds.md`:** the new field in R2; where it is set, by the function that does it (R3, R7 or R8, R10, R11); a new rule for `struck_worlds`; the edge cases and the tests. Check each way a returning world can leave the scope: no action, waiting after a miss, an emergency collapse that misses, a hit. Check also a Hunter that takes the place of a world in the turn it returned.
- **`weapons.md`:** a strike that hits a civilization which is not a known world adds one entry to `struck_worlds`. This holds for both strike weapons and for the emergency collapse, whether or not the civilization was a threat. A returning world, a natural source, a Hunter and a miss add none. Say at which step it happens. It logs nothing and draws nothing.
- **`turn_and_endings.md`:** the new field in R2 with its value at New Game. In R9, `struck_worlds` joins the names that the Stage 5 replay leaves out, since the recording was made before the field existed; the recording itself does not change. `read_distance` lies inside `known_worlds`, which is already left out. State that the counts of the balance check do not change: 5 and 79 wins of 200.
- **Tests,** numbered: the distance as read before and after a probe, a right analyzer answer, a failed probe and a spy; the lower limit of 1; the record after being added, after a return with another reading, and after a verified visit; an entry for a hit with each weapon and with the emergency collapse, on a threat and on a harmless civilization; no entry in each of the cases above; New Game empties the list; `rng.state`, the log and every other field are the same as without the records.
- List the existing tests in `tests/` that name every field of the state or of a record and must change.

## Done when
- Each moment at which a record is made or changed is stated with the step it belongs to, in the same words in all three specs.
- No sentence lets a rule read `read_distance` or `struck_worlds`.
- No draw is added or moved, and no log line is added.
- The new tests have a setup that does not wait for chance and an expected value.
- The checks of the top-level README pass, with their output in the report.
- Only the three files are changed.
