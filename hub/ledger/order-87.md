# Order 87: A decoy saves the player when a Hunter's time runs out, and a strike on a Hunter spends none

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/hunters.md (R2, R5, R7, R8, R9, Numbers, edge cases, How to test), hub/specs/turn_and_endings.md (R4 steps 3 and 8, T62 to T65, T67), hub/specs/main_screen.md (edge case 26, T59 to T61 and the notes on their state and seeds)

## Goal
When a Hunter's countdown runs out and the player has a decoy, one decoy is spent, the Hunter is gone and the game goes on. With no decoy the game ends as Detected, as now. A strike that hits a Hunter destroys it whether or not there are decoys, and spends none.

Read first: `hub/decisions.md` ("The oddities, settled"), Stage 3 in `hub/roadmap.md`, and the spec parts named above. The specs are already revised. The code still spends a decoy on a hit and ignores decoys when time runs out.

## Scope
Only these files:
- `scripts/sim/balance.gd`, `scripts/sim/hunters.gd`, `scripts/sim/strikes.gd`, `scripts/sim/turn.gd`
- files directly in `tests/` named `test_*.gd`, only where the new rule makes a change necessary, or to add the tests below

Change nothing in `scripts/ui/`, `scenes/`, `hub/`, `tests/helpers.gd` or `tests/run_tests.gd`. The screen needs no special code.

**Not in this order:** the removal of the ending for resources below 0. A later order builds it. Leave its code, constant and tests as they are, and leave out `turn_and_endings.md` T66 and `main_screen.md` T32.

## What to build
- **`balance.gd`:** `HUNTER_DECOYS_PER_HIT` is replaced by `HUNTER_DECOYS_PER_ARRIVAL`, value 1. No other number changes.
- **A hit on a Hunter (`strikes.gd`):** always the destroyed case. It logs `HUNTER DESTROYED! You are safe... for now.`, and the Hunter is gone. This also holds for a Dimensional Collapse and an emergency collapse. Cost, detection rise, salvage (none) and threats are as now without a decoy.
- **The choice of the signal (step 3 of the turn):** an active Hunter's countdown falls by 1. If it is then 0 or less and the player has a decoy, before anything is drawn:
  1. decoys fall by `HUNTER_DECOYS_PER_ARRIVAL`;
  2. `hunter_active` is false, `hunter_signal` is null, `hunter_turns_remaining` is 0;
  3. the log gets `A decoy was destroyed, saving you from the Hunter's attack!`, on the new turn's number;
  4. the step goes on as with no Hunter active: the anomaly roll, then an anomaly or an ordinary signal.
- Spending the decoy makes no draw and does not change detection. The later steps run as usual, the arrival roll included, so a new Hunter can come on the same turn.
- With no decoy, step 8 is unchanged: the failure line, detection 100, then Detected.
- The rule for a decoy belongs in `hunters.gd`. `turn.gd` only keeps the order.

## Tests
Expected values are literals copied from the specs. Test numbers belong to the spec named.

**Tests that fail with the new rule.** In a trial of this change these 12 failed and the other 722 passed. Bring each into line with its spec row; do not weaken a check to make it pass:
- `test_balance.gd`: `test_every_number_has_the_value_in_the_specs`, `test_no_constant_is_unchecked`
- `test_game.gd`: `test_outcome_and_turn_of_every_action` (the row "strike hits a decoy")
- `test_hunters.gd`: `test_decoys_do_not_delay_the_end`
- `test_rules_together.gd`: `test_a_decoy_absorbs_a_hunter_that_then_stays`, `test_the_last_turn_against_a_hunter`, `test_texts_are_plain`
- `test_strikes.gd`: `test_a_decoy_absorbs_a_hunter`, `test_two_decoys_waste_two_hits`, `test_a_decoy_built_while_the_hunter_is_here_counts`, `test_an_emergency_collapse_on_a_hunter`, `test_every_message_is_plain_and_word_for_word`

The two tests of plain texts look for the decoy's line. It must still be seen and checked somewhere, now from a turn and not from a strike. Rename each test whose name states the old rule, and correct comments that do.

**Spec rows to cover**, by changing a present test or adding one:
- `hunters.md`: T23, T25 to T29, T39, and T43 to T51. T43 replaces T19 and T46 replaces T24.
- `turn_and_endings.md`: T62, T63, T64, T65 (both parts) and T67.
- `main_screen.md`: T59, T60 and T61, on the real screen, with the state and the seeds by result described below its table.

Where two specs ask for the same thing, one test may cover both rows if it checks everything in each.

## The balance check
Neither policy builds a decoy, so both printed blocks stay as they are:

| Policy | Mission Complete | Detected | Other endings | Not ended | Average turns | Lowest | Highest |
|---|---|---|---|---|---|---|---|
| fixed | 5 | 195 | 0 | 0 | 22.5 | 1 | 41 |
| sensible | 77 | 123 | 0 | 0 | 35.6 | 1 | 79 |

A different result is a fault in the change.

## Done when
- A Hunter with 1 turn remaining and 1 decoy: after the next turn starts, decoys are 0, that Hunter is gone, the decoy's line is the first of the turn, there is no `FAILURE!` line, detection is unchanged by it and the game is not over. With 3 decoys, 2 are left.
- The same with no decoy ends as Detected with detection 100.
- For seeds 1 to 200, the turn on which a decoy is spent leaves `rng.state` equal to that of a game with the same seed and no Hunter (`hunters.md` T47).
- A hit by each of the two strikes and by an emergency collapse destroys the Hunter with 0 and with 2 decoys, and leaves the decoys as they were.
- A countdown that has not run out spends no decoy, and neither does a miss, the teleport or reconnaissance.
- `DECOY_COST` is still 100 and a decoy still needs Advanced Decoys, with the present tests for both.
- `git grep -n HUNTER_DECOYS_PER_HIT -- scripts tests` finds nothing, and `test_balance.gd` reads the new constant.
- No test name or comment still says that a strike spends a decoy or that a decoy keeps a Hunter on the scope, except where it describes the prototype.
- Each spec row listed above has a test, and the report names the test for each row.
- The new tests for running out of time fail when the decoy branch is taken out of the turn, and the new strike tests fail when the old branch is put back into the hit on a Hunter. Try each once, say so in the report, and undo it.
- The printed balance blocks match the table above, and the report quotes both.
- Tests that the decoy does not touch are unchanged and pass, those for the ending for resources below 0 included.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
