# Order 211: Revise main_screen.md and turn_report.md: live traces in the sector line and in the turn report

- Type: spec
- Maker: analyst-1

# Order: Revise main_screen.md and turn_report.md: live traces in the sector line and in the turn report

- Type: spec
- Spec: hub/specs/main_screen.md, hub/specs/turn_report.md

## Goal
The specs say how the readout's sector line tells of live traces before a strike, and how the turn report tells what they cost after it.

Read first: `hub/roadmap.md` Stage 7b; `hub/decisions.md`, "Rules for sectors"; `main_screen.md` R1, R4, "Sizes" and R10; `turn_report.md` in full; `signals.md` R12; `scripts/ui/readout_format.gd`, `signal_view.gd`, `turn_report_format.gd`; `scripts/sim/turn_facts.gd`, `strikes.gd`, `game.gd`; `tests/test_main_sector_line.gd`, `tests/test_turn_report.gd`.

## Scope
- `hub/specs/main_screen.md`
- `hub/specs/turn_report.md`
- `hub/specs/signals.md`: only a sentence at R12 that the play screen adds to the sector line, with a reference to `main_screen.md` R4, and sentences that name the Stage 5 replay and would become untrue

Four other orders revise other specs at the same time. Do not touch their files. `weapons.md` owns the trace rule: refer to it and do not restate it.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **State:** `GameState.sector_traces`, an `Array[Dictionary]`, each entry `{"sector": <id from Ids.SECTORS>, "turn": <int>}`, in the order made. Empty at New Game. Entries are never removed during a run; whether one is live is worked out.
- **Live:** current turn minus the entry's turn is less than `SECTOR_TRACE_TURNS` (5). A trace made on turn T is live on turns T to T+4. Turns left = 5 - (current turn - its turn), so 4 on turn T+1 and 1 on turn T+4.
- **Class:** `SectorTraces` in `scripts/sim/sector_traces.gd` (new, `RefCounted`, static functions only): `live_count(state, sector) -> int`; `detection_on_hit(state) -> int`, what a hit on the signal now on the scope would add for traces, 0 for no signal, a Hunter, an anomaly or a suppressed target; `warm_sectors(state) -> Array[Dictionary]`, one `{"sector", "count", "turns_left"}` for each sector with a live trace, in the order of `Ids.SECTORS`, where `turns_left` is that of the trace that fades next. `weapons.md` owns the rule and this class.
- **Constants** in `scripts/sim/balance.gd`: `SECTOR_TRACE_TURNS` 5, `SECTOR_TRACE_DETECTION` 10. Upgrades and Improved Cloaking do not change the 10.
- **Log line,** only when the amount is above 0: `Strike traced: sector {sector} was still warm. Detection +{amount}.`
- **Facts of a turn:** `TurnFacts.trace_detection` (int, 0 if none) and `TurnFacts.trace_sector` (id, `&""` if none), set by the strike rule on a hit that paid. The amount is the rule's full amount, also if detection was held at 100. `turn_report.md` owns `TurnFacts`.
- **No random draw** anywhere in this.

## What the specs must say
`main_screen.md`:
- **The sector line** (R4). Without live traces in the signal's sector it is as now, `Sector: NE`. With them: `Sector: NE · 2 live traces (+20 detection on a hit)`, and for one `1 live trace`. The count comes from `SectorTraces.live_count`, the amount from `SectorTraces.detection_on_hit`.
- On a suppressed target the count stays and the amount is `+0`, so the player sees what the Quantum Spy has done. The line changes at once when the spy succeeds. It does not change after a miss.
- A Hunter's line stays `Sector: NE` without traces, since a strike on it neither pays nor leaves one. An anomaly has no sector line.
- Which script asks the rules for the two values, within the boundary of R1: the view works nothing out, and the screen still calls neither `bearing()` nor `sector()`. Name the function that supplies the values and its keys.
- **It must stay on one line.** A returning world already fills the readout at 1280x720 with 3 pixels to spare. Measure the longest text (two-letter sector, 4 traces, `+40`) with the shared theme beside the scroll bar at 1280x720. If it wraps, shorten the words and name the change in the report.
- The new line in the event log comes from the rule and needs nothing of the screen; say so, with a test that it is shown.
- Edge cases, numbered tests, and a table of the existing tests that change.

`turn_report.md`:
- The two new fields of `TurnFacts` in R3, with who sets them and when. They are 0 and `&""` for every other outcome.
- **A line of its own** in R4, directly under `Detection`, only if `trace_detection` is above 0: `of which sector traces ({sector}): +{n}%`. The `Detection` line stays the whole change between the two numbers the player has seen; the new line names the traces' part of it, apart from the strike's own. Give an example with both, such as `Detection: +30%` and `of which sector traces (NE): +20%`.
- Nothing lowers detection in play, and at 100 the run ends without a report, so the part is never larger than the whole. Confirm this from the rules. If there is a case where it is not so, say what is shown.
- The panel's size: measure the new line's width and the panel's height with five lines of changes at 1280x720, and bring the figures of R5 up to date. The panel still overlaps nothing it may not.
- T18 and any other sentence that names `tests/test_stage_5_replay.gd`: a parallel order replaces that test with `tests/test_play_replay.gd`, whose recording is made after the trace rule. Refer to it as the replay test of `turn_and_endings.md` R9.
- New numbered tests with chance fixed: a hit in a cold sector, with one and with two live traces, on a suppressed target, by the emergency collapse after a miss, and a miss that is waited out.

Choices left open go under "Open questions" with a default.

## Done when
- The acceptance lines of Stage 7b on the readout and on the turn report and the log are each covered by a rule and a numbered test; a table in each file names which.
- Every name, number and text of the shared contract that the specs use appears unchanged.
- The report gives the measured widths and heights and how they were measured. Nothing of the trial is committed.
- `signals.md` is changed only as the scope allows.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the three files in scope are changed, and the checks in the top-level README pass.
