# Order 147: Revise turn_and_endings.md for known worlds: the new step, the order of draws, the Stage 5 replay and the balance check

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/turn_and_endings.md, hub/specs/hunters.md (R2 only)

## Goal
`turn_and_endings.md` gives known worlds their place in the state, in the turn and among the random draws, says how a game without sparing is proved to play as in Stage 5, and prepares the balance check for new counts. The endings do not change.

Read first: Stage 6 in `hub/roadmap.md`; "Worlds that remember" in `hub/decisions.md`; `turn_and_endings.md` in full; `hunters.md` R2; `scripts/sim/turn.gd`; `tests/test_turn.gd`, `tests/test_full_run.gd` and `tests/helpers.gd`.

## Scope
`hub/specs/turn_and_endings.md`, and in `hub/specs/hunters.md` only R2. Four other orders of this plan run at the same time: one writes the new `known_worlds.md`, the others revise `archive.md`, `weapons.md` and `signals.md`; `main_screen.md` with `console_theme.md`; and `field_manual.md`. Do not touch those. Refer to `known_worlds.md` for what a known world is and does, and give only the order here.

## Settled for all five orders
- **Constants** in `scripts/sim/balance.gd`: `KNOWN_WORLD_GROWTH_CHANCE` (0.10), `KNOWN_WORLD_SHOUT_DETECTION` (1), `KNOWN_WORLD_RETURN_CHANCE` (0.20), `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` (1.25).
- **Code:** `scripts/sim/known_worlds.gd` (`KnownWorlds`) and `scripts/sim/known_world.gd` (`KnownWorld`). The list is `GameState.known_worlds`, in the order added, empty at New Game. `SignalData.known_world` is 0 for a new signal, otherwise the number of the record.
- **Added** at the end of the action that leaves a civilization alone, with the number of the turn being ended: after taking no action, after Wait It Out, and after an emergency collapse that misses (both before the ending check). Never a Hunter, an anomaly or a world already listed. No log line. A signal that a Hunter replaces on arrival, or that the emergency teleport leaves behind, is not added.
- **A living threat** is a record whose signal is a threat and that is not destroyed.
- **The turn.** A new step **2a** stands between steps 2 and 3 of R4; **the other steps keep their numbers**, because other specs refer to them. In 2a: first growth, one roll of 0.10 for each living threat that is not yet advanced, in list order, one stage at most; then broadcasting, where each living advanced threat adds 1 to detection, those that became advanced just now included. It happens on every turn, also with a Hunter active. Detection is held to its maximum.
- **Returning** is a case in step 3 between the anomaly and the ordinary signal: no Hunter active, the anomaly roll failed, and there is a living threat. Then one roll of 0.20, and if it succeeds one `randi_range` over the living threats in list order, made also when there is only one. The world's signal comes back with a new range error and confidence, rolled in that order. The estimate follows in step 4 as for any signal. It is recorded as seen when it is chosen, even if a Hunter replaces it in step 9.
- **Order of the new draws:** growth rolls; anomaly chance; return chance; the pick; range error; confidence; estimate; then the rest as before. With no living threat none of the new draws is made.
- **Log lines,** both in the new turn: in step 2a `Known worlds broadcasting: {count}. Detection increased by {amount}.`; in step 3 `Known world {designation} has returned to the scope.` Growth logs nothing.

## What to revise
- **R2:** a row for the known worlds. **R3:** New Game empties the list.
- **R4:** step 2a, the new case in step 3, the table of rolls, the table of log lines, and "What follows from the order". Say what broadcasting before step 9 means: it can take detection to 55 on the turn a Hunter may arrive. Say that a turn with a Hunter now makes growth rolls too, if there are living threats.
- In the table of rolls keep the present row numbers and give the new rows letters, so that references to "roll 4" stay right.
- **R5:** which actions add a world and which can destroy one, by reference. The delay after a strike: broadcasting in the turn after the last threat fell, and the ending check that follows. Correct every sentence that lists what raises detection in a turn.
- **R6:** unchanged. Say that a victory comes with no threats remaining, even while a known world is broadcasting.
- **R9:** the replay test. A game in which no civilization is spared plays exactly as in Stage 5. State how the recording is made from the build before the rules change (which seeds, which policy that strikes every civilization and how it affords that, which values of each turn, where the file goes and in which format), how the test replays it, and which fields are left out because they are new. The policy must never spare a civilization, a missed emergency collapse included; seeds in which that happens are not used. The recording must cover an anomaly, a Hunter, a miss with an emergency collapse that hits, and an ending.
- **R10:** the two policies stay as they are. Check both arguments for the limits of 100 and 300 turns against the new rule and correct them where needed; a returning world costs up to 1.25 times as much. In the table of results keep the Stage 5 rows with that label, and add rows for Stage 6 marked as to be filled in by the order that builds the rules. Say that those counts may differ, that no number is tuned to restore the old ones, and how a reviewer checks the new ones.
- Numbers, edge cases, tests and open questions, wherever the change reaches. New tests get new numbers. List the existing tests that must change, with the reason.
- **`hunters.md` R2:** its short version of the order agrees with R4 again. Its own step numbers stay.

If a settled point contradicts the roadmap or `hub/decisions.md`, those win: write it their way and say so in the report.

## Done when
- Steps 1 to 12 of R4 have the same numbers and meaning as before, and step 2a and the new case in step 3 stand in their places.
- The table of rolls gives every draw of a turn in order with its condition, and says that no new draw is made without a living threat.
- The replay test is described so completely that a builder has to decide nothing about the recording.
- R10 has the Stage 5 rows unchanged and labelled, and a marked place for the Stage 6 counts.
- `hunters.md` differs from the base branch in R2 only.
- The checks in the top-level README pass, with their output in the report.
- No other file is changed.
