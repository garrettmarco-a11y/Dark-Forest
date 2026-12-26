# Order 57: Revise reconnaissance.md: the probe tells the threat, the spy the threat and the traits

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/reconnaissance.md

## Goal
`hub/specs/reconnaissance.md` describes what each weapon reveals after the owner's change of 2026-12-26: the Stealth Probe the threat profile, the Quantum Spy the threat profile and the traits, and neither the origin, the modulation or the technosignature.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout", "The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, and the whole of `hub/specs/reconnaissance.md`.

## Scope
Only `hub/specs/reconnaissance.md`. Other orders write the other specs at the same time; do not touch them.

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
- **R10, the blocks.** The probe's block is its heading, `Threat profile: {HOSTILE indicators | no hostile indicators}`, and, only while the spy is `UNUSED`, `Observed traits: unknown — Quantum Spy recommended`. The spy's block is its heading, the threat profile and `Observed traits: {traits}`. The threat profile's words do not change. Both blocks are shown when both succeeded, the probe's first.
- **The values returned:** remove the origin, the modulation, `is_civilization` and the technosignature from both. The probe's values must not contain the traits in any form. State the exact keys of each block.
- **R9, the log.** The success lines now say `Technosignature verified` or `No technosignature`, which neither weapon may reveal. Replace them with lines that tell only what the weapon learned: for the probe `Intel confirm: Threat profile: {threat profile}`; for the spy the same line, then `Observed traits: {traits}`, with `none observed` when there are none. The same lines are logged for a civilization and for a natural source, so that their number and wording tell nothing more. The failure, refusal and Hunter lines are unchanged.
- **All examples:** the player's section and the exact texts for the three targets, for probe only, spy only and both.
- **With the analyzer:** the verified block comes before these blocks. Using a weapon does not change the analyzer's state, and using the analyzer does not change the weapons' states.
- **Edge case 7** says that an upgrade cannot become owned between two uses on one signal. It now can, by a right answer on the analyzer. The rule that each use reads the upgrades owned at that moment stays; correct the edge case and give it a test.
- **Tests:** correct every one that reads a block or a success line. Add one that uses each weapon with success on a signal of each modulation and finds no origin, modulation or technosignature in the values, the block or the new log lines.
- **The table that maps the decision to rules**, Differences and Open questions: bring them up to date. Note that a natural source that is `AGGRESSIVE` shows that trait with `no hostile indicators`, from which the player can conclude something; default: keep it, as now.
- Cost, effectiveness, detection, rolls and their order, the once-per-signal rule, cataloguing and Hunters are unchanged. Keep all rule and test numbers; add new tests at the end.

## Done when
- `grep -nE "Origin verified|Verified modulation|Technosignature" hub/specs/reconnaissance.md` finds only lines that refer to the analyzer's block, or that record the change or test for absence. The report lists what is left.
- Every combination of the probe and spy states has an exact expected text for the three example targets.
- The diff changes nothing in R4, R5, R7, R8 and R12, apart from cross-references and corrected wording about what was learned.
- The acceptance line on the probe and the spy in Stage 2 has numbered tests.
- No file outside the scope is changed, and the README checks pass.
