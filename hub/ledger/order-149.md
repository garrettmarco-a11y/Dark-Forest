# Order 149: Revise main_screen.md for the known-worlds panel and the readout line of a returning world

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/main_screen.md, hub/specs/console_theme.md (the rows for the new nodes only)

## Goal
`main_screen.md` describes a known-worlds panel on the play screen and the line that a returning world adds to the readout, both in the console theme, with everything still fitting in 1280x720.

Read first: Stage 6 in `hub/roadmap.md`; "Worlds that remember" in `hub/decisions.md`; `main_screen.md` in full; `console_theme.md` R3, R4 and R6; `scenes/main_screen.tscn`; `scripts/ui/status_view.gd`, `signal_view.gd` and `readout_format.gd`.

## Scope
`hub/specs/main_screen.md`, and in `hub/specs/console_theme.md` only the lists, tables and tests that must name the new nodes. Four other orders of this plan run at the same time: one writes the new `known_worlds.md`, the others revise `turn_and_endings.md` with `hunters.md`; `archive.md`, `weapons.md` and `signals.md`; and `field_manual.md`. Do not touch those. Refer to `known_worlds.md` for the rules.

## Settled for all five orders
- **Code:** the rules are in `scripts/sim/known_worlds.gd` (`KnownWorlds`). The interface works nothing out.
- **The designation** is `KW-` and a number with at least two digits. **Stages** are shown as `emerging`, `developing`, `advanced`.
- **For the readout:** `KnownWorlds.readout_values(state)` is empty for a new signal, a Hunter and an anomaly; otherwise it holds the designation, the turn first logged and the stage's name. The base readout of `signals.md` R12 does not change.
- **For the panel:** `KnownWorlds.panel_entries(state)` gives for each world, in the order added, the designation, the turn first logged, a status (`QUIET`, `RETURNED`, `DESTROYED`), the turn of that status, and for `RETURNED` the name of the stage at its last return. It gives neither whether a quiet world is a threat nor a stage that has changed since the world was last seen.
- **Log lines** come from the rules and are shown like any other: `Known worlds broadcasting: {count}. Detection increased by {amount}.` and `Known world {designation} has returned to the scope.`
- **Costs:** the higher cost of a strike on a developing or advanced world is the cost the rules return. The buttons show it as they show any cost.

## What to revise
- **The panel.** `KnownWorldsPanel`, a plain `PanelContainer` with the heading `Known Worlds` (plain `Label`) and `KnownWorldsText`, a `RichTextLabel` with BBCode off and the variation `ConsoleText`, which scrolls. Its place is the right column of `Centre`, which it shares with `LogPanel`: the log is above and takes the spare height, the panel is below with a stated height. If the trial shows a better split, choose it and give the reason. No other region moves.
- **Its words.** For each world the designation, `logged turn {n}`, and one of `Quiet since turn {n}`, `Returned turn {n}, {stage}` or `Destroyed turn {n}`. With no world: `No known worlds.` Choose the line breaks and the font size (12 or 14) so that no line is broken in the middle of a phrase at the least width of 300, also with turns of three digits. State what the panel does when the list is longer than its height: where it is scrolled after a redraw, and that a redraw without a change leaves the position alone.
- **The readout.** A returning world has one more line, the first of the readout: `Known world: {designation} · first logged turn {n} · stage: {stage}`, with the label bold like every other label. For a new signal, a Hunter and an anomaly there is no such line. Check in the trial that it stays on one line at 1280x720 with turns of three digits, and correct what "Sizes" says about visible lines for such a signal.
- **R1:** the new values the screen reads. The screen calls no new action.
- The tree, "The look of each part", "Sizes", R4, R10, R12, R13 (what the layout scene shows by itself), the edge cases, the tests, the points for a person, and the open questions.
- **During the manual and at an ending:** the panel is part of `Content`, so it is hidden and covered with it. After an ending it keeps its last text. New Game empties it.
- **`console_theme.md`:** the new nodes stand in R4 and in every list or test that names all nodes of this screen, in the same words as in `main_screen.md`.

## What to measure
Build a trial in a temporary copy, with the theme as it is in the repository. Give the minimum size of the screen in the four cases of "Sizes" (analyzer panel open or closed, Special Projects shown or hidden), which must be at most 1280x720, and the height of the log and of the panel at 1280x720 in the same cases and at 1920x1080. The log must keep at least four lines in the tightest case; say how many worlds are visible then. Do not commit the trial.

## Tests to describe
With new numbers: the panel with no world, with each of the three statuses and with a long list; the text of a quiet threat and of a quiet harmless world, which are equal but for their designation and turn; the readout line for a returning world, and none for a new signal, a Hunter that replaced a returning world, and an anomaly; the higher cost on the strike buttons; the layout at both window sizes with a full panel. Say how a test makes the state without waiting for chance. List the existing tests that must change, with the reason.

Open questions with their defaults, among them: the stage in the panel is that of the last return and not the present one; the order of the list is the order added.

If a settled point contradicts the roadmap or `hub/decisions.md`, those win: write it their way and say so in the report.

## Done when
- The tree, the look, the words, the sizes and the scrolling of the panel are stated, and so is the readout line with its BBCode.
- The four minimum sizes are given and each is at most 1280x720. The heights of the log and the panel are given.
- Every new node has the same type, variation and font size in both specs.
- Nothing in the spec lets the screen show or derive whether a quiet world is a threat.
- The changes to `console_theme.md` concern the new nodes only.
- The checks in the top-level README pass, with their output in the report.
- No other file is changed.
