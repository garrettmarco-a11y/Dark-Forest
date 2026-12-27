# Order 85: The secret police slow the decay of stability to 0 or 1 a turn

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/internal_security.md (R4, R5, R6, R9, Numbers, How to test), hub/specs/turn_and_endings.md (R4 step 11 and its table of rolls, R10), hub/specs/hunters.md (How to test), hub/specs/main_screen.md (T25)

## Goal
With the secret police established, internal stability goes on falling by 0 or 1 each turn from turn 2, by one random draw. Without them it falls by 1 to 3 as before. Nothing else in the rules changes.

Read first: `hub/decisions.md` ("The oddities, settled"), Stage 3 in `hub/roadmap.md`, and the spec parts named above. The specs are already revised. The code still skips both the decay and its draw when the secret police are active.

## Scope
Only these files:
- `scripts/sim/balance.gd`, `scripts/sim/internal_security.gd`
- files directly in `tests/` named `test_*.gd`, only where the new decay makes a change necessary, or to add the tests below

Change nothing in `scripts/ui/`, `scenes/`, `hub/`, `tests/helpers.gd` or `tests/run_tests.gd`.

**Not in this order.** The specs also describe two other rules of Stage 3 that later orders build: a decoy spent when a Hunter's time runs out, and the removal of the ending for resources below 0. Leave the code for both as it is, and leave out spec tests that need them. Until then the present tests for decoys and for six endings stay, changed only where the decay affects them.

## What to build
- **`balance.gd`:** `SECRET_POLICE_DECAY_MIN` is 0 and `SECRET_POLICE_DECAY_MAX` is 1, beside the other decay constants. No other number changes.
- **`internal_security.gd`, the stability step:** the penalty comes first, as now. Then, if the turn is `STABILITY_DECAY_FIRST_TURN` or later, stability falls by one draw, to not less than 0:
  - secret police active: `rng.randi_range(SECRET_POLICE_DECAY_MIN, SECRET_POLICE_DECAY_MAX)`
  - not active: `rng.randi_range(STABILITY_DECAY_MIN, STABILITY_DECAY_MAX)`
- It is exactly one draw either way, also at stability 0. On turn 1 there is no decay and no draw. The decay is not logged.
- The secret police still cost 150, give +20 once and log the same line. No tooltip or log line changes.

## Tests
Expected values are literals copied from the specs. Test numbers belong to the spec named.

**Tests that fail with the new rule.** In a trial of this change, 18 tests failed. Bring each into line with its spec row; do not weaken a check to make it pass:
- `test_balance.gd`: `test_no_constant_is_unchecked` (add the two constants)
- `test_hunters.gd`: `test_tracked_turn_makes_no_roll`, `test_teleport_on_an_anomalys_turn`
- `test_internal_security.gd`: `test_penalty_table`, `test_penalty_line`, `test_penalty_stops_at_the_maximum`, `test_each_scrambler_level_is_worth_ten_stability`, `test_secret_police_stop_the_decay`, `test_penalty_text_in_all_260_cases`
- `test_rules_together.gd`: `test_the_emergency_teleport_works_once`, `test_the_choice_after_a_miss_outlives_the_teleport`, `test_a_pending_choice_passes_to_a_new_hunter`, `test_a_choice_an_anomaly_and_a_new_hunter_together`, `test_a_collapse_with_an_anomaly_and_a_new_hunter`, `test_waiting_with_an_anomaly_and_a_new_hunter`
- `test_turn.gd`: `test_rolls_with_a_hunter_active`, `test_every_roll_of_a_turn`, `test_teleport_and_its_turn`

Rename a test whose name states the old rule. Correct comments that do.

**Tests that pass only by the luck of a seed.** Look through the other tests that start a turn on turn 2 or later with the secret police active and state stability, detection or `rng.state`. Where the result now depends on the decay roll, fix the roll or accept both values as the spec row does. Look at least in `test_analyzer.gd`, `test_endings_in_play.gd`, `test_full_run.gd`, `test_game.gd`, `test_play_screen.gd`, `test_reconnaissance.gd` and `test_research.gd`.

**Spec rows to cover**, by changing a present test or adding one:
- `internal_security.md`: T2, T4, T5, T9, T24, T33, T40, T42, T44, and the new T45 to T51. Use its POLICE-0 and POLICE-1 recipes.
- `hunters.md`: T7, T9, T14, T27, T31, T32, T37. Any part about a decoy that already holds under the present code may be included. T31 and T32 are about the teleport.
- `turn_and_endings.md`: T9, T12, T68, and the part of T65 with 5 turns remaining and no decoys.
- `main_screen.md`: T25, the `Loyalty` texts after the police and after the teleport.

## The balance check
The two policies and their limits do not change. The check still asserts only that every game ends and no action is refused. The printed blocks for seeds 1 to 200 must be:

| Policy | Mission Complete | Detected | Other endings | Not ended | Average turns | Lowest | Highest |
|---|---|---|---|---|---|---|---|
| fixed (unchanged) | 5 | 195 | 0 | 0 | 22.5 | 1 | 41 |
| sensible (new) | 77 | 123 | 0 | 0 | 35.6 | 1 | 79 |

Before this order the sensible row was 90 won, 110 detected, average 39.5, lowest 1, highest 98. These are the new counts that Stage 3 asks to have recorded. A different result is a fault in the change: find the cause, and do not adjust the policy.

## Done when
- With the police active, one stability step on turn 2 or later leaves `rng.state` equal to that of a second generator with the same seed after one `randi_range(0, 1)`, and lowers stability by what that call returned, to not less than 0.
- Without the police the same holds with `randi_range(1, 3)`. On turn 1 nothing is drawn and stability does not change, in either case.
- The penalty of a turn is worked out from the stability before that turn's decay.
- `balance.gd` has the two new constants, `test_balance.gd` reads them, and every other number is as before.
- Each spec row listed above has a test. The report names the test for each row, and any part left out because it needs the decoy or the endings order.
- No test or comment still says that the secret police stop the decay or its draw.
- The new decay tests fail when the condition `not state.secret_police_active` is put back. Try this once, say so in the report, and undo it.
- The printed balance blocks match the table above, and the report quotes both.
- Tests that the decay does not touch are unchanged and pass.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
