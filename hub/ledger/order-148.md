# Order 148: Revise archive.md, weapons.md and signals.md for known worlds: sparing, striking and reading a world that returns

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/archive.md, hub/specs/weapons.md, hub/specs/signals.md

## Goal
The three specs say what taking no action, a strike and the reading of a signal do when a civilization becomes a known world, and when a known world is on the scope again.

Read first: Stage 6 in `hub/roadmap.md`; "Worlds that remember" in `hub/decisions.md`; the three specs in full; `scripts/sim/archive.gd`, `strikes.gd`, `weapon_math.gd`, `signals.gd` and `signal_data.gd`.

## Scope
Only `hub/specs/archive.md`, `hub/specs/weapons.md` and `hub/specs/signals.md`. Four other orders of this plan run at the same time: one writes the new `known_worlds.md`, the others revise `turn_and_endings.md` with `hunters.md`; `main_screen.md` with `console_theme.md`; and `field_manual.md`. Do not touch those. Refer to `known_worlds.md` for the record, growth, broadcasting and returning, and do not repeat its rules.

## Settled for all five orders
- **Constants** in `scripts/sim/balance.gd`: `KNOWN_WORLD_GROWTH_CHANCE` (0.10), `KNOWN_WORLD_SHOUT_DETECTION` (1), `KNOWN_WORLD_RETURN_CHANCE` (0.20), `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` (1.25).
- **Code:** `scripts/sim/known_worlds.gd` (`KnownWorlds`) and `scripts/sim/known_world.gd` (`KnownWorld`). The list is `GameState.known_worlds`.
- **Stages** are the ids `EMERGING`, `DEVELOPING`, `ADVANCED`. They have nothing to do with the trait `TECHNOLOGICALLY_ADVANCED` or with the field `stage` of an anomaly.
- **The link:** `SignalData` gets `known_world`, an int: 0 for a new signal, a Hunter and an anomaly, otherwise the number of the record.
- **Added** at the end of the action that leaves it alone, with the number of the turn being ended: after taking no action (after the signature is added to the archive), after Wait It Out, and after an emergency collapse that misses (both before the ending check). Only if the signal is a civilization, not a Hunter, not an anomaly, and `known_world` is 0. No log line and no roll. A signal that a Hunter replaces on arrival, or that the emergency teleport leaves behind, is not added.
- **The returning signal** is a new object with the old threat level, phase, source, modulation, distance, traits and truths. It is powerful if it was powerful before or if the world is advanced. `range_error` and `confidence` are rolled anew in that order, then the estimate in step 4 of the turn.
- **A strike:** the cost of a Relativistic Strike, a Dimensional Collapse and an emergency collapse is multiplied by 1.25 if the world on the scope is developing or advanced. It multiplies the cost after the reduction and is not rounded. The Stealth Probe and the Quantum Spy keep their cost. A hit of any strike marks the world destroyed on that turn, and does everything a hit does now. A miss follows the existing rules, the rolls of Wait It Out included.
- **Taking no action on a returning world** logs `No action taken. Signal logged to archive.`, makes neither escalation roll, and moves on. It is not added twice.
- **The readout:** the seven values of the base readout in `signals.md` R12 do not change. What a returning world adds comes from `KnownWorlds.readout_values(state)`, which is empty for any other signal and otherwise holds the designation, the first turn and the stage's name. `main_screen.md` says where it is shown.

## What to revise
- **`archive.md`:** R6 with the new case and the step that adds a world, and its number of rolls; R7 with a row for a returning world (0 and 0); R8, that a Hunter is never added; R9 and R10 where needed; the text shown to the player, whose words stay. Say that a returning world's signature is always in the archive already, and why the rule must not rely on that: a catalogued threat still makes the first roll today.
- **`weapons.md`:** R4 with the multiplier and worked examples at distances 1, 50 and 100, with and without Logistics, for both strikes; that the same number is used to compare, to pay and to show; R5 and R6, where an advanced world counts as powerful by the existing rule, with 30 points less and 30 detection; R9, a hit marks the world destroyed; R11 and R12, when a civilization becomes a known world and that a listed one is not added again; the emergency collapse at the higher cost.
- **`signals.md`:** R2 with the field `known_world`; a rule for the returning signal: what is kept, what is rolled anew and in which order, and what is powerful; R11, the estimate is made as for any civilization and can be wrong again; R12, unchanged, with a reference to the extra values. Say whether the spectrum of a returning world is the same as before, by reading how `scripts/sim/analyzer.gd` makes its seed, and put it in the edge cases.
- In all three: numbers, edge cases, tests, differences and open questions wherever the change reaches. New tests get new numbers, with the way each outcome is fixed. List the existing tests that must change, with the reason, such as those that compare every field of a signal.
- An open question with its default in `weapons.md`: a civilization that survives an emergency collapse becomes a known world, although the roadmap's examples do not name that case.

If a settled point contradicts the roadmap or `hub/decisions.md`, those win: write it their way and say so in the report.

## Done when
- Each of these has a rule and a numbered test: the added world after no action, after Wait It Out and after a missed emergency collapse; none after a natural source, a Hunter or an anomaly; no escalation roll and no second record on a returning world; the cost for each stage and each of the four weapons; the effectiveness and the detection of a strike on an advanced world; the mark after a hit and none after a miss; what a returning signal keeps and what is new.
- The worked costs are right when worked out again from R4.
- The values of the base readout in `signals.md` R12 are the same as before.
- For every signal with `known_world` 0 nothing in the three specs has changed except that a spared civilization is recorded.
- The checks in the top-level README pass, with their output in the report.
- No other file is changed.
