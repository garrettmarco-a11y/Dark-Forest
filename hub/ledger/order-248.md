# Order 248: Build the Stage 8b rule: a strike on a harmless civilization may be seen and costs no stability, and add the careful policy

- Type: code
- Maker: builder-1

# Order: Build the Stage 8b rule: a strike on a harmless civilization may be seen and costs no stability, and add the careful policy

- Type: code
- Spec: hub/specs/weapons.md (R6, R8, R9, R13, "Numbers"), hub/specs/turn_and_endings.md (R4, R9 "The order of building" step 1, R10), hub/specs/turn_report.md (R2, R4), hub/specs/known_worlds.md (K34), hub/specs/archive.md (T27)

## Goal
A strike that destroys a harmless civilization may be seen and then adds a latent threat. It no longer costs internal stability. The balance check has a third player, the careful policy.

## What to build
- `scripts/sim/balance.gd`: add `STRIKE_HARMLESS_THREAT_CHANCE` with 0.5 and remove `STRIKE_HARMLESS_STABILITY_LOSS`. No other value changes.
- `scripts/sim/strikes.gd`, a hit on a civilization that is neither a threat nor a Hunter, by a Relativistic Strike, a Dimensional Collapse or an emergency collapse:
  - The line on limited strategic value stays. The stability loss and its log line go.
  - Then, only if the target is not suppressed, make one roll, `rng.randf() < STRIKE_HARMLESS_THREAT_CHANCE`. If it succeeds, threats remaining rise by 1 and the seen line is logged, word for word as in `weapons.md` R9.
  - It is the last roll of the strike: after the salvage roll and its payment, before any roll of the next turn. The line about a warm sector still comes after it (`weapons.md`, edge case 36).
  - Where no roll is due (a threat, a Hunter, a natural source, a suppressed target, any miss), nothing is drawn in its place.
- Wait It Out keeps its rolls and its messages, also for a harmless civilization.
- Bring comments in `scripts/sim/` into line where they became untrue.

## The careful policy
In `tests/test_full_run.gd`, as the third entry of `POLICIES`, with `CAREFUL_TURN_LIMIT` 300 and the heading `balance, careful policy`. Follow the pseudocode and the notes of `turn_and_endings.md` R10 line for line. It takes the numbers of the score and the limit from the game and does not copy them. It never reads `is_threat`, `traits`, `is_powerful` or `threat_level` of the signal on the scope. The fixed and the sensible policy, their constants, seeds and limits stay as they are.

## The replay goes for now
`turn_and_endings.md` R9, "The order of building", step 1: delete `tests/fixtures/play_replay.jsonl`, `tests/test_play_replay.gd` and `tests/test_play_replay.gd.uid`. Leave `tests/play_replay.gd` and `tests/record_play_replay.gd` and their `.uid` files exactly as they are. Make no recording and add no file in place of the test. A later tool order brings it back.

## Tests
New, or changed to what the specs now say:
- `weapons.md`: T26, T53, T55, T101, T118 to T129.
- `turn_and_endings.md`: T33, T35, T36, T37, T60, T106, T108 to T114. T108 and T109 go in `test_turn.gd`, T110 to T114 in `test_full_run.gd`.
- `turn_report.md`: T2, T22, T28.
- `known_worlds.md`: K34.
- `archive.md`: T27.

The existing tests that change are in the tables "Existing tests that change for Stage 8b" of `weapons.md`, `turn_and_endings.md`, `turn_report.md`, `known_worlds.md` and `archive.md`. Follow all of them, including the two turn report tests that pass only by the luck of their seed (`test_turn_report.gd` T2 and `test_turn_report_traces.gd` T22). The table in `field_manual.md` is not part of this order.

No other test is weakened or removed. If another test fails because of the rule, change it only as far as the rule asks and name it in the report.

**K34:** measure the same six games (fixed seeds 1, 11 and 27, sensible seeds 1, 5 and 27) on this build, and put the values into `GAMES_THAT_SPARE_NOTHING` in `tests/test_known_worlds_runs.gd`. Each must end with an empty list of known worlds. If one does not, replace its seed as `known_worlds.md` says under "The seeds stay", and say so in the report.

## Scope
- `scripts/sim/`
- `tests/`, except `tests/test_field_manual*.gd`, `tests/test_console_title_and_manual.gd`, `tests/play_replay.gd` and `tests/record_play_replay.gd`

Nothing under `scripts/ui/`, `scenes/`, `hub/`, `factory/` or `reference/`, and not `project.godot`. The field manual's text, the new recording and the `PENDING` figures of the specs are later orders.

## Done when
- Every numbered test above exists and passes, and the checks in the top-level README pass. Their output is in the report.
- In `balance.gd` one constant is added and one is gone, as above, and no other value differs. Neither the removed constant nor its log line is left anywhere in `scripts/`.
- Tests show: a threat added when the roll succeeds, none when it fails, no roll for a threat, a Hunter, a natural source, a suppressed target or a miss, and internal stability unchanged each time.
- The three replay files are gone, the two that stay and their `.uid` files are unchanged, and no test fails for want of the recording.
- The balance check prints three blocks: fixed, sensible, careful. Two runs print the same. In each block the five endings and "not ended" add up to 200, "not ended" is 0, and First Contact and A New Path are 0. No number is tuned to the counts.
- In a temporary copy of this build with the new roll and its threat taken out, and 5 internal stability taken again for such a hit (held at 0 at least), the fixed and the sensible block equal the Stage 8 rows of `turn_and_endings.md` R10, digit for digit. The report says so. The copy is not committed.
- The report gives all three printed blocks in full, and for each of the six K34 games every column of the table in `known_worlds.md`. A later spec order copies them from there.
- Only files in scope are changed.
