# Order 102: The Main Menu button on the game-over message, and one Content node around the main screen

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (the tree of regions, Sizes, R1, R2, R11, R12, R13, edge case 32, T32 to T34, T37, T39, T49, T60, T68, T69, "Tests that exist already")

## Goal
The game-over message has a Main Menu button beside New Game, which sends the play screen's signal `main_menu_requested`. All regions of the main screen lie under one node, `Content`, so that a later order can hide them behind the field manual. Nothing else about the screen changes.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, the spec parts named above, both scenes in `scenes/`, `scripts/ui/main_screen.gd` and `scripts/ui/play_screen.gd`.

## Scope
Only these files:
- `scenes/main_screen.tscn`, and `scenes/play.tscn` if it needs a change
- `scripts/ui/main_screen.gd`, `scripts/ui/play_screen.gd`
- `tests/test_main_screen_layout.gd`, `tests/test_play_screen.gd`, `tests/test_analyzer_on_screen.gd`, `tests/test_status_view.gd`, only where the new nodes make a change necessary, or to add the tests below

Change nothing in `scripts/sim/`, `hub/`, `project.godot`, the scope files, `tests/helpers.gd` or any other test.

**Not in this order.** The spec also describes `FieldManualButton` and the manual (R18, T62 to T67 where they concern it). `scenes/field_manual.tscn` does not exist yet, so do not add the button, the manual, or anything of R18. The launch scene does not change either: the fixture in `test_play_screen.gd` goes on loading the scene named in the project settings. Leave out the parts of the spec's tests that need these, and list them in the report.

## What to build
- **`Content`:** a node directly below `MainScreen` that fills the window and holds everything the screen has now, `GameOver` included. The margin around the regions moves from `MainScreen` to `Content`, so that a later child of `MainScreen` can reach the edges of the window. The order, names, sizes and texts of all regions stay the same. `GameOver` still lies over the rest.
- **`MainMenuButton`,** text `Main Menu`, to the right of `NewGameButton`. The two stand in one row, centred in `GameOverPanel`, 16 apart. It is visible only while `GameOver` is.
- **`main_menu_requested`,** a signal of `PlayScreen` without arguments, sent once for each press. The press calls no action of the rules, asks for no redraw and changes nothing on the screen. A `pressed` signal sent by code while the button is disabled or not visible in the tree sends nothing.
- When `scenes/play.tscn` is loaded by itself nobody listens and nothing happens. The screen names neither `App` nor `MusicPlayer`.

## Tests
Expected values are literals copied from the spec.
- **Present tests that change:** those that expect New Game to be the only enabled button after an ending, or that list the buttons or regions. The spec's table under "Tests that exist already" names them. Its line about `test_t58_…` belongs to `FieldManualButton`: the height 150 stays for now. Correct test names that no longer fit, such as `test_only_new_game_after_an_ending`. Do not weaken a check to make it pass.
- **Rows to cover:** T68 in full; T32, T33, T34, T37, T49 and T60 for the Main Menu button; T39 for `MainMenuButton` (says `Main Menu`, not visible); from T62, that `MainMenuButton` is visible and enabled after the game is over and not visible in any other situation of T34; from T69, the places of `NewGameButton` and `MainMenuButton` at 1280×720 and 1920×1080, and that the code names neither `MusicPlayer` nor `App`.
- **`Content`:** a test that `Header`, `Meters`, `Centre`, `Bottom` and `GameOver` lie below it, that it fills the screen, and that hiding it leaves no control of the screen visible in the tree.

## Done when
- After each of the five endings `NewGameButton` and `MainMenuButton` are the only enabled buttons on the whole screen.
- Pressing Main Menu after an ending sends `main_menu_requested` once and leaves the snapshot, the generator's `state` and every text as they were. During a run a `pressed` signal sent by code sends nothing.
- New Game works as before.
- At 1280×720 every visible region has the same rectangle as before this order. The report gives the rectangles of `Header`, `Meters`, `SignalPanel`, `ActionsPanel`, `LogPanel`, `SecurityPanel` and `ResearchPanel` before and after.
- The layout scene by itself still shows no digit.
- Each row listed above has a test, and the report names it, with the parts left for the field manual's order.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
