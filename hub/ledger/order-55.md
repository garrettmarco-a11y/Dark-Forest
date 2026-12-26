# Order 55: Spec: the frequency analyzer

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/analyzer.md (new)

## Goal
A builder can write the analyzer's rules from this spec alone: the spectrum, the answers, the reward, the penalty, when it is closed, and the values the panel shows.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, all of `reference/decipher_minigame.py`, and in `reference/darkforest.py`: `_can_decipher`, `_decipher_seed`, `_open_decipher`, `_build_decipher_intel`, `_format_signal_readout`, `_on_decipher_guess`. Also `hub/specs/signals.md`, `hub/specs/research_and_upgrades.md` (R7, R13) and `hub/specs/turn_and_endings.md` (R5, R6, R9).

## Scope
Only `hub/specs/analyzer.md`. Other orders write the other specs at the same time; do not touch them.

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
- **Profiles and answers:** the six profiles of ten bands as a table, and the six answers in the prototype's order with ids and button labels (`Natural noise`, `Simple pulse`, `Complex beat`, `Stepped math`, `Broadcast`, `Echo decay`).
- **Noise:** A = 12 + (distance x 3) / 10, rounded down. Table for distances 1, 10, 50, 99 and 100, with 12 and 42 at the ends.
- **The spectrum**, step by step: seed, ten whole-number draws from -A to A in band order, hold between 5 and 100, divide by the largest. It is the same each time it is asked for, and the second attempt gives a fresh draw. Asking changes nothing.
- **The seed:** a definite formula in integer arithmetic from the signal's own values and the attempt number, with a worked example. It never uses `hash`. Check in Godot 4.8 that neighbouring seeds do not give visibly related draws, and that both attempts differ over a large sample; report the result.
- **Submitting an answer:** the refusals, then the exact order of a right and of a wrong answer, log lines included. A wrong answer at detection 90 or more ends the game as Detected in the same call. A right answer makes no ending check and gives no resources. Neither catalogues the signature.
- **What the rules return for the interface:** whether the analyzer is open to use and why not, attempts left, the ten band values, the six answers, and the verified block as plain values (`heading`, `modulation`, `is_civilization`, `technosignature`), empty until verified. The interface must be able to show all of this without receiving the true modulation before it is verified.
- **When it is closed:** every case in the decision, and a Hunter that arrives on an anomaly's turn. Each new turn opens it again for an ordinary signal.
- **Reader for the accuracy test:** picks, among all six profiles each divided by its own largest value, the one with the smallest sum of squared differences from the spectrum. 2,000 signals at each of distance 1, 50 and 100, how they are made, and the fixed seed. The test prints the three shares and asserts only that the share at distance 1 is at least 99% and the share at 100 is below it. Run it in a throwaway script and put the measured shares in the spec as orientation.
- **Edge cases:** the last project turn finishing at once; Decode Ghost Signal finishing this way; the same signature arriving twice; using the analyzer before and after the probe or spy; answering after the panel was closed and opened again, which keeps the attempts and the spectrum.
- **Tests** for each rule and each refusal, including a snapshot and `rng.state` comparison that shows the game's generator is untouched.
- **Open questions**, each with a default. Include: `Echo decay` is never the right answer, since only the ghost signal has it. Default: keep six answers, as the roadmap asks.

## Done when
- `hub/specs/analyzer.md` exists, with what the player sees, numbered rules, numbers, edge cases, numbered tests, differences from the prototype and open questions.
- The contract's field names, refusal ids, order and log lines appear exactly as given.
- The spec gives a worked spectrum: one signal, its seed, its ten draws from Godot 4.8 and the ten results, for both attempts.
- The measured shares at distances 1, 50 and 100 are in the spec, and the report says how they were measured. If Godot could not be run, the report says so.
- Every Stage 2 acceptance line about the spectrum, noise, answers and closing has a numbered test.
- No file outside the scope is changed, and the README checks pass.
