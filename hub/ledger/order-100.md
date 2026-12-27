# Order 100: The trace-only scope and the example signals

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/scope.md (R1, R8 to R14, Numbers, edge cases 9 to 11, T4, T21 to T28)

## Goal
The real scope can be shown as a trace with no text, and a plain function makes an example signal of each shape. The title screen and the field manual, which later orders build, will use both. The scope in play does not change in any way.

Read first: `hub/decisions.md` ("The title screen, the field manual and music", "The scope and the frequency analyzer"), Stage 4 in `hub/roadmap.md`, and the spec parts named above. The spec is already revised; the code has neither part yet.

## Scope
Only these files:
- `scripts/ui/scope_view.gd`, `scripts/ui/scope_trace.gd`
- `tests/test_scope_view.gd`, `tests/test_scope_trace.gd`

Change nothing in `scenes/`, `scripts/sim/`, `hub/` or any other test. Other orders of this plan change the main screen and `balance.gd` at the same time. Do not build the title screen or the field manual.

## What to build
- **`ScopeView.trace_only: bool`,** false by default. It may be set at any time: setting it redraws the scope and leaves the signal, the scroll value and the waiting time as they are.
- **With true** the view draws the wash, the grid, the trace and the border, in the order of R10. It draws no label, rail, `NEAR`, `FAR`, marker, distance or `Awaiting signal…`. On standby only the wash, the grid and the border are drawn. `texts()` is always an empty list and `marker()` always an empty dictionary.
- **`layout(size, distance, trace_only = false)`.** With false it returns exactly what it returns now. With true it returns only `trace_area` (the whole view), `trace_middle` (half the height) and `trace_reach` (0.45 of the height).
- The trace is worked out by the same code in both ways. Do not write a second view or a second trace function.
- **`ScopeTrace.example_signal(signal_type, phase) -> SignalData`,** a static function with the fields of R14: distance 50, range error 0, source `NEUTRON_STAR`, everything else as `SignalData.new()` gives it. The three fixed values are the constants `EXAMPLE_DISTANCE`, `EXAMPLE_RANGE_ERROR` and `EXAMPLE_SOURCE` in `scope_trace.gd`. A new object each time, no chance, nothing kept.

## Tests
Expected values are literals copied from the spec.
- Cover T21 to T28, each with its own test or tests. T24 includes the table of heights below the list of tests and the four seeds 4249, 12749, 21249 and 29749.
- T4 covers every function of `ScopeTrace`, so it now includes `example_signal`, compared by `to_dict()`.
- Every other present test stays as it is and passes. T16, which looks for chance in the source, already reads both files.

## Done when
- Each of T21 to T28 has a test, and the report names it.
- `layout` with two arguments returns the same keys and values as before.
- A `ScopeView` with nothing set has `trace_only` false and draws the same texts, marker and trace as before.
- `git diff` shows that no present number, color or text constant of the two scripts has changed.
- T22 fails when the rail's texts are put back for a trace-only scope. Try this once, say so in the report, and undo it.
- `git grep -n signal_type -- scripts/ui` finds code only in the two scope files, as the check in `tests/test_sources.gd` asks.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
