# Order 58: Revise turn_and_endings.md for the analyzer

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/turn_and_endings.md

## Goal
`hub/specs/turn_and_endings.md` holds the analyzer's state, resets it each turn, gives its action a place among the others, and lets a wrong answer end the game.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, the whole of `hub/specs/turn_and_endings.md`, `_on_decipher_guess` and `next_turn` in `reference/darkforest.py`, and `tests/test_sources.gd`.

## Scope
Only `hub/specs/turn_and_endings.md`. Other orders write the other specs at the same time; do not touch them.

## Shared contract (the same in all eight spec orders of this round)
- **Who owns what.** `scope.md`: trace, themes, drawing inside the scope. `analyzer.md`: spectrum, answers, rewards, refusals, the verified block. `signals.md`: the base readout. `reconnaissance.md`: probe and spy intel. `research_and_upgrades.md`: taking a turn off a project. `turn_and_endings.md`: state, reset, ending check. `main_screen.md`: where things sit and when they are shown.
- **State fields**, reset by New Game and in step 2 of every turn: `analyzer_attempts_left` (int, starts at `DECIPHER_ATTEMPTS_PER_SIGNAL`, 2) and `analyzer_verified` (bool, starts false). Whether the panel is open is interface state, not game state. Opening or closing it changes nothing in the game and logs nothing.
- **One rules action:** submit an answer, which is a signal type id. Refusal ids, tested in this order: `GAME_OVER`, `NO_SIGNAL`, `CHOICE_PENDING`, `ANOMALY_WAITING`, `HUNTER`, `ALREADY_VERIFIED`, `NO_ATTEMPTS_LEFT`, `UNKNOWN_ANSWER`. A refusal logs nothing and changes nothing. The action returns `PLAYER_ACTS`, or `GAME_OVER` if it ended the game. It never starts a turn.
- **Base readout:** `Modulation family: unresolved` until `analyzer_verified` is true, then the signal type's display name. A Hunter's is always unresolved.
- **Verified block:** heading `── DECIPHERED INTELLIGENCE ──`, then `Verified modulation: {display name}`, then `Technosignature: CONFIRMED — artificial origin` or `Technosignature: NOT DETECTED — natural`. It comes after the base readout and before the probe and spy blocks.
- **Right answer:** log `Decipher success. Pattern matches {display name}.`; for a civilization also `Verified technosignature — artificial origin confirmed.`; then one turn comes off the project in progress, whose own lines follow if it finishes.
- **Wrong answer:** one attempt fewer; detection +10 (`DECIPHER_FAIL_DETECTION`), at most 100, reduced by no upgrade; log `Decipher mismatch — spectrogram does not fit that class. +10 detection.`; after the second also `Analyzer exhausted on this signature.`; then the ending check of `turn_and_endings.md` R6, directly.
- **An upgrade can now become owned in the middle of a turn**, by a right answer. This cannot happen while a failed-strike choice is pending, because the analyzer is closed then.
- **None of the game's random draws are used.** The spectrum uses a generator of its own, made in `scripts/sim/analyzer.gd`, seeded by plain arithmetic from the signal's values and the attempt number. The scope uses a seed worked out the same way and needs no generator.
- **Files the code will use:** `scripts/sim/analyzer.gd`, `scripts/ui/scope_trace.gd` (trace maths and themes, no drawing), and scope and analyzer views in `scripts/ui/`.

## What to write
- **R2:** two rows for the new fields, and no more text that leaves the analyzer out.
- **R3 and R4 step 2:** both fields go back to their start values at New Game and at the start of every turn, also with a Hunter or an anomaly on the scope. No step of the turn makes a new roll, so the table of rolls does not change.
- **R4, what follows from the order:** the statement that an upgrade can never become owned in the middle of a turn is no longer true. Say when it now can, and that the case of a pending failed-strike choice still holds.
- **R5:** two rows, a right answer (does not end the turn, no direct check) and a wrong answer (does not end the turn, direct check: yes). Say that a wrong answer that brings detection to 100 ends the game as Detected on the same turn, with no new turn started. If detection was already at 100 from reconnaissance, a wrong answer ends the game too. Adjust the passage on actions that bring detection to 100 without ending the game.
- **R5 and the ghost project:** a right answer can finish Decode Ghost Signal in the middle of a turn. Threats remaining then rise by 1 at once, before any later check.
- **R9:** the one exception to a single generator. `scripts/sim/analyzer.gd`, and no other file under `scripts/sim/`, may make and seed a `RandomNumberGenerator` of its own, which never reads or changes the game's. Say how the source check in `tests/test_sources.gd` must allow exactly that file and those calls and still find the same calls elsewhere, and any other forbidden call in that file.
- **R10:** neither policy uses the analyzer, and both blocks are still printed. The results for the fixed seeds must be the same as before Stage 2.
- **Index of constants:** `DECIPHER_ATTEMPTS_PER_SIGNAL` and `DECIPHER_FAIL_DETECTION` are now used, by `analyzer.md`. Correct the count of unused entries.
- **Tests:** extend T1, T2, T10, T13 and T27 where they list the state or the actions. Add tests for the reset on each kind of turn, for the ending by a wrong answer at detection 89.9, 90 and 100, and for the source-check exception with good and bad samples.
- **Differences and Open questions:** the entry that leaves the analyzer out goes.
- Keep all rule and test numbers; add new tests at the end. Change no number of the game.

## Done when
- `grep -n "until Stage 2" hub/specs/turn_and_endings.md` finds nothing.
- R2, R3, R4 step 2 and the snapshot tests all name both new fields.
- R5 has a row for a right and for a wrong answer, each with a definite answer in both columns.
- R9 names the one file that is exempt, and a numbered test covers the exemption.
- No rule or edge case still says that an upgrade can never become owned in the middle of a turn.
- No file outside the scope is changed, and the README checks pass.
