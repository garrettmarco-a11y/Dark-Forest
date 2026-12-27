# Order 97: Revise scope.md: a trace-only scope for the title screen and the field manual

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/scope.md

## Goal
`scope.md` describes a second way to show the scope, with the trace and no text, and a plain function that makes an example signal of each shape. The title screen and the field manual can then use the real scope. The scope in play does not change in any way.

Read first: `hub/decisions.md` ("The title screen, the field manual and music", "The scope and the frequency analyzer"), Stage 4 in `hub/roadmap.md`, `hub/specs/scope.md` in full, `scripts/ui/scope_view.gd`, `scripts/ui/scope_trace.gd` and `scripts/sim/signal_data.gd`.

## Scope
Only `hub/specs/scope.md`. Other orders of this plan write `title_screen.md`, `field_manual.md` and `music.md` and revise `main_screen.md` at the same time.

## Settled for all orders of this plan
- **`ScopeView` gets `trace_only: bool`,** false by default. With false everything is exactly as now.
- **With true** it draws the wash, the grid, the trace and the border, in the order of R10. It draws no Doppler label, no rail, no `NEAR` or `FAR`, no distance, no marker and no `Awaiting signal…`. `texts()` returns an empty list and `marker()` an empty dictionary, always.
- **The trace area then takes the whole height** of the view, since there is no label or rail to leave room for. The reach stays 0.45 of the area's height. Give the numbers for a few heights in a table, as R9 does. The minimum size stays 300×100.
- **On standby with `trace_only`** only the wash, the grid and the border are drawn.
- Shape, colours, seed, scroll, speed and the rule for when it moves are the same in both ways.
- **`ScopeTrace.example_signal(signal_type: StringName, phase: StringName) -> SignalData`** is a static function. It makes a new `SignalData` with that type and phase, not a Hunter and not an anomaly, and with fixed values for the other fields. It uses no chance and belongs to no run. The seed is therefore the same for all six types in one phase. Choose the fixed values, state them and the seed they give, and check with the formula of R4 that each of the six shapes is typical of its kind with that seed.
- The title screen shows the six in turn in the phase `NEUTRAL`. The field manual shows all six at once in the phase `NEUTRAL`. When a shape is replaced by another, R6 and R12 apply as for any new signal. Those two screens belong to the other specs.

## What to revise
- **The introduction and "What the player sees and does":** the scope is also used on the title screen and in the field manual, without text. The sentence that the player learns the shapes by comparing them with the analyzer's verdicts is no longer the whole story: the field manual teaches them.
- **R8:** `REPEATING_ECHO` and `ANOMALOUS` do not occur in play, but `REPEATING_ECHO` is now shown by the two new screens.
- **R9, R10, R11, R12** and the static function `layout`: the trace-only way. Say how a caller asks `layout` for it without changing what present calls return.
- **Numbers and edge cases,** where they are touched.
- **Open question 2** (should the scope have a key to the shapes): the owner answered it with the field manual. The scope itself still has none. Keep its number.
- **New tests** at the end of the list, with exact results: the trace-only layout at several sizes with the trace and its glow inside the view; no text and no marker for each type, on standby and with the game over; the same trace heights as the ordinary scope for the same signal, position and time; `example_signal` for all six types gives the stated values, the same seed, and shapes that differ pairwise as in T2; two calls give two separate objects; the default is false, and the layout and texts of an ordinary scope are as before.
- **A small table** of the Stage 4 acceptance lines that concern the scope.
- Keep every present test number, difference number and open question number.

## Done when
- The rules for `trace_only` and `example_signal` are complete enough to build without a question.
- Every number, colour, text and formula of the ordinary scope is the same as before; `git diff` shows it.
- No passage says that nothing in the game teaches the shapes.
- The new tests exist and no present test has changed its meaning. The report lists every passage and test number changed or added.
- The file does not contradict `hub/decisions.md`, `hub/roadmap.md` or the settled list.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
