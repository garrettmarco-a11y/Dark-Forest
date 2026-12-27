# Order 106: The field manual as a scene of its own

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/field_manual.md (all of it)

## Goal
`scenes/field_manual.tscn` exists: a page that fills the window and teaches the six trace shapes with live scopes, the four Doppler colors, the analyzer, and what each source of intelligence reveals. It opens and closes by `open()` and `close()` and never affects a run. No screen uses it yet: a later order connects it to the title screen and the play screen.

Read first: `hub/decisions.md` ("The title screen, the field manual and music", "The scope and the frequency analyzer", "Reconnaissance and the intel readout"), Stage 4 in `hub/roadmap.md`, `hub/specs/field_manual.md` in full, `hub/specs/scope.md` R6, R7, R12 and R14, `scripts/ui/scope_view.gd`, `scripts/ui/scope_trace.gd`, `scripts/sim/analyzer.gd`, `scripts/sim/ids.gd`, `scripts/sim/balance.gd` and `tests/test_sources.gd`.

## Scope
Only these files:
- `scenes/field_manual.tscn`, `scripts/ui/field_manual.gd` (new)
- new test files `tests/test_field_manual*.gd`
- the `.uid` files Godot makes for the new scripts

Change nothing else: no other scene or script, nothing in `scripts/sim/`, `audio/`, `hub/` or `project.godot`, and no present test. If the import changes a file under `audio/`, put it back.

**Built beside this order:** another order makes `scenes/app.tscn` and `scenes/title_screen.tscn` and changes `balance.gd`, `project.godot` and `tests/test_play_screen.gd`. Do not depend on any of it. T17 loads `res://scenes/play.tscn` by its path and never the scene named in the project settings.

**Not in this order:** `FieldManualButton` on the play screen and on the title screen, and anything of `main_screen.md` R18 or `title_screen.md` R8.

## What to build
- **`FieldManual`**, a `Control` with `open()`, `close()`, the signal `closed`, and the static functions `templates()`, `numbers()` and `fill()` (R1). It starts hidden with an empty `Page`; the first `open()` fills it, once (R2).
- **Every text** exactly as in R4 to R7, and no other. `templates()` has 28 entries.
- **The three numbers** come from `Balance` through the placeholders of R3. No text in the script or the scene contains a digit or a number written as a word.
- **What is read and not typed:** the shape names from `Analyzer.ANSWER_LABELS`, the names of the probe and the spy from `Ids.WEAPON_LABELS`, and the label and colors of each Doppler sample from `ScopeTrace.theme(phase, false)`.
- **The six drawings** are real `ScopeView`s with `trace_only` true, given `ScopeTrace.example_signal(id, Ids.NEUTRAL)`. Write no second drawing code.
- **Layout** as in R8, **keyboard and mouse** as in R10. `Close` is the only control that can have the focus.
- The word `signal_type` does not occur in `field_manual.gd` (R1).

## Tests
Expected values are literals copied from the spec.
- Cover T1 to T19, with the setup under "How to test". T4 writes the tables out with today's numbers.
- T17 covers all six situations a to f, with each of the three anomalies in d. It uses a manual of its own beside the play screen.
- T12 to T14 use real input and set the root window's size back afterwards.

## Done when
- Each of T1 to T19 has a test, and the report names it.
- At 1280×720 all six shapes with their names and lines are in view when the manual opens. The report gives the places measured at the three window sizes of R8 beside the spec's figures.
- Each modulation and each Doppler phase appears exactly once.
- In every situation of T17 the snapshot, the number of log entries and the generator's `state` are equal before and after.
- T7 fails when `{DECIPHER_FAIL_DETECTION}` is replaced by a typed `10`, and T2 fails when two shapes are given each other's example signal. Try each once, say so in the report, and undo it.
- The checks of `tests/test_sources.gd` pass without a change to that file.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
