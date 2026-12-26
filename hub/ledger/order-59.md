# Order 59: Revise research_and_upgrades.md: a turn taken off the project in progress

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/research_and_upgrades.md

## Goal
`hub/specs/research_and_upgrades.md` defines the one thing outside a new turn that moves research on: a right answer on the frequency analyzer takes one turn off the project in progress, which finishes at once if that was its last turn.

Read first: `hub/decisions.md` ("One resource", last bullet; "The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, the whole of `hub/specs/research_and_upgrades.md`, and `scripts/sim/research.gd`.

## Scope
Only `hub/specs/research_and_upgrades.md`. Other orders write the other specs at the same time; do not touch them.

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
- **R7:** the steps of one advance are the same whether a new turn or a right answer causes it: progress up by 1, and at 3 the project finishes, the next in the queue starts at progress 0, the completion line is logged, and Decode Ghost Signal adds its threat and its line. State both callers and that each call advances by exactly one. The turn that a right answer takes off is not passed on to the next project. With nothing in progress there is no effect, no log line and nothing kept for later.
- A turn taken off that does not finish the project logs nothing. The turns left on the button and the status row show it.
- **When it finishes:** the statements `T` + 3 and `T` + 3n hold only without right answers. Say what one and several right answers on different turns do, and add a short worked example, including the shortest possible time for a project queued on turn `T` when every signal is answered.
- **R1 and R8:** "the research step" still means step 7 of a new turn. Correct the statements that research advances only there and that an upgrade never becomes owned in the middle of a turn. An upgrade finished by a right answer works at once, for the signal still on the scope, so costs and effectiveness change while the player is deciding. With a failed-strike choice pending this cannot happen.
- **R13:** the ghost project can finish by a right answer: the Nemesis line and the threat come at once.
- **Edge cases:** 5, 6, 10, 11, 14 and 15 are read again and corrected where they rely on the turn alone. Add: a project queued and moved on in the same turn; a prerequisite that becomes owned in the middle of a turn, after which the next upgrade can be queued at once.
- **Tests:** add tests for an advance by a right answer at progress 0, 1 and 2, with and without a queue, with nothing in progress, for the ghost project, and for a cost read before and after on the same signal. Tests that call the research step alone stay as they are.
- **"How to test", Differences, Open questions:** bring them up to date. List as an open question whether a turn taken off should be logged; default: no.
- No price, effect, refusal or other number changes. Keep all rule and test numbers; add new tests at the end.

## Done when
- No sentence still says that research advances only when a turn starts, or that an upgrade can never become owned in the middle of a turn, without the exception.
- The Stage 2 acceptance line on a right answer and research has numbered tests, including the project's last turn and no project in progress.
- The worked example gives the turn and progress at each step.
- The diff changes nothing in R2 to R6, R10 and the tree's data, apart from cross-references.
- No file outside the scope is changed, and the README checks pass.
