# Order 64: The readout stops naming the modulation, and the probe and spy tell only what they learned

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/signals.md (R3, R12, T21, T22, T24, T25, T27 to T29), hub/specs/reconnaissance.md (R9, R10, T29 and every test that reads a block or a success line), hub/specs/main_screen.md (R4: the readout's parts and their BBCode)

## Goal
The base readout says `Modulation family: unresolved` unless it is told that the signal is verified. The Stealth Probe tells the threat profile, and the Quantum Spy the threat profile and the traits. Neither tells the origin, the modulation or the technosignature, in the readout or in the log.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout", "The scope and the frequency analyzer") and Stage 2 in `hub/roadmap.md`.

## Scope
Only these files:
- `scripts/sim/signals.gd`, `scripts/sim/reconnaissance.gd`
- `scripts/ui/readout_format.gd`, `scripts/ui/signal_view.gd`
- `tests/test_signals.gd`, `test_reconnaissance.gd`, `test_rules_together.gd`, `test_game.gd`, `test_readout_format.gd`, `test_signal_view.gd`, `test_play_screen.gd`

Another order of this round builds the analyzer in `game_state.gd`, `turn.gd`, `game.gd`, `balance.gd` and a new `analyzer.gd`. It is not there yet, so do not touch those files or refer to `Analyzer` or `state.analyzer_verified`.

## What to build
- **`Signals.readout`** gets a fourth parameter, `verified: bool`, with no default value. `modulation_family` follows R12: `unresolved` for a Hunter always and for an unverified signal, otherwise the display name.
- **`Reconnaissance`:** the blocks have exactly the keys of R10, and success logs exactly the lines of R9, the same for a civilization and for a natural source. Remove the constants and helpers that are no longer used. Cost, odds, detection, the rolls and their order, cataloguing, refusals and Hunters stay as they are.
- **`ReadoutFormat.signal_bbcode`** takes the readout, the verified block, the probe's block and the spy's block, in that order. An empty block is not shown. The verified block has the keys `heading`, `modulation`, `is_civilization` and `technosignature` (`analyzer.md` R11). Colours follow `main_screen.md` R4: the threat profile is coloured in both intel blocks, by `is_threat`. The probe's suggestion is now on the line `Observed traits`.
- **`SignalView`** passes `false` for `verified` and an empty verified block for now, with a comment that says the analyzer supplies both once the screen is connected to it. Its scrolling does not change in this order.

## Tests
- `signals.md` T21, T22, T24, T25 and T27 to T29.
- `reconnaissance.md`: every test whose block text, values or log lines changed, and T29 as a new test. T30 to T33 need the analyzer and are left for a later order; say so in a comment.
- `test_readout_format.gd`: the exact texts of `reconnaissance.md` R10 for the three targets and every combination of states, each with and without a verified block given as a plain dictionary; the two raw examples of `main_screen.md` R4; and a value containing `[b]x` in the verified block, shown as text.
- In the other files change only the expected texts and values this makes necessary. Do not delete or loosen a check that does not concern the readout or the intel.
- If a merged rule outside this order contradicts its spec, do not change it. Put a comment that begins `SPEC GAP:` with the test number in place of the failing check, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- A test reads the unverified readout of a signal of every modulation and finds `unresolved` and no display name or id of any type in any value (T27).
- A test uses each weapon with success on every modulation and finds no origin, modulation or technosignature in the values, the block or the new log lines (T29).
- `git grep -nE "Origin verified|Intel sweep|Technosignature verified" -- scripts` finds nothing.
- `git grep -n "Verified modulation" -- scripts` finds only the verified block in `readout_format.gd`.
- No test of a cost, a chance, a detection value or a sequence of rolls has a changed expected value.
- Both balance blocks equal the table at the end of `turn_and_endings.md` R10 (fixed: 5 won, 195 detected; sensible: 90 won, 110 detected).
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- The report lists every test whose expected value changed, with the reason in a few words.
- No file outside the scope is changed.
