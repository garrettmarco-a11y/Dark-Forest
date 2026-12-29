# Order 187: Revise signals.md: a bearing for each signal, its sector, and the sector line of the readout

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/signals.md

## Goal
`signals.md` gives every signal a bearing and a sector, worked out from its own data, and the readout names the sector on one line. No random draw is added.

Read first: Stage 7 in `hub/roadmap.md`; "The galactic map" in `hub/decisions.md`; all of `signals.md`; `analyzer.md` R5 and `scope.md` on how their seeds are made; `scripts/sim/signal_data.gd`, `signals.gd` and `analyzer.gd`; `scripts/ui/scope_trace.gd`; `tests/stage_5_replay.gd`.

## Scope
Only `hub/specs/signals.md`. Four other orders of this plan run at the same time and write `galactic_map.md` with `console_theme.md`, and revise `known_worlds.md` with `weapons.md` and `turn_and_endings.md`; `main_screen.md`; and `field_manual.md`. Do not touch those files.

## Settled for all five orders
- `SignalData.bearing()` returns a whole number from 0 to 359, with 0 at the top of the map, growing clockwise. It is a method and not a stored field, so `to_dict()` and the Stage 5 replay do not change.
- `SignalData.sector()` returns an id from `Ids.SECTORS`, in the order N, NE, E, SE, S, SW, W, NW. Each has 45 whole degrees: N is 338 to 22, NE is 23 to 67, and so on. The shown name is the same as the id.
- The readout has the line `Sector: {name}` directly after `Range estimate`, for an ordinary signal, a returning world and a Hunter. The key in the values of R12 is `sector`. An anomaly has a readout of its own and no such line.

## What to write
- **The bearing,** by plain whole-number arithmetic, with the exact formula. It uses only fields that a return does not change: `phase`, `source`, `signal_type`, `distance` and `threat_level`. It must not use `range_error` or `confidence`, which are rolled anew at each return, nor `is_powerful`, which an advanced world gains, nor `known_world`. So a known world keeps one bearing for the whole run. No Python-like or engine hash, and no draw from the game's generator.
- **An even spread.** Signals that differ a little must not lie on a line or in one sector. Try the formula in a temporary script, not committed, over at least 20,000 generated signals. Each sector should get between 11% and 14% of all signals, and the same must hold for civilizations alone and for natural signals alone, so that a sector tells the player nothing. Give the measured shares in the spec.
- **What it may not give away.** Say why the player cannot work out the modulation, or whether the signal is a threat, from the sector shown.
- **Two signals with equal data** have equal bearings. Say so as an edge case.
- **Hunters** have a bearing by the same rule. **Anomalies** have no use for one: say what the method returns for them, or that it is not called.
- **R12:** the new key and the new line, in the example readouts as well. R13: the bearing and the sector of a returning world are those of its first visit.
- **Tests,** numbered: a table of at least six signals written by hand with their bearing and sector; the sector at each border (337, 338, 22, 23, 67, 68, 0, 359); the bearing is the same after `copy()`, for a returning signal at each stage, and with every value of `range_error`; calling both methods leaves `rng.state` and `to_dict()` alone; the shares of the sectors over a fixed seed; the readout key for an ordinary signal, a returning world and a Hunter.
- List the existing tests in `tests/` that must change because the readout has one more key, with the reason.

## Done when
- The formula, the eight ranges of degrees and the readout line are stated exactly, and the rows of the hand-written table agree with the formula. The report shows how they were worked out.
- The measured shares are given for all signals, civilizations and natural signals.
- Nothing in the generation order (R4) or in the number of draws has changed.
- Open questions list each choice made, with its default.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/signals.md` is changed.
