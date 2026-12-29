# Order 193: Record the distance at which each known world was last read

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/known_worlds.md (R2, R3, R7, R10, R11, R15; K3, K10, K70 to K77), hub/specs/weapons.md (R9 case 2 item 5, R11 step 4a, R12 step 3a; T84, T89, T93), hub/specs/turn_and_endings.md (R4 step 3, R5; T78, T85, T90, T96)

## Goal
Each known world keeps the distance at which the player last read it, for the galactic map. No rule reads it, and the game plays exactly as before.

Read first: `known_worlds.md` R15 with its three tables, "How to test" and "Existing tests that change"; the same list in `weapons.md` and `turn_and_endings.md`; `scripts/sim/known_world.gd`, `known_worlds.gd`, `strikes.gd`, `archive.gd` and `turn.gd`.

**Which spec to follow.** `archive.md` R6 step 5a and the paragraph after its table of rolls still say that the record of a returning world stays as it is when the player takes no action. That is out of date and is being corrected by another order of this plan. `known_worlds.md` R15 holds: in that step `read_distance` of a returning world is set again, and nothing else of its record changes.

## Scope
- `scripts/sim/known_world.gd`, `scripts/sim/known_worlds.gd`
- `scripts/sim/archive.gd`, `scripts/sim/strikes.gd`, only if a call there keeps `add_from_scope` or `mark_destroyed` from being reached for a returning world
- Existing tests, only where they compare a record or put a returning world on the scope: `tests/test_known_worlds_support.gd`, `test_known_worlds.gd`, `test_known_worlds_acting.gd`, `test_known_worlds_turn.gd`, `test_known_worlds_interface.gd`, `test_archive.gd`, `test_archive_known_worlds.gd`, `test_rules_together.gd`, `test_strikes.gd`, `test_weapons_known_worlds.gd`, `test_turn_known_worlds.gd`
- New test files whose names begin with `tests/test_known_worlds_distance`, with their `.uid`

Other orders of this plan run at the same time. Do not touch `scripts/sim/signal_data.gd`, `signals.gd`, `ids.gd`, `balance.gd`, `game_state.gd`, anything in `scripts/ui/`, any other test file, or `hub/`.

## What to build
- The field `KnownWorld.read_distance`, also in `to_dict()`, at the place among the fields that R2 gives it.
- `KnownWorlds.read_distance(state) -> int` as in R15: the signal's `distance` if its range is verified, otherwise `distance + range_error`, at least 1, with no upper limit. A successful Stealth Probe or the analyzer verifies a range. A failed probe and a Quantum Spy do not.
- `add_from_scope` sets it on a new record. For a returning world it sets it again and changes nothing else.
- `maybe_return` sets it once the signal is on the scope.
- `mark_destroyed` sets it for a returning world, together with `destroyed_turn`.
- It makes no draw and logs no line. `panel_entries` and `readout_values` do not show it.

**Not in this order: `GameState.struck_worlds`** (`known_worlds.md` R16; `weapons.md` R9 case 2 item 6, R16, T94 to T96; `turn_and_endings.md` T95). Its entries need the bearing, which another order of this plan builds. Do not add the field, a stand-in for it or an entry.

## Tests
- K3, K10 and K70 to K77 of `known_worlds.md`; T84, T89 and T93 of `weapons.md`; T78, T85, T90 and T96 of `turn_and_endings.md`; T36 of `archive.md`, with `read_distance` as in "Existing tests that change" of `known_worlds.md`.
- Where one of these also speaks of `struck_worlds`, leave that part out and mark the place with a comment that begins `LATER ORDER:`. K77 searches for `.read_distance` only, and T96 of `turn_and_endings.md` changes only `read_distance` in its second game.
- The spec's list of 44 failing tests counts both records. Only those that concern `read_distance` change here.
- No check is loosened or removed.
- If the specs contradict each other in another place, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column, apart from the parts on `struck_worlds`.
- The Stage 5 replay test passes with its fixture unchanged.
- Both printed blocks of the balance check are in the report and are the same as on the commit the order started from (5 and 79 wins of 200).
- The report names four small temporary changes that each make a test fail, and which test: a spy that verifies the range; no lower limit of 1; `read_distance` not set at a return; `read_distance` not set again when a returning world is left alone. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
