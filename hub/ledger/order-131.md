# Order 131: The field manual says what the Quantum Spy now reveals and does

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/field_manual.md (R3, R7, R8, How to test)

## Goal
The field manual's entry for the Quantum Spy, and the note below the three sources, say what the spy of Stage 4b does. The spy's base cost in the note is read from `scripts/sim/balance.gd`.

Read first: `hub/specs/field_manual.md` in full, and Stage 4b in `hub/roadmap.md`. The spec is already revised; the manual still has the old texts.

## Scope
Only these files:
- `scripts/ui/field_manual.gd`
- `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`, `tests/test_field_manual_in_play.gd`, only where the new texts or the fourth number make a change necessary

Another order of this plan changes `scripts/sim/`, `scripts/ui/readout_format.gd` and many other tests. Do not touch those. In particular do not change `QUANTUM_SPY_BASE_COST` in `balance.gd`: it is still 102 on this branch and becomes 51 with the other order.

## What to build
- **Two templates**, exactly:
  - `SourceSpy`: `The threat profile and the traits. It also suppresses the target until the next signal: a strike that succeeds adds no detection. It cannot suppress a hive mind.`
  - `SourcesNote`: `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is {QUANTUM_SPY_BASE_COST} resources, and it rises with distance.`
- **`numbers()`** gains a fourth entry, `QUANTUM_SPY_BASE_COST`, read from `Balance.QUANTUM_SPY_BASE_COST`.
- No other text, node, size or behavior changes. There are still 28 templates.

## Tests
- T4: the two new texts, written out in the test. The one exception is the spy's cost: the test writes the words before and after it and puts `Balance.QUANTUM_SPY_BASE_COST` between them, so that it passes with 102 and with 51.
- T5: `numbers()` has exactly the four keys of R3, each equal to its constant.
- T6: `fill` of `AnalyzerAttempts`, `AnalyzerWrong` and `SourcesNote` with 7, 33, 444 and 68 gives the exact texts of the spec.
- T7: no template and no string holds a digit or a number word from the spec's list, and the code contains `Balance.` followed by each of the four names.
- T15 and T16 still pass with the longer page: nothing overlaps or leaves the page at the three window sizes, the six shapes are whole in view when the manual opens at 1280×720, and `SourcesNote` is whole in view at the end.
- Do not delete or loosen any other check. If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- The two texts in the open manual equal the spec word for word, with the cost taken from the constant.
- The tests also pass with `QUANTUM_SPY_BASE_COST` temporarily set to 51 in `balance.gd`: run the three field manual test files that way, report the result, and do not commit the change. Tests in other files may fail during that trial.
- T4 to T7, T15 and T16 of the spec are in the test files under their numbers and pass.
- The report names a small temporary change to `field_manual.gd`, such as typing the cost into the text, that makes a test fail. The change is not committed.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
