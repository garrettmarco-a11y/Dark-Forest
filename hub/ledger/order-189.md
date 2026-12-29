# Order 189: Revise main_screen.md: the Map button, the M key, the open map and the sector line

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/main_screen.md

## Goal
`main_screen.md` says how the galactic map is opened from the play screen and closed again, and where the readout names the signal's sector. Nothing else on the screen moves, and the Known Worlds panel stays as it is.

Read first: Stage 7 in `hub/roadmap.md`; "The galactic map" in `hub/decisions.md`; `main_screen.md`, above all the tree, Sizes, R1, R2, R4, R11, R12, R13, R18, R19 and "How to test"; `turn_report.md` R7; `field_manual.md` R2 and R10; `scenes/play.tscn` and `scenes/main_screen.tscn`; `scripts/ui/play_screen.gd`, `readout_format.gd` and `field_manual.gd`.

## Scope
Only `hub/specs/main_screen.md`. Four other orders of this plan run at the same time and write `galactic_map.md` with `console_theme.md`, and revise `signals.md`; `known_worlds.md` with `weapons.md` and `turn_and_endings.md`; and `field_manual.md`. Do not touch those files. What the map shows belongs to `galactic_map.md`.

## Settled for all five orders
- **The view:** the scene `scenes/galactic_map.tscn` with the class `GalacticMap` in `scripts/ui/galactic_map.gd`. It starts hidden and has `open(state)`, `close()` and the signal `closed`, like the field manual. It fills the window and has its own Close button. It makes no random draw and changes nothing in the state.
- **Opening:** the button `MapButton` with the text `Map` beside `FieldManualButton`, and the key M. **Closing:** the map's Close button, M and Escape.
- **The readout** has the line `Sector: {name}` directly after `Range estimate`, for an ordinary signal, a returning world and a Hunter, from the key `sector` of `signals.md` R12. An anomaly has none.
- The map reads the state through `MapMarks.entries(state)`, not through this screen.

## What to revise
- **The tree:** `MapButton`, and the instance of the map as `GalacticMap` in `play.tscn`, in the same way as `FieldManual`. Say in which order they lie.
- **Opening and closing,** in R18 or a new rule beside it. As for the manual: the turn report is closed first, `Content` is hidden while the map is open, there is no redraw, no call of `Game`, and `MapButton` gets the focus when the map closes. Say what holds for a double click whose first half opened or closed the map, as R18 does for the manual.
- **When it can be opened:** at any time during a run, also while a failed-strike choice or an anomaly's choice is waiting and while the analyzer panel is open, which is as it was afterwards. Not at an ending, neither by button nor by key. Not while the field manual is open, and the manual cannot be opened while the map is.
- **The key M:** where it is handled; a repeated key does nothing; one press does not both open and close; which modifier keys make it another key; it works whichever control has the focus. A press of M also closes a turn report, by the rule of `turn_report.md`. Escape does nothing on the play screen when the map is closed. Check in a trial that no existing control already uses M or Escape.
- **R4:** the new line in its BBCode, in the example and in the order of the lines.
- **R1, R12 and R13:** what the screen now uses, when the button is shown and enabled, and that the layout scene by itself opens nothing.
- **Sizes:** measure in a temporary copy, not committed, that the row with the new button still fits at 1280x720 and that the scope's rectangle is what it was. Say how much of the readout can be seen without scrolling with one more line, for an ordinary signal and for a returning world.
- **Tests,** numbered, with a setup and an expected value: opening by the button and by M, closing in the three ways, with real input; `snapshot()`, the log and `rng.state` are equal before and after; M and the button at an ending; M while the manual is open; a held key; opening during a pending choice and with the analyzer panel open; a turn report is not left behind; the focus after closing; the sector line for an ordinary signal, a returning world and a Hunter, and none for an anomaly; the sizes.
- A table of the existing tests in `tests/` that must change, with the reason. Map the acceptance lines of Stage 7 that concern this file to tests.

## Done when
- Each point above is in the rules, with exact names and texts and with a numbered test.
- The measured least size of the screen is at most 1280x720, and the scope's rectangle is unchanged at 1280x720 and 1920x1080. The report gives the figures.
- R19 is unchanged.
- Open questions list each choice made, with its default.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/main_screen.md` is changed.
