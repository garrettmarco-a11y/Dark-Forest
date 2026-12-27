# Order 95: Write title_screen.md: the title screen, the launch scene and moving between screens

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/title_screen.md

## Goal
`hub/specs/title_screen.md` exists and describes the title screen, the scene the game launches into, and how the player moves between the title and a run, with the music following.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, `TitleScreen` and the methods of `DarkForestGame` that show it and start a mission in `reference/darkforest.py`, `hub/specs/scope.md`, `hub/specs/main_screen.md` R1, R2, R11 and R17, `project.godot`, `scripts/ui/play_screen.gd` and `scripts/ui/scope_view.gd`.

## Scope
Only `hub/specs/title_screen.md` (new). Other orders of this plan write `music.md` and `field_manual.md` and revise `scope.md` and `main_screen.md` at the same time. Rely on the settled list below for what they contain.

## Settled for all orders of this plan
- **The launch scene** is `scenes/app.tscn`, script `scripts/ui/app.gd`, `class_name App`. It becomes `run/main_scene` in `project.godot`. It holds the one `MusicPlayer` and shows one screen at a time: the title screen or `scenes/play.tscn`. It starts with the title screen. There is no autoload.
- **The title screen** is `scenes/title_screen.tscn`, script `scripts/ui/title_screen.gd`, `class_name TitleScreen`. It reports `begin_requested`, `quit_requested` and `volume_changed(percent: int)` as signals. It is given the volume to show before it enters the tree, and does not play music or touch the settings file itself.
- **`MusicPlayer`** (`music.md`) offers `play_title()`, `play_gameplay()`, `set_volume(percent)`, `volume()` and `current_track()`. It reads and writes the kept volume itself. `DEFAULT_MUSIC_VOLUME` is 55.
- **Begin Monitoring:** App removes the title screen, shows a new instance of `scenes/play.tscn`, which starts a new run by itself, and calls `play_gameplay()`.
- **Main Menu:** the play screen has the signal `main_menu_requested`, sent by a button on the game-over message (`main_screen.md`). App then removes the play screen, shows a title screen, and calls `play_title()`. The next Begin Monitoring is a fresh run.
- **New Game** from the game-over message stays inside the play screen. App does nothing and the music goes on.
- **Quit:** App asks the scene tree to quit, through one replaceable `Callable`, so that a test can see the request without ending the test run.
- **The field manual** (`field_manual.md`) is `scenes/field_manual.tscn`, `class_name FieldManual`, with `open()`, `close()` and the signal `closed`. The title screen and the play screen each hold their own instance, hidden until opened, so neither needs App for it. While it is open the screen hides its own content; on `closed` it shows it again.
- **The scope on the title screen** is the real `ScopeView` with `trace_only` set to true (`scope.md`): it draws the wash, the grid, the trace and the border, and no label, rail, marker or text. It is given `ScopeTrace.example_signal(signal_type, phase)`.
- **The cycle:** the `NEUTRAL` theme throughout (the roadmap's "stable-drift theme"), in the order `NATURAL`, `SIMPLE`, `COMPLEX`, `MATHEMATICAL`, `BROADCAST`, `REPEATING_ECHO`, then from the start again. Each is shown for `TITLE_SCOPE_SECONDS` (8, in `scripts/sim/balance.gd`). One method takes the seconds that passed and `_process` only calls it. Time left over at a change carries on into the next shape. No chance is used.
- **Tests** can hand App a `RandomNumberGenerator` for the runs it starts, and a `MusicPlayer` set up so that it makes no sound and uses another settings file.
- `scenes/play.tscn` loaded by itself works as before. Its Main Menu button then sends its signal and nothing listens.

## What the spec covers
- **The texts, exactly:** `THE DARK FOREST`; `Deep-space monitoring station · Classify signals · Choose silence or strike`; `Begin Monitoring`, `Field Manual`, `Quit`; the caption of the slider and its value, such as `55%`; `Music by DSTechnician · Pixabay`; and `v` followed by `application/config/version`, read from the project settings and never typed in a script or scene.
- **The layout:** a tree with node names for tests, what lies over what, sizes, and that everything fits at 1280×720 and larger. The minimum window size is set at launch here too. Text must stay readable over the moving scope: choose the simplest way and say how. Apart from that use Godot's default theme, since console styling is Stage 5.
- **The slider:** 0 to 100 in steps of 1, what it shows at first, and what follows each change.
- **Every way between screens,** as a table: from, action, to, what happens to the run, what happens to the music, and whether the old screen is freed.
- **Keyboard:** which control has the focus at first, and that nothing behind the open manual can be pressed.
- **What the scope does** while the manual covers it, and where the cycle goes on when it closes.
- **Edge cases,** at least: a double press on Begin Monitoring starts one run; Main Menu and Begin Monitoring many times over leave no old screens behind; one very long frame that passes several shapes; missing music.
- **Numbered tests** with exact results. Include the cycle's order and times just before and at each change, and that no text, tooltip, accessible name or visible node on the title screen names a modulation while the manual is closed.
- **What happens to the existing test** `test_t1_main_scene_starts_a_run` and the fixture in `tests/test_play_screen.gd`: both load the scene named by `run/main_scene` and expect the play screen. Say that they load `res://scenes/play.tscn` directly from then on.
- Differences from the prototype, checks for a person, and open questions with defaults.

## Done when
- Every acceptance line of Stage 4 about launching, the title screen, its scope, its buttons, the slider and the music following the player has a rule and a numbered test, shown in a table. Lines owned by `music.md` or `field_manual.md` point there.
- The table of ways between screens covers Begin Monitoring, Field Manual and its closing, Quit, New Game and Main Menu.
- The spec names every new file and class above, and the change to `run/main_scene`. It says that `config/version` is not changed.
- No test plays sound, waits in real time or quits the test run.
- The spec does not contradict `hub/decisions.md`, `hub/roadmap.md` or the settled list.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
