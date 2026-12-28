# Order 164: Write turn_report.md and give the turn report its style in console_theme.md

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/turn_report.md (new), hub/specs/console_theme.md

## Goal
A new spec describes the turn report: the small panel that tells after each turn what the action did and what changed. `console_theme.md` has its style and no longer names the parts of the play screen that Stage 6b removes.

Read first: `hub/roadmap.md`, Stage 6b; `hub/decisions.md`, "After the Stage 6 playtest"; R1 to R3, R11, R12 and R18 of `main_screen.md`; R4, R5 and R8 of `turn_and_endings.md`; `console_theme.md`; `scripts/ui/play_screen.gd`, `scripts/sim/game.gd`, `turn.gd`, `strikes.gd`, `archive.gd`, `anomalies.gd` and `known_worlds.gd`.

## Scope
- `hub/specs/turn_report.md` (new)
- `hub/specs/console_theme.md`

Other orders of this plan revise `main_screen.md`, `turn_and_endings.md`, `known_worlds.md` and others at the same time. Do not touch them. `main_screen.md` only places the node `TurnReport` as a child of `MainScreen`, after `Content` and before `GameOver`, and refers to the new spec for the rest.

## What to write in `turn_report.md`
**When.** After every action that ends a turn, once the next turn has started. Not after New Game, not after a refused press or an action that leaves the turn open, and not at an ending, where the overlay speaks. A failed strike leaves the turn open until its choice is made; the report then comes after the choice and tells of both.

**What it says**
- The outcome of the action in one or two lines. Give the exact text for every action that can end a turn: a strike that hits a threat, a harmless civilization or a natural source; a miss followed by each choice, with the emergency collapse hitting and missing; taking no action on an ordinary signal, a returning world and a Hunter; a Hunter destroyed; each choice of the three anomalies; the emergency teleport.
- The change in resources, in detection and in latent threats over that turn, each shown only if the number the player sees has changed. The turn is counted from the moment the player got it to the moment the next one is theirs, so income, purchases, a probe's cost, a broadcast and the stability penalty are all in it. Say how the figures agree with those in the header and the meter, which drops the fraction of detection.
- A line for known worlds broadcasting, if any did.
- Numbers have one decimal at most, and a trailing `.0` is dropped. Costs and changes use `res`.
- **It never tells more than the log and the header do.** A spared signal's report does not say whether it was a civilization or a threat.
- A Stealth Probe or a Quantum Spy does not end the turn, so it brings no report by itself. The report of the turn in which it was used counts its cost. File this in the open questions with that default.

**Where the words come from.** Say which plain values the rules return and which script turns them into text. The screen does not read the outcome out of the text of log lines, and works out no rule. No random draw is added, and no field that would change `GameState.snapshot()`, so that the Stage 5 replay still passes; if a value must be kept, say where outside the snapshot.

**How it behaves**
- It lies over the play area, takes no space from any region and is placed so that it does not cover the action buttons. Give its place and size at 1280x720 and 1920x1080 for the longest text.
- It is shown for `TURN_REPORT_SECONDS` (4, in `scripts/sim/balance.gd`) and then fades. Give the length of the fade, and say that a report that is fading is closed by a press as well.
- Any click or key closes it at once, and that click or key also does what it would have done without the report. The panel lets the mouse through, takes no focus, and marks no event as handled. Turning the wheel and moving the pointer do not close it.
- A new report replaces the one that is shown and starts the time again. If the closing press ends another turn, that turn's report is shown.
- Opening the field manual, Main Menu and New Game leave no report behind.
- Time is counted in one method that takes seconds, which `_process` only calls, as for the scope, so that a test can step it.

**Tests,** numbered, each with a setup and an expected text or value: a hit, a miss with its choice, a spared signal, a turn in which a probe was used, a probe alone, a turn with a broadcast; a change of zero is not shown; no report at an ending, after New Game and after a refused press; the time and the fade; a click through the report presses the button under it, and a key likewise; the report shows the same for a spared threat and a spared harmless world when the figures are the same; and a run with and without the report has the same state, log and `rng.state`. Map the acceptance line of the roadmap to them. Keep the file short: this is one small panel.

## What to change in `console_theme.md`
- Give `TurnReport` a type variation, or an existing one if it is enough, and the fonts and variations of its lines. Use only the colors of the palette.
- Remove `Defense Status`, `ScramblerStatus`, `PoliceStatus` and `RetrievalStatus` from every table, sentence and test, as the block goes. `DecoyStatus` stays, one `DataLabel` at size 12.
- Replace examples with old texts: `Loyalty: 80%` and `Stability: 100%` are now only the percentage, and costs read `Cost: 102 res`.
- Where a measured figure rests on a removed text, say that `main_screen.md` has the present figures.
- Name the existing tests in `tests/` that these changes touch.

## Done when
- `hub/specs/turn_report.md` exists and gives an exact text for each action listed above, checked against the code for completeness: the report names every place in `scripts/sim/` that returns `NEXT_TURN`, with its line in the spec.
- A trial in Godot shows that a click through the panel presses a button under it and that a key reaches the focused button. The report says what was tried. Nothing of it is committed.
- A search of `console_theme.md` finds no `Defense Status`, `PoliceStatus`, `RetrievalStatus`, `ScramblerStatus` or `Loyalty` outside a history.
- The checks of the top-level README pass, with their output in the report.
- Only the two files are changed.
