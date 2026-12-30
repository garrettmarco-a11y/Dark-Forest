# Order 209: Revise turn_and_endings.md: where traces are kept, the new replay recording and pending balance rows

- Type: spec
- Maker: analyst-1

# Order: Revise turn_and_endings.md: where traces are kept, the new replay recording and pending balance rows

- Type: spec
- Spec: hub/specs/turn_and_endings.md

## Goal
`turn_and_endings.md` covers Stage 7b: the traces in the state of a run, a new recording for the replay test, and result rows of the balance check marked `PENDING`.

Read first: `hub/roadmap.md` Stage 7b; `hub/decisions.md`, "Rules for sectors"; `turn_and_endings.md` R2 to R6, R9, R10 and "How to test"; `tests/stage_5_replay.gd`, `record_stage_5_replay.gd`, `test_stage_5_replay.gd`, `test_full_run.gd`; `scripts/sim/game_state.gd`.

## Scope
- `hub/specs/turn_and_endings.md`
- `hub/specs/known_worlds.md`, `archive.md`, `internal_security.md`, `research_and_upgrades.md`: only sentences that name the Stage 5 replay and would become untrue

Four other orders revise other specs at the same time. Do not touch their files. `weapons.md` owns the trace rule: refer to it and do not restate it.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **State:** `GameState.sector_traces`, an `Array[Dictionary]`, each entry `{"sector": <id from Ids.SECTORS>, "turn": <int>}`, in the order made. Empty at New Game. Entries are never removed during a run; whether one is live is worked out.
- **Live:** current turn minus the entry's turn is less than `SECTOR_TRACE_TURNS` (5). A trace made on turn T is live on turns T to T+4. Turns left = 5 - (current turn - its turn), so 4 on turn T+1 and 1 on turn T+4.
- **Class:** `SectorTraces` in `scripts/sim/sector_traces.gd` (new, `RefCounted`, static functions only): `live_count(state, sector) -> int`; `detection_on_hit(state) -> int`, what a hit on the signal now on the scope would add for traces, 0 for no signal, a Hunter, an anomaly or a suppressed target; `warm_sectors(state) -> Array[Dictionary]`, one `{"sector", "count", "turns_left"}` for each sector with a live trace, in the order of `Ids.SECTORS`, where `turns_left` is that of the trace that fades next. `weapons.md` owns the rule and this class.
- **Constants** in `scripts/sim/balance.gd`: `SECTOR_TRACE_TURNS` 5, `SECTOR_TRACE_DETECTION` 10. Upgrades and Improved Cloaking do not change the 10.
- **Log line,** only when the amount is above 0: `Strike traced: sector {sector} was still warm. Detection +{amount}.`
- **Facts of a turn:** `TurnFacts.trace_detection` (int, 0 if none) and `TurnFacts.trace_sector` (id, `&""` if none), set by the strike rule on a hit that paid. The amount is the rule's full amount, also if detection was held at 100. `turn_report.md` owns `TurnFacts`.
- **No random draw** anywhere in this.

## What the spec must say
- **State and turn.** A row for `sector_traces` in R2; New Game empties it (R3); no step of the turn touches it, and a trace fades only because the turn number grows; what the emergency teleport does to it (nothing). The trace detection comes before the ending check of the same strike, so R6 decides as now. Say plainly what happens when it reaches 100, with and without threats left.
- **The replay.** Detection now differs whenever two strikes share a sector, so the comparison with Stage 5 ends. The spec describes a new recording made with the rules of Stage 7b. What it guards from now on: that later stages do not change play by accident.
  - Files, renamed so that no name speaks of Stage 5: `tests/play_replay.gd`, `tests/record_play_replay.gd`, `tests/test_play_replay.gd`, `tests/fixtures/play_replay.jsonl`. The four old files go.
  - Order of building: the code order for the trace rule removes the old replay files, because their comparison can no longer hold. The next order, a tool order, adds the four new ones and makes the recording from the merged rule. Name what stands in for the replay between the two: T36 and the tests of the rule.
  - Format, plain form, records and comparison stay as they are unless there is a reason. `sector_traces`, `known_worlds` and `struck_worlds` are now part of the recording, and nothing but `log_entries` is left out. The list of changed wordings goes, since the new recording has the present wordings.
  - What the recording must hold: everything the present list requires, and at least one strike that pays for one live trace, one that pays for two or more, and one into a sector whose trace has faded. Try the seeds and the policy in a temporary copy with a draft of the rule, and change the seeds if they do not hold this. Figures that only the merged rule can confirm are marked `PENDING: after order for the new replay recording`.
  - The rules that the recording is not made again to get a failing test to pass, and when a later stage may make a new one: only if the owner's roadmap changes a rule of play.
- **The balance check.** Two Stage 7b rows, fixed and sensible, every figure marked `PENDING: after order for the trace rule`. The policies, seeds and limits do not change, and no number is tuned to restore the old counts. Check that both arguments for why every game ends still hold, since traces only raise detection. Extend the table of which build is compared with which rows, and say how a reviewer checks the rule's order and the later spec order that fills in the rows.
- **Tests.** New or changed numbered tests for all of this, a table of existing tests that change, and a table that maps the Stage 7b acceptance lines this spec owns to tests. Tests of earlier stages that name T73 or T74 are brought into line.
- Choices left open go under "Open questions" with a default.

## Done when
- The acceptance lines of Stage 7b on the state, the replay test, the balance check and the earlier tests are each covered by a rule and a numbered test.
- Every name, number and text of the shared contract that the spec uses appears unchanged.
- No figure of the new balance rows is given as a result; a figure from a draft build, if any, is called one and stands apart from the rows.
- No sentence in the files in scope still says that the present game is compared with Stage 5. The report lists the sentences changed outside `turn_and_endings.md`.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the files in scope are changed, nothing of a trial build is committed, and the checks in the top-level README pass.
