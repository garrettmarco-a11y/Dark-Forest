# Order 212: Revise field_manual.md: an entry that explains traces

- Type: spec
- Maker: analyst-1

# Order: Revise field_manual.md: an entry that explains traces

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
`field_manual.md` describes a short entry on traces: what leaves one, what it costs, how long it lasts, how to avoid it and where to see it. Its numbers are read from `scripts/sim/balance.gd`.

Read first: `hub/roadmap.md` Stage 7b; `hub/decisions.md`, "Rules for sectors"; `field_manual.md` R3, R7, R7a, R7b, R8, "What each statement rests on" and "How to test"; `scripts/ui/field_manual.gd`; `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`.

## Scope
- `hub/specs/field_manual.md`

Four other orders revise other specs at the same time. Do not touch their files. `weapons.md` owns the trace rule: refer to it.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **State:** `GameState.sector_traces`, an `Array[Dictionary]`, each entry `{"sector": <id from Ids.SECTORS>, "turn": <int>}`, in the order made. Empty at New Game. Entries are never removed during a run; whether one is live is worked out.
- **Live:** current turn minus the entry's turn is less than `SECTOR_TRACE_TURNS` (5). A trace made on turn T is live on turns T to T+4. Turns left = 5 - (current turn - its turn), so 4 on turn T+1 and 1 on turn T+4.
- **Class:** `SectorTraces` in `scripts/sim/sector_traces.gd` (new, `RefCounted`, static functions only): `live_count(state, sector) -> int`; `detection_on_hit(state) -> int`, what a hit on the signal now on the scope would add for traces, 0 for no signal, a Hunter, an anomaly or a suppressed target; `warm_sectors(state) -> Array[Dictionary]`, one `{"sector", "count", "turns_left"}` for each sector with a live trace, in the order of `Ids.SECTORS`, where `turns_left` is that of the trace that fades next. `weapons.md` owns the rule and this class.
- **Constants** in `scripts/sim/balance.gd`: `SECTOR_TRACE_TURNS` 5, `SECTOR_TRACE_DETECTION` 10. Upgrades and Improved Cloaking do not change the 10.
- **Log line,** only when the amount is above 0: `Strike traced: sector {sector} was still warm. Detection +{amount}.`
- **Facts of a turn:** `TurnFacts.trace_detection` (int, 0 if none) and `TurnFacts.trace_sector` (id, `&""` if none), set by the strike rule on a hit that paid. The amount is the rule's full amount, also if detection was held at 100. `turn_report.md` owns `TurnFacts`.
- **No random draw** anywhere in this.

## What the spec must say
- **The entry:** a heading and two to four short texts, after the section on the galactic map unless there is a better place, with their keys, node names and exact words. They say:
  - a strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter; a miss leaves none;
  - each live trace adds `{SECTOR_TRACE_DETECTION}` detection to the next strike that hits in that sector, and every strike weapon counts alike;
  - a trace lasts `{SECTOR_TRACE_TURNS}` turns, worded so that it is true of the contract's count, in which the turn of the strike is the first of them;
  - a strike on a target that a Quantum Spy has suppressed pays nothing for traces and leaves none;
  - the readout's sector line tells of live traces and what a hit would add, and the map shades warm sectors.
- The exact look of the shading and the exact words of the readout belong to other specs revised at the same time. Describe them by meaning, not by color, strength or quoted text.
- **The numbers:** two new placeholders in R3, shown as they are. `numbers()` grows from nine to eleven keys. No digit and no number word stands in the text, and the sentences stay correct for other values as far as R3 asks.
- Texts already in the manual that the rule makes incomplete or untrue, above all what the Quantum Spy's suppression does (R7) and what the map shows (R7b). Change them only where needed, and list each change with the old and the new words.
- The new count of entries in `templates()` and of labels, the layout in R8, and the measured height of `Page` at 1280x720, 1920x1080 and 2560x1440 in a temporary trial. All six shapes must still be wholly in view when the manual opens at 1280x720.
- "What each statement rests on" gets a row for each new statement.
- New numbered tests, and a table of the existing tests that change, with their new counts.
- The order of building: the texts are built last, after the rule, the map's shading and the readout's line, or the manual would tell of what is not there.
- Choices left open go under "Open questions" with a default.

## Done when
- The acceptance line "The field manual explains traces in a few lines, with its numbers read from `scripts/sim/balance.gd`" is covered by a rule and by numbered tests; a table names which.
- Every statement of the new texts agrees with Stage 7b of the roadmap and with the shared contract.
- The counts of entries, labels and number keys are the same wherever the spec names them.
- The report gives the measured heights and how they were measured. Nothing of the trial is committed.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/field_manual.md` is changed, and the checks in the top-level README pass.
