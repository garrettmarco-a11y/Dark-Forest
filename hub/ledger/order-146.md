# Order 146: Write known_worlds.md: the record, growth, broadcasting, returning, and what the player is shown

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/known_worlds.md (new)

## Goal
A new spec, `hub/specs/known_worlds.md`, owns the rule of Stage 6: which civilizations are remembered, how they develop, broadcast and return, what a return changes, and which values the interface may show. A builder can write the rules from it without a screen.

Read first: Stage 6 in `hub/roadmap.md`; "Worlds that remember" in `hub/decisions.md`; `turn_and_endings.md` R2, R4, R5 and R9; `archive.md` R4 to R6; `weapons.md` R4, R5 and R8 to R13; `signals.md` R2, R4, R11 and R12; `reconnaissance.md` R11 and R13; `scripts/sim/turn.gd`, `strikes.gd`, `archive.gd`, `weapon_math.gd`, `signals.gd`, `signal_data.gd` and `game_state.gd`.

## Scope
Only `hub/specs/known_worlds.md`. Four other orders of this plan run at the same time and revise `turn_and_endings.md` with `hunters.md`; `archive.md`, `weapons.md` and `signals.md`; `main_screen.md` with `console_theme.md`; and `field_manual.md`. Do not touch those files.

## Settled for all five orders
- **Constants** in `scripts/sim/balance.gd`: `KNOWN_WORLD_GROWTH_CHANCE` (0.10), `KNOWN_WORLD_SHOUT_DETECTION` (1), `KNOWN_WORLD_RETURN_CHANCE` (0.20), `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` (1.25).
- **Code:** the rules are in `scripts/sim/known_worlds.gd` (`KnownWorlds`), one record is `scripts/sim/known_world.gd` (`KnownWorld`). The list is `GameState.known_worlds`, in the order added, empty at New Game.
- **A record holds:** its number (1, 2, ...), the signal as it was, `first_turn`, `last_seen_turn`, `stage`, `seen_stage` (the stage at its last return) and `destroyed_turn` (0 while it is not destroyed). The designation is `KW-` and the number with at least two digits.
- **Stages** are the ids `EMERGING`, `DEVELOPING`, `ADVANCED`, shown as `emerging`, `developing`, `advanced`. They have nothing to do with the trait `TECHNOLOGICALLY_ADVANCED` or with the field `stage` of an anomaly.
- **The link:** `SignalData` gets `known_world`, an int: 0 for a new signal, otherwise the number of the record. A Hunter that replaces the signal therefore removes the link by itself.
- **Added** at the end of the action that leaves it alone, with the number of the turn being ended: after taking no action (after the archive step), after Wait It Out, and after an emergency collapse that misses (both before the ending check). Only if the signal is a civilization, not a Hunter, not an anomaly, and `known_world` is 0. No log line. A signal that a Hunter replaces on arrival, or that the emergency teleport leaves behind, is not added.
- **A living threat** is a record whose signal is a threat and that is not destroyed.
- **The turn.** A new step **2a** stands between steps 2 and 3 of `turn_and_endings.md` R4; the other steps keep their numbers. In 2a: first growth, one roll of 0.10 for each living threat that is not yet advanced, in list order, one stage at most; then broadcasting, where each living advanced threat adds 1 to detection, those that became advanced just now included. It happens on every turn, also with a Hunter active. Detection is held to its maximum.
- **Returning** is a case in step 3 between the anomaly and the ordinary signal: no Hunter active, the anomaly roll failed, and there is a living threat. Then one roll of 0.20, and if it succeeds one `randi_range` over the living threats in list order, made also when there is only one.
- **The returning signal** is a new object with the old threat level, phase, source, modulation, distance, traits and truths. It is powerful if it was powerful before or if the world is advanced. `range_error` and `confidence` are rolled anew in that order, then the estimate in step 4. `last_seen_turn` and `seen_stage` are set when it is chosen, even if a Hunter then replaces it in step 9.
- **Order of the new draws:** growth rolls; anomaly chance; return chance; the pick; range error; confidence; estimate; then the rest as before. With no living threat none of the new draws is made.
- **A strike:** the cost of a Relativistic Strike, a Dimensional Collapse and an emergency collapse is multiplied by 1.25 if the world on the scope is developing or advanced. Reconnaissance keeps its cost. A hit of any of them sets `destroyed_turn`. Everything else follows the existing rules.
- **Taking no action on a returning world** logs its usual line, makes neither escalation roll, and moves on.
- **Log lines,** both in the new turn: in step 2a `Known worlds broadcasting: {count}. Detection increased by {amount}.`, with amount = count x 1, also when detection is held at its maximum; in step 3 `Known world {designation} has returned to the scope.` Growth logs nothing.
- **What the interface gets.** For the readout, `KnownWorlds.readout_values(state)`: empty for a new signal, a Hunter and an anomaly; otherwise designation, first turn and the stage's name. For the panel, `KnownWorlds.panel_entries(state)`: for each record the designation, the first turn, a status (`QUIET`, `RETURNED`, `DESTROYED`), the turn of that status, and for `RETURNED` the name of `seen_stage`. A record is `RETURNED` if `last_seen_turn` is above `first_turn`. Neither gives whether a quiet world is a threat, nor a stage that has changed since the world was last seen.

## What the spec must contain
- What the player sees and does, with a short example of a log over several turns.
- One rule for each point above, with its reason where the order matters, and a table of the draws of a turn.
- What a return means for suppression, the analyzer, the intel, the archive and the two counts, each by reference to the spec that owns it.
- What the player can and cannot learn: a list of the values that must never reach the interface.
- The four numbers.
- Edge cases, at least: a world added on turn N that grows and returns on turn N+1; a return on the turn a Hunter arrives; a Hunter on the scope while worlds grow and broadcast; broadcasting that takes detection past 55 or to 100; a choice still pending after an emergency teleport, on a new civilization, a Hunter or an anomaly; a missed strike on a returning world, then Wait It Out; an advanced world that was powerful before; a world destroyed by an emergency collapse; more than 99 worlds; victory while a world is broadcasting; New Game.
- Tests with numbers, all headless and without a scene, in the manner of `archive.md`: how a seed is found for each outcome, the exact draws counted through `rng.state`, statistical tests of the two chances with a fixed seed, and a test that compares the panel's entries of a quiet threat and a quiet harmless world that differ in nothing else.
- A table that maps every acceptance line of Stage 6 to a rule and a test, or to the spec that owns it.
- A list of sentences in specs that nobody revises in this plan and that the new rule makes untrue, if there are any, with the correct reading.
- Open questions with their defaults, among them: a missed emergency collapse adds the world (the roadmap's examples do not name it); a signal lost to a Hunter's arrival or to the teleport is not added; the list tells the player that a spared signal was a civilization; the panel gives the stage at the last return and not the present one.

If a settled point turns out to contradict the roadmap or `hub/decisions.md`, those win: write it their way and say so in the report.

## Done when
- `hub/specs/known_worlds.md` exists and contains every point listed above.
- Names, numbers, texts and the order of draws agree with "Settled for all five orders", or the report names the difference and the reason.
- Every rule has at least one numbered test, and every Stage 6 acceptance line appears in the map.
- The checks in the top-level README pass, with their output in the report.
- No other file is changed.
