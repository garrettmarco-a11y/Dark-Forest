# Order 34: Main screen: the action buttons and the choices from the state

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R1, R5, R6, R7, the action and choice rows of R12, Edge cases 1 to 6 and 12, How to test)

## Goal
Given the main screen and the state of a run, the interface can show the five action buttons with cost and effectiveness, or the failed-strike choice, or an anomaly's choices, each with the right enabled state. A press is handed to the caller, which a later order connects to the rules.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/ui/action_view.gd`
- `tests/test_action_view.gd`

Use the merged `MainScreen` (`scenes/main_screen.tscn`, `scripts/ui/main_screen.gd`), the merged classes in `scripts/sim/` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create `scripts/ui/signal_view.gd`, `scripts/sim/game.gd` and files in `tests/`. Do not create, change or refer to those; this order must pass its checks without them. Leave `project.godot` alone.

## What to build
`action_view.gd` (`class_name ActionView`, `extends RefCounted`), used like the merged `ResearchView`:
- `setup(screen: MainScreen, on_no_action: Callable, on_weapon: Callable, on_failure_choice: Callable, on_anomaly_choice: Callable)`, called once. It connects the five fixed buttons. `on_no_action` takes nothing; the others take the id of the weapon or choice.
- `redraw(state: GameState)`, which shows the first of these that holds:
  1. **Game over:** `ActionButtons` shown, its five buttons disabled and their detail labels empty; `ChoiceButtons` empty and hidden.
  2. **Failed-strike choice pending:** `ActionButtons` hidden; `ChoiceButtons` holds `EmergencyCollapse` and `WaitItOut`, as in R6. The cost comes from `WeaponMath.cost` for the Dimensional Collapse and the effectiveness from `WeaponMath.emergency_effectiveness`, both against the signal on the scope. A button is enabled exactly when `Strikes.failure_choice_refusal` returns `&""`.
  3. **`Anomalies.offered_choices` is not empty:** `ActionButtons` hidden; `ChoiceButtons` holds those choices in that order, with labels from `Ids.ANOMALY_CHOICE_LABELS`, empty detail labels, and enabled by `Anomalies.choice_refusal`.
  4. **Otherwise** the five action buttons, as in R5.
- Do Nothing is enabled by `Archive.no_action_refusal`; its detail is `No cost`.
- A weapon is enabled when its refusal query returns `&""` **or `INEFFECTIVE`** (the exception in R5). The query is `Reconnaissance.use_refusal` for the probe and the spy and `Strikes.strike_refusal` for the two strikes. Its detail is the two lines of R5, from `WeaponMath`.
- With no signal on the scope, before the first New Game, the five buttons are disabled and the weapons' detail labels are empty.
- The choice buttons are made anew at each redraw. Take the old ones out of the tree first and then `queue_free` them, since a redraw can happen inside a button's own `pressed` signal. The node names are those of R6 and R7, exactly, also after many redraws, and each detail label is named after its button with `Detail` added.
- A press calls its callable once with the right id. Emitting `pressed` on a disabled button calls nothing.

This file never compares resources with a cost. It changes nothing in the state, makes no roll, takes no generator, and gives the same buttons however often it is called.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_action_view.gd` adds the scene to the root inside a plain `Control` of 1280x720, sets a `GameState` directly, frees both at the end of each test, and covers from main_screen.md:
  - T12, T13 and T14, with every text as a literal;
  - T15, with `state.recon_states` set directly in place of the presses: `FAILED` and `SUCCEEDED` both disable that weapon and only that one, and `UNUSED` enables it again;
  - T16, with the test's own callable calling `Reconnaissance.use` and then redrawing;
  - T17 and T18, with the pending choice set directly;
  - T20: each anomaly;
  - the second half of T22: a Hunter active, an anomaly waiting and a failed-strike choice pending shows only the failed-strike choices;
  - edge case 4: an anomaly on the scope while the failed-strike choice is pending. The emergency collapse is disabled with `Cost: 99999.0 resources`, and Wait It Out is enabled;
  - the action and choice rows of T34 for all five modes. A mode that shows any other action or choice button fails.
- Tests press every action and choice through the `press` helper of `tests/helpers.gd` and check that the right callable got the right id, once. One of them redraws into another mode inside the callable and finds no script error and no button left over.
- A test finds that with the longest labels and details, in each mode, the screen's minimum size is still at most 1280x720.
- A test finds `state.snapshot()`, the number of buttons, their names, texts and enabled states unchanged by 20 further redraws.
- A test reads `scripts/ui/action_view.gd` and finds none of the random calls listed in main_screen.md T38.
- No file outside the scope is changed.
