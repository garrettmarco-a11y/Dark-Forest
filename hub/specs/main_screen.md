# The main screen

The screen a run is played on: Godot `Control` nodes, text and buttons, an animated
scope and a frequency analyzer, on which a run can be played from the first
signal to an ending and started again. It is reached from the title screen
(`title_screen.md`). The field manual and the galactic map can be opened over it. An ending covers it
with a message that leads into another run or back to the title screen.

Labels are from `reference/darkforest.py` unless marked **new** or **changed**.
"Source" lines name the function a label or behaviour was read from.
`hub/decisions.md` overrides the prototype, and research follows
`research_and_upgrades.md` and not the prototype.

The rules, and the words of every message, belong to other specs. This one says
where they appear and which buttons can be pressed:

- `signals.md`: the base readout, and the sector of a signal. `reconnaissance.md`: the probe and spy blocks.
- `scope.md`: the trace, its themes, its movement, and all drawing inside the scope.
- `analyzer.md`: the spectrum, the answers, what they do, when the analyzer is closed, and the verified block.
- `archive.md`: Do Nothing, and the archive counts.
- `weapons.md`: cost, effectiveness, strikes, the failed-strike choice, and the traces a strike leaves in its sector (its R17), with the class `SectorTraces`.
- `research_and_upgrades.md`: upgrade ids, states, prices, turns left, and when queueing is refused. The labels are here (R9).
- `internal_security.md`: the five security actions and their status texts.
- `hunters.md`: Hunters and the signal panel's title. `anomalies.md`: anomalies and their choices.
- `turn_and_endings.md`: the turn, the log's entries, the endings and their words.
- `known_worlds.md`: which worlds are on the list, how they develop, broadcast and return, and which of it may be shown.
- `turn_report.md`: the panel that sums up a turn that has ended. Here only where its node stands in the tree.
- `title_screen.md`: the launch scene, the title screen, and the ways between the screens.
- `field_manual.md`: everything inside the manual, and how it is closed.
- `galactic_map.md`: everything inside the map, what it marks, and the keys that close it. Here only how it is opened and what happens around it (R18a).
- `console_theme.md`: the look. The palette, the two fonts, the theme and its type variations: what a color, a font or a variation is stands there, and here only which part has which.
- `music.md`: the music. This screen knows nothing about it.

## What the player sees and does

The game opens on the title screen. Begin Monitoring brings the player here, with a
run already started: turn 1, a signal on the scope.

From top to bottom the player sees the figures of the run, three meters, the
signal with the event log and the list of known worlds beside it, the actions, and
at the bottom internal security and research. The signal is shown twice: as a moving trace on the scope,
and beside it as text in the readout. Everything is on one screen. Only one part
opens and closes: the frequency analyzer, which takes the readout's place while
the scope stays in view beside it.

At the top right is a **Field Manual** button. The manual covers the whole screen,
and when it is closed everything is as it was. Reading it costs nothing and takes
no time in the run. Beside it is a **Map** button. It opens the galactic map
(`galactic_map.md`), which covers the whole screen in the same way and costs nothing
either. The key M does the same as the button. The map's own Close button, M and Escape
lead back.

The readout names the sector the signal comes from, one of eight named like a compass. If
earlier strikes have left live traces there, the same line says how many, and how much
detection they would add to a hit.

The scope always has the same size, whatever is on it and whatever the player does; a
long readout scrolls inside its own box. A click on the scope opens the frequency
analyzer, as its button does, and the pointer is a hand while that works.

The player reads the signal and presses a button. The screen shows the result at
once. Most actions bring the next signal; reconnaissance, the analyzer, research
and most of internal security do not. Research is paid for in resources when it is queued,
and works by itself once it is finished. A failed strike or an anomaly replaces the five
action buttons with choices. After a turn has ended a small report lies over the play
area for a few seconds (`turn_report.md`).

The screen has the look of a dark console. What is read as data, the readout, the
log and the figures, is in a monospace font; headings, buttons and running text are
not. The detection meter changes color at 50 and again at 75. Dimensional Collapse
is the one action marked as dangerous.

A civilization that is left alone appears under **Known Worlds**, below the log, on one
line: its designation, the turn it was first logged, and that it is quiet. The world
that changed last is at the top. The list never says whether a quiet world is dangerous. If a world comes back to the
scope, the readout begins with a line that says which one it is, when it was first
logged and how far it has developed, the list says that it returned, and a strike
on it may cost more.

When the run ends, a dark shade falls over the whole screen. On it stands a
message: a large title, a text, four figures of the finished run and two buttons.
The final state shows dimly through the shade, but nothing behind it can be
pressed, hovered or scrolled. **New Game** starts another run on the spot, and
**Main Menu** returns to the title screen.

## Layout

### The tree of regions

(Source: `create_dashboard`, `create_header`, `create_status_bars`,
`create_signal_display`, `create_operations_panel`,
`create_internal_security_panel`, `create_research_panel`, `create_log`,
`_create_game_over_overlay`; `DecipherPanel` in `reference/decipher_minigame.py`.)

The names are node names, so that tests can find the nodes. "Heading" is a label
at the top of a panel. Containers used only for spacing may be added.

```
MainScreen                       fills the window
├─ Background                    Panel; fills the window, behind everything
├─ Content                       all regions of a run; hidden while the manual or the map is open
│  ├─ Header                     one row: the four labels, and at its right end MapButton and FieldManualButton
│  │  └─ TurnLabel  ResourcesLabel  ThreatsLabel  ArchiveLabel  MapButton  FieldManualButton
│  ├─ Meters                     one row, three equal parts
│  │  ├─ DetectionMeter          heading, Bar, ValueLabel
│  │  ├─ UniverseMeter           heading, Bar, ValueLabel
│  │  └─ InternalMeter           heading, Bar, ValueLabel
│  ├─ Centre                     one row; takes all spare height
│  │  ├─ (left column)
│  │  │  ├─ SignalPanel          takes the column's spare height
│  │  │  │  ├─ TitleRow          one row: SignalTitle, and OpenAnalyzer at its right end
│  │  │  │  └─ SignalBody        one row; takes the panel's spare height
│  │  │  │     ├─ Scope          at the left, directly under the title
│  │  │  │     ├─ Readout        at the right, while the analyzer panel is closed
│  │  │  │     └─ AnalyzerPanel  in the readout's place, while it is open
│  │  │  │        ├─ (top row)   AnalyzerTitle, and CloseAnalyzer at its right end
│  │  │  │        ├─ AttemptsLabel
│  │  │  │        └─ (last row)  Spectrum; Answers: NATURAL, SIMPLE, COMPLEX, MATHEMATICAL, BROADCAST, REPEATING_ECHO
│  │  │  └─ ActionsPanel         heading "Operations"
│  │  │     ├─ ActionButtons     DoNothing, QuantumSpy, StealthProbe, RelativisticStrike, DimensionalCollapse
│  │  │     └─ ChoiceButtons     the failed-strike or anomaly choices
│  │  └─ (right column)
│  │     ├─ LogPanel             heading "Event Log", LogText; takes the column's spare height
│  │     └─ KnownWorldsPanel     heading "Known Worlds", KnownWorldsText; always the same height
│  └─ Bottom                     one row
│     ├─ SecurityPanel           heading "Internal Security"
│     │  └─ SecurityActions      heading "Actions"; Scramblers, SecretPolice, RetrievalTeam, BuildDecoy, EmergencyTeleport
│     │     └─ DecoyRow          beside BuildDecoy: BuildDecoyDetail, and DecoyStatus to the right of it
│     └─ ResearchPanel           heading "Research & Development"
│        ├─ ResearchStatus       CurrentLabel, QueueLabel
│        └─ UpgradeTrees         one row: Weapons, Defensive, SpecialProjects, side by side
├─ TurnReport                    the report of the turn that has ended (turn_report.md)
├─ GameOver                      the overlay; fills the window; hidden during a run
│  ├─ GameOverShade              Panel; fills the window
│  └─ GameOverPanel              centred on the shade; one column:
│     ├─ GameOverTitle
│     ├─ GameOverText
│     ├─ GameOverSummary         SummaryTurn, SummaryDetection, SummaryInternal, SummaryResources
│     └─ (last row)              NewGameButton, MainMenuButton
├─ FieldManual                   only in scenes/play.tscn (R18); fills the window; hidden until opened
└─ GalacticMap                   only in scenes/play.tscn (R18a); fills the window; hidden until opened
```

- `Readout` is a `RichTextLabel` with BBCode on. `LogText` and `KnownWorldsText` are `RichTextLabel`s with BBCode off. All three scroll.
- Each action, choice and security action is a `Button` with a **detail label** beside or under it, named after the button with `Detail` added: `StealthProbe` and `StealthProbeDetail`.
- `Scope` is the view of `scope.md` R9. `Spectrum` is a `Control` that draws the ten bars (R16). `OpenAnalyzer`, `CloseAnalyzer` and the six in `Answers` are `Button`s. An answer's node is named by its id (`analyzer.md` R3), and `Answers` is a grid of two columns, filled row by row in that order.
- An upgrade's button is named by its two ids (`research_and_upgrades.md` R2), as in `RELATIVISTIC_STRIKE_PRECISION`.
- `FieldManual` is an instance of `scenes/field_manual.tscn`. What is inside it is in `field_manual.md`.
- `GalacticMap` is an instance of `scenes/galactic_map.tscn`, added to `scenes/play.tscn` in the same way as `FieldManual`: a child of the root with a unique name. What is inside it is in `galactic_map.md`.
- The margin around the regions belongs to `Content` and not to `MainScreen`, so that `Background`, the shade, the open manual and the open map reach the edges of the window. For the same reason `GameOver` is beside `Content` and not in it.
- The children of `MainScreen` stand in this order: `Background`, `Content`, `TurnReport`, `GameOver`, `FieldManual`, `GalacticMap`. Later ones lie over earlier ones. The manual and the map are never open together (R18a), so their order is not seen. It matters for the keys: Godot gives a key that no control took to later nodes first, and to children before their parent, so the map gets M before the play screen.

- **`TurnReport`** is described in `turn_report.md`: what it holds, where it lies, when it is seen and how it looks. For this screen only this counts: it lies over `Content` and **takes no space from any region**, so no rectangle and no least size of the screen depends on it, and **it lets the mouse through**: it and everything in it have the mouse filter `IGNORE`.
- **`SpecialProjects` is to the right of `Defensive`** and no longer under it (Sizes).
- `DecoyRow` is shown exactly while `BuildDecoy` is, so that no empty cell is left in the grid of the security buttons.

### The look of each part

`MainScreen` has `ConsoleTheme.shared()` as its `theme`. Its script sets it, at the
latest when the screen enters the tree, so it is there for `scenes/play.tscn` and
also when the layout scene is loaded alone. The scene files hold no color of the
look and no style box. They name type variations (`theme_type_variation`), and so
does the code that makes nodes. "Plain" means the type itself, without a variation.

| Part | Look |
|---|---|
| **Surfaces** | |
| `Background` | `ScreenBackground` |
| `SignalPanel`, `ActionsPanel`, `LogPanel`, `KnownWorldsPanel`, `SecurityPanel`, `ResearchPanel`, `GameOverPanel` | plain `PanelContainer` |
| `GameOverShade` | `ShadePanel` |
| **Labels** | |
| `TurnLabel`, `ResourcesLabel`, `ThreatsLabel`, `ArchiveLabel` | `DataLabel` |
| The three `ValueLabel`s | `DataLabel` |
| `AttemptsLabel` | `DataLabel` |
| `DecoyStatus` | `DataLabel` |
| `CurrentLabel`, `QueueLabel` | `DataLabel` |
| `SummaryTurn`, `SummaryDetection`, `SummaryInternal`, `SummaryResources` | `DataLabel` |
| Every detail label: of the five actions, of the five security actions, and of the choices | `DetailLabel` |
| The sub-heading `Actions`; the group titles `Quantum`, `Stealth`, `Relativistic`, `Dimensional`, `Core Systems`, `Unique Signals` | `CaptionLabel` |
| The headings of the meters and of the panels, `Known Worlds` included; `Weapons`, `Defensive`, `Special Projects`; `AnalyzerTitle` | plain `Label` |
| `SignalTitle` | plain `Label`, with the colors of R4 |
| `GameOverTitle` | plain `Label`, with the colors of R11 |
| `GameOverText` | plain `Label` |
| **Text areas** | |
| `Readout`, `LogText` | `ConsoleText` |
| `KnownWorldsText` | `ConsoleText`, at size 12 (Sizes) |
| **Buttons** | |
| `DimensionalCollapse` | `DangerButton` (R5) |
| `NewGameButton` | `PrimaryButton` |
| All others: `MapButton`, `FieldManualButton`, `OpenAnalyzer`, `CloseAnalyzer`, the six answers, the other four actions, the choices, the five security actions, the upgrades, `MainMenuButton` | plain `Button` |
| **Bars** | |
| `Bar` of `DetectionMeter` | `CalmBar`, `AmberBar` or `DangerBar` (R3). `CalmBar` in the scene |
| `Bar` of `UniverseMeter` and of `InternalMeter` | plain `ProgressBar` |

- **A number inside a button, a heading or a sentence keeps the font of that label.** So the prices and turns on the upgrade buttons and the turns in `SignalTitle` are in the default font. A label that is there to show a value is wholly in the console font, its words too.
- `action_view.gd` makes the choices of R6 and R7 in code. It leaves the buttons plain and gives their detail labels `DetailLabel`, with the size below. `research_view.gd` makes the upgrade buttons, which are plain.
- **Not part of the look, and unchanged:** the colors of the scope (`scope.md`) and of the spectrum (R16), those inside the readout's text (R4), those of `SignalTitle` (R4), and the two of the ending's title (R11). They stay where they are in the code.
- The spacing containers of the tree have no look of their own. The look of `TurnReport` is in `turn_report.md`.

### Sizes

- The window opens at 1280×720, can be resized and maximized, and cannot be made smaller than 1280×720 (`MIN_WINDOW_WIDTH`, `MIN_WINDOW_HEIGHT`). Nothing is scaled: a larger window gives larger regions and the same size of text.
- At 1280×720 and at every larger size all regions are fully inside the window and none overlaps another, except the layers that fill the window, `Background`, `GameOver`, the open `FieldManual` and the open `GalacticMap`, and `TurnReport`, which lies over the play area.
- Extra height goes to `Centre`, and in it to `SignalBody` and the log. The known-worlds panel gets none of it. `Scope`, `Readout` and `AnalyzerPanel` are always as high as `SignalBody`, so each gets all of it. Extra width is shared by the left and the right column, about 17 to 5 (source: `create_dashboard`), and in `Bottom` goes to research. The right column is at least **390** wide, so at 1280×720 it is wider than its share. The least width stands on `LogPanel`, and the known-worlds panel is always as wide as the log.
- **Width of `SignalBody`:** two parts for the scope, three for the readout or the analyzer panel, with 8 between them. The scope is at least 300×100 (`scope.md` R9).
- **The scope keeps its size.** At one size of the window, the rectangle of `Scope` is the same in every mode, with every readout, with the analyzer panel open or closed, with Special Projects shown or hidden, and after an ending. Four things do it. All of them stand in the scene but the third:
  1. **`ActionsPanel` has a least height of 103.** That is its height with two-line details. Without it the panel is 83 high when no detail has two lines.
  2. **`SpecialProjects` stands beside `Defensive`.** Every group has at most three upgrades, so all three categories fit in the height of one, and `Bottom` does not grow when the third appears.
  3. **Every upgrade button has a least height of 42,** the height of two lines, with one line in it too. `research_view.gd` sets it where it makes the button.
  4. **The containers of the upgrade buttons have a least width:** 141 for each of the four weapon groups (`In progress: 3 turns left` at size 12), 173 for `CORE_SYSTEMS` (`Emergency Teleport · 600 res`) and 169 for `UNIQUE_SIGNALS` (`Decode Ghost Signal · 50 res`). So no button changes its width with its state either. The weapon groups share the spare width equally; they become narrower when Special Projects appears.

  `Bottom` is then always 240 high, which is the height of the research panel. The security panel needs at most 214, with all five buttons.
- `Readout` has no least height from its text: `fit_content` stays off. A long text scrolls in the box.
- **To make room for the third category,** the gap between the three categories is 6 (was 8), between the weapon groups 4 (was 6), and between a security button and its detail 6 (was 8).
- `TitleRow` is at least 28 high, the height of its button, so that nothing moves when the button comes or goes.
- `Header` is 28 high, the height of `FieldManualButton`. The right edge of the button is the right edge of `Header`. The button stands there and not in `TitleRow`, because the screen fits with it there.
- **`MapButton` stands directly to the left of `FieldManualButton`,** 28 high and as wide as its text needs, with the 24 between them that `Header` has between all its parts. The spare width of `Header` is to the left of `MapButton`, so both buttons are at the right end and `FieldManualButton` has not moved.
- **Measured for Stage 7** in Godot 4.8 on 2026-12-29, in a temporary copy with the button, a stand-in for the map and the sector line, against the game without them:

| | Before | With `MapButton` |
|---|---|---|
| Least width of `Header`, with a turn of three digits and resources of `99999.4 (+7)` | 914 | **974**, of the 1264 it has at 1280×720 |
| Least size of the whole screen, Special Projects shown, panel closed and open | 1271×571, 1271×607 | the same |
| The same, Special Projects hidden | 1096×571, 1170×607 | the same |
| `Scope` at 1280×720 | (14, 102), 339×249 | the same |
| `Scope` at 1920×1080 | (14, 102), 578×609 | the same |

  Where the buttons lie, position and size:

| Window | `MapButton` | `FieldManualButton` | `Close` of the map and of the manual |
|---|---|---|---|
| 1280×720 | (1119, 6), 36×28 | (1179, 6), 93×28 | (1168, 16), 96×32 |
| 1920×1080 | (1759, 6), 36×28 | (1819, 6), 93×28 | (1808, 16), 96×32 |

  So the map's `Close` lies over `FieldManualButton` and begins 13 to the right of `MapButton` (R18a, "A double click").
- `NewGameButton` and `MainMenuButton` stand side by side in one row, centred in `GameOverPanel`, with 16 between them.
- **Font sizes.** 14, the default of the theme, everywhere but here:

| Part | Size |
|---|---|
| The upgrade buttons, `CloseAnalyzer`, the six answers | 12 |
| Every detail label | 12 |
| `KnownWorldsText` | 12 |
| `DecoyStatus` | 12 |
| `GameOverTitle` | 32 |

  This screen sets these sizes itself: they are layout and not a color of the look. Godot's default of 16 does not fit.
- **What made the scope change its size before Stage 6b.** Measured in Godot 4.8 on 2026-12-27 in the game as it was, by going through every mode:

| Cause | What grew or shrank | The scope, 1280×720 | The scope, 1920×1080 |
|---|---|---|---|
| Special Projects appears, once a ghost signal was investigated | `Bottom` 240 → 334 | 249 → 155 high | 609 → 515 |
| An anomaly's choices have empty details, so one line where the actions have two | `ActionsPanel` 103 → 83 | 249 → 269, or 155 → 175 | 609 → 629, or 515 → 535 |
| After an ending the details of the actions are empty | the same | the same | the same |
| **Would have come with Stage 6b:** upgrade buttons with one line (R9) | `Bottom` 240 → 189, if all have one line | 249 → 300 | 609 → 660 |

  Not a cause, though it looked like one: the readout. Its own least height is 6, with every text. The jump came with the anomaly's buttons and not with its long paragraph. The failed-strike choice was not a cause either, since the emergency collapse has a two-line detail, nor were the security buttons that come and go, the analyzer panel, the returning world and the log.
- **Measured** in Godot 4.8, on 2026-12-27, in a temporary copy of the game with the tree, the texts and the sizes of this spec and with the theme as it is: 3 at the sides of a button's text and 4 above and below, 6 and 3 inside the text areas, and nothing between a panel and its content but the margins of the scene. Every upgrade button carried the longest of its labels (R9), all five security buttons were shown, and the list had 12 worlds. The minimum size of the whole screen:

| Analyzer panel | Special Projects shown | Special Projects hidden |
|---|---|---|
| closed | 1271×571 | 1096×571 |
| open | **1271×607** | 1170×607 |

- **The known-worlds panel changes none of the four heights.** With Special Projects shown the width is decided by `Bottom`: security 307, research 942, 6 between them and 8 at each side. The height is decided by the left column.
- **These figures, and those below, are orientation.** The tests check that everything fits (T3), and not the figures.
- **What this screen needs from the theme to fit:** at most 3 pixels, border included, at the left and at the right of a button's text, which is what it has, and 4 above and below it. There are 9 pixels of width to spare. Seven buttons stand side by side in `Bottom`, so one pixel more at each side would take 14. More above and below makes a button higher than the 28 of `Header` and `TitleRow`. The theme gives no font size to the type `Button`, only its default size, so that the 12 of this screen holds.
- What the parts get, width × height. The analyzer panel has exactly the readout's place, and the scope is the same size with the panel open or closed:

| Window | Scope | Readout, panel closed | Analyzer panel, open | `Spectrum` in it |
|---|---|---|---|---|
| 1280×720 | 339×**249** | 509×249 | 509×249 (readout hidden) | 327×196 |
| 1920×1080 | 578×**609** | 868×609 | 868×609 (readout hidden) | 686×556 |

  They are the same with Special Projects shown and hidden. The scope's upper left corner is at (14, 102) at both sizes. At 1280×720 it is 36 narrower than before Stage 6b, which the wider right column takes, and as high as it was at best.

- **The right column.** The log is above, the known-worlds panel below, with 6 between them, the gap between the regions. `KnownWorldsText` is **142 high** at every size of the window: 3 above and below, and 136 for eight lines of 17, which is exactly **eight worlds**. With its heading and the margins of the other panels, 6 at the sides, 4 above and 6 below, the panel is 176 high. The log takes the rest. All of it is the same with the analyzer panel open and closed, and with Special Projects shown and hidden:

| Window | `LogPanel` | `LogText` | Whole lines of the log | `KnownWorldsPanel` | Worlds visible |
|---|---|---|---|---|---|
| 1280×720 | 390×**218** | 378×184 | **8** | 390×**176** | 8 |
| 1920×1080 | 432×578 | 420×544 | 26 | 432×176 | 8 |

- **Why the right column is 390 wide and the list at size 12.** The longest line in use, `KW-100 · turn 123 · returned turn 234, developing`, has 49 letters and is 353 wide at size 12. With 6 at each side of the text, 8 for the scroll bar and 6 at each side of the panel it needs 385; 5 are to spare. At size 11 the line is 324 wide and the column could be 361, but the list would be the smallest text on the screen. The log gains from the width too: its entries wrap less.
- The analyzer panel needs 438×136: `AttemptsLabel` is the widest thing in it, `Spectrum` is at least 200×60, an answer button is 25 high, `CloseAnalyzer` too.
- **Why the scope is beside the readout and not above it.** With the scope above, full width and 100 high, an early trial left the readout less than three lines at 1280×720, and with the analyzer panel open the screen did not fit. Side by side, the scope still starts at the top of the Signal Analysis panel and stays in view next to the spectrum.
- The labels of R9 put the state on a second line because one line does not fit: with price and state behind the name, the first trial needed 1668 pixels of width. An upgrade button is 42 high, with one line or two.
- **A line of the readout is 20 high.** The text area keeps 3 above and 3 below its text, so at 1280×720 there are **243 for text**: twelve whole lines. A line has 497 pixels, or 489 beside the scroll bar. The eight lines of an ordinary signal, the sector line included, took ten lines in each of 400 signals tried, **200 high**: the radial readout and the operator note wrap. All of it is visible without scrolling, with 43 to spare. At 1920×1080 it is nine lines, 180 high.
- **The sector line stays on one line with live traces too** (R4). Its longest text, `Sector: NW · 4 live traces (+40 detection on a hit)`, is **429 wide**, against the 489 beside the scroll bar at 1280×720, so 60 are to spare. With `NE`, `SE` or `SW` it is as wide. With `1 live trace (+10 …)`, or with `+0`, it is 421. So no figure of this list changes. Measured in Godot 4.8, headless, on 2026-12-29, in a temporary copy with a draft of the rule and of this line and with the shared theme: the width from the readout's own fonts, and the lines on the screen from the readout itself, with four live traces in every sector. At both sizes of the window 50 ordinary signals, 50 Hunters and 50 returning worlds at each of `DEVELOPING` and `ADVANCED` took the lines given here, all visible without scrolling; and with all three blocks and the scroll bar shown the sector line was still one line.
- **A returning world has one line more,** the first (R4). At 1280×720 it **takes two lines** when the stage is `developing`, and for the other two stages once the designation or the turn has three digits; it breaks before the name of the stage. With the sector line the readout is then twelve lines, **240 high**, and all of it is visible without scrolling, with 3 to spare: it was so for 400 worlds at each stage, with the number 100 and the turn 123. **One line more would no longer fit.** At 1920×1080 the first line takes one line, and the readout is ten, 200 high.
- **A Hunter** has the banner as one line more, which takes two lines at 1280×720. Its readout is twelve lines too, 240 high, and all of it is visible (400 Hunters tried).
- **The suppression line of the spy's block** (R4) is about 650 wide, so at 1280×720 it **takes two lines** too. The spy's block is then five lines, 100 high.
- **The blocks.** The probe's block has two lines once the spy has succeeded (`reconnaissance.md` R10). With an empty line between them the two intel blocks are eight lines, 160 high, and with the verified block above them the three are twelve lines, 240 high. They fit in the 243, with 3 to spare: after the last of the three has come, in any order, the player sees all twelve lines.
- No text may widen the window. Long lines in the readout and the log wrap. `QueueLabel` is cut with an ellipsis if it is too long; its `text` is still the whole queue.
- `GameOver` and `GameOverShade` have the rectangle of the screen, at every size of the window.
- `GameOverPanel` is centred in the window, at most 560 wide and opaque. Its content has a margin of 20 at the sides and 16 above and below, and 16 between title, text, summary and buttons. The title is centred; the text and the summary begin at the left. In the trial the panel was 560×290, and 560×267 with the one-line text of Universe Collapse.
- `GameOverTitle` and `GameOverText` wrap, and each has a fixed least width, 516 in the trial. Without one, Godot first lays them out one letter wide: in the trial the screen then needed a height of 2376 for a moment, which moved the readout (T49).

## Rules for each region

### R1. The boundary

(Source: `hub/decisions.md`, "Rules and interface are separate".)

Code for this screen is in `scripts/ui/`. It calls the rules in `scripts/sim/`
and shows what they return. It works out no cost, chance, condition or effect.
`scripts/sim/` never refers to `scripts/ui/`.

**What the screen reads**

| For | Values |
|---|---|
| Header | turn number, resources, the income of a turn (`Balance.RESOURCES_PER_TURN`), threats remaining, the two archive counts |
| Meters | detection, universe stability, internal stability |
| Mode | whether the game is over; whether a failed-strike choice is pending; whether an anomaly is waiting for a choice; whether a Hunter is active, and its turns remaining |
| Scope | the signal on the scope, and whether the game is over (R17) |
| Readout | for a returning world, `KnownWorlds.readout_values(state)`: designation, turn first logged, name of the stage; the values of the base readout, `sector` of `signals.md` R12 among them; for the sector line, `SectorTraces.live_count(state, sector)` and `SectorTraces.detection_on_hit(state)` (`weapons.md` R17); the values of the analyzer's verified block and of the probe's and the spy's block; or the three parts of an anomaly's readout |
| Analyzer | the values of `analyzer.md` R10: whether it is open for answers, the attempts left, the ten bands, the six answers |
| Actions | for each weapon, its cost and effectiveness against the signal on the scope |
| Failed-strike choice | the cost and effectiveness of the emergency collapse |
| Anomaly choices | the choices the anomaly offers: id and label, in order |
| Security | scrambler level, secret police active, retrieval teams, decoys, teleport used, whether Advanced Decoys and Emergency Teleport are owned, and the costs |
| Research | each upgrade's ids, name, state, price, prerequisite name and turns left; the item in progress, its progress and the number of turns it takes; the queue |
| Log | the entries: turn number and message |
| Known worlds | `KnownWorlds.panel_entries(state)`, the most recently changed world first: for each world the designation, the turn first logged, the status, the turn of the status, and the name of the stage at the last return |
| Game over | the ending's title, text, and whether it is a victory; for the summary the turn number, detection, internal stability and resources |
| Map | nothing. The screen hands the state to `GalacticMap.open(state)` (R18a) and reads neither `MapMarks.entries(state)` nor the list of struck worlds |
| Every button | **whether pressing it would be refused now, and why**, asked without attempting it, logging anything or making a roll |

**What the screen calls**

New Game; take no action; use one of the four weapons; emergency collapse; wait
it out; make one of the anomaly's choices; submit an answer to the analyzer;
queue research; and the five security actions. Nothing else changes the game.
Opening and closing the analyzer panel is not among them: it calls no action.
Neither do the Field Manual button (R18), the Map button and the key M (R18a), and the Main Menu button (R11). The
known-worlds panel has nothing to press.

**The known worlds.** The two functions in the table are all that the screen reads of
them (`known_worlds.md` R13). It never reads the list in the state, a record, or the
`known_world` of a signal, and works out neither a stage nor a status.

**The modulation.** Only the scope reads a signal's `signal_type`, to draw the
shape of the trace. No other part of the screen reads it, and no part works out
whether an answer is right.

**The sector.** The readout shows the text it is given under `sector`. The screen calls
neither `bearing()` nor `sector()` of a signal.

**The traces in it.** `signal_view.gd` asks the rules for the two values, at each redraw. Its
function `_trace_values(state, readout)`, new, returns a dictionary with these keys:

| Key | Value |
|---|---|
| `live_traces` | int: `SectorTraces.live_count(state, sector)`. The sector is the value of `sector` in the base readout, as a `StringName`: the id and the name shown are the same (`signals.md` R3). |
| `detection_on_hit` | int: `SectorTraces.detection_on_hit(state)` |

For a Hunter it returns `{}`. `ReadoutFormat.signal_bbcode` gets the dictionary as one more
parameter, the last, `trace_values := {}`, and only puts the two numbers into the text of R4.
Neither file multiplies a count, compares a turn, asks whether the target is suppressed, or
reads `sector_traces` or a constant of the rule. `warm_sectors` is not used on this screen.

**The rule for every action button:** it is enabled exactly when the rules say
the action would not be refused, with the exceptions in R5 (a 0% weapon) and R15
(the analyzer's buttons are off while its panel is closed). The screen never
compares resources with a cost or a price itself, and never uses a number after
formatting it for display. The Map, Field Manual, New Game and Main Menu buttons are not
action buttons: they depend only on whether the game is over (R12).

### R2. Starting, redrawing and pressing

1. **Starting.** This screen is `scenes/play.tscn`. The game launches into `scenes/app.tscn` (`title_screen.md` R1), which shows a new instance of this screen each time the player presses Begin Monitoring. When the screen enters the scene tree it makes a game with a `RandomNumberGenerator`, calls New Game, and redraws. It does the same when it is loaded by itself, as the tests do. In the shipped game each instance randomizes its generator once, when it enters the tree.
2. **For tests**, a generator can be handed to the screen before it enters the tree. It then uses that one and does not seed or randomize it. The game object can be read from the screen, and a redraw can be asked for.
3. **A press** calls one action of the rules and then redraws the whole screen, once, also if the action was refused. There is no pause and no timer (`hub/decisions.md`, "No timers in the rules"), and nothing but the scope moves without a press (R17), with one exception: `TurnReport` fades by itself and asks for no redraw (`turn_report.md` R6). A press on `OpenAnalyzer` or `CloseAnalyzer` calls no action: it opens or closes the panel and redraws. A click on the scope is a press on `OpenAnalyzer` (R17). A press on `FieldManualButton` (R18), `MapButton` (R18a) or `MainMenuButton` (R11) calls no action and asks for no redraw, and neither does the key M. **A button that is disabled, or not visible in the tree, does nothing**, also when its `pressed` signal is sent by code. This holds for every button of `Content` and for the two of `GameOver`. So none reacts while the manual or the map is open: `Content` is hidden then, and `GameOver` is hidden because both can only be opened during a run.
4. **A redraw** makes every region match the present state. It may be repeated any number of times: it never uses the rules' generator, never changes the game, and gives the same screen each time, apart from how far the scope's trace has moved and how far `TurnReport` has faded.
5. **What the interface keeps** between redraws is only this: whether the analyzer panel is open (R15), how far the scope has scrolled (`scope.md` R6), whether the manual or the map is open (R18, R18a), whether the next press of a mouse button is the first since one of them was opened or closed (R18), and, as the exception that tells of the turn that has just ended, the two texts of `TurnReport` and its time (`turn_report.md` R1, R6, R7). To know when to close the panel and where to scroll, it also remembers which turn, signal and blocks the last redraw showed. A redraw that finds another turn number or another signal than the last one is a **new signal**: it closes the panel. A New Game is always a new signal, also from turn 1 to turn 1. For the known-worlds panel nothing is kept: whether anything changed is seen from the text it still shows (R19). Apart from `TurnReport`, nothing else on the screen comes from an earlier signal, and nothing at all from an earlier run: the report never outlives a New Game, because the play screen closes it first (`turn_report.md` R7). A redraw neither opens nor closes the manual or the map.

### R3. Header and meters

(Source: `_update_ui`, `create_status_bars`.)

| Node | Text | On turn 1 |
|---|---|---|
| `TurnLabel` | `Turn: {turn}` | `Turn: 1` |
| `ResourcesLabel` | `Resources: {number} (+{income})` | `Resources: 857 (+7)` |
| `ThreatsLabel` | `Latent threats: {threats remaining}` | `Latent threats: 8` |
| `ArchiveLabel` | `Catalogued: {n} · Confirmed strikes: {n}` | `Catalogued: 0 · Confirmed strikes: 0` |

**`{number}`** means, here and everywhere below: the value with one decimal, as
`"%.1f" % value` gives it, without a trailing `.0`. So 892 is `892`, 123.44 is `123.4`,
99.96 is `100` and 0 is `0`; a `-0` that is left is written `0`. **One static function
does it for the whole screen**, `NumberFormat.text(value: float) -> String` in
`scripts/ui/number_format.gd` (proposed). All other numbers are whole. "·" is U+00B7.

**The income** is `Balance.RESOURCES_PER_TURN` (`turn_and_endings.md` R4), 7 at present,
as a `{number}`. It is what the start of the next turn will add and nothing else: not
what a retrieval team or a ghost signal may bring, and not what the player is about to
spend. The label shows it in every mode, also behind the shade of an ending. The run
summary does not have it (R11).

| Meter | Heading | `ValueLabel` | On turn 1 |
|---|---|---|---|
| `DetectionMeter` | Detection Level | `{n}%` | `0%` |
| `UniverseMeter` | Universe Stability | `{n}%` | `100%` |
| `InternalMeter` | Internal Stability | `{n}%` | `80%` |

The heading names the meter, and the label only gives the figure. The meter is called
Internal Stability everywhere, and by no other name.

- Each bar runs from 0 to 100 and stands at `{n}`. The bar's own percentage text is off.
- Detection drops its fraction: 99.95 is `99%`. So `100%` is shown only when detection is 100.
- `{n}` is held at 0 to 100. Universe stability can go below 0 while a failed-strike choice is pending; it is shown as `0%`.
- **The bands of the detection meter.** The bar's type variation goes by `{n}`, the number that is shown, after its fraction is dropped and it is held to 0 to 100:

| `{n}` | Variation |
|---|---|
| 0 to 49 | `CalmBar` |
| 50 to 74 | `AmberBar` |
| 75 to 100 | `DangerBar` |

- The two limits are `ConsolePalette.DETECTION_BAND_AMBER` (50) and `ConsolePalette.DETECTION_BAND_RED` (75), and the code uses these names. 49.99 is `49%` and calm; 50 is amber; 74.99 is `74%` and amber; 75 is red. Every redraw sets the variation, so the band also goes back when detection falls, and New Game starts calm.
- The bands are for the eye only. No rule reads them, nothing is logged when one is entered, and `ValueLabel` keeps its color.
- **The other two bars never change color.** They are plain at every value.

### R4. The signal panel

**`SignalTitle`** is the first line that applies (source: `_update_ui`,
`_update_failure_buttons`; `hunters.md` R14):

| When | Title | Colour |
|---|---|---|
| a failed-strike choice is pending and a Hunter is active | `HUNTER — OPERATION FAILED — CHOOSE` | `#ff8844` |
| a failed-strike choice is pending | `Signal Unresolved — Command Decision Required` | `#ff8844` |
| a Hunter is active | `HUNTER ANALYSIS ({n} turns remaining)` | red |
| otherwise | `Signal Analysis` | that of a plain `Label` in the theme; no color is set |

**`Readout`** shows what is on the scope. For an ordinary signal or a Hunter it
is these parts, with one empty line before each block:

1. **for a returning world only,** the line that says which world it is, below. It is directly above the next part, without an empty line;
2. the lines of `signals.md` R12 in that order, one per line. For an ordinary signal and a returning world they are eight: archive status, radial readout, origin class, modulation family, range estimate, **sector**, technosignature index, operator note. A Hunter has its banner before them. The sector line is `Sector: {sector}`, directly after `Range estimate`, with the value of the key `sector`, such as `NW`, and with live traces in that sector it goes on as said below. It is there whether or not the range is verified. The modulation line is `Modulation family: unresolved` until the analyzer has verified the signal, and names the modulation from then on. For a Hunter it is always `unresolved`. The screen shows the value it is given and decides nothing here;
3. the analyzer's verified block (`analyzer.md` R11), if there is one;
4. the Stealth Probe's block, if there is one (`reconnaissance.md` R10);
5. the Quantum Spy's block, if there is one (the same). When the target is suppressed, its last line is `Tech suppression: {suppression}`, that is `Tech suppression: target suppressed — strikes on this signal add no detection`.

**The line of a returning world** (**new**; `hub/decisions.md`, "Worlds that remember"):

`Known world: {designation} · first logged turn {n} · stage: {stage}`

It is shown exactly when `KnownWorlds.readout_values(state)` is not empty. `{n}` is
the turn first logged and `{stage}` is `emerging`, `developing` or `advanced`. So it
is there as long as the world is on the scope, also while a failed-strike choice is
pending and after an ending. **A new signal, a Hunter and an anomaly have no such
line**, and nothing stands in its place: their readout is what it was without known
worlds. That holds also for a Hunter that has replaced a returning world on the turn
it returned. `SignalTitle` follows the table above as for any signal, and nothing else
in the readout is different for a returning world.

**Live traces in the sector line** (**new**; `hub/decisions.md`, "Rules for sectors"). What a
trace is, when it is live and what it costs is in `weapons.md` R17. The line has one of these
forms, by the values of `_trace_values` (R1):

| When | The line |
|---|---|
| no values, or `live_traces` is 0 | `Sector: {sector}` |
| `live_traces` is 1 | `Sector: {sector} · 1 live trace (+{detection_on_hit} detection on a hit)` |
| `live_traces` is 2 or more | `Sector: {sector} · {live_traces} live traces (+{detection_on_hit} detection on a hit)` |

- For example `Sector: NE · 2 live traces (+20 detection on a hit)`. The dot is `·` (U+00B7) with a space at each side, the plus is always there, and both numbers are whole.
- **Only traces in the signal's own sector count.** Other warm sectors are on the map.
- **On a suppressed target the count stays and the amount is 0:** `Sector: NE · 2 live traces (+0 detection on a hit)`. So the player sees what the Quantum Spy has done. The line changes in the redraw of the press with which the spy succeeds. A spy that fails, a Stealth Probe, and a spy that succeeds on a hive mind, which is never suppressed, leave it as it is.
- **It does not change after a miss,** which leaves no trace, and says the same while the failed-strike choice is pending.
- **A Hunter's line is always `Sector: {sector}`,** also in a warm sector, since a strike on it neither pays for traces nor leaves one.
- A returning world has the line like any other signal. An anomaly has none.
- The amount is what the traces add, and not what the strike adds by itself (`weapons.md` R6). It is the full amount of the rule, also when detection is so high that less would fit under 100.

**The suppression line** is shown exactly when the spy's values have a `suppression`
that is not `""`. The screen does not work out whether a target is suppressed. So
the line is there from a successful Quantum Spy until the next signal, also while a
failed-strike choice is pending on that signal. It is not there before a spy, after
a failed one, on the next signal, or for a hive mind, whose block then ends with the
traits. Nothing else on the screen speaks of suppression, but for the `+0` in the sector
line of a sector with live traces.

A block whose values are empty is not shown, and neither is its empty line. For
an anomaly the readout is the two labelled lines, an empty line and the paragraph
of `anomalies.md` R5, and nothing else. It has no sector line.

While the analyzer panel is open the readout is hidden (R15). It is still kept up
to date by every redraw.

The interface builds the BBCode; the rules supply values only:

| Part | BBCode |
|---|---|
| Hunter banner | `[color=#FF4444][b]{banner}[/b][/color]` |
| The line of a returning world | `[b]Known world:[/b] {designation} · first logged turn {n} · stage: {stage}`: the first label is bold like every other, all the rest is plain, `stage:` too |
| A label, up to and including its colon | `[b]{label}:[/b]` |
| Archive status | `[color=#88AAFF]` when catalogued, `[color=#FFAA44]` when not |
| Technosignature index | `[color=#CCCCFF]` |
| Operator note, the whole line | `[i]…[/i]` |
| Heading of any of the three blocks | `[color=#88ffcc][b]{heading}[/b][/color]` |
| `Technosignature` in the verified block | `[color=lime]` when a civilization, `[color=#888]` when not |
| `Threat profile` in the probe's and in the spy's block | `[color=red]` when a threat, `[color=#8c8]` when not |
| The text after `Tech suppression:` in the spy's block | plain: it has no colour of its own. The label is bold like every other |
| The text after `Sector:` | plain, like that of the range, live traces included. The label is bold like every other |
| Everything else | plain |

For example, the first, fifth and sixth lines of a new signal:

```
[b]Archive status:[/b] [color=#FFAA44]Uncatalogued — not in mission archive[/color]
[b]Range estimate:[/b] 40–50 ly (nominal 42 ly)
[b]Sector:[/b] S
```

The sixth line of a signal whose sector has two live traces:

```
[b]Sector:[/b] NE · 2 live traces (+20 detection on a hit)
```

The first two lines of a returning world:

```
[b]Known world:[/b] KW-01 · first logged turn 6 · stage: developing
[b]Archive status:[/b] [color=#88AAFF]Catalogued — prior encounter on record[/color]
```

The modulation line of a signal that is not verified, and the verified block and the
probe's block of one that is, a civilization and a threat:

```
[b]Modulation family:[/b] unresolved
```

```
[color=#88ffcc][b]── DECIPHERED INTELLIGENCE ──[/b][/color]
[b]Verified modulation:[/b] Mathematical sequences
[b]Technosignature:[/b] [color=lime]CONFIRMED — artificial origin[/color]

[color=#88ffcc][b]── STEALTH PROBE INTEL ──[/b][/color]
[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]
[b]Observed traits:[/b] unknown — Quantum Spy recommended
```

The spy's block of a threat that is suppressed:

```
[color=#88ffcc][b]── QUANTUM SPY INTEL ──[/b][/color]
[b]Threat profile:[/b] [color=red]HOSTILE indicators[/color]
[b]Observed traits:[/b] Naturally Stealthy, Aggressive
[b]Tech suppression:[/b] target suppressed — strikes on this signal add no detection
```

The colours follow the booleans the rules return (`is_civilization`,
`is_threat`), never the texts.

Every value from the rules has `[` replaced by `[lb]` before it is put in the
BBCode, so a text can never act as markup.

**Scrolling.** The first of these that applies:

1. After a redraw with a new signal (R2) the readout is at its top.
2. When a redraw adds the verified block, the readout is scrolled so that the block's heading is its first visible line, or to its end if less than a readout's height follows the heading. So the whole block is visible at 1280×720, and so are the probe's and the spy's block below it.
3. When a redraw adds a probe or spy block, the readout is at its end. So at 1280×720 all the blocks are whole on the screen, in whichever order they came (Sizes).
4. Any other redraw leaves the position alone, and so does opening or closing the panel by hand.

Rules 2 and 3 also hold when the readout is hidden, or was hidden until this
redraw: when it is next seen, it is at that place. In a trial in Godot 4.8 it was
enough to turn `scroll_following` off, set the text, show the readout and call
`scroll_to_paragraph` with the heading's paragraph.

### R5. The actions

(Source: `create_operations_panel`, `_update_weapon_buttons`; `weapons.md` R14.)

Five buttons, left to right, all shown or all hidden together:

| Node | Label | Detail label | Calls |
|---|---|---|---|
| `DoNothing` | `Do Nothing` | `No cost` (**new**) | take no action |
| `QuantumSpy` | `Quantum Spy` | cost and effectiveness | use the Quantum Spy |
| `StealthProbe` | `Stealth Probe` | cost and effectiveness | use the Stealth Probe |
| `RelativisticStrike` | `Relativistic Strike` | cost and effectiveness | use the Relativistic Strike |
| `DimensionalCollapse` | `Dimensional Collapse` | cost and effectiveness | use the Dimensional Collapse |

"Cost and effectiveness" is two lines, always visible, without hovering:

```
Cost: {number} res
Effectiveness: {n}%
```

`{number}` is that of R3: `Cost: 102 res`, `Cost: 65.6 res`. **Costs use `res`**
everywhere on this screen.

Both are for the signal on the scope now, with every owned upgrade counted. So
they change with each signal, and an upgrade counts from the moment its research
finishes, also for a Hunter that was on the scope before.

**A returning world that has developed costs more to strike**, and an advanced one is
powerful (`known_worlds.md` R8, R9). The buttons show the cost and the effectiveness
the rules return, as for any signal, and say nothing of the reason. (In play a world
returns only when it has developed, `known_worlds.md` R7; the first row is what a new
signal costs.) For example at
distance 50, without upgrades and traits:

| Stage | Quantum Spy | Stealth Probe | Relativistic Strike | Dimensional Collapse |
|---|---|---|---|---|
| emerging, as for a new signal | 102, 80% | 60, 60% | 80, 90% | 400, 100% |
| developing | 102, 80% | 60, 60% | 100, 90% | 500, 100% |
| advanced | 102, 50% | 60, 30% | 100, 60% | 500, 70% |

**Research can finish in the middle of a turn**, by a right answer on the
analyzer (`analyzer.md` R8). The redraw after that press already shows the new
cost and effectiveness for the same signal, enables a weapon that has become
affordable, and shows the upgrade as `Owned` and everything that depends on it
(R8, R9).

A button is disabled when the rules would refuse the action (R1). For a player
that means:

| Disabled | When |
|---|---|
| all five | the game is over |
| any weapon | resources are less than its cost |
| Stealth Probe or Quantum Spy | **that one has already been used on this signal**, whether it succeeded or failed. The other four stay as they were, and the turn stays open. It is enabled again when the next turn starts. |

Do Nothing is never disabled while it is shown, except after the game is over.

**The exception:** a weapon whose only refusal is that it is ineffective (0%
effectiveness) stays **enabled**, as in the prototype (`weapons.md` R14). The
button shows `Effectiveness: 0%`, and pressing it only logs the refusal. At
present this is the Quantum Spy against a hive mind, without upgrades.

Against a Hunter the same five buttons are shown by the same rules.

**The danger accent.** `DimensionalCollapse` is a `DangerButton`, always: enabled,
disabled for want of resources, and after an ending. The accent says what the action
does to the universe and not whether it can be used, so nothing switches it. Its
detail label is like the others. **No other button of the screen carries the
accent**, `EmergencyCollapse` included (Open question 20).

### R6. The failed-strike choice

(Source: `_update_failure_buttons`, `_update_ui`; `weapons.md` R11, R14.)

While the choice is pending, `ActionButtons` is hidden and `ChoiceButtons` shows,
left to right:

| Node | Label | Detail label | Disabled when |
|---|---|---|---|
| `EmergencyCollapse` | `Emergency Dimensional Collapse` | `Cost: {number} res` and `Effectiveness: {n}%`, on two lines | the rules would refuse it: resources are less than its cost, or an anomaly is on the scope (edge case 4) |
| `WaitItOut` | `Wait It Out` | empty | never |

The effectiveness is the emergency one, with its bonus, as the rules return it. The
cost is the higher one if the target is a returning world that has developed (R5).
If resources change while the choice is pending, the button follows. Queueing
research can therefore make the emergency collapse unaffordable. An upgrade can become
owned while the choice is pending only when the emergency teleport starts a turn;
the detail then counts it. A right answer cannot do it, because the analyzer is
closed while the choice is pending.

### R7. The anomaly choices

(Source: `_update_event_buttons`; `anomalies.md` R6.)

While an anomaly waits for a choice and no failed-strike choice is pending,
`ActionButtons` is hidden and `ChoiceButtons` shows the choices the rules return,
in their order:

| Anomaly | Nodes and labels, left to right |
|---|---|
| Ghost Signal | `Investigate`, `Ignore` |
| Spy Probe | `Attack`, `Ignore`, `Contact` |
| Tomb World | `Destroy`, `Ignore`, `Investigate` |

Node name and label are the same. All are enabled and their detail labels are
empty. The panel is as high as with the actions (Sizes). The buttons are made anew at
each redraw, so that none is left over from an earlier anomaly. A button cannot be freed inside its own `pressed` signal:
take the old ones out of the tree, then `queue_free` them.

### R8. Internal security

(Source: `create_internal_security_panel`, `_update_internal_security_ui`;
`internal_security.md` R14.)

| Node | Label | Detail label | Shown | Enabled |
|---|---|---|---|---|
| `Scramblers` | `Upgrade Scramblers` | `75 res · level {n} / 3` | always | when the rules would not refuse it |
| `SecretPolice` | `Secret Police` | `150 res · inactive` or `150 res · active` | always | the same |
| `RetrievalTeam` | `Retrieval Team` | `50 res · {n} team`, and `50 res · {n} teams` for any number but 1 | always | the same |
| `BuildDecoy` | `Build Decoy` | `100 res` | once Advanced Decoys is owned in this run | the same |
| `EmergencyTeleport` | `Emergency Teleport` | `250 res` | while its upgrade is owned, it has not been used, and a Hunter is active | the same |

The costs are values from the rules, shown as whole numbers, and so are the scrambler
level and its highest value, whether the police are active, and the number of teams. On
turn 1 the three say `75 res · level 0 / 3`, `150 res · inactive` and `50 res · 1 team`.
**What the player has stands beside the button that adds to it, and nowhere else.** At
level 3 and with the police active the cost stays, and the button is disabled. A detail
label is hidden with its button.

These buttons work in every mode except game over, also while a choice is
waiting.

**`DecoyStatus`** says `Decoys: {n}`, on one line, to the right of `BuildDecoyDetail` in
`DecoyRow`. It is **shown exactly while `BuildDecoy` is**: once Advanced Decoys is owned
in this run, in every mode, with 0 decoys too, and after an ending. Before that there can
be no decoy. Its text is set at every redraw, also while it is hidden.

### R9. Research

(Source: `create_research_panel`, `_update_research_ui`;
`research_and_upgrades.md` R2, R6, R11; `hub/decisions.md`, "One resource".)

**The status row**

| Node | Text |
|---|---|
| `CurrentLabel` | `Researching: {name} ({progress}/3)`, or `Idle` |
| `QueueLabel` | `Queue: {name}, {name}`, without the item in progress, or `Queue: —` |

**The upgrades.** One button for each upgrade that is not hidden, in the order of
the tree, under the category's name and the group's title: Weapons (Quantum,
Stealth, Relativistic, Dimensional), Defensive (Core Systems), Special Projects
(Unique Signals). The group titles are always shown, because four upgrades are
called Logistics.

The button's label has one line or two, separated by `\n`. The first is the same in
every state. The second is there only when there is something to say:

```
{name} · {price} res
{state}
```

| State from the rules | Second line | Example | Enabled | Pressing it |
|---|---|---|---|---|
| `OWNED` | `Owned` | `Silent · 200 res` / `Owned` | no | nothing |
| `IN_PROGRESS` | `In progress: {n} turns left`, and `In progress: 1 turn left` for 1 | `Silent · 200 res` / `In progress: 3 turns left` | no | nothing |
| `QUEUED` | `Queued` | `Silent · 200 res` / `Queued` | no | nothing |
| `NEEDS_PREREQUISITE` | `Needs {prerequisite name}` | `Silent · 200 res` / `Needs Precision` | no | nothing |
| `CANNOT_AFFORD` | none | `Silent · 200 res` | no | nothing |
| `AVAILABLE` | none | `Silent · 200 res` | yes, except after the game is over | queues it |

"/" stands for the line break. Without a second line there is no line break either: the
text is the first line and nothing after it. **The size of a button does not change with
its state** (Sizes). A seventh state, `HIDDEN`, has no label: the
button is not shown.

- `{price}` is a whole number, and "res" is the word of the income line. `{n}` is the turns left that the rules return: 3, 2 or 1.
- **Only an `AVAILABLE` upgrade can be pressed.** The press queues it, which takes its price from resources at once, and the redraw shows it as `IN_PROGRESS` or `QUEUED`. There is nothing more to press: when the research finishes, the redraw of that turn shows `OWNED`.
- After the game is over the labels still show the states, and every button is disabled (R11).
- An upgrade that is too dear is only disabled: its price stands on it, and the resources in the header.
- The label is the only thing that tells the other states. There is no tooltip and no color of its own; a disabled button is dimmer, as everywhere in the theme.

**Hidden projects are not shown.** While no upgrade of a category is visible, the
whole category is hidden, name and group title too. At present that is Special
Projects, until a ghost signal is investigated. (**Changed:** the prototype draws
the empty boxes.)

Research works in every mode except game over, also while a choice is waiting.

### R10. The event log

(Source: `create_log`, `log_message`.)

`LogText` shows every entry of the run, oldest at the top. **The turn stands once, as a
heading line `Turn {n}` over the entries of that turn**, and each entry is its message
alone, on a line of its own. For example:

```
Turn 12
No action taken.
Turn 13
Known world KW-01 has returned to the scope.
Turn 15
HUNTER DESTROYED! You are safe... for now.
```

- A heading comes before the first entry and before each entry whose turn differs from that of the entry before it. An entry added to the turn that is last in the log gets no new heading.
- **A turn without entries has no heading**, as turn 14 above.
- The lines are joined by `\n`. There is no empty line, no indent and nothing after the number.
- No entry is `Turn {n}` itself, and the messages stay as the rules give them.

After a redraw that added entries, the log is scrolled to its end, wherever the
player had scrolled it, so the newest entry is visible. A redraw that added none
leaves the position alone. After New Game only the new run's entries are there.

The two lines about known worlds, `Known worlds broadcasting: {count}. Detection
increased by {amount}.` and `Known world {designation} has returned to the scope.`,
come from the rules (`known_worlds.md` R6, R7) and are shown like any other. The
screen adds no line of its own.

So does the line of a strike that paid for traces,
`Strike traced: sector {sector} was still warm. Detection +{amount}.` (`weapons.md` R17). The strike's rule logs it, on the turn of the
strike, and it needs nothing of the screen: it stands under the heading of that turn, plain
like the rest.

The text is plain, in one colour, the headings too. In Godot, `scroll_following` alone is not
enough: it stops following once the player has scrolled up. Scroll to the last
line explicitly.

### R11. Game over

(Source: `_create_game_over_overlay`, `_show_game_over_overlay`,
`start_new_game`; words in `turn_and_endings.md`.)

There are five endings: Mission Complete, Detected, Universe Collapse, First
Contact and A New Path (`hub/decisions.md`, "The oddities, settled"). The screen
shows whichever the rules return. When the game is over, `GameOver` is shown:

- `GameOverTitle`: the ending's title, `#88ff88` for a victory and `#ff8888` for a defeat, at font size 32.
- `GameOverText`: the ending's text, at font size 14.
- `GameOverSummary`: the run summary, below.
- `NewGameButton`: `New Game` (**changed**; the prototype has `New Mission`).
- `MainMenuButton`: `Main Menu`, to the right of `NewGameButton`.

**The run summary** (**new**) is four labels, one under the other, in this order:

| Node | Text | Example |
|---|---|---|
| `SummaryTurn` | `Turn: {n}` | `Turn: 13` |
| `SummaryDetection` | `Detection Level: {n}%` | `Detection Level: 100%` |
| `SummaryInternal` | `Internal Stability: {n}%` | `Internal Stability: 79%` |
| `SummaryResources` | `Resources: {number}`, without the income | `Resources: 857` |

- The values are the turn number, detection, internal stability and resources of the state, rounded and held exactly as in R3: detection drops its fraction, both percentages are held to 0 to 100. So each figure equals the one in the header or the meter behind the shade.
- **No new counter is kept,** by the rules or by the screen. The turn is the state's own number: after a strike that ended the run it is that of the turn that had already started (edge case 8).
- The four are set at every redraw, also during a run, while they are hidden.

**The shade covers the whole screen and takes the mouse.** `GameOverShade` fills the
window and stops every click, every turn of the wheel and every movement of the
pointer. So nothing in `Content` can be pressed, hovered or scrolled, the log, the
readout and the list of known worlds included. It would be so even if a button behind it were enabled. In the trial
it was enough that `GameOverShade` has the mouse filter `STOP` and that the container
that centres the panel has `IGNORE`. A click on the shade or on the panel beside the
two buttons does nothing and does not close the message.

**The keyboard reaches `NewGameButton` and `MainMenuButton` and nothing else.** While
the game is over no control in `Content` can take the focus, and one that had it loses
it. In the trial this was `Content.focus_behavior_recursive`, set at each redraw to
`FOCUS_BEHAVIOR_DISABLED` after an ending and to `FOCUS_BEHAVIOR_INHERITED` otherwise;
without it, Tab went through the disabled buttons behind the shade. No button has the
focus when the message appears, so an Enter or a Space too many does not start a new
run unread. The first Tab goes to New Game, the next to Main Menu, and then around.

**Every button of `Content` is disabled as well**, `MapButton` and `FieldManualButton`
included, which stay shown. The key M does nothing (R18a). `ChoiceButtons` is empty.
`OpenAnalyzer` and the analyzer panel are hidden, the readout is back, and the
scope has stopped (R17). A wrong answer can end the run in the middle of a turn;
the message then appears in the redraw of that press, on the same turn number.
`ActionButtons` is shown again with its five buttons disabled and their detail
labels empty. The rest of the screen shows the final state, the ending's log line
last, and is seen dimly through the shade.

**During a run** `GameOver` is hidden: nothing of it is visible, it takes no click and
no focus, and its two buttons do nothing (R2).

Pressing `NewGameButton` calls New Game on the same generator and redraws. The
shade and the message disappear, turn 1 of a new run is on the screen, `Content` can be
used again by mouse and keyboard, and nothing of the old run is left. New Game is offered nowhere else. It stays on this screen, and the music
goes on.

Pressing `MainMenuButton` sends the play screen's signal `main_menu_requested`,
without arguments, once for each press. It calls no action of the rules and changes
nothing on the screen. The launch scene listens and returns to the title screen
(`title_screen.md` R2). When `scenes/play.tscn` is loaded by itself nobody listens,
and nothing happens. Main Menu is offered nowhere else.

### R12. Which controls are shown and enabled

The mode is the first of these that holds:

1. **game over**
2. **failed-strike choice** pending
3. **anomaly** waiting for a choice
4. **Hunter** active
5. **ordinary signal**

"If allowed" means shown, and enabled unless the rules would refuse it. "Off"
means shown and disabled. "—" means not shown.

| Control | Ordinary signal | Hunter | Anomaly | Failed-strike choice | Game over |
|---|---|---|---|---|---|
| Do Nothing | enabled | enabled | — | — | off |
| Quantum Spy | if allowed (R5) | if allowed (R5) | — | — | off |
| Stealth Probe | if allowed (R5) | if allowed (R5) | — | — | off |
| Relativistic Strike | if allowed (R5) | if allowed (R5) | — | — | off |
| Dimensional Collapse | if allowed (R5) | if allowed (R5) | — | — | off |
| Emergency Dimensional Collapse | — | — | — | if allowed | — |
| Wait It Out | — | — | — | enabled | — |
| The anomaly's choices (Investigate, Ignore, Attack, Contact, Destroy, as offered) | — | — | enabled | — | — |
| Upgrade Scramblers | if allowed | if allowed | if allowed | if allowed | off |
| Secret Police | if allowed | if allowed | if allowed | if allowed | off |
| Retrieval Team | if allowed | if allowed | if allowed | if allowed | off |
| Build Decoy, once its upgrade is owned; otherwise — | if allowed | if allowed | if allowed | if allowed | off |
| Emergency Teleport, once its upgrade is owned and it is not used; otherwise — | — | if allowed | — (a) | — (a) | — (b) |
| Open Frequency Analyzer | shown while the analyzer is open for answers; enabled while the panel is closed, off while it is open (R15) | — | — | — | — |
| The six answers, Close Analyzer | enabled while the panel is open; otherwise — | — | — | — | — |
| Upgrade buttons, not hidden | if `AVAILABLE` (R9) | if `AVAILABLE` (R9) | if `AVAILABLE` (R9) | if `AVAILABLE` (R9) | off |
| New Game | — | — | — | — | enabled |
| Map, and the key M with it | enabled | enabled | enabled | enabled | off |
| Field Manual | enabled | enabled | enabled | enabled | off |
| Main Menu | — | — | — | — | enabled |

**The open analyzer panel is not a mode.** It covers the readout and nothing
else. Every other control keeps the rule in its row while the panel is open.

**The open manual and the open map are not modes either.** While one is open none of the
controls in the table is visible (R18, R18a). When it is closed the table holds again, for the same
mode as before.

**A returning world is an ordinary signal** here, with the same controls. **The
known-worlds panel has no controls** and is shown in every mode, after an ending too.

(a) "If allowed" when a Hunter is active as well: it arrived on the anomaly's
turn, or it is the target of the failed strike.
(b) "Off" if a Hunter is still active when the game ends.

### R13. The layout scene by itself

(**New.** Source: `hub/roadmap.md`, Stage 1b, "The layout scene".)

`scenes/main_screen.tscn` holds the layout only. `scenes/play.tscn` is the same
scene with a game, a field manual and a galactic map connected to it, and is the one that is
played. The layout
scene, run or opened in the editor by itself, must not look like a game in
progress: **no label, button or text area in it contains a digit.**

Every label whose text a redraw sets holds a neutral stand-in in the scene:

| Region | Node | Stand-in |
|---|---|---|
| Header | `TurnLabel` | `Turn: —` |
| | `ResourcesLabel` | `Resources: —` |
| | `ThreatsLabel` | `Latent threats: —` |
| | `ArchiveLabel` | `Catalogued: — · Confirmed strikes: —` |
| Meters | `ValueLabel` of `DetectionMeter` | `—` |
| | `ValueLabel` of `UniverseMeter` | `—` |
| | `ValueLabel` of `InternalMeter` | `—` |
| Signal | `SignalTitle` | `Signal: —` |
| | `AttemptsLabel` | `Attempts remaining: — · Wrong match raises detection` |
| Actions | `DoNothingDetail` | `—` |
| | `QuantumSpyDetail`, `StealthProbeDetail`, `RelativisticStrikeDetail`, `DimensionalCollapseDetail` | `Cost: —` and `Effectiveness: —`, on two lines |
| Internal security | `ScramblersDetail` | `— res · level —` |
| | `SecretPoliceDetail` | `— res · —` |
| | `RetrievalTeamDetail` | `— res · — teams` |
| | `BuildDecoyDetail`, `EmergencyTeleportDetail` | `— res` |
| | `DecoyStatus` | `Decoys: —` |
| Research | `CurrentLabel` | `Researching: —` |
| | `QueueLabel` | `Queue: …` |

- These are 22 labels. "—" is U+2014 and "…" is U+2026. `QueueLabel` differs from the others because `Queue: —` is a real text, that of an empty queue (R9).
- `Readout`, `LogText`, `KnownWorldsText`, `GameOverTitle`, `GameOverText` and the four labels of `GameOverSummary` are empty. So `No known worlds.` is not in the scene; it comes with the first redraw. The four are not among the 22: they hold no stand-in, because they are never seen before an ending.
- **The look is there.** The root has the shared theme when the scene is loaded alone, and `Background` is shown.
- The three bars of the meters stand at 0, and that of `DetectionMeter` is a `CalmBar`.
- `Scope` is on standby (`scope.md` R8) and does not react to the mouse (R17), and `Spectrum` has no bars (R16).
- The headings, the group titles, `AnalyzerTitle` and the labels of the buttons are fixed and stay as they are. That includes `OpenAnalyzer`, `CloseAnalyzer`, the six answers, `MapButton` (`Map`), `FieldManualButton` (`Field Manual`) and `MainMenuButton` (`Main Menu`).
- **Neither the manual nor the map is in the layout scene.** `scenes/play.tscn` adds both. `MapButton` and `FieldManualButton` are shown and enabled in the layout scene, and do nothing there; nor does the key M. The scene by itself opens nothing. `NewGameButton` and `MainMenuButton` are hidden with `GameOver`.
- There are no upgrade buttons and no choice buttons: the connected screen makes them. `ChoiceButtons`, `BuildDecoy` with `DecoyRow`, `EmergencyTeleport` with its detail label, `TurnReport`, `OpenAnalyzer`, `AnalyzerPanel`, `SpecialProjects` and `GameOver` are hidden.

The first redraw of the connected screen, when it starts, replaces every stand-in,
those of hidden labels too, such as `AttemptsLabel` in the closed panel. So a
player never sees one.

### R14. Names that may not come back

(**New.** Source: `hub/decisions.md`, "One resource"; `hub/roadmap.md`, Stage 1b,
Acceptance.)

Resources are the only currency, so no `.gd` file under `scripts/` and no `.tscn`
file under `scenes/`, in any folder below them, mentions one of the currencies
that were removed. That covers words, identifiers, node names, texts and comments
alike. A file fails if any of these is found in it:

| # | Pattern |
|---|---|
| 1 | The word research or upgrade followed by point or points, with a space, an underscore, a hyphen or nothing between, in any case, and with no small letter after it. This also finds the words inside a longer identifier or node name. |
| 2 | The two-letter abbreviation of either (its two initials), both letters capital, with no letter or digit directly before or after it. An underscore does not count as a letter, so this finds it as a whole word and as a part of a constant's name. |
| 3 | The abbreviation that begins with R, also in small letters under the same condition, and with a capital and a small letter where a part of a name begins: no capital directly before it, no small letter directly after it. |
| 4 | The abbreviation that begins with U, with a small second letter, as the start of a name: no letter or digit before it, and after it, with an underscore or nothing between, point, points, bonus, cost or label. |

Ordinary words must not trigger it: "up" as a word, "set up", `setup`,
`scrolled_up`, `upgrade`, `upgrade_state`, "Upgrade Scramblers", "research
pointer", `corpse`.

Pattern 2 also finds the engine's own constants for the upward direction and for
keys such as "page up". Nothing uses them now. If a later stage needs one, the
test names that constant as an exception.

### R15. The analyzer button and the analyzer panel

(Source: `create_signal_display`, `_update_ui`, `_open_decipher`,
`_close_decipher_panel`, `_on_decipher_guess`; `DecipherPanel`. The rules are in
`analyzer.md`.)

"Open for answers" is `is_open` of `analyzer.md` R10: the rules would accept an
answer now. The screen reads it at every redraw and works out none of it.

| Node | Text | Shown | Enabled |
|---|---|---|---|
| `OpenAnalyzer` | `Open Frequency Analyzer` | exactly while the analyzer is open for answers | while the panel is closed |
| `AnalyzerPanel` | – | while it is open; `Readout` is shown exactly when it is not | – |
| `AnalyzerTitle` | `Frequency Analysis — match the peak pattern` | with the panel | – |
| `AttemptsLabel` | `Attempts remaining: {n} · Wrong match raises detection`, with the attempts left that the rules return | with the panel | – |
| `Spectrum` | the ten bars (R16) | with the panel | – |
| The six in `Answers` | the labels of `analyzer.md` R3, in its order: `Natural noise`, `Simple pulse`, `Complex beat`, `Stepped math`, `Broadcast`, `Echo decay` | with the panel | while the panel is open |
| `CloseAnalyzer` | `Close Analyzer` | with the panel | while the panel is open |

- While the panel is open, `OpenAnalyzer` stays where it is, **shown and disabled**. The panel is closed with `CloseAnalyzer`.
- While the panel is closed, its seven buttons are disabled as well as hidden, so that a `pressed` signal sent to them by code does nothing.
- **The six answers look alike** in every way but their label, before and after any answer. They are plain buttons with no color of their own. Nothing marks one as right, wrong or already tried.
- None of these controls has a tooltip.
- `AttemptsLabel` is set at every redraw, also while the panel is hidden. It says `2` on a new signal, a Hunter or an anomaly included, `1` after one wrong answer and `0` after two.

**Opening.** The panel opens only by a press on `OpenAnalyzer` or by a left click on the
scope, which is the same press (R17). It never opens by
itself, and is closed when the screen starts.

**An answer.** A press on one of the six submits its id at once. There is no
second step to confirm it. The redraw then shows what `analyzer.md` R8 or R9 did:

| After | The panel | The rest |
|---|---|---|
| a right answer | closes | `OpenAnalyzer` is gone; the readout is back, names the modulation, and is scrolled to the verified block (R4) |
| the first wrong answer | **stays open**, with `Attempts remaining: 1` and the bars of the second spectrum | detection 10 higher, the log line |
| the second wrong answer | closes | `OpenAnalyzer` is gone; the readout is back, still `unresolved`, with no new block |
| a wrong answer that ends the run | closes | the game-over message (R11) |

**Closing.** The panel is closed by a press on `CloseAnalyzer`, and by any redraw
that finds

1. a new signal (R2), which covers a new turn and New Game; or
2. that the analyzer is not open for answers: after a right answer, after the second wrong one, at an ending, while a failed-strike choice is pending, and on an anomaly or a Hunter.

A panel closed in this way does not open again when the analyzer does.

Everything else leaves it open: using the Stealth Probe or the Quantum Spy,
queueing research, the security actions other than the teleport, and refused
presses. A block gained from the probe or the spy meanwhile is in the readout
when the panel is closed (R4).

**Opening and closing by hand change nothing in the game** and log nothing. The
attempts and the bars are the same when the panel is opened again, because both
come from the rules at every redraw.

### R16. The spectrum

(Source: `SpectrumDisplay.paintEvent`. Its margins are made a little smaller, as
the prototype was never less than 110 high.)

`Spectrum` is given `bands` of `analyzer.md` R10 at every redraw: ten levels from
low to high frequency, or an empty array while the analyzer is closed. It draws
inside its own rectangle, `w` wide and `h` high, in pixels, with clipping on:

1. The background, all of the rectangle: (8, 8, 14).
2. The base line: 1 pixel, (60, 62, 80), at y = h − 18, from x = 12 to w − 12.
3. Ten bars standing on the base line. A bar is the larger of 8 and (w − 78) ÷ 10, rounded down, wide. Bar i, from 0, starts at x = 12 + i × (width + 6). Its height is (h − 24) × the level, with the level held to **0.08** to 1, rounded down. So the lowest band is still seen as a bar.
4. `low Hz` at the left end, x = 12, and `high Hz` at the right end, ending at x = w − 12. Font size 11, base of the letters at y = h − 5, colour (120, 122, 140).

| Level | Colour of the bar |
|---|---|
| above 0.75 | (255, 220, 120) |
| above 0.5, up to 0.75 | (140, 200, 255) |
| 0.5 or less | (100, 180, 255) |

The colour comes from the level the rules return, before it is held or rounded,
and from nothing else. With an empty array parts 1, 2 and 4 are drawn and there
are no bars. No number is written on the bars.

At 327×196, its size at 1280×720, a bar is 24 wide, and the heights run from 13 to 172. At 377×104, the size in T44, they run from 6 to 80.

A static function `layout(size: Vector2, bands: Array)` returns the rectangle and
the colour of each bar, so that tests can read them without drawing. These
numbers are not balance numbers and live beside the code that uses them, in
`scripts/ui/`.

### R17. The scope on this screen

(Source: `_refresh_scope`. What the scope shows and how it moves is in
`scope.md`.)

At every redraw the screen gives the scope two things: the signal on the scope
now, and whether the game is over. It gives them in every mode and decides nothing.
What follows, by `scope.md` R8 and R12:

| On the scope | Shown | Moves |
|---|---|---|
| an ordinary signal | the theme of its Doppler phase, the trace of its own shape | yes |
| a Hunter, also on an anomaly's turn | the red alert, with a trace | yes |
| an anomaly | standby | no |
| any of these with a failed-strike choice pending | the same as without it | as without it |
| any of these after the game is over | what was there last | no |
| no game (the layout scene by itself) | standby | no |

- **A left click on the scope opens the analyzer.** It does exactly what a press on `OpenAnalyzer` does, whenever that button is shown and enabled (R15): the panel opens and the screen is redrawn once. Otherwise it does nothing: while the panel is open, on an anomaly or a Hunter, with a failed-strike choice pending, after a right answer or the second wrong one, behind the open manual or map, and after an ending, where the shade takes the click. A click never closes the panel.
  - It counts when the left button goes down on the scope. The other buttons and the wheel do nothing, and neither does a second click. The whole rectangle of the scope counts.
  - **Where it is handled:** in `scripts/ui/analyzer_view.gd`, which owns the button. When it is set up, it sets the scope's mouse filter to `STOP` and connects the scope's `gui_input` signal; the handler goes through the same guarded function as the button's `pressed`. `ScopeView` itself does not change: it makes itself with the filter `IGNORE` and knows no click. So **the scopes of the title screen and of the field manual do not react to the mouse**, nor does that of the layout scene by itself.
  - **The pointer** over the scope is the pointing hand exactly while a click would open the analyzer, and the arrow otherwise. Every redraw sets `mouse_default_cursor_shape` from the button's own `visible` and `disabled`, and not from `is_visible_in_tree()`: a redraw behind the open manual would otherwise leave the arrow there after closing. Godot changes the pointer at once, also when the mouse does not move.
  - The scope cannot take the focus and has no tooltip. The keyboard uses the button.
- The scope is always shown, always at the same size (Sizes), and has no controls. The analyzer panel does not cover it, change it or stop it.
- **Behind the open manual and the open map it stands still.** It is hidden with `Content`, and a scope that is not visible does not move (`scope.md` R12). When the manual or the map is closed the trace goes on from where it was, with no jump. The scopes inside the manual are its own (`field_manual.md` R9).
- **The scope is the only thing in `Content` that moves without a press.** Its movement calls no rule, asks for no redraw of the screen, writes no log line and draws no random number.
- **A redraw does not disturb it.** The scroll value goes on from where it is, also when the signal is new, by `scope.md` R6. What belongs to the old signal, the shape, the colours and the distance, is replaced at once.
- **For tests**, everything the scope does in a frame is in one method that takes the frame's length in seconds; `_process` only calls it. A test stops the animation with `set_process(false)` and steps it by calling the method. A redraw never calls `set_process`, so a stopped scope stays stopped. Whether a step moves the trace is decided inside the method, by `scope.md` R12. The scroll value can be read.

### R18. The Field Manual button and the open manual

(**New.** Source: `hub/decisions.md`, "The title screen, the field manual and
music"; `hub/roadmap.md`, Stage 4.)

| Node | Text | Shown | Enabled |
|---|---|---|---|
| `FieldManualButton` | `Field Manual` | in every mode, with the rest of `Content` | exactly while the game is not over |
| `FieldManual` | in `field_manual.md` | from a press on the button until the manual sends `closed` | – |

The screen holds its own `FieldManual` and does not need the launch scene for it.

**Opening,** by a press on `FieldManualButton` and by nothing else, in this order. The
turn report is closed before it (`turn_report.md` R7). While the map is open the button is
hidden with `Content`, so the manual cannot be opened then.

1. `Content` is hidden. `GameOver` is hidden already, as the button is off after an ending. `Background` stays.
2. `open()` of the manual is called.

**Closing.** The manual closes itself and sends `closed`. The screen then shows
`Content` again and gives `FieldManualButton` the focus, as the title screen does
with its own button (`title_screen.md` R8).

**While it is open** nothing behind it can be pressed, by mouse or by keyboard, or
by a `pressed` signal sent by code (R2). Hiding `Content` is enough for the mouse
and the keyboard, because Godot gives a hidden control neither. A handler that only
looks at `disabled` is not enough for the signal: `disabled` stays as it was. Each
handler also asks `is_visible_in_tree()`.

**Opening and closing change nothing in the run.** No action of the rules is
called, no turn starts, no random draw is made and no log line is written. Neither
asks for a redraw. After closing, these are as they were before opening:

- every text and bar in `Content`, and which of its buttons are shown and enabled;
- the analyzer panel, open or closed, with its attempts and bars;
- the scroll positions of the readout, of the log and of the list of known worlds;
- the scroll value of the scope.

In a trial in Godot 4.8, hiding and showing `Content` kept all of this without any
further code.

**A double click.** `Close` of the manual lies almost exactly where
`FieldManualButton` is, so the second half of a double click on one would press the
other: the manual would open and vanish at once. Therefore: if the first press of a
mouse button after the manual was opened or closed is marked by Godot as a double
click (`InputEventMouseButton.double_click`), the screen marks it as handled in
`_input`, and no control gets it. Every other press goes through. No time is
measured. The map shares this rule (R18a). The launch scene does the same after a change of screen
(`title_screen.md` R2).

**The manual names modulations, and that breaks no rule.** Nothing on this screen
may name the modulation of the signal on the scope before it is verified. The manual
shows all six alike, is given no signal, and does not know which one is on the scope.
Until it is first opened it holds no text but `Field Manual` and `Close`
(`field_manual.md` R2).

### R18a. The Map button, the key M and the open map

(**New.** Source: `hub/decisions.md`, "The galactic map"; `hub/roadmap.md`, Stage 7.)

| Node | Text | Shown | Enabled |
|---|---|---|---|
| `MapButton` | `Map` | in every mode, with the rest of `Content` | exactly while the game is not over |
| `GalacticMap` | in `galactic_map.md` | from its opening until it sends `closed` | – |

The screen holds its own `GalacticMap`, as it holds its own `FieldManual`.

**Opening,** by a press on `MapButton` or by the key M, in this order:

1. The turn report is closed (`turn_report.md` R7), also when the button's signal is sent by code.
2. `Content` is hidden. `GameOver` is hidden already. `Background` stays.
3. `open(state)` of the map is called, with the state of the run.

**Closing.** The map closes itself, by its `Close` button, by M or by Escape
(`galactic_map.md` R11), and sends `closed`. The screen then shows `Content` again and
gives `MapButton` the focus, also if the map was opened by M while another control had it.

**When it can be opened.** At any time during a run: on every kind of signal, while a
failed-strike choice or an anomaly's choice waits, and while the analyzer panel is open.
It cannot be opened

- **after an ending:** `MapButton` is disabled, and M asks the button;
- **while the manual is open:** `MapButton` is hidden with `Content`. For the same reason the manual cannot be opened while the map is.

**The key M does exactly what a press on `MapButton` does,** through the same guarded
function (R2). So it does nothing where the button is disabled or not visible in the
tree, and there is no second list of conditions.

- **Where it is handled:** in `_unhandled_key_input` of `scripts/ui/play_screen.gd`. A press that opens the map is marked as handled.
- It counts when the key goes down. **A repeated key does nothing** (`echo`), so M held down opens the map once, and M held down to close it leaves it closed.
- **One press never does both.** The map gets the key first (Layout, order of the children). If it is open it marks the event as handled before it closes, so the play screen never sees that press. If it is closed it ignores the key, and the play screen opens it after the map has had its turn.
- **Modifier keys.** M counts by `keycode`, the letter on the player's keyboard, with or without Shift and Caps Lock. With Ctrl, Alt or the Windows key (`ctrl_pressed`, `alt_pressed`, `meta_pressed`) it is another key and opens nothing.
- **It works whichever control has the focus,** and with none.
- **A press of M closes a turn report,** as every key does (`turn_report.md` R7), also where it opens nothing, as with Ctrl. While the report is shown one press closes it and opens the map.
- **Escape does nothing on the play screen while the map is closed.** The screen has no code for it. It closes a turn report, as every key does. It does not close the manual (`field_manual.md` R10).

**No control uses M or Escape already.** In a trial in Godot 4.8, with a plain signal and
the analyzer panel open, each of the 26 controls that can take the focus was given it in
turn. Every time Escape went through all controls untouched and changed nothing, and M
opened the map and closed it again.

**While it is open** nothing behind it can be pressed, by mouse, by keyboard or by a
`pressed` signal sent by code, for the reasons in R18.

**Opening and closing change nothing in the run.** No method of `Game` is called, no turn
starts, no random draw is made, no log line is written, and neither asks for a redraw.
After closing, everything in the list of R18 is as it was: texts, bars and buttons, the
analyzer panel, the scroll positions and the scroll value of the scope. The panel of R19
is hidden with `Content` and the same afterwards.

**A double click.** The rule of R18 holds for the map too, and the two share it: if the
first press of a mouse button after the manual **or the map** was opened or closed is
marked as a double click, the screen marks it as handled. So

- a double click on `MapButton` opens the map, and it stays open;
- a double click on the map's `Close` closes it, and nothing else happens. **Without the rule the second half would open the field manual,** whose button lies under that `Close` (Sizes). The trial showed it.

It makes no difference whether the button or a key opened or closed the map.

### R19. The known-worlds panel

(**New.** Source: `hub/decisions.md`, "Worlds that remember"; `hub/roadmap.md`,
Stage 6. The values are those of `known_worlds.md` R13.)

`KnownWorldsPanel` is always shown with the rest of `Content`. Its heading is
`Known Worlds`. At every redraw `KnownWorldsText` shows every entry of
`KnownWorlds.panel_entries(state)`, **one line for each world, in the order the rules
give**: the world that changed most recently is at the top. The screen sorts nothing.

`{designation} · turn {turn first logged} · {status}`

| Status from the rules | `{status}` |
|---|---|
| `QUIET` | `quiet` |
| `RETURNED` | `returned turn {n}, {stage}` |
| `DESTROYED` | `destroyed turn {n}` |

`{n}` is the turn of the status. For example, on turn 41:

```
KW-03 · turn 14 · destroyed turn 40
KW-02 · turn 12 · returned turn 32, developing
KW-01 · turn 4 · quiet
```

- With no entry the text is `No known worlds.`, on one line.
- The lines are joined by `\n`. There is no empty line between two worlds, and none at the end. No line wraps at the least width of the window, also with a designation and turns of three digits (Sizes).
- The text is plain, in the one color of `ConsoleText`. A destroyed or returned world has no color of its own.
- **The stage is that of the last return** and not the present one. It stays as it is while the world is away, whatever happens to it (Open question 25).
- A world that is on the scope is listed as `returned turn {n}, {stage}` with this turn's number. Nothing marks it further: the readout names it.

**What it never tells.** Two quiet worlds differ in their designation and their turn
and in nothing else: not in words, color, font or tooltip. Their order follows from their turns alone. The
panel shows no stage for a quiet world, does not say which worlds are broadcasting, and
does not count or sort the worlds. It has no tooltip and no accessible name of its own. The
screen has no value from which it could do otherwise (R1).

**Scrolling.** Eight worlds are visible at a time; beyond that the list scrolls.

1. A redraw that finds the same text leaves the position alone.
2. A redraw that changes the text in any way puts the list **at its top**, since the newest change is there.

So after New Game the list is at its top. Both hold also behind the open manual. In the
trial it was enough to keep `scroll_following` off, set the text only if it differs, and
then set the scroll bar to 0.

**During the manual** the panel is hidden with `Content`, and it is the same
afterwards (R18). **After an ending** it lies behind the shade with its last text and
cannot be scrolled. **New Game** empties it: `No known worlds.`

## Edge cases

1. **A Hunter that arrives on an anomaly's turn.** The title and the readout are the Hunter's; the buttons are the anomaly's choices; the teleport is shown if its upgrade is owned. (`hunters.md` R4.) No special code is needed: title, readout and buttons each follow their own rule.
2. **A failed-strike choice and an anomaly together**, after a teleport. The failed-strike choice is shown and the anomaly's is not. The readout is that of whatever is on the scope. (`internal_security.md` R13.)
3. **A failed-strike choice carried to a new signal** by the teleport. Cost and effectiveness in the detail label are for the new signal.
4. **The emergency collapse with an anomaly on the scope** is always disabled. Its detail label shows the values the rules return, such as `Cost: 99999 res`.
5. **The emergency collapse is unaffordable.** It is disabled; Wait It Out and the security buttons are not. If a retrieval team brings in enough, the next redraw enables it.
6. **The cost shown equals the resources shown, and the button is disabled.** Costs are not rounded in the rules (`weapons.md`, edge case 2). The same can happen with the price of an upgrade, which is then only disabled. Do not work around it.
7. **A Quantum Spy takes detection to 100.** This can no longer happen: a spy never changes detection, so the meter stands still, on a success and on a failure (`reconnaissance.md`). The meter can say `100%` with no message only after a first miss against a threat. The failed-strike choice is then shown, and the player goes on with it (`turn_and_endings.md` R5).
8. **A strike that ends the run.** The next turn has already started, so a new signal and the new turn number are behind the shade, and `SummaryTurn` says the new number too (`turn_and_endings.md`).
9. **The game ends on turn 1**, when an ignored spy probe gives the post away. The message is shown as at any other time.
10. **A double click on an action** presses the button twice. If the first press brought the next signal, the second acts on that signal if the button is still there and enabled. See Open question 1.
11. **After a strike has failed** the readout says the signature is catalogued, because the status is looked up at each redraw (`signals.md` R12). Intel gained earlier stays, the suppression line included.
12. **A refused press.** Only a 0% weapon can be refused by pressing an enabled button. The log gets its line and nothing else changes.
13. **Queueing the last affordable project.** Its price leaves resources at once, also when the project has to wait. The same redraw disables every button that can no longer be paid for, in all regions, upgrades that have become too dear included. Their labels do not change.
14. **New Game after a run with everything owned.** Build Decoy, the teleport and Special Projects are gone again, and no upgrade says `Owned`. In the prototype Build Decoy stays (`internal_security.md`, Differences).
15. **A double click on an available upgrade** queues it once and pays once. After the first press the button is disabled.
16. **Research finishes on the turn the game ends.** The upgrade says `Owned` behind the shade (`research_and_upgrades.md`, edge case 10).
17. **A double click on an answer** submits it twice. If it was wrong, the panel is still open after the first, and the second uses up the last attempt: 20 detection in all. If it was right, or that ended the run, the second does nothing. See Open question 13.
18. **A double click on `Open Frequency Analyzer`** opens the panel. The second press finds the button disabled.
19. **A strike with the panel open.** If it succeeds, the next signal closes the panel. If it misses, the failed-strike choice does, and the readout is back while the player chooses. The attempts left do not matter any more.
20. **A probe or spy with the panel open.** The log tells what was learned. The readout has the block, and is scrolled to it when the panel is closed. Its button goes dead as always.
21. **A right answer when the probe and the spy have been used.** The verified block appears above theirs (R4), and the readout goes to it and not to its end.
22. **A right answer that finishes research** can change costs, enable buttons, bring out Build Decoy, or end the wait of the next project, all in the one redraw.
23. **The teleport that brings a new signal while a failed-strike choice is pending.** The analyzer is closed on the new signal too (`analyzer.md`, edge case 12), so `OpenAnalyzer` is not shown until the choice is made and the next ordinary signal arrives.
24. **A wrong answer at detection 90 or more** ends the run at once. The overlay lies over the screen, the turn number is unchanged, and the readout still says `unresolved`.
25. **The log keeps names of earlier signals.** `Decipher success. Pattern matches …` stays in the log after its signal is gone. It tells nothing about the signal on the scope.
26. **A Hunter's time runs out** as a turn starts (`hunters.md` R7). With a decoy, the redraw after that press shows a turn like any other: the new signal or anomaly with its own title, readout, theme and buttons, `Decoys: {n}` one lower, the emergency teleport gone, and the decoy's line in the log as the first of the new turn. If a new Hunter arrives on the same turn, the title says `HUNTER ANALYSIS (10 turns remaining)` and the teleport stays. With no decoy the game-over message `Detected` appears. No special code is needed.
27. **The manual during a failed-strike choice.** After closing, the choice still waits, with the same cost and effectiveness.
28. **The manual during an anomaly.** The anomaly and its choices are the same after closing. The scope is on standby before and after.
29. **The manual during a Hunter.** The turns remaining do not change, and the title still counts the same number.
30. **The manual with the analyzer panel open.** After closing, the panel is open with the same attempts and bars. The hidden readout keeps its position too, and is there when the panel is closed.
31. **A double click on Field Manual** opens the manual, and it stays open. A double click on the manual's `Close` closes it, and it stays closed (R18). `field_manual.md`, edge case 9, says what would happen without that rule.
32. **A double click on Main Menu.** The first press takes this screen away, and the launch scene drops the second (`title_screen.md`, edge case 2). When this screen is loaded by itself the signal is sent twice, nobody listens, and nothing happens.
33. **The manual is opened straight after a press that added a block or a log line,** before the next frame. After closing, the readout and the log are where R4 and R10 say, as if the manual had not been opened.
34. **The pointer is over an action button when the run ends.** The button is disabled, and at the next movement of the mouse it is no longer hovered, because the shade is between them.
35. **The log or the readout was scrolled up when the run ended.** The ending's line brings the log to its end (R10), and it stays there, since it cannot be scrolled any more. The readout stays where R4 puts it.
36. **A double click on the strike that ends the run.** The second half falls on the overlay. On the shade it does nothing. In a window between about 800 and 915 high it can fall on New Game or Main Menu, which then lie partly over the row of the actions. At 1280×720 and at 1920×1080 they lie over no action button. See Open question 22.
37. **Detection falls back below a limit** and the bar goes back a band in the same redraw. The band of the last run is not left after New Game.

38. **A Hunter arrives on the turn a world returns.** The title, the readout and the scope are the Hunter's, and the readout has no `Known world:` line. The log has the return line and then the Hunter's warning, and the panel says `returned turn {n}, {stage}` with this turn's number. The player had no chance to act on the world (`known_worlds.md`, edge case 2).
39. **A world is destroyed.** The redraw after the strike shows the next turn, so the panel says `destroyed turn {n}` with a number one lower than `TurnLabel`. If the strike ended the run it is the same, behind the shade.
40. **A world is added and another returns in the same redraw.** The one that returned is at the top, as its turn is the later one, and the new world is under it. Both are visible.
41. **A strike on a returning world misses.** The `Known world:` line stays while the choice is pending, and the panel still says `returned`. After the choice the world is as it was, unless the emergency collapse has destroyed it.
42. **The choice that ends the run adds a world** (`known_worlds.md`, edge case 16). It is at the top of the list behind the shade, and so visible.
43. **A world becomes advanced while it is away.** The log says that a world is broadcasting, and the panel does not change. If it had returned before, it still has the stage of that return.
44. **A turn or a designation with four digits.** A line of the list can then be wider than its place. It wraps, and nothing is lost. The first line of the readout wraps already with fewer.
45. **A double click on the scope** opens the panel. The second press finds the button disabled, and the panel stays open. The rule of R18 for the first press after the manual was closed holds for the scope too.
46. **A redraw while the pointer is on the scope,** for example after a strike by keyboard that brings an anomaly: the hand becomes an arrow at once.
47. **Several turns pass in one redraw.** This cannot happen by a press; a test can do it. Each turn with entries has its own heading in the log.
48. **The run ends on the turn that has just started.** Its entries and the ending's line stand under one heading, that of the new turn.
49. **The map during a failed-strike choice, an anomaly or a Hunter.** After closing, the choice still waits, with the same costs, and the Hunter's turns are the same number.
50. **The map with the analyzer panel open.** After closing, the panel is open with the same attempts and bars.
51. **M is pressed while a mouse button is held down on an action.** The map opens, and the action is not taken when the button is let go, neither over the map nor after it is closed again.
52. **M, and then Enter or Space.** On the map they press its `Close`. After closing, `MapButton` has the focus, so they open the map again.
53. **M straight after a press that added a block or a log line,** before the next frame. As edge case 33: after closing, the readout and the log are where R4 and R10 say.
54. **M is held down while the run ends** or while the manual is closed. The repeats do nothing; the key has to be let go and pressed again.
55. **M straight after the manual was closed,** in the same frame: the map opens. The two are still never open together, since each opens only while `Content` is shown.
56. **The sector of a returning world** is the one it had on its first visit (`signals.md` R13).
57. **The next signal comes from the sector just struck.** The turn after the hit its line already counts the new trace. This is the soonest a trace is seen in the readout: the hit that leaves it takes its signal away.
58. **The most traces there can be.** A hit ends its turn, so a signal finds at most four live traces, from the four turns before it, and `+40`. A test can put more; the words are the same.
59. **A trace fades as a turn starts.** The line of the new signal no longer counts it. While a signal other than a Hunter stays on the scope the turn number does not change, so its count never does.
60. **The teleport while a failed-strike choice is pending.** The line is that of the new signal: its sector, on the new turn. The emergency collapse is counted in the same way (`weapons.md`, edge case 32), so it adds what the line says.
61. **A Hunter arrives in a warm sector.** Its line is `Sector: {sector}` alone. The traces are still live, and the map shows them. The signal after the Hunter has its count again, if they have not faded.
62. **A spy succeeds with the analyzer panel open.** The line changes in the hidden readout, and is right when the panel is closed.
63. **The run ends by a strike into a warm sector.** The next turn has already started (edge case 8), so the readout behind the shade is that of a new signal, with its own count. The line `Strike traced: …` is in the log.

## How to test

### Headless

Tests load `scenes/play.tscn` directly, not the scene named in the project settings,
which is the launch scene. They set the state through the screen's game object, ask
for a redraw, press buttons by code, and check text and enabled state.

**What the runner needs.** `tests/run_tests.gd` calls the tests inside
`_initialize`, where the root is not yet in the scene tree: a scene added there
never gets `_ready`, and nothing is laid out. Two changes, both tried in Godot
4.8, are enough, and leave the existing tests as they are:

- `await process_frame` as the first line of `_initialize`. After it, `root.add_child(scene)` runs `_ready` before it returns.
- `var result = await instance.call(method_name)`, so that a test may itself wait for frames. Awaiting a plain `String` returns it at once.

**Setting up.** The headless window is only 100×100. Add a plain `Control` with
the size to be tested to the root, and the screen inside it. Hand the screen a
generator with a fixed seed. Free both at the end of the test.

**Pressing.** `button.pressed.emit()` also works on a disabled or hidden button,
so it proves nothing by itself. Use a helper that fails the test unless the
button `is_visible_in_tree()` and is not `disabled`, and then emits.
"Enabled" in the tests below means shown and not disabled. The closed manual's
`Close` is hidden and never disabled, so a test that walks over hidden buttons too
leaves out everything inside `FieldManual`, and for the same reason inside `GalacticMap`. It walks over `Content` **and** `GameOver`:
New Game and Main Menu are not in `Content`.

**Real input** (T67, T80, T81, T84, T99 to T101, T110 to T115, T117, T118, T120). Set the root window's size to 1280×720 first, since it is
100×100 when headless, and to the size under test if that is another, and use `push_input` on the root. A key or a click is a press
and a release. A key event has both `keycode` and `physical_keycode`. A repeat is a press
with `echo` set. Set the size back.

**Reading.** `Readout.get_parsed_text()` gives the text without BBCode. Text,
visibility and enabled state are right as soon as the redraw returns. Sizes and
scroll positions need `await process_frame`, twice after adding the scene.
"At its end" means `value + page >= max_value` on the vertical scroll bar. Where a
paragraph starts is `get_paragraph_offset`. The texts drawn by the scope are
collected as in `scope.md` T19; `Spectrum` draws only its two fixed ones.

**Reading the look.** What a node really uses is `get_theme_font`, `get_theme_font_size`,
`get_theme_color` and `get_theme_stylebox`; `theme_type_variation` alone does not prove
that the theme is there. Expected values are taken from `ConsoleTheme.shared()` and
`ConsolePalette`, and never typed in a test of this screen.

**The scope in tests.** Unless a test is about its movement, stop it (R17).

A **snapshot** is the whole state of the run, log included, and the generator's
`state`. The outcome of a roll is fixed as in the spec that owns it, by searching
for a seed, set just before the press.

"Plain signal" below is an ordinary one at distance 50, not powerful, without
traits, on a habitable planet with complex modulation. So `COMPLEX` is its right
answer, and the tests use `SIMPLE` for a wrong one. No answer needs a seed. "Open
the panel" means to press `OpenAnalyzer`. The "analyzer's buttons" are the seven
inside the panel.

"Owned" in the "Do" column means put directly into the owned set
(`research_and_upgrades.md`, "How to test"), unless the test plays the turns.
"Start a turn" means to start the next turn directly in the rules, and to redraw.
In the texts of upgrade buttons "/" stands for the line break.

**The log.** "Under the heading `Turn 13`" means: after the line `Turn 13` of `LogText`
and before the next line that is a heading, or the end. The tests of rules read
`log_entries`, which does not change.

**Traces.** `sector_traces` is empty unless a test says otherwise, and is set directly in the
state. `NW10` means the entry `{"sector": &"NW", "turn": 10}`. The plain signal with
`threat_level` 57 is in sector `NW`.

**Known worlds.** No test of this screen waits for chance to fill the list. "A list
of" means that the test puts `KnownWorld` records with these fields directly into
`GameState.known_worlds` (`known_worlds.md` R2), and redraws. A record that is not
described further is that of the plain signal, made a threat, with stage and seen
stage `EMERGING`, never seen again and not destroyed. "**A returning world**" is the
plain signal with its `known_world` set to 1, together with record 1: first logged
turn 6, last seen on the turn of the run, and both stages as the test says. For
`ADVANCED` the signal is also powerful, as `known_worlds.md` R8 makes it. T94 and T95
play the turns, with a seed found by result.

| Test | Rule | Do | Expect |
|---|---|---|---|
| **Start** | | | |
| T1 | R2 | Load `res://scenes/play.tscn` by itself, with seed 1 | It is this screen; `Turn: 1`; the readout is not empty; `GameOver` hidden; nothing was pressed |
| T2 | Layout | Load it; look up every name in the tree of regions | All found, with the headings given, `Background`, `GameOverShade`, `GameOverSummary` with its four labels, `TurnReport`, `MapButton`, `FieldManual` and `GalacticMap` included, and none of the names that R8 no longer has. The children of `MainScreen` are `Background`, `Content`, `TurnReport`, `GameOver`, `FieldManual`, `GalacticMap`, in that order, and nothing of `GameOver` is inside `Content`; `Readout` has BBCode on, `LogText` off |
| T3 | Layout | At 1280×720 and 1920×1080, with Advanced Decoys and Emergency Teleport owned, the ghost project revealed and a Hunter on the scope; a list of 12 worlds as in T87, 99 decoys and 12 retrieval teams; redraw, then set the text of each of the 16 upgrade buttons to the longest of its labels in R9, `In progress: 3 turns left` included; again with the failed-strike choice, again after an ending, and again with a plain signal with the panel closed and open | Every visible region, button and label lies inside the screen, the overlay's included; no two of `Header`, `Meters`, `SignalPanel`, `ActionsPanel`, `LogPanel`, `KnownWorldsPanel`, `SecurityPanel`, `ResearchPanel` overlap; the screen's combined minimum size is at most 1280×720. `Scope` is at least 300×100, starts directly under `TitleRow`, and overlaps neither the readout nor the panel; everything in the panel lies inside it. `SecurityPanel` is as wide with the secret police active as without, and at every scrambler level. `Defensive` and `SpecialProjects` start at the same height, side by side |
| **Header and meters** | | | |
| T4 | R3 | A new run | The seven texts in the "On turn 1" columns (choose a seed whose first signal is ordinary) |
| T5 | R3 | Set turn 37, resources 123.44, threats 11, detection 99.95, universe stability −3, internal stability 41; redraw | `Turn: 37`, `Resources: 123.4 (+7)`, `Latent threats: 11`, `99%`, `0%`, `41%`; bars at 99, 0 and 41 |
| **Signal** | | | |
| T6 | R4 | A plain signal, uncatalogued, then catalogued; then verified (set `analyzer_verified`); a Hunter | The parsed text is the eight lines of `signals.md` R12 for it, the sixth the sector line, the fourth `Modulation family: unresolved`; the raw text has `#FFAA44`, then `#88AAFF`. Verified, the fourth line is `Modulation family: Complex modulation`, and the other seven are the same. The Hunter's says `unresolved` |
| T7 | R4 | The three example targets of `reconnaissance.md` R10, each with no, probe, spy and both intel, and each of these not verified and verified | The parsed text is the base lines, then the verified block of `analyzer.md` R11 if verified, then exactly the probe and spy blocks given there, one empty line before each. In the raw text the threat profile is `red` or `#8c8` in the probe's block and in the spy's, by `is_threat`, and the verified technosignature `lime` or `#888`, by `is_civilization`. In the spy's block the last line is `Tech suppression: target suppressed — strikes on this signal add no detection`, for all three targets; in the raw text its label is bold and it has no colour. The three raw examples of R4 are matched |
| T8 | R4 | Each anomaly | The parsed text is that of `anomalies.md` R5 and nothing more |
| T9 | R4 | Hunter with 7 turns; Hunter with 1; failed strike on a plain signal; failed strike on a Hunter; plain signal | The titles of R4, `HUNTER ANALYSIS (1 turns remaining)` included; the banner is the readout's first line for a Hunter only |
| T10 | R4 | Hand the function that builds the BBCode a value containing `[b]x` | The parsed text contains `[b]x` |
| T11 | R4 | At 1280×720 with Special Projects shown, press Stealth Probe and then Quantum Spy, both succeeding; open the panel and press the right answer; then Do Nothing with an ordinary signal following. Again with the right answer first, then the probe | The readout is at its end after the probe and after the spy. After the probe its block, three lines, is whole inside the readout. After the spy the spy's block, from its heading to the end of the suppression line, is whole inside it, and the suppression line takes two lines. After the right answer the heading and both lines of the verified block are whole inside the readout, each time. It is at its top on the new turn |
| **Actions** | | | |
| T12 | R5 | Plain signal, resources 850 | Five buttons shown and enabled, labels in order; details `No cost`; `Cost: 102 res` and `Effectiveness: 80%`; `Cost: 60 res` and 60%; 80 and 90%; 400 and 100% |
| T13 | R5 | The same with Logistics and Precision of the Relativistic Strike owned | `Cost: 65.6 res`, `Effectiveness: 100%` |
| T14 | R5 | Plain signal; resources 80, then 79, then 60, then 59 | Only Do Nothing, Stealth Probe and Relativistic Strike enabled; then only Do Nothing and Stealth Probe, twice; then only Do Nothing |
| T15 | R5 | Plain signal, resources 850; press Stealth Probe, once with a seed that hits and once with one that misses | `Resources: 790 (+7)`; turn and Detection Level unchanged; Stealth Probe disabled, the other four enabled; no choice buttons. Then press Quantum Spy, any seed: `Resources: 688 (+7)`, turn and Detection Level still unchanged, and it is disabled as well. Then press Do Nothing: if the next signal is ordinary, both are enabled again |
| T16 | R5 | Hive mind, resources 850; press Quantum Spy | It was enabled and showed `Effectiveness: 0%`; afterwards the log has the refusal of `reconnaissance.md` R4, resources are 850, and the button is still enabled |
| **Choices** | | | |
| T17 | R6 | Plain signal, resources 850; press Relativistic Strike with a seed that misses | `ActionButtons` hidden; exactly the two choices, with the labels of R6; `Cost: 400 res` and `Effectiveness: 100%`; both enabled; turn unchanged |
| T18 | R6 | As T17 with resources set to 399, redraw; then to 400, redraw | The emergency collapse disabled, then enabled; Wait It Out enabled both times |
| T19 | R6 | As T17; press Wait It Out. Again; press Emergency Dimensional Collapse | The turn number rises by 1 and those two buttons are gone, or the game-over message is shown |
| T20 | R7 | Each anomaly | `ActionButtons` hidden; exactly its choices, in order, all enabled |
| T21 | R7 | Press each choice of each anomaly, each in a fresh run, the tomb world's Destroy once with and once without the disaster | The turn number rises by 1 and the buttons are those of the new signal's mode (R12), or the game-over message is shown |
| T22 | R12, edge cases 1, 2 | An anomaly waiting and a Hunter active, with 10 turns; then also a failed-strike choice pending | The Hunter's title and readout with the anomaly's choices; then the title `HUNTER — OPERATION FAILED — CHOOSE` with only the failed-strike choices |
| **Internal security** | | | |
| T23 | R8 | A new run; then Advanced Decoys owned; then Emergency Teleport owned as well; then a Hunter active; then the teleport used | Three buttons; four; four; five; four. Labels and details as in R8. `DecoyRow` with `Decoys: 0` is shown in the last four and not in the first |
| T24 | R8 | Resources 74, 75, 49, 50, 149, 150, and scrambler level 3 | Each button enabled exactly from its own cost up; Scramblers disabled at level 3 |
| T25 | R8 | Press each button once, with enough resources | The details, the header and the log follow at once: `75 res · level 1 / 3`, `150 res · active`, `Decoys: 1`; the turn changes only for the teleport. With the secret police established first, from internal stability 80 and with a Hunter active: the meter says `100%` after the police, and after the teleport `80%` or `79%`, as the new turn takes 0 or 1 (`rng.randi_range(0, 1)`, `internal_security.md`). A test that needs one of the two finds the seed by result. A decoy built before the teleport is still there after it |
| T26 | R8 | Press Retrieval Team during an anomaly and during a failed-strike choice | It works, and the choices are still there |
| **Research** | | | |
| T27 | R9 | A new run | 15 upgrade buttons, no Special Projects. Nine have one line and are enabled: the four Logistics, Advanced, Cloaked, Precision, Void and Improved Cloaking. The other six say `Needs …` with the name of their prerequisite and are disabled. `Idle`; `Queue: —` |
| T28 | R9 | Put the Relativistic Strike's Silent in each visible state and redraw each time: owned; in progress with progress 0, 1 and 2; in the queue; Precision not owned; Precision owned with resources 199.9, then 200. Then, with the ghost project revealed, each of the 16 upgrades in each visible state it can have | For Silent the examples of R9, with `3 turns left`, `2 turns left` and `1 turn left`; with 199.9 and with 200 resources the text is `Silent · 200 res`, without a line break, and the other states have two lines and differ; it is enabled only with 200. Every label of every upgrade has the first line `{name} · {price} res` with the price of `research_and_upgrades.md` R3 |
| T29 | R9 | A new run, resources 370, redraw; press Precision, then Relativistic Logistics; start three turns. Set resources to 199, redraw; to 200, redraw; press Silent | `Resources: 290 (+7)`, then `Resources: 220 (+7)`; `Researching: Precision (0/3)` and `Queue: Logistics`; Precision says `In progress: 3 turns left`, Logistics `Queued`, Silent `Needs Precision`, all disabled. After one and two turns `(1/3)` and `2 turns left`, `(2/3)` and `1 turn left`. After the third, with no other press: `Precision · 80 res` / `Owned`, `Researching: Logistics (0/3)`, `Queue: —`, `Resources: 241 (+7)`. Silent is then disabled at 199 and enabled at 200, both times with one line. After the press `Resources: 0 (+7)`, `Queued` and `Queue: Silent` |
| T30 | R9 | Reveal the ghost project; then New Game | Special Projects appears with `Decode Ghost Signal · 50 res`, one line; then it is gone |
| T42 | R9, edge cases 13, 15 | Plain signal, resources 150; redraw; press Precision; then emit `pressed` on it once more | Before: Quantum Spy (102), Stealth Probe, Relativistic Strike, Scramblers, Secret Police, Retrieval Team and Stealth's Logistics (85) are enabled. After the first press: `Resources: 70 (+7)`, the turn unchanged, the log's last line `Queued research: Precision`; of those seven only Stealth Probe (60) and Retrieval Team (50) are still enabled; Stealth's Logistics is disabled and its label is as before; Relativistic Logistics (70) is still enabled. The second changes nothing |
| **Log** | | | |
| T31 | R10 | 60 entries on turns 1 to 60, one of them containing `[b]`; redraw. Scroll to the top; redraw; then add one entry on turn 60 and redraw | 120 lines, for each turn `Turn {n}` and under it the message, `[b]` shown as it is; at its end; then still at the top; then 121 lines, with no second `Turn 60`, and at its end again |
| **Game over** | | | |
| T32 | R11 | Reach each of the five endings, Mission Complete, Detected, Universe Collapse, First Contact and A New Path, through the rules, setting the state where play cannot | The analyzer panel was open before, where the signal allows it. Title and text of `turn_and_endings.md`; `NewGameButton` and `MainMenuButton` are the only enabled buttons on the whole screen (walk the tree), and every button of `Content`, hidden ones included, is disabled; the last log line is the ending's |
| T33 | R11 | After an ending with every upgrade owned, press New Game | As T4, with `GameOver` hidden, only turn 1 in the log, 15 upgrade buttons, none of them `Owned`, three security buttons. `FieldManualButton` is enabled again and `MainMenuButton` is not visible |
| **All modes** | | | |
| T34 | R12 | Put the run in each of the five modes, resources ample; the ordinary signal four times: panel closed, panel open, verified, and with no attempts left | The set of shown buttons and the set of enabled ones match the table's column, Map, Field Manual and Main Menu included. A mode that shows any other button fails. The panel adds exactly the analyzer's seven buttons to those shown, and takes only `OpenAnalyzer` from those enabled |
| T35 | R2, R17 | In each mode, and for an ordinary signal also with the panel open, stop the scope and take a snapshot; redraw 20 times, take another; then step the scope 20 times with a redraw after each, and take a third | The snapshots are equal, and so is every text on the screen and every bar. The panel is still open where it was. The 20 redraws alone leave the scope's scroll value as it was |
| T36 | R2, R15, R17 | Two games with seed 42. On the first, press the policy of T37 up to 30 times. After each press redraw five extra times, step the scope, and, if `OpenAnalyzer` can be pressed, open the panel and close it. On the second, without a scene, call the matching actions of the rules. | Equal snapshots after every action |
| T37 | R2, R11 | Seed 1; until the game is over, press the first enabled one of Relativistic Strike, Wait It Out, Ignore, Do Nothing; then New Game. The policy never touches the analyzer. Once with the panel left closed, and once opening it whenever that is possible | Each time it ends within 500 presses, with the message shown, the panel closed, and `NewGameButton` and `MainMenuButton` the only enabled buttons; both runs have equal snapshots at the end; after New Game, `Turn: 1`, and the panel is closed |
| T38 | R1 | Read the source files | No file in `scripts/ui/` calls `randf`, `randi`, `randf_range`, `randi_range`, `randfn`, `rand_weighted`, `pick_random` or `shuffle`; no file in `scripts/sim/` mentions `scripts/ui` |
| T41 | R14 | Read every `.gd` file under `scripts/` and every `.tscn` file under `scenes/`, with all folders below them, as plain text, comments and strings included. Also run the check on short samples written in the test: at least two for each of the four patterns (a constant's name, a variable, a node name, a text shown, a comment), and all the ordinary words of R14 | No file has a match, and the test fails if it finds no `.gd` or no `.tscn` file to read. The message names the file, the line and the match. Every bad sample is found and no ordinary one is |
| **The layout scene** | | | |
| T39 | R13 | Load `scenes/main_screen.tscn` without a game, add it to the tree and wait two frames. Walk every `Label`, `Button` and `RichTextLabel`, hidden ones included | No text contains a digit 0 to 9; the 22 stand-ins are exactly those of R13; the nine empty nodes are empty, the four summary labels and `KnownWorldsText` among them; the three bars stand at 0; the scope is on standby and `Spectrum` has no bars; `OpenAnalyzer` and `AnalyzerPanel` are hidden; no upgrade and no choice buttons. `MapButton` says `Map` and `FieldManualButton` says `Field Manual`, and both are shown; `MainMenuButton` says `Main Menu` and is not visible, and there is neither a `FieldManual` nor a `GalacticMap` in the scene |
| T40 | R13 | Load `scenes/play.tscn` with seed 1 and add it to the tree; press nothing | Each of the 22 labels, hidden ones included, has a text other than its stand-in. `FieldManual` and `GalacticMap` are there and hidden |
| **The analyzer and the scope** | | | |
| T43 | R15 | Plain signal, redraw; take a snapshot; open the panel; press `CloseAnalyzer`; open it again | Before: `OpenAnalyzer` shown and enabled, the panel hidden, the readout shown. Open: the panel shown, the readout hidden, `OpenAnalyzer` shown and disabled; title, `Attempts remaining: 2 · Wrong match raises detection`, the six labels in order and equal to those the rules return, all enabled, `Close Analyzer`. Closed: as before. The second time the bars are the same as the first. The snapshot never changes, so no log line was added |
| T44 | R16 | `layout` at 377×104 with the levels 0.05, 0.08, 0.3, 0.5, 0.51, 0.75, 0.76, 0.9, 1.0, 0.2; then with an empty array. Then a plain signal with the panel open | Heights 6, 6, 24, 40, 40, 60, 60, 72, 80, 16, give or take 1; all 29 wide, the first at x = 12 and the last ending at 356; the colours change between 0.5 and 0.51 and between 0.75 and 0.76. No bars for the empty array. On the screen, the ten levels are the `bands` the rules return |
| T45 | R15, R4, R11 | Plain signal, probe and spy unused; open the panel and press `COMPLEX` | The panel and `OpenAnalyzer` are hidden and the readout is shown. It says `Modulation family: Complex modulation` and has the verified block, `CONFIRMED — artificial origin` in `lime`. The log ends with the two lines of `analyzer.md` R8. Turn, resources and detection on the screen are unchanged, and the five actions as they were. With a gas giant that is not a civilization: `NOT DETECTED — natural` in `#888`, one log line |
| T46 | R5, R9, edge case 22 | Plain signal, resources 70, Relativistic Logistics in progress with progress 2, Precision queued; redraw; open the panel; press the right answer. Again with Advanced Decoys in progress with progress 2 and resources 100 | Before: `Cost: 80 res`, the strike disabled. After that one press, on the same turn: `Cost: 65.6 res`, the strike enabled, Logistics `Owned`, `Researching: Precision (0/3)`. In the second case Build Decoy appears, enabled |
| T47 | R15 | Plain signal, detection 20; open the panel; press `SIMPLE`; then close the panel and open it again | The panel is still open; `Attempts remaining: 1 · Wrong match raises detection`; `30%`; the turn number unchanged; the bars are those of the second spectrum and differ from the first; the six answers look and are enabled as before; the readout, hidden, is unchanged. After closing and opening the same attempts and bars |
| T48 | R15, edge case 17 | As T47, without closing; press `SIMPLE` again; then emit `pressed` on it once more | `40%`; the panel and `OpenAnalyzer` are hidden; the readout is shown, says `unresolved` and has no block; the log ends with the mismatch line and `Analyzer exhausted on this signature.` The last changes nothing |
| T49 | R11, R15, edge case 24 | Plain signal, detection 90; open the panel; press `SIMPLE`; then New Game. Again with one attempt left | The message `Detected`; the panel hidden; `NewGameButton` and `MainMenuButton` are the only enabled buttons; the turn number unchanged; the log's last line is the ending's; the readout says `unresolved`; the scope still shows the signal and a step does not move it. After New Game the panel is closed, `AttemptsLabel` says `2`, and `OpenAnalyzer` is shown if the signal is ordinary |
| T50 | R2, R15 | Plain signal, one wrong answer given, the panel open. Press Do Nothing, with seeds after which the next is an ordinary signal, an anomaly, a Hunter (detection set to 60 before it). Also, on turn 1 with the panel open, start a New Game directly in the rules, and redraw | Each time the panel is closed, the readout is shown and at its top, and `AttemptsLabel` says `2`. `OpenAnalyzer` is shown and enabled on an ordinary signal, hidden on the other two. Opened on the new ordinary signal, the bars are its own first spectrum |
| T51 | R12, R15, edge case 20 | Plain signal, resources ample, 1280×720 with Special Projects shown; open the panel; press Stealth Probe, succeeding, then Upgrade Scramblers, then an available upgrade; then `CloseAnalyzer` | Each press works as with the panel closed, and the panel stays open with the same attempts and bars. After closing, the readout has the probe's block and is at its end |
| T52 | R12, R15, edge case 19 | Plain signal, resources ample; open the panel; press Relativistic Strike with a seed that misses; then Wait It Out | The panel and `OpenAnalyzer` are hidden, the readout is shown, and the two choices are there. On the next turn the panel is still closed |
| T53 | R15 | Open the panel on a plain signal; then set in turn: each of the three anomalies, a Hunter, a failed-strike choice pending, `analyzer_verified`, attempts 0, the game over; redraw. Then emit `pressed` on `OpenAnalyzer` and on each of the analyzer's buttons | Each time `OpenAnalyzer` and the panel are hidden, the readout is shown, and all eight buttons cannot be pressed. The emitted signals open nothing and leave the snapshot unchanged |
| T54 | R1, R15, R4, `hub/decisions.md` | A new run with no answer given. Put on the scope, by hand and with the same estimate, signals that are alike in every field, `is_civilization` and `is_threat` included, and differ only in `signal_type`: the five ordinary ones, then five Hunters. For the ordinary ones do it with the panel closed, open, after one wrong answer, after two (always `REPEATING_ECHO`, which is wrong for all five), and with the probe's and the spy's block shown. Collect every text on the whole screen, hidden ones too: labels, buttons, the parsed readout, the log, the texts the scope and `Spectrum` draw, every tooltip and every accessible name | **For each situation all five give the same texts**, the six answer labels included. Leaving out those six buttons, no text contains a signal type's display name, its id or its answer label. The six buttons have the same theme, colours and tooltip (none) as one another |
| T55 | R17 | Redraw with: an ordinary signal of each phase; a Hunter; each anomaly; an anomaly's choice waiting with a Hunter on the scope; a failed-strike choice pending; each of an ordinary signal, a Hunter and an anomaly after the game is over. In each, step the scope by 1 second | Theme and standby as in the table of R17 and `scope.md` R7, right after the redraw, without a step. The scroll value moves exactly where the table says so |
| T56 | R17, R2 | Plain signal; stop the scope; note the scroll value, a snapshot, all texts and the number of redraws; step it 100 times by 0.05 seconds. Then redraw. Then press Do Nothing with an ordinary signal following | The scroll value has changed, and nothing else. A redraw leaves the value alone, and does not start the scope again: after two more frames of the tree the value is the same. The new signal's theme and seed are there at once, and the value goes on from where it was |
| T57 | R1 | Read the files in `scripts/ui/`, without comments | `signal_type` is mentioned only in the scope's files (`scope_trace.gd`, `scope_view.gd`) |
| T58 | Sizes | At 1280×720 and 1920×1080, Special Projects hidden and shown: note the rectangle of `Scope` with a plain signal; open the panel; press the right answer. Again with two wrong ones | The rectangle never changes, and is the same with Special Projects hidden and shown. The panel's rectangle is the one the readout had. At 1280×720 the scope and the readout are at least 240 high |
| **The decoy** | | | |
| T59 | R4, R8, R17, edge case 26 | **A decoy saves the player.** The set Hunter with 1 turn remaining, 1 decoy; redraw; press Do Nothing. The seed by result: no anomaly and no new Hunter on turn 13 | Before: the title `HUNTER ANALYSIS (1 turns remaining)`, `Decoys: 1`, the red alert theme. After: `Turn: 13`; the title is that of an ordinary signal, `Signal Analysis`, in the default colour; `Decoys: 0`; `60%`; the internal meter `99%` or `100%`; `Resources: 857 (+7)`. The log has the line `A decoy was destroyed, saving you from the Hunter's attack!` exactly once, as the only line under the heading `Turn 13`, and no line with `FAILURE!`. `GameOver` is hidden. The readout has no banner. The scope has the theme of the new signal's Doppler phase and not the red alert, and a step moves it. Do Nothing and `OpenAnalyzer` are shown and enabled |
| T60 | R11, edge case 26 | **No decoy.** The same with 0 decoys; press Do Nothing. Seed 1; any other gives the same | `GameOver` is shown, with the title `Detected` and its text; `100%`; `Turn: 13`; `Decoys: 0`. Under the heading `Turn 13` the log has `FAILURE! The Hunter tracked you down!` once and no line with `A decoy was destroyed`; its last line is `DISASTER! A powerful civilization has detected you!`. The scope still has the red alert theme, and a step does not move it. `NewGameButton` and `MainMenuButton` are the only enabled buttons |
| T61 | R4, R8 | **A strike spends no decoy.** The set Hunter with 5 turns remaining, 2 decoys, detection 20; redraw; press Relativistic Strike. The seed by result: the strike hits, and turn 13 brings no anomaly. Again with 0 decoys and the same seed | Before: `Decoys: 2`, and the strike's detail says `Cost: 80 res` and `Effectiveness: 40%`. After: `Decoys: 2`; `Turn: 13`; the title `Signal Analysis`; `50%`; `Resources: 777 (+7)`; `Latent threats: 10`; `Confirmed strikes: 0` in `ArchiveLabel`. Under the heading `Turn 12` the log has `HUNTER DESTROYED! You are safe... for now.` once and no line with `A decoy was destroyed`. No choice buttons; `GameOver` is hidden; the scope no longer has the red alert theme. With 0 decoys everything is the same but `Decoys: 0`, before and after |
| **The field manual and the main menu** | | | |
| T62 | R12, R18 | Each situation of T34, a Hunter with an anomaly waiting included. Read the two new buttons; then, after the game is over, send `pressed` from `FieldManualButton` by code | `FieldManualButton` says `Field Manual`, and is shown and enabled in every situation but game over, where it is shown and disabled. `MainMenuButton` says `Main Menu`, and is visible and enabled after the game is over and not visible in any other. The signal by code opens nothing: `FieldManual` stays hidden and `Content` visible |
| T63 | R18, edge cases 27 to 30 | In each situation of T34 but game over, at 1280×720: note `state.snapshot()`, the number of log entries, `LogText`, the generator's `state`, every text and bar in `Content`, its shown and its enabled buttons, whether the analyzer panel is open, and the number of redraws. Press `FieldManualButton`; two frames; press the manual's `Close`; two frames; note them again | While open: `FieldManual` is visible and `Content` is not. After closing the reverse, and `FieldManualButton` has the focus. All that was noted is equal, the number of redraws included |
| T64 | R18, R17, edge case 30 | 1280×720, Special Projects shown, 60 log entries, a plain signal with the probe's and the spy's block. Set the readout's scroll bar to 40 and the log's to 300; step the scope by 1 second. Press `FieldManualButton`; two frames; step the scope by 1 second; close; two frames; step it by 1 second. Again with the analyzer panel open after one wrong answer, the log set to 300 after it; close the panel at the end | After closing the manual the readout is at 40 and the log at 300. The scope's scroll value is the same before opening, after the step behind the manual, and after closing: 0.545455, give or take 0.0001. After the last step it is 1.090909. The second time the panel is still open with `Attempts remaining: 1 · Wrong match raises detection` and the same bars, and the readout is at 40 after the panel is closed |
| T65 | R2, R18 | In each situation of T34 but game over, resources ample: open the manual. Send `pressed` by code from every button of `Content` and of `GameOver`, hidden ones included: actions, choices, security, upgrades, the analyzer's, New Game, Main Menu, Map and Field Manual. Then ask for a redraw | After each signal the snapshot, the generator's `state` and the number of redraws are as before, `main_menu_requested` was not sent, and the manual is open. The redraw leaves the manual open and `Content` hidden. After closing, the analyzer panel is as it was before |
| T66 | R18, edge case 33 | 1280×720, Special Projects shown, 60 log entries, plain signal. Press Stealth Probe, with a seed that hits, and in the same frame `FieldManualButton`; close at once, and again after three frames | Both times, two frames after closing, the readout is at its end with the probe's block, and the log is at its end |
| T67 | R18, edge case 31 | **Real input,** plain signal. Click on the middle of `FieldManualButton`; send a second click there marked as a double click; click there again, unmarked; send one more marked as a double click. Then send Enter, 20 times Tab, and Enter | After the four clicks the manual is open, open, closed, closed. After the first Enter it is open, because `FieldManualButton` had the focus. During the Tabs the focus is never inside `Content` or `GameOver`. After the last Enter it is closed. The snapshot never changes |
| T68 | R11, edge case 32 | Count `main_menu_requested`. During a run send `pressed` from `MainMenuButton` by code. Bring the run to an ending; note the snapshot, the generator's `state` and every text; press `MainMenuButton`. Then press `NewGameButton` | The count is 0 during the run and 1 after the press. Everything noted is unchanged, the message is still shown, and both buttons are still enabled. New Game then works as in T33, and the count stays 1 |
| T69 | Sizes, R1 | At 1280×720 and 1920×1080: read the places of the new nodes, with the manual closed, open, and after an ending. Read the code of `main_screen.gd` and `play_screen.gd`, without comments | `FieldManualButton` ends where `Header` ends, and `Header` is 28 high. `MainMenuButton` is to the right of `NewGameButton`, in the same row, and both lie inside `GameOverPanel`. The open `FieldManual` has the rectangle of the screen. The code names neither `MusicPlayer` nor `App`, each as a whole word |
| **The quiet spy** | | | |
| T70 | R4 | **The suppression line.** Plain signal, 850 resources. Read the parsed readout (a) before any press; (b) after Stealth Probe, with a seed that hits; (c) then after Quantum Spy, with a seed that hits; (d) then after Do Nothing, with a seed after which the next signal is ordinary. In fresh runs: (e) after Quantum Spy with a seed that misses; (f) after a Quantum Spy that hits and then a Relativistic Strike that misses (on a suppressed target its first draw is the hit roll) | Only in (c) and (f) does the readout have the line `Tech suppression: target suppressed — strikes on this signal add no detection`, once, as its last line. In (a), (b), (d) and (e) it does not contain "suppress" in any case, and in (e) it has no block. No label or button and no line of the log contains the word in any of the six |
| T71 | R4, edge case 7 | **The meter stands still.** Plain signal, made a threat and powerful; detection 25, 850 resources; redraw. Press Quantum Spy, once with a hit roll of 1 to 50 and once with 51 to 100. Then after each, press Relativistic Strike with a seed for a hit roll of 1 to 60 | After the spy, both times: `25%`, `Resources: 748 (+7)`, the turn unchanged, no choice buttons. After the strike the turn is one higher; `25%` after the successful spy, `55%` after the failed one |
| T72 | R4 | **A hive mind.** Plain signal with the trait Hive Mind, the Quantum Spy's Advanced owned, 850 resources; redraw; press Quantum Spy with a seed for a hit roll of 1 to 10 | Before: `Effectiveness: 10%`. After: the spy's block is there and ends with `Observed traits: Hive Mind`; the readout does not contain "suppress" |
| T73 | Sizes, R4 | At 1280×720, Special Projects shown, plain signal with the traits Technologically Advanced and Naturally Stealthy. Make both intel blocks appear by presses with seeds that hit, once the probe first and once the spy first | Both times the readout is at its end, and both blocks are whole inside it, from the heading of the first to the end of the suppression line. The suppression line starts two lines above the end of the text. The probe's block is above it, with one empty line between |
| **The console look** | | | |
| T74 | Look, R13 | Load `scenes/main_screen.tscn` alone, and `scenes/play.tscn` with seed 1; add each to the tree | In each the root's `theme` is the same object as `ConsoleTheme.shared()`. `Background` is a `Panel` with the variation `ScreenBackground`, is visible, is the first child and has the rectangle of the screen. Neither scene file contains a `StyleBox` or a font file |
| T75 | Look, Sizes | `scenes/play.tscn`, plain signal; read fonts and sizes | The console font of `ConsoleTheme.shared()`: `normal_font` of `Readout` and `LogText`, `font` of `TurnLabel`, of the `ValueLabel` of `DetectionMeter` and of `StealthProbeDetail`; the bold console font: `bold_font` of `Readout`. The default font: `font` of the heading `Event Log`, of `DoNothing`, of `SignalTitle` and of the upgrade button `RELATIVISTIC_STRIKE_PRECISION`, whose label has a price. Sizes: 14 for `Readout`, `LogText`, `TurnLabel`, the heading and `DoNothing`; 12 for `StealthProbeDetail`, `DecoyStatus`, `KnownWorldsText`, `CloseAnalyzer`, `SIMPLE` and the upgrade button |
| T76 | Look | `scenes/play.tscn` in each situation of T34. Walk every `Label`, `RichTextLabel`, `Button`, `ProgressBar`, `Panel` and `PanelContainer` outside `FieldManual` and `GalacticMap`, hidden ones and those made in code included | Each has the variation of the table in "The look of each part", or none where the table says plain. A node that the table does not cover fails the test. In the failed-strike choice and at each anomaly the detail labels are `DetailLabel` at size 12 and the buttons are plain |
| T77 | R3 | Set detection to 0, 49, 49.99, 50, 74, 74.99, 75 and 100, and then back to 49; redraw after each. At 49 set universe and internal stability to 100, 50, 10 and 0. Then detection 80, redraw, start a New Game directly in the rules, and redraw | The variation and the `bg_color` of the bar's `fill`: `CalmBar` and `ConsolePalette.CALM` up to 49.99, `AmberBar` and `AMBER` from 50 to 74.99, `DangerBar` and `DANGER` from 75, and calm again at 49 and after New Game. `ValueLabel` says `0%`, `49%`, `49%`, `50%`, `74%`, `74%`, `75%`, `100%`, `49%`, always in the same color. The other two bars have no variation and the same fill at every value |
| T78 | R5 | Plain signal with resources 850, then 100, redraw; an ending; a failed-strike choice | `DimensionalCollapse` is enabled, then disabled, then disabled, and each time is a `DangerButton`: its style boxes `normal` and `disabled` are those of that variation in `ConsoleTheme.shared()` and differ from a plain button's. No other button of the screen has that variation, hidden ones and `EmergencyCollapse` included |
| **The overlay** | | | |
| T79 | R11, Sizes | At 1280×720 and 1920×1080: a run, and then an ending, one of victory and one of defeat | During the run `GameOver` and everything in it is not visible. After the ending `GameOver` and `GameOverShade` have the rectangle of the screen. The shade is a `ShadePanel` with the color `ConsolePalette.SHADE`. `GameOverPanel` is centred on it, give or take 1 pixel, is at most 560 wide and opaque, and everything in it lies inside it. `GameOver` comes after `Content` among the children of the screen |
| T80 | R11, edge cases 34, 35 | **Real input,** at 1280×720 and 1920×1080, 60 log entries, plain signal. Move the pointer to the middle of `DoNothing`; bring the run to an ending through the rules, and redraw; two frames. Note the snapshot, the generator's `state`, the number of redraws and the log's scroll value. Move the pointer by one pixel; click there. Set `disabled` of `DoNothing` to false by code, and click again. Turn the wheel up twice over the middle of the log and of the readout. Click on the shade in a corner of the window. Then press Tab four times | After the movement `DoNothing` is not hovered. Nothing that was noted has changed after any of it, and the overlay is still there. The focus is on nothing before the first Tab, and then on `NewGameButton`, `MainMenuButton`, `NewGameButton`, `MainMenuButton` |
| T81 | R11 | **Real input,** at the same two sizes: the same click on `DoNothing`, with a plain signal during a run | The turn number is 1 higher: the hidden overlay takes no click. This also proves that the click of T80 is aimed right |
| T82 | R11 | An ending; read the font sizes of `GameOverTitle` and `GameOverText` | 32 and 14, so the title is at least twice as large. The title's color is `#88ff88` for each victory and `#ff8888` for each defeat |
| T83 | R11 | Set turn 37, resources 123.44, detection 64.95, internal stability 41, and end the run with a victory. Again with turn 12, resources 0, detection 99.95, internal stability −3 and a defeat other than Detected. Then reach Detected by play, as in T60 | The four lines in order: `Turn: 37`, `Detection Level: 64%`, `Internal Stability: 41%`, `Resources: 123.4`, without the income; then `Turn: 12`, `Detection Level: 99%`, `Internal Stability: 0%`, `Resources: 0`; then `Turn: 13`, `Detection Level: 100%`, and the other two by the state. Each time the turn line equals `TurnLabel`, the resources line followed by ` (+7)` equals `ResourcesLabel`, and the two percentages those of the `ValueLabel`s |
| T84 | R11, R2 | After an ending press `NewGameButton` by a real click; then Tab; then, if the signal is ordinary (choose the seed), a real click on `DoNothing` | `GameOver` is not visible, `Turn: 1`; the Tab puts the focus on a control in `Content`; the click brings turn 2. `pressed` sent by code from `NewGameButton` during that run changes nothing |
| **Known worlds** | | | |
| T85 | R19, Look | A new run | `KnownWorldsPanel` is shown with the heading `Known Worlds`. `KnownWorldsText` says `No known worlds.`, has BBCode off and the variation `ConsoleText`; its `normal_font` is the console font of `ConsoleTheme.shared()` and its size is 12. The heading is a plain `Label` at 14 |
| T86 | R19 | Turn 30, a list of five: first logged 6 and quiet; first logged 9, last seen 14, seen stage `DEVELOPING`, stage `ADVANCED`; first logged 11, last seen 17, destroyed 22; first logged 12, last seen 25, both stages `DEVELOPING`; first logged 13, last seen 28, both stages `ADVANCED` | The text is exactly these five lines: `KW-05 · turn 13 · returned turn 28, advanced`, `KW-04 · turn 12 · returned turn 25, developing`, `KW-03 · turn 11 · destroyed turn 22`, `KW-02 · turn 9 · returned turn 14, developing`, `KW-01 · turn 6 · quiet`. They are in the order of `panel_entries(state)` |
| T87 | R19, Sizes | A list of 12 with `number` 89 to 100, first logged turns 112 to 123, last seen 223 to 234, seen stage `DEVELOPING`; 60 log entries. At 1280×720 and 1920×1080, with Special Projects shown and hidden and the analyzer panel closed and open, with the widest labels of T3 | The screen's combined minimum size is at most 1280×720 in all four cases. The first line is `KW-100 · turn 123 · returned turn 234, developing`. `KnownWorldsText` has 12 lines on the screen, so none wraps, is at its top, and its first eight lines are whole inside it. The panel is under the log in the same column, with the same left and right edge, and as high with an empty list. At least seven lines of the log are whole inside `LogText`. `Scope` and `Readout` have the same rectangles as with an empty list |
| T88 | R19, R1, `known_worlds.md` R13 | **A quiet threat and a quiet harmless world.** A natural signal on the scope. A list of two, both quiet: first a threat first logged on turn 6, then a world with `is_threat` false first logged on turn 9. Collect every text of the screen as in T54. Then change the two values of `is_threat` over; redraw; collect again. Then give the threat the stage `DEVELOPING`, then `ADVANCED`, the seen stage unchanged; redraw and collect after each | The panel says `KW-02 · turn 9 · quiet` and `KW-01 · turn 6 · quiet`. With designation and turn taken out, the two lines are equal. **All four collections are equal,** tooltips and accessible names included |
| T89 | R19 | 1280×720. A list of 8; then of 12, redraw. Set the list's scroll bar to 40; redraw. Set the first world to last seen 34, seen stage `DEVELOPING`; redraw. Set the bar to 40; add a 13th, first logged on turn 35; redraw. Set the bar to 40; destroy the second on turn 36; redraw. Set the bar to 40; New Game | With 8 nothing to scroll; with 12 at its top; then at 40; then at its top with `KW-01 · turn 6 · returned turn 34, developing` as the first line; then at its top with `KW-13 · turn 35 · quiet`; then at its top with `KW-02 · turn 7 · destroyed turn 36`; then `No known worlds.` and at its top. (The 12 are first logged on turns 6 to 17.) |
| T90 | R18, R19, R11 | 1280×720, a list of 12, the scroll bar at 40. Open the manual; two frames; close it; two frames. Then add a world, redraw, and open and close the manual in the same frame. Then the bar to 40 again, and an ending; redraw; turn the wheel over the middle of the panel by real input | While the manual is open the panel is not visible. After closing, the same text at 40. After the second time the list is at its top, with the new world first. After the ending the text is the last one, the position is 40, also after the wheel, and the panel lies behind the shade |
| T91 | R4 | **The line of a returning world.** Turn 14; a returning world with each of the three stages, once with no block and once with the verified, the probe's and the spy's. Then in its place: the plain signal; a Hunter with record 1 last seen on this turn, seen stage `DEVELOPING`, as when it has just replaced the world; each anomaly | For the returning world the first line of the raw text is `[b]Known world:[/b] KW-01 · first logged turn 6 · stage: emerging`, then `developing`, then `advanced`. What follows is, word for word, the text of the same signal with `known_world` 0. The title is `Signal Analysis`, in no color of its own. The other readouts do not contain `Known world` or `KW-`, and are those of T6 and T8. The Hunter's begins with its banner, while the panel says `KW-01 · turn 6 · returned turn 14, developing` |
| T92 | Sizes, R4 | 1280×720 and 1920×1080, Special Projects shown, then hidden. A returning world, `DEVELOPING`, whose record has the number 100 and is first logged on turn 123 (put 99 other records before it, and set `known_world` to 100) | The readout begins with `Known world: KW-100 · first logged turn 123 · stage: developing` and is at its top. All its lines are whole inside it, and there is nothing to scroll. The first line takes two lines on the screen at 1280×720 and one at 1920×1080 |
| T93 | R5, R6 | A returning world with each stage, resources 850. Then `DEVELOPING` with resources 100, 99.9, 500 and 499.9. Then a failed-strike choice pending on it, resources 500 and 499.9. Redraw after each | The details are those of the table in R5, as `Cost: 100 res` and `Effectiveness: 90%`. Relativistic Strike is enabled at 100 and disabled at 99.9, Dimensional Collapse enabled at 500 and disabled at 499.9. The emergency collapse says `Cost: 500 res`, is enabled at 500 and disabled at 499.9, and Wait It Out is enabled both times |
| T94 | R19, R10, R4, edge case 39 | **By play.** The state for T59 to T61, but no Hunter and detection 0; on the scope the plain signal, made a threat. (a) Press Do Nothing, with a seed after which a new signal is on the scope: no anomaly, no Hunter and no return. (b) Set the world's stage to `DEVELOPING`, so that it is due (`known_worlds.md` R7); put the plain signal with a gas giant as source, not a civilization, on the scope; press Do Nothing with a seed that brings the world back while it is still developing. (c) Press Relativistic Strike with a seed that hits | (a) `Turn: 13`, and the panel says `KW-01 · turn 12 · quiet`. (b) `Turn: 14`; the panel has the same world only, with `KW-01 · turn 12 · returned turn 14, developing`; the readout's first line is `Known world: KW-01 · first logged turn 12 · stage: developing`; under the heading `Turn 14` the log has `Known world KW-01 has returned to the scope.` once. (c) `Turn: 15`; the panel says `KW-01 · turn 12 · destroyed turn 14`; the readout has no `Known world:` line |
| T95 | R10, R19, edge case 43 | **A broadcast.** The state for T59 to T61, but no Hunter and detection 20; a list of one, first logged turn 6, stage `ADVANCED`, seen stage `EMERGING`; note the panel's text. Press Do Nothing on a signal that is not a civilization, with a seed after which the world has not returned | `21%`. The first line under the heading `Turn 13` is `Known worlds broadcasting: 1. Detection increased by 1.` The panel's text is unchanged. No text on the screen but that line speaks of broadcasting |
| **Stage 6b: the scope and the panel** | | | |
| T96 | Sizes, R17 | **The scope keeps its size.** At 1280×720 and at 1920×1080, on one screen, one after the other; after each a redraw and three frames, then read the global rectangle of `Scope`: the plain signal; a Hunter; the plain signal; each anomaly with its full text, the ghost signal investigated by a press, and after each the signal that follows; a returning world as in T92; the plain signal; a strike that misses, by a press, and then Wait It Out; the analyzer panel open and closed; the verified, the probe's and the spy's block; every upgrade owned, every one queued, none affordable; Advanced Decoys and Emergency Teleport owned with a Hunter; 12 known worlds and 60 long log entries; an ending; New Game | **One rectangle at each size of the window,** give or take nothing. It is at least 300 wide, and at 1280×720 at least 240 high. In the trial it was 339×249 and 578×609, both at (14, 102). Special Projects was hidden at the start and shown after the ghost signal |
| T97 | Sizes | In each situation of T96 read the heights of `ActionsPanel`, `Bottom` and `Readout`. Then a readout with 40 lines more than its box holds, put in by code | Each height is the same in all situations of one window size. The long text scrolls: `max_value` of its scroll bar is above `page`, the height of `Readout` has not changed, and `fit_content` is off |
| T98 | R9, Sizes | At both sizes, Special Projects shown: read the size of each of the 16 upgrade buttons in every visible state it can have, those of T28, and with one line and with two | For each button one size in all states, and 42 high |
| **Stage 6b: the click and the income** | | | |
| T99 | R17, R15 | **Real input,** plain signal: count the redraws, take a snapshot, and click with the left button in the middle of the scope; click again; press `CloseAnalyzer`; click in each of the four corners of the scope, 2 pixels in, closing the panel after each. Then the right and the middle button and the wheel | The first click opens the panel with one redraw, and everything on the screen is as after a press on `OpenAnalyzer` in a second, equal run. The second changes nothing: the panel stays open, no redraw. Each corner opens it. The other buttons and the wheel do nothing. The snapshot never changes |
| T100 | R17, R12 | **Real input:** the same click with the panel open; verified; with no attempts left; a Hunter; each anomaly; a failed-strike choice; the open manual; an ending; and in the layout scene by itself | The panel is never opened by it, no redraw, the snapshot unchanged. With the manual open, the manual stays open |
| T101 | R17 | **Real input:** move the pointer to the middle of the scope. In each situation of T99 and T100 on the play screen read `get_cursor_shape()` of the scope. Then open the manual on a plain signal with the panel closed, ask for a redraw, close the manual, and read it again | `CURSOR_POINTING_HAND` exactly where a click opens the panel, right after the redraw and without a movement of the mouse; otherwise `CURSOR_ARROW`. After the manual the hand again |
| T102 | R17 | Read `mouse_filter` and `focus_mode` of the scope on the play screen, and of the scopes of the title screen, of the field manual (opened) and of the layout scene. Click on the title screen's scope where no button is, and on one of the manual's | `STOP` on the play screen, `IGNORE` everywhere else; `focus_mode` is `NONE` for all. The clicks change nothing, and the pointer there is the arrow |
| T103 | R3 | `NumberFormat.text` of 892.0, 123.44, 123.45001, 99.96, 65.6, 0.0, −0.04, 7.0, 99999.0 and 1000.0 | `892`, `123.4`, `123.5`, `100`, `65.6`, `0`, `0`, `7`, `99999`, `1000`. No other file in `scripts/ui/` contains `%.1f` |
| T104 | R3, R1, R11 | Plain signal, resources 892; redraw. Then press Do Nothing, by result with an ordinary signal following. Then an ending | `Resources: 892 (+7)`, then `Resources: 899 (+7)`: the first number grew by the second. The second is `NumberFormat.text(Balance.RESOURCES_PER_TURN)`. After the ending the header still has it and `SummaryResources` says `Resources: 899` |
| **Stage 6b: the labels, the log and the research list** | | | |
| T105 | R10 | Entries put in by code: two on turn 12, none on 13, one on 14; redraw. Then one more on 14; redraw. Then New Game | `Turn 12`, its two messages, `Turn 14`, its message, on five lines. Then six lines, and `Turn 14` once. After New Game the first line is `Turn 1`, once, and nothing of the old run |
| T106 | R3, R5, R8, R9 | Each situation of T34, with Advanced Decoys and Emergency Teleport owned. Collect every text of `Content` and `GameOver`, hidden ones too, but not the log and the readout | No text contains the old name of the internal meter, one of the texts that R8 removed, or one of the two second lines that R9 removed (all in the table "These change in Stage 6b"). No text contains `resources` with a small r, or a number that ends in `.0`. The `ValueLabel`s are a whole number and `%`. No label but `ScramblersDetail` contains `level` with a small l, and none but `SecretPoliceDetail` contains `active` |
| T107 | R8 | A new run; retrieval teams set to 0, 1, 2; scrambler level 0 to 3; the police inactive and active; Advanced Decoys owned with 0 and with 3 decoys; the same after an ending | `50 res · 0 teams`, `50 res · 1 team`, `50 res · 2 teams`; `75 res · level 0 / 3` to `75 res · level 3 / 3`; `150 res · inactive`, `150 res · active`; `100 res` and beside it, on the same line and to its right, `Decoys: 0`, then `Decoys: 3`. Before the upgrade is owned neither is visible, and the teleport's button is in the column of the buttons, also when it is shown without `BuildDecoy` |
| **Stage 6b: the turn report's place** | | | |
| T108 | Layout | With `TurnReport` hidden and shown, at both sizes: read the rectangles of all regions and the least size of the screen | They are equal. `TurnReport` comes after `Content` and before `GameOver`, and it and all its children have the mouse filter `IGNORE`. The rest is in `turn_report.md` |
| **Stage 7: the map and the sector line** | | | |
| T109 | R12, R18a | Each situation of T34. Read `MapButton`; then, after the game is over, send `pressed` from it by code | It says `Map`, and is shown and enabled in every situation but game over, where it is shown and disabled. The signal by code opens nothing: `GalacticMap` stays hidden and `Content` visible |
| T110 | R18a | **Opening and closing, six ways. Real input,** plain signal, and `StealthProbe` given the focus. Open once by a click on the middle of `MapButton` and once by M. Close each time by a click on the map's `Close`, by M, and by Escape | After each opening `GalacticMap` is visible with the rectangle of the screen, `Content` is not visible, and the map's `Close` has the focus. After each closing the reverse, and **`MapButton` has the focus.** `FieldManual` is hidden all the time |
| T111 | R18a, edge cases 49, 50 | **Nothing changes. Real input,** in each situation of T34 but game over. Note what T63 notes; press M; two frames; press Escape; two frames; note it again. The same with a click on `MapButton` and one on the map's `Close` | The map was open in between. All that was noted is equal: `state.snapshot()`, the log and its number of entries, the generator's `state`, texts, bars, shown and enabled buttons, whether the analyzer panel is open, its attempts and bars, and the number of redraws |
| T112 | R18a, R12 | **After an ending. Real input,** one victory and one defeat: press M; click on the middle of `MapButton`; send `pressed` from it by code; press Escape | The map is never open, `Content` and `GameOver` are visible, the snapshot is unchanged, and no control has the focus |
| T113 | R18a, R18 | **Never both. Real input,** plain signal: open the manual; press M, then Escape; send `pressed` from `MapButton` by code; press Enter. Then press M; send `pressed` from `FieldManualButton` by code; press Escape | The manual is open and the map hidden until Enter, which closes the manual. Then the map is open and the manual hidden until Escape. At the end neither is open and `MapButton` has the focus |
| T114 | R18a, edge case 54 | **A held key. Real input:** M down, five repeats, up. Then again M down, five repeats, up. Then one repeat alone, without a press before it | Open after the first press and after each repeat. Closed after the second press and after each repeat. The last opens nothing |
| T115 | R18a | **Which key, and the focus. Real input:** M with Ctrl, with Alt, with the Windows key, with Shift. Then, with a plain signal and the analyzer panel open, give the focus in turn to each control in `Content` that can take it (the test fails if there are fewer than 20), and press Escape, M and M. Then once with no focus at all | Only Shift and M opens the map. For each control Escape changes nothing that T63 notes, the first M opens the map and the second closes it |
| T116 | R18a, R2 | In each situation of T34 but game over, resources ample: open the map and do what T65 does, `MapButton` included, then ask for a redraw | As T65: nothing changes and the map stays open. The redraw leaves the map open and `Content` hidden |
| T117 | R18a | **Double clicks. Real input,** plain signal: click on the middle of `MapButton`, and a second click there marked as a double click. Click on the middle of the map's `Close`, and a second click there marked as a double click. The middle of that `Close` lies inside `FieldManualButton`; check it | After the four clicks the map is open, open, closed, closed. **The manual is never open.** The snapshot never changes |
| T118 | R18a, `turn_report.md` R7 | **The turn report. Real input,** its node stopped. End a turn by `DoNothing` with an ordinary signal following, so that a report is shown. Then: M; a click on `MapButton`; `pressed` of `MapButton` sent by code; Ctrl and M; Escape. A new report before each | The report is hidden after each. The first three have opened the map, and after closing it there is still no report. The last two have opened nothing |
| T119 | R18a, R17, edge case 53 | As T64 and T66, with the map in place of the manual | The same results |
| T120 | Edge case 51 | **Real input,** plain signal: press the left button down on the middle of `DoNothing`; press M; let the button go there; press M. Then let the button go there once more | The turn is still 1, and the map was open between the two |
| T121 | R4, `signals.md` R14 | **The sector line.** (a) The plain signal with `threat_level` 57. (b) A returning world, `DEVELOPING`, on turn 14, with `threat_level` 30. (c) The plain signal as a Hunter, with a gas giant as source, a simple pattern and `threat_level` 20. (d) Each anomaly. Then (a) again with the range verified by a successful probe, and by the analyzer | The raw text has, once and directly after the line `[b]Range estimate:[/b] …`, (a) `[b]Sector:[/b] NW`, (b) `[b]Sector:[/b] NE`, (c) `[b]Sector:[/b] S`. The line after it begins with `[b]Technosignature index`. (d) has no `Sector:`. The last two still have `Sector: NW`, once |
| T122 | Sizes, R4 | 1280×720 and 1920×1080, Special Projects shown and hidden: 100 generated ordinary signals; 100 Hunters; 100 returning worlds at `DEVELOPING` and at `ADVANCED`, with the number 100 and first logged on turn 123, as in T92. Wait for the layout before the first reading | Every line is whole inside the readout and there is nothing to scroll. In the trial 10, 12 and 12 lines on the screen at 1280×720, and 9, 10 and 10 at 1920×1080 |
| T123 | Sizes | At both sizes, with the widest values of T3 and a turn and resources as in Sizes: read the places of the header's parts, the rectangle of `Scope` and the least size of the screen, with the analyzer panel closed and open. Then T96 with a step more: open the map and close it | `Header` is 28 high. `MapButton` is wholly in it, to the right of `ArchiveLabel` and 24 to the left of `FieldManualButton`, whose right edge is that of `Header`. The least size is at most 1280×720. `Scope` has one rectangle in all situations of a window size; in the trial (14, 102) with 339×249, and with 578×609 |
| T124 | R13 | Load `scenes/main_screen.tscn` without a game. **Real input:** click on `MapButton`; press M; press Escape | Every text and every `visible` in the scene is as before |
| T125 | R1 | Read the code of the files in `scripts/ui/`, without comments | `main_screen.gd`, `play_screen.gd`, `signal_view.gd` and `readout_format.gd` name neither `MapMarks` nor `struck_worlds`, and call neither `bearing(` nor `sector(` |
| **Stage 7b: live traces** | | | |
| T126 | R4 | **The count and the amount.** Turn 12, the plain signal with `threat_level` 57. Redraw with each of: no traces; NW11; NW10, NW11; NW9 to NW11; NW8 to NW11; NW7 and NE11. No chance | The raw text has once, directly after the line of the range: `[b]Sector:[/b] NW`; then `[b]Sector:[/b] NW · 1 live trace (+10 detection on a hit)`; `… NW · 2 live traces (+20 detection on a hit)`; `… 3 live traces (+30 …)`; `… 4 live traces (+40 …)`; and for the last `[b]Sector:[/b] NW` alone, as one has faded and one is elsewhere. The other seven lines are the same each time |
| T127 | R4 | **A spy and a probe.** As T126 with NW10, NW11. In a fresh game each, press `QuantumSpy`, seed: 1 to 100, 1–50, a success; and 91–100, a failure. Press `StealthProbe`, the same two seeds. Then set the spy's state directly to `SUCCEEDED` on the signal with the trait `HIVE_MIND`, and redraw | Before each press `NW · 2 live traces (+20 detection on a hit)`. After the spy's success, in the same redraw, `NW · 2 live traces (+0 detection on a hit)`, and the spy's block ends with the suppression line. After the other three presses, and for the hive mind, `+20` as before. `sector_traces` is unchanged |
| T128 | R4, edge case 61 | **Who has the line.** Turn 14. (a) The returning world of T121 (b), in `NE`, with NE12. (b) The Hunter of T121 (c), in `S`, with S12, S13. (c) Each anomaly, with one trace of turn 13 in every sector. No chance | (a) `[b]Sector:[/b] NE · 1 live trace (+10 detection on a hit)`. (b) `[b]Sector:[/b] S`, and no `live trace` anywhere. (c) No `Sector:` and no `live trace` |
| T129 | R4, edge case 57 | **A miss, then a hit.** Turn 12, as T126 with NW10, NW11. Seed: `randf()` 0.3 or more, 1 to 100 as 91–100, damage 10, `randf()` 0.3 or more, 1 to 100 any. Press `RelativisticStrike`, then `EmergencyCollapse`. Then put the same signal on the scope again, whatever the new turn brought, and redraw | After the miss the choice is shown and the line still says `NW · 2 live traces (+20 detection on a hit)`. After the hit the turn is 13, and with the same signal the line says `NW · 3 live traces (+30 detection on a hit)` |
| T130 | R10 | **The line in the log.** T129, up to the hit. Then in fresh games on turn 12, `RelativisticStrike`, seed for a hit (`randf()` 0.3 or more, 1 to 100 as 1–90): without traces; and with NW10, NW11 and the spy's state set to `SUCCEEDED` (seed: 1 to 100 as 1–90, since a suppressed strike has no detection roll) | `LogText` has `Strike traced: sector NW was still warm. Detection +20.` once, as the last line under `Turn 12`. In the two other games no line begins with `Strike traced` |
| T131 | Sizes, R4 | **It fits.** T122 again, with four live traces in every sector: turns T−1 to T−4, T being the turn of the run. Then at 1280×720 a returning world at `DEVELOPING` with all three blocks, so that the scroll bar is shown. Wait for the layout before the first reading | The same as T122, lines on the screen included. In the second part the first and the last letter of the sector line are on the same line of the screen (`get_character_line`). In the trial its longest text was 429 wide, of 489 |
| T132 | R1 | Read the code of `main_screen.gd`, `play_screen.gd`, `signal_view.gd` and `readout_format.gd`, without comments | None names `sector_traces`, `SECTOR_TRACE_TURNS`, `SECTOR_TRACE_DETECTION` or `warm_sectors`. `SectorTraces` is named in `signal_view.gd` only. T125 still holds |

That the screen reads known worlds through the two functions only is checked by K53 of
`known_worlds.md`, and that neither function gives more than it may by K50 to K52.

**The state for T59 to T61**, set through the screen's game object after it has started:
turn 12, detection 60 unless stated, threats remaining 10 (a new run has 8, so the test sets it), resources 850,
universe stability 100, internal stability 100 with the secret police active,
scrambler level 0, no research in progress or queued, Advanced Decoys the only
upgrade owned, no anomaly waiting, no failed-strike choice pending, an empty
archive and an empty log. "The set Hunter" is that of `hunters.md`, "How to test":
neutral phase, gas giant, simple pattern, distance 50, powerful, Aggressive and
Technologically Advanced, not a civilization, active and on the scope.

**No other rule changes detection in them.** The penalty for low internal
stability is 0 at 80 or more, and it is worked out before the turn's decay, from
100. The decay with the secret police is 0 or 1. Do Nothing does not raise
detection, and no strike is made in T59 and T60. A new Hunter's arrival does not
change detection either. In T61 the only change is the strike's own: a Hunter is
always powerful, so a hit adds 30 with no upgrade for it owned. From 20 that gives
50, which is below 55, so there is no arrival roll and no new Hunter can come.

**The seeds by result:** for seed 1, 2, 3 and so on, set up that state in a game
without a scene, take the same action, and stop at the first seed after which the
signal on the scope is neither an anomaly nor a Hunter; for T61 the log must also
have the line `HUNTER DESTROYED! You are safe... for now.` Then set up the screen,
set its generator to that seed just before the press, and check everything. Fail
if none is found up to 1,000. About 7 seeds in 10 fit in T59, and about 1 in 3 in
T61. With the prototype's rules none fits in T59, nor in T61 with 2 decoys, so
these tests fail there.

**Tests that exist already.** With the two buttons and the manual in the scenes, a
trial run of the present tests failed in these places, and nowhere else. They change
in the order that adds the buttons:

| Test | Why |
|---|---|
| `test_play_screen.gd`: `test_t32_each_ending`, `test_only_new_game_after_an_ending`; `test_analyzer_on_screen.gd`: `test_t49_…`, `test_t60_…` | they expect New Game to be the only enabled button |
| `test_play_screen.gd`: `test_t34_…`, `test_press_disables_what_cannot_be_paid_for` | their lists of buttons lack `FieldManualButton` and `MainMenuButton` |
| `test_main_screen_layout.gd`: `test_t39_…` | the same; its lists of regions and texts get the new nodes too |
| `test_analyzer_on_screen.gd`: `test_t58_…` | it expects 150 (now 145) |

Of the tests of the screen, these change in Stage 4b with the spy's price, its single
draw and the new line. They were found by a trial run with the new rules:

| Test | Why |
|---|---|
| `test_play_screen.gd`: `test_press_actions` | it expects 646.0 after the spy (now 748.0) |
| `test_play_screen.gd`: `test_press_disables_what_cannot_be_paid_for` | with 150 resources the Quantum Spy is now affordable |
| `test_action_view.gd`: `test_plain_signal`, `test_ineffective_weapon_can_be_pressed` | they state the spy's old cost |
| `test_signal_view.gd`: `test_t7_intel_blocks` | the new last line of the spy's block |
| `test_readout_format.gd`: every test that gives it a spy's block | the spy's values have the new key `suppression` |

The seeds for the spy in `test_play_screen.gd` and `test_analyzer_on_screen.gd` fix a
draw before the hit roll. The spy no longer makes it, so they must fix the hit roll
as the first draw.

The fixture and T1 in `test_play_screen.gd` load the scene of the project settings.
They change with the launch scene (`title_screen.md`, "Tests that exist already").

**These change in Stage 5** with the theme and the overlay. A trial with the tree, the
theme and the summary of this spec ran all 907 tests, and the first 12 failed. The
others passed, but state something that is no longer the rule:

| Test | Why |
|---|---|
| `test_main_screen_layout.gd`: `test_every_named_node_is_in_its_region` | its `REGIONS` have `GameOver` in `Content`; `Background`, `GameOverShade`, `GameOverSummary` and its four labels are missing |
| `test_main_screen_layout.gd`: `test_sizes_and_overlay` | it reads the font size 14 from a theme in the scene; it wants the area around `GameOverPanel` to let the mouse through; it reads an opaque style box set on `GameOverPanel` in the scene |
| `test_main_screen_layout.gd`: `test_content_holds_every_region` | `MainScreen` has three children in the layout scene, and `GameOver` is not in `Content` |
| `test_main_screen_layout.gd`: `test_hidden_content_leaves_nothing_visible` | `GameOver` and `Background` are not hidden with `Content`. It now checks that hiding `Content` leaves only `Background` visible while `GameOver` is hidden |
| `test_play_screen.gd`: `test_only_new_game_and_main_menu_after_an_ending`, `test_t32_each_ending`, `test_t34_buttons_in_each_mode`, `test_t37_run_to_an_ending_and_again`, `test_t68_main_menu_only_sends_its_signal`; `test_analyzer_on_screen.gd`: `test_t49_wrong_answer_that_ends_the_run`, `test_t60_no_decoy_when_time_runs_out` | the fixture's `buttons()` walks `Content` only and so misses New Game and Main Menu. It has to walk `GameOver` too. The tests themselves stay |
| `test_play_screen_manual.gd`: `test_t65_no_button_works_behind_the_manual` | the same fixture |
| **They passed in the trial, and change all the same** | |
| `test_play_screen.gd`: `test_hidden_and_disabled_buttons_do_nothing_in_each_mode` | the same fixture: without the change it no longer tries the hidden New Game, which is what it is for |
| `test_main_screen_layout.gd`: `test_t39_scene_by_itself_shows_no_sample_values` | its list `EMPTY` gets the four summary labels |
| `test_status_view.gd`: `test_t32_game_over_message`; `test_each_function_works_alone` | the first gets the four lines (T83). The second passes as it is; the bar's variation and the focus of `Content` are not in its picture of the screen |
| `test_analyzer_on_screen.gd`: `test_t11_scrolling_by_presses` | it checks only that the readout is at its end; the blocks named in T11 are to be read as well |

`test_analyzer_on_screen.gd`: `test_t49_an_ending_keeps_the_position` must go on passing
as it is. In a first trial it failed, because the title and the text of the message had
no least width (Sizes). These read a default color or a font size and need no change:
`test_signal_view.gd` (`test_t9_titles`, `test_no_signal_leaves_the_readout_empty`) and
`test_analyzer_on_screen.gd` (T54, T59, T61) compare with the color another label has;
`test_upgrade_groups` reads the size 12 from the containers of the upgrades, and changes
only if the size is set in another way.

**These change in Stage 6** with the panel and the line of a returning world. A trial
with the panel, its text and the line, but without the rules, ran all 952 tests. Only
the first of these failed. The others passed, but do not cover the new nodes:

| Test | Why |
|---|---|
| `test_console_play_screen.gd`: `test_main_t76_theme_t18_look_of_every_node` | its table has no `KnownWorldsPanel`, `KnownWorldsText` and heading `Known Worlds` |
| **They passed in the trial, and change all the same** | |
| `test_console_play_screen.gd`: `test_main_t75_fonts_and_sizes`, `test_theme_t16_console_font_for_data_only` | `KnownWorldsText` belongs to the nodes with the console font, at size 12 |
| `test_console_play_screen.gd`: `test_theme_t20_least_size_of_the_screen` | it is to be measured with a full list too (T87) |
| `test_main_screen_layout.gd`: `test_every_named_node_is_in_its_region`, `test_texts`, `test_text_areas`, `test_t39_scene_by_itself_shows_no_sample_values` | `REGIONS`, `TEXTS` and `EMPTY` get the new nodes, and `KnownWorldsText` must have BBCode off |
| `test_play_screen.gd`: `test_t3_everything_fits` | its list of regions lacks `KnownWorldsPanel`, and the list of worlds is to be full |
| `test_status_view.gd`: `test_further_calls_change_nothing`, `test_each_function_works_alone` | the function that shows the panel is one more, if it stands in `StatusView` |
| `test_readout_format.gd`: every test that builds the readout of a signal | only if the function that builds it gets the values of the returning world as an argument that cannot be left out |

`test_main_screen_layout.gd`: `test_sizes_and_overlay` reads the least width of 300 from
`LogPanel`. It passes as it is if the 300 stays there, and fails if it moves to the
column.

**These change in Stage 6b.** The old texts and what stands in their place:

| Old | New | Rule |
|---|---|---|
| `Resources: 857.0` | `Resources: 857 (+7)`; in the run summary `Resources: 857` | R3, R11 |
| `Stability: 100%`, `Loyalty: 80%` | `100%`, `80%` | R3 |
| `Cost: 102.0 resources` | `Cost: 102 res` | R5, R6 |
| `75 resources`, `150 resources`, `50 resources`, `100 resources`, `250 resources` | `75 res · level 0 / 3`, `150 res · inactive`, `50 res · 1 team`, `100 res`, `250 res` | R8 |
| `Defense Status` with `ScramblerStatus`, `PoliceStatus`, `RetrievalStatus` (`Signal Scrambler Level: …`, `Secret Police: …`, `Retrieval Teams: …`) | removed: heading, nodes and texts | R8 |
| `Decoys Available: 0`, always shown | `Decoys: 0`, beside `BuildDecoy` and with it | R8 |
| `Available`, `Cannot afford` on an upgrade | no second line | R9 |
| `Turn 12: {message}` in the log | `Turn 12` once, and the messages under it | R10 |
| `No action taken. Signal logged to archive.` | `No action taken.` The words belong to `archive.md` | R10 |
| `KW-01 · logged turn 6` and `  Quiet since turn 6`, `  Returned turn 14, developing`, `  Destroyed turn 22`, the oldest at the top | one line each, the newest change at the top | R19 |

A trial with this layout and these texts, but without the turn report's contents, the
new return rule and the new words of the no-action line, ran all 1,086 tests, and 78
failed. Two of them belong to the order of `panel_entries` (`known_worlds.md`:
`test_known_worlds_interface.gd` and `test_known_worlds_runs.gd`). The other 76 and
those that passed but must change, by file:

| Test | How it changes | With |
|---|---|---|
| `test_play_screen.gd`: the whole file | It does not even compile without `scrambler_status`: `_check_defense_status` in `test_t3_everything_fits` goes, and with it the count of list lines (12, not 24). So do the other files that load it, until this is done | scope and panel |
| `test_play_screen.gd`: `test_t40_first_redraw_replaces_every_stand_in`, `test_t25_security_buttons`, `test_press_security_and_new_game` | 22 stand-ins; the status lines are details | scope and panel; the resources with the income |
| `test_main_screen_layout.gd`: `test_every_named_node_is_in_its_region`, `test_names_are_unique`, `test_texts`, `test_hidden_at_start`, `test_t39_scene_by_itself_shows_no_sample_values`, `test_sizes_and_overlay` | the new tree; `DecoyRow` hidden at the start; the new stand-ins; the last one passed, as it asks for at least 300: it should ask for 390 | scope and panel |
| `test_main_screen_layout.gd`: `test_content_holds_every_region`; `test_game_over_overlay.gd`: `test_t2_order_of_the_layers` | `TurnReport` between `Content` and `GameOver` | the turn report |
| `test_console_play_screen.gd`: `test_main_t75_fonts_and_sizes`, `test_main_t76_theme_t18_look_of_every_node`, `test_theme_t20_least_size_of_the_screen` | the status labels and their heading leave the table; `DecoyStatus` stays at 12; long values in the new form | scope and panel |
| `test_status_view.gd`: `test_t23_security_buttons_shown`, `test_status_lines` | the details of R8; T107 | scope and panel |
| `test_main_known_worlds_panel.gd`: `test_t86_every_status`, `test_t87_a_full_list_fits`, `test_t88_nothing_tells_a_quiet_threat`, `test_t89_scrolling`, `test_t90_behind_the_manual_and_the_shade`, `test_r19_a_new_world_is_seen_whatever_else_changes`, `test_r19_a_world_added_by_the_last_choice` | one line, the newest at the top, the list goes to its top | scope and panel |
| `test_main_known_worlds_signal.gd`: `test_t91_no_such_line_for_anything_else`, `test_t92_longest_line_fits`, `test_t94_spared_returned_and_destroyed_by_play`, `test_t95_a_broadcast` | the panel's lines; the line of a returning world may wrap; the world of T94 has to be due | scope and panel; the log's lines with the log |
| `test_analyzer_on_screen.gd`: `test_t49_an_ending_keeps_the_position`, `test_r4_opening_and_closing_keeps_the_position`; `test_play_screen_manual.gd`: `test_t66_opened_straight_after_other_presses` | the readout is higher, so their text no longer fills it: give the signal all three blocks | scope and panel |
| `test_analyzer_on_screen.gd`: `test_t58_…` (passed) | 240 instead of 145, and Special Projects hidden and shown | scope and panel |
| `test_status_view.gd`: `test_t4_header_and_meters_on_turn_1`, `test_t5_header_and_meters_later`, `test_t32_game_over_message`; `test_play_screen.gd`: `test_t4_texts_of_turn_1`, `test_t15_reconnaissance_by_presses`, `test_t29_research_over_turns`, `test_t33_new_game_after_an_ending`, `test_t42_one_press_pays_once`, `test_t68_main_menu_only_sends_its_signal`; `test_game_over_overlay.gd`: `test_t83_summary` | the number, the income, the bare percentages | click and income; the meters with the labels |
| `test_status_view.gd`: `test_meters_are_held_at_0_to_100` | the bare percentages | labels |
| `test_action_view.gd`: `test_plain_signal`, `test_owned_upgrades_count`, `test_ineffective_weapon_can_be_pressed`, `test_failure_choices`, `test_emergency_effectiveness_has_its_bonus`, `test_failure_choice_with_an_anomaly_on_the_scope`, `test_fits_the_window`; `test_analyzer_on_screen.gd`: `test_t46_right_answer_finishes_research`; `test_main_known_worlds_signal.gd`: `test_t93_costs_of_a_returning_world`; `test_weapons_known_worlds.gd`: `test_one_cost_is_shown_compared_and_paid`, `test_the_emergency_collapse_at_the_higher_cost` | the cost in the new form | labels |
| `test_research_view.gd`: `test_new_run`, `test_every_state`, `test_every_state_of_every_upgrade`, `test_ghost_project_and_new_game`, `test_disabled_buttons_call_nothing`; `test_play_screen.gd`: `test_t30_ghost_project_and_new_game`, and `_widest_upgrade_labels` (passed) | one line for an upgrade that is available or too dear | labels |
| `test_status_view.gd`: `test_t31_log`, `test_nothing_is_left_after_a_reset`; `test_play_screen.gd`: `test_press_actions`, `test_press_choices`, `test_press_research`, `test_t16_press_on_ineffective_weapon_only_logs`, `test_t19_both_failed_strike_choices`, `test_t26_retrieval_team_while_a_choice_waits`, `test_t32_each_ending`; `test_analyzer_on_screen.gd`: `test_t45_right_answer`, `test_t47_first_wrong_answer`, `test_t48_second_wrong_answer`, `test_t49_wrong_answer_that_ends_the_run`, `test_t59_a_decoy_saves_the_player`, `test_t60_no_decoy_when_time_runs_out`, `test_t61_a_strike_spends_no_decoy`; `test_app.gd`: `test_t19_main_menu_and_another_run`, `test_t24_without_a_track_list` | the turn is a heading; T59 to T61 also have `Decoys: {n}` | log; the decoys with scope and panel |

The tests that read `No action taken. …` from the rules change with `archive.md`.

**The work in parts,** in this order:

1. **The scope and the panel:** Sizes, the whole of R8, R19, the stand-ins of R13 for them, and the height of the upgrade buttons. R8 belongs here, because Special Projects fits beside Defensive only when the status lines are gone: with them the screen would need 1398 pixels of width. T2, T3, T23, T25, T39, T40, T58, T73, T75, T76, T85 to T92, T94, T96 to T98, T107.
2. **The click and the income:** R17, `NumberFormat`, the header and the summary. T4, T5, T83, T99 to T104. T103's search for `%.1f` can pass only when part 3 is done as well.
3. **The labels, the log and the research list:** the meters, the costs of R5 and R6, R9, R10. T12, T13, T17, T27 to T31, T42, T46, T93, T105, T106.
4. **The turn report,** with its node: `turn_report.md`, and T2 and T108 here. Until then T2 is tested without the node.

A test that reads texts of two parts changes in each of them.

**These change in Stage 7** with the button, the map and the sector line. A trial with all
three, the map as a stand-in with its title, `Close` and keys, ran all 1,207 tests. 26 failed:
these six for the button and the map, and 20 for the sector line.

| Test | Why | With |
|---|---|---|
| `test_main_screen_layout.gd`: `test_t2_every_name_on_the_play_screen`; `test_game_over_overlay.gd`: `test_t2_order_of_the_layers` | `GalacticMap` is the sixth child of `MainScreen` | the map |
| `test_main_screen_layout.gd`: `test_t39_scene_by_itself_shows_no_sample_values` | its list of shown buttons lacks `MapButton` | the map |
| `test_play_screen.gd`: `test_t34_buttons_in_each_mode`, `test_press_disables_what_cannot_be_paid_for` | their lists of buttons lack `MapButton` | the map |
| `test_console_play_screen.gd`: `test_main_t76_theme_t18_look_of_every_node` | its table `LOOKS` lacks `MapButton`, a plain `Button` at 14; `_outside_manual` has to leave out the map too (`console_theme.md`) | the map |
| `test_signal_view.gd`: `test_t6_plain_signal`, `test_t7_intel_blocks`, `test_t9_titles`; `test_readout_format.gd`: the 15 tests that call `signal_bbcode`; `test_signals.gd`: `test_t21_the_example_of_the_spec`; `test_signals_known_worlds.gd`: `test_the_base_readout_does_not_tell_a_returning_world` | one line and one key more in the readout. What each needs is in `signals.md`, "Existing tests that change for the sector" | the sector line |
| **They passed in the trial, and change all the same** | | |
| `test_main_screen_layout.gd`: `REGIONS` and `TEXTS`, for `test_every_named_node_is_in_its_region` and `test_texts` | they do not know `MapButton` and its text | the map |
| `test_play_screen.gd`: `test_t40_first_redraw_replaces_every_stand_in` | the map is there and hidden as well | the map |
| `test_play_screen_manual.gd`: `test_t65_no_button_works_behind_the_manual` | `MapButton` belongs to the names that must have been tried | the map |
| `test_main_scope_size.gd`: `test_t96_the_scope_keeps_its_size` | a step that opens and closes the map (T123) | the map |

`test_play_screen_manual.gd`: `test_t69_places_of_the_button_and_the_manual`,
`test_main_known_worlds_signal.gd`: `test_t92_longest_line_fits`, and the tests of the
known-worlds panel must go on passing as they are.

**The work of Stage 7 on this screen, in two parts** that do not depend on each other:

1. **The sector line:** R4, with the key of `signals.md` R12. T6, T7, T91, T121, T122.
2. **The map:** the button, the key and the instance, once `scenes/galactic_map.tscn` is built (`galactic_map.md`, "Splitting the work"). T2, T34, T39, T40, T65, T76, T109 to T120, T123 to T125.

**These change in Stage 7b** with the sector line. A trial with a draft of the trace rule, of
the sector line and of the turn report's line ran all 1,343 tests, and 32 failed. **None failed
because of the sector line.** Without live traces the text is what it was, and the last
parameter of `signal_bbcode` may be left out. The 32 come from the rule: its state, its constants
and its detection. They are listed in `weapons.md` and `turn_and_endings.md`.

| Test | Change |
|---|---|
| `test_main_sector_line.gd`: T121, T122 | they stay as they are, without traces. T126 to T129 and T131 go beside them |
| `test_play_screen_map_places.gd`: T125 | it stays as it is; T132 can use its way of reading the code |
| `test_readout_format.gd`: the tests that call `signal_bbcode` | they stay as they are, without the new parameter |

T126 to T132 need the rule of `weapons.md` R17 to be built.

**Existing tests that change for Stage 8.** Found by running all 1,416 tests on a trial
copy with the threat limit 85, the 8 starting threats and the second roll of taking no
action for threats only. On this screen only the number of starting threats matters
(`turn_and_endings.md`). No test is weakened or removed.

| File and test | Why | What it becomes |
|---|---|---|
| `test_status_view.gd`: `test_t4_header_and_meters_on_turn_1` (T4) | it expects `Latent threats: 10` from a new `GameState` | `Latent threats: 8` |
| `test_play_screen.gd`: the constant `TURN_1_TEXTS`, read by `test_t4_texts_of_turn_1` (T4), `test_press_security_and_new_game`, `test_t33_new_game_after_an_ending` (T33) and `test_t68_main_menu_only_sends_its_signal` (T68) | the same text after a new run | `Latent threats: 8` in the constant; the tests stay as they are |
| `test_analyzer_on_screen.gd`: the helper `_put_hunted_run`, for `test_t61_a_strike_spends_no_decoy` (T61) | the state for T59 to T61 has 10 threats, but the helper leaves the number of a new run | the helper sets `threats_remaining` to 10; the test still expects `Latent threats: 10` |

The Stage 2 acceptance lines of `hub/roadmap.md` that concern the screen:

| Acceptance | Tests |
|---|---|
| The readout does not name the modulation until it is verified | T6, T7, T54 |
| Trace colour, wash and label depend on the phase only, or on the Hunter alert | T55, and `scope.md` T8, T19 |
| The spectrum is the same every time, differs between attempts, and uses none of the game's draws | T35, T36, T43, T47 |
| A right answer: the readout, and the project in progress | T11, T45, T46 |
| A wrong answer, Detected, closed after the second | T47, T48, T49 |
| Closed on an anomaly, a Hunter, a pending choice, after the game; no new turn; reset by each signal | T34, T50, T52, T53 |
| The probe adds the threat profile, the spy the threat profile and the traits | T7 |
| Launches into `scenes/play.tscn`; the layout scene shows no sample values | T1, T39, T40. Stage 4 changed the first half: the game now launches into `scenes/app.tscn` (`title_screen.md` T1) |

Those of Stage 3:

| Acceptance | Tests |
|---|---|
| A decoy is spent when a Hunter's time runs out, and the game goes on; with none, Detected | T59, T60 |
| A strike that hits destroys the Hunter and spends no decoy | T61 |
| Stability goes on falling by 0 or 1 with the secret police | T25, T59 |
| Five endings | T32 |

Those of Stage 4:

| Acceptance | Tests |
|---|---|
| Launches into the title screen; `scenes/play.tscn` is reached by Begin Monitoring and still works when loaded by itself | T1, T40 for the last part; the rest: `title_screen.md` T1, T17 |
| Field Manual opens the manual, and closing it returns to where it was opened from | T62, T63, T64, T67; from the title screen: `title_screen.md` T20 |
| Opening or closing the manual during a run changes nothing in the run | T63, T64, T65, T66; the manual itself: `field_manual.md` |
| A Main Menu button beside New Game on the game-over message, which returns to the title screen | T62, T68, T69; the return: `title_screen.md` T19 |
| New Game does not restart the music | T69: this screen does not know the music; `title_screen.md` T18 |

Those of Stage 4b:

| Acceptance | Tests |
|---|---|
| The spy's block says that the target is suppressed, and nothing of the kind is there before a successful spy | T7, T70, T72 |
| A Quantum Spy never changes detection; a strike that hits a suppressed target adds none | T71 |
| The spy's base cost is 51 | T12, T42 |

Those of Stage 5 that concern this screen:

| Acceptance | Tests |
|---|---|
| One theme, from one place | T74; the other screens: `console_theme.md`, `title_screen.md`, `field_manual.md` |
| One palette; no color of the look typed in a screen script or a scene | T74 for style boxes in the scenes; the search for the values: `console_theme.md` |
| The fonts: readout, log, a number label; a heading, a button | T75, T76 |
| Panels and buttons use the palette; New Game is a primary button; a disabled button is dimmer | T76, T78 for which part has which; the colors of each variation: `console_theme.md` |
| The detection meter has three bands | T77 |
| Dimensional Collapse carries the danger accent, enabled or not, and no other action does | T78 |
| The overlay covers the screen and takes every click; nothing behind it can be pressed or hovered | T79, T80 |
| The panel is centred; the title is at least twice the body's size, in the victory or defeat color | T79, T82 |
| New Game and Main Menu work as before | T33, T68, T69, T84 |
| The run summary, four lines from the state, formatted as the status bar does | T83 |
| Nothing of the overlay is visible during a run, and it takes no clicks then | T79, T81, T84 |
| The field manual opens and closes without changing a run | T62 to T67 |
| The screen still fits in 1280×720 | T3, T11, T58, T73 |

Those of Stage 6 that concern this screen:

| Acceptance | Tests |
|---|---|
| The readout of a returning world says that it is a known world, with designation, turn and stage; a new signal shows none of this | T91, T92, T94 |
| The panel lists every known world with one of the three statuses, and says so when there is none | T85, T86, T94 |
| It is in the console theme | T76, T85 |
| It never shows whether a quiet world is a threat | T88; the values: `known_worlds.md` K50 to K53 |
| One log line says how many worlds broadcast, and not which | T95; the rule: `known_worlds.md` K16 |
| A strike on a developing or advanced world costs 1.25 times as much | T93; the rule: `known_worlds.md` K36, K37 |

Those of Stage 6b that concern this screen:

| Acceptance | Tests |
|---|---|
| The scope keeps its size, at 1280×720 and at 1920×1080, on every kind of signal and after each; the readout scrolls inside its own box | T96, T97, T58 |
| The known-worlds panel: one line for each world, the most recent change at the top, at least eight lines without scrolling, and it scrolls beyond that; only spared worlds | T86, T87, T89, T94; the order and what is listed: `known_worlds.md` |
| The turn report | T108 for its place; the rest: `turn_report.md` |
| Clicking the scope opens the analyzer, exactly as its button does, whenever that is enabled; the pointer shows it | T99 to T102 |
| Income beside the total | T4, T5, T104 |
| The three meters show only the percentage; the meter is Internal Stability everywhere | T4, T5, T106 |
| Whole numbers without `.0`; costs use `res` | T12, T13, T103, T106 |
| The status block is gone, and each fact is in the detail line of its button; decoys keep one line | T2, T23, T25, T107 |
| A research item shows a state only when it is not simply available | T27 to T30, T98 |
| The log shows the turn once, as a heading | T31, T105 |
| The screen still fits in 1280×720 | T3, T87 |

Those of Stage 7 that concern this screen:

| Acceptance | Tests |
|---|---|
| The readout of a signal names its sector on one line | T6, T121; the sector itself: `signals.md` |
| The view is opened by a `Map` button beside `Field Manual` and by M | T109, T110, T115, T123 |
| It is closed by its own button, by M and by Escape | T110, T114; the map by itself: `galactic_map.md` T31, T32 |
| Opening and closing it changes nothing in the run and makes no random draw; the state and `rng.state` are compared | T111, T116, T119 |
| It cannot be opened over the game-over overlay | T109, T112 |
| The view fills the window | T110; its layout: `galactic_map.md` T36 |
| The Known Worlds panel stays as it is | T85 to T90, T111 |
| Every test of earlier stages still passes | the whole suite, with the changes in "These change in Stage 7" |

Those of Stage 7b that concern this screen:

| Acceptance | Rule | Tests |
|---|---|---|
| The readout names the sector as now | R4 | T121, T126 (no live trace), T128 |
| With live traces it says how many, and what a successful strike there would add | R4, R1 | T126, T127, T128, T129; that it fits: T131; that the rules supply the values: T132 |
| The log gives the trace detection its own line when it is more than 0 | R10 | T130; the rule: `weapons.md` T101 |
| The turn report does so too | – | `turn_report.md`, "Stage 7b acceptance" |
| Every other test of earlier stages still passes | – | the whole suite, with the changes in "These change in Stage 7b" |

The look of the colors and the window's smallest size are checked by a person.

### By a person

1. Start the game. The title screen appears. Press Begin Monitoring: a signal, the moving scope, the figures and the log are there.
2. Drag the window smaller, then maximize it. It stops at 1280×720; nothing is cut off or overlaps.
3. Press Stealth Probe, then Quantum Spy. The turn stays, the probe and the spy both leave the detection meter where it was, each used button goes dead, and any intel is visible without scrolling by hand. If the spy succeeds, its block ends with the line `Tech suppression: …` (a hive mind has none). Strike that signal: a hit does not move the meter, and on the next signal the line is gone. (If low internal stability moves the meter as the new turn starts, the log says so.)
4. Press Do Nothing. A new signal arrives and both buttons are back.
5. Press Precision under Relativistic. 80 resources go at once and the button counts the turns left. Play three turns: it says `Owned` without another press, and the strike's effectiveness is 12 higher from then on, unless that would pass 100%.
6. Raise the scramblers, establish the secret police, and send a retrieval team. Figures, the details beside the buttons and the log agree. From then on the turns by themselves lower internal stability by at most 1 each, and some not at all. Queue research until little is left: everything that costs more goes dead at once.
7. Strike until one misses. Read the choice; take Wait It Out once and, in another case, the emergency collapse.
8. When an anomaly comes (about one turn in eight), read it and choose.
9. Keep striking. Past 55 detection a Hunter may come: check the red title and its countdown. With Advanced Decoys researched, build a decoy. A strike that hits destroys the Hunter and leaves `Decoys: 1` as it was. If instead the countdown runs out, one decoy is gone, the log says so, and a new signal is there.
10. Play to the end. A dark shade covers the whole window, to its edges, and the message stands in the middle: a large title, green or red, the text, and four figures. Compare them with the header and the meters behind the shade. Click on buttons behind it, Field Manual included, and turn the wheel over the log: nothing reacts, and nothing lights up under the pointer. Press Tab a few times: only New Game and Main Menu are reached. Press New Game: the shade is gone and everything works again.
11. In the editor, open `scenes/main_screen.tscn` and run it by itself ("Run Current Scene"). It shows headings, buttons, dashes and a scope on standby, and no number anywhere.
12. Open the frequency analyzer and compare the bars with the scope. Close it and open it again: nothing has changed. Answer until one is right and, on another signal, until two are wrong. Panel, readout, log and detection agree, and nothing jumps when the panel comes and goes.
13. During a run, scroll the log up a little, open the frequency analyzer, and press Field Manual at the top right. The manual covers everything. Close it: the panel is still open, the log is where it was, the turn is the same, and the trace goes on without a jump. Do it again during a Hunter, an anomaly and a failed strike, and once with a double click, which leaves the manual open.
14. After an ending press Main Menu. The title screen is back. Press Begin Monitoring: a new run starts at turn 1.

15. Look at the console look: figures, readout and log in the monospace font, headings and buttons not. Miss a few strikes and watch the detection meter: green below 50, amber from 50, red from 75. Dimensional Collapse has its red accent when it can be used and when it cannot.
16. Leave a few civilizations alone. Each appears at the top of Known Worlds, under the log, as quiet. Go on until one comes back: the readout begins with its designation, the turn it was first logged and its stage, the log and the list, now with this world at the top, say that it returned, and if it is developing or advanced the strikes cost more than the distance alone would make them. Strike it: the list says `destroyed`. With more than eight worlds scroll the list down, queue some research, and open and close the manual: it stays where it was. No line in the list is broken in the middle.
17. Watch the frame of the scope through a Hunter, an anomaly with its long text, a ghost signal that is investigated, a failed strike and an ending: it never moves. Point at it on an ordinary signal: the pointer is a hand, and a click opens the analyzer. On an anomaly it is an arrow, and a click does nothing.
18. Read the header: the number in brackets is what the next turn adds. No figure ends in `.0`.
19. Press Map, or M: the map covers everything. Close it with its button, with M and with Escape. Do it with the analyzer open, with the log scrolled up, during a Hunter and during a failed strike: everything is as it was. Hold M down: the map opens and stays. Double-click on `Map` and on the map's `Close`: neither opens the field manual. After an ending M does nothing.
20. Read the sector in the readout and find the signal in that sector of the map.
21. Strike with success, and go on until a signal comes from the same sector within four turns. Its sector line names the live trace and `+10`. Use the Quantum Spy: when it succeeds, the line says `+0`. On another such signal strike without a spy: the log has the line `Strike traced: …` with the amount that the readout gave.

**For the owner to judge by playing** (`hub/roadmap.md`, Stage 2):

1. Can the six shapes be told apart at a glance? (Five of them occur in play; `scope.md` R8.)
2. Does the scope read well at the window's smallest size, 1280×720?
3. Do far signals feel uncertain and not unfair?
4. Is the analyzer worth opening?

And for Stage 5:

1. Is the palette as a whole right, and is the text easy to read, the details at size 12 included?
2. Does the console font help in the readout and the log? It takes more room: see "Sizes".
3. Are the bands of the meter noticed at the right moment?
4. Does the overlay read as an ending?

And for Stage 6:

1. Is the panel read at all? (Since Stage 6b it shows eight worlds.)
2. Is the list easy to read at size 12?
3. Is the log still high enough at 1280×720? It has eight lines there, headings included.
4. Is a returning world noticed at once, with a plain first line in the readout and an unchanged title?

And for Stage 6b:

1. Is the screen quicker to read, and is anything missed that it no longer says?
2. Is the log easy to follow with the turn as a plain heading?
3. Is the scope still wide enough at 1280×720? It is 339 wide and was 375.

And for Stage 7:

1. Is the `Map` button found, and is M guessed? Nothing on the screen names the key.
2. Is the sector line in the right place, under the range?
3. Is the readout of a returning world and of a Hunter too full at 1280×720? It just fits.

And for Stage 7b:

1. Are the live traces noticed before the strike, in plain text in the middle of the readout?
2. Is `+0` understood as the work of the Quantum Spy?

## Differences from the prototype

1. **The look is the prototype's palette, simplified.** Buttons are plain but for New Game and Dimensional Collapse, where the prototype gives most of them a color of their own and a gradient (`_style_colored_button`). What is read as data has a monospace font. (`hub/decisions.md`, "The console look".) There is **no trace key**. The title screen, the music and the Main Menu button are there since Stage 4, the first two in `title_screen.md` and `music.md`. The line under the header ("Protocol: read waveform + Doppler …") is left out too. The prototype's key explains the trace by colours that no longer mean the modulation. The field manual, which the prototype does not have, teaches the shapes in its place (R18, Open question 11).
2. **Cost and effectiveness are on the screen** instead of in tooltips. There are no tooltips. The notes in brackets about discounts and bonuses, and the line about detection on use, are left out with them.
3. **Costs of internal security are shown** beside the buttons, and with them what the player has. The prototype's list of status lines is gone. (`hub/decisions.md`, "After the Stage 6 playtest".)
4. **Research is paid for once, in resources**, and each button shows the price and, if there is something to say, its state in words (R9). This replaces the labels, the status text and the second press of the prototype's research economy. (`hub/decisions.md`, "One resource".)
5. **A used Stealth Probe or Quantum Spy is disabled** and the turn stays open (`hub/decisions.md`, "Reconnaissance and the intel readout").
6. **No one-second pause** after a successful action, and no floating number when resources are spent (`_advance_after_action`, `animate_resource_change`).
7. **After an ending every button but New Game and Main Menu is disabled**, the research buttons included. The prototype disables only some and covers the rest with an overlay (`_show_game_over_overlay`); here both are done. (`hub/decisions.md`, "An ending stops the game".)
8. **The game-over message has a run summary**, and its title is larger. Like the prototype's it covers the whole window; until Stage 5 it was a panel only. The final state can be seen through the shade, and the four figures repeat what matters of it.
9. **`New Game`** instead of `New Mission`.
10. **An empty Special Projects category is hidden.**
11. **Universe stability below 0 is shown as 0%.** The prototype's bar ignores a value outside its range and goes on showing the old one.
12. **The log is in one color. The detection meter has three bands**, where the prototype's has one color. The other two bars never change color; the prototype turns universe stability red below 30 and internal stability below 50 (`_update_ui`).
13. **The window opens at 1280×720**, not 1920×1080 (`WINDOW_WIDTH`, `WINDOW_HEIGHT`, which stay in `balance.gd` unused).
14. **Redrawing uses no chance.** The prototype rolls the range error and the confidence again at each redraw (`signals.md`, Differences).
15. **The scope is beside the readout**, and the analyzer panel takes the readout's place. In the prototype the scope, the button's row, the panel and the readout are one above the other (`create_signal_display`), which does not fit in 720 (Sizes).
16. **The panel closes on every new signal**, the button is disabled while the panel is open, and opening logs nothing (`analyzer.md`, Differences). In the prototype the button stays enabled.
17. **The answer buttons are all alike**, in two columns. The prototype gives each the colour of its modulation. (`hub/decisions.md`, "The scope and the frequency analyzer".) The analyzer's button has no tooltip.
18. **The bars are drawn with smaller margins** above and below than the prototype's.

19. **The spy's block has a last line about suppression** (R4). The prototype has no such rule and no such line. The Quantum Spy also costs half as much, and pressing it never moves the detection meter. (`hub/decisions.md`, "Reconnaissance and the intel readout", changed by the owner on 2026-12-26 for Stage 4b.)

20. **The known-worlds panel and the first line of a returning world** (R4, R19). The prototype forgets a signal once the player has decided. (`hub/decisions.md`, "Worlds that remember".) The log is lower for it.

21. **Names and numbers, since Stage 6b.** The meters show a bare percentage, where the prototype has a word before two of them; whole numbers have no decimal; costs use `res`; the income stands beside the resources; the log has the turn as a heading. (`hub/decisions.md`, "After the Stage 6 playtest".)

22. **A click on the scope opens the analyzer** (R17). The prototype's scope is only looked at.

23. **The galactic map, its button and its key, and the sector line in the readout** (R4, R18a). The prototype has none of them, and no other key of its own is on this screen. (`hub/decisions.md`, "The galactic map".)

24. **The sector line names live traces** and what they would add (R4), and the log has a line for a strike that paid for them. The prototype has neither sectors nor traces. (`hub/decisions.md`, "Rules for sectors".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should there be a pause after an action?** The prototype waits one second before the next signal after a successful action, with the buttons dead. Default: no pause. It makes results easy to miss, since the next signal is there at once and only the log tells what happened; and a double click can act on two signals (edge case 10). If a pause is wanted, it belongs to this screen.
2. **Should a weapon at 0% effectiveness be disabled?** Default: no, as in the prototype and `weapons.md`. The player sees `Effectiveness: 0%`, and pressing costs nothing.
3. **Should the choices explain themselves?** The prototype's tooltips (`_event_choice_tooltip`, `_update_failure_buttons`) say, for example, that Attack raises detection by 15 and Wait It Out by 12. Default: not shown, since tooltips beyond cost and effectiveness have been out of scope so far. The words are kept in `anomalies.md` and `weapons.md`.
4. **Should the log be coloured?** The other specs record the prototype's colours, but the rules return only a turn number and a message. Default: one colour. Colouring would need the rules to return a kind for each entry as well.
5. **Should New Game be offered during a run?** Default: no, as in the prototype.
6. **Should the window open larger, or maximized?** Default: 1280×720, which fits on any monitor the game supports. The prototype's 1920×1080 window does not fit on a 1920×1080 monitor together with its title bar.
7. **Should a used Stealth Probe or Quantum Spy say why it is disabled?** Default: no. The log and the readout show that it was used.
8. **The queue and `Researching:` do not say which weapon a Logistics belongs to** (`research_and_upgrades.md`, Open question 1). Default: keep the prototype's words. `Queued` or `In progress` on the button itself shows it.
9. **Are the words on the upgrade buttons right?** The decision gives the states but no words. Default: those of R9. The owner has settled `res` for all costs, and that an available upgrade says nothing more (`hub/decisions.md`, "After the Stage 6 playtest").
10. **Is the readout high enough while Special Projects is shown?** **Answered** by Stage 6b: Special Projects no longer takes height, and an ordinary signal is seen whole.
11. **Should the screen have a key to the trace?** **Answered** by the owner on 2026-12-26 with the field manual (`hub/decisions.md`, "The title screen, the field manual and music"): it teaches the six shapes and opens from this screen (R18). There is no key on the screen itself. The prototype's key (`create_signal_display`) works by the colours that are no longer used.
12. **The operator note says "in the scope above", and the scope is now beside the readout.** The words belong to `signals.md`. Default: keep them there and here. If the owner prefers, "in the scope above" could become "on the scope".
13. **Should an answer need a second press, or should a double click count once?** Default: no; a press submits, as in the prototype. An accidental double click on a wrong answer costs both attempts (edge case 17).
14. **Should the panel make way when a probe or spy succeeds while it is open?** Default: no. The player is busy with the bars, the log tells the result, and the block is there when the panel is closed.
15. **Should a new signal set the scope's scroll value back to 0?** Order #60 asked for it, and `scope.md` R6 and its T13 say that the value goes on. Default: as `scope.md` says, as it owns the movement. Either way nothing of the old signal is seen.
16. **Should the panel say that a right answer moves research on, or that nothing is in progress?** (`analyzer.md`, Open question 4.) Default: no; `Idle` in the research panel shows it.
17. **Should the manual be open to the player after an ending?** Default: no; its button is shown and disabled, like all others but New Game and Main Menu. The manual can be opened from the title screen.
18. **Should a key open the manual?** Default: no. Since Stage 7 the map has one, M, by the owner's word (`hub/roadmap.md`); the manual has none.
19. **Should suppression be seen anywhere but in the readout?** For example on the strike buttons, or by a colour of its own. Default: no; the line in the spy's block is enough. While the analyzer panel is open it is hidden with the rest of the readout.
20. **Should Emergency Dimensional Collapse carry the danger accent too?** It harms the universe like the other. Default: no. The owner's decision names only Dimensional Collapse, so `EmergencyCollapse` is a plain button.
21. **Should the readout go to the heading of a new probe or spy block, as it does for the verified block?** Default: no; it goes to its end. Since Stage 6b all three blocks fit together at 1280×720.
22. **Should the second half of a double click on the action that ends the run be dropped?** In a larger window it can press New Game or Main Menu before the message was read (edge case 36). Default: no, as nothing asks for it. If the owner wants it, the rule of R18 for the manual can be used here as well.
23. **Should the summary show universe stability too?** Default: no; the decision names four values, and the `Internal Stability` of its heading in the meter is taken for "stability". After Universe Collapse the meter behind the shade shows it.
24. **Are the bands also wanted for the two other meters?** Default: no; they have a neutral fill at every value.
25. **Should the panel give the present stage of a world that has returned?** Default: no, the stage at its last return, as `known_worlds.md` gives it. The present one would show growth the post has not observed, and which world is broadcasting.
26. **In which order should the list be?** **Answered** by the owner for Stage 6b: the most recently changed world first.
27. **Should the list go to a world that has just returned or was destroyed?** **Answered** with 26: it is at the top, and the list goes there.
28. **Should the readout's title or a color mark a returning world?** Default: no. The first line of the readout says it, and the log too.
29. **Should the buttons say why a strike costs more?** Default: no, as they give no reason for any other cost. The field manual explains it.
30. **Should the list be at size 14 like the log?** Default: no, 12. At 14 its longest line would need a column 444 wide. Size 11 would give the scope about 12 pixels more of width (Sizes).
31. **Should the panel grow in a larger window?** Default: no, it always shows eight worlds and the log takes the spare height. It is the simplest rule, and a long list scrolls.
32. **Should the header drop the income after an ending?** No turn follows. Default: no; the label has one form in every mode, and the summary is the text to read then.
33. **Should the turn's heading in the log stand out,** by an empty line, an indent or a color? Default: no; the log is plain text in one color (Open question 4).
34. **Should a press on the scope count when the button goes down or when it is released?** A `Button` counts the release. Default: down; it is simpler and nothing under the pointer moves.
35. **Should the sub-heading `Actions` stay** now that it is the only one in its panel? Default: yes, as only the other was to go.
36. **Should the place of Special Projects be kept free while it is hidden?** Default: no; the weapon groups use it, and become narrower when it appears. The scope does not change.
37. **On which side of `Field Manual` should `Map` stand?** Default: to the left. So `Field Manual` stays where it was, at the right edge.
38. **Should the button name its key,** as `Map (M)`, or have a tooltip? Default: no. The owner's text is `Map`, and the screen has no tooltips. The field manual can name the key.
39. **Which modifier keys make M another key?** Default: Ctrl, Alt and the Windows key. Shift does not, so that M also works with Shift or Caps Lock on. The map follows the same rule.
40. **Should M count by the letter or by the place on the keyboard?** Default: by the letter (`keycode`), as the key is known by its name.
41. **Where should the focus go when the map was opened by M?** To `MapButton`, or back to the control that had it? Default: to `MapButton`, always, as with the manual.
42. **Should M lead from the open manual to the map, or the manual be opened from the map?** Default: no. One has to be closed first.
43. **Should Escape close the manual too,** now that it closes the map? Default: no; that belongs to `field_manual.md` (its Open question 3).
44. **Should the map be open to the player after an ending?** Default: no, as the roadmap says. The run can then no longer be seen on it.
45. **Should the sector have a color or the word for its direction,** such as `north-west`? Default: no; plain text, with the name that the map shows.
46. **Should the readout make room for more?** With the sector line a returning world and a Hunter fill it at 1280×720, with 3 pixels to spare. Default: leave it. A further line would scroll.
47. **Should live traces stand out by a color,** such as the amber of the map's warm sectors? Default: no; plain text, like the rest of the line.
48. **Should the line say why the amount is `+0`?** Default: no. The suppression line of the spy's block says that strikes on this signal add no detection.
49. **Should the line say when the next trace fades?** Default: no; the map tells it, and the line would be longer.
50. **Should the strike buttons say what a hit would add?** Default: no. They give cost and effectiveness only, and the readout stands above them.
