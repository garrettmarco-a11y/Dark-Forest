# Order 208: Revise weapons.md and reconnaissance.md: a successful strike leaves a trace in its sector

- Type: spec
- Maker: analyst-1

# Order: Revise weapons.md and reconnaissance.md: a successful strike leaves a trace in its sector

- Type: spec
- Spec: hub/specs/weapons.md, hub/specs/reconnaissance.md

## Goal
`weapons.md` holds the complete rule of triangulation (Stage 7b), and `reconnaissance.md` says that a strike on a suppressed target neither pays for traces nor leaves one. A builder can build the rule from them without asking.

Read first: `hub/roadmap.md` Stage 7b; `hub/decisions.md`, "Rules for sectors"; `weapons.md` R6, R8 to R13 and R16; `reconnaissance.md` R13; `scripts/sim/strikes.gd`, `game_state.gd`, `signal_data.gd`.

## Scope
- `hub/specs/weapons.md`
- `hub/specs/reconnaissance.md`

Four other orders revise other specs at the same time. Do not touch their files.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **State:** `GameState.sector_traces`, an `Array[Dictionary]`, each entry `{"sector": <id from Ids.SECTORS>, "turn": <int>}`, in the order made. Empty at New Game. Entries are never removed during a run; whether one is live is worked out.
- **Live:** current turn minus the entry's turn is less than `SECTOR_TRACE_TURNS` (5). A trace made on turn T is live on turns T to T+4. Turns left = 5 - (current turn - its turn), so 4 on turn T+1 and 1 on turn T+4.
- **Class:** `SectorTraces` in `scripts/sim/sector_traces.gd` (new, `RefCounted`, static functions only): `live_count(state, sector) -> int`; `detection_on_hit(state) -> int`, what a hit on the signal now on the scope would add for traces, 0 for no signal, a Hunter, an anomaly or a suppressed target; `warm_sectors(state) -> Array[Dictionary]`, one `{"sector", "count", "turns_left"}` for each sector with a live trace, in the order of `Ids.SECTORS`, where `turns_left` is that of the trace that fades next. `weapons.md` owns the rule and this class.
- **Constants** in `scripts/sim/balance.gd`: `SECTOR_TRACE_TURNS` 5, `SECTOR_TRACE_DETECTION` 10. Upgrades and Improved Cloaking do not change the 10.
- **Log line,** only when the amount is above 0: `Strike traced: sector {sector} was still warm. Detection +{amount}.`
- **Facts of a turn:** `TurnFacts.trace_detection` (int, 0 if none) and `TurnFacts.trace_sector` (id, `&""` if none), set by the strike rule on a hit that paid. The amount is the rule's full amount, also if detection was held at 100. `turn_report.md` owns `TurnFacts`.
- **No random draw** anywhere in this.

## What the specs must say
`weapons.md`:
- A new rule for traces: what one is, when it is live, and the functions above with their values at the limits.
- The place in the order of a strike. On a hit against anything but a Hunter, a harmless civilization and a natural source included, and unless the target is suppressed: count the live traces in the target's sector; do what R9 does now; raise detection by the increase of R6; raise it by 10 for each live trace, with the log line; then add the new trace with the current turn. Then the next turn starts as now.
- It holds alike for the Relativistic Strike, the Dimensional Collapse and the emergency collapse. A miss, a refusal, Wait It Out and an emergency collapse that misses neither pay nor leave a trace. A hit on a Hunter does neither.
- The table of rolls in R8 does not change.
- What happens when the traces bring detection to 100, also on the strike that removes the last threat: detection is held at 100 and the endings are checked where and in the order they are now. Refer to `turn_and_endings.md` R6 and do not restate it.
- The sentences that now say no message is shown for detection (R9), and any other sentence the rule makes untrue.
- A worked run of several strikes into one sector and one into another, with turn, live traces, detection added and traces kept.
- The two constants under "Numbers", with a test each; edge cases (north's two ranges of bearing, a returning world, a strike on turn T+4 and on T+5, the emergency teleport between a miss and the emergency collapse).
- Tests with states made by hand and chance fixed, for every statement above, and one that `rng.state` is the same as without traces. A table of the existing tests that the rule breaks and how each changes, found by searching `tests/` for strikes that share a sector.

`reconnaissance.md`:
- R13: a strike that hits a suppressed target also pays no trace detection and leaves no trace. Live traces from earlier strikes stay as they are. The mapping table and the tests are brought into line, with the rule itself only in `weapons.md`.

Choices left open go under "Open questions" with a default. Name there that a trace affects at most the four turns after the strike, and that a hit on a natural source counts.

## Done when
- Every acceptance line of Stage 7b on the trace, its cost, strike weapons, the suppressed strike, random draws and the constants is covered by a rule and by at least one numbered test in `weapons.md`; a table names which.
- Every name, number and text of the shared contract appears unchanged.
- No sentence in either file still contradicts the rule. The report lists the sentences changed.
- The worked run agrees with the rule when worked out by hand.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the two files in scope are changed, and the checks in the top-level README pass.
