# Order 20: Research and buying upgrades

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/research_and_upgrades.md (R1, R5 to R9, R11, R13, Edge cases, How to test)

## Goal
The rules can queue research, move it on by one turn, buy an upgrade, reveal the hidden project, and tell the interface the state of every upgrade.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/research.gd`
- `tests/test_research.gd`

Use the merged `Balance`, `Ids`, `GameState` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create other files in `scripts/sim/`, `scripts/ui/` and `tests/`. One of them, `scripts/sim/weapon_math.gd`, owns how bought upgrades combine (R10). Do not create, change or refer to those files; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. The `GameState` is passed in as an argument. Nothing here uses chance.
- An upgrade is named by the array `[group_id, upgrade_id]`; none is `[]`. The tree is `Balance.UPGRADE_TREE` and is never changed.
- An action returns what comes next, as an id from `Ids.OUTCOMES`. Both actions here return `Ids.PLAYER_ACTS`, accepted or refused, as neither ends the turn.
- For each action a separate query returns the reason it would be refused now, as a `StringName`, or `&""` if it is allowed. It logs nothing and changes nothing. The action uses the same query, so the two cannot disagree. Reason and state ids are constants in this file.
- The first check of every query is: `state.game_over` or `state.turn < 1` gives `&"GAME_OVER"`. Before the first New Game there is no run, and every action is refused.
- Log lines go through `state.add_log`, plain and word for word.

## What to build
`research.gd` (`class_name Research`):
- `upgrade_data(upgrade) -> Dictionary`: the tree's entry, or an empty dictionary if there is none (`BASIC` included).
- `is_bought(state, upgrade) -> bool` and `is_hidden(state, upgrade) -> bool`. `BASIC` counts as bought in every group.
- `queue_refusal(state, upgrade)` and `queue_research(state, upgrade)`: R6, with its reason ids and order of checks.
- `buy_refusal(state, upgrade)` and `buy_upgrade(state, upgrade)`: R9, with its reason ids and order of checks. Buying Decode Ghost Signal logs the Nemesis line and adds `Balance.GHOST_PROJECT_THREATS_ADDED` (R13).
- `advance(state)`: the research step of one turn, R7. It adds no income; the turn order does that.
- `reveal_ghost_project(state)`: R13. It logs nothing, and does nothing if the project is already revealed.
- `upgrade_state(state, upgrade) -> StringName`: the eight states of R11, tested in its order.
- Values for the status line of R11: the item in progress, its progress, the number of turns it takes, and the queue, returned as copies. Labels such as `Queue: ...` belong to the interface.

The effects on weapons (R10, R12), income (R4), and building a decoy or teleporting are not part of this order.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_research.gd` covers research_and_upgrades.md T3, T7 to T10, T12, T13, T17, T18, T20, T26, T27, T31, T33 to T35, and T2, T11, T32 and T36 as far as they need no turn, weapon value or generator. "Start a turn" is played by the test: raise `state.turn`, add the income of R4, call `advance`.
- T11 checks every row of the example table in R7, and that the completion lines carry turns 11 and 14.
- T32 uses `state.reset()` in place of New Game, and also checks that `Balance.UPGRADE_TREE` still says `hidden: true`.
- A test finds that a refusal for each reason leaves `state.snapshot()` unchanged except for the one log line the spec allows, that asking changes nothing at all, and that a new `GameState` on turn 0 refuses both actions.
- The report names the tests left for later orders.
- No file outside the scope is changed.
