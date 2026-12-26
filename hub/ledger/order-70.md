# Order 70: Tests: the analyzer together with research, strikes, Hunters and anomalies

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/research_and_upgrades.md (R6 to R8, R13, T44 to T55), hub/specs/weapons.md (T64, T65), hub/specs/hunters.md (T41, T42), hub/specs/anomalies.md (T45)

## Goal
The tests these four specs ask for about the frequency analyzer exist and pass: a right answer takes exactly one turn off the project in progress, an upgrade finished that way counts at once, and the analyzer stays closed on a Hunter, on an anomaly and while a failed-strike choice is pending.

Read first: `hub/decisions.md` ("One resource", "The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, `hub/specs/analyzer.md` (R7 to R9 and the signal M in "How to test"), and the merged `scripts/sim/analyzer.gd` and `scripts/sim/research.gd`.

## Scope
Only `tests/test_research.gd`, `tests/test_strikes.gd`, `tests/test_hunters.gd` and `tests/test_anomalies.gd`.

Change nothing under `scripts/` or `scenes/`. Other orders of this round change `tests/test_analyzer.gd`, `tests/test_reconnaissance.gd`, the screen and its tests; do not touch or depend on their work.

## What to build
- **In `test_research.gd`:** T44 to T55 of `research_and_upgrades.md`.
- **In `test_strikes.gd`:** T64 and T65 of `weapons.md`.
- **In `test_hunters.gd`:** T41 and T42 of `hunters.md`.
- **In `test_anomalies.gd`:** T45 of `anomalies.md`.
- Look for each number first. If a test already covers a row in full, keep it and say so in the report. `tests/test_analyzer.gd` tests some of the same rules from the analyzer's side; that does not replace the rows here.
- Submit answers through the rules, `Analyzer.submit_answer` or `Game.submit_analyzer_answer`. Do not call `Research.advance` in place of an answer, except for the research step that T53 compares with.
- Expected texts and numbers are literals copied from the specs.
- If a merged rule contradicts its spec, do not change the rule or the expected value. Put a comment that begins `SPEC GAP:` with the test number in place of the failing check, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test named above can be found by its number and its spec.
- T49 covers all nine cases (a) to (i), and T53 all 16 upgrades with progress 0, 1 and 2.
- T64 finds the strike's cost go from 80 to 65.6 and, in the other game, its effectiveness from 60% to 72%, on the same turn.
- T41, T42, T45 and T65 compare the whole state and `rng.state` before and after each refused answer.
- The report names, for at least three of the new tests, a small temporary change to a rule that made them fail. The change is not committed.
- No existing check is deleted or loosened, and no file outside the scope is changed.
