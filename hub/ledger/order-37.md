# Order 37: Tests: strikes, reconnaissance, Hunters and the teleport together over turns

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/reconnaissance.md (R7, R11, How to test), hub/specs/hunters.md (R4, R8, R9, R13, Edge cases, How to test), hub/specs/internal_security.md (R12, R13, How to test), hub/specs/turn_and_endings.md (R5, T14)

## Goal
The cases that need two or more rule areas and a real next turn are tested. They were left out of the merged tests because strikes, reconnaissance and the turn were built side by side.

## Scope
Create only this file (and the `.uid` file Godot makes for it, which is committed):
- `tests/test_rules_together.gd`

If a test shows that a merged rule contradicts its spec, this order may also correct that rule, with the smallest change that does it, in the existing files `scripts/sim/anomalies.gd`, `archive.gd`, `endings.gd`, `hunters.gd`, `internal_security.gd`, `reconnaissance.gd`, `research.gd`, `strikes.gd` and `turn.gd`. The specs and `hub/decisions.md` decide; if they leave it open, change nothing. No existing test may be changed or weakened.

Use the merged classes in `scripts/sim/` directly (the action functions and `Turn.after_action`) and `tests/helpers.gd`. Other orders are being built side by side and create `scripts/sim/game.gd`, files in `scripts/ui/` and other files in `tests/`. Do not create, change or refer to those.

## What to test
- **Reconnaissance:** T6 (a strike after the probe, and the next turn after taking no action); T18 (intel cleared when the turn ends by no action, by a strike, by Wait It Out and by the teleport, and by New Game); T19 with a real missed strike; T22 as far as it needs a strike or a turn; T24 with the next turn, which ends in Detected.
- **Hunters:** T11; T12 with the strike; T21 to T23, T27 and T29 with the next turn; T34; T36; T37 with real next turns; T39. **A decoy absorbs a Hunter** (T23) is followed into the next turn, where the same Hunter is still active with one turn less.
- **Internal security:** T25 (**the emergency teleport works once**, with a second Hunter active), T33, T34, T35, T40, T41 and T42.
- **The turn:** turn_and_endings.md T14 for a strike that hits, the spy probe attacked and the teleport: not over after the action at detection 100, over after the next turn has started.

Panel titles named in these rows belong to the interface and are left out. If a listed test is already fully covered by a merged test, name that test in the report instead of writing it again.

Where a row says "try seeds until", search as described in "How to test" of its spec and fail with a message if no seed is found.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- Every test number listed above is named in a comment beside the test that covers it, with its spec, or is listed in the report with the merged test that already covers it.
- Every expected value in those rows is checked: turn number, resources, detection, threats, stability, countdown, decoys, pending choice and log lines, as far as the row names them.
- Every refusal in these tests is checked to leave `state.snapshot()` and `rng.state` unchanged, except for the one log line the spec allows.
- No text collected in these tests contains `<` or `[`.
- The report lists each correction made to a rule file, with the spec line it follows and the test that failed before it, or says that none was needed.
- No file outside the scope is changed.
