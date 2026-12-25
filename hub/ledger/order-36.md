# Order 36: Tests: each of the six endings reached through the rules

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R5 "The delay after a strike", R6, How to test, T16 to T23 and T26), hub/specs/weapons.md (T46, T47)

## Goal
Each of the six endings has a test that reaches it by an action or a turn of the real rules, with the next turn started where the rules start it. The merged strike tests stop at `Endings.check`, because the turn did not exist when they were written.

## Scope
Create only this file (and the `.uid` file Godot makes for it, which is committed):
- `tests/test_endings_in_play.gd`

Change no file in `scripts/` and no other test. Use the merged classes in `scripts/sim/` directly (the action functions and `Turn.after_action`) and `tests/helpers.gd`. Other orders are being built side by side and create `scripts/sim/game.gd`, files in `scripts/ui/` and other files in `tests/`. Do not create, change or refer to those.

## What to test
Each test starts from the state described under "How to test" in turn_and_endings.md, resolves the action without the next turn, checks the state, and then calls `Turn.after_action`. Titles, bodies and log lines are literals copied from the spec.

| Ending | Test | How it is reached |
|---|---|---|
| Mission Complete | T16 | a strike on the last threat |
| Detected | T17 and T18 | a strike, and the direct check of Wait It Out |
| Resources Exhausted | T19 | resources set directly |
| Universe Collapse | T21 | a Dimensional Collapse, with universe stability set directly to 5 |
| First Contact | T22 | the spy probe set directly, Contact answered |
| A New Path | T23 | the tomb world set directly, Investigate |

Also:
- T20: resources exactly 0 do not end the game.
- T26: the last threat and detection 100 together are a victory.
- weapons.md T46 and T47 with the real next turn.
- A missed emergency collapse that ends the game in the same call, with no new turn started.
- The case described after "The turn can add to the result" in R5: a strike brings universe stability to 0 or below, the new turn's penalty brings detection to 100, and the ending is Detected.

Where a state is set directly because ordinary play cannot reach it, or not in reasonable time, a comment in the test says so. For Resources Exhausted this is required by the roadmap.

## If a merged rule contradicts its spec
Do not change it here. Leave the failing check out of the run, put a comment that begins `SPEC GAP:` in its place with the spec and test number, and name it in the report.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- Each of the six endings has a test named after it, for example `test_mission_complete`, which checks: the game is over; the ending's id, title, body and victory flag; that its log line is the last one, with the right turn number; and that this line is in the log exactly once.
- For every ending that comes through a strike, the test finds that the game is **not** over after the strike, and that the ending belongs to the following turn, with one income received.
- For every ending by a direct check or an anomaly's choice, the test finds the turn number and the resources unchanged by any new turn.
- After each ending a further `Turn.start` changes neither `state.snapshot()` nor `rng.state`.
- Seeds are found with the helpers or by the search described in the spec, and a test fails with a message if none is found.
- No file outside the scope is changed.
