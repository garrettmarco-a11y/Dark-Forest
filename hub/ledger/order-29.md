# Order 29: Main screen: header, meters, internal security, log and game-over message from the state

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R1, R3, R8, R10, R11, and the security rows of R12), hub/specs/internal_security.md (R14)

## Goal
Given the main screen and the state of a run, the interface can fill in the header, the three meters, the internal security panel, the event log and the game-over message. Nothing is connected to button presses yet; a later order connects the whole screen, including New Game.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/ui/status_view.gd`
- `tests/test_status_view.gd`

Use the merged `MainScreen` (`scenes/main_screen.tscn`, `scripts/ui/main_screen.gd`), the merged classes in `scripts/sim/` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create `scripts/ui/research_view.gd` and files in `scripts/sim/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them. Leave `project.godot` alone.

## What to build
`status_view.gd` (`class_name StatusView`, `extends RefCounted`), static functions that take the `MainScreen` and the `GameState`, each callable alone:
- `show_header`: the six labels of R3. Everything with one decimal uses `"%.1f"`. The catalogued count comes from `Archive.catalogued_count`.
- `show_meters`: the three bars and their value labels. Detection drops its fraction, so 99.95 shows `99%`; every value shown is held at 0 to 100.
- `show_security`: the five buttons with their detail labels, and the four status lines.
  - Costs come from `Balance`, as whole numbers.
  - A button is enabled exactly when its refusal query in `InternalSecurity` returns `&""`. This file never compares resources with a cost.
  - `BuildDecoy` is shown when `InternalSecurity.ADVANCED_DECOYS` is among the bought upgrades. `EmergencyTeleport` is shown while its upgrade is bought, it has not been used and a Hunter is active. This holds after the game is over too, when both are disabled.
  - A detail label is shown and hidden with its button.
- `show_log`: every entry as `Turn {turn}: {message}`, one per line, oldest first, as plain text in `LogText`. If the text has changed since the last call, it scrolls to the end, wherever the player had scrolled; if not, it leaves the position alone. `scroll_following` alone is not enough (R10).
- `show_game_over`: shows or hides `GameOver`, with the ending's title in `#88ff88` for a victory and `#ff8888` for a defeat, and its text. The ending's words are read from the state. It does not disable the other buttons: each panel does that for its own.

The `RpLabel` in the research panel, the signal panel, the action buttons and the choices belong to other orders.

These functions change nothing in the state, make no roll, take no generator, and give the same screen however often they are called. The functions keep no record of the run. They work out no rule.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_status_view.gd` adds the scene to the root inside a plain `Control` of 1280x720, sets a `GameState` directly, frees both at the end of each test, and covers from main_screen.md:
  - T4 for the header and meters, with turn 1, resources 857.0, RP 5.5 and UP 38.0 set directly;
  - T5, except the RP label of the research panel;
  - T23 and T24, with the state set directly, and the four status lines at the start and after two scrambler levels, the police and three decoys;
  - T31, waiting for frames where the scroll position is read;
  - T32 for title, text and colour of all six endings, set with `Endings.finish`, and that `NewGameButton` is visible and enabled while the five security buttons are not enabled;
  - that after `state.reset()` with the turn set to 1 and another redraw, `GameOver`, `BuildDecoy` and the teleport are hidden and the log shows only the new entries.
- A test finds that a security button's enabled state matches its query for each refusal reason, and with a failed-strike choice pending and with an anomaly waiting, where the first three stay usable.
- A test finds `state.snapshot()` and every text on the screen unchanged by 20 further calls.
- A test reads `scripts/ui/status_view.gd` and finds none of the random calls listed in main_screen.md T38.
- No file outside the scope is changed.
