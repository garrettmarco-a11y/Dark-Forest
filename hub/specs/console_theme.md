# The console look: palette, fonts, detection bands and the shared theme

What the console look is and how it is built in one place, so that every screen
takes it from there and a later stage inherits it.

Written from `hub/decisions.md` ("The console look"), Stage 5 of
`hub/roadmap.md`, `fonts/CREDITS.md`, for the map (R1a) from Stages 7 and 7b, and in `reference/darkforest.py`
`_apply_global_stylesheet`, `create_status_bars` and `TitleScreen.__init__`.

Owned by other specs, and only referred to here:

- `main_screen.md`: the play screen's nodes and sizes, the known-worlds panel, the game-over overlay and its run summary, and when the detection meter is redrawn.
- `turn_report.md`: the nodes, texts, size, time and fade of the turn report.
- `title_screen.md` and `field_manual.md`: the nodes, sizes and texts of those screens.
- `galactic_map.md`: the nodes, sizes, texts, shapes and drawing of the galactic map, the shading of a warm sector included (R14).
- `scope.md`, and R16 of `main_screen.md`: the colors of the scope and of the spectrum.

Which node takes which type variation is listed in R4 for the three screens and the map. If
the spec of a screen says otherwise about one of its own nodes, that spec wins.
What a variation looks like is decided only here.

## What the player sees

A dark blue-black screen with slightly lighter panels in thin borders. What is
read as data, that is the readout, the log, the list of known worlds and the
values, is in a monospace font. Headings, buttons and running text are in the regular font. One button on
a screen may be blue, the one that starts a run. Dimensional Collapse has a red
border. The detection meter is green, then amber, then red. Nothing glows or moves,
and only the turn report fades (`turn_report.md` R6).

## Files and classes

| File | Class | What it is |
|---|---|---|
| `scripts/ui/console_palette.gd` (new) | `ConsolePalette` | the thirteen colors, the thirteen of the map with the four opacities of its shading, and the two band numbers, as constants (R1, R1a, R5) |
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
| `PANEL` | `#1c1c2c` | 28, 28, 44 | panels, the readout, the log, the list of known worlds, ordinary buttons, the empty part of a meter, of the slider and of a scroll bar |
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
- The map has thirteen more colors and a list of opacities, in a group of their own (R1a).
- **These values stand in no other script under `scripts/` and in no scene.** Everything else names the constant or, better, takes the color from the theme.

**Not part of the palette, and unchanged:**

- the scope's and the spectrum's own colors, and the two colors of each `PhaseSample` in the manual, which come from the scope;
- the colors inside the readout's text and those of the signal title (`main_screen.md` R4);
- `#88ff88` and `#ff8888` for the ending's title;
- the black shade at 0.6 over the title screen's scope (`title_screen.md` R4).

### R1a. The colors of the galactic map

(**New.** Source: `hub/decisions.md`, "The galactic map"; `hub/roadmap.md`, Stage 7: "named
constants beside the palette". What each mark is and when it is drawn is in
`galactic_map.md`. The shading is from Stage 7b: `hub/roadmap.md`, "The map shades each
sector that has a live trace".)

They stand in `ConsolePalette`, after the palette, in a group of their own. **Eleven are
another name for a color of the palette** and are written so, for example
`const MAP_QUIET := TEXT`, so that no value stands twice and the map follows a change of the
palette. **Two have a value of their own,** `MAP_SIGNAL` and `MAP_HUNTER`. The owner
approved both on 2026-12-29, together with the rest of the twelve colors of Stage 7
(`hub/decisions.md`, "The galactic map"). Only the opacities of the shading, from Stage 7b,
are still **proposed for the owner**.

| Constant | Is | Value | Used for | On `BACKGROUND` | On `PANEL` |
|---|---|---|---|---|---|
| `MAP_LINE` | `BORDER` | `#4a4a62` | the rings and the sector lines | 2.2 | – |
| `MAP_RING_TEXT` | `DIM_TEXT` | `#a8a8bc` | the distances on the rings | 8.2 | – |
| `MAP_SECTOR_TEXT` | `TEXT` | `#ececf2` | the sector names | 16.3 | – |
| `MAP_POST` | `TEXT` | `#ececf2` | the listening post | 16.3 | 14.3 |
| `MAP_QUIET` | `TEXT` | `#ececf2` | a quiet known world | 16.3 | 14.3 |
| `MAP_EMERGING` | `CALM` | `#4caf7a` | a returned world, emerging when last seen | 7.0 | 6.2 |
| `MAP_DEVELOPING` | `AMBER` | `#e0a030` | a returned world, developing when last seen | 8.4 | 7.4 |
| `MAP_ADVANCED` | `DANGER` | `#d04848` | a returned world, advanced when last seen | 4.3 | 3.8 |
| `MAP_DESTROYED` | `DIM_TEXT` | `#a8a8bc` | a destroyed known world | 8.2 | 7.2 |
| `MAP_STRUCK` | `DISABLED_TEXT` | `#666680` | a world struck on first contact | 3.4 | 3.0 |
| `MAP_SIGNAL` | its own value, approved | `#5cc8e8` (92, 200, 232) | the signal on the scope, verified or not | 9.9 | 8.7 |
| `MAP_HUNTER` | its own value, approved | `#ff5c8a` (255, 92, 138) | the Hunter and its number | 6.5 | 5.7 |
| `MAP_WARM` | `AMBER` | `#e0a030` | the shading of a warm sector, always with an opacity of `MAP_WARM_OPACITIES` | below | below |

- The last two columns are the contrast, as in R4. The chart lies on `BACKGROUND`, the legend on `PANEL`; what is not in the legend has no second figure.
- **`MAP_STRUCK` has the lowest contrast of all marks,** as the owner asked for a dim one. The lines are lower still: they are the ground and carry no news of their own.
- **Why the stages use the detection meter's colors:** the reading is the same, calm, then a warning, then danger, and an advanced world does raise detection. In play a returned world is never emerging, so `MAP_EMERGING` is seen only in the legend.
- **Why two of their own:** no color of the palette is left for them that has no other meaning. The signal is a light cyan, apart from the blue of the primary buttons. The Hunter is a pinker and brighter red than `DANGER`, so that it is not taken for an advanced world; its shape and its number set it apart too.
- The rule of R1 holds for these two values too: they stand in no other script and in no scene.
- No theme type takes any of the thirteen. The map's drawing code names them.

**The shading of a warm sector** (`galactic_map.md` R14). `MAP_WARM` is opaque, like the
other names. How strongly it is drawn stands beside it, for 1, 2, 3 and 4 or more live
traces:

`const MAP_WARM_OPACITIES: Array[float] = [0.10, 0.16, 0.22, 0.28]`, **proposed for the owner.**

The color that is drawn is `MAP_WARM` with that alpha. The contrasts below are on
`BACKGROUND` with the shading over it. The first column is a cold sector.

| Live traces | none | 1 | 2 | 3 | 4 or more |
|---|---|---|---|---|---|
| Opacity | – | 0.10 | 0.16 | 0.22 | 0.28 |
| Drawn on `BACKGROUND`, as read from the picture | `#0e0e1a` | `#231c1c` | `#30251e` | `#3c2e1f` | `#483720` |
| **The shading itself** against a cold sector | – | 1.15 | 1.29 | 1.46 | 1.68 |
| The same on `PANEL` | – | 1.18 | 1.33 | 1.51 | 1.73 |
| `MAP_POST`, `MAP_QUIET` on it | 16.3 | 14.2 | 12.6 | 11.1 | 9.7 |
| `MAP_SIGNAL` | 9.9 | 8.6 | 7.7 | 6.8 | 5.9 |
| `MAP_DEVELOPING`, the same amber, opaque | 8.4 | 7.3 | 6.5 | 5.8 | 5.0 |
| `MAP_DESTROYED` | 8.2 | 7.1 | 6.4 | 5.6 | 4.9 |
| `MAP_EMERGING` | 7.0 | 6.1 | 5.5 | 4.8 | 4.2 |
| `MAP_HUNTER`, the dart | 6.5 | 5.7 | 5.1 | 4.4 | 3.9 |
| `MAP_ADVANCED` | 4.3 | 3.7 | 3.3 | 2.9 | 2.5 |
| **`MAP_STRUCK`**, the dimmest mark | 3.4 | 3.0 | 2.7 | 2.4 | **2.0** |
| `MAP_LINE`, the rings and lines | 2.2 | 1.9 | 1.7 | 1.5 | 1.3 |

- **Not touched by the shading:** the distances on the rings and the Hunter's number stand on boxes in `BACKGROUND`, and the sector names outside the rim. So no text loses any contrast.
- **What limits the strongest shade is `MAP_STRUCK`.** A strike on first contact leaves such a dot in the very sector it warms, so the two are usually seen together. At 0.28 the dot keeps 2.0; at 0.36 it would have 1.7, and the lines, at 1.1, would be gone.
- **What limits the weakest is that it must be seen.** At 0.10 it has 1.15 against a cold sector. That is little as a contrast, but the area is large and warm in color beside the blue-black ground.
- **The four are equal steps of 0.06,** and each shade has 1.12 to 1.15 against the one before. That shows where two warm sectors lie side by side. The exact number is in the hover line.
- **`MAP_DEVELOPING` cannot be taken for the shading.** It is the same amber at full strength, a small triangle on a wide dark area.
- **How they were found:** in a trial that is not part of the repository, in Godot 4.8. The map was drawn at 1280×720 and 1920×1080 with every kind of mark, the signal as a bar, with sectors at all four strengths and then with all eight at the strongest, and the colors were read from the picture. They agree with the worked-out mixture within 1 of 255 in each channel. The ratios are worked out from the mixture before it is rounded. In the pictures every mark, ring and line could be made out on the strongest shade.

### R2. One theme

- `ConsoleTheme.shared()` is a static function without arguments. It returns a `Theme`. The first call builds it; every later call returns **the same object**. Nobody changes it afterwards.
- It is built in code, from the constants of `ConsolePalette` and the two font files. There is no `.tres` file.
- **The root script of each screen sets it as the root's `theme`, in `_init()`:**

| Script | Reaches |
|---|---|
| `scripts/ui/title_screen.gd` | `scenes/title_screen.tscn` |
| `scripts/ui/main_screen.gd` | `scenes/main_screen.tscn`, and `scenes/play.tscn` through `PlayScreen`, which extends it and needs no line of its own |
| `scripts/ui/field_manual.gd` | `scenes/field_manual.tscn`, alone and inside the two other screens |
| `scripts/ui/galactic_map.gd` (Stage 7) | `scenes/galactic_map.tscn`, alone and inside the play screen |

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

**The rule for fonts.** The console font is for the readout, the log, the list of
known worlds, and every label that exists to show a value; such a label is **wholly** in it, words
included (`Turn: 1`, `Cost: 102 res`). A number inside a button label, a
heading or a sentence keeps the font of that label. So the price on an upgrade
button is in the default font.

Font sizes are those of the screens' own specs, repeated here so that the tables can
be read alone. The theme sets only its default size, 14 (R2); every other size is set
on the node or by a small theme on a container.

**The play screen**

| Nodes | Type or variation | Font size |
|---|---|---|
| `Background`, behind every region | `ScreenBackground` | – |
| `SignalPanel`, `ActionsPanel`, `LogPanel`, `KnownWorldsPanel`, `SecurityPanel`, `ResearchPanel`, `GameOverPanel`, `TurnReportPanel` | `PanelContainer` | – |
| `TurnLabel`, `ResourcesLabel`, `ThreatsLabel`, `ArchiveLabel` | `DataLabel` | 14 |
| the three `ValueLabel`s | `DataLabel` | 14 |
| `AttemptsLabel` | `DataLabel` | 14 |
| `DecoyStatus` | `DataLabel` | **12** |
| `ReportOutcome` of the turn report | `Label` | 14 |
| `ReportChanges` of the turn report | `DataLabel` | 14 |
| `CurrentLabel`, `QueueLabel` | `DataLabel` | 14 |
| `SummaryTurn`, `SummaryDetection`, `SummaryInternal`, `SummaryResources` | `DataLabel` | 14 |
| every detail label: of the five actions, of the choices and of the five security buttons | `DetailLabel` | **12** |
| the sub-heading `Actions`; the group titles `Quantum`, `Stealth`, `Relativistic`, `Dimensional`, `Core Systems` and `Unique Signals` | `CaptionLabel` | 14 |
| every other heading: of the meters and of the panels, `Known Worlds` included, `Weapons`, `Defensive`, `Special Projects`, `AnalyzerTitle`; `SignalTitle`, `GameOverText` | `Label` | 14 |
| `GameOverTitle` | `Label` | 32 |
| `Readout`, `LogText` | `ConsoleText` | 14 |
| `KnownWorldsText` | `ConsoleText` | **12** |
| `DimensionalCollapse` | `DangerButton` | 14 |
| `NewGameButton` | `PrimaryButton` | 14 |
| the upgrades, `CloseAnalyzer`, the six answers | `Button` | 12 |
| every other button, `MapButton`, `EmergencyCollapse` and `MainMenuButton` included | `Button` | 14 |
| the detection meter's `Bar` | `CalmBar`, `AmberBar` or `DangerBar` (R5) | – |
| the two other `Bar`s | `ProgressBar` | – |
| `GameOverShade`, behind `GameOverPanel` | `ShadePanel` | – |
| `Scope`, `Spectrum` | their own colors | – |

`AttemptsLabel` is there to show a value, the attempts left, so it is wholly in the
console font, the words after the number too. `QueueLabel` shows values that are
words, and stands beside values that are numbers.

**The turn report needs no variation of its own.** Its panel is a plain
`PanelContainer`: opaque, with the border of every panel, which sets it apart from the
dark scope behind it. The outcome is a sentence, so it is in the default font. The
changes are values, so they are in the console font. A rise and a fall have the same
color. While it fades, only the opacity of the whole node changes and no color of the
theme.

**Only `DimensionalCollapse` carries the danger accent.** The emergency collapse
among the failed-strike choices does not.

**The title screen**

| Nodes | Type or variation | Font size |
|---|---|---|
| `Background` | `ScreenBackground`. The scope covers it while `Content` is shown | – |
| `TitleLabel` | `Label` | 48 |
| `TaglineLabel`, `VolumeCaption` | `Label` | 16 |
| `CreditLabel` | `Label` | 14 |
| `VolumeValue` | `DataLabel` | 16 |
| `VersionLabel` | `DataLabel` | 14 |
| `BeginMonitoring` | `PrimaryButton` | 18 |
| `FieldManualButton`, `Quit` | `Button` | 18 |
| `VolumeSlider` | `HSlider` | – |
| `Scope`, `Shade` | their own colors | – |

The tagline and the two captions are not `CaptionLabel`: the trace of the scope passes
behind them, and dim text is too weak there (see "Contrast").

**The field manual**

| Nodes | Type or variation | Font size |
|---|---|---|
| `Background` | `ScreenBackground`, in place of the `ColorRect` in (26, 26, 31). It still catches the mouse | – |
| `ManualTitle` | `Label` | 20 |
| the four headings | `Label` | 18 |
| `ShapeName`, `SourceName` | `Label` | 16 |
| every other text but `PhaseLabel` | `Label`. The numbers in it stand in sentences | 14 |
| `PhaseLabel` | `Label`, in the default font; the scope's color, set on the node | 14 |
| `ShapeScope`, `PhaseSample` | the scope's colors | – |
| `Close` | `Button` | 14 |
| the bar of `Scroll` | `VScrollBar` | – |

**The galactic map** (`galactic_map.md` R12)

| Nodes | Type or variation | Font size |
|---|---|---|
| `Background` | `ScreenBackground`. It catches the mouse | – |
| `MapTitle` | `Label` | 20 |
| `Close` | `Button` | 14 |
| `LegendPanel` | `PanelContainer` | – |
| the eleven `LegendText`s | `Label`, running text | 14 |
| `HoverLine` | `DataLabel` | 14 |
| `Chart`, the eleven `LegendSample`s | no variation. They draw with the colors of R1a | drawn text, below |

Text that is drawn and not in a label is in the console font, the `font` of `DataLabel`,
taken from the theme: the sector names and the Hunter's number at size 14, on the chart and
in the legend, and the distances on the rings at size 12. The sizes are constants of the
drawing code. The map has no primary button, no `CaptionLabel` and no tooltip.

**Stage 7b adds one row to the legend,** `LegendWarm`, with a `LegendSample` and a
`LegendText` like the others. The shading is drawn by `Chart` and is no node. No type or
variation is added.

**Where each color appears**. The marks, the lines and the shading of the map are in R1a; for the rest the
map has `BACKGROUND` behind everything, behind the drawn numbers and in `Close` pressed;
`PANEL` in the legend and `Close`; `BORDER` round both, and in `Close` under the pointer;
and `TEXT` for the title, the legend, the hover line, the label of `Close` and the focus
ring.

| Constant | Play screen | Title screen | Field manual |
|---|---|---|---|
| `BACKGROUND` | the background; a pressed button | the background, behind the scope; a pressed button | the background; `Close` pressed |
| `PANEL` | panels, the turn report, readout, log, list of known worlds, buttons, empty meters, scroll bars | buttons, the empty part of the slider | `Close`, the scroll bar |
| `BORDER` | borders; a button under the pointer | the same; the filled part of the slider | the same as on the play screen |
| `TEXT` | the plain headings, values, the turn report, readout, log, list of known worlds, button labels, focus ring | all six labels, button labels, focus ring, the slider in use | all text, focus ring |
| `DIM_TEXT` | detail labels, the sub-heading and the group titles, two meters, scroll grabbers | – | the scroll grabber |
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
| `TEXT` on the brightest part of the title screen's shaded trace, (68, 68, 72) | 8.2 |
| `DIM_TEXT` on the same; no label has it there, because this is below 4.5 (`title_screen.md` R4) | 4.2 |
| `DISABLED_TEXT` on `DISABLED_FILL` | 2.5 |
| `CALM`, `AMBER`, `DANGER` on `PANEL` | 6.2, 7.4, 3.8 |
| `DANGER` on `DISABLED_FILL` (Dimensional Collapse disabled) | 3.2 |

The figures for the map's marks are in R1a.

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

The play screen may need at most 1280×720. The console font is wider than the default
(ten digits at size 14 are 85 wide instead of 80, and other letters differ more) and
exactly as high: a line is 20 in both, at size 14.

**`main_screen.md`, "Sizes", has the present figures:** the least size of the screen, and
what the readout and the log get. Those that stood here were measured before Stage 6b,
with texts and labels that are gone, and are not repeated. That the screen fits is
checked by T20 and by T3 of `main_screen.md`, not by comparing with a figure.

**How it is measured:** `get_combined_minimum_size()` of the root of `scenes/play.tscn` in
a `Control` of 1280×720, three frames after each change, with every upgrade button shown
with the longest of its labels, all five security buttons shown, and long values
(`Resources: 9999.9`, `Cost: 1000 res`, `100%`). That is wider than play can get.

**The width is decided by `Bottom`**, that is by the security panel and the
research panel together. For it to fit:

1. The side margin of a button is 3. Each pixel more made the screen 12 wider.
2. **Every detail label, those of the actions and of the choices included, and `DecoyStatus` have font size 12.** It is set on the nodes, as `theme_override_font_sizes/font_size` in the scene and by `action_view.gd` for the choices, and not in the theme (R2).

A change to a font, a margin or a text in `Bottom` needs a new measurement. The turn
report takes no space (`turn_report.md` R5).

**The list of known worlds** has font size 12. How many letters a line has room for is
in `main_screen.md`, "Sizes". The size is set on `KnownWorldsText`, as
`theme_override_font_sizes/normal_font_size`, and not in the theme (R2).

**The other two screens** need no more than before: `Layout` of the title screen
611×409, `ManualLayout` 980×72. In the manual all six shapes are still in view at
1280×720; they end at y 601.

**The galactic map** needs 748×605 (`galactic_map.md` R12, measured with the eleven rows of the
legend).

## What each screen has to change

For the orders that put the screens in the theme. **Which existing tests must follow
is listed in the spec of each screen**, under "Tests that exist already", and only
there.

| Screen | Change | Existing tests that must follow |
|---|---|---|
| Play | `_init()`; no `ScreenTheme`; the variations and font sizes of R4, `Background` included; the band at each redraw; `DetailLabel` at size 12 on the detail labels that `action_view.gd` makes; what the overlay leaves open, below | `main_screen.md`: the table under "These change in Stage 5" |
| Title | `_init()`; `Background`; the variations of R4 | `title_screen.md`: none |
| Manual | `_init()`; no `ManualTheme`; `Background` a `Panel` | `field_manual.md`: one, `test_t15_layout_at_three_sizes` |

**For Stage 6b** the play screen loses three status labels and a sub-heading, gains the
turn report, and shows shorter texts. No script of the theme or the palette changes, so
`tests/test_console_theme.gd` passes unchanged. These tests of the look must follow, in
the order that makes the change:

| Test in `tests/` | What it reads |
|---|---|
| `test_console_play_screen.gd`: the table `LOOKS`, for `test_main_t76_theme_t18_look_of_every_node` | the status labels, of which `DecoyStatus` stays; the sub-heading; the three nodes of the turn report |
| `test_console_play_screen.gd`: `test_main_t75_fonts_and_sizes` | the font size of a status label that goes; `DecoyStatus` takes its place |
| `test_console_play_screen.gd`: `_fill_to_the_widest`, for `test_theme_t20_least_size_of_the_screen` | the long values: a cost in `resources`, a meter with a word before its percentage |
| `test_main_screen_layout.gd`: the tables of regions and stand-in texts, for `test_every_named_node_is_in_its_region` and `test_texts` | the same nodes and texts |
| `test_play_screen.gd`: `STAND_INS` for `test_t40_first_redraw_replaces_every_stand_in`, `TURN_1_TEXTS` for `test_t4_texts_of_turn_1`, `_check_defense_status`, `_press_security_buttons` | the same |
| `test_status_view.gd`: `test_status_lines`, `test_t4_header_and_meters_on_turn_1`, `test_t5_header_and_meters_later`, `test_meters_are_held_at_0_to_100`, `test_t23_security_buttons_shown` | the same |

Tests that read only a changed text, such as a cost in `test_action_view.gd`, are in
`main_screen.md`; those that meet the new nodes of the turn report in `turn_report.md`.

**For Stage 7** the galactic map is added, and `MapButton` on the play screen. The theme
itself does not change: no new type or variation. These tests of the look must follow, each
in the order that makes the change:

| Test in `tests/` | What changes | With |
|---|---|---|
| `test_console_theme.gd`: the table `COLORS` | `MAP_SIGNAL` and `MAP_HUNTER` are added. T1, T8 and T9 read this table | the map's colors |
| `test_console_theme.gd`: `test_t1_palette` | a second table with the ten other names of R1a and the color each stands for. The names are known to the check for other constants; they are not in `COLORS`, or T9 would look for their values a second time | the map's colors |
| `test_console_theme.gd`: `MIN_SCENES` | 6 instead of 5 | the map's scene |
| `test_console_title_and_manual.gd`: `test_t10_no_look_is_typed_in_the_scenes` | the map's scene is searched too | the map's scene |
| `test_console_title_and_manual.gd`: `test_t14_the_shared_theme_from_the_start` | the map's scene by itself; then `GalacticMap` in `play.tscn` beside `FieldManual` | the map's scene; the play screen |
| `test_console_play_screen.gd`: the table `LOOKS`, for `test_main_t76_theme_t18_look_of_every_node` | `MapButton`, a plain `Button` at 14 | the play screen |
| `test_console_play_screen.gd`: `_outside_manual` | leaves out `GalacticMap` and what is in it, as it does the manual | the play screen |

T18 for the map is T38 of `galactic_map.md`, in the map's own test file. The tests of the
play screen that list its children, its buttons or its texts are in `main_screen.md`.

**For Stage 7b** the map gets its shading and the legend a row. The theme does not change.
These tests of the look must follow:

| Test in `tests/` | What changes | With |
|---|---|---|
| `test_console_theme.gd`: the table `MAP_NAMES`, for `test_t1_palette` | `MAP_WARM`, which stands for `AMBER`. It is not added to `COLORS`, or T9 would look for its value a second time | the shading |
| `test_console_theme.gd`: `test_t1_palette` | a check of `MAP_WARM_OPACITIES`, whose name is known to the check for other constants | the shading |
| `test_console_theme.gd` | T21 is new | the shading |

T8 and T9 stay as they are: no value is added. The tests of the map itself that change are
in `galactic_map.md`, "Existing tests that change in Stage 7b", its layout and its look (T18)
among them.

**The overlay is built before the play screen takes the theme** (`main_screen.md` R11).
`GameOverShade` already has the variation name `ShadePanel` then, but no theme that
knows it. This is left for the order of the play screen:

1. **The shade's color.** It comes with the theme, from `ShadePanel`. No color is set on the node or in the scene. A stand-in color or box the overlay was given goes.
2. **`GameOverPanel` without a style box of its own.** `GameOverStyle` goes, and the panel is a plain `PanelContainer`. Its 20 at the sides and 16 above and below come from a `MarginContainer` inside it (R3), if they do not yet.
3. **`NewGameButton` as a `PrimaryButton`.**

The part of T79 of `main_screen.md` that reads the shade's color can pass only then.
The four summary labels are `DataLabel` in the end, whichever order writes it; T18 here
and T76 of `main_screen.md` check it.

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
theme exist; **P**, **T**, **M** or **G** when the play screen, the title screen, the
manual or the galactic map uses them.

| # | Rule | Do | Expect | When |
|---|---|---|---|---|
| **Palette and theme** | | | | |
| T1 | R1, R1a, R5 | Read the constants of `ConsolePalette` | The thirteen colors of R1 and the thirteen of R1a, each component within 0.001; `SHADE` has alpha 0.92 and the others 1. The eleven of R1a that are another name equal the color they stand for. `MAP_WARM_OPACITIES` is 0.10, 0.16, 0.22 and 0.28. `DETECTION_BAND_AMBER` is 50, `DETECTION_BAND_RED` is 75. There are no other constants | A |
| T2 | R2 | Call `ConsoleTheme.shared()` twice | The same object, a `Theme`. Its default font size is 14, it has no default font, and `get_font_size_type_list()` is empty | A |
| T3 | R3 | Panels: read the `panel` box of `PanelContainer`, `ScreenBackground` and `ShadePanel` | Fill, border width, border color, radius and margins as in R3. The two variations have the base `Panel` | A |
| T4 | R3 | Labels: read font and color of `Label` and its three variations | As in R3. "Default" is the font of a `Label` without any theme; "console, Regular" is the object `load("res://fonts/JetBrainsMonoNL-Regular.woff2")` | A |
| T5 | R3 | `ConsoleText`: read its boxes, its color and its five fonts | As in R3. `bold_font` is the Bold file. The base fonts of the two leaned ones are the Regular and the Bold file, and their transform is that of R3 | A |
| T6 | R3 | Buttons: for `Button`, `PrimaryButton` and `DangerButton` read the boxes `normal`, `hover`, `pressed`, `disabled` and `focus`, the six label colors and the font | The table of R3, 3 types × 5 boxes. `DangerButton` has a border of 2 in `#d04848` in all four states, `disabled` included. The margins are 3, 4, 3, 4 in the four states. The ring has no fill, border 2 in `#ececf2` and expands by 2. The font is the default one. A `DangerButton` and a `Button` with the same text have the same minimum size | A |
| T7 | R3 | Meters, scroll bars and slider: read their boxes | As in R3. The fills of `ProgressBar`, `CalmBar`, `AmberBar` and `DangerBar` are `#a8a8bc`, `#4caf7a`, `#e0a030` and `#d04848`. The minimum width of a `VScrollBar` is 8 | A |
| **One place** | | | | |
| T8 | R1 | Give the search these samples, one at a time: `Color("#0e0e1a")`, `"#0E0E1A"`, `Color('0e0e1a')`, `[color=#0e0e1aff]`, `Color.hex(0x0e0e1aff)`, `Color(0.05490196, 0.05490196, 0.101960786, 1)`, `Color(0.055, 0.055, 0.102)`, `Color(14 / 255.0, 14/255.0, 26 / 255.0)`, `Color8(14, 14, 26)`, `Color8( 14,14,26 , 128)`. Then `#080812` and `Color(0.03137255, 0.03137255, 0.07058824, 0.92)`. Then these: `Color(0, 0, 0, 0.6)`, `#0e0e1b`, `Color8(8, 8, 14)`, `uid://b0e0e1a`, `Color(name, 0.5, 1)`, `BACKGROUND` | `BACKGROUND` once for each of the first ten; `SHADE` for the next two; nothing for the last six. From Stage 7 also `Color("#5cc8e8")` and `Color8(255, 92, 138)`: `MAP_SIGNAL` and `MAP_HUNTER` | A |
| T9 | R1, R1a | Search every `.gd` file under `scripts/` and every `.tscn` file under `scenes/`, subfolders too | In `console_palette.gd` each of the thirteen and the two values of R1a that are its own once. In every other file nothing. The test fails if it finds fewer than 6 scenes (5 before the map's) or 20 scripts, so that a wrong path does not pass | A, and always after |
| T10 | R1 | Look in every `.tscn` file for `Color(` and for sub-resources of the types `StyleBoxFlat` and `Theme` | The only `Color(` is the title screen's `Shade`, `Color(0, 0, 0, 0.6)`. There is no `StyleBoxFlat`. The only `Theme`s hold `default_font_size = 12` and nothing else | P, T, M, G |
| T11 | R5 | Look in every `.gd` file under `scripts/sim/` and `scripts/audio/` for `ConsolePalette`, `ConsoleTheme` and `DETECTION_BAND` | None | A, and always after |
| T12 | R3 | Work out the WCAG contrast of the label on the fill for a `Button`, enabled and disabled, from the colors read from the theme | Enabled at least 7 (it is 14.3). Disabled at most 3 (2.5), and at least 2, so that it can still be read. Enabled is at least 4 times disabled. For a `PrimaryButton`, enabled is at least 7 (9.4) and disabled as before | A |
| T13 | R2 | On a `Control` with the shared theme, put a `VBoxContainer` with a `Theme` that holds only `default_font_size` 12, and in it a `Button`, a `DangerButton` and a `DataLabel` | Font size 12 for all three. Boxes, colors and fonts are those of T4 and T6 | A |
| **On the screens** | | | | |
| T14 | R2 | Instantiate `title_screen.tscn`, `main_screen.tscn`, `play.tscn`, `field_manual.tscn` and `galactic_map.tscn`, each by itself. Read `theme` of the root before it enters the tree and after. Read it also for the manual inside the first and the third, and for the map inside the third | Always the object `ConsoleTheme.shared()` | T, P, P, M, G |
| T15 | R5 | In `play.tscn` set detection to 0, 49, 49.9, 50, 74, 74.9, 75, 100, then 74, then 49, with a redraw each time; read the color of the `fill` box of the detection meter's `Bar`, and its `ValueLabel` | `#4caf7a` for 0, 49 and 49.9 (`49%`); `#e0a030` for 50, 74 and 74.9 (`74%`); `#d04848` for 75 and 100; then `#e0a030`, then `#4caf7a`. The fills of the two other bars are `#a8a8bc` throughout | P |
| T16 | R4 | In `play.tscn` read the font of `Readout`, `LogText` and `KnownWorldsText` (`normal_font`), `TurnLabel`, `ResourcesLabel`, the three `ValueLabel`s, `AttemptsLabel`, `StealthProbeDetail` and `ScramblersDetail`; then of `SignalTitle`, a panel's `Heading`, the group title `Quantum`, `StealthProbe` and an upgrade button | The Regular file for the first group, the default font for the second | P |
| T17 | R4 | In `play.tscn` collect every button that has a border in `#d04848`: on a plain signal with enough resources, with 0 resources, during a failed-strike choice, and after an ending | Only `DimensionalCollapse`, each time. In the second and the fourth it is disabled. `EmergencyCollapse` is not among them | P |
| T18 | R4 | Read the variation and the font size of every node named in R4 | As in R4, where a node listed with its plain type has no variation. So `AttemptsLabel` and `VersionLabel` are `DataLabel`, the sub-heading `Actions` and the six group titles of the play screen are the only `CaptionLabel`s, and no label of the title screen or the manual is one. `NewGameButton` and `BeginMonitoring` are the only primary buttons. On the map `HoverLine` is the only `DataLabel`, and beside it only `Background` has a variation | P, T, M, G |
| T19 | R2 | On the play screen and on the title screen compare `get_theme_default_font()` of `Scope` and `Spectrum` with that of a `Control` without any theme | The same | P, T |
| T20 | R6 | Measure the minimum size of `main_screen.tscn` as R6 describes, in all four cases, with an empty list of known worlds and with one of 12 | At most 1280×720 each time | P |
| **The shading** | | | | |
| T21 | R1a | Lay `MAP_WARM` with each of the four opacities over `BACKGROUND` (`Color.blend`) and work out the WCAG contrast of the result against `BACKGROUND`, and of every mark's color and `MAP_LINE` against the result | The figures of the table in R1a within 0.06. The opacities rise. On every shade `MAP_STRUCK` has the lowest contrast of all marks, and at least 2.0; `MAP_DEVELOPING` has at least 4.5; `MAP_LINE` at least 1.3. Each shade has at least 1.1 against the one before, the first against `BACKGROUND` | A, from Stage 7b |

Tests of what the overlay, the title screen and the manual do are in their own
specs.

### Splitting the work

1. **The palette and the theme:** the two new scripts, with T1 to T9 and T11 to T13. No screen changes, and every earlier test passes unchanged.
2. **The overlay,** by `main_screen.md` R11 and with its tests, but for the part of T79 that
   reads the shade's color. It needs no theme.
3. **The play screen,** with what the overlay leaves open ("What each screen has to change"), and with T14 (`main_screen`, `play`), T15 to T17, T20, and its part of T10, T18 and T19.
4. **The title screen and the manual,** with the rest of T10, T14, T18 and T19.
5. **The map's colors** (R1a), with T1, T8 and T9, in the order that draws the marks (`galactic_map.md`, "Splitting the work"). The map's part of T10, T14 and T18 comes with its scene, and `MapButton` with the play screen's order.
6. **The shading** (R1a), with T1 and T21, in the order that `galactic_map.md` lists fifth.

3 depends on 1 and 2. 4 depends on 1 only. Until all are done, T10, T14, T18 and
T19 name only the screens that are ready.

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

### Stage 7 acceptance

| Line in `hub/roadmap.md`, Stage 7 | Rules | Tests |
|---|---|---|
| The map's colors are named constants beside the palette, with new ones proposed for the owner | R1a | T1, T9 |
| The view is in the console theme | R2, R4 | T14, T18; `galactic_map.md` T38 |
| A struck world is dimmer than the other marks | R1a | `galactic_map.md` T24 |

### Stage 7b acceptance

| Line in `hub/roadmap.md`, Stage 7b | Rules | Tests |
|---|---|---|
| The shading uses the palette's amber, translucent | R1a | T1; `galactic_map.md` T41 |
| The spec proposes the strengths for the owner | R1a, open question 12 | T1, T21 |
| The rest of the line on the map | – | `galactic_map.md`, "Stage 7b acceptance, the line on the map" |

### For a person to look at

1. Is the text easy to read, for an hour and not just at first sight? Above all the dim text of the sub-headings and under the buttons, and the details and `DecoyStatus` at size 12.
2. Do the readout and the log read better in the console font, or do the wider letters break too many lines?
3. Do panels, borders and background separate well on the owner's screen? The contrast between the three is low on purpose.
4. Do the meter's three colors read as calm, warning and danger? For someone who does not tell red from green, the number beside the bar must be enough.
5. Is the red border of Dimensional Collapse a warning, or does it look like an error? Is it still right when the button is disabled?
6. Is it plain at a glance which buttons can be pressed?
7. Can the focus be followed with Tab over all three screens, on the slider too?
8. Do buttons with 3 beside their text look cramped, as `Open Frequency Analyzer` and `Field Manual`?
9. Are the tagline, the volume caption and the credit on the title screen readable where the trace passes behind them?
10. Does the shading of a warm sector read at a glance, and do the marks on it stay easy to read, above all the dim dot of a struck world?

## Differences from the prototype

- Its buttons had a color each and a gradient. Here only the button that starts a run has a fill of its own, and only Dimensional Collapse an accent.
- Its header had cyan, gold, orange and blue values. Here all values are `TEXT`.
- Its disabled border was `#3a3a50`. Here it is `BORDER`, since the palette has no other.
- Its text had several near-whites (`#f4f4f8`, `#f0f0f6`, `#eeeef8`). Here there is one, `TEXT`.
- Its readout and log were in Courier New. Here they are in JetBrains Mono NL.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **What color fills the universe and the internal stability meter?** The owner gave bands to detection only. Default: `DIM_TEXT`, neutral, so that on the play screen green, amber and red speak of detection alone. On the map they also show the stage of a world (question 9).
2. **What fills an ordinary button under the pointer and while pressed?** The palette names no color for it. Default: `BORDER` and `BACKGROUND`. At rest it is `PANEL`, so on a panel only its border sets it apart.
3. **Should the price on an upgrade button be in the console font?** Default: no. A button has one font, and in the console font the research panel would be wider still.
4. **Should the emergency collapse carry the danger accent too?** It harms the universe as well. Default: no, as `hub/decisions.md` marks only Dimensional Collapse.
5. **Are the detail labels and `DecoyStatus` right at size 12?** At 14 the screen did not fit before Stage 6b. Default: yes, on every detail label, so that those of the actions look like those of Internal Security.
6. **Should the operator note stay slanted?** The console font has no italic file. Default: yes, the Regular letters leaned by Godot, so that the note is still set apart from the lines above it.
7. **Is `TEXT` on `PRIMARY_HOVER`, at 4.4, enough?** It is just under the 4.5 usually asked of small text, and only while the pointer is on the button. Default: yes; both values are the owner's.
8. **Should the turn report have a stronger border, or color a rise and a fall?** Default: no, it looks like every other panel. If it is easy to miss, a brighter border is the first thing to try.
9. **Should the three stages on the map use the detection meter's green, amber and red?** Default: yes. They mean the same there, calm, warning and danger, and the stages need no new color. Three colors of their own are the alternative.
10. **Settled: the two colors of the map's own,** `MAP_SIGNAL` `#5cc8e8` and `MAP_HUNTER` `#ff5c8a`. The owner approved them on 2026-12-29 (`hub/decisions.md`, "The galactic map").
11. **Is `MAP_STRUCK` too dim?** Its contrast is 3.4. Default: no. It is meant to stay in the background, and `DISABLED_TEXT` is the dimmest text color of the palette.
12. **Are the four opacities of the shading right,** 0.10, 0.16, 0.22 and 0.28? Default: yes, until the owner has seen them. If one trace is overlooked, raise the first; above 0.28 the dot of a struck world has less than 2.0.
