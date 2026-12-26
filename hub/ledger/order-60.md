# Order 60: Revise main_screen.md: the scope, the analyzer button and the analyzer panel

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/main_screen.md

## Goal
`hub/specs/main_screen.md` says where the scope, the `Open Frequency Analyzer` button and the analyzer panel sit, when each is shown, and what each press does, on a screen that still fits in 1280x720.

Read first: `hub/decisions.md` ("The scope and the frequency analyzer", "Reconnaissance and the intel readout"), Stage 2 in `hub/roadmap.md`, the whole of `hub/specs/main_screen.md`, `create_signal_display`, `_update_ui` and `_open_decipher` in `reference/darkforest.py`, `SpectrumDisplay` and `DecipherPanel` in `reference/decipher_minigame.py`, and the size of the scope in `reference/scope_widget.py`.

## Scope
Only `hub/specs/main_screen.md`. Other orders write the other specs at the same time; do not touch them.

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
- **Tree of regions:** in `SignalPanel`, the scope at the top, the button, and the analyzer panel with a title, the attempts line, the ten bars, six answer buttons and `Close Analyzer`. Name every node.
- **Sizes.** Height is scarce: at 1280x720 the readout has 165 pixels now. Suggested default: the button sits in the title's row, and the open analyzer panel takes the readout's place while the scope stays visible above it. The scope is at least 100 high and gets a share of any extra height. The readout may scroll. Try the layout in a throwaway copy of the scene in Godot 4.8 with the longest labels, Special Projects shown and the panel open and closed; do not commit it. Put the measured sizes of scope, readout and panel in "Sizes". If the default does not work, choose another arrangement that keeps the scope at the top of the Signal Analysis panel, and say why.
- **The button:** label `Open Frequency Analyzer`, shown exactly when the rules would accept an answer, and what happens to it while the panel is open. It needs no tooltip.
- **The panel:** title `Frequency Analysis — match the peak pattern`; `Attempts remaining: {n} · Wrong match raises detection`; the ten bars from the band values, with the prototype's minimum bar height, colours by level and `low Hz` and `high Hz`; the six answers in the order and words of `analyzer.md`, all in the same style with no colour of their own. A press submits. After a first wrong answer the panel stays open with the new spectrum. It closes after a right answer, after the second wrong one, on a new turn, at New Game, at an ending, and whenever the analyzer is closed by its rules. Closing and opening it by hand keeps the attempts and the spectrum.
- **R1, R2, R4:** what the screen reads and calls now; the base readout with the unresolved line; the verified block before the probe and spy blocks, with its BBCode colours; the new probe and spy blocks, whose threat profile is coloured in both; scrolling to the verified block when it appears. A redraw stays free of chance and leaves the game unchanged; the open panel and the scope's scroll position are the only things the interface keeps, and a new signal resets both.
- **The scope on this screen:** what it is given for an ordinary signal, a Hunter, an anomaly and a finished game, by `scope.md`. Its animation is the only thing that moves without a press, and never calls the rules. Tests must be able to redraw and to step or stop the animation.
- **R5, R6 and R12:** an upgrade that becomes owned in the middle of a turn changes costs in the same redraw. Add the analyzer's controls to the table of modes; the other buttons stay usable while the panel is open.
- **R13:** the layout scene alone still has no digit and no sample values. The attempts line and any other new label that a redraw sets get a stand-in; correct the count of 24. The bars and the scope are empty or on standby.
- **Tests:** correct those that read the readout or intel (T6, T7, T11), sizes (T3), modes (T34), repeated redraws (T35), pressing by policy (T36, T37) and the layout scene (T39, T40). Add tests for opening, closing, a right answer, one and two wrong ones, an ending by a wrong answer, a new signal while the panel is open, and that no text or tooltip on the whole screen names the modulation of an unverified signal, apart from the six fixed answer labels, which are the same for every signal.
- **The check by a person:** add the owner's four questions from the roadmap.
- **Differences and Open questions:** the scope and the analyzer are no longer left out. The line under the header, the trace key and tooltips stay out; list the key as an open question.
- Keep all rule and test numbers; add new rules and tests at the end.

## Done when
- Every new node has a name, a place in the tree, and a rule for when it is shown and enabled.
- "Sizes" gives the measured minimum size of the whole screen, at most 1280x720, and the height of the scope and readout at 1280x720 with the panel closed and open. If Godot could not be run, the report says so.
- No rule or example names the modulation of an unverified signal.
- R13 lists every new stand-in, and its count agrees with T39 and T40.
- Every part of the Stage 2 acceptance list that concerns the screen has a numbered test.
- No file outside the scope is changed, and the README checks pass.
