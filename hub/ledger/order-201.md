# Order 201: Build MapMarks: what is on the galactic map, as plain values

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/galactic_map.md (R1 to R4, R13, Edge cases; T1 to T17)

## Goal
`MapMarks.entries(state)` gives one plain entry for each mark on the galactic map, and never tells more than the player has been told. Nothing on the screen changes yet, and the game plays exactly as before.

This is part 1 of "Splitting the work" in `galactic_map.md`. The bearing, the sector, the distance as read, the record of struck worlds and the ids `STRUCK` and `SIGNAL` are already merged.

Read first: the sections named above; "Files and classes" with its two traps for the builder; "Setting up" and "Comparing two entries" under "How to test"; `scripts/sim/known_worlds.gd`, `known_world.gd`, `signal_data.gd`, `signals.gd`, `game_state.gd`, `ids.gd`; `tests/test_known_worlds_support.gd`, `tests/test_struck_worlds.gd`; K77 in `tests/test_known_worlds_distance.gd`.

## Scope
- `scripts/sim/map_marks.gd` (new), with its `.uid`
- New test files whose names begin with `tests/test_map_marks`, with their `.uid`

Another order of this plan runs at the same time and builds the view in `scripts/ui/` and `scenes/`. Do not touch any existing file, `scripts/ui/`, any scene, or `hub/`.

## What to build
- `MapMarks` extends `RefCounted`, is never instantiated and has only constants and static functions.
- `MapMarks.entries(state: GameState) -> Array[Dictionary]`: the twelve keys of R1 in every entry, the marks of R2 in the order of R2, the signal by R3, the Hunter by R4.
- Existing functions are used and not copied: `SignalData.bearing()`, `SignalData.sector()`, `SignalData.sector_of_bearing()` for a struck world, `KnownWorlds.read_distance(state)`, `KnownWorlds.panel_entries(state)` and `KnownWorlds.readout_values(state)`. `low` and `high` come from the function that makes the values of the readout.
- `panel_entries` is sorted by the last change. The known worlds on the map go by number within each kind, so match each world with its panel entry by its designation and not by its place in the list.
- The result is the caller's own: changing it changes nothing in the state.
- No random draw, no log line, no change to the state.

Do not build the view, a scene or a button.

## Tests
- T1 to T17, with the states made by hand as the spec describes.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each of T1 to T17 is found in the test files and checks every value of its "Expect" column.
- T14 compares a quiet threat with a quiet harmless world at all three present stages. T15 compares a natural signal with a civilization. T16 walks through nested values too.
- K77 passes with `tests/test_known_worlds_distance.gd` unchanged.
- The Stage 5 replay test passes with its fixture unchanged, and both printed blocks of the balance check are in the report and unchanged (5 and 79 wins of 200).
- A search of `map_marks.gd` finds no random call and no `add_log`.
- The report names five small temporary changes that each make a test fail, and which test: `stage` used in place of `seen_stage`; the true distance of a quiet world used in place of `read_distance`; a returning world on the scope given a second mark; the Hunter's distance not divided by the length of the countdown; a natural source kept after it was struck. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No existing file is changed.
