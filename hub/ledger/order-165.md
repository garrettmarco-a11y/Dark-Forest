# Order 165: Revise scope.md: each signal's trace has its own frequency, amplitude and phase

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/scope.md

## Goal
`scope.md` describes how two signals of one modulation family differ in their trace, within limits that keep the six families distinct.

Read first: `hub/roadmap.md`, Stage 6b; `hub/decisions.md`, "After the Stage 6 playtest"; `scope.md` in full; `scripts/ui/scope_trace.gd` and `scope_view.gd`; `tests/test_scope_trace.gd`; R13 of `signals.md`; R7 of `title_screen.md`; R4 of `field_manual.md`.

## Scope
- `hub/specs/scope.md` only.

Other orders of this plan revise `main_screen.md`, `field_manual.md` and others at the same time. Do not touch them.

## What to write
- **The variation.** Each signal's trace has a frequency factor, an amplitude factor and a phase shift of its own. Give the formulas, the constants and the limits, and say for each of the six families what each factor does to it. `SIMPLE` and `MATHEMATICAL` vary too, although the seed hardly changes them today.
- **Where it comes from.** Only from the signal's own data that the readout already shows the player: distance, source and Doppler phase. The traits, the threat level, whether it is powerful, whether it is a civilization and whether it is a known world never enter. The modulation decides the family and gives no further hint. No random draw, no `hash`, no clock and no turn number.
- **The same signal always looks the same,** at each redraw, for a Hunter over all its turns, and when a known world returns. A return rolls the range error and the confidence anew, so the three factors may not use them. Today's seed does use the range error: say what a returning world keeps, and change the seed if that is needed for it to be recognised.
- **The families stay distinct.** The Doppler factor of 1.22 or 0.78 is multiplied with the new factor, so the limits must hold for the product. Set a measure of distinctness that a headless test can compute, such as a least difference between two families over all variations, or a feature by which each family is told, and set the limits so that it holds. Look hardest at `COMPLEX` against `BROADCAST`. The trace never leaves -1 to 1, and its amplitude never falls so low that the shape cannot be read at the scope's height on the play screen.
- **The variation can be seen.** Give a test that two typical signals of one family, at different distances or sources, differ by at least a stated amount.
- **Example signals are not varied.** The title screen's cycling scopes and the six shapes of the field manual look exactly as now. Say how the code tells them apart, given that an example has the fields of a possible real signal: for instance the three factors are given to `height` separately and an example gets the neutral ones. The rules need no new field for it.
- **The analyzer is not touched.** Its spectrum and its seed are its own (`analyzer.md`), and its reader test stays at its present thresholds.
- **The mouse.** Add one sentence: a `ScopeView` does nothing with the mouse by itself, and the play screen makes its own scope clickable (`main_screen.md`). Remove or correct any sentence that says otherwise.
- **Numbers and tests.** Add the constants to Numbers. Give new worked examples with values computed in Godot. Revise the tests whose values change, among them the cases of T1 and those of the seed, and name the existing tests in `tests/` that change. Update "For a person to look at" and the open questions. Map the acceptance line of the roadmap to the tests.

## Done when
- The spec gives formula, constants and limits for frequency, amplitude and phase, and says what each does for all six families.
- The report gives the result of a throwaway script in Godot over all distances 1 to 100, all sources and the three phases seen in play: the least distinctness between each two families under the measure of the spec, the smallest amplitude, and that no height leaves -1 to 1. No script is committed.
- There is a test that a returning world has the same three factors as when it was first seen, and one that example signals give the present heights.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/scope.md` is changed.
