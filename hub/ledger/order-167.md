# Order 167: Revise field_manual.md: the new return rule, varied traces and the scope as a button

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
`field_manual.md` gives the texts of a manual that says what is true after Stage 6b, with its numbers still read from `scripts/sim/balance.gd`.

Read first: `hub/roadmap.md`, Stage 6b; `hub/decisions.md`, "After the Stage 6 playtest"; `field_manual.md`, above all R3 to R8, "What each statement rests on" and "How to test"; `scripts/ui/field_manual.gd`.

## Scope
- `hub/specs/field_manual.md` only.

Other orders of this plan revise `known_worlds.md`, `scope.md`, `main_screen.md` and others at the same time. Do not touch them. What they will say, as far as the manual needs it, is given here.

## What is true after the stage
- **Returns.** A threat on the list that has reached a stage it has not yet shown on the scope returns with a chance of `KNOWN_WORLD_RETURN_CHANCE` (now 0.50) on a turn that would bring an ordinary signal. If there is no such world, an advanced one that has already been seen returns with a chance of `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` (new, 0.20), because it is broadcasting. A world just added does not return until it develops.
- **Traces.** Two signals of one family differ in frequency, amplitude and phase. The kind of shape is still the modulation. The six example shapes in the manual do not change.
- **The analyzer** also opens with a click on the scope, whenever its button could be pressed.
- **The stability meter** is called Internal Stability. The word loyalty is not used.

## What to write
- **R7a:** new text for `WorldsChances`, and for `WorldsReturn` or `WorldsThreats` where the new rule makes them untrue or unclear. In plain words and no longer than needed: a world comes back once for each new stage, and an advanced one keeps coming back. Both chances are shown from their constants.
- **R3:** the ninth key, `KNOWN_WORLD_ADVANCED_RETURN_CHANCE`, as a percentage, and the new value of `KNOWN_WORLD_RETURN_CHANCE`. The sentences stay correct English for any value.
- **R4 or its introduction:** one sentence that signals of one kind differ in how fast and how high the trace is, and that the kind of shape is what counts. Check the lines of the six shapes, and correct any that would be untrue for a varied trace.
- **R6:** `AnalyzerUse` names the click on the scope beside the button.
- Do not explain the turn report, the income or the log: they explain themselves.
- **Everything that follows:** "What each statement rests on", the count of `templates()` if it changes, the worked fills of T5, T6 and T23, the measured heights of the page in R8, and the list of existing tests in `tests/` that change and how. Add a mapping for the acceptance line "The field manual says what is true after this stage".
- Go through every other text of the manual and compare it with the Stage 6b section of the roadmap. The report names each text that was checked and whether it changed.

## Done when
- Each changed text is given character for character, with its "Today" form filled in: 10%, 50% and 20% for the three chances of known worlds.
- R3 lists nine keys, and the tests name nine.
- No text of the manual says or implies that every living threat returns with the same chance, or that all signals of a family look the same.
- The heights of the page at the three window sizes were measured in Godot with the new texts in a temporary copy: at 1280x720 all six shapes with their names and lines are still in view when the manual opens. The report gives the figures. Nothing of the copy is committed.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/field_manual.md` is changed.
