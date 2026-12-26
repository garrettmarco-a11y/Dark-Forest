# Order 63: The frequency analyzer's rules: spectrum, answers, reward, penalty and reset

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/analyzer.md (all), hub/specs/turn_and_endings.md (R2 to R7, R9, R10, T1, T2, T10, T13, T15, T27, T51 to T60)

## Goal
The rules of the frequency analyzer work without a scene: a game gives the spectrum of the signal on the scope, accepts an answer, rewards a right one, punishes a wrong one, and opens the analyzer again on each new turn. Nothing on the screen changes yet.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, and the two specs.

## Scope
Only these files:
- `scripts/sim/analyzer.gd` (new), `balance.gd`, `game_state.gd`, `turn.gd`, `game.gd`, and `research.gd` (comments only)
- `tests/test_analyzer.gd` (new), `test_balance.gd`, `test_game_state.gd`, `test_turn.gd`, `test_sources.gd`, `test_full_run.gd`
- the `.uid` files Godot makes for the new scripts

Other orders of this round change `scripts/sim/signals.gd`, `scripts/sim/reconnaissance.gd`, `scripts/ui/`, `tests/test_game.gd`, `tests/test_rules_together.gd` and other tests. Do not touch them. Put tests that go through the `Game` object in `tests/test_analyzer.gd`.

## What to build
- **State:** `analyzer_attempts_left` and `analyzer_verified` in `game_state.gd`, reset by New Game and in step 2 of every turn.
- **`Analyzer`** (`RefCounted`, static functions): noise, seed, draws, the step that holds the values, the spectrum, the refusals in the order of R7, submitting an answer (R8, R9), the view of R10 and the verified block of R11. Noise, seed, draws and spectrum can each be asked for without a running game.
- **Its own texts:** the technosignature texts and answer labels are constants of `analyzer.gd`. Do not use those of `reconnaissance.gd`; another order removes them.
- **Research:** a right answer calls the existing `Research.advance` once. Do not write a second version of it. Correct its comment, which speaks only of a new turn.
- **Endings:** a wrong answer makes the ending check of `turn_and_endings.md` R6 directly and returns `GAME_OVER` if the game ended.
- **`game.gd`:** `submit_analyzer_answer(answer)`, passed through `_finish` like the other actions.
- **`balance.gd`:** the constants in the Numbers table of `analyzer.md`. Correct the comment that says the two `DECIPHER_` constants are not used.
- **Source check** in `tests/test_sources.gd`: takes the path as well as the text, and allows exactly the two calls of R9, for `res://scripts/sim/analyzer.gd` only.

## Tests
- `analyzer.md` T1 to T40, with these exceptions, which a later order covers: the parts of T13, T15, T20, T31, T34 and T36 that read the base readout's modulation line, and T35 (probe and spy). Name each left-out part in a comment and in the report.
- `turn_and_endings.md`: the changes to T1, T2, T10, T13, T15 and T27, and T51 to T60.
- Use the spec's fixed values as written: seeds 2322654, 2322655, 50999998 and 50999999 with their draws.
- If a merged rule contradicts its spec, do not change it. Put a comment that begins `SPEC GAP:` with the test number in place of the failing check, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test listed above can be found by its number, and the left-out parts are listed in the report.
- Tests read the noise at distance 1 (12) and distance 100 (42).
- The reader test prints the shares at distances 1, 50 and 100. It asserts only that the share at distance 1 is at least 99% and that the share at distance 100 is below it. The report compares them with the measured 100.0%, 92.6% and 76.4%.
- Tests show that the analyzer's view, a right answer and a wrong answer all leave the game's `rng.state` unchanged.
- Both balance blocks equal the table at the end of `turn_and_endings.md` R10 (fixed: 5 won, 195 detected; sensible: 90 won, 110 detected). The report quotes both blocks.
- No expected value of an existing test changes, except where a test lists the state's fields, the constants, the actions or the source check's rules. The report lists those changes.
- No file outside the scope is changed.
