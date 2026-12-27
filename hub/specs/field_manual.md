# The field manual

A page of text and small live scopes that teaches the player to read the scope
and to use the frequency analyzer. It opens from the title screen and during a
run, and never affects a run.

Written from `hub/decisions.md` ("The title screen, the field manual and
music", "The scope and the frequency analyzer", "Reconnaissance and the intel
readout", "The console look") and Stages 4 and 5 of `hub/roadmap.md`. What it says of the Quantum Spy
follows the owner's change of 2026-12-26 for Stage 4b. The prototype has no
manual.

Owned by other specs, and only referred to here:

- `scope.md`: the shapes, the themes, how a scope moves, `trace_only`, and `ScopeTrace.example_signal`.
- `analyzer.md`, `reconnaissance.md`, `weapons.md`, `signals.md`, `hunters.md`, `anomalies.md`: the rules the manual describes. "What each statement rests on" names the rule for every sentence. If one of those rules changes, the sentence here changes with it.
- `title_screen.md`, `main_screen.md`: the two Field Manual buttons, and hiding and showing the screen behind the manual.
- `music.md`: the music, which the manual does not touch.
- `console_theme.md`: the palette, the fonts, the shared theme, and what each type and type variation looks like.

## What the player sees and does

The player presses Field Manual. The manual fills the window, with its title and
a **Close** button at the top. Below, on one page that scrolls:

1. the six trace shapes, each moving, with a name and what it suggests;
2. the four colors of the Doppler shift and their meanings;
3. how the frequency analyzer works;
4. what the analyzer, the Stealth Probe and the Quantum Spy each reveal, and what a Quantum Spy does to its target.

At 1280×720 all six shapes are in view together when the manual opens. The rest
is reached with the mouse wheel, the scroll bar or the keyboard. Close brings
back the screen the manual was opened from, as it was.

## Rules

### R1. The parts

| File (new) | What it is |
|---|---|
| `scenes/field_manual.tscn` | the scene; its root is named `FieldManual` |
| `scripts/ui/field_manual.gd` | `class_name FieldManual`, a `Control` |

| Member | Does |
|---|---|
| `open()` | R2 |
| `close()` | R2 |
| signal `closed`, without arguments | sent once for each closing |
| `static func templates() -> Dictionary` | every text of R4 to R7 that is typed in the manual, with its placeholders unfilled, under the keys of those tables |
| `static func numbers() -> Dictionary` | the four numbers of R3, by the name of their constant |
| `static func fill(template: String, values: Dictionary) -> String` | the text with each `{NAME}` replaced by `values["NAME"]` |

- **It knows nothing of the run.** It is given no game, no state and no generator, and asks for none. Of `scripts/sim/` it reads only constants: `Balance`, `Ids` and `Analyzer.ANSWER_LABELS`.
- It calls no action, starts no turn, writes no log line, makes no random draw of any kind, and does not touch the music.
- `field_manual.gd` does not contain the word `signal_type`. The existing check in `tests/test_sources.gd` (`main_screen.md` T57) allows it in the two scope files only. Passing an id to `example_signal` does not need it.

### R2. Opening and closing

**It starts closed,** which means that its own `visible` is false. That is set in
the scene file. The manual is open exactly while its own `visible` is true.

**`open()`,** when closed, in this order:

1. The first time only: fill `Page` with everything in R4 to R7, and give each scope its signal.
2. Show the manual.
3. Scroll to the top.
4. Give `Close` the focus.

**`close()`,** when open: hide the manual, then send `closed`. Pressing `Close`
calls `close()`.

- `open()` while open does nothing: the scroll position stays. `close()` while closed does nothing and sends no signal.
- **Before the first `open()` the page is empty.** The only texts in the scene are `Field Manual` and `Close`. This matters because the play screen holds a manual: the tests of `main_screen.md` collect every text on that screen, hidden ones too, and allow no digit in the layout scene (T39) and no name of a modulation beside the six answers (T54).
- The page is filled once and kept. Nothing in it can change while the game runs.
- `open()` is called when the manual is in the tree and nothing above it is hidden. Otherwise `Close` cannot take the focus.

**The screen that holds it** hides its own content first, then calls `open()`,
and shows its content again on `closed`. So nothing behind the manual can be
pressed, by mouse or keyboard, and closing returns to where it was opened from.
Where the focus goes then is that screen's concern. The two screens hold an
instance each, and neither instance knows of the other.

### R3. Numbers in the text

| Placeholder | Constant in `scripts/sim/balance.gd` | Today |
|---|---|---|
| `{DECIPHER_ATTEMPTS_PER_SIGNAL}` | `DECIPHER_ATTEMPTS_PER_SIGNAL` | 2 |
| `{DECIPHER_FAIL_DETECTION}` | `DECIPHER_FAIL_DETECTION` | 10 |
| `{MAX_DETECTION_LEVEL}` | `MAX_DETECTION_LEVEL` | 100 |
| `{QUANTUM_SPY_BASE_COST}` | `QUANTUM_SPY_BASE_COST` | 51 |

- These four are the only numbers the player sees in the manual. They are whole and shown without decimals.
- `numbers()` reads them from `Balance`. No text in the script or the scene contains a digit or a number written as a word. The sizes of R8 are layout, not text, and are typed in the usual way.
- The sentences are worded so that they stay correct English for any value. The one exception is the spy's cost, which would read wrongly at 1 ("1 resources"); a base cost of 1 is not to be expected.
- **The order of building does not matter.** "Today" is the value the owner has decided. `QUANTUM_SPY_BASE_COST` stays 102 in `balance.gd` until the rules of Stage 4b are built, and until then the manual shows 102. It shows 51 from then on, with no change to the manual or its tests, because both take the number from the constant (T4, T5).

### R4. The shapes

The texts at the top of the section:

| Key and node | Text |
|---|---|
| `ShapesHeading` | `The shapes` |
| `ShapesIntro` | `The shape of the trace shows the modulation. A shape alone never proves a civilization: the origin must be a habitable planet as well.` |

Then the six shapes, in this order. The key is the node name (R8).

| Key | Name shown | Line |
|---|---|---|
| `Shape_NATURAL` | Natural noise | `Jagged noise over a slow swell. Suggests a natural source, not a civilization.` |
| `Shape_SIMPLE` | Simple pulse | `Even square pulses. Suggests a natural source, however regular it looks.` |
| `Shape_COMPLEX` | Complex beat | `A wave that swells and fades. Suggests a civilization, if the origin is a habitable planet.` |
| `Shape_MATHEMATICAL` | Stepped math | `Flat steps at different levels. Suggests a civilization, if the origin is a habitable planet.` |
| `Shape_BROADCAST` | Broadcast | `A fast wave under a slow, wide envelope. Suggests a civilization, if the origin is a habitable planet.` |
| `Shape_REPEATING_ECHO` | Echo decay | `A burst that dies away. No ordinary signal has this shape, so as an answer it is always wrong. It belongs to an anomaly, and the scope does not show those.` |

- **The name is read from `Analyzer.ANSWER_LABELS`,** the words on the answer buttons, because that is what the player has to pick. It is not typed in the manual, and `templates()` does not contain it.
- **The drawing is the real scope:** a `ScopeView` with `trace_only` set to true, given `ScopeTrace.example_signal(id, Ids.NEUTRAL)` and "not game over" once, when the page is filled. So it draws the wash, the grid, the trace and the border in the `NEUTRAL` theme, and no text.

### R5. The colors

| Key and node | Text |
|---|---|
| `PhasesHeading` | `The colors` |
| `PhasesIntro` | `The color of the trace shows how the source moves. It says nothing about the modulation. A blue shift squeezes some of the waves a little and a red shift stretches them, but the kind of shape stays the same. A Hunter turns the scope to a red alert, whatever its shift, and is hostile whatever its shape.` |

Then the four phases, one row each, in this order:

| Key | Sample, today | Meaning |
|---|---|---|
| `Phase_BLUE_SHIFT` | `◀◀ BLUE SHIFT · APPROACHING` | `Blue. The source is moving toward you.` |
| `Phase_RED_SHIFT` | `RED SHIFT · RECEEDING ▶▶` | `Orange-red. The source is moving away from you.` |
| `Phase_NEUTRAL` | `— NEUTRAL DOPPLER —` | `Gray. No significant shift either way.` |
| `Phase_ANOMALOUS` | `▲ ANOMALOUS DOPPLER ▲` | `Violet. A shift that fits none of the others. No ordinary signal has it. It belongs to anomalies, and for an anomaly the scope goes to standby, so do not expect to see this color.` |

- **The sample** is the label the scope itself shows for that phase, in the trace color, on a box in the color of the wash. Label and both colors are read from `ScopeTrace.theme(phase, false)` and typed nowhere in the manual.
- The color is also named in words, for players who cannot tell the colors apart. If the owner changes a theme's color, the word is changed by hand.

### R6. The frequency analyzer

| Key and node | Text | Today, if it has a number |
|---|---|---|
| `AnalyzerHeading` | `The frequency analyzer` | |
| `AnalyzerUse` | `Open Frequency Analyzer shows the signal as bars, from low to high frequency. Compare the bars with the shape on the scope and pick the answer that fits. This costs no resources and does not end the turn.` | |
| `AnalyzerAttempts` | `Attempts on each signal: {DECIPHER_ATTEMPTS_PER_SIGNAL}. Each attempt shows the bars with fresh noise. When the attempts are used up, the analyzer stays closed for that signal.` | `Attempts on each signal: 2. Each attempt shows the bars with fresh noise. When the attempts are used up, the analyzer stays closed for that signal.` |
| `AnalyzerWrong` | `A wrong answer uses up an attempt and raises detection by {DECIPHER_FAIL_DETECTION}. If that takes detection to {MAX_DETECTION_LEVEL}, the run is over.` | `A wrong answer uses up an attempt and raises detection by 10. If that takes detection to 100, the run is over.` |
| `AnalyzerRight` | `A right answer adds the verified modulation to the readout, and whether a technosignature is present. It also takes a turn off the research project in progress, if there is a project.` | |
| `AnalyzerNoise` | `Distant signals are noisier: the farther away the source, the less the bars can be trusted. Look at the scope as well.` | |
| `AnalyzerClosed` | `The analyzer cannot be used on an anomaly or a Hunter, or while a failed strike waits for your decision.` | |

### R7. The three sources

| Key and node | Text |
|---|---|
| `SourcesHeading` | `What each source reveals` |
| `SourcesIntro` | `What you learn is added to the readout and stays there until the next signal.` |

One row each, in this order:

| Key | Name | What it reveals |
|---|---|---|
| `SourceAnalyzer` | `Frequency Analyzer` | `The modulation, and whether a technosignature is present.` |
| `SourceProbe` | `Stealth Probe` | `The threat profile: whether there are hostile indicators.` |
| `SourceSpy` | `Quantum Spy` | `The threat profile and the traits. It also suppresses the target until the next signal: a strike that succeeds adds no detection. It cannot suppress a hive mind.` |

Under them:

| Key and node | Text | Today |
|---|---|---|
| `SourcesNote` | `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is {QUANTUM_SPY_BASE_COST} resources, and it rises with distance.` | `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is 51 resources, and it rises with distance.` |

- The names of the probe and the spy are read from `Ids.WEAPON_LABELS`. `Frequency Analyzer` is typed, and `templates()` has it under `SourceAnalyzerName`.
- The base cost is what `balance.gd` holds, before distance and before the Logistics upgrade. It is not what a spy costs on a given signal: the button on the play screen tells that.

**All texts.** With the title `Field Manual` and the button `Close`, R4 to R7 are
every word of the manual. There are no tooltips. `templates()` has 28 entries:
the 14 "key and node" texts, the six lines, the four meanings, the three
"reveals" texts and `SourceAnalyzerName`. A key that is not itself a text's node
goes to the node inside it (R8): a shape's to `ShapeLine`, a phase's to
`PhaseMeaning`, a source's to `SourceReveals`, and `SourceAnalyzerName` to the
`SourceName` of `SourceAnalyzer`. `Field Manual` and `Close` stand in the scene.

### R8. Layout

```
FieldManual                   fills the window; hidden until opened; has the shared theme
├─ Background                 Panel, fills the window, opaque; catches the mouse
└─ ManualLayout               fills the window, with a margin of 16
   └─ (column)                8 between its rows
      ├─ ManualTitleRow       one row: ManualTitle, and Close at its right end
      └─ Scroll               ScrollContainer; takes all the height that is left
         └─ (margin)          8 at the right, between the page and the scroll bar
            └─ Page           a column, 8 between its rows; empty until the first open()
               ├─ ShapesHeading, ShapesIntro
               ├─ Shapes      grid of 3 columns, filled row by row; 16 between columns, 12 between rows
               │  └─ Shape_NATURAL … Shape_REPEATING_ECHO    each a column: ShapeScope, ShapeName, ShapeLine
               ├─ PhasesHeading, PhasesIntro
               ├─ Phase_BLUE_SHIFT … Phase_ANOMALOUS         each a row: PhaseSample, PhaseMeaning; 16 between
               ├─ AnalyzerHeading, AnalyzerUse, AnalyzerAttempts, AnalyzerWrong, AnalyzerRight, AnalyzerNoise, AnalyzerClosed
               ├─ SourcesHeading, SourcesIntro
               ├─ SourceAnalyzer, SourceProbe, SourceSpy     each a row: SourceName, SourceReveals; 16 between
               └─ SourcesNote
```

`PhaseSample` is a `ColorRect` in the wash color and holds the label
`PhaseLabel`, centred both ways.

The names are node names, so that tests can find the nodes. A shape's node is
`Shape_` and the id, a phase's `Phase_` and the id: the plain ids are the names
of the analyzer's answer buttons on the play screen. Containers used only for
spacing may be added.

| Part | Size |
|---|---|
| `ManualTitle` | font size 20 |
| The four headings | font size 18 |
| `ShapeName`, `SourceName` | font size 16 |
| All other text | font size 14 |
| `Close` | at least 96×32 |
| `ShapeScope` | at least 300 wide, **150 high** at every window size; the three columns share the width equally |
| `PhaseSample` | 300×32, at the top of its row |
| `SourceName` | 300 wide |

- **What scrolls:** `Page`, up and down only. `ManualTitleRow` does not, so `Close` is always in view. The scroll bar is always shown, so that the page does not change its width; there is no sideways scrolling.
- Text wraps, and never widens the window. `ManualTitle`, `Close`, `PhaseLabel` and the two kinds of names stay on one line.
- At 1280×720 and at every larger size, everything in `Page` is inside its width and nothing overlaps.
- **At 1280×720 all six shapes, with their names and lines, are in view when the manual opens.** 150 high and 400 wide is also close to the scope of the play screen at that size, 375×157, so a shape has nearly the same proportions in both places.
- `Background` stops every click and turn of the wheel that nothing before it takes.

**The look.** `field_manual.gd` sets `ConsoleTheme.shared()` as the root's `theme`
in `_init()` (`console_theme.md` R2). So the manual has it when it is loaded by
itself and inside either screen, whether or not that screen has it too. The
scene's own theme `ManualTheme`, which held only the font size 14, goes: 14 is the
shared theme's default. Each node takes this from it:

| Node | Type | Variation |
|---|---|---|
| `Background` | `Panel` | `ScreenBackground` |
| `ManualTitle`, the four headings, `ShapeName`, `SourceName` | `Label` | none: the default font, in Text |
| `ShapesIntro`, `ShapeLine`, `PhasesIntro`, `PhaseMeaning`, `SourcesIntro`, `SourceReveals`, `SourcesNote`, and the six `Analyzer…` texts under the heading | `Label` | none: the same |
| `PhaseLabel` | `Label` | none: the default font. Its color is the scope's (R5), set on the node |
| `Close` | `Button` | none: an ordinary button |
| The bar of `Scroll` | `VScrollBar` | none |
| `ShapeScope`, `PhaseSample` | – | the scope's own colors (R4, R5), which are not part of the palette and do not change |

- **No text of the manual is in the console font.** Its numbers stand inside sentences, and a number in a sentence keeps the font of the sentence (`console_theme.md` R4). There is no primary button.
- The font sizes above are set on the nodes. The scene holds no color. The only colors the script sets are the two it reads from `ScopeTrace.theme`.

**Measured** in Godot 4.8 with the shared theme, the looks above and the texts of R4
to R7. `ManualLayout` needs 980×72.

| Window | `Scroll` | `ShapeScope` | Both rows of shapes end at y | Height of `Page` | It scrolls by |
|---|---|---|---|---|---|
| 1280×720 | 1248×648, from y 56 | 400×150 | 342 and 601 | 1252 | 604 |
| 1920×1080 | 1888×1008 | 614×150 | 319 and 555 | 1129 | 121 |
| 2560×1440 | 2528×1368 | 827×150 | 319 and 555 | 1106 | nothing |

The theme changes none of these: the same measurement without it gives the same
figures. The height at 1280×720 was given as 1209 before Stage 4b lengthened two
texts of R7. Side margins of a button from 3 to 12 were tried and change nothing, and
neither do upper and lower margins up to 6. With 8, `Close` is 36 high and all below it
moves down by 4; the shapes then end at y 605, and `Scroll` at 704, so all six are
still in view.

These figures are orientation. A test checks what the rules above say, not the
pixels.

### R9. When the scopes move

- The six scopes move only while the manual is open. `ScopeView` does this by itself, because it moves only while it is visible in the tree (`scope.md` R12). The manual starts and stops nothing.
- All six move at the speed of the `NEUTRAL` theme. One that is scrolled out of view moves on; nothing depends on it.
- When the manual is opened again each scope goes on from where it was, with no jump.

### R10. Keyboard and mouse

- `Close` has the focus from opening to closing. It is the only control that can have it: Tab and the arrow keys leave it there, and `Scroll` and its bar do not take it.
- Enter or Space presses `Close`. This is Godot's own behaviour.
- **These keys scroll the page,** also while held down. In a trial it was enough to handle them in `_unhandled_key_input`, only while the manual is open, by Godot's own actions:

| Action | Key | Moves the page |
|---|---|---|
| `ui_down`, `ui_up` | Down, Up | by 40 pixels |
| `ui_page_down`, `ui_page_up` | Page Down, Page Up | by the height of `Scroll` less 40 pixels |
| `ui_home`, `ui_end` | Home, End | to the top, to the end |

- The page stops at its ends. A key that moves nothing does nothing else.
- Escape does nothing (Open question 3).
- The mouse wheel and the scroll bar work as in any `ScrollContainer`, also with the pointer over a scope or a text.

## Numbers

No number of the rules is new. The four that are shown are in R3. The sizes of
R8 and the 40 pixels of R10 belong to the layout and stand beside the code that
uses them, not in `balance.gd`.

## What each statement rests on

| Statement | Rule |
|---|---|
| The shape shows the modulation; the color shows how the source moves and nothing about the modulation | `scope.md` R4, R7 |
| A shape alone never proves a civilization; natural noise and simple pulses are never one; the other three are one exactly when the origin is a habitable planet | `signals.md` R6. The readout names the true origin, `signals.md` R12 |
| The description of each shape | `scope.md`, "What the player sees and does", and R4 |
| No ordinary signal has an echo decay, so that answer is always wrong | `signals.md` R3, R4; `analyzer.md` R3 |
| It belongs to an anomaly, and the scope does not show those | `anomalies.md`, the ghost signal's fields; `scope.md` R8 |
| Blue, red and neutral shift | `signals.md` R3 |
| Blue squeezes some waves, red stretches them; the shape stays the same kind | `scope.md` R2, R4: the factor is 1.22 and 0.78, and changes `NATURAL`, `COMPLEX` and `BROADCAST` only |
| A Hunter shows a red alert whatever its shift, and is hostile whatever its shape | `scope.md` R7; `signals.md` R9 |
| The anomalous shift is on no ordinary signal, belongs to anomalies, and is not seen | `signals.md` R3; `anomalies.md`; `scope.md` R8 |
| The analyzer costs no resources and does not end the turn | `analyzer.md` R8, R9, R12 |
| Attempts; fresh noise for each; closed when they are used up | `analyzer.md` R2, R6, R7 |
| A wrong answer: an attempt, detection, and the end of the run at the limit | `analyzer.md` R9; `turn_and_endings.md` R6 |
| A right answer: the modulation, the technosignature, a turn off research | `analyzer.md` R8, R11; `research_and_upgrades.md` R7 |
| Distant signals are noisier | `analyzer.md` R4 |
| Closed on an anomaly, on a Hunter, and while a failed strike waits | `analyzer.md` R7 |
| What the probe and the spy reveal; a failure adds nothing | `reconnaissance.md` R5, R10 |
| The spy suppresses the target until the next signal | `reconnaissance.md` R13 (suppression), R11 (when it is cleared) |
| A strike that succeeds on a suppressed target adds no detection | `weapons.md` R6 (the detection increase of a strike), R8 |
| The spy cannot suppress a hive mind | `reconnaissance.md` R12, R13 (the Quantum Spy and a hive mind) |
| The probe and the spy cost resources, can fail, and learn nothing from a Hunter | `reconnaissance.md` R5, R8 |
| Neither ever raises detection | `reconnaissance.md` R2, R5; `weapons.md` R6 |
| The base cost of the spy, and that the cost rises with distance | `weapons.md` R4 (cost) and its "Numbers" |
| What is learned stays until the next signal | `reconnaissance.md` R11; `analyzer.md` R8 |

## Edge cases

1. **`open()` while open.** Nothing happens. The page stays where the player scrolled it, and the scopes go on.
2. **`close()` while closed.** Nothing happens and `closed` is not sent. So a second press of `Close`, by code or by a fast hand, sends no second signal.
3. **The second opening.** The page is at the top again and `Close` has the focus. The page is the same one: still six scopes and four phases, not twelve and eight.
4. **During a failed-strike choice.** The choice still waits after closing, with the same cost and effectiveness.
5. **During an anomaly.** The anomaly and its choices are the same after closing. The manual's scopes move although the play screen's scope is on standby.
6. **During a Hunter.** Its turns remaining do not change. Reading takes no time in the game.
7. **With the analyzer panel open.** After closing, the panel is still open with the same bars and the same attempts, because the play screen only hid its content. This is the case the manual is for: the player looks a shape up and comes back to answer.
8. **After the game is over.** Whether the play screen offers the manual then is up to `main_screen.md`. If it does, nothing changes in the ended run.
9. **A double click on Close** closes the manual, and it stays closed. The second click lands on whatever the screen behind has at the top right corner. On the title screen nothing is there. On the play screen `FieldManualButton` is there, and the screen drops the second click (`main_screen.md` R18). Without that rule the second click would open the manual again.
10. **The window is resized while the manual is open.** The page is laid out anew. At 1280×720 more lines wrap than at larger sizes. The scroll position is left to Godot, held to the ends of the page.
11. **Everything fits without scrolling,** as at 2560×1440. The scroll bar has nothing to move, and the scroll keys do nothing.
12. **The font has no `◀`, `▶` or `▲`.** As in `scope.md`, edge case 6.
13. **The scene is run by itself.** It shows nothing, because the manual starts hidden. A test calls `open()`.

## How to test

### Setting up

Tests are headless. No test plays sound or waits for a length of real time;
"frames" means `await process_frame`.

- **Size:** put a plain `Control` of the size to be tested in the root, and an instance of `scenes/field_manual.tscn` inside it. Wait two frames after `open()` before reading a position. Free it at the end.
- **"Open a manual"** means to do that at 1280×720 and call `open()`.
- **A still manual** is one whose six scopes have had `set_process(false)` straight after the first `open()`, before any frame. They are then moved only by `advance`.
- **Real input** (T12 to T14): set the root window's size to 1280×720 first, since it is 100×100 when headless, and use `push_input` on the root. A key is a press and a release. Set the size back.
- **A reference scope** is another `ScopeView` with `trace_only`, of the same size as the scope under test, stopped, and given `ScopeTrace.example_signal(id, Ids.NEUTRAL)`. While neither has been moved, equal `trace_points()` prove that the two draw the same modulation.
- **Look:** "the default font" is the font of a `Label` in the tree without any theme. A font is read with `get_theme_font("font")`, a color with `get_theme_color("font_color")`, a box with `get_theme_stylebox`.
- "Every text" means the text of every `Label` and `Button` in the manual, hidden ones too.

### Tests

| # | Rule | Do | Expect |
|---|---|---|---|
| **What it shows** | | | |
| T1 | R4 | Open a manual. List the children of `Shapes`, and count each answer label of `Analyzer.ANSWER_LABELS` among every text | Six children: `Shape_` with `NATURAL`, `SIMPLE`, `COMPLEX`, `MATHEMATICAL`, `BROADCAST`, `REPEATING_ECHO`, in that order. Each `ShapeName` equals the answer label of its id. Each of the six labels is the whole text of exactly one node |
| T2 | R4 | A still manual, after two frames. For each shape compare `ShapeScope` with the reference scopes of all six ids | It is a `ScopeView` with `trace_only` true, and `texts()` is empty. Its points equal those of its own id's reference and of none of the other five |
| T3 | R5 | Open a manual. List the nodes whose name begins with `Phase_`; read each `PhaseLabel`, its font color and the color of `PhaseSample` | Four: `BLUE_SHIFT`, `RED_SHIFT`, `NEUTRAL`, `ANOMALOUS`, in that order. Label, font color and box equal `label`, `trace_color` and `wash` of `ScopeTrace.theme(phase, false)`. Each of the four labels is the whole text of exactly one node |
| T4 | R3 to R7 | Open a manual; compare every text with the tables, written out in the test with today's numbers. The one exception is the spy's cost in `SourcesNote`: the test writes the words before and after it and puts `Balance.QUANTUM_SPY_BASE_COST` between them, so that it passes with 102 and with 51 | All equal, character for character: the 14 texts, the six lines, the four meanings, the three names and what each reveals, `Field Manual` and `Close`. There is no other text, no tooltip, and exactly one `Button` |
| **Numbers** | | | |
| T5 | R3 | `numbers()`; then `fill` each of `templates()` with `numbers()` and compare with the open manual | Exactly the four keys of R3, equal to `Balance.DECIPHER_ATTEMPTS_PER_SIGNAL`, `Balance.DECIPHER_FAIL_DETECTION`, `Balance.MAX_DETECTION_LEVEL` and `Balance.QUANTUM_SPY_BASE_COST`. `templates()` has 28 entries, and each filled one is the text of its node |
| T6 | R3 | `fill` the templates `AnalyzerAttempts`, `AnalyzerWrong` and `SourcesNote` with 7, 33, 444 and 68 for the four names in the order of R3 | `Attempts on each signal: 7. Each attempt …`, the rest as in R6; `A wrong answer uses up an attempt and raises detection by 33. If that takes detection to 444, the run is over.`; `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is 68 resources, and it rises with distance.` |
| T7 | R3 | **The numbers are not typed again.** Look through every value of `templates()`, every string in `field_manual.gd`, and every `text = ` in `field_manual.tscn`. Then look in the code of `field_manual.gd`, without comments and strings, for the four constants | No string or text contains a digit, or one of these as a whole word in any case: zero, one, two, three, four, five, six, seven, eight, nine, ten, hundred, once, twice, first, second, both, double, half. The code contains `Balance.` followed by each of the four names |
| **Opening and closing** | | | |
| T8 | R2 | Add an instance and do not open it; wait two frames | `visible` is false. `Page` has no children. Every text is `Field Manual` or `Close` |
| T9 | R2, edge cases 1, 2 | Count `closed`. `close()`; `open()`; two frames; scroll to 200; `open()`; press `Close`; `close()`; send `pressed` from `Close` by code | After the first `close()` the count is 0. The second `open()` leaves the scroll position at 200. After the press the manual is hidden and the count is 1, and it stays 1. When `closed` arrives, `visible` is already false |
| T10 | R2, edge case 3 | Open, two frames, scroll to 200, close, open, two frames | The scroll position is 0 and `Close` has the focus. The nodes in `Page` are the same objects as before: six in `Shapes`, four `Phase_` rows |
| T11 | R9 | A still manual. For each scope: `advance(1)`; close and `advance(1)`; open and `advance(1)` | `scroll_value()` is 0 at first, then 0.545455, 0.545455 and 1.090909, give or take 0.0001 |
| **Input** | | | |
| T12 | R10 | Open a manual, two frames. Send Tab, Left, Right, Escape. Then Down, Down, Up, End, Down, Home, Page Down | After each, `Close` has the focus and the manual is open. The first four leave the position at 0. Then it is 40, 80, 40, the end, the end, 0, and the smaller of the height of `Scroll` less 40 and the end. "The end" is the bar's `max_value` − `page` |
| T13 | R10 | Open a manual and send Enter; open it and send Space. Now that it is closed, send Down and Enter | Closed each time, `closed` sent twice in all. The last two keys do nothing |
| T14 | R8, R10 | Behind the manual, in the same window and before it in the tree, put a `Button` as large as the window. Open the manual and send a click at (600, 200), one at (4, 4), and a turn of the wheel at (600, 200) | The button is never pressed. The wheel moves the page down |
| **Layout** | | | |
| T15 | R8 | Open a manual at 1280×720, 1920×1080 and 2560×1440 | Every name in the tree of R8 is found. The manual and `Background` are as large as the window, and the `panel` box of `Background` has alpha 1. The least size of `ManualLayout` is at most 1280×720. Everything in `Page` lies within the left and right edges of `Scroll`, left of its bar. No two of the texts, scopes and samples overlap, other than a `PhaseLabel` in its `PhaseSample`. Each `ShapeScope` is 150 high and at least 300 wide |
| T16 | R8 | At 1280×720, straight after opening; then scrolled to the end | At first each of the six shapes' nodes lies whole inside `Scroll`. At the end `SourcesNote` does. `Close` is whole inside the window and at the same place both times |
| **It never affects a run** | | | |
| T17 | R1, edge cases 4 to 8 | **In each situation of the table below,** with the play screen and a manual in one window: note `state.snapshot()`, the number of log entries and the generator's `state`; `open()`; 100 frames; scroll to the end; `close()`; note them again. Then redraw the play screen | The snapshots, the number of log entries and `rng.state` are equal before and after. Every text of the play screen is as before, and so is whether its analyzer panel is open |
| T18 | R1 | Read the code of `field_manual.gd`, without comments and strings | No random function, no `randomize`, `RandomNumberGenerator`, `Game`, `GameState`, `PlayScreen`, `TitleScreen`, `MusicPlayer`, `App`, `add_log` or `signal_type`, each as a whole word. The checks of `tests/test_sources.gd` pass |
| T19 | R6 | Compare the beginning of `AnalyzerUse` with the text of `OpenAnalyzer` in `scenes/main_screen.tscn` | It begins with that text |
| **The look** | | | |
| T20 | R8 | Read the `theme` of the manual's root: loaded by itself, before it enters the tree and after `open()`; in the title screen, after Field Manual is pressed there; in `scenes/play.tscn` during a run, after Field Manual is pressed there | Each time the object `ConsoleTheme.shared()` |
| T21 | R8 | In the same three places, with the manual open, read the child of `FieldManual` named `Background`, by its path | A `Panel` with the variation `ScreenBackground` that stops the mouse. Its `panel` box has the color `ConsolePalette.BACKGROUND`, with alpha 1 |
| T22 | R8 | In the same three places, with the manual open, read variation, font and color of every `Label` and of `Close`, and the `normal` box of `Close` | There are 41 labels. No label and no button has a variation, so there is no primary button. Every font is the default one: that of `ShapesHeading`, `AnalyzerAttempts` (a sentence with a number) and `Close` among them. Every color is `ConsolePalette.TEXT`, except that of the four `PhaseLabel`s, which T3 checks. The box has the color `ConsolePalette.PANEL` |

That no color of the palette is typed in the scene or the script is checked for all
screens by T9 of `console_theme.md`, and that the scene holds no color and no theme
of its own by its T10.

**The situations of T17.** Each on the play screen with a generator of seed 1,
followed by a redraw. "By hand" is allowed as in the tests of `main_screen.md`.

| # | Situation | How |
|---|---|---|
| a | an ordinary signal | put on the scope by hand |
| b | the same, with the analyzer panel open after one wrong answer | press `OpenAnalyzer`, then an answer that is not the signal's |
| c | a failed-strike choice | from a, `failure_choice_pending` true and `failed_weapon` `RELATIVISTIC_STRIKE` |
| d | an anomaly waiting for its choice | each of the three, put on the scope by hand and in `active_event` |
| e | a Hunter with 4 turns remaining | put on the scope by hand, with `hunter_active`, `hunter_signal` and `hunter_turns_remaining` |
| f | the game over | from a, detection 95 and a wrong answer |

T17 uses a manual of its own beside the play screen, so it can be written before
the play screen holds one. That the play screen's own button opens its own
manual, hides the content and brings it back is tested in `main_screen.md`, and
the same for the title screen in `title_screen.md`.

### Tests that exist already

**With Stage 5** one test has to change. It was found in a trial with the theme and
the looks of R8, in which every other test in `tests/` passed as it stands.

| Test | Why | What it checks then |
|---|---|---|
| `test_t15_layout_at_three_sizes` in `tests/test_field_manual_window.gd`, in its helper `_layout_problem` | It puts `Background` into a variable of the type `ColorRect`, which is a script error for a `Panel`, and compares its `color` with the old one | `Background` is a `Panel` as large as the window, and its `panel` box is opaque in `ConsolePalette.BACKGROUND`. The rest of the test stays |

- The `ColorRect` in `test_field_manual.gd` is a `PhaseSample`. It stays one.
- T14 passes unchanged, since a `Panel` stops the mouse by default as a `ColorRect` does. The settings of `Background` for the mouse and the wheel stay as they are in the scene.
- **The tests of T8 to T10 and T17, and those of `main_screen.md` that open the manual during a run, are not touched.** Opening and closing it still changes nothing in a run.

### Stage 4 acceptance

| Line in `hub/roadmap.md`, Stage 4 | Rules | Tests |
|---|---|---|
| Field Manual opens the manual | R2 | T8, T9; the buttons: `title_screen.md`, `main_screen.md` |
| Closing it returns to where it was opened from | R2 | T9 for `closed`; the return: `title_screen.md`, `main_screen.md` |
| For each of the six modulations a small live scope drawing that shape, its name and one line | R4, R9 | T1, T2, T4, T11 |
| The four Doppler themes with their colours and meanings | R5 | T3, T4 |
| How the analyzer works: two attempts, what a wrong and a right answer do | R6 | T4, T5 |
| What the analyzer, the Stealth Probe and the Quantum Spy each reveal | R7 | T4, T5 |
| Every number is read from `scripts/sim/balance.gd`, not typed again | R3 | T5, T6, T7 |
| Each modulation and each Doppler phase appears once | R4, R5 | T1, T3 |
| Opening or closing it during a run changes nothing: no turn, no random draw, no log line; the state is compared before and after | R1 | T17, T18; with the play screen's own button: `main_screen.md` |

### Stage 4b acceptance

| Line in `hub/roadmap.md`, Stage 4b | Rules | Tests |
|---|---|---|
| The field manual says what the spy now reveals and does | R7 | T4, T5 |
| Its numbers are read from `scripts/sim/balance.gd` | R3 | T5, T6, T7 |

### Stage 5 acceptance

| Line in `hub/roadmap.md`, Stage 5 | Rules | Tests |
|---|---|---|
| One theme, from one place | R8 | T20 |
| One palette; no scene and no script states a color of it again | R8 | `console_theme.md` T9, T10 |
| The scope's own colors do not change | R4, R5 | T2, T3 |
| Headings, button labels and running text in the default font | R8 | T22 |
| The background, the text and the button in the palette's colors | R8 | T21, T22 |
| The two primary buttons are on other screens | R8 | T22 |
| The manual still opens and closes without changing a run | R1, R2 | T17, T18, unchanged; with the play screen's own button: `main_screen.md` |
| Every test of the earlier stages still passes | "Tests that exist already" | T1 to T19 |

### For a person to look at

1. After reading the manual, can a new player name the shape on the scope and give a right answer on a near signal?
2. Can `Complex beat` and `Broadcast` be told apart when they stand next to each other? Each changes as it moves; watch both for half a minute.
3. Do six moving traces at the same time help the comparison, or do they distract from the text?
4. Does a shape look the same in the manual as on the play screen's scope, also under a blue or a red shift?
5. Is it plain that the page goes on below the shapes?
6. Are the four samples easy to read, and do the arrows show as arrows?
7. Do `Echo decay` and the anomalous shift read as "you will not meet this", and not as something the player is missing?
8. Is the page easy to read through in the new colors, and do the headings, set apart only by their size, still stand out?
9. Do the scopes and the four samples stand out from the new background? The wash of a scope is nearly as dark.
10. Does the manual look like part of the screen it was opened from, both from the title screen and during a run?

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Which name should a shape have?** The answer button says `Complex beat`, while the readout and the log then say `Complex modulation` (`Ids.SIGNAL_TYPE_NAMES`). Default: the answer button's, because that is the word the player must pick. The manual does not give the second name.
2. **Should the manual say what makes a civilization dangerous?** A blue shift, a broadcast and a near source each make a threat more likely (`signals.md` R7), and nothing in the game says so. Default: no. The Stealth Probe is there to answer that, and the player can find the pattern.
3. **Should Escape close the manual?** Default: no, like everywhere else in the game. `Close` has the focus, so Enter does it.
4. **Should `Echo decay` be shown at all,** since it is never a right answer? Default: yes, as the roadmap asks, with a line that says so. If the owner takes the sixth answer away (`analyzer.md`, Open question 1), its line changes too.
5. **Should each shape also be shown under a blue and a red shift?** Default: no. One sentence says what changes, and the six stay comparable.
6. **Should the manual open where the player left it?** Default: no, at the top, where the shapes are.
7. **Should the manual describe strikes, detection, research and the endings as well?** Default: no. The roadmap asks for the shapes, the colors, the analyzer and the three sources. A strike is mentioned only where a Quantum Spy changes what it does.
8. **Are the new words about the Quantum Spy right?** The owner has decided the rules but not the wording. Default: `SourceSpy` and `SourcesNote` as they stand in R7. They do not say that a Hunter cannot be suppressed either, only that the spy learns nothing from one; nor that a strike that misses costs what it always did.
