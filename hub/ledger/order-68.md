# Order 68: Put the scope and the frequency analyzer on the main screen

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (Layout, Sizes, R1, R2, R4, R11 to R13, R15 to R17, edge cases 17 to 25), hub/specs/scope.md (R8, R12, T20), hub/specs/analyzer.md (R3, R10, R11)

## Goal
The player sees the animated scope beside the readout, opens the frequency analyzer, compares ten bars and submits an answer. The screen shows what the rules made of it. The rules, the trace, the scope's view and the spectrum's view are already merged; this order connects them.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, `hub/specs/main_screen.md`, and the merged `scripts/sim/analyzer.gd`, `scripts/ui/scope_view.gd`, `scripts/ui/spectrum_view.gd`, `scripts/ui/signal_view.gd` and `scripts/ui/play_screen.gd`.

## Scope
Only these files:
- `scenes/main_screen.tscn`; `scenes/play.tscn` only if the inherited scene needs it
- `scripts/ui/main_screen.gd`, `play_screen.gd`, `signal_view.gd`, and a new `analyzer_view.gd`
- `tests/test_main_screen_layout.gd`, `test_play_screen.gd`, `test_signal_view.gd`, `test_sources.gd`, and a new `tests/test_analyzer_on_screen.gd`
- `tests/test_action_view.gd`, `test_research_view.gd`, `test_status_view.gd`, `test_scope_view.gd`, `test_spectrum_view.gd`, only where the new nodes make a change necessary or a comment out of date
- the `.uid` files Godot makes for the new scripts

Change nothing in `scripts/sim/`, and do not change `scope_trace.gd`, `scope_view.gd`, `spectrum_view.gd` or `readout_format.gd`. Two other orders of this round change `tests/test_analyzer.gd`, `test_reconnaissance.gd`, `test_research.gd`, `test_strikes.gd`, `test_hunters.gd` and `test_anomalies.gd`; do not touch those.

## What to build
- **The scene:** `TitleRow`, `OpenAnalyzer`, `SignalBody`, `Scope`, `AnalyzerPanel` and everything in it, with the names, order, sizes, font sizes and stand-in of the spec. `Scope` uses `ScopeView` and `Spectrum` uses `SpectrumView`. `OpenAnalyzer` and `AnalyzerPanel` are hidden in the layout scene.
- **`AnalyzerView`** in `analyzer_view.gd`: the button and the panel by R15. It reads `Analyzer.view(state)`, holds only whether the panel is open and what it needs to notice a new signal, and decides nothing about answers. It closes the panel in every case of R15, and the panel does not open again by itself.
- **A new signal** is another turn number, another signal, or a New Game, also from turn 1 to turn 1.
- **`SignalView`** passes `state.analyzer_verified` to `Signals.readout` and `Analyzer.verified_block(state)` to `ReadoutFormat`. Its scrolling follows all four rules of R4, also while the readout is hidden.
- **`PlayScreen`** gives the scope the signal and `game_over` at every redraw, submits answers through `game.submit_analyzer_answer`, and redraws once after each press. Opening and closing the panel calls no action of the game. No redraw calls `set_process` on the scope.
- Pressing a disabled or hidden button by code does nothing.

## Tests
- New, by number: T43, the last part of T44, T45 to T58 of `main_screen.md`, and T20 of `scope.md`.
- Extend to the present text of the spec: T2, T3, T6, T7, T11, T32, T34 to T37, T39 (25 stand-ins) and T40.
- T57, the reading of the sources for `signal_type`, goes in `tests/test_sources.gd`.
- Work in this order: scene, connection, T39 and T3, then T45 to T50 and T54, then the rest. If something cannot be finished, name it in the report; do not leave it out silently.
- Do not delete or loosen a check that does not concern this order. If the spec contradicts itself or a merged rule, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Every test listed above can be found by its number.
- T3 shows that the screen's minimum size is at most 1280x720 with the panel open and closed and Special Projects shown, and T58 that the scope does not move or change size when the panel opens. The report gives the measured sizes beside those of the spec.
- T54 shows that no text, tooltip or accessible name on the whole screen tells the modulation of an unverified signal, apart from the six fixed answer labels.
- T45, T47, T48 and T49 press the real buttons for a right answer, one wrong one, two wrong ones, and a wrong one that ends the game.
- T36 shows that a run with the scope moving and the panel opened and closed equals the same run without a scene.
- T39 finds no digit and exactly 25 stand-ins in the layout scene, with the scope on standby and no bars.
- `godot --headless --quit-after 30` starts `scenes/play.tscn` with no script error or warning.
- Both balance blocks are still printed and equal the table at the end of `turn_and_endings.md` R10 (fixed: 5 won, 195 detected; sensible: 90 won, 110 detected).
- The report says whether the screen was also looked at in a window at 1280x720, with the panel open and closed. If no window could be opened, the report says so.
- No file outside the scope is changed.
