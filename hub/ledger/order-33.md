# Order 33: Main screen: the signal panel from the state

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R1, R2 point 4, R4, Edge cases 1, 2, 8 and 11, How to test), hub/specs/reconnaissance.md (R10), hub/specs/anomalies.md (R5), hub/specs/signals.md (R12)

## Goal
Given the main screen and the state of a run, the interface can fill in the signal panel: its title, the readout of whatever is on the scope with any intel, and the scroll position of the readout. Nothing is connected to button presses here.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/ui/signal_view.gd`
- `tests/test_signal_view.gd`

Use the merged `MainScreen` (`scenes/main_screen.tscn`, `scripts/ui/main_screen.gd`), `ReadoutFormat`, the merged classes in `scripts/sim/` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create `scripts/ui/action_view.gd`, `scripts/sim/game.gd` and files in `tests/`. Do not create, change or refer to those; this order must pass its checks without them. Leave `project.godot` alone.

## What to build
`signal_view.gd` (`class_name SignalView`, `extends RefCounted`), used like the merged `ResearchView`: `setup(screen: MainScreen)` once, then `redraw(state: GameState)` any number of times.

- **Title.** From `ReadoutFormat.panel_title`. A colour of null means the default colour: remove the override set earlier.
- **Readout.**
  - An anomaly on the scope (`is_event`) is shown with `Anomalies.readout` and `ReadoutFormat.anomaly_bbcode`.
  - An ordinary signal or a Hunter is shown with `Signals.readout`, `Reconnaissance.probe_block`, `Reconnaissance.spy_block` and `ReadoutFormat.signal_bbcode`. The archive status is looked up with `Archive.is_catalogued` at each redraw, and the estimate is `state.current_estimate`.
  - With no signal on the scope, before the first New Game, the readout is empty.
- **Scrolling**, as in R4:
  - The first redraw on a new turn or in a new run puts the readout at its top.
  - A redraw that adds an intel block puts it at its end.
  - Any other redraw leaves the position alone, also when the text changes, as it does when a missed strike catalogues the signature.
  - A new run can have the same turn number as the old one, and an active Hunter is the same object on several turns. So the view has to notice a change of either the turn or the signal object. This and what is needed to notice a new block are all it may remember.

It works out no rule, changes nothing in the state, makes no roll and takes no generator.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_signal_view.gd` adds the scene to the root inside a plain `Control` of 1280x720, sets a `GameState` directly, frees both at the end of each test, and covers from main_screen.md:
  - T6: a plain signal, uncatalogued and then catalogued, in parsed and raw text;
  - T7: the three example targets of reconnaissance.md R10, each with no, probe, spy and both intel, with `state.recon_states` set directly;
  - T8: each anomaly, and nothing more than its own text;
  - T9: the titles, with their colours, `HUNTER ANALYSIS (1 turns remaining)` included, and the default colour back again on a later plain signal;
  - T11, by setting the state in place of presses: at the end after each added block, at the top on a new turn. Wait for frames before reading the scroll position;
  - the first half of T22: a Hunter active with an anomaly waiting shows the Hunter's title and readout.
- A test scrolls by hand to a place that is neither the top nor the end and finds it unchanged after a redraw without changes and after the signature becomes catalogued. If the text does not fill the panel at 1280x720, the test makes the readout smaller.
- A test finds the readout at its top after `state.reset()`, a new signal and the same turn number.
- A test finds `state.snapshot()`, the title and the readout unchanged by 20 further redraws.
- A test reads `scripts/ui/signal_view.gd` and finds none of the random calls listed in main_screen.md T38.
- No file outside the scope is changed.
