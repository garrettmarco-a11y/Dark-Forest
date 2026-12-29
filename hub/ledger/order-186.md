# Order 186: Write galactic_map.md and give the map its colors in console_theme.md

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/galactic_map.md (new), hub/specs/console_theme.md

## Goal
A new spec describes the galactic map: the chart, the marks, what a mark may show, the hover line, the legend and the full-screen view. `console_theme.md` has the map's colors and types. A builder can make the map from these in several orders.

Read first: Stage 7 in `hub/roadmap.md`; "The galactic map" and "The console look" in `hub/decisions.md`; `known_worlds.md` R2 and R13; `signals.md` R12; `hunters.md` R3 to R7; `field_manual.md` R2, R8 and R10; `main_screen.md` R18 and R19; `console_theme.md`; `scripts/sim/known_worlds.gd` and `game_state.gd`; `scripts/ui/console_palette.gd`, `field_manual.gd`, `status_view.gd` and `play_screen.gd`.

## Scope
- `hub/specs/galactic_map.md` (new)
- `hub/specs/console_theme.md`

Four other orders of this plan run at the same time and revise `signals.md`; `known_worlds.md` with `weapons.md` and `turn_and_endings.md`; `main_screen.md`; and `field_manual.md`. Do not touch those files. Refer to them for their rules.

## Settled for all five orders
- **Bearing:** `SignalData.bearing()`, worked out from the signal's own data, 0 to 359, 0 at the top, clockwise. `SignalData.sector()` gives an id from `Ids.SECTORS`: N, NE, E, SE, S, SW, W, NW. N is 338 to 22, NE is 23 to 67, and so on. `signals.md` owns both.
- **Verified range:** the range of the signal on the scope is verified once a Stealth Probe has succeeded on it or the analyzer has verified it. A failed probe and a Quantum Spy do not verify it.
- **Distance as read:** `KnownWorlds.read_distance(state)` for the signal on the scope: its `distance` if the range is verified, otherwise `distance + range_error`, at least 1. `KnownWorld.read_distance` keeps it for a known world. `known_worlds.md` owns both.
- **Struck worlds:** `GameState.struck_worlds`, in the order struck, each `{"bearing", "distance", "turn"}` with the distance as read. `known_worlds.md` owns it.
- **What the map is given:** `MapMarks.entries(state)` in `scripts/sim/map_marks.gd`, plain values and no chance. The kinds are the ids `QUIET`, `RETURNED`, `DESTROYED`, `STRUCK`, `SIGNAL` and `HUNTER`. The interface reads nothing else about marks. This spec (`galactic_map.md`) owns it.
- **The view:** the scene `scenes/galactic_map.tscn` with the class `GalacticMap` in `scripts/ui/galactic_map.gd`. It starts hidden and has `open(state)`, `close()` and the signal `closed`, like the field manual. The chart's maths is `MapChart` in `scripts/ui/map_chart.gd`, static and without drawing.
- **On the play screen:** the button `MapButton` with the text `Map` beside `FieldManualButton`, and the key M. `main_screen.md` owns when it may be opened and what is hidden behind it.

## What to write in `galactic_map.md`
**The chart.** A circle with the listening post at its centre; rings at 25, 50, 75 and 100 light-years with their distances written on them; eight sector lines on the borders between the sectors (22.5 degrees and every 45 from there), with the sector names at the rim in the middle of each sector. The function that turns a bearing and a distance into a point, for a given centre and radius: exact formula, 0 degrees up, clockwise. A distance above 100 is drawn on the rim. Ring distances are constants beside the chart, since no rule reads them.

**The marks.** For each of the six kinds: when there is one, where it stands, its shape (each kind its own, drawn by code), its size and its color.
- A known world stands at its `read_distance`. `RETURNED` has one color for each stage as last seen. `emerging` gets its color too; say that in play a world only returns after it has developed, so a test makes that case by hand.
- `STRUCK` is dimmer and smaller than all others.
- `SIGNAL` is for an ordinary signal or a returning world on the scope. A returning world that is on the scope has only this mark, not its known-world mark as well. An anomaly has none. A Hunter has only the mark `HUNTER`.
- **Not verified:** `SIGNAL` is stretched along its bearing over the estimated range that the readout prints (`range_low` to `range_high` of `signals.md` R12, half width `RANGE_HALF_WIDTH`). Do not use the size of the rolled `range_error`: it can be 0, which would look verified, and showing it would give away the true distance. **Verified:** a sharp mark at the exact distance. Say what is drawn when the high end is below the low end or beyond 100. File the choice of the printed range in the open questions.
- `HUNTER` starts at its distance as read (`distance + range_error`, at least 1) and stands at that times the turns left divided by `HUNTER_DURATION_TURNS`, with the turns left beside it.
- Natural signals that were left or struck have no mark.
- State the order of drawing, and which mark the pointer finds when several overlap.

**What a mark never shows.** Whether a quiet world is a threat, a stage that has changed since the world was last seen, the true distance of anything not verified, and whether an unverified signal is natural or a civilization. The values of `MapMarks.entries` must hold none of these, not only the drawing.

**The hover line,** one line for each mark, in a fixed place or beside the pointer:
- Known world: its line from the Known Worlds panel (`main_screen.md` R19) with ` · {sector}` added, for example `KW-02 · turn 12 · returned turn 32, developing · NE`. Name the one function that makes the panel's line, so that it is not written twice.
- `Struck turn {n} · {sector} · {distance} ly`
- `Current signal · {sector} · {low}–{high} ly`, and once verified `Current signal · {sector} · {distance} ly`. A returning world has its designation as well: `Current signal, KW-02 · ...`.
- Hunter: a line with its sector and the turns left.
- With no mark under the pointer there is no line. A click on a mark does nothing.

**The legend** names every kind of mark, the three stages and what the stretched mark means, each beside the same drawing as on the chart.

**The view.** It fills the window in the console theme. Its own Close button, M and Escape close it. It makes no random draw and changes nothing in the state. State the layout with the chart's centre and radius, the legend and the hover line at 1280x720 and 1920x1080, measured in a temporary Godot copy that is not committed. Say what happens with M held down (a repeated key does nothing), which control has the focus, and what is redrawn when the window changes its size.

**Tests,** numbered, with a setup and an expected value: the point at the four compass points and at two distances; rings, lines and names; one test for each kind of mark; the shapes all differ and all stand in the legend; a quiet threat and a quiet harmless world with otherwise equal data give equal entries; a natural signal and a civilization give equal entries while not verified; distance as read and not the true one; stretched before and sharp after a probe and after the analyzer, and still stretched after a failed probe and after a spy; the Hunter at 10, 5 and 1 turns left; every hover line; opening and closing leave `snapshot()`, the log and `rng.state` equal. Say how each state is made without waiting for chance. Map each acceptance line of Stage 7 to a test here or to the spec that owns it.

Group the work so that a later plan can split it into: the entries (`MapMarks`); the chart; the marks, hover line and legend; the view.

## What to change in `console_theme.md`
- The map's colors as named constants beside the palette, in a group of their own. Use the palette's colors where they serve. For each new color give name, value, use and its contrast against the background, marked as proposed for the owner.
- The new nodes and their types, fonts and sizes in the lists and tables that name all nodes. Numbers and the hover line use the console font.
- The tests that count or list the palette's colors or the scenes with the theme, and which existing tests in `tests/` change.

## Done when
- `galactic_map.md` has the formula, the six kinds with shape, size and color, every hover text, the legend, the layout figures at both window sizes, and numbered tests.
- Each acceptance line of Stage 7 is mapped to a test or to the spec that owns it.
- Every color named in `galactic_map.md` is in `console_theme.md` with a value, under the same name.
- Open questions list each choice made, with its default.
- The checks of the top-level README pass, with their output in the report.
- Only the two files are changed.
