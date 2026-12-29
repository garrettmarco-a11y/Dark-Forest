# Order 182: Show the turn report in play after every action that ends a turn

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_report.md (R1, R7, edge cases, "How to test"), hub/specs/main_screen.md (R2)

## Goal
After every action that ends a turn, the player sees the turn report over the scope: what the action did and what changed. It never appears after New Game, a refused action, an action that leaves the turn open, or at an ending. No old report is left behind anything the player starts with a button. The run plays exactly as before.

The parts are already merged and only need connecting: `Game.turn_facts` (order 175), `TurnReportFormat` and the node `TurnReport` with `show_report`, `close` and `advance` (order 180). This is the last open part of Stage 6b.

Read first: all of `turn_report.md`; R2 of `main_screen.md`; `scripts/ui/play_screen.gd`, `turn_report.gd` and `turn_report_format.gd`; `scripts/sim/game.gd`; `tests/test_turn_report_panel.gd`, `tests/test_turn_report.gd` and `tests/test_turn_facts.gd`; the fixture in `tests/test_play_screen.gd`.

## Scope
- `scripts/ui/play_screen.gd`
- `scripts/ui/turn_report.gd`: only if a test of this order shows a fault in it. Name the fault in the report.
- `tests/test_turn_report_panel.gd`, and a new file `tests/test_turn_report_in_play.gd`, with its `.uid`
- Other existing tests of the play screen, only where the report now shown changes what they read. The report names each one, with the reason.

Do not touch `scripts/sim/`, `scenes/`, `scripts/ui/turn_report_format.gd`, `tests/fixtures/`, `tests/test_stage_5_replay.gd` or `hub/`.

## What to build
In `play_screen.gd`:
- **Before any action of `Game` is called,** the report is closed. This also holds when the button's signal is sent by code.
- **After the action and its one redraw,** if `game.turn_facts` is not `null`, the report is shown with the two texts from `TurnReportFormat`.
- **The report is not shown from `redraw()`.** A redraw may be repeated any number of times (R2.4), and must neither bring a report back nor restart its time.
- **Before the field manual opens and before `main_menu_requested` is sent,** the report is closed. Neither gets a redraw, as now.
- Opening and closing the analyzer calls no action and shows no report.
- The screen reads nothing out of the log and works out no rule. No random draw and no log line is added.
- Bring the comment at the top of the class up to date.

## Tests
Under their numbers in `turn_report.md`, on `scenes/play.tscn`, with the scope and `TurnReport` stopped by `set_process(false)`:
- **T1, T3, T7 and T9, on the screen:** press the buttons and compare the texts of `ReportOutcome` and `ReportChanges` with the spec, letter for letter. After the miss of T3 and after the probe of T7 no report is shown.
- **T12:** no report is shown and `turn_facts` is `null` in each situation. For the press on a strike that is only ineffective, follow the reading in the `SPEC GAP:` comment of `tests/test_turn_facts.gd`. Include an ending brought by the action and one brought by the new turn.
- **T13, the second turn:** a real turn that ends while the first report is at 4.25 seconds shows its own report at full opacity, and it is still there 4 seconds later.
- **T14 and T15, the missing half:** with real input, the press closes the old report and the turn is the same; the release ends the turn and the new report is shown. The same at 4.25 seconds. Enter on `DoNothing` ends the turn and shows the new report.
- **T16:** no report is left behind the field manual, opened by a click and by code, nor after it is closed, nor after New Game by code. Add Main Menu by code: the report is closed when the signal is sent. New Game and Main Menu can only be pressed at an ending, where play shows no report, so show one by code first.
- **T18:** one seed played to its end twice by a fixed policy, on the screen and with `Game` alone. After every action `snapshot()`, the log and `rng.state` are equal.
- **Redraw:** with a report shown and stepped to 4.25 seconds, `redraw()` leaves its texts and its opacity alone. After it has closed, `redraw()` does not bring it back.
- **Edge cases 1 and 5:** the teleport while a choice is pending has two lines; a purchase while a report is shown closes it, and its cost is in the next report.
- The `LATER ORDER:` comment at the top of `test_turn_report_panel.gd` is resolved and removed.
- Restore the size of the root window at the end of each test that changes it, also when the test fails.
- No check is loosened or removed.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column. With what orders 175 and 180 built, every test from T1 to T19 of `turn_report.md` is covered; the report lists each with its file.
- A search of `tests/` finds no `LATER ORDER:`.
- The report shows both texts, read from the labels on the screen, for a hit, a miss followed by waiting, a spared signal, a turn in which a probe was used, and a turn with a broadcast.
- `tests/test_stage_5_replay.gd` and its recording are unchanged and pass.
- Both printed blocks of the balance check are the same as on the commit the order started from.
- The report names four small temporary changes that each make a test fail, and which test: the report shown from `redraw()`, the report not closed before an action, the report not closed before the manual opens, and the report shown without checking `turn_facts` for `null`. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
