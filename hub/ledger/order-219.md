# Order 219: Show live traces in the readout's sector line and their cost in the turn report

- Type: code
- Maker: builder-1

# Order: Show live traces in the readout's sector line and their cost in the turn report

- Type: code
- Spec: hub/specs/main_screen.md (R1, R4, R10, "Sizes"), hub/specs/turn_report.md (R3 to R5)

## Goal
Before a strike, the readout's sector line says how many live traces the signal's sector has and what a hit would add for them. After a strike that paid for traces, the turn report gives that detection a line of its own.

The trace rule is merged (order 214): `SectorTraces.live_count`, `SectorTraces.detection_on_hit`, `TurnFacts.trace_detection`, `TurnFacts.trace_sector` and the log line `Strike traced: ...`. Use them as they are.

## What to build
**The sector line** (`main_screen.md` R1 and R4):
- `_trace_values(state, readout)` in `scripts/ui/signal_view.gd` asks the rules for `live_traces` and `detection_on_hit` at each redraw.
- `signal_bbcode` in `scripts/ui/readout_format.gd` gets a last parameter `trace_values := {}` and puts the two numbers into the text: `Sector: NE · 2 live traces (+20 detection on a hit)`, and `1 live trace` for one. Without live traces the line stays `Sector: NE`.
- On a suppressed target the count stays and the amount is `+0`. A Hunter's line never names traces. An anomaly has no sector line.

**The turn report** (`turn_report.md` R4):
- In `scripts/ui/turn_report_format.gd`, directly under `Detection`, the line `of which sector traces ({sector}): +{n}%`, only if `trace_detection` is above 0. The `Detection` line stays the whole change.

**The log** needs nothing built. T130 of `main_screen.md` checks that the rule's line is shown.

## Tests
- `main_screen.md` T126 to T132.
- `turn_report.md` T20 to T27, and T17 and T19 as they read now.
- The existing tests listed under "These change in Stage 7b" in `main_screen.md` and under "Tests that exist already and change in Stage 7b" in `turn_report.md`, changed only as those tables say. T121, T122 and T125 of `main_screen.md` stay as they are.
- `turn_report.md` T18 names the replay test of `turn_and_endings.md` R9. Another order builds that test at the same time. If it is not in this branch, say so in the report and do not build it.

## Scope
- `scripts/ui/signal_view.gd`, `scripts/ui/readout_format.gd`, `scripts/ui/turn_report_format.gd`
- `scripts/ui/turn_report.gd` and `scenes/main_screen.tscn`, only if the fifth line of changes does not fit without it
- `tests/test_main_sector_line.gd`, `tests/test_readout_format.gd`, `tests/test_signal_view.gd`, `tests/test_turn_report.gd`, `tests/test_turn_report_in_play.gd`, `tests/test_turn_report_panel.gd`, and new test files whose names begin with `tests/test_main_sector` or `tests/test_turn_report`, with their `.uid` files

No other file. Other orders change the galactic map and the replay test at the same time. If a test outside this list fails because of the change, name it in the report and do not change it.

## Done when
- The tests above exist and pass, and the checks in the top-level README pass. Their output is in the report.
- At 1280x720 the longest sector line, with four live traces, is on one line of the screen beside the scroll bar (T131), and the report panel with five lines of changes overlaps neither `ActionsPanel` nor `Readout` (T17).
- Of `main_screen.gd`, `play_screen.gd`, `signal_view.gd` and `readout_format.gd` only `signal_view.gd` names `SectorTraces`, and none names `sector_traces`, a `SECTOR_TRACE` constant or `warm_sectors` (T132).
- Nothing under `scripts/sim/` is changed.
- Both blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
