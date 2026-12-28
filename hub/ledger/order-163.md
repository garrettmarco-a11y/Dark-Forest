# Order 163: Revise main_screen.md: a scope that keeps its size, the one-line worlds panel, the scope as a button and tidied labels

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/main_screen.md

## Goal
`main_screen.md` describes the play screen of Stage 6b, with layout figures measured in Godot, so that builders can make it in several orders and test it. It is not a new layout: the regions stay where they are.

Read first: `hub/roadmap.md`, Stage 6b; `hub/decisions.md`, "After the Stage 6 playtest"; `main_screen.md`, above all the tree, Look, Sizes, R3 to R12, R15, R17, R19 and "How to test"; `scenes/main_screen.tscn`; `scripts/ui/status_view.gd`, `action_view.gd`, `research_view.gd`, `signal_view.gd`, `analyzer_view.gd` and `play_screen.gd`.

## Scope
- `hub/specs/main_screen.md` only.

Other orders of this plan write `turn_report.md` and revise `console_theme.md`, `scope.md`, `known_worlds.md`, `turn_and_endings.md`, `internal_security.md`, `weapons.md` and others at the same time. Do not touch them.

## What to write
**1. The scope keeps its size.**
- The scope's rectangle is the same for an ordinary signal, a Hunter, each anomaly with its full text, a returning world, a failed-strike choice, and after each of them, at 1280x720 and at 1920x1080. The readout scrolls inside its own box.
- First measure in the present game what makes it change. One cause is already in Sizes: when Special Projects appears after a ghost signal is investigated, `Bottom` grows and the scope at 1280x720 falls from 249 to 155 high. Look also at the choice buttons with and without detail lines, at the second line of the research buttons, and at the readout's own least height. List every cause found, with figures.
- The height of `Bottom` and of `ActionsPanel` must therefore not depend on what they show. Choose the simplest way that leaves the regions where they are and fits in 1280x720, and give the scope as much height as that allows, never less than the 155 it has now with Special Projects shown.
- A test measures the rectangle in all these situations at both sizes.

**2. The known-worlds panel (R19).** One line for each world:
- `KW-02 · turn 12 · returned turn 32, developing`
- `KW-01 · turn 4 · quiet`
- `KW-03 · turn 14 · destroyed turn 40`

The entries come from `KnownWorlds.panel_entries(state)`, which now returns the most recently changed world first. The screen shows them in the order given and sorts nothing. At least eight lines are visible without scrolling; beyond that it scrolls. When the text changes the list goes to its top, since the newest change is there; when it does not, the position stays. With no world it is `No known worlds.`. No line wraps. The longest line in use, such as `KW-100 · turn 123 · returned turn 234, developing`, is wider than the 268 pixels the text has now, so measure and make room: a wider right column, a smaller font size in this list, or both, without a new layout. What the panel never tells stays as it is.

**3. The scope opens the analyzer (R15, R17).** A left click on the scope does exactly what a press on `OpenAnalyzer` does, whenever that button is shown and enabled. Otherwise it does nothing. The pointer is the pointing hand over the scope exactly while a click would open the analyzer. The keyboard keeps using the button. Say where the click is handled. The scopes of the title screen and the field manual do not react to the mouse.

**4. Numbers, income and one name for each thing**
- A number is formatted with one decimal and a trailing `.0` is dropped: 892, 123.4. One helper does it for the whole screen.
- `ResourcesLabel` is `Resources: 892 (+7)`. The second number is what the next turn will add and is read from the rules. The run summary after an ending shows `Resources: 892` without it.
- The three meters show only `{n}%` under their heading. `Loyalty` is not used anywhere.
- Costs use `res`: `Cost: 102 res` and `Effectiveness: 80%`, on two lines as now.
- The Defense Status block and its heading are removed. The detail labels become `75 res · level 0 / 3`, `150 res · inactive` or `150 res · active`, `50 res · 1 team`, `100 res` and `250 res`. `DecoyStatus` stays as one line beside the decoy button: `Decoys: {n}`. Say when it is shown.
- A research button has a second line only for `Needs ...`, `Queued`, `In progress` with its turns left, and `Owned`. For `AVAILABLE` and `CANNOT_AFFORD` there is none; an upgrade the player cannot afford is only disabled. The size of a button does not change with its state.
- The log (R10) shows the turn once, as a heading line `Turn {n}` over the lines of that turn. A turn without lines has no heading. The scrolling rules stay.
- Update every example and table that shows an old text, and `No action taken. Signal logged to archive.`, which becomes `No action taken.`.

**5. The turn report.** It has its own spec, `hub/specs/turn_report.md`, written at the same time. Put the node `TurnReport` in the tree, as a child of `MainScreen` after `Content` and before `GameOver`, and refer to that spec for all else. Say here only that it takes no space from any region and lets the mouse through.

**6. Sizes, look and tests.** Measure the finished screen in a temporary copy at 1280x720 and 1920x1080 and replace the figures and reasons that no longer hold, those about the four status lines included. Revise the tests and add new ones for each point above. Add a table "These change in Stage 6b" that lists the existing tests in `tests/` that must change and how. Map the acceptance lines of the stage that concern this file to tests. Group the work so that a later plan can split it into: the scope and the panel; the click and the income; the labels, the log and the research list.

## Done when
- Each of the six points above is in the rules, with exact texts and with numbered tests that have a setup and an expected value.
- The report names every measured cause of the scope's change of size, and gives the scope's rectangle in each situation of point 1 in a temporary copy built as the spec says: equal within each window size.
- In that copy the least size of the whole screen is at most 1280x720 with 12 known worlds, and the longest line of the panel fits without wrapping.
- A search finds no `Loyalty`, no `Defense Status` and no `Cost: {1 decimal} resources` except in a history or a table of changes.
- The checks of the top-level README pass, with their output in the report. Nothing of the temporary copy is committed.
- Only `hub/specs/main_screen.md` is changed.
