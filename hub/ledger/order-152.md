# Order 152: Build the rules of known worlds: the record, growth, broadcasting, returning, and what a return changes

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/known_worlds.md (all of it), with hub/specs/turn_and_endings.md (R2 to R6, R10, "Existing tests that must change"), hub/specs/archive.md (R6 to R8), hub/specs/weapons.md (R4, R9, R11, R12) and hub/specs/signals.md (R2, R13)

## Goal
A civilization the player leaves alone goes on a list in the game's state. The threats among them develop, broadcast and come back to the scope, and a strike or no action on a returning world follows the new rules. All of it works and is tested without a screen. A game in which nothing is spared plays exactly as before.

Read first: `hub/specs/known_worlds.md` in full; "Worlds that remember" in `hub/decisions.md`; the parts of the other specs named above; the files of `scripts/sim/` in the scope; `tests/helpers.gd`.

## Scope
- New: `scripts/sim/known_world.gd`, `scripts/sim/known_worlds.gd`, and test files whose names begin with `tests/test_known_worlds`, each with its `.uid`
- `scripts/sim/balance.gd` (the four constants only), `ids.gd`, `signal_data.gd`, `signals.gd`, `game_state.gd`, `turn.gd`, `archive.gd`, `strikes.gd`, `weapon_math.gd`
- The existing tests that the specs list as having to change, in `tests/test_turn.gd`, `test_game_state.gd`, `test_balance.gd`, `test_signal_data.gd`, `test_scope_trace.gd`, `test_archive.gd`, `test_rules_together.gd` and `test_strikes.gd`. Another existing test only if the new rule makes it wrong, with the reason in the report. `tests/test_ids.gd` if new ids need it.
- `hub/specs/turn_and_endings.md`: only the two Stage 6 rows of the table of results in R10

Another order of this plan makes the Stage 5 replay. Do not create or change `tests/stage_5_replay.gd`, `tests/record_stage_5_replay.gd`, `tests/test_stage_5_replay.gd` or `tests/fixtures/`. `turn_and_endings.md` R9 gives those files to the first order that changes the rules; in this plan they are the other order's. Change nothing in `scripts/ui/`, `scenes/`, `scripts/audio/`, `tests/test_full_run.gd` or `project.godot`. The panel, the readout line and the field manual come in a later plan.

## What to build
- **The record and the list** (R2 to R4): `KnownWorld` with `to_dict()`, `GameState.known_worlds`, `SignalData.known_world`, the stage ids and their names, and the designation. New Game empties the list, and `snapshot()` holds the records by value.
- **Adding** (R3) in exactly three places: taking no action, Wait It Out, and an emergency collapse that misses. The last two add before their ending check. No roll and no log line.
- **Step 2a of the turn** (R5, R6): all growth rolls in list order, then broadcasting with its one line. It runs on every turn, also with a Hunter active.
- **Returning** (R7, R8) in step 3, between the anomaly and the ordinary signal. The range error and the confidence are rolled by the same code as for a new signal.
- **Acting on a returning world** (R9 to R11): the cost of the three strikes x 1.25 from developing on, in the one cost function that is used to compare, to pay and to show. Reconnaissance keeps its cost. A hit sets `destroyed_turn`. Taking no action makes neither escalation roll.
- **The two functions for the interface** (R13): `KnownWorlds.readout_values(state)` and `KnownWorlds.panel_entries(state)`, with exactly the keys of the spec. Nothing on the list "must never reach the interface" may be in what they return.
- **The order of draws** is R14. With no living threat no new draw is made.
- The four constants are in `balance.gd` with the values of the spec, and no rule types one of these numbers again.

Tell a returning world by its `known_world` only, never by its signature or by comparing fields.

## Tests
- K1 to K57 of `known_worlds.md`, each found by its number. Several may share a test function if the comment names them all.
- K34 compares six whole games with the table in the spec, which was measured on the Stage 5 build. If it fails, the rules are wrong. Do not change the table.
- Change the existing tests that the specs list, as they describe: `turn_and_endings.md` "Existing tests that must change", and the similar tables in `archive.md`, `weapons.md` and `signals.md`. Do not delete or loosen any other check.
- The known-worlds tests of the other specs (`turn_and_endings.md` T73 to T88, `archive.md` T30 to T37, `weapons.md` T79 to T93, `signals.md` T30 to T37) are not part of this order. T73 and T74 are the other order's, and the rest come in a later plan. The rules they describe must hold all the same.
- If two specs contradict each other, `known_worlds.md` wins for what a known world is and does, and `turn_and_endings.md` for the order of a turn. Put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## The balance check
`tests/test_full_run.gd` stays as it is. Once all rules are in, copy the counts of both printed blocks into the two Stage 6 rows of `turn_and_endings.md` R10, in place of `TO BE FILLED IN`. The counts may differ from Stage 5. Do not tune any number to restore the old ones. Give both blocks in the report beside the Stage 5 rows, for the owner.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- K1 to K57 are in the test files under their numbers and pass.
- The six games of K34 equal the table of the spec, `rng.state` included.
- The two Stage 6 rows of R10 equal the two printed blocks digit for digit. In each row the endings and "not ended" add up to 200, and "not ended" is 0. Nothing else in `hub/specs/` is changed.
- In `balance.gd` nothing is changed but the four constants added.
- A quiet threat and a quiet harmless world that differ in nothing else give equal panel entries at every stage (K50).
- The report lists every existing test that was changed, with the reason.
- The report names four small temporary changes that each make a test fail, and which test: the growth and return chances swapped; a harmless world that can return; a hit that does not mark the world destroyed; and an escalation roll made on a returning world. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
