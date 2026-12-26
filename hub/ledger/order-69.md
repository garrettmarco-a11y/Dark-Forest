# Order 69: Tests: the analyzer together with the readout, the Stealth Probe and the Quantum Spy

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/analyzer.md (R2, R8 to R11, T13, T15, T20, T31, T34 to T36), hub/specs/reconnaissance.md (R2, R3, R6, R7, R10, R11, T30 to T33), hub/specs/signals.md (R12)

## Goal
The tests that had to wait until both the analyzer and the new readout were merged exist and pass. They show that the readout names the modulation only after a right answer, and that the analyzer, the probe and the spy do not disturb one another.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout", "The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, and the comments at the top of the two test files, which name what was left out.

## Scope
Only `tests/test_analyzer.gd` and `tests/test_reconnaissance.gd`.

Change nothing under `scripts/` or `scenes/`. Other orders of this round change `scripts/ui/`, `scenes/` and other test files; do not touch or depend on their work.

## What to build
- **In `test_analyzer.gd`:** the parts of T13, T15, T20, T31, T34 and T36 that read the base readout's modulation line, and all of T35.
- **In `test_reconnaissance.gd`:** T30, T31, T32 and T33.
- Read the base readout as the rules give it: `Signals.readout` with the state's own `analyzer_verified`. Where a test compares the whole text, use `ReadoutFormat.signal_bbcode` with the blocks the rules return.
- Expected texts and numbers are literals copied from the specs.
- Remove the comments that say these tests are left for later.
- If a merged rule contradicts its spec, do not change the rule or the expected value. Put a comment that begins `SPEC GAP:` with the test number in place of the failing check, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test named above can be found by its number.
- T15 reads `unresolved` before the right answer and the display name after it, for each of the five ordinary modulations.
- T31 of `analyzer.md` finds `unresolved` again after the turn ends, after New Game and after the emergency teleport.
- T35 and T31 of `reconnaissance.md` show the same probe and spy blocks whether the answer came before or after them.
- T32 of `reconnaissance.md` finds the costs 204 and 167.28 and the resources 526 and 562.72.
- The report names, for at least three of the new checks, a small temporary change to a rule that made them fail. The change is not committed.
- No existing check is deleted or loosened, and no file outside the scope is changed.
