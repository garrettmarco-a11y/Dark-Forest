# The console look: palette, fonts, detection bands and the shared theme

What the console look is and how it is built in one place, so that every screen
takes it from there and a later stage inherits it.

Written from `hub/decisions.md` ("The console look"), Stage 5 of
`hub/roadmap.md`, `fonts/CREDITS.md`, and in `reference/darkforest.py`
`_apply_global_stylesheet`, `create_status_bars` and `TitleScreen.__init__`.

Owned by other specs, and only referred to here:

- `main_screen.md`: the play screen's nodes and sizes, the game-over overlay and its run summary, and when the detection meter is redrawn.
- `title_screen.md` and `field_manual.md`: the nodes, sizes and texts of those screens.
- `scope.md`, and R16 of `main_screen.md`: the colors of the scope and of the spectrum.

Which node takes which type variation is listed in R4 for all three screens. If
the spec of a screen says otherwise about one of its own nodes, that spec wins.
What a variation looks like is decided only here.

## What the player sees

A dark blue-black screen with slightly lighter panels in thin borders. What is
read as data, that is the readout, the log and the values, is in a monospace
font. Headings, buttons and running text are in the regular font. One button on
a screen may be blue, the one that starts a run. Dimensional Collapse has a red
border. The detection meter is green, then amber, then red. Nothing glows, moves
or fades.

## Files and classes

| File | Class | What it is |
|---|---|---|
| `scripts/ui/console_palette.gd` (new) | `ConsolePalette` | the thirteen colors and the two band numbers, as constants (R1, R5) |
| `scripts/ui/console_theme.gd` (new) | `ConsoleTheme` | builds the theme once and hands it out (R2, R3, R6) |
| `tests/test_console_theme.gd` (new) | – | the tests below |

Both classes extend `RefCounted` and are never instantiated. Nothing under
`fonts/`, `audio/`, `scripts/sim/` or in `project.godot` changes. There is no
autoload and no theme in the project settings.

## Rules

### R1. The palette

(Source: `hub/decisions.md`, "The console look". The first nine and the shade are
the prototype's; Calm, Amber and Danger are new.)

| Constant | Value | As 0 to 255 | Used for |
|---|---|---|---|
| `BACKGROUND` | `#0e0e1a` | 14, 14, 26 | behind everything; an ordinary button while it is pressed |
| `PANEL` | `#1c1c2c` | 28, 28, 44 | panels, the readout, the log, ordinary buttons, the empty part of a meter, of the slider and of a scroll bar |
| `BORDER` | `#4a4a62` | 74, 74, 98 | borders of panels, buttons and meters; an ordinary button under the pointer; the filled part of the slider |
| `TEXT` | `#ececf2` | 236, 236, 242 | running text, headings, button labels, values; the focus ring; a scroll bar's or the slider's part in use |
| `DIM_TEXT` | `#a8a8bc` | 168, 168, 188 | captions, details under buttons; the fill of the universe and the internal stability meter; a scroll bar's grabber |
| `DISABLED_TEXT` | `#666680` | 102, 102, 128 | a disabled button's label |
| `DISABLED_FILL` | `#2a2a38` | 42, 42, 56 | a disabled button |
| `PRIMARY` | `#0d3d6e` | 13, 61, 110 | Begin Monitoring, New Game |
| `PRIMARY_HOVER` | `#1a6ec0` | 26, 110, 192 | the same, under the pointer |
| `CALM` | `#4caf7a` | 76, 175, 122 | the detection meter below 50 |
| `AMBER` | `#e0a030` | 224, 160, 48 | the detection meter from 50 |
| `DANGER` | `#d04848` | 208, 72, 72 | the detection meter from 75; the border of Dimensional Collapse |
| `SHADE` | `#080812` at 92% | 8, 8, 18, alpha 0.92 | behind the game-over panel |

- Each is a `Color`. All but `SHADE` have alpha 1.
- **These values stand in no other script under `scripts/` and in no scene.** Everything else names the constant or, better, takes the color from the theme.

**Not part of the palette, and unchanged:**

- the scope's and the spectrum's own colors, and the two colors of each `PhaseSample` in the manual, which come from the scope;
- the colors inside the readout's text and those of the signal title (`main_screen.md` R4);
- `#88ff88` and `#ff8888` for the ending's title;
- the black shade at 0.6 over the title screen's scope (`title_screen.md` R4).

### R2. One theme

- `ConsoleTheme.shared()` is a static function without arguments. It returns a `Theme`. The first call builds it; every later call returns **the same object**. Nobody changes it afterwards.
- It is built in code, from the constants of `ConsolePalette` and the two font files. There is no `.tres` file.
- **The root script of each screen sets it as the root's `theme`, in `_init()`:**

| Script | Reaches |
|---|---|
| `scripts/ui/title_screen.gd` | `scenes/title_screen.tscn` |
| `scripts/ui/main_screen.gd` | `scenes/main_screen.tscn`, and `scenes/play.tscn` through `PlayScreen`, which extends it and needs no line of its own |
| `scripts/ui/field_manual.gd` | `scenes/field_manual.tscn`, alone and inside the two other screens |

- **Why `_init()`:** the theme is then there as soon as the scene is instantiated, before it enters the tree. `tests/test_main_screen_layout.gd` reads it there. With `_ready()`, `PlayScreen._ready()` would also have to call its parent's.
- The scenes' own themes `ScreenTheme` and `ManualTheme`, which hold only the font size 14, are removed.
- The two small themes with only `default_font_size = 12` (`SmallTheme` in `main_screen.tscn`) stay. Such a theme on a container gives that size and inherits all the rest. **So the shared theme sets no font size for any type**; only its default size is set. A size set for a type would win over the small theme.
- `App` draws nothing and takes no theme.

**Theme defaults:** `default_font_size` is 14. `default_font` is **not set**, so
Godot's own font stays the default, and `get_theme_default_font()` in the scope
and the spectrum returns what it did before.

**Confirmed in a trial** in Godot 4.8: each of the four scenes, instantiated by
itself, has the shared theme before and after it enters the tree. `CloseAnalyzer`,
under a small theme, has font size 12 and the shared theme's button and text
colors. The scope's default font is Godot's own.

### R3. Types and variations

A type variation is set with `theme_type_variation`, in the scene, or in the
script that makes the node. All boxes are `StyleBoxFlat` in one flat color,
without shadow. "Border 1" is the width on all four sides. An inner margin is the
`content_margin` of the box and **includes the border**. What a table leaves out
is Godot's default.

**Panels**

| Type | Base | `panel` box | Border | Corner radius | Inner margin |
|---|---|---|---|---|---|
| `PanelContainer` | – | `PANEL` | 1, `BORDER` | 3 | 0 |
| `ScreenBackground` | `Panel` | `BACKGROUND`, opaque | none | 0 | 0 |
| `ShadePanel` | `Panel` | `SHADE` | none | 0 | 0 |

- The inner margin of a `PanelContainer` is 0, as in Godot's default, because each panel of the play screen holds a `MarginContainer` of its own (6 left and right, 4 above, 6 below). Any margin here would be added to that. `GameOverPanel` has no such container today: its 20 and 16 come from a box in the scene that holds colors. That box goes, and a `MarginContainer` with the same numbers takes over.
- A plain `Panel` is not used and keeps Godot's default.

**Labels**

| Type | Base | Font | `font_color` |
|---|---|---|---|
| `Label` | – | default | `TEXT` |
| `DataLabel` | `Label` | console, Regular | `TEXT` |
| `DetailLabel` | `Label` | console, Regular | `DIM_TEXT` |
| `CaptionLabel` | `Label` | default | `DIM_TEXT` |

**`ConsoleText`** (base `RichTextLabel`)

| Item | Value |
|---|---|
| `normal` box | `PANEL`, border 1 in `BORDER`, corner radius 3, inner margin 6 left and right, 3 above and below |
| `focus` box | the focus ring, below |
| `default_color` | `TEXT` |
| `normal_font`, `mono_font` | `fonts/JetBrainsMonoNL-Regular.woff2` |
| `bold_font` | `fonts/JetBrainsMonoNL-Bold.woff2` |
| `italics_font` | a `FontVariation` of the Regular file, leaned by `Transform2D(Vector2(1, 0.2), Vector2(0, 1), Vector2.ZERO)`, the lean of Godot's own default |
| `bold_italics_font` | the same of the Bold file |

- **Bold text in the readout** is drawn with the Bold file, not thickened by Godot. Bold and regular letters are equally wide.
- The operator note is in `[i]`. There is no italic font file, so it is the Regular one, leaned. If `italics_font` were left out, the note would be in the default font.

**Buttons.** All have corner radius 3 and an inner margin of **3 left and right,
4 above and below**, in every state.

| State, box | `Button` | `PrimaryButton` | `DangerButton` |
|---|---|---|---|
| `normal` | `PANEL` | `PRIMARY` | `PANEL` |
| `hover` | `BORDER` | `PRIMARY_HOVER` | `BORDER` |
| `pressed` | `BACKGROUND` | `PRIMARY` | `BACKGROUND` |
| `disabled` | `DISABLED_FILL` | `DISABLED_FILL` | `DISABLED_FILL` |
| Border, in all four | 1, `BORDER` | 1, `BORDER` | 2, `DANGER` |
| `focus` | the focus ring | the same | the same |

- The label is `TEXT` in every enabled state: `font_color`, `font_hover_color`, `font_pressed_color`, `font_hover_pressed_color` and `font_focus_color`. Disabled it is `DISABLED_TEXT`: `font_disabled_color`. The font is the default one.
- An enabled primary button is pressed while the pointer is over it, so the change back from `PRIMARY_HOVER` to `PRIMARY` shows the press.
- The second pixel of the danger border lies inside the margin, so `DimensionalCollapse` is as large as an ordinary button.

**The focus ring.** Godot draws the `focus` box over the box of the state. It has
no fill (`draw_center` off), a border of 2 in `TEXT`, corner radius 5, and
reaches 2 beyond the button on each side (`expand_margin` 2), so it lies outside
the button's own border: a focused `DimensionalCollapse` still shows its red. The
ring needs 2 free pixels around a button. The smallest gap between two buttons is
4.

**Meters.** The bar's own percentage text is off, as before.

| Type | Base | `fill` box |
|---|---|---|
| `ProgressBar` (universe and internal stability) | – | `DIM_TEXT` |
| `CalmBar` | `ProgressBar` | `CALM` |
| `AmberBar` | `ProgressBar` | `AMBER` |
| `DangerBar` | `ProgressBar` | `DANGER` |

The `background` box is `PANEL`. Both boxes have a border of 1 in `BORDER`, corner
radius 3 and an inner margin of 1. At 0 nothing is filled.

**The other built-in controls**

| Control | Look |
|---|---|
| `VScrollBar`, `HScrollBar` | `scroll` box `PANEL`; `grabber` `DIM_TEXT`; `grabber_highlight` and `grabber_pressed` `TEXT`. No border, corner radius 4. Inner margins as in Godot's default, so that the bar stays 8 wide: 4 on all sides of the three grabbers; of `scroll`, 4 across the bar and 0 along it |
| `HSlider` (the volume) | `slider` box `PANEL` with a border of 1 in `BORDER`; `grabber_area` `BORDER`; `grabber_area_highlight` `TEXT`. Corner radius 4, inner margin 4. The round grabber is Godot's default picture, which is near white |
| Tooltips | Godot's default. The game has none |
| Separators | Godot's default. The game has none |
| `ScrollContainer` | Godot's default: it draws nothing |

A slider has no focus box. Godot shows `grabber_area_highlight` while it has the
focus or the pointer, so the filled part goes from `BORDER` to `TEXT`. That is how
the focus is seen there.

### R4. Which font and color, where

**The rule for fonts.** The console font is for the readout, the log, and every
label that exists to show a value; such a label is **wholly** in it, words
included (`Turn: 1`, `Loyalty: 80%`, a cost). A number inside a button label, a
heading or a sentence keeps the font of that label. So the price on an upgrade
button is in the default font.

**The play screen**

| Nodes | Type or variation |
|---|---|
| the background, behind every region | `ScreenBackground` |
| `SignalPanel`, `ActionsPanel`, `LogPanel`, `SecurityPanel`, `ResearchPanel`, `GameOverPanel` | `PanelContainer` |
| `TurnLabel`, `ResourcesLabel`, `ThreatsLabel`, `ArchiveLabel` | `DataLabel` |
| the three `ValueLabel`s | `DataLabel` |
| `ScramblerStatus`, `PoliceStatus`, `RetrievalStatus`, `DecoyStatus` | `DataLabel`, font size 12 (R6) |
| `CurrentLabel`, `QueueLabel` | `DataLabel` |
| the values of the run summary | `DataLabel` |
| the detail labels of actions and choices | `DetailLabel` |
| the detail labels of the five security buttons | `DetailLabel`, font size 12 (R6) |
| `Readout`, `LogText` | `ConsoleText` |
| every heading and group title, `SignalTitle`, `AnalyzerTitle`, `AttemptsLabel`, `GameOverTitle`, `GameOverText` | `Label` |
| `DimensionalCollapse` | `DangerButton` |
| `NewGameButton` | `PrimaryButton` |
| every other button, `EmergencyCollapse` and the upgrades included | `Button` |
| the detection meter's `Bar` | `CalmBar`, `AmberBar` or `DangerBar` (R5) |
| the two other `Bar`s | `ProgressBar` |
| the shade behind `GameOverPanel` | `ShadePanel` |
| `Scope`, `Spectrum` | their own colors |

`AttemptsLabel` is a sentence with a number in it. `PoliceStatus` and `QueueLabel`
show values that are words, and stand beside values that are numbers.

**Only `DimensionalCollapse` carries the danger accent.** The emergency collapse
among the failed-strike choices does not.

**The title screen**

| Nodes | Type or variation |
|---|---|
| `TitleLabel` | `Label` |
| `TaglineLabel`, `VolumeCaption`, `CreditLabel` | `CaptionLabel` |
| `VolumeValue` | `DataLabel` |
| `VersionLabel` | `DetailLabel` |
| `BeginMonitoring` | `PrimaryButton` |
| `FieldManualButton`, `Quit` | `Button` |
| `VolumeSlider` | `HSlider` |
| `Scope`, `Shade` | their own colors. They cover the window, so no `ScreenBackground` would be seen |

**The field manual**

| Nodes | Type or variation |
|---|---|
| `Background` | `ScreenBackground`, in place of the `ColorRect` in (26, 26, 31). It still catches the mouse |
| every text but `PhaseLabel` | `Label`. The numbers in it stand in sentences |
| `PhaseLabel`, `PhaseSample` | the default font; the scope's colors |
| `Close` | `Button` |
| the bar of `Scroll` | `VScrollBar` |

**Where each color appears**

| Constant | Play screen | Title screen | Field manual |
|---|---|---|---|
| `BACKGROUND` | the background; a pressed button | a pressed button | the background; `Close` pressed |
| `PANEL` | panels, readout, log, buttons, empty meters, scroll bars | buttons, the empty part of the slider | `Close`, the scroll bar |
| `BORDER` | borders; a button under the pointer | the same; the filled part of the slider | the same as on the play screen |
| `TEXT` | headings, values, readout, log, button labels, focus ring | title, button labels, `VolumeValue`, focus ring, the slider in use | all text, focus ring |
| `DIM_TEXT` | detail labels, two meters, scroll grabbers | tagline, volume caption, credit, version | the scroll grabber |
| `DISABLED_TEXT`, `DISABLED_FILL` | disabled buttons | – (all three are always enabled) | – |
| `PRIMARY`, `PRIMARY_HOVER` | `NewGameButton` | `BeginMonitoring` | – |
| `CALM`, `AMBER` | the detection meter | – | – |
| `DANGER` | the detection meter, `DimensionalCollapse` | – | – |
| `SHADE` | behind `GameOverPanel` | – | – |

**Contrast**, as the WCAG ratio, so that a change of a value can be judged:

| Pair | Ratio |
|---|---|
| `TEXT` on `PANEL`, on `BACKGROUND` | 14.3, 16.3 |
| `TEXT` on `BORDER` (button under the pointer) | 7.3 |
| `TEXT` on `PRIMARY`, on `PRIMARY_HOVER` | 9.4, 4.4 |
| `DIM_TEXT` on `PANEL`, on `BACKGROUND` | 7.2, 8.2 |
| `DIM_TEXT` on the brightest part of the title screen's shaded trace, (68, 68, 72) | 4.2 |
| `DISABLED_TEXT` on `DISABLED_FILL` | 2.5 |
| `CALM`, `AMBER`, `DANGER` on `PANEL` | 6.2, 7.4, 3.8 |
| `DANGER` on `DISABLED_FILL` (Dimensional Collapse disabled) | 3.2 |

### R5. The detection bands

- `ConsolePalette.DETECTION_BAND_AMBER` is 50 and `DETECTION_BAND_RED` is 75.
- They go by **the detection shown**: its fraction dropped, then held to 0 to 100 (`main_screen.md` R3).

| Detection shown | Variation of the detection meter's `Bar` |
|---|---|
| below 50 | `CalmBar` |
| 50 to 74 | `AmberBar` |
| 75 and above | `DangerBar` |

- So 49.9 is shown as `49%` and is calm; 74.9 is `74%` and amber.
- The screen sets the variation at each redraw, in both directions: detection that falls from 75 to 74 is amber again. The change is immediate, without a fade.
- **No rule reads the bands or the palette.** Nothing in `scripts/sim/` or `scripts/audio/` names `ConsolePalette`, `ConsoleTheme` or either number's constant, and neither number is in `scripts/sim/balance.gd`. The bands are for the eye only.
- The prototype's meter had one color, and its two stability meters changed color at limits of their own (`_update_ui`). Neither is kept.

### R6. The play screen must still fit

The play screen may need at most 1280×720. Before this look it needed 1263×707.
The console font is wider than the default (ten digits at size 14 are 85 wide
instead of 80, and other letters differ more) and exactly as high: a line is 20
in both, at size 14.

**Measured** in Godot 4.8, headless, in a temporary copy of the project with the
theme of R3 and the variations of R4. The figure is
`get_combined_minimum_size()` of the root of `scenes/main_screen.tscn`, in a
`Control` of 1280×720, three frames after each change. As for the figures in
`main_screen.md`, every upgrade button is shown with the longest of its labels,
all five security buttons are shown, and the values are long ones
(`Resources: 9999.9`, `Cost: 1000.0 resources`, `Stability: 100%`). That is wider
than play can get. The same script without the theme gives 1263×707, the figure
`main_screen.md` has.

| Analyzer panel | Special Projects shown | Special Projects hidden |
|---|---|---|
| closed | 1272×671 | 1272×577 |
| open | **1272×707** | 1272×613 |

**The width is decided by `Bottom`**, that is by the security panel and the
research panel together. No inner margin is enough by itself, so two things are
needed:

| Side margin of a button | The nine labels at 14 | The nine labels at 12 |
|---|---|---|
| 4 (Godot's default) | 1335 | 1284 |
| **3** | 1323 | **1272** |
| 2 | 1311 | 1260 |

1. The side margin of a button is 3.
2. **The nine labels in the console font in `SecurityPanel` have font size 12:** `ScramblerStatus`, `PoliceStatus`, `RetrievalStatus`, `DecoyStatus`, `ScramblersDetail`, `SecretPoliceDetail`, `RetrievalTeamDetail`, `BuildDecoyDetail`, `EmergencyTeleportDetail`. The size is set in the scene on these nodes, as `theme_override_font_sizes/font_size`, and not in the theme (R2).

8 pixels are left. A change to a font, a margin or a text in `Bottom` needs a new
measurement.

**The readout and the log.** `Readout` keeps its place, 563×149 at 1280×720 with
Special Projects shown. With 3 above and below, 143 are left for text: seven whole
lines, as before. The log has room for about 31 letters a line.

- **The suppression line of the spy's block now wraps.** `Tech suppression: target suppressed — strikes on this signal add no detection` was 530 wide in the default font; in the console font it takes two lines, with any side margin that was tried (4 and 6). The probe's and the spy's block together are then eight lines, 160 high, and no longer both whole in the readout at that size. With Special Projects hidden (243 high) they are. T11 and T73 of `main_screen.md` ask for both whole and for one line, so **`main_screen.md` has to change that**. The readout is still at its end after a spy, so the spy's whole block is in view.

**The other two screens** need no more than before: `Layout` of the title screen
611×409, `ManualLayout` 980×72. In the manual all six shapes are still in view at
1280×720; they end at y 601.

## What each screen has to change

For the orders that put the screens in the theme. In the trial all this was done
with the numbers above. Of the tests that existed then, only three failed, and
each reads something this look replaces.

| Screen | Change | Existing test that must follow |
|---|---|---|
| Play | `_init()`; no `ScreenTheme`; the variations of R4; font size 12 on the nine labels; the band at each redraw; `DetailLabel` on the detail labels that `action_view.gd` makes | – |
| Play | a `ScreenBackground` that fills the window. In the trial it was a child of `MainScreen` before `Content` | `test_content_holds_every_region` expects one child, and `test_hidden_content_leaves_nothing_visible` expects nothing visible with `Content` hidden (`tests/test_main_screen_layout.gd`). `main_screen.md` says where the node stands and what these two then check |
| Play | `GameOverPanel` without its own box `GameOverStyle` | `test_sizes_and_overlay` reads that box. It reads the box of the theme instead |
| Title | `_init()`; the variations of R4 | – |
| Manual | `_init()`; no `ManualTheme`; `Background` a `Panel` | `test_t15_layout_at_three_sizes` reads a `ColorRect` (`tests/test_field_manual_window.gd`) |

## Edge cases

1. **A screen is loaded by itself,** or `ConsoleTheme.shared()` is first called by a test. The theme is built then. The order of the calls makes no difference.
2. **The manual is inside another screen.** Its root has the theme too, the same object, so nothing changes.
3. **`main_screen.tscn` is instantiated and never enters the tree.** The theme is set all the same.
4. **`theme` is left in a scene.** In the trial `_init()` won over it. It is still removed, so that nobody takes it for the one in use.
5. **Detection above 100 or below 0:** the bar is `DangerBar` or `CalmBar`.
6. **New Game after an ending at 100% detection:** the first redraw makes the bar `CalmBar`.
7. **A disabled button under the pointer** looks disabled. **A focused button that becomes disabled** may keep the ring, as Godot does by default.
8. **A sign that the console font lacks** is taken from the system's fonts by Godot. Both files have `—`, `–`, `·`, `…` and `─`, which the readout and the log use.
9. **A signal title in color** is an override on `SignalTitle` over the theme's `TEXT`. Without the override it is `TEXT` again.

## How to test

### Setting up

In `tests/test_console_theme.gd`. The runner is described in `main_screen.md`,
"How to test". To read a type's look, put a node of the base type with the
variation set, and with `theme = ConsoleTheme.shared()`, in the tree, and use
`get_theme_stylebox`, `get_theme_color` and `get_theme_font`. Free it afterwards.

Expected colors are written in the test as literals from R1, not read from
`ConsolePalette`. The test files are not searched by T9.

**The search** is a function that takes a text and returns the palette colors in
it. T8 proves it, T9 uses it. It finds:

- **hex:** six hex digits in any case, with or without `#` or `0x`, alone or followed by two more for alpha, with no other letter or digit directly before or after;
- **numbers:** `Color(…)` and `Color8(…)` with at least three arguments whose first three are numbers or plain arithmetic, such as `14 / 255.0`. A `Color` component counts as `round(c × 255)`, a `Color8` component as it is. Alpha is ignored.

### Tests

The last column says when a test can pass: **A** as soon as the palette and the
theme exist; **P**, **T** or **M** when the play screen, the title screen or the
manual uses them.

| # | Rule | Do | Expect | When |
|---|---|---|---|---|
| **Palette and theme** | | | | |
| T1 | R1, R5 | Read the constants of `ConsolePalette` | The thirteen colors of R1, each component within 0.001; `SHADE` has alpha 0.92 and the others 1. `DETECTION_BAND_AMBER` is 50, `DETECTION_BAND_RED` is 75. There are no other constants | A |
| T2 | R2 | Call `ConsoleTheme.shared()` twice | The same object, a `Theme`. Its default font size is 14, it has no default font, and `get_font_size_type_list()` is empty | A |
| T3 | R3 | Panels: read the `panel` box of `PanelContainer`, `ScreenBackground` and `ShadePanel` | Fill, border width, border color, radius and margins as in R3. The two variations have the base `Panel` | A |
| T4 | R3 | Labels: read font and color of `Label` and its three variations | As in R3. "Default" is the font of a `Label` without any theme; "console, Regular" is the object `load("res://fonts/JetBrainsMonoNL-Regular.woff2")` | A |
| T5 | R3 | `ConsoleText`: read its boxes, its color and its five fonts | As in R3. `bold_font` is the Bold file. The base fonts of the two leaned ones are the Regular and the Bold file, and their transform is that of R3 | A |
| T6 | R3 | Buttons: for `Button`, `PrimaryButton` and `DangerButton` read the boxes `normal`, `hover`, `pressed`, `disabled` and `focus`, the six label colors and the font | The table of R3, 3 types × 5 boxes. `DangerButton` has a border of 2 in `#d04848` in all four states, `disabled` included. The margins are 3, 4, 3, 4 in the four states. The ring has no fill, border 2 in `#ececf2` and expands by 2. The font is the default one. A `DangerButton` and a `Button` with the same text have the same minimum size | A |
| T7 | R3 | Meters, scroll bars and slider: read their boxes | As in R3. The fills of `ProgressBar`, `CalmBar`, `AmberBar` and `DangerBar` are `#a8a8bc`, `#4caf7a`, `#e0a030` and `#d04848`. The minimum width of a `VScrollBar` is 8 | A |
| **One place** | | | | |
| T8 | R1 | Give the search these samples, one at a time: `Color("#0e0e1a")`, `"#0E0E1A"`, `Color('0e0e1a')`, `[color=#0e0e1aff]`, `Color.hex(0x0e0e1aff)`, `Color(0.05490196, 0.05490196, 0.101960786, 1)`, `Color(0.055, 0.055, 0.102)`, `Color(14 / 255.0, 14/255.0, 26 / 255.0)`, `Color8(14, 14, 26)`, `Color8( 14,14,26 , 128)`. Then `#080812` and `Color(0.03137255, 0.03137255, 0.07058824, 0.92)`. Then these: `Color(0, 0, 0, 0.6)`, `#0e0e1b`, `Color8(8, 8, 14)`, `uid://b0e0e1a`, `Color(name, 0.5, 1)`, `BACKGROUND` | `BACKGROUND` once for each of the first ten; `SHADE` for the next two; nothing for the last six | A |
| T9 | R1 | Search every `.gd` file under `scripts/` and every `.tscn` file under `scenes/`, subfolders too | In `console_palette.gd` each of the thirteen once. In every other file nothing. The test fails if it finds fewer than 5 scenes or 20 scripts, so that a wrong path does not pass | A, and always after |
| T10 | R1 | Look in every `.tscn` file for `Color(` and for sub-resources of the types `StyleBoxFlat` and `Theme` | The only `Color(` is the title screen's `Shade`, `Color(0, 0, 0, 0.6)`. There is no `StyleBoxFlat`. The only `Theme`s hold `default_font_size = 12` and nothing else | P, T, M |
| T11 | R5 | Look in every `.gd` file under `scripts/sim/` and `scripts/audio/` for `ConsolePalette`, `ConsoleTheme` and `DETECTION_BAND` | None | A, and always after |
| T12 | R3 | Work out the WCAG contrast of the label on the fill for a `Button`, enabled and disabled, from the colors read from the theme | Enabled at least 7 (it is 14.3). Disabled at most 3 (2.5), and at least 2, so that it can still be read. Enabled is at least 4 times disabled. For a `PrimaryButton`, enabled is at least 7 (9.4) and disabled as before | A |
| T13 | R2 | On a `Control` with the shared theme, put a `VBoxContainer` with a `Theme` that holds only `default_font_size` 12, and in it a `Button`, a `DangerButton` and a `DataLabel` | Font size 12 for all three. Boxes, colors and fonts are those of T4 and T6 | A |
| **On the screens** | | | | |
| T14 | R2 | Instantiate `title_screen.tscn`, `main_screen.tscn`, `play.tscn` and `field_manual.tscn`, each by itself. Read `theme` of the root before it enters the tree and after. Read it also for the manual inside the first and the third | Always the object `ConsoleTheme.shared()` | T, P, P, M |
| T15 | R5 | In `play.tscn` set detection to 0, 49, 49.9, 50, 74, 74.9, 75, 100, then 74, then 49, with a redraw each time; read the color of the `fill` box of the detection meter's `Bar`, and its `ValueLabel` | `#4caf7a` for 0, 49 and 49.9 (`49%`); `#e0a030` for 50, 74 and 74.9 (`74%`); `#d04848` for 75 and 100; then `#e0a030`, then `#4caf7a`. The fills of the two other bars are `#a8a8bc` throughout | P |
| T16 | R4 | In `play.tscn` read the font of `Readout` and `LogText` (`normal_font`), `TurnLabel`, `ResourcesLabel`, the three `ValueLabel`s, `StealthProbeDetail` and `ScramblersDetail`; then of `SignalTitle`, a panel's `Heading`, `AttemptsLabel`, `StealthProbe` and an upgrade button | The Regular file for the first group, the default font for the second | P |
| T17 | R4 | In `play.tscn` collect every button that has a border in `#d04848`: on a plain signal with enough resources, with 0 resources, during a failed-strike choice, and after an ending | Only `DimensionalCollapse`, each time. In the second and the fourth it is disabled. `EmergencyCollapse` is not among them | P |
| T18 | R4 | Read the variation of every node named in R4 | As in R4. `NewGameButton` and `BeginMonitoring` are the only primary buttons | P, T, M |
| T19 | R2 | On the play screen and on the title screen compare `get_theme_default_font()` of `Scope` and `Spectrum` with that of a `Control` without any theme | The same | P, T |
| T20 | R6 | Measure the minimum size of `main_screen.tscn` as R6 describes, in all four cases | At most 1280×720 each time | P |

Tests of what the overlay, the title screen and the manual do are in their own
specs.

### Splitting the work

1. **The palette and the theme:** the two new scripts, with T1 to T9 and T11 to T13. No screen changes, and every earlier test passes unchanged.
2. **The play screen,** with T14 (`main_screen`, `play`), T15 to T17, T20, and its part of T10, T18 and T19.
3. **The title screen and the manual,** with the rest of T10, T14, T18 and T19.

2 and 3 depend on 1 and not on each other. Until all are done, T10, T14, T18 and
T19 name only the screens that are ready. The overlay can be an order of its own
after 2.

### Stage 5 acceptance

| Line in `hub/roadmap.md`, Stage 5 | Rules | Tests |
|---|---|---|
| One theme, from one place, in all the scenes | R2 | T2, T14 |
| One palette: every color a named constant in one file; no screen script and no scene states one again | R1 | T1, T8, T9, T10 |
| The scope's colors and the ending's title colors do not change | R1 | the existing tests of `scope.md`; the title: `main_screen.md` |
| The fonts: readout, log, values, costs and numbers; headings, buttons and running text | R3, R4 | T4, T5, T16; `VolumeValue` and the version: T18 and `title_screen.md` |
| Panels and buttons in the palette's colors; the two primary buttons; disabled plainly dimmer | R3, R4 | T3, T6, T12, T18; the manual's background: `field_manual.md` |
| Three detection bands at 49, 50, 74 and 75; the constants beside the palette | R5 | T1, T11, T15 |
| Dimensional Collapse carries the danger accent, enabled or not, and no other action does | R3, R4 | T6, T17 |
| The game-over overlay: the shade, the clicks, the title's size, the two buttons | R3 for `ShadePanel` | T3; the rest: `main_screen.md` |
| The run summary | – | `main_screen.md` |
| Nothing of the overlay during a run | – | `main_screen.md` |
| The manual opens and closes without changing a run | – | `field_manual.md`, `main_screen.md` |
| Every earlier test still passes, after its spec is revised | "What each screen has to change", R6 | the whole suite |
| The balance check is unchanged | R5 | T11, and both blocks of the balance check |
| Nothing under `fonts/` or `audio/` changes, nor `config/version` | Files and classes | the changed files of each order |

### For a person to look at

1. Is the text easy to read, for an hour and not just at first sight? Above all the dim text under the buttons, and the nine labels at size 12.
2. Do the readout and the log read better in the console font, or do the wider letters break too many lines?
3. Do panels, borders and background separate well on the owner's screen? The contrast between the three is low on purpose.
4. Do the meter's three colors read as calm, warning and danger? For someone who does not tell red from green, the number beside the bar must be enough.
5. Is the red border of Dimensional Collapse a warning, or does it look like an error? Is it still right when the button is disabled?
6. Is it plain at a glance which buttons can be pressed?
7. Can the focus be followed with Tab over all three screens, on the slider too?
8. Do buttons with 3 beside their text look cramped, as `Open Frequency Analyzer` and `Field Manual`?
9. Is the dim text on the title screen readable where the trace passes behind it?

## Differences from the prototype

- Its buttons had a color each and a gradient. Here only the button that starts a run has a fill of its own, and only Dimensional Collapse an accent.
- Its header had cyan, gold, orange and blue values. Here all values are `TEXT`.
- Its disabled border was `#3a3a50`. Here it is `BORDER`, since the palette has no other.
- Its text had several near-whites (`#f4f4f8`, `#f0f0f6`, `#eeeef8`). Here there is one, `TEXT`.
- Its readout and log were in Courier New. Here they are in JetBrains Mono NL.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **What color fills the universe and the internal stability meter?** The owner gave bands to detection only. Default: `DIM_TEXT`, neutral, so that green, amber and red speak of detection alone.
2. **What fills an ordinary button under the pointer and while pressed?** The palette names no color for it. Default: `BORDER` and `BACKGROUND`. At rest it is `PANEL`, so on a panel only its border sets it apart.
3. **Should the price on an upgrade button be in the console font?** Default: no. A button has one font, and in the console font the research panel would be wider still.
4. **Should the emergency collapse carry the danger accent too?** It harms the universe as well. Default: no, as `hub/decisions.md` marks only Dimensional Collapse.
5. **Are nine labels at size 12 in Internal Security right?** Without them the play screen needs 1323 of 1280. Default: yes. The other ways are shorter texts, such as `Scramblers: 0 / 3`, or a new layout, which Stage 5 leaves out.
6. **Should the operator note stay slanted?** The console font has no italic file. Default: yes, the Regular letters leaned by Godot, so that the note is still set apart from the lines above it.
7. **Is `TEXT` on `PRIMARY_HOVER`, at 4.4, enough?** It is just under the 4.5 usually asked of small text, and only while the pointer is on the button. Default: yes; both values are the owner's.
