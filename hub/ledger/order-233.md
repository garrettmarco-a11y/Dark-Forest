# Order 233: Build the Stage 8 rule: threat limit 85, 8 starting threats, and no roll for a harmless civilization left alone

- Type: code
- Maker: builder-1

# Order: Build the Stage 8 rule: threat limit 85, 8 starting threats, and no roll for a harmless civilization left alone

- Type: code
- Spec: hub/specs/signals.md (R7), hub/specs/archive.md (R6, R7, R9), hub/specs/turn_and_endings.md (R2 to R4, R9 "The order of building" step 1, R10), hub/specs/known_worlds.md (K34, K78)

## Goal
The three changes of Stage 8 are in the simulation, with their tests. About half of all civilizations are threats, a game starts with 8 latent threats, and taking no action on a harmless civilization makes no random draw and adds no threat.

## What to build
- `scripts/sim/balance.gd`: `THREAT_SCORE_LIMIT` 85 (was 60) and `INITIAL_THREATS` 8 (was 10). No other value changes, and no constant is added or removed. `STRIKE_HARMLESS_STABILITY_LOSS` stays 5.
- `scripts/sim/archive.gd`: the second roll of taking no action (`SPARE_CIV_THREAT_CHANCE`) is made only for a signal that is a threat, is a civilization, was uncatalogued, is not a returning world, and whose first roll failed. For a signal that is not a threat no roll is made at all. The log line of the roll is unchanged.
- Wait It Out after a missed strike keeps its rolls, also for a harmless civilization.
- Bring comments in `scripts/sim/` into line where they became untrue.

## The replay goes for now
`turn_and_endings.md` R9, "The order of building", step 1: delete `tests/fixtures/play_replay.jsonl`, `tests/test_play_replay.gd` and `tests/test_play_replay.gd.uid`. Leave `tests/play_replay.gd` and `tests/record_play_replay.gd` and their `.uid` files exactly as they are. Make no recording and add no file in place of the test. A later tool order brings it back.

## Tests
New, or changed to what the specs now say:
- `signals.md`: T10 to T13, T26, T49.
- `archive.md`: T11, T12, T17, T18, T23, T25, T32, T36, T38.
- `turn_and_endings.md`: T1, T2, T37, T104 to T107.
- `known_worlds.md`: K5, K34, K78.
- `turn_report.md`: T6, T9, T12, T19, and the draws that table says are left out.
- `weapons.md`: T55 (the value 5; the test is already there).

The existing tests that change are listed under "Existing tests that change for Stage 8" in `signals.md`, `archive.md`, `known_worlds.md`, `main_screen.md`, `turn_report.md`, `weapons.md`, `reconnaissance.md`, `hunters.md`, `research_and_upgrades.md`, `internal_security.md`, `anomalies.md` and `turn_and_endings.md`. Follow all of these tables, those rows included that change a helper although its tests pass. The table in `field_manual.md` is not part of this order.

**Where these tables disagree, this holds** (a spec order corrects the texts at the same time):
- `test_analyzer_on_screen.gd`, `test_t61_a_strike_spends_no_decoy`: the helper `_put_hunted_run` sets `threats_remaining` to 10, and the test still expects `Latent threats: 10` (`main_screen.md`).
- `test_research.gd`, `test_a_right_answer_without_a_project_is_not_kept` and `test_a_right_answer_moves_the_ghost_project` (T45, T46): the helper `_analyzer_game` sets 10, and they still expect 10, and 11 after the ghost project (`research_and_upgrades.md`).
- `test_research.gd`, `test_the_ghost_project_adds_its_threat_on_finishing` (T31): it starts from New Game, so it expects 8 when queued, 8 on turn 3 and 9 on turn 4 (`research_and_upgrades.md`).
- `test_play_replay.gd`: it is deleted as above, although `signals.md` says that it stays.
- `test_app.gd`, `test_t19_main_menu_and_another_run` and `test_t24_without_a_track_list`: the log of the second run is expected exactly, as `turn_and_endings.md` says: `Turn 1`, `Anomalous signal detected: Spy Probe`, `Income: +7 res.`. If this build opens the second run differently, expect exactly what it opens with, and say so in the report. Do not loosen the comparison.

No other test is weakened or removed. If another test fails because of the rule, change it only as far as the rule asks and name it in the report.

**K34:** measure the same six games (fixed seeds 1, 11 and 27, sensible seeds 1, 5 and 27) on this build, and put the values into `GAMES_THAT_SPARE_NOTHING` in `tests/test_known_worlds_runs.gd`. Each must end with an empty list of known worlds. If one does not, replace its seed as `known_worlds.md` says under "The seeds stay", and say so in the report.

## Scope
- `scripts/sim/`
- `tests/`, except `tests/test_field_manual*.gd`, `tests/play_replay.gd` and `tests/record_play_replay.gd`

Nothing under `scripts/ui/`, `scenes/`, `hub/`, `factory/` or `reference/`. The field manual's section, the new recording and the `PENDING` rows of the specs are later orders.

## Done when
- Every numbered test above exists and passes, and the checks in the top-level README pass. Their output is in the report.
- Over 100,000 seeded signals the share of civilizations that are threats lies between 43% and 53% (`signals.md` T49).
- A test shows that `rng.state` is unchanged by taking no action on a harmless civilization, catalogued or not, and that no threat is added (`archive.md` T38).
- A test spares a harmless civilization and plays 50 turns on: it is recorded and never develops (`known_worlds.md` K78).
- In `balance.gd` only the two values named above differ from before.
- The three replay files are gone, the two that stay and their `.uid` files are unchanged, and no test fails for want of the recording.
- The policies, their constants, the seeds and the limits in `tests/test_full_run.gd` are unchanged. Both blocks of the balance check are printed, and two runs print the same. In each block the five endings and "not ended" add up to 200, and "not ended" is 0. No number is tuned to restore old counts.
- In a temporary copy of this build with `THREAT_SCORE_LIMIT` 60, `INITIAL_THREATS` 10 and the second roll made again for every uncatalogued civilization that is not a returning world, the two blocks equal the Stage 7b rows of `turn_and_endings.md` R10, digit for digit. The report says so. The copy is not committed.
- The report gives both printed blocks in full, and for each of the six K34 games every column of the table in `known_worlds.md`.
- Only files in scope are changed.
