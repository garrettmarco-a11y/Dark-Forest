# Order 19: The archive and taking no action

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/archive.md (R1 to R8, R10, Edge cases, How to test)

## Goal
The rules can catalogue a signature, count the archive, and carry out taking no action, up to but not including the start of the next turn.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/archive.gd`
- `tests/test_archive.gd`

Use the merged `Balance`, `Ids`, `SignalData`, `GameState` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create other files in `scripts/sim/`, `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. The `GameState` and, where chance is used, the generator are passed in as arguments. Never seed the generator or use a global random function.
- Ids come from `Ids` and numbers from `Balance`.
- An action returns what comes next, as an id from `Ids.OUTCOMES`. It never starts the next turn itself. A refused action returns `Ids.PLAYER_ACTS`.
- For each action a separate query returns the reason it would be refused now, as a `StringName`, or `&""` if it is allowed. It logs nothing, makes no roll and changes nothing. The action uses the same query, so the two cannot disagree. Reason ids are constants in this file.
- The first check of every query is: `state.game_over` or `state.turn < 1` gives `&"GAME_OVER"`. Before the first New Game there is no run, and every action is refused.
- An anomaly is waiting for a choice exactly when `state.active_event` is not null.
- Log lines go through `state.add_log`, plain and word for word.

## What to build
`archive.gd` (`class_name Archive`):
- `is_catalogued(state, signal) -> bool`, `catalogue(state, signal)` and `catalogued_count(state) -> int`. The archive is `state.archive`, a dictionary used as a set, keyed by `SignalData.signature()`.
- `no_action_refusal(state) -> StringName`: R5. Suggested reasons after `GAME_OVER`: `NO_SIGNAL`, `CHOICE_PENDING`, `ANOMALY_WAITING`.
- `take_no_action(state, rng) -> StringName`: steps 1 to 6 of R6 in order, then returns `Ids.NEXT_TURN`. A threat whose first roll fails still reaches step 4 if it is an uncatalogued civilization. At most one threat is added.

Strikes, reconnaissance and the turn are not part of this order.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_archive.gd` covers archive.md T1, T8, T10 to T17, T20 to T22 and T28, and T9, T18 and T19 as far as they do not start the next turn: the action is accepted with resources 0 and leaves resources, detection and stability alone; the number of draws for each row of T18, by comparing `rng.state` with a second generator; and the log lines carry the turn being ended.
- A test catalogues a signature first and then takes no action on a harmless civilization, which stands for the reconnaissance case of R9, and finds that no roll is made.
- A test finds that an action refused for each reason leaves `state.snapshot()` and `rng.state` equal, and that a new `GameState` on turn 0 refuses it.
- The report names the tests left for later orders: T2 to T7, T23 to T27, and the next-turn part of T9, T18 to T22.
- No file outside the scope is changed.
