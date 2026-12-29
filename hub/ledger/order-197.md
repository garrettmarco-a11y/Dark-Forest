# Order 197: Record the worlds struck on first contact

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/known_worlds.md (R16, R13; K72, K74, K76, K77), hub/specs/weapons.md (R9 case 2 item 6, R16; T84, T94 to T96), hub/specs/turn_and_endings.md (R2, R3, R5; T1, T2, T73, T95, T96)

## Goal
The state of a run keeps one entry for each civilization that a strike destroyed without its ever having been a known world: its bearing, the distance as read and the turn. It is for the galactic map only. No rule reads it, and the game plays exactly as before.

Read first: the sections named above; "Existing tests that change" for Stage 7 in all three specs; `scripts/sim/game_state.gd`, `known_worlds.gd`, `strikes.gd`, `signal_data.gd`; `tests/test_known_worlds_distance.gd`.

## Scope
- `scripts/sim/game_state.gd`, `scripts/sim/known_worlds.gd`, `scripts/sim/strikes.gd`
- Existing tests, only where the new field or entry requires it: `tests/test_game_state.gd`, `test_turn.gd`, `stage_5_replay.gd`, `test_stage_5_replay.gd`, `test_strikes.gd`, `test_rules_together.gd`, `test_weapons_known_worlds.gd`, `test_known_worlds_distance.gd`, `test_turn_known_worlds.gd`, `test_known_worlds_support.gd`
- New test files whose names begin with `tests/test_struck_worlds`, with their `.uid`

Two other orders of this plan run at the same time. Do not touch `scripts/sim/ids.gd`, `tests/test_ids.gd`, anything in `scripts/ui/`, any scene, any other test file, or `hub/`.

## What to build
- `GameState.struck_worlds`, an array, empty at the start and after New Game. `snapshot()` holds it by value.
- The entry, a dictionary with exactly the keys `bearing`, `distance` and `turn`, all int, as in R16 of `known_worlds.md`. The bearing is `bearing()` of the signal; the distance is `KnownWorlds.read_distance(state)`.
- It is added at the moment that `weapons.md` R16 names, for a hit by a Relativistic Strike, a Dimensional Collapse or an emergency collapse. It makes no draw and logs no line.
- **K77 allows the name `struck_worlds` only in `known_world.gd`, `known_worlds.gd`, `game_state.gd` and the later file of `MapMarks`.** So the entry is made by a function of `KnownWorlds` that `strikes.gd` calls.
- `panel_entries` and `readout_values` do not show it.

Do not build `MapMarks` or any part of the map.

## Tests
- `weapons.md` T94 to T96 and T84; `turn_and_endings.md` T1, T2, T73, T95 and T96; `known_worlds.md` K72, K74, K76 and K77.
- An earlier order left out the parts on `struck_worlds` and marked the places with `LATER ORDER:` in `test_known_worlds_distance.gd` and `test_weapons_known_worlds.gd`. Fill in each and remove the comment.
- The specs list the existing tests that change. The part about `read_distance` is already done. Only what concerns `struck_worlds` is left.
- `tests/record_stage_5_replay.gd` and the recording stay as they are.
- No check is loosened or removed. If the specs contradict each other, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column.
- A search of `tests/` finds no `LATER ORDER:`.
- The Stage 5 replay test passes with its fixture unchanged, and T73 counts 4, 7, 4, 12, 9 and 12 entries.
- Both printed blocks of the balance check are in the report and are the same as on the commit the order started from (5 and 79 wins of 200).
- The report names four small temporary changes that each make a test fail, and which test: a struck natural source recorded; a returning world recorded; the true distance recorded in place of the distance as read; the list not emptied by New Game. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
