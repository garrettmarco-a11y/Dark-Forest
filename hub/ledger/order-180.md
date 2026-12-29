# Order 180: Build the panel and the texts of the turn report, not yet connected to play

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_report.md (R2, R4 to R7, "How to test"), hub/specs/main_screen.md (Layout, T2, T108), hub/specs/console_theme.md (R4)

## Goal
The turn report exists as a node on the main screen. Given two texts it shows them over the scope, fades after four seconds, and closes at once on a click or key that still does its own work. A static class turns a `TurnFacts` into the two texts. Nothing in play shows the report yet: a later order connects it to `Game.turn_facts` in `play_screen.gd`.

The rules' half is already merged: `scripts/sim/turn_facts.gd`, the ids in `Ids`, and `TURN_REPORT_SECONDS` and `TURN_REPORT_FADE_SECONDS` in `balance.gd`.

Read first: all of `turn_report.md`; "The tree of regions" and R13 of `main_screen.md`; R4 of `console_theme.md`; `scripts/sim/turn_facts.gd` and `ids.gd`; `scripts/ui/number_format.gd`; `scenes/main_screen.tscn`; the fixture in `tests/test_play_screen.gd`; how `tests/test_game_over_overlay.gd` and `tests/test_scope_click.gd` send real input.

## Scope
- `scripts/ui/turn_report_format.gd` and `scripts/ui/turn_report.gd` (new), with their `.uid`
- `scenes/main_screen.tscn`: only the nodes of R5
- `scripts/ui/main_screen.gd`: only the access to the new node
- `tests/test_turn_report.gd` (new), with its `.uid`; a second new file whose name begins with `tests/test_turn_report` if it grows too long
- `tests/test_main_screen_layout.gd`, `tests/test_game_over_overlay.gd`, `tests/test_console_play_screen.gd`: only what the new nodes change, and the stand-in cost named below

Another order of this plan changes the labels, the research list and the log at the same time. Do not touch `scripts/ui/play_screen.gd`, `action_view.gd`, `research_view.gd` or `status_view.gd`, `scripts/sim/`, any other existing test file, or `hub/`. In the new tests, do not compare the texts of costs, upgrades or the log with typed values.

## What to build
- **`TurnReportFormat`** (R2, R4), static: the outcome and the changes, each as one text with its lines joined by a line break, from a `TurnFacts`. Every text is letter for letter that of R2, with the line `{Weapon} missed.` before it when `missed_weapon` is set. The changes are worked out exactly as in R4: resources in whole tenths from the texts of the header, detection from the figures of the meter, the sign added by the report, `−` as U+2212. It does not contain `%.1f`.
- **`TurnReport`** (R5 to R7): takes the two texts and shows them at full opacity with its time at 0; can be closed by code; `advance(seconds)` does the waiting and the fading, and `_process` only calls it. `ReportChanges` is hidden when its text is empty. The panel is 351 wide and centred on `Scope`, placed when it is shown and in each step.
- **Closing** (R7): in `_input`, on the press of a mouse button or a key, also while it fades. Not on a release, a repeated key, the wheel in its four directions or a movement. The event is never marked as handled.
- **The nodes** (R5) between `Content` and `GameOver`, hidden in the scene, with empty texts. All of them have the mouse filter `IGNORE` and none takes the focus. No region and no least size of the screen depends on them.
- `TurnReport` knows nothing of `Game`, `GameState` or the log. It gets texts only.

## Tests
In the new file, named after the tests of `turn_report.md`:
- **T1 to T4 and T6 to T11, the texts:** make the `TurnFacts` with `Game` and no scene, by the setups of the spec, or by hand where the spec says so, and compare both texts from `TurnReportFormat`. For T10 also compare with `NumberFormat.text` of the values before and after.
- **T5:** every row of R2, letter for letter, by facts made by hand, each with and without a `missed_weapon`. Every id in `Ids.TURN_RESULTS` has a text.
- **T13:** the steps of the spec by `advance`, and a second report shown by code at 4.25 seconds.
- **T14 and T15, the closing half:** with a report shown by code on `scenes/play.tscn` and real input. The movement and the wheel leave it open. The press over `DoNothing` closes it and the turn is the same. The release ends the turn. Enter reaches the button that has the focus. The key A only closes it. A repeat leaves it open. The new report after the turn belongs to the later order.
- **T17 and T108:** the place, the width of every text with `KW-100`, and equal rectangles of all regions with the report hidden and shown, at 1280x720 and 1920x1080.
- **T19** as in the spec.
- Restore the size of the root window at the end of each test, also when it fails.

Existing tests, only as `turn_report.md` says under "Tests that exist already":
- `test_main_screen_layout.gd`: `TurnReport` between `Content` and `GameOver` in T2, which resolves its `LATER ORDER:` comment, and in `test_hidden_at_start` and `test_content_holds_every_region`.
- `test_game_over_overlay.gd`: `test_t2_order_of_the_layers`.
- `test_console_play_screen.gd`: the three rows of `console_theme.md` R4 in the table of looks. Also change the typed stand-in `Cost: 1000.0 resources` to `Cost: 1000 res` and remove its `LATER ORDER:` comment; it is put there by code and does not depend on the other order.

No check is loosened or removed. T12, T16, T18 and the parts of T14 and T15 that need a report after a real turn are left to the later order: name them in the report.

If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the new test file and checks every value of its "Expect" column, apart from the parts left to the later order.
- The report gives the rectangles of `Scope` and of the panel at both window sizes with the longest text, and the width of the widest outcome: at most 339.
- The report shows both texts of T1, T3 and T9 as the player will read them.
- `play_screen.gd` is unchanged, and in play no report appears yet.
- The report names four small temporary changes that each make a test fail, and which test: the closing press marked as handled, the wheel accepted as a press, the difference of resources taken from the exact values, and the panel's mouse filter set to `STOP`. None is committed.
- Both printed blocks of the balance check are the same as on the commit the order started from.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
