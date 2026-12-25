# Order 26: Strikes and the failed-strike choice

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/weapons.md (R1, R7 to R13, Worked runs, Edge cases, How to test), hub/specs/hunters.md (R8, R9)

## Goal
The rules can carry out a Relativistic Strike and a Dimensional Collapse, against ordinary signals and Hunters, and both failed-strike choices, up to but not including the start of the next turn.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/strikes.gd`
- `tests/test_strikes.gd`

Use the merged `Balance`, `Ids`, `SignalData`, `GameState`, `WeaponMath`, `Archive`, `Endings` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create `scripts/sim/reconnaissance.gd`, `scripts/sim/turn.gd`, `scripts/sim/hunters.gd` and files in `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. The `GameState` and the generator are passed in as arguments. Never seed the generator or use a global random function.
- Ids come from `Ids` and numbers from `Balance`. Costs, effectiveness, detection increases and stability damage come from `WeaponMath`; do not work them out again.
- An action returns what comes next, as an id from `Ids.OUTCOMES`. It never starts the next turn itself. A refused action returns `Ids.PLAYER_ACTS`, except that a refused emergency collapse which leaves the choice pending returns `Ids.CHOICE_PENDING`.
- For each action a separate query returns the reason it would be refused now, as a `StringName`, or `&""` if it is allowed. It logs nothing, makes no roll and changes nothing. The action uses the same query, so the two cannot disagree. Reason ids are constants in this file.
- The first check of every query is: `state.game_over` or `state.turn < 1` gives `&"GAME_OVER"`.
- Log lines go through `state.add_log`, plain and word for word, with weapon names from `Ids.WEAPON_MESSAGE_NAMES`. Detection rises go through `state.raise_detection`.

## What to build
`strikes.gd` (`class_name Strikes`):
- `strike_refusal(state, weapon) -> StringName`, checked in this order:
  1. `GAME_OVER`
  2. `NO_SIGNAL`
  3. `CHOICE_PENDING`
  4. `ANOMALY_WAITING`: `state.active_event` is not null and the signal on the scope is a Hunter (hunters.md R4). No log line.
  5. `NOT_ENOUGH_RESOURCES`: resources below the cost, or the signal is an anomaly, whatever the resources (weapons.md R7, T17). Logs its line.
  6. `INEFFECTIVE`: effectiveness 0. Logs its line.

  A weapon id that is not one of the two strikes is refused with a reason of its own, no line and no change. Reconnaissance is another order.
- `strike(state, weapon, rng) -> StringName`: R8 in its order, then R9 or R10. A hit returns `NEXT_TURN`, a miss `CHOICE_PENDING`. Make exactly the rolls of the R8 table, in its order.
- The Hunter case of a hit is hunters.md R8: with a decoy, one decoy is used and the Hunter stays; without, `hunter_active` becomes false, `hunter_signal` null and `hunter_turns_remaining` 0. No salvage roll, no confirmed strike, no change in threats.
- `failure_choice_refusal(state, choice) -> StringName`: `GAME_OVER`; no choice pending; an unknown choice; and for the emergency collapse `NOT_ENOUGH_RESOURCES`, which also applies whatever the resources when the signal is an anomaly. A waiting anomaly does not by itself refuse either choice (weapons.md edge case 16, internal_security.md R13).
- `choose_after_failure(state, choice, rng) -> StringName`: R11 and R12. Making a choice clears `failure_choice_pending` and `failed_weapon`. Wait It Out and a missed emergency collapse call `Endings.check` as in R13 and return `GAME_OVER` or `NEXT_TURN`. A hit makes no ending check.

The texts and tooltips of R14 and the colours of R15 are not part of this order. Neither is the turn.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_strikes.gd` covers weapons.md T14 and T33 for the two strikes, T16, T17, T18 (the messages and the state), T20 to T32, T34, T35, T37 to T45, T48, T49, T53 and T54. T46 and T47 are covered with `Endings.check` called directly in place of starting the next turn, and the test says so.
- It covers hunters.md T21 to T29 and T37 as far as they need no turn, with `Endings.check` in place of the turn where an ending is expected. **A decoy absorbs a Hunter** (T23) has its own test, for both strikes and for the emergency collapse.
- It covers archive.md T3, and T26 and T27 for strikes and the emergency collapse.
- All three worked runs of weapons.md are tests, every value checked.
- Tests compare `rng.state` with a second generator that makes the same calls by hand, for a hit and a miss of each strike, a hit on a Hunter, and each row of the Wait It Out table in R11.
- A test finds that a refusal for each reason leaves `state.snapshot()` and `rng.state` unchanged except for the one log line the spec allows, that the queries change nothing at all, and that a new `GameState` on turn 0 refuses every action.
- The report names the tests left for later orders.
- No file outside the scope is changed.
