# Order 39: Connect the main screen to the game, launch into it, and remove the placeholder

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R1, R2, R11, Sizes, Edge cases, How to test), hub/specs/turn_and_endings.md (R3, R5)

## Goal
The game launches to the main screen with a run already started. Every button carries out its action through `Game`, the whole screen is redrawn after each press, and a run can be played to an ending and started again. The placeholder is gone.

## Scope
Create these files (and the `.uid` files Godot makes for the scripts, which are committed):
- `scenes/play.tscn`
- `scripts/ui/play_screen.gd`
- `tests/test_play_screen.gd`

Change:
- `project.godot`: only the main scene and the window size

Delete, with their `.uid` files:
- `scenes/main.tscn`, `scripts/main.gd`, `scripts/counter.gd`, `tests/test_counter.gd`. The roadmap asks for this removal (Stage 1, step 4).

Use the merged `Game`, `StatusView`, `SignalView`, `ActionView`, `ResearchView`, `MainScreen`, `scenes/main_screen.tscn` and `tests/helpers.gd`. If a test shows that a merged file in `scripts/ui/` contradicts its spec, it may be corrected with the smallest change that does it. Change nothing in `scripts/sim/` and no other existing test.

## What to build
**`scenes/play.tscn`** inherits `scenes/main_screen.tscn`, and its root, still named `MainScreen`, has the script `play_screen.gd`. Leave `main_screen.tscn` without a running game: the merged view tests load it and set up the views themselves, so connecting it there would make every upgrade button twice.

**`play_screen.gd`** (`class_name PlayScreen`, `extends MainScreen`):
- `generator: RandomNumberGenerator` can be set before the screen enters the tree. It is then used as it is, not seeded or randomized. If it is null, the screen makes one and randomizes it once.
- `game: Game` can be read from outside.
- On entering the tree it makes the game with the generator, sets up the views once and keeps them, connects the buttons once, calls `new_game()` and redraws.
- `redraw()` is public and shows the whole state: the five `StatusView` functions, `SignalView`, `ActionView` and `ResearchView`.
- Each press calls exactly one method of `Game` and then `redraw()` once, also if the action was refused:
  - the five actions, the failed-strike choices and the anomaly choices, through `ActionView`'s callables;
  - queueing and buying, through `ResearchView`'s callables;
  - the five security buttons and `NewGameButton`, connected here. As in the merged views, `pressed` emitted by code on a disabled security button does nothing.
- New Game uses the same `Game` object and the same generator.
- No timers, animation or pause. The file works out no rule, cost or condition, writes nothing to the state and makes no roll.

**Window.** It opens at 1280x720, can be resized and is not scaled (no stretch). The project settings hold the opening size. The smallest size is set on the window when the screen starts, from `Balance.MIN_WINDOW_WIDTH` and `Balance.MIN_WINDOW_HEIGHT`. The opening size is not `WINDOW_WIDTH` x `WINDOW_HEIGHT` (main_screen.md, Differences 13).

## If a merged rule contradicts its spec
Do not change it here. Leave the failing check out of the run, put a comment that begins `SPEC GAP:` in its place with the spec and test number, and name it in the report.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `godot --headless --quit-after 30` starts the project's main scene and exits with no error or warning from a script. The output is in the report.
- `tests/test_play_screen.gd` adds the scene inside a plain `Control` of 1280x720, hands it a generator with a fixed seed, presses through the `press` helper, frees everything at the end of each test, and covers from main_screen.md:
  - T1, with the scene path read from the project setting for the main scene;
  - T4, all nine texts, with a seed whose first signal is ordinary;
  - T10 is already covered by the merged tests of `ReadoutFormat` and is not repeated;
  - T19, both choices;
  - T25 and T26;
  - T29, with real presses and real turns;
  - T33;
  - T36, against a second `Game` without a scene, comparing `state.snapshot()` and `rng.state` after every action;
  - T37. A failure names the turn and the mode.
- A test presses each of these once in a fitting state and finds that the matching action happened and the screen shows it: Do Nothing, the four weapons, both failed-strike choices, one choice of each anomaly, a queued research, a purchase, the five security actions and New Game.
- A test finds that a press redraws the whole screen: buying the last affordable thing disables, in the same press, every other button that can no longer be paid for (edge case 13).
- A test finds that a press on a weapon with 0% effectiveness adds its log line to the screen and changes nothing else (edge case 12).
- A test finds that a generator handed in is not seeded or randomized, neither at the start nor by New Game, and that two screens without one do not both start with the same generator state.
- A test reads the project settings and finds the opening size 1280x720, resizing on, and no stretch; and finds the window's smallest size set after the screen has started. If the headless window cannot show the latter, the report says so.
- After an ending, `NewGameButton` is the only visible and enabled button in the whole tree, found by walking it.
- `git grep -nE "Counter\.new|counter\.gd|scripts/main\.gd|scenes/main\.tscn" -- scenes scripts tests project.godot` finds nothing, and no `.uid` file is left without its script.
- The report lists the numbers of main_screen.md's tests that still have no test on the connected screen.
- No file outside the scope is changed.
