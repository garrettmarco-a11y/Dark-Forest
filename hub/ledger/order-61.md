# Order 61: Bring anomalies.md, hunters.md and weapons.md into line with Stage 2

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/anomalies.md, hub/specs/hunters.md, hub/specs/weapons.md

## Goal
The three specs that touch the scope or the analyzer only in passing agree with `hub/decisions.md`. This is one small, consistent correction across three files, not a rewrite.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, and the three specs.

## Scope
Only `hub/specs/anomalies.md`, `hub/specs/hunters.md` and `hub/specs/weapons.md`. Other orders write the other specs at the same time; do not touch them. `archive.md` and `internal_security.md` are not part of this order; if one of them contradicts the contract below, name the place in the report.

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
Read each file in full; the places below are the known ones, not a complete list.
- **anomalies.md:** R4 says that phase, source, signal type and distance are for the scope. An anomaly shows the scope's standby (`scope.md`), so these fields are generated, with the same rolls, and not shown. Keep them. R6: the analyzer is closed while an anomaly waits, refused with `ANOMALY_WAITING`. It is no longer marked as Stage 2.
- **hunters.md:** a Hunter's scope has the red alert theme with the shape of its own modulation, unchanged from turn to turn. The analyzer is closed on a Hunter for as long as it is on the scope, so its modulation line always says `unresolved`. When a Hunter arrives on an anomaly's turn, the scope shows the Hunter and the analyzer is refused with `ANOMALY_WAITING`; add both to the table in R4. A Hunter that arrives replaces a signal at the start of the turn, before the player can have used the analyzer on it.
- **weapons.md:** R11, edge case 11 and Difference 8 say that an upgrade becomes owned only in the research step of a new turn. Correct this: a right answer can also finish a project, though never while the failed-strike choice is pending, so the conclusions there still hold. Add that cost and effectiveness against the signal on the scope can change in the middle of a turn in this way, and that the analyzer is closed while the choice is pending.
- Check the log lines of a strike: they are shown only after the strike is resolved. A strike that misses must not tell the modulation, the origin or whether the signal is a civilization. If a line does, do not change it; file it under Open questions.
- Add or correct tests only where a rule above has none: the analyzer refused in each of these cases, with nothing changed and nothing logged.

Change no other rule and no number, and keep all rule and test numbers; add new tests at the end.

## Done when
- `grep -n "Stage 2"` over the three files finds no line that calls the scope or the analyzer future work.
- Each statement in the three files about when an upgrade becomes owned agrees with the contract. The report lists the lines changed.
- The table in `hunters.md` R4 and the one in `anomalies.md` R6 both have a row for the analyzer.
- The diff changes no number, no roll and no message of the game.
- No file outside the scope is changed, and the README checks pass.
