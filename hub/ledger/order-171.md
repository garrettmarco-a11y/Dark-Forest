# Order 171: Open the analyzer with a click on the scope

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R2.3, R12, R15, R17, "How to test": T99 to T102)

## Goal
A left click on the scope of the play screen does exactly what a press on the analyzer's button does, whenever that button is shown and enabled. Otherwise it does nothing. The pointer is a pointing hand exactly while a click would open the panel.

Read first: R15 and R17 of `main_screen.md`, with "Real input" and "The scope in tests" in its "How to test"; `scripts/ui/analyzer_view.gd`, `scripts/ui/play_screen.gd` and `scripts/ui/scope_view.gd`; the fixture in `tests/test_play_screen.gd`; how `tests/test_game_over_overlay.gd` sends real clicks.

## Scope
- `scripts/ui/analyzer_view.gd`
- New test files whose names begin with `tests/test_scope_click`, with their `.uid`

Other orders of this plan run at the same time. Do not touch `scripts/ui/scope_view.gd`, `scope_trace.gd` or `status_view.gd`, `scripts/sim/`, `scenes/` or `hub/`, and change no existing test or helper file. Use the existing fixtures as they are; a helper that is missing goes into the new file.

## What to build
- **Where:** in `analyzer_view.gd`, in `setup`. It sets the scope's mouse filter to `STOP` and connects the scope's `gui_input`. The handler goes through the same guarded function as the button's `pressed`, so a disabled or hidden button means no click.
- **What counts:** the left button going down, anywhere in the scope's rectangle. The right and middle buttons, the wheel and the release do nothing. A second click does nothing, and a click never closes the panel.
- **The pointer:** every redraw sets `mouse_default_cursor_shape` of the scope from the button's own `visible` and `disabled`, and not from `is_visible_in_tree()`: the pointing hand when a click would open the panel, the arrow otherwise.
- The scope takes no focus and gets no tooltip. The keyboard goes on using the button.
- `ScopeView` itself stays without any knowledge of clicks, so the scopes of the title screen, the field manual and the layout scene by itself do not react to the mouse.
- No rule is called and no random number is drawn by a click.

## Tests
- T99 to T102 of `main_screen.md` under their numbers, with real input through `push_input` on the root where the spec says so. Restore the size of the root window at the end of each test, also when it fails.
- Compare positions with the scope's rectangle as read in the test, not with fixed figures. A later order changes the size of the scope, and these tests must then still pass.
- Do not compare whole texts of the header or the log with typed values. Other orders change them. Where T99 asks that everything on the screen is as after a press on the button, compare two equal runs.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- T99 to T102 are in the new file under their numbers and check every value of their "Expect" column.
- All existing tests pass unchanged. If one cannot, the report says which and why.
- The report names three small temporary changes that each make a new test fail, and which test: the handler calling the opening function without the guard, the pointer set from `is_visible_in_tree()`, and any mouse button accepted. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
