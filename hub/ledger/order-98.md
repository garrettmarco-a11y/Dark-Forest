# Order 98: Revise main_screen.md: a Field Manual button during a run and a Main Menu button after it

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/main_screen.md

## Goal
`main_screen.md` describes the main screen of Stage 4: it is reached from the title screen, has a Field Manual button during a run, and has a Main Menu button beside New Game on the game-over message.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, `hub/specs/main_screen.md` in full, `scripts/ui/play_screen.gd`, `scripts/ui/main_screen.gd` and both scenes in `scenes/`.

## Scope
Only `hub/specs/main_screen.md`. Other orders of this plan write `title_screen.md`, `field_manual.md` and `music.md` and revise `scope.md` at the same time. Rely on the settled list below for what they contain. A trial of the layout may change scenes in the working copy; do not commit that.

## Settled for all orders of this plan
- **The launch scene** is now `scenes/app.tscn` (`title_screen.md`). It shows the title screen first, and a new instance of `scenes/play.tscn` when the player presses Begin Monitoring. `scenes/play.tscn` still starts a run by itself when it enters the tree, also when it is loaded alone, as the tests do.
- **`FieldManualButton`,** text `Field Manual`, stands at the right end of `Header`. If the trial shows that the screen then no longer fits in 1280×720, it goes into `TitleRow`, and the spec says why. It is shown and enabled in every mode of R12 except game over, where it is shown and disabled.
- **The manual** is `scenes/field_manual.tscn`, `class_name FieldManual`, with `open()`, `close()` and the signal `closed`. The connected screen holds its own instance, hidden until opened. While it is open the screen's own content is hidden, so nothing behind it can be pressed by mouse or keyboard and the scope stands still. On `closed` the content is shown again.
- **Opening and closing it changes nothing in the run:** no action of the rules is called, no turn starts, no random draw is made and no log line is written. The analyzer panel stays open if it was open. The readout, the log, their scroll positions and the scope's scroll value are as they were.
- **`MainMenuButton`,** text `Main Menu`, stands beside `NewGameButton`, to its right, on the game-over message. It is offered nowhere else. Pressing it sends the signal `main_menu_requested` of the play screen and calls no action of the rules. The launch scene listens and returns to the title screen. When `play.tscn` is loaded by itself nothing listens and nothing happens.
- **New Game** is as before. It stays on this screen and does not restart the music. This screen knows nothing about the music.
- **The manual names modulations, and that is no breach** of the rule that nothing names the modulation of the signal on the scope: the manual shows all six alike and does not know the signal.

## What to revise
- **The introduction and "What the player sees and does":** "The one screen of the game" and "There is no title screen" are no longer true.
- **The tree of regions and Sizes:** the new nodes, and new measurements of the whole screen's minimum size in the four cases of the table, from a trial in Godot. The screen must still fit in 1280×720 in all four. Update the table of what the parts get if the trial changes it.
- **R1** if it lists what the screen offers, **R2** (launch, presses that call no action, what the interface keeps), **R11** (the two buttons; every button except New Game and Main Menu is disabled), **R12** (two new rows), **R13** (both labels are fixed; the layout scene still contains no digit; say whether the manual is in the layout scene or only in the connected one) and **R17** (what the scope does behind the manual).
- **Edge cases,** new ones at the end: the manual opened during a failed-strike choice, an anomaly, a Hunter, and with the analyzer panel open; a double click on either new button.
- **Tests:** go through every test that loads the main scene, lists the buttons, says that New Game is the only enabled button, or walks over all controls. At least T1, T33, T37, T39, T40 and T49 need checking. T1 loads `res://scenes/play.tscn` directly instead of the scene named in the project settings.
- **New tests** at the end, with exact results: the button's state in every mode; `state.snapshot()`, the log and `rng.state` equal before and after opening and closing in every mode; the analyzer panel and the scroll positions kept; no button behind the open manual reacts, also when its `pressed` signal is sent by code; Main Menu sends its signal once and changes nothing in the state; Main Menu is not visible during a run.
- **By a person:** step 1 says there is no title screen; add steps for the two buttons.
- **Differences from the prototype** 1 and 7, and **open question** 11 (a key to the trace), which the owner answered with the field manual. Keep all present numbers.
- **A table** of the Stage 4 acceptance lines that concern this screen. In the Stage 2 table the line about launching into `scenes/play.tscn` gets a note that Stage 4 changed it.

## Done when
- No passage says that the game launches into `scenes/play.tscn`, that there is no title screen, or that New Game is the only enabled button after an ending, except where it describes an earlier stage or the prototype.
- R12 has a row for each new button that covers all five modes.
- The size table has measured numbers for the new tree and none is over 1280×720. The report says how they were measured.
- The new tests exist, and present test numbers, difference numbers and question numbers are unchanged. The report lists every test changed or added.
- Every rule, label and number not touched by the settled list or the new measurements is the same as before.
- The file does not contradict `hub/decisions.md`, `hub/roadmap.md` or the settled list.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
