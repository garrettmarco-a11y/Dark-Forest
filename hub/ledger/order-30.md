# Order 30: Main screen: the research panel from the state

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R1, R9, and the upgrade row of R12), hub/specs/research_and_upgrades.md (R2, R3, R11)

## Goal
Given the main screen and the state of a run, the interface can show the research panel: the status row and one button for every upgrade that is not hidden, with the right label and enabled state. A press is handed to the caller, which a later order connects to the rules.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/ui/research_view.gd`
- `tests/test_research_view.gd`

Use the merged `MainScreen` (`scenes/main_screen.tscn`, `scripts/ui/main_screen.gd`), `Balance`, `Research`, `GameState` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create `scripts/ui/status_view.gd` and files in `scripts/sim/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them. Leave `project.godot` alone.

## What to build
`research_view.gd` (`class_name ResearchView`, `extends RefCounted`):
- `setup(screen: MainScreen, on_queue: Callable, on_buy: Callable)`: makes one button for each of the sixteen entries of `Balance.UPGRADE_TREE`, in the tree's order, in `screen.upgrade_container(group_id)`. Each is named by its two ids, as in `RELATIVISTIC_STRIKE_PRECISION`. The buttons are made once and updated at each redraw, so that none is freed inside its own `pressed` signal.
- `redraw(state: GameState)`:
  - `RpLabel`, `CurrentLabel` and `QueueLabel` as in R9. The number of turns comes from `Research.research_turns()`, and names from `Research.upgrade_data`.
  - Every button's label and enabled state from the table in R9, by the state that `Research.upgrade_state` returns. A `READY_TO_BUY` button is enabled exactly when `Research.buy_refusal` returns `&""`, an `AVAILABLE` one exactly when `Research.queue_refusal` does, and all others are disabled. This file never compares points with a cost.
  - A hidden upgrade's button is not visible. A category with no visible upgrade is hidden as a whole, name and group title included; that is `SpecialProjects` until the ghost project is revealed.
  - After the game is over the labels stay and every button is disabled.
- Pressing a button calls `on_buy` with the upgrade `[group_id, upgrade_id]` if its state at the last redraw was `READY_TO_BUY`, and `on_queue` with it if it was `AVAILABLE`. It calls neither otherwise. The view itself never changes the game.

Costs are shown as whole numbers. Punctuation is exact: "✓" U+2713, "·" U+00B7, "←" U+2190, "…" U+2026, "—" U+2014. There are no tooltips. The header's research points label belongs to another order.

`redraw` changes nothing in the state, makes no roll, takes no generator, and gives the same panel however often it is called. Nothing is kept from an earlier run.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_research_view.gd` adds the scene to the root inside a plain `Control` of 1280x720, sets a `GameState` directly, frees both at the end of each test, and covers from main_screen.md:
  - T27, with turn 1 and 5.5 RP set directly: 15 visible upgrade buttons, no Special Projects, exactly three enabled, `Idle` and `Queue: —`;
  - T28: each of the eight states of `Research`, with its exact label and enabled state, and `READY_TO_BUY` both with enough UP and with one too few;
  - T29, with the test's own callables calling `Research.queue_research` and `Research.buy_upgrade` and then redrawing, and with three calls of `Research.advance` in place of three turns, setting RP to the values the spec names;
  - T30, with `state.reset()` and the turn set to 1 in place of New Game.
- Tests press through the `press` helper of `tests/helpers.gd` and check that the right callable gets the right upgrade, once, for a purchase and for a queued research, and that emitting `pressed` on a disabled button calls neither.
- A test checks the order of the buttons in each group against the tree, all sixteen node names, and that the four Logistics stand under their own group titles.
- A test finds the buttons usable with a failed-strike choice pending and with an anomaly waiting, and all disabled when the game is over.
- A test finds that with the longest labels and all sixteen buttons visible the screen's minimum size is still at most 1280x720.
- A test finds `state.snapshot()`, the number of buttons and every text in the panel unchanged by 20 further redraws.
- A test reads `scripts/ui/research_view.gd` and finds none of the random calls listed in main_screen.md T38.
- No file outside the scope is changed.
