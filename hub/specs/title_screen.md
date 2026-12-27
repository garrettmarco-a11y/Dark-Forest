# The title screen, the launch scene and moving between screens

What the player sees when the game starts, and how they get from there to a run
and back, with the music following.

Written from `hub/decisions.md` ("The title screen, the field manual and music",
"The console look"), Stages 4 and 5 of `hub/roadmap.md`, and in `reference/darkforest.py` the class
`TitleScreen` and `DarkForestGame.__init__`, `start_new_game` and
`return_to_title`.

Owned by other specs, and only referred to here:

- `music.md`: which track plays, how loud, where the volume is kept, what happens when a track is missing.
- `field_manual.md`: everything inside the manual, and how it is closed.
- `scope.md`: how the scope draws and moves, `trace_only`, and `ScopeTrace.example_signal`.
- `main_screen.md`: the play screen, its game-over message with the Main Menu button, and its own Field Manual button.
- `console_theme.md`: the palette, the fonts, the shared theme, and what each type and type variation looks like. Which of them a node of this screen takes is decided here, in R4.

## What the player sees and does

The game opens on the title screen. A scope fills the window, dimmed, and its
trace changes shape every eight seconds. Over it stand the title, the tagline,
three buttons and the volume slider, and along the bottom the music credit and
the version. Begin Monitoring stands out as the primary button. The volume's value
and the version are in the console font, everything else in the regular one. The
title track plays.

- **Begin Monitoring** starts a new run and its music.
- **Field Manual** opens the manual. Closing it brings the title screen back as it was.
- **Quit** ends the game.
- **The slider** sets the loudness of the music at once.

When a run is over, its message offers New Game, which starts another run on the
spot, and Main Menu, which returns to the title screen.

## Files and classes

| File | Class | What it is |
|---|---|---|
| `scenes/app.tscn`, `scripts/ui/app.gd` (new) | `App` | the scene the game launches into (R1) |
| `scenes/title_screen.tscn`, `scripts/ui/title_screen.gd` (new) | `TitleScreen` | the title screen (R3 to R8) |
| `scripts/sim/balance.gd` (one number added) | `Balance` | `TITLE_SCOPE_SECONDS` |
| `project.godot` (one line changed) | – | `run/main_scene="res://scenes/app.tscn"` |

Stage 5 changes only `scenes/title_screen.tscn` and `scripts/ui/title_screen.gd`: R4
says how.

- `config/version` in `project.godot` is **not changed**. Only the owner changes it.
- There is no autoload.
- `TITLE_SCOPE_SECONDS` is 8. It stands with the numbers "for the interface", and `tests/test_balance.gd` lists it like the others.

**What this spec uses from the others**

| From | Used |
|---|---|
| `music.md` | the class `MusicPlayer`: `play_title()`, `play_gameplay()`, `set_volume(percent)`, `volume()`, `current_track()`; the constant `DEFAULT_MUSIC_VOLUME` (55) |
| `field_manual.md` | the scene `scenes/field_manual.tscn`, class `FieldManual`: `open()`, `close()`, the signal `closed`. It is hidden until opened and again after closing |
| `scope.md` | the class `ScopeView` with `trace_only`; `ScopeTrace.example_signal(signal_type, phase)` |
| `main_screen.md` | the class `PlayScreen` with `generator` and the signal `main_menu_requested` |
| `console_theme.md` | `ConsoleTheme.shared()`; the variations `ScreenBackground`, `DataLabel` and `PrimaryButton`; for the tests, `ConsolePalette` |

## Rules

### R1. The launch scene

`App` is a `Control` that fills the window. It holds one `MusicPlayer` and
exactly one screen: a `TitleScreen` or an instance of `scenes/play.tscn`.

**On entering the tree**, in this order:

1. It sets the window's smallest size to `MIN_WINDOW_WIDTH` × `MIN_WINDOW_HEIGHT` (1280×720). The play screen goes on doing the same for itself.
2. It adds the `MusicPlayer` to itself, as a child named `Music`.
3. It shows a title screen (R2), and calls `play_title()`.

**What can be set before it enters the tree**, for tests:

| Variable | Without it |
|---|---|
| `music: MusicPlayer` | App makes one, set up as `music.md` says for the shipped game |
| `generator: RandomNumberGenerator` | each play screen makes and randomizes its own (`main_screen.md` R2). With it, every play screen gets this same object, which App neither seeds nor randomizes. So a second run goes on from where the first left the generator |
| `quit_action: Callable` | it calls `quit()` on the scene tree |

The screen that is shown can be read as `current_screen`.

### R2. Every way between screens

(Source: `start_new_game`, `return_to_title`.)

"Freed" means taken out of the tree at once and then `queue_free`d, because a
button cannot be freed inside its own signal. In a trial this was safe by mouse
and by keyboard.

| From | Action | To | The run | The music | The old screen |
|---|---|---|---|---|---|
| launch | – | title screen | none | `play_title()` | – |
| title screen | Begin Monitoring | play screen, a new instance | a new run starts by itself | `play_gameplay()` | freed |
| title screen | Field Manual | the manual, over the same title screen | none | goes on, no call | stays, its content hidden |
| manual, on the title screen | its closing | the same title screen | none | goes on, no call | stays |
| title screen | Quit | the game ends | none | no call | goes with the game |
| play screen | Field Manual | the manual, over the same play screen | unchanged | goes on, no call | stays (`main_screen.md`) |
| manual, on the play screen | its closing | the same play screen | unchanged | goes on, no call | stays (`main_screen.md`) |
| game-over message | New Game | the same play screen | a new run on the same generator | goes on, no call | stays; App does nothing |
| game-over message | Main Menu | title screen, a new instance | the ended run is gone | `play_title()` | freed |

- **The order for a change of screen:** the old screen is taken out, the new one is given what it needs (R1, R6) and added, then the music is called. All of it happens within the press, so there is never a frame with no screen or with two.
- There is no way from a run that is still going to the title screen, and none back into an ended run.
- **App listens only to the screen it shows.** A signal from a screen that was already replaced does nothing.
- App has nothing to do with the manual. Each screen holds its own instance.
- Closing the window ends the game as in any Godot program. It does not go through `quit_action`.

**The second half of a double click.** The buttons of the two screens lie near
the same place, so the second click of a double click on Main Menu could press
Field Manual or Quit. Therefore: if the first press of a mouse button after a
change of screen is marked by Godot as a double click
(`InputEventMouseButton.double_click`), App marks it as handled in `_input` and no
control gets it. Every other press goes through, also one straight after the
change. No time is measured.

### R3. What the title screen says

(Source: `TitleScreen.__init__`.)

| Node | Text, exactly |
|---|---|
| `TitleLabel` | `THE DARK FOREST` |
| `TaglineLabel` | `Deep-space monitoring station · Classify signals · Choose silence or strike` |
| `BeginMonitoring` | `Begin Monitoring` |
| `FieldManualButton` | `Field Manual` |
| `Quit` | `Quit` |
| `VolumeCaption` | `Music volume` |
| `VolumeValue` | the slider's value and `%`, such as `55%` |
| `CreditLabel` | `Music by DSTechnician · Pixabay` |
| `VersionLabel` | `v` and the project setting `application/config/version`, such as `v0.5.0` |

- "·" is U+00B7.
- **The version is read** with `ProjectSettings.get_setting`, when the screen enters the tree. No script and no scene contains the number. `VersionLabel` and `VolumeValue` are empty in the scene file.
- There are no other texts and no tooltips.
- **Nothing names a modulation.** While the manual is closed, no visible node has a text, tooltip, accessible name, accessible description or node name that does.

### R4. Layout

```
TitleScreen                   fills the window; has the shared theme
├─ Background                 Panel; fills the window
├─ Content                    fills the window; hidden while the manual is open
│  ├─ Scope                   ScopeView with trace_only; fills the window
│  ├─ Shade                   ColorRect; fills the window
│  └─ Layout                  fills the window, with a margin of 24
│     ├─ (middle)             a column, centred both ways, 16 between its rows
│     │  ├─ TitleLabel
│     │  ├─ TaglineLabel
│     │  ├─ BeginMonitoring
│     │  ├─ FieldManualButton
│     │  ├─ Quit
│     │  └─ VolumeRow         VolumeCaption, VolumeSlider, VolumeValue; 12 between them
│     └─ (bottom row)         CreditLabel at the left, VersionLabel at the right
└─ FieldManual                fills the window; hidden until opened
```

The names are node names, so that tests can find the nodes. Containers used only
for spacing may be added. Later nodes lie over earlier ones. The manual has a
`Background` of its own, so a test takes this one as a child of `TitleScreen` and
does not search the whole tree for the name.

| Part | Size |
|---|---|
| `TitleLabel` | font size 48 |
| `TaglineLabel`, `VolumeCaption`, `VolumeValue` | font size 16 |
| The three buttons | at least 280×48 each, font size 18 |
| `VolumeSlider` | 280 wide |
| `VolumeValue` | at least 48 wide, so that the row stays still between `0%` and `100%` |
| `CreditLabel`, `VersionLabel` | font size 14 |

- **Readable text over the moving scope:** `Shade` is black at opacity 0.6 and lies between the scope and everything else. It dims the trace from (170, 170, 180) to about (68, 68, 72). The trace stays visible. What this means for the text is under "Contrast" below.
- `Background`, `Scope` and `Shade` do not catch the mouse.
- At 1280×720 and at every larger size, everything lies inside the window and, apart from `Background`, `Scope` and `Shade`, nothing overlaps. Nothing is scaled: a larger window gives a larger scope and more space around the middle.

**The look.** `title_screen.gd` sets `ConsoleTheme.shared()` as the root's `theme`
in `_init()`, so it is there also when the scene is loaded by itself
(`console_theme.md` R2). Each node takes this from it:

| Node | Type | Variation |
|---|---|---|
| `Background` | `Panel` | `ScreenBackground` |
| `TitleLabel`, `TaglineLabel`, `VolumeCaption`, `CreditLabel` | `Label` | none: the default font, in Text |
| `VolumeValue`, `VersionLabel` | `Label` | `DataLabel`: the console font, in Text |
| `BeginMonitoring` | `Button` | `PrimaryButton` |
| `FieldManualButton`, `Quit` | `Button` | none: ordinary buttons |
| `VolumeSlider` | `HSlider` | none |
| `Scope`, `Shade` | – | their own colors, which are not part of the palette and do not change |

- The font sizes above are set on the nodes. No node overrides a color, a font or a box, and the scene's only color is the black of `Shade`.
- `Background` is behind everything. The scope is opaque and as large, so `Background` is not seen while `Content` is shown; it is there so that nothing but the console's own background can ever show through. It stays visible when `Content` is hidden, and then the manual covers it.
- **Where `console_theme.md` R4 lists this screen otherwise, this table holds**, as that spec says itself. It differs in three things: there is a `ScreenBackground`; `VersionLabel` is a `DataLabel` and not a `DetailLabel`; and the three captions are plain labels and not `CaptionLabel`, for the reason that follows. T18 of `console_theme.md`, which reads the variations, goes by this table for this screen.

**Contrast** of text over the brightest part of the trace, as the WCAG ratio:

| Color of the text | With the shade | Without it |
|---|---|---|
| Text, used by all six labels | **8.2** to 1 | 2.0 to 1 |
| Dim text, used by none | **4.2** to 1 | 1.0 to 1 |

- **How it was worked out.** The brightest color the scope draws is the trace of the `NEUTRAL` theme. The shade leaves 0.4 of each component: (68, 68, 72). In a rendered trial that was the brightest pixel under the text for each of the six shapes. The relative luminance (each component made linear, then 0.2126 red + 0.7152 green + 0.0722 blue) is 0.058 for it, 0.406 for the unshaded trace, 0.842 for Text and 0.400 for Dim text. The ratio is (lighter + 0.05) / (darker + 0.05), so (0.842 + 0.05) / (0.058 + 0.05) = 8.2, and (0.400 + 0.05) / (0.058 + 0.05) = 4.2.
- **Dim text falls below 4.5 to 1**, the least usually asked of small text. So `TaglineLabel`, `VolumeCaption` and `CreditLabel`, which are captions and would otherwise be `CaptionLabel`, are plain labels. If the owner changes a color or the shade so that Dim text reaches 4.5, they can be `CaptionLabel` after all.
- The trace does reach all three. At 1280×720 it runs from y 36 to 684 at its highest and lowest, and the bottom row begins at 676. `NATURAL`, `COMPLEX` and `BROADCAST` get that low.
- The labels of the buttons stand on the buttons' own fill, not on the trace; their contrast is in `console_theme.md` R4.

**Measured** in Godot 4.8 with the shared theme and the looks above. `Layout` needs
611×409.

| Window | `TitleLabel`, top | `BeginMonitoring` | `Quit` | Bottom row, top |
|---|---|---|---|---|
| 1280×720 | 179 | x 499, y 301 | x 499, y 429 | 676 |
| 1920×1080 | 359 | x 819, y 481 | x 819, y 609 | 1036 |
| 2560×1440 | 539 | x 1139, y 661 | x 1139, y 789 | 1396 |

The theme moves none of these: the same measurement without it gives the same
figures (x was given as 500, 820 and 1140 before, one pixel off). `100%` in the console
font is 39 wide and fits in the 48 of `VolumeValue`. The version is wider, 51
instead of 40, and takes that from the free space beside the credit. Side margins of
a button from 3 to 12 and upper and lower margins from 4 to 8 were tried; the buttons
stay 280×48 with all of them.

These figures are orientation. A test checks what the rules above say and not the
pixels.

### R5. The buttons

(Source: `TitleScreen.__init__`.)

| Button | What the title screen does | What App does |
|---|---|---|
| `BeginMonitoring` | sends `begin_requested` | R2 |
| `FieldManualButton` | hides `Content`, then calls `open()` on its `FieldManual` | nothing |
| `Quit` | sends `quit_requested` | calls `quit_action` once, and nothing else. The volume is already kept (`music.md`) |

- All three are always enabled. Until the manual is built, `FieldManualButton` is not: see Open question 7.
- A `pressed` signal sent by code to a button that is not visible in the tree does nothing. That is so while the manual is open, and once the screen has been taken out. So **pressing Begin Monitoring twice starts one run.**
- The title screen never calls the music, reads or writes the settings file, or makes a run.

### R6. The slider

(Source: `TitleScreen._on_volume_changed`.)

- It runs from 0 to 100 in steps of 1.
- **At first** it stands at `initial_volume`, a whole number set before the title screen enters the tree. App sets it to `music.volume()`, each time it makes a title screen. If nobody sets it, it is `DEFAULT_MUSIC_VOLUME`. `VolumeValue` shows it from the start, and **no signal is sent** for it.
- **After each change** of the value, by mouse, wheel or key: `VolumeValue` shows the new value, then `volume_changed(percent: int)` is sent once. App passes the number to `music.set_volume`. There is no waiting for the mouse button to be let go: dragging changes the loudness as it moves.
- At an end of the slider, pushing it further changes nothing and sends nothing.
- 0 shows `0%`. What 0 sounds like, and where the value is kept, is in `music.md`.
- The slider is only on the title screen.

### R7. The scope and its cycle

(New. `hub/decisions.md`, "The scope on the title screen is the real one".)

`Scope` is the real `ScopeView`, with `trace_only` set to true and the game never
over. It is given `ScopeTrace.example_signal(signal_type, Ids.NEUTRAL)`, so it
always has the `NEUTRAL` theme.

| Seconds since the title screen appeared, from and below | Shape |
|---|---|
| 0 to 8 | `NATURAL` |
| 8 to 16 | `SIMPLE` |
| 16 to 24 | `COMPLEX` |
| 24 to 32 | `MATHEMATICAL` |
| 32 to 40 | `BROADCAST` |
| 40 to 48 | `REPEATING_ECHO` |
| 48 to 56 | `NATURAL`, and so on |

- The change comes at exactly 8.0 seconds, not after it.
- **One method, `advance_cycle(seconds: float)`,** does everything the cycle does in a frame. `_process` only calls it. It adds the seconds to the time the present shape has been shown. For every full `TITLE_SCOPE_SECONDS` in that time it goes on by one shape and takes that much off. What is left counts for the shape it stops at. The scope is then given that shape, once.
- 0 seconds or less changes nothing.
- The shape shown can be read with `shown_type()`, which returns the signal type's id.
- **The scope's own movement** is `scope.md` R6 and is separate. The scroll goes on at a change of shape and does not start again.
- Every new title screen starts with `NATURAL`, at 0 seconds.
- No chance is used: no generator, no random function.

### R8. The manual over the title screen

- **Opening:** `Content` is hidden before `open()` is called. So the title, the buttons, the slider and the scope are gone from sight (`Background` stays, behind the manual, which is opaque), and none of them can be pressed or have the focus. Godot takes the focus from a control that is hidden.
- **On `closed`:** `Content` is shown again and `FieldManualButton` gets the focus. The slider has the value it had.
- **While it is open, the scope and the cycle stand still.** `advance_cycle` does nothing while `Content` is not visible in the tree, and the scope does the same by itself (`scope.md` R12). On closing, both go on from where they were: the same shape, with the same time left, and no jump.
- The music goes on.

### R9. Keyboard

- When a title screen appears, at launch or by Main Menu, `BeginMonitoring` has the focus.
- Tab goes through `BeginMonitoring`, `FieldManualButton`, `Quit`, `VolumeSlider`, and back to the first. Up and down move through the same four without going round.
- Enter or Space presses the focused button, when the key is let go. This is Godot's own behaviour.
- On the slider, left and right change the value by 1. Home gives 0 and End gives 100.
- There are no shortcuts. Escape does nothing on the title screen itself.
- After Begin Monitoring no control has the focus, as when the play screen is loaded by itself. Pressing Enter again does nothing.
- What the keyboard does inside the manual is in `field_manual.md`.

## Edge cases

1. **A double click, or two quick presses, on Begin Monitoring** starts one run. The first press takes the title screen away; the second finds a button that is not in the tree. The second click of a real double click is dropped (R2), so it cannot act on the new run.
2. **A double click on Main Menu** shows the title screen once and presses nothing on it.
3. **Main Menu and Begin Monitoring many times over.** App always has exactly two children, `Music` and the screen, and no old screen stays in memory.
4. **One very long frame,** such as a dragged window or a computer waking up. The cycle passes as many shapes as the time holds and stops at the right one; those in between are not drawn. The time may be of any length: work out the number of shapes by division, not one by one.
5. **Missing music,** or a track list that cannot be read. Nothing on the title screen changes and every button works. The slider still works, and its value is kept (`music.md`).
6. **A run ends, the manual is opened over the title screen, and a new run begins.** Nothing is carried from one to the next except the volume.
7. **The title screen loaded by itself.** It shows everything, at `DEFAULT_MUSIC_VOLUME`, without sound. The manual works. Begin Monitoring and Quit send their signals and nobody listens.
8. **`scenes/play.tscn` loaded by itself** works as before, without music. Its Main Menu button sends its signal and nothing happens.
9. **The volume is changed, a run is played, and the player returns.** The slider shows the changed value, since App asks the music for it.
10. **The version is missing from the project settings.** `VersionLabel` says `v`. The game goes on.

## How to test

### Setting up

Tests are headless. **No test plays sound, waits in real time or quits the test
run.**

- **Size:** as in `main_screen.md`, "Setting up". The screen or App goes into a plain `Control` of the size to be tested. Wait two frames before reading a position. Free it at the end, and set the window's smallest size back.
- **Music:** App is handed a `MusicPlayer` that is silent and uses another settings file, as `music.md` says. For counting calls, use a subclass that notes each call of `play_title`, `play_gameplay` and `set_volume` and then calls the original. "The calls" below are that list.
- **Runs:** App is handed a generator with seed 1.
- **Look:** "the default font" is the font of a `Label` in the tree without any theme. "The console font" is `load("res://fonts/JetBrainsMonoNL-Regular.woff2")`. A font is read with `get_theme_font("font")`, a color with `get_theme_color("font_color")`, a box with `get_theme_stylebox`.
- **Quit:** App is handed a `quit_action` that counts.
- **Time:** stop `_process` on the title screen and on its scope with `set_process(false)`, and step with `advance_cycle` and the scope's `advance`. Steps such as 7.875 and 0.125 are exact in a `float`; a step of 1/60 is not.
- **Pressing:** the helper that refuses a hidden or disabled button. "By code" means `pressed.emit()` without it.
- **Real input** (T15, T16, T20): set the root window's size to 1280×720 first, since it is 100×100 when headless, and use `push_input` on the root. A key or a click is a press and a release. Set the size back.
- **An ended run:** bring the play screen's run to an ending as the tests of `main_screen.md` R11 do, and redraw.

A **reference scope** is a second `ScopeView` of the same size with `trace_only`,
given `ScopeTrace.example_signal` of the expected type and `NEUTRAL`. As long as
neither has been moved with `advance`, equal `trace_points()` prove that the
title's scope draws that shape.

### Tests

| # | Rule | Do | Expect |
|---|---|---|---|
| **Launch** | | | |
| T1 | R1 | Read `application/run/main_scene`; load that scene | It is `res://scenes/app.tscn`, and the root is an `App`. `current_screen` is a `TitleScreen`. There is no autoload in the project settings. The calls are exactly `play_title`, and `current_track()` is the title track |
| T2 | R1 | Set the window's smallest size to 0×0, then add App | It is 1280×720 |
| **What it shows** | | | |
| T3 | R3 | Load the title screen by itself; read every node of R3 | The nine texts, exactly. `VolumeValue` is `55%` |
| T4 | R3 | Set the project setting `application/config/version` to `9.8.7`, make a title screen, and set the old value back. Search all `.gd` files in `scripts/` and `.tscn` files in `scenes/` for the project's real version | `v9.8.7`. The search finds nothing |
| T5 | R3 | Go through all six shapes. At each, collect the text, tooltip, accessible name, accessible description and node name of every node visible in the tree, and the texts the scope draws | The scope draws no text. In lower case and without spaces and underscores, nothing collected contains `natural`, `simple`, `complex`, `math`, `broadcast`, `echo`, `noise`, `pulse`, `beat`, or a value of `Ids.SIGNAL_TYPE_NAMES` treated alike |
| T6 | R4 | At 1280×720, 1920×1080 and 2560×1440, with the slider at 0 and at 100 | Every name in the tree of R4 is found. Every visible control lies inside the window. No two of `TitleLabel`, `TaglineLabel`, the three buttons, `VolumeCaption`, `VolumeSlider`, `VolumeValue`, `CreditLabel` and `VersionLabel` overlap. `Scope` and `Shade` are as large as the window. The title screen's `Layout` needs at most 1280×720. The three buttons are at the same place for 0 and 100 |
| T7 | R4 | Read `Scope`, `Shade` and their order | `Scope` is a `ScopeView` with `trace_only` true. `Shade` is (0, 0, 0) at opacity 0.6. In `Content` the order is `Scope`, `Shade`, `Layout`. Neither of the first two catches the mouse |
| **The cycle** | | | |
| T8 | R7 | A new title screen; 7 times: read, `advance_cycle(7.875)`, read, `advance_cycle(0.125)` | The two readings are equal each time, and in turn `NATURAL`, `SIMPLE`, `COMPLEX`, `MATHEMATICAL`, `BROADCAST`, `REPEATING_ECHO`, `NATURAL`. Then it is `SIMPLE`. At each reading the trace equals that of the reference scope |
| T9 | R7, edge case 4 | On a new title screen each: `advance_cycle` of 8; of 20 and then 3.875 and 0.125; of 48; of 4800008; of 0 and of −5, then 7.875 and 0.125 | `SIMPLE`. `COMPLEX`, `COMPLEX`, `MATHEMATICAL`. `NATURAL`. `SIMPLE`. `NATURAL`, `NATURAL`, `NATURAL`, `SIMPLE` |
| T10 | R7 | On a title screen, step the scope with `advance` for 1 second, note `scroll_value()`, then `advance_cycle(8)` | The scroll value is above 0 before, and the same after. A second title screen treated alike shows the same trace, exactly |
| T11 | R7 | Read the code of `title_screen.gd` and `app.gd`, without comments and strings | `title_screen.gd` has no random function, no `RandomNumberGenerator`, no `play_title`, `play_gameplay` or `set_volume`, no `ConfigFile` and no `FileAccess`. `app.gd` has no `randomize` and no `seed` |
| **The slider** | | | |
| T12 | R6 | Make title screens with `initial_volume` 0, 37 and 100, listening from before they enter the tree | From 0 to 100, step 1. The value is 0, 37, 100, and the text `0%`, `37%`, `100%`. Nothing was sent |
| T13 | R6 | From 55 set the slider's value to 56, to 56 again, to 0, to 100, to 150 | Sent: 56, 0, 100. At each signal `VolumeValue` already shows the new value |
| T14 | R1, R6, edge case 9 | In App, set the slider to 30; Begin Monitoring; end the run; Main Menu | `music.volume()` is 30 at once, and the calls have one `set_volume` with 30. The new title screen shows 30 and `30%`, and there is no second `set_volume` |
| **Keyboard and focus** | | | |
| T15 | R9 | On a new title screen: Tab four times; then on the slider at 55: Right, Left, Left, Home, End. In App: Enter, and Enter again | The focus is on `BeginMonitoring` first, then `FieldManualButton`, `Quit`, `VolumeSlider`, `BeginMonitoring`. The values are 56, 55, 54, 0, 100. One run starts, nothing has the focus after it, and the second Enter leaves the run at turn 1 |
| **The ways between screens** | | | |
| T16 | R2, R5, edge cases 1, 2 | In App, press Begin Monitoring twice by code. In a new App, click on it, then send a press at the same place marked as a double click. Then, on a title screen just shown by Main Menu, send a click on `FieldManualButton` marked as a double click, and then the same again | One play screen each time, at turn 1, with the state that `new_game` alone gives with seed 1. The manual is still closed after the first and open after the second |
| T17 | R2 | Begin Monitoring | `current_screen` is the root of `scenes/play.tscn` and has the generator handed to App. The calls are `play_title`, `play_gameplay`. `current_track()` is the first gameplay track of `tracks.json`. After a frame the title screen no longer exists (`weakref`) |
| T18 | R2 | As T17; end the run; press New Game | The same play screen object, at turn 1. No new call, and the same `current_track()` |
| T19 | R2 | As T17; end the run; press Main Menu; Begin Monitoring | A new title screen, with the focus on `BeginMonitoring` and the shape `NATURAL`; `current_track()` is the title track; after a frame the play screen no longer exists. Then a new play screen at turn 1, no game-over message, and the log of one run. The calls are `play_title`, `play_gameplay`, `play_title`, `play_gameplay` |
| T20 | R2, R5, R8 | On the title screen in App, after `advance_cycle(3)`, press Field Manual. Send `pressed` by code to all three buttons; press Tab ten times. Call `advance_cycle(100)` and `advance(1)` on the scope. Then `close()` the manual | While it is open: `Content` is hidden and the manual visible; no run, no quit, no new call; the focus is never inside `Content`; shape and scroll value unchanged. After it: `Content` visible, the manual hidden, the focus on `FieldManualButton`, the same title screen object. `advance_cycle(4.875)` leaves `NATURAL`, and 0.125 more gives `SIMPLE` |
| T21 | R5 | Press Quit | `quit_action` was called once. The title screen is still there and no call was made. In the code of `app.gd`, the one `quit()` is on the scene tree |
| T22 | R2, edge case 3 | 20 times: Begin Monitoring, end the run, Main Menu, a frame | After each round App has two children, and as many nodes below it as after the first round. No earlier screen exists (`weakref`) |
| T23 | R2 | Keep the first title screen's object after Begin Monitoring, and before the frame ends emit its `begin_requested` and `quit_requested` | The same play screen; `quit_action` was not called |
| **By themselves** | | | |
| T24 | Edge case 5 | App with a `MusicPlayer` whose track list does not exist, set up as in `music.md`; do T17, T18 and T19 without the lines on tracks; move the slider to 20 | All as there, no script error, and `music.volume()` is 20 |
| T25 | Edge cases 7, 8 | Load the title screen by itself and press all three buttons, closing the manual. Load `scenes/play.tscn` by itself, end the run, press Main Menu | `begin_requested` and `quit_requested` sent once each, `main_menu_requested` sent once; the screens stay as they were |
| **The look** | | | |
| T26 | R4 | Instantiate the title screen by itself; read the root's `theme` before it enters the tree and after. Read it also in App, at launch and after Main Menu | Each time the object `ConsoleTheme.shared()` |
| T27 | R4 | At the three sizes of T6 read the child of `TitleScreen` named `Background`, by its path | It is the first child, and `Content` comes after it. It is a `Panel` with the variation `ScreenBackground`, as large as the window, and ignores the mouse. Its `panel` box has the color `ConsolePalette.BACKGROUND`, with alpha 1 |
| T28 | R4 | Collect every `BaseButton` of the title screen, those of its manual too, and read their variations. Read the `normal` box and the font of the three buttons | `BeginMonitoring` is the only `PrimaryButton`; the others have no variation. Its box has the color `ConsolePalette.PRIMARY`, that of the two others `ConsolePalette.PANEL`. The font of all three is the default one |
| T29 | R4 | Read variation, font and color of the six labels in `Content` | `VolumeValue` and `VersionLabel` are `DataLabel` in the console font. `TitleLabel`, `TaglineLabel`, `VolumeCaption` and `CreditLabel` have no variation and the default font. All six are in `ConsolePalette.TEXT` |
| T30 | R4 | Work out the WCAG contrast of each of the six labels: its color as read from the node, over the `trace_color` of `ScopeTrace.theme(Ids.NEUTRAL, false)` under the color and opacity read from `Shade` | At least 4.5 each time (it is 8.2). |

That no color of the palette is typed in the scene or the script, and that the
scene's only color is that of `Shade`, is checked for all screens by T9 and T10 of
`console_theme.md`.

### Tests that exist already

`tests/test_play_screen.gd` loads the scene named by `run/main_scene` in two
places, its `Fixture` and through it `test_t1_main_scene_starts_a_run`, and
expects the play screen. When `run/main_scene` changes:

- The fixture loads `res://scenes/play.tscn` directly. The constant `MAIN_SCENE_SETTING` goes.
- `test_t1_main_scene_starts_a_run` keeps what it checks: the scene file, `Turn: 1`, a readout, no game-over message, and the state that New Game alone gives. It is renamed to `test_t1_play_scene_starts_a_run`, and its message no longer says "main scene".
- What `run/main_scene` names is checked by T1 here.

These changes belong in the same order as the change to `project.godot`. They are
done.

**With Stage 5** no existing test of the title screen has to change. In a trial with
the theme and the looks of R4, every test of `tests/test_title_screen.gd` and
`tests/test_app.gd` passed as it stands. In particular:

- `test_t3_texts` and `test_t7_scope_and_shade` read only what is in `Content`, so they do not meet `Background`.
- `test_t4_the_version_is_the_projects` reads the version from the project setting.
- `test_t6_sizes` still finds every font size.

The one test that must change belongs to the manual (`field_manual.md`, "Tests that
exist already").

### Stage 4 acceptance

| Line in `hub/roadmap.md`, Stage 4 | Rules | Tests |
|---|---|---|
| The game launches into the title screen | R1 | T1 |
| `scenes/play.tscn` is reached by Begin Monitoring and works when loaded by itself | R2 | T17, T25, and `main_screen.md` T1 |
| The title screen's texts, buttons, slider, credit and version | R3, R6 | T3, T4, T12 |
| A scope behind the title: six modulations, 8 seconds each, stable-drift theme, no label | R4, R7 | T5, T7, T8, T9 |
| Begin Monitoring starts a new run | R2, R5 | T16, T17 |
| Quit asks the scene tree to quit | R1, R5 | T21 |
| Field Manual opens the manual, and closing it returns to where it was opened from | R8 | T20; from a run: `main_screen.md` |
| What the manual shows; opening it during a run changes nothing | – | `field_manual.md`, `main_screen.md` |
| The Main Menu button on the game-over message returns to the title screen | R2 | T19; the button itself: `main_screen.md` |
| Title track on the title screen; Begin Monitoring starts the gameplay tracks; returning brings the title track back; New Game does not restart the music | R2 | T1, T17, T18, T19 |
| The title track repeats; the order in which gameplay tracks follow each other | – | `music.md` |
| The slider sets the loudness at once | R6 | T13, T14; the loudness itself: `music.md` |
| 0 is silent; the value is kept and read back; 55 without a file | R6 | T12, T14 for what the slider shows; the rest: `music.md` |
| A missing track or track list never stops the game | Edge case 5 | T24; the rest: `music.md` |
| No test plays sound or waits for a track to end | – | "Setting up", for all tests here |

### Stage 5 acceptance

| Line in `hub/roadmap.md`, Stage 5 | Rules | Tests |
|---|---|---|
| One theme, from one place | R4 | T26 |
| One palette; no scene and no script states a color of it again | R4 | `console_theme.md` T9, T10 |
| The scope's own colors do not change | R4, R7 | T7 for the shade; the colors: `scope.md` |
| Numbers in the console font; headings, button labels and running text in the default font | R4 | T28, T29 |
| The background and the text in the palette's colors | R4 | T27, T29 |
| Begin Monitoring is a primary button | R4 | T28 |
| The version is the project's | R3 | T4 |
| Every test of the earlier stages still passes | "Tests that exist already" | T1 to T25 |

### For a person to look at

1. Is the text easy to read over every one of the six shapes, `NATURAL` and `BROADCAST` above all?
2. Is the scope still worth looking at behind the shade, or is 0.6 too dark?
3. Does the moving scope help the title or distract from it? Is the change of shape every eight seconds too sudden?
4. Is it plain that Begin Monitoring is the button to press first, and do the other two still look like buttons over the dark scope?
5. Does the volume follow the slider while it is dragged, without clicks or gaps?
6. Is the change of track at Begin Monitoring and at Main Menu too abrupt?
7. Does a double click on Begin Monitoring or on Main Menu do only what one click does?
8. Does Quit close the window at once?
9. Do the tagline, `Music volume` and the credit draw too much attention now that they are as bright as the title?
10. Do the volume's value and the version look right in the console font, beside text in the regular one?
11. Can the focus be followed with Tab over the three buttons and the slider?

## Differences from the prototype

1. **A live scope** stands behind the title. (`hub/decisions.md`, "The title screen, the field manual and music".)
2. **Field Manual, Quit and the version** are new. (Same decision.)
3. **The credit is one line,** `Music by DSTechnician · Pixabay`. The prototype adds `(DRM-free)` and `See media/CREDITS.md`. (`hub/roadmap.md`, Stage 4.)
4. **The volume shown at first is the kept one.** The prototype always starts at 55. (Same decision.)
5. **Screens are made anew each time.** The prototype keeps both in a `QStackedWidget`, and starts a run by resetting the one play screen.
6. **New Game on the game-over message does not touch the music.** In the prototype that button calls `start_new_game`, which starts another gameplay track. (`hub/roadmap.md`, Stage 4.)
7. **No tooltip on the slider.** The prototype has `Adjust background music volume`; the caption says it.
8. **No gradients and no letter spacing.** The colours are the shared theme's. (`hub/decisions.md`, "The console look".)
9. **The second half of a double click is dropped** after a change of screen.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **How dark should the shade be?** Default: opacity 0.6. The owner judges by looking.
2. **Should the trace fade from one shape to the next?** Default: no, it changes at once.
3. **Should Quit ask first?** Default: no. Nothing is lost on the title screen.
4. **Should there be a way to the title screen during a run?** Default: no. The roadmap puts Main Menu on the game-over message only.
5. **Should the volume be adjustable during a run?** Default: no. The slider is on the title screen only, as in the prototype.
6. **Should Escape do something on the title screen?** Default: no.
7. **What if the title screen is built before the manual or the Main Menu button,** as the roadmap's order of work has it? Default: it is built without them, and what needs them waits for the order that adds them. The rules and the tests above say what holds in the end; this says what holds until then. A test not named here does not wait.

   **Until `scenes/field_manual.tscn` exists,** the title screen has no node `FieldManual`, and R8 waits. `FieldManualButton` is shown and disabled, so the rule in R5 that all three buttons are always enabled holds for the other two only. A `pressed` signal sent to it by code does nothing: `Content` stays visible.

   | Test | What waits | Expected until then |
   |---|---|---|
   | T6 | The name `FieldManual` | Every other name in the tree of R4 is found. The rest as it stands: a disabled button has the same size and place |
   | T16 | The manual in the last part, the two clicks on `FieldManualButton` | No manual opens, no run starts and `quit_action` is not called. The focus is still on `BeginMonitoring` after the first click, which App dropped, and on `FieldManualButton` after the second: a click gives a disabled button the focus and does not press it. This part needs Main Menu too, see below |
   | T20 | All of it | `FieldManualButton` is visible and disabled. After `pressed` is sent to it by code, `Content` is visible, the title screen is the same object, and there is no run, no quit and no new call |
   | T25 | Pressing Field Manual and closing the manual | Only Begin Monitoring and Quit are pressed: `begin_requested` and `quit_requested` sent once each, and the title screen stays as it was |

   T15 does not wait. In a trial in Godot 4.8 Tab, Up and Down stopped at a disabled button as at an enabled one, and Enter and Space did nothing on it.

   **Until `main_menu_requested` exists,** App does not connect it.

   | Test | What waits | Expected until then |
   |---|---|---|
   | T14 | Everything from the end of the run on | `music.volume()` is 30 at once, and the calls have one `set_volume` with 30, also after Begin Monitoring |
   | T16 | The last part, since its title screen is shown by Main Menu | The first two parts as they stand |
   | T19, T22 | All of it | Nothing: they are not run |
   | T24 | T19 in it | T17, T18 and the slider as they stand |
   | T25 | Pressing Main Menu | `scenes/play.tscn` loads by itself and its run ends without a script error; the play screen stays |

8. **Should the tagline, the volume caption and the credit be dim after all?** In Dim text they would have 4.2 to 1 where the trace passes behind them. Default: no, they are in Text. The other way is a darker shade: from an opacity of about 0.65 on, Dim text has more than 4.5 to 1, but the scope is fainter.
