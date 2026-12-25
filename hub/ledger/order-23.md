# Order 23: The ending check and the three anomalies

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/anomalies.md (R1, R3 to R10, Edge cases, How to test), hub/specs/turn_and_endings.md (R6, and R7 for choices), hub/decisions.md ("Corrections to the prototype")

## Goal
The rules can end a run in any of the six ways, make the ending check, create each anomaly, and carry out all eight anomaly choices, up to but not including the start of the next turn. The two are one order because three anomaly choices can end the game.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/endings.gd`
- `scripts/sim/anomalies.gd`
- `tests/test_endings.gd`
- `tests/test_anomalies.gd`

Use the merged `Balance`, `Ids`, `SignalData`, `GameState` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create other files in `scripts/sim/`, `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. The `GameState` and, where chance is used, the generator are passed in as arguments. Never seed the generator or use a global random function.
- Ids, ending words, choices and readout texts come from `Ids`, and numbers from `Balance`. None is written again in the rules.
- An action returns what comes next, as an id from `Ids.OUTCOMES`. It never starts the next turn itself. A refused action returns `Ids.PLAYER_ACTS`.
- For the choices a separate query returns the reason one would be refused now, as a `StringName`, or `&""` if it is allowed. It logs nothing, makes no roll and changes nothing. The action uses the same query, so the two cannot disagree. Reason ids are constants in this file.
- The first check of the query is: `state.game_over` or `state.turn < 1` gives `&"GAME_OVER"`. Before the first New Game there is no run, and every action is refused.
- An anomaly is a `SignalData` with `is_event` true. It is waiting for a choice exactly when `state.active_event` is not null. The anomaly is normally also `state.current_signal`, but a Hunter that arrived on the same turn may be there instead.
- Log lines go through `state.add_log`, plain and word for word.

## What to build
`endings.gd` (`class_name Endings`):
- `finish(state, ending_id)`: "Ending the game" in turn_and_endings.md R6. Sets `game_over`, `ending`, `ending_title`, `ending_body` and `ending_victory`; clears `failure_choice_pending` and `failed_weapon`; adds the ending's log line last. It does nothing if the game is already over.
- `check(state) -> bool`: the ending check of R6, four conditions in order, the first that holds wins. Returns whether the game is over.

`anomalies.gd` (`class_name Anomalies`):
- `roll_type(rng) -> StringName`: R3, one `rand_weighted` call.
- `create(type, rng) -> SignalData`: R4. The tomb world makes no roll.
- `arrive(state, anomaly)`: puts it on the scope, waiting, and logs the arrival message of R5. The 0.12 chance itself belongs to the turn order.
- `readout(anomaly) -> Dictionary`: the three parts for its type and stage, with the keys `source`, `type` and `paragraph`, as a copy.
- `offered_choices(state) -> Array`: the choice ids in order; empty when the game is over, no anomaly is waiting, or a failed-strike choice is pending.
- `choice_refusal(state, choice)` and `choose(state, choice, rng)`: R7 to R10. An accepted choice sets `state.active_event` to null first. The ghost's Investigate sets the anomaly's `stage` to 1 and reveals the project by adding `[&"UNIQUE_SIGNALS", &"DECODE_GHOST_SIGNAL"]` to `state.revealed_upgrades`.
- Destroying a tomb world returns `NEXT_TURN` with or without the disaster. Contact always makes its roll. Attack returns `NEXT_TURN` even at 100 detection.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_endings.gd` covers turn_and_endings.md T24 and T25, and for each of the six endings checks title, body, victory and log line against literals written in the test, that a pending failed-strike choice is cleared, and that a second `finish` or `check` changes nothing.
- `tests/test_anomalies.gd` covers anomalies.md T5, T7 to T10, T14, T17 to T19, T21, T23 to T29, T32, T34 to T38, T40 and T43, and T11 without the descriptions, all with choices resolved without the next turn; and T16, T22 and T31 as far as "alone". T33 is covered without starting a turn, for all three endings.
- **Corrections:** tests show that destroying a tomb world without a disaster returns `NEXT_TURN` (T28, alone); that after First Contact, A New Path and the spy probe crisis every choice is refused and nothing changes (T33); and that revealing the project in one `GameState` leaves another hidden (T38).
- T41 is covered with the Hunter set directly: the choices have the same effects, and the Hunter fields are unchanged.
- A test finds that a refusal for each reason leaves `state.snapshot()` and `rng.state` equal, and that a new `GameState` on turn 0 refuses every choice.
- The report names the tests left for later orders.
- No file outside the scope is changed.
