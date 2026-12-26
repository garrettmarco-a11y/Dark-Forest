# Order 56: Revise signals.md: the readout no longer names the modulation

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/signals.md

## Goal
`hub/specs/signals.md` describes a base readout that shows `Modulation family: unresolved` until the analyzer has verified the signal, as `hub/decisions.md` decides for Stage 2.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, and the whole of `hub/specs/signals.md`.

## Scope
Only `hub/specs/signals.md`. Other orders write the other specs at the same time; do not touch them.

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
- **The example readout** at the top and the text after it: the modulation line is unresolved, and the player finds it with the scope and the analyzer.
- **R12:** the readout is now worked out from four things: the signal, whether its signature is in the archive, the turn's estimate, and whether the analyzer has verified the signal. The value of `modulation_family` is the text `unresolved` or the display name. No other value in the returned readout may hold the modulation in any form, so the interface cannot show it by mistake. Remove the sentence that the modulation is named outright and its reference to the oddities, which no longer list it.
- **R3:** the display name of a signal type is shown only after verification.
- **The automated technosignature index** stays as it is: an estimate, separate from the verified block.
- **Tests:** correct T21, T22, T24 and T25. Add one that reads the readout of a signal of every modulation while unverified, and finds the word `unresolved` and none of the six display names or ids anywhere in the values; one with the flag set, for each of the five; and one for a Hunter, which stays unresolved.
- **Owned by other specs, Differences, Open questions:** add `scope.md` and `analyzer.md`, record the change and cite the decision. The operator note's words stay, and the open question about a scope that does not exist goes.
- Generation, the threat rule, the estimate, every number and the order of rolls are unchanged. Keep all rule and test numbers; add new tests at the end.

## Done when
- No rule, example or test shows a modulation name in the readout of an unverified signal.
- The new test covers every modulation, as the roadmap's first Stage 2 acceptance line asks.
- `grep -n "Stage 2" hub/specs/signals.md` finds nothing that calls the scope or the analyzer future work.
- The diff changes nothing in R4 to R11 or in "Numbers", apart from cross-references.
- No file outside the scope is changed, and the README checks pass.
