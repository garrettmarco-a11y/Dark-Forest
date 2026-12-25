# Order 18: Signals: generation, threat rule, estimate and base readout

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/signals.md (R1, R4 to R9, R11, R12, Edge cases, How to test)

## Goal
The rules can generate an ordinary signal and a Hunter, decide what is a threat, make the technosignature estimate, and return the base readout as plain values.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/signals.gd`
- `tests/test_signals.gd`

Use the merged `Balance`, `Ids`, `SignalData` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create other files in `scripts/sim/`, `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. The generator is passed in as an argument. Never seed it, call `randomize()`, or use a global random function, `pick_random()` or `shuffle()`.
- Ids are `StringName` constants from `Ids`; numbers come from `Balance`. Neither is written again in the rules.
- Make exactly the rolls the spec lists, in its order.
- Texts are plain, without markup, with exact punctuation.

## What to build
`signals.gd` (`class_name Signals`):
- `generate(rng) -> SignalData`: an ordinary signal, fields in the order of R4, with traits as in R5.
- `generate_hunter(rng) -> SignalData`: R9. Steps 1 to 9 of R4, then the Hunter's changes, then range error and confidence.
- `is_threat_for(signal) -> bool`: the rule of R7 for a set signal, with no roll and no change to the signal. Generation uses it. It is not applied again to a Hunter.
- `estimate(signal, rng) -> StringName`: R11, returning one of the ids in `Ids.ESTIMATES`. A Hunter and an anomaly make no roll.
- `readout(signal, catalogued: bool, estimate_id: StringName) -> Dictionary`: exactly the keys and values of R12. No roll and no change.

The fixed texts of R12 (banner, archive status, radial readout, operator note) are constants in this file. Range error and confidence are rolled once at generation and stored on the signal; that differs from the prototype and is intended.

The archive, anomalies, a Hunter's arrival and the turn are not part of this order.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_signals.gd` covers signals.md T1, T2, T4 to T8, T10 to T15, T17 to T19 and T21 to T25, with the spec's sample sizes, seeds fixed in the test and the spec's tolerances. For T25 pass `catalogued` false, then true.
- T10 has all 14 worked examples, and example 1 scores exactly 60 and is not a threat.
- A test replays the calls of R4 and R5 by hand on a second generator with the same seed, for signals with 0, 1 and 2 traits and for a Hunter, and finds the same fields and the same final `rng.state`.
- T3, T9, T16 and T26 are covered by merged tests and are not repeated. T20 needs the turn; the report names it as left for the turn order.
- No file outside the scope is changed.
