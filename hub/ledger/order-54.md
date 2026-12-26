# Order 54: Spec: the scope, its trace and its themes

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/scope.md (new)

## Goal
A builder can write the trace maths, the themes and the drawing of the animated scope from this spec alone. The scope shows the modulation by shape and the Doppler phase by colour.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer"), Stage 2 in `hub/roadmap.md`, all of `reference/scope_widget.py`, `_refresh_scope` in `reference/darkforest.py`, `hub/specs/signals.md` (R2 to R4, R9), `hub/specs/anomalies.md` (R4) and `hub/specs/hunters.md` (R4, R6).

## Scope
Only `hub/specs/scope.md`. Other orders write the other specs at the same time; do not touch them.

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
- **Trace height** as a pure function of modulation, phase, seed, position (0 to 1) and time: the exact formula of `_wave_y` and `_noise` for all six modulations, with the frequency factor of each phase, the clamps, and which terms use the seed. Say how GDScript must handle remainders of negative numbers, because red shift scrolls backwards. Check it in Godot or by calculation.
- **The seed:** a definite formula in integer arithmetic from the signal's own values, its range, and that it is the same at each redraw. For a Hunter it stays the same every turn. It never uses `hash`.
- **Themes:** a table for the four phases, the Hunter alert and standby: trace colour, wash, label, scroll speed. The trace colour is the theme's accent colour (255, 70, 70 for the Hunter), and the prototype's colours by modulation are not used. Give label text exactly as in the prototype. It spells one label `RECEEDING`; keep that and list it under Open questions.
- **Scroll:** convert the prototype's step per 33 ms tick into a speed per second, so the look does not depend on the frame rate. The Hunter uses its phase's speed times 1.35. Say which direction the formula really moves the trace, as the prototype's comment may not match it.
- **What is on the scope:** an ordinary signal has its phase's theme. A Hunter has the alert theme and keeps the shape of its own modulation. On an anomaly's turn when a Hunter arrives, the Hunter is shown. An anomaly or no signal shows standby: no trace, `— STANDBY —`, `Awaiting signal…`. So the `ANOMALOUS` theme and the echo shape do not occur in play now; the functions still give them and tests cover them.
- **Drawing:** wash, grid, label, trace with glow, and range rail with its marker, limits, colours and texts, all placed relative to the scope's size. It must work at every height from 100 pixels up. In standby the rail has no marker and no distance. The rail's marker may depend on distance; nothing may depend on modulation except the trace's shape.
- Animation belongs to the interface, never changes the game, and stops when the game is over.
- Numbers: every constant, with a proposed name and where it lives.
- **Tests:** at least three fixed values (tolerance 0.0001) for each of the six shapes, worked out by running the prototype's formula; that the six differ from one another; the theme for every phase with every modulation; the same seed and result on repeated calls; all heights within -1 to 1; `rng.state` of the game unchanged. Then a list for a person: can the shapes be told apart, does it read well at 1280x720.
- Open questions, each with a default. Include whether the scope should have a key to the shapes. Default: no, since the prototype's key works by colour.

## Done when
- `hub/specs/scope.md` exists, with what the player sees, numbered rules, numbers, edge cases, numbered tests, differences from the prototype and open questions.
- Each of the six shapes has a formula and at least three expected values, and the report says how the values were computed.
- The theme table has six rows (four phases, Hunter, standby), and no rule makes a colour depend on the modulation.
- The seed formula names its inputs and gives one worked example with its result.
- Every Stage 2 acceptance line about the scope has a numbered test.
- No file outside the scope is changed, and the README checks pass.
