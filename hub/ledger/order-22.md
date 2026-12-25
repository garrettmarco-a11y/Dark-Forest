# Order 22: Internal security: stability step, scramblers, police, retrieval, decoys, teleport

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/internal_security.md (R1 to R12, Edge cases, How to test)

## Goal
The rules can run the stability step of a turn and carry out the five internal security actions, the teleport up to but not including the start of the next turn.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/internal_security.gd`
- `tests/test_internal_security.gd`

Use the merged `Balance`, `Ids`, `SignalData`, `GameState` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create other files in `scripts/sim/`, `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. The `GameState` and, where chance is used, the generator are passed in as arguments. Never seed the generator or use a global random function.
- Ids come from `Ids` and numbers from `Balance`. An upgrade is bought when `[group_id, upgrade_id]` is a key of `state.bought_upgrades`: `[&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]` and `[&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]`.
- An action returns what comes next, as an id from `Ids.OUTCOMES`. It never starts the next turn itself. The first four return `Ids.PLAYER_ACTS`; an accepted teleport returns `Ids.NEXT_TURN`; a refused action returns `Ids.PLAYER_ACTS`.
- For each action a separate query returns the reason it would be refused now, as a `StringName`, or `&""` if it is allowed. It logs nothing, makes no roll and changes nothing. The action uses the same query, so the two cannot disagree. Reason ids are constants in this file.
- The first check of every query is: `state.game_over` or `state.turn < 1` gives `&"GAME_OVER"`. Before the first New Game there is no run, and every action is refused.
- Log lines go through `state.add_log`, plain and word for word. Detection rises go through `state.raise_detection`.

## What to build
`internal_security.gd` (`class_name InternalSecurity`):
- `detection_penalty(state) -> float`: R5, worked out in the order the spec gives.
- `penalty_text(penalty) -> String`: the whole-number function given in R5. Do not use `"%.1f"`.
- `stability_step(state, rng)`: R4. The penalty with its line, then the decay of R6.
- A refusal query and an action for each of: upgrading scramblers (R8), establishing the secret police (R9), deploying a retrieval team (R10), building a decoy (R11) and the emergency teleport (R12), with the order of checks and the lines in the spec. The two teleport refusals that share a line have different reasons.
- The teleport does steps 1 to 5 of R12. It sets `hunter_active` false, `hunter_signal` null and `hunter_turns_remaining` 0. It leaves the signal on the scope, a waiting anomaly and a pending failed-strike choice alone, since the next turn deals with the first two and nothing cancels the third (R13).

The labels of R14 belong to the interface. The rest of the turn is not part of this order.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_internal_security.gd` covers internal_security.md T2 to T23, T26, T31, T32, T43 and T44. T44 checks all 260 entries of `PENALTY_TENTHS` as given in the spec.
- **The emergency teleport works once:** T25 is covered with the teleport resolved without the next turn. The first use is accepted; the second is refused with its line, with and without an active Hunter, and nothing else changes.
- T27 is covered as far as the action itself: resources 0, stability 0, `NEXT_TURN`. T30 is covered with the signal, the pending choice and each anomaly set directly on the state.
- A test finds that a refusal for each reason leaves `state.snapshot()` unchanged except for the one log line the spec allows, that `rng.state` is unchanged, and that a new `GameState` on turn 0 refuses all five actions.
- The report names the tests left for the turn order: T1, T24, T28, T29, T33 to T37, T40 to T42, and the next-turn parts of T25 and T27.
- No file outside the scope is changed.
