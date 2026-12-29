# The galactic map

A full-screen chart of the run: the listening post at the centre, the worlds the
player has spared and struck around it, the signal now on the scope, and a Hunter
closing in. It only shows. No rule of the game reads anything from it.

Written from `hub/decisions.md` ("The galactic map") and Stage 7 of
`hub/roadmap.md`. The Python prototype has no map, so nothing here comes from
`reference/`.

Owned by other specs, and only referred to here:

- `signals.md`: `SignalData.bearing()`, `SignalData.sector()` and `Ids.SECTORS`; the printed range (R12); when the range of a signal is verified.
- `known_worlds.md`: the record of a known world and its `read_distance`; `KnownWorlds.read_distance(state)`; `KnownWorlds.panel_entries(state)` (R13); `GameState.struck_worlds`.
- `hunters.md`: when a Hunter is active, and its countdown.
- `main_screen.md`: `MapButton`, the key M on the play screen, when the map may be opened, what is hidden behind it, where the focus goes afterwards, and the Known Worlds panel (R19).
- `console_theme.md`: the values of the colors named here (R1a) and the type of each node (R4).
- `field_manual.md`: what the manual says of the map.

## What the player sees and does

The player presses `Map`, or M. The window fills with a dark chart: a circle with
four rings, eight sectors named like a compass, and a white square in the middle,
the listening post. Around it are the marks. A legend at the right names each kind.
Under the chart is one line of text that tells of the mark under the pointer.

The signal on the scope is a hollow bar as long as its estimated range. After a
successful probe, or a right answer on the analyzer, the bar has become a sharp
diamond. A Hunter is a dart that points at the post and is nearer each turn.

Nothing can be done from the map. `Close`, M or Escape goes back to the run, which
is exactly as it was.

## Files and classes

| File | Class | What it is |
|---|---|---|
| `scripts/sim/map_marks.gd` (new) | `MapMarks` | what is on the map, as plain values (R1 to R4) |
| `scripts/ui/map_chart.gd` (new) | `MapChart` | the chart's maths, static, without drawing (R5, R6, R9) |
| `scripts/ui/map_shapes.gd` (new; name proposed) | `MapShapes` | the shape and the color of each mark, and one function that draws a mark (R7) |
| `scripts/ui/map_canvas.gd` (new; name proposed) | `MapCanvas` | a `Control` that draws the chart and the marks, and finds the mark under the pointer |
| `scripts/ui/map_sample.gd` (new; name proposed) | `MapSample` | a `Control` that draws one mark, for the legend |
| `scripts/ui/galactic_map.gd` (new) | `GalacticMap` | the view: opening, closing, hover line, legend (R8, R10 to R12) |
| `scenes/galactic_map.tscn` (new) | – | its scene |

`MapMarks`, `MapChart` and `MapShapes` extend `RefCounted` and are never
instantiated.

**Two traps for the builder.** `tests/test_sources.gd` finds the two capital letters
U and P as a word of their own anywhere in a script, so Godot's constant for the
upward direction cannot be used: write `Vector2(0, -1)`. And no script of the map may
name the field with the modulation; none needs it.

## Rules

### R1. What the map is given

`MapMarks.entries(state: GameState) -> Array[Dictionary]` returns one entry for each
mark. It makes no random draw, changes nothing and logs nothing. **The interface
reads nothing else about marks:** not the lists in the state, not a record, not the
signal.

**Every entry has the same twelve keys.** A key that does not concern its kind has the
value in the last column.

| Key | Type | Value | Otherwise |
|---|---|---|---|
| `kind` | id | `QUIET`, `RETURNED`, `DESTROYED`, `STRUCK`, `SIGNAL` or `HUNTER` | – |
| `bearing` | int | 0 to 359 | – |
| `sector` | id from `Ids.SECTORS` | the sector of `bearing`. The id is also the text shown | – |
| `distance` | int; float for `HUNTER` | where the mark stands, in light-years | 0 for a `SIGNAL` that is not verified |
| `sharp` | bool | false for a `SIGNAL` whose range is not verified | true |
| `low`, `high` | int | the estimated range of a `SIGNAL` that is not verified | 0 |
| `stage` | id from `Ids.WORLD_STAGES` | for `RETURNED`, the stage as last seen | `&""` |
| `turn` | int | for `STRUCK`, the turn of the strike | 0 |
| `turns_left` | int | for `HUNTER` | 0 |
| `designation` | text | for a `SIGNAL` that is a returning world, the `designation` of `KnownWorlds.readout_values(state)`, such as `KW-02` | `""` |
| `world` | dictionary | for the three kinds of known world, its entry from `KnownWorlds.panel_entries(state)`, with its designation | `{}` |

The entry of a struck world in the state holds no sector. It is worked out from the
bearing by the rule of `signals.md`, with the same code as `sector()` and not a second
copy of it.

`QUIET`, `RETURNED` and `DESTROYED` are the ids of `Ids.WORLD_STATUSES`, and `HUNTER`
is there already. `STRUCK` and `SIGNAL` are new constants of `Ids`.

### R2. When there is a mark, and where

| Kind | There is one for | Bearing | Distance |
|---|---|---|---|
| `STRUCK` | each entry of `GameState.struck_worlds` | the entry's | the entry's |
| `DESTROYED` | each known world with that status in `panel_entries`, unless it is on the scope | of the record's `signal_data` | the record's `read_distance` |
| `QUIET` | the same with that status | the same | the same |
| `RETURNED` | the same with that status | the same | the same |
| `SIGNAL` | the signal on the scope, if there is one and it is neither a Hunter nor an anomaly | the signal's | R3 |
| `HUNTER` | the Hunter, while `hunter_active` | of `hunter_signal` | R4 |

- **A known world is on the scope** when `known_world` of the signal on the scope is its number. It then has only the mark `SIGNAL`. When the next signal arrives it has its own mark again.
- If a Hunter takes the place of a world that returned on the same turn, the Hunter is on the scope and not the world. So the world has its own mark, `RETURNED`, with this turn's number.
- **An anomaly has no mark,** whether it waits for its choice or a Hunter has taken its place on the scope.
- A Hunter on the scope that is no longer active, as after it has found the post, has no mark. The run is over then.
- **A natural signal has a mark only while it is on the scope.** Left or struck, it is gone from the map.
- No signal on the scope, as before turn 1: no `SIGNAL`. An empty state gives an empty array.
- `RETURNED` has the stage `seen_stage`, never `stage`. In play it is `DEVELOPING` or `ADVANCED`, since a world returns only after it has developed (`known_worlds.md` R7). `EMERGING` is handled all the same; a test makes that case by hand.

**The order of the entries** is the order of drawing, from the bottom to the top:
`STRUCK`, `DESTROYED`, `QUIET`, `RETURNED`, `SIGNAL`, `HUNTER`. Within `STRUCK` they
go in the order struck, within a kind of known world by number. The order depends on
nothing that a mark may not show.

### R3. The signal on the scope

"Verified" is the verified range of `signals.md`: a Stealth Probe has succeeded on this
signal, or the analyzer has verified it. A failed probe and a Quantum Spy, successful
or not, change nothing.

| | Not verified | Verified |
|---|---|---|
| `sharp` | false | true |
| `distance` | 0 | `KnownWorlds.read_distance(state)`, which is then the signal's `distance` |
| `low`, `high` | `range_low` and `range_high` of the readout (`signals.md` R12) | 0 and 0 |

- `low` and `high` are taken from the function that makes the readout, not worked out again. They are the measured distance less and plus `RANGE_HALF_WIDTH` (5), with the low end at least 1 and the high end at most 120.
- **The size of the rolled `range_error` is not used and not in the entry.** It can be 0, and the mark would then look verified; and with it the true distance could be worked out. This differs from the wording of Stage 7 in the roadmap (Open question 1).
- `high` may be below `low`: at distance 1 with an error of −8 they are 1 and −2. The entry keeps both as the readout prints them. R6 says what is drawn.
- The same holds for a returning world. A return brings a new reading, so its mark is stretched again until it is verified again.

### R4. The Hunter

The reading is `distance + range_error` of `hunter_signal`, at least 1. It is never
verified: a probe tells nothing about a Hunter.

`distance = reading × hunter_turns_remaining / HUNTER_DURATION_TURNS`, as a float, not
rounded.

With a reading of 53:

| Turns left | 10 | 9 | 5 | 1 |
|---|---|---|---|---|
| Distance | 53 | 47.7 | 26.5 | 5.3 |

So it starts at its reading and comes nearer by an equal step each turn. It would reach
the centre at 0, when the run ends or a decoy sends it away. The present distance is not
printed anywhere.

### R5. The chart

All of this is in `MapChart`. The ring distances are a constant there,
`RING_DISTANCES`, and not in `balance.gd`, since no rule reads them.

**A bearing and a distance to a point,** for a centre `c` and a radius `r` in pixels:

```
angle = bearing × π / 180
share = clamp(distance, 0, 100) / 100
x = c.x + r × share × sin(angle)
y = c.y − r × share × cos(angle)
```

- y grows downward, as everywhere in Godot. So 0 is at the top and the bearing grows clockwise.
- **A distance above 100 is on the rim.** The hover line still gives the number.
- Bearing and distance may be fractions.

`MapChart.point(bearing, distance, centre, radius) -> Vector2`.

**The centre and the radius** for a canvas of width w and height h:
`(w / 2, h / 2)` and `min(w, h) / 2 − 28`, at least 0. The 28 (`RIM_MARGIN`) is room for
the sector names. They are worked out at each drawing, so nothing is kept that a new
size could make wrong.

**What is drawn,** in this order, all under the marks:

| Part | How |
|---|---|
| Four rings | circles around the centre at 25, 50, 75 and 100 light-years, 1 wide, `MAP_LINE` |
| Eight sector lines | from the centre to the rim at 22.5, 67.5, 112.5, 157.5, 202.5, 247.5, 292.5 and 337.5 degrees, 1 wide, `MAP_LINE` |
| Eight sector names | N, NE, E, SE, S, SW, W, NW at 0, 45, 90 … 315 degrees, each centred on the point 14 pixels outside the rim; size 14, `MAP_SECTOR_TEXT` |
| Four distances | `25 ly`, `50 ly`, `75 ly`, `100 ly`, each centred on its ring where the line at 22.5 degrees crosses it; size 12, `MAP_RING_TEXT`, on a box in `BACKGROUND` 2 wider than the text at each side, so that no line runs through it |
| The listening post | a filled square, 10 × 10, on the centre, `MAP_POST` |

All text on the chart is in the console font.

A bearing is a whole number, so none lies on a sector line, and a mark is always inside
the sector its hover line names.

### R6. The stretched mark

For a `SIGNAL` with `sharp` false, `MapChart` gives two ends on its bearing:

1. The near end is at `low`, the far end at the larger of `low` and `high`. Both are held to 0 to 100, as every distance on the chart.
2. If the two are less than **20 pixels** (`STRETCH_MIN_LENGTH`) apart, the far end moves outward until they are 20 apart.
3. If the far end would then be beyond the rim, it is on the rim, and the near end is 20 pixels inside it.

At the chart's radius of 282 (R12) ten light-years are 28 pixels, so step 2 is only for
a range cut short at the post or at the rim:

| Distance, error | Printed range | Ends, in pixels from the centre |
|---|---|---|
| 60, 4 | 59–69 | 166.4 and 194.6 |
| 1, −8 | 1–-2 | 2.8 and 22.8 |
| 1, 0 | 1–6 | 2.8 and 22.8 |
| 100, 0 | 95–105 | 262 and 282 |
| 100, 8 | 103–113 | 262 and 282 |

So a signal that is not verified never looks like a sharp mark, however short its range.

### R7. The look of each mark

Sizes are in pixels, the same at every window size. "Filled" has no outline. A line is 2
wide. A shape points up on the screen unless the table says otherwise.

| Kind | Shape | Size | Color |
|---|---|---|---|
| `QUIET` | a hollow circle | radius 7 | `MAP_QUIET` |
| `RETURNED` | a filled triangle, point up: (0, −9), (9, 7), (−9, 7) | 18 × 16 | by `stage`: `MAP_EMERGING`, `MAP_DEVELOPING`, `MAP_ADVANCED` |
| `DESTROYED` | a diagonal cross of two lines | 12 × 12 | `MAP_DESTROYED` |
| `STRUCK` | a filled dot | radius 4 | `MAP_STRUCK` |
| `SIGNAL`, verified | a filled diamond with corners 9 from its middle | 18 × 18 | `MAP_SIGNAL` |
| `SIGNAL`, not verified | a hollow bar with round ends, along the bearing, from one end of R6 to the other; the round ends reach 5 beyond them | 10 wide | `MAP_SIGNAL` |
| `HUNTER` | a filled dart with a notch in its tail, pointing at the post: with f towards the post and s across it, 12f, −10f + 9s, −4f, −10f − 9s | 22 long, 18 wide | `MAP_HUNTER` |

- **`STRUCK` is the smallest mark and has the lowest contrast of all marks.**
- The dart's direction comes from the bearing, not from two points, so it is right also close to the centre.
- **The number beside the Hunter** is `turns_left`, in the console font, size 14, `MAP_HUNTER`, on a box in `BACKGROUND` like the distances. It begins 16 pixels beside the middle of the dart: at the right if the dart is on the centre's height line or left of it, otherwise at the left. So it is always inside the circle.
- The marks are drawn in the order of R2, over the chart. Nothing moves, blinks or fades, and a mark does not change under the pointer.

The shapes are data: `MapShapes` gives the points of each, around (0, 0), and whether they
are filled, and a single function draws them. The chart and the legend both use it.

### R8. The hover line

`HoverLine` is a label in a fixed place under the chart. It shows one line for the mark
under the pointer, and is empty without one. Its height stays.

| Kind | Text |
|---|---|
| `QUIET`, `RETURNED`, `DESTROYED` | `{line of the Known Worlds panel} · {sector}` |
| `STRUCK` | `Struck turn {turn} · {sector} · {distance} ly` |
| `SIGNAL`, not verified | `Current signal · {sector} · {low}–{high} ly` |
| `SIGNAL`, verified | `Current signal · {sector} · {distance} ly` |
| `SIGNAL` with a designation | the same two, beginning `Current signal, {designation} · ` |
| `HUNTER` | `Hunter · {sector} · {turns_left} turns left`; for 1, `1 turn left` |

Examples:

```
KW-01 · turn 4 · quiet · S
KW-02 · turn 12 · returned turn 32, developing · NE
KW-03 · turn 14 · destroyed turn 40 · W
Struck turn 3 · SW · 65 ly
Current signal · E · 59–69 ly
Current signal · E · 60 ly
Current signal, KW-02 · NE · 41–51 ly
Hunter · W · 7 turns left
```

- **The panel's line is written once.** `StatusView.known_world_line(entry: Dictionary) -> String` takes one entry of `KnownWorlds.panel_entries` and returns the line of `main_screen.md` R19. `StatusView.show_known_worlds` calls it for each world, and the map calls it with `world`. It is taken out of `show_known_worlds`, where the line is made today; no text of the panel changes.
- `GalacticMap.hover_text(entry: Dictionary) -> String` is static and gives the line for any entry.
- Between the two numbers of a range is an en dash (U+2013), and `·` is U+00B7, as in the readout and the panel. The numbers are those of the readout, also where the high end is below the low end: `1–-2 ly`.
- A distance is the one of the entry, also above 100: `Struck turn 6 · NW · 104 ly`.
- Where the pointer has moved off every mark or off the chart, the line is empty at once. It is empty when the map opens, until the pointer moves.
- **A click on a mark does nothing,** with any button. There is no tooltip.

### R9. Which mark the pointer finds

`MapChart.mark_at(entries, pointer, centre, radius) -> int` gives the index of the entry,
or −1.

1. A mark is within reach if the pointer is at most **12 pixels** (`HIT_RADIUS`) from it: from its middle, or for the stretched mark from the line between its two ends.
2. Of the sharp marks within reach the nearest is found. Only if there is none is the stretched mark found. So a world that lies on the bar can still be read.
3. If two are equally near, the one drawn later is found, which is the one on top.

The Hunter's number and the listening post are not marks and find nothing.

### R10. The legend

One row for each line of the table, in this order: a `MapSample`, 48 × 24, and beside it
the text. The sample is drawn by the same function as the marks, with the same shape,
size and color.

| Row (node) | Sample | Text |
|---|---|---|
| `LegendPost` | the listening post | `Listening post` |
| `LegendQuiet` | `QUIET` | `Known world, quiet` |
| `LegendEmerging` | `RETURNED`, `EMERGING` | `Known world, returned: emerging when last seen` |
| `LegendDeveloping` | `RETURNED`, `DEVELOPING` | `Known world, returned: developing when last seen` |
| `LegendAdvanced` | `RETURNED`, `ADVANCED` | `Known world, returned: advanced when last seen` |
| `LegendDestroyed` | `DESTROYED` | `Known world, destroyed` |
| `LegendStruck` | `STRUCK` | `World struck on first contact` |
| `LegendStretched` | `SIGNAL`, not verified, lying across, 28 between its ends | `Current signal, range not verified: the mark covers the estimated range` |
| `LegendSharp` | `SIGNAL`, verified | `Current signal, range verified` |
| `LegendHunter` | `HUNTER`, pointing down, with the number `HUNTER_DURATION_TURNS` at its right | `Hunter closing in, with the turns left` |

The legend is the same in every run and does not depend on which marks are there. It is
**filled at the first `open()`** and kept. Until then the only texts in the scene are
`Galactic Map` and `Close`, as with the field manual (`field_manual.md` R2): tests of the
play screen collect every text on it, hidden ones too.

### R11. Opening and closing

**It starts closed:** its own `visible` is false, set in the scene file. It is open
exactly while its own `visible` is true.

**`open(state: GameState)`,** when closed, in this order:

1. The first time only: fill the legend.
2. Call `MapMarks.entries(state)` once and keep the result. The state itself is not kept. Nothing in the run can change while the map is open, so the marks cannot go out of date.
3. Empty the hover line and ask for a drawing.
4. Show the map.
5. Give `Close` the focus.

**`close()`,** when open: hide the map, then send `closed`.

- `open()` while open and `close()` while closed do nothing. The second sends no signal.
- Like the manual, it is opened when it is in the tree and nothing above it is hidden, so that `Close` can take the focus.
- **It makes no random draw, changes nothing in the state and writes no log line.**
- **`Close`, M and Escape close it.** The keys are handled in `_unhandled_key_input`, only while the map is open, and are marked as handled **before** `close()` is called. So the same press of M cannot reach the play screen and open the map again.
- **A repeated key does nothing.** While M or Escape is held down Godot sends the key again with `echo` set. The map marks such an event as handled and stays open. So M held down opens the map once and leaves it open; the play screen ignores the repeats too (`main_screen.md`). To close it M is let go and pressed again.
- M counts by `keycode`, with or without Shift and Caps Lock. With Ctrl, Alt or the Windows key it does nothing.
- **The focus** is on `Close` from opening to closing. No other control can have it, so Tab and the arrow keys leave it there. Enter and Space press `Close`, which is Godot's own behaviour.
- `Background` stops every click that nothing before it takes. Nothing behind the map gets the mouse.
- `Close` lies almost where `MapButton` is, as with the field manual. What is done about a double click is in `main_screen.md`.

### R12. Layout

```
GalacticMap                fills the window; hidden until opened; has the shared theme
├─ Background              Panel, fills the window, opaque; catches the mouse
└─ MapLayout               fills the window, with a margin of 16
   └─ (column)             8 between its rows
      ├─ MapTitleRow       MapTitle, "Galactic Map", and Close at its right end, at least 96×32
      ├─ MapBody           a row, 16 between its parts; takes all the height that is left
      │  ├─ Chart          MapCanvas; takes all the width that is left; at least 400×400
      │  └─ LegendPanel    300 wide, at the top, as high as its rows
      │     └─ (margin)    12 on each side
      │        └─ Legend   a column, 8 between its rows; empty until the first open()
      │           └─ LegendPost … LegendHunter    each a row: LegendSample, LegendText; 8 between
      └─ HoverLine         one line, at least 20 high, the whole width
```

`MapTitle` has font size 20, everything else 14. `LegendText` wraps; `HoverLine` does not.
Containers used only for spacing may be added. Types and variations are in
`console_theme.md` R4.

**Measured** in Godot 4.8 with the shared theme, in a trial that is not part of the
repository. `MapLayout` needs 748×554.

| Window | `Chart` | Centre of the chart, in the window | Radius | `LegendPanel` | `HoverLine` |
|---|---|---|---|---|---|
| 1280×720 | 932×620, from (16, 56) | (482, 366) | 282 | 300×454, from (964, 56) | 1248×20, from (16, 684) |
| 1920×1080 | 1572×980, from (16, 56) | (802, 546) | 462 | 300×454, from (1604, 56) | 1888×20, from (16, 1044) |

A light-year is 2.8 pixels in the first and 4.6 in the second. `Close` is at (1168, 16)
and (1808, 16). The longest line of a known world, with a designation and turns of three
digits, is 454 wide. The figures are orientation; a test checks the rules above.

**When the window changes its size** while the map is open, the containers place the parts
anew and `Chart` draws itself again, once for each new size, with the new centre and
radius. The marks, their sizes and the entries stay as they are. The hover line is brought
up to date by the next move of the pointer.

### R13. What a mark never shows

None of this may be in the values of `MapMarks.entries`, in their order, in the drawing or
in the hover line:

- whether a quiet world is a threat, or its `threat_level`;
- that a world has developed since it was last seen, or its present stage;
- the true distance of anything whose range is not verified, or its `range_error`;
- whether a signal that is not verified is natural or a civilization;
- which worlds are broadcasting, the traits, the modulation, and `is_powerful`;
- a record, a signal or a number of `known_world`, as an object or a value of its own.

What the player can work out from it, and may: a mark for a world that was left alone or
struck says that it was a civilization, which the panel and the turn report tell too.

## Edge cases

1. **Turn 1, or a run without known worlds:** only `SIGNAL`, or no mark at all with an anomaly. The chart and the legend are as always.
2. **A failed strike waits for its choice:** the signal is still on the scope, so it has its mark.
3. **Two marks on the same point:** both are drawn, and the pointer finds the later one. The other cannot be read there (Open question 5).
4. **A Hunter with a reading of 1 and one turn left** stands at 0.1 light-years, on the post, and is drawn over it.
5. **Many marks:** there is no limit, and none is left out or moved aside.
6. **New Game** empties the list of known worlds and of struck worlds. The next opening shows the new run.
7. **The game is over.** The map cannot be opened (`main_screen.md`). `entries` follows the same rules and needs no case of its own.

## How to test

### Setting up

No test waits for chance. **States are made by hand** with `GameState.new()` and the
helpers of `tests/test_known_worlds_support.gd`:

| Needed | How |
|---|---|
| a signal on the scope | T, H or N of `known_worlds.md` in `current_signal`, with `distance` and `range_error` set |
| a known world | `KnownWorlds.add_from_scope(state)`, then `stage`, `seen_stage`, `last_seen_turn` and `destroyed_turn` set on the record |
| a returning world on the scope | the same, then `current_signal` set to `Signals.generate_returning(world, rng)` and its `range_error` set |
| a struck world | an entry written into `state.struck_worlds` |
| a Hunter | `hunter_active`, `hunter_signal` and `hunter_turns_remaining` set, and the Hunter in `current_signal` |
| a successful or failed probe or spy | the weapon's id in `state.recon_states` set to `SUCCEEDED` or `FAILED`. For one test with the real action, `Reconnaissance.use` with a generator from `Helpers.rng_for`, for a hit or a miss |
| the analyzer has verified it | `state.analyzer_verified = true` |

**Bearings** are those of `signals.md`. A test here compares with `bearing()` and
`sector()` of the same signal and writes no number for them. Where a test needs a certain
bearing, it writes the entry by hand and gives it to `MapChart`, `MapShapes` or
`hover_text`, all of which take an entry.

**Comparing two entries.** If the two signals differ in a field from which the bearing is
worked out, their bearings differ, and rightly. Then `bearing` and `sector` are checked
against `bearing()` and `sector()`, and all other keys against each other.

### Tests

| # | Rule | Do | Expect |
|---|---|---|---|
| **The entries** | | | |
| T1 | R1, R2 | `entries` of a state with no signal; then with T on the scope; then with each of the three anomalies | Empty; one `SIGNAL`; empty |
| T2 | R1 | A state with all six kinds, a returning world on the scope included | Every entry has exactly the twelve keys. The kinds, taken once each, are in the order of R2; two `STRUCK` are in the order struck, two `QUIET` by number |
| T3 | R2 | `STRUCK`: `struck_worlds` with bearing 200, distance 65, turn 3 | Those three values, `sector` S, `sharp` true |
| T4 | R2 | `QUIET`: T with distance 50 and range error 3, added on turn 5 | Distance 53, not 50; `stage` `&""`; `world` equals the world's entry of `panel_entries`; bearing and sector are the signal's |
| T5 | R2 | `RETURNED`: `last_seen_turn` 9 with `seen_stage` `EMERGING`, `DEVELOPING`, `ADVANCED`, the present `stage` each time `ADVANCED` | `stage` is the seen one each time |
| T6 | R2 | `DESTROYED`: `destroyed_turn` 8 | One entry of that kind at the `read_distance`; `stage` `&""` |
| T7 | R2, R3 | A world has returned and is on the scope; then T takes its place there | First one `SIGNAL` with the designation `KW-01` and no other entry; then `SIGNAL` without a designation, and `RETURNED` |
| T8 | R2, R4 | A Hunter takes the place of a returning world on the scope; the same with an anomaly in `active_event` and no world | `RETURNED` and `HUNTER`, no `SIGNAL`; `HUNTER` alone |
| T9 | R2 | N on the scope: take no action. In a fresh state strike N with a generator that hits. After each put an anomaly on the scope | No entry each time |
| T10 | R3 | T with distance 60 and range error 4: untouched; after a probe that failed; after a spy that succeeded; after a probe that succeeded; and, afresh, with the analyzer's verification | The first three: `sharp` false, 59 and 69, distance 0. The last two: `sharp` true, distance 60, `low` and `high` 0. The failed and the successful probe also with `Reconnaissance.use` |
| T11 | R3 | Not verified, distance and error: (60, 0), (1, −8), (100, 8) | `sharp` false each time; 55 and 65; 1 and −2; 103 and 113. Equal to the numbers of the readout |
| T12 | R4 | A Hunter with distance 50 and error 3, at 10, 5 and 1 turns left; then distance 1 and error −8 at 10 | 53, 26.5 and 5.3, within 0.001, with `turns_left` 10, 5 and 1; then 1 |
| T13 | R4 | Set `recon_states` of the probe to `SUCCEEDED` and `analyzer_verified` to true with the Hunter of T12, which play cannot do | The entry is unchanged |
| T14 | R13 | **A quiet threat and a quiet harmless world:** two states, alike but for `is_threat` and `threat_level` of the recorded signal. Then the threat's `stage` `DEVELOPING`, then `ADVANCED`, the seen stage unchanged | Equal entries, all three times (see "Comparing two entries") |
| T15 | R13 | **A natural signal and a civilization** on the scope, alike in distance and range error, not verified. Again with the modulation, the traits and `is_powerful` changed | Equal entries (as above) |
| T16 | R13 | T4 and T10 again; walk through every value of the entries, nested ones too | No value is an object. In the entry of a `SIGNAL` that is not verified no value is 60 or 4, once `bearing` is left out |
| T17 | R1 | Call `entries` 20 times on the state of T2 with a generator beside it | The results are equal; `snapshot()`, the number of log entries and `rng.state` are unchanged. Changing a returned entry does not change the state |
| **The chart** | | | |
| T18 | R5 | `point` with centre (400, 300), radius 200, at 0, 90, 180 and 270 degrees, at 50 and 100 light-years | (400, 200), (500, 300), (400, 400), (300, 300); (400, 100), (600, 300), (400, 500), (200, 300), within 0.001 |
| T19 | R5 | The same at 45 degrees and 100; at 0 degrees with distances 0, 108 and 150 | (541.421, 158.579); the centre; the rim, (400, 100), twice |
| T20 | R5 | Read the ring distances, the bearings of the lines, and the names with their bearings | 25, 50, 75, 100; the eight of R5; the eight names, equal to `Ids.SECTORS` in order, at 0 and every 45 degrees, each halfway between two lines |
| T21 | R5 | Centre and radius for 932×620, 1572×980 and 40×40 | (466, 310) and 282; (786, 490) and 462; (20, 20) and 0 |
| T22 | R6 | The ends of the stretched mark for the rows of R6 at radius 282, bearing 90 | The figures of R6 within 0.1, to the right of the centre. The two are never less than 20 apart |
| **The marks, the hover line and the legend** | | | |
| T23 | R7 | The shapes of the six kinds and of both kinds of `SIGNAL`, for bearing 0 | No two have the same points and filling. `STRUCK` has the smallest extent. The three stages have the same shape and three colors |
| T24 | R7, `console_theme.md` | The colors of the six kinds and three stages | The constants of R7. `MAP_STRUCK` has the lowest contrast against `BACKGROUND` of all marks |
| T25 | R7 | The dart for bearings 0, 90 and 200 | Its tip lies from its middle in the direction of the centre |
| T26 | R9 | Entries by hand, centre (466, 310), radius 282. `QUIET` alone, with the pointer on it, 11.9 and 12.1 pixels beside it. `QUIET` and `RETURNED` 10 pixels apart, the pointer 3 from the first. The same two on one point. `QUIET` on the middle of a stretched `SIGNAL`, the pointer on it, then on the end of the bar | Found, found, −1. The first. The later. `QUIET`, then `SIGNAL` |
| T27 | R8 | `hover_text` for the eight examples of R8, and for a Hunter with 1 turn left, a range of 1 and −2, and a struck world at 104 | The texts of R8, letter for letter |
| T28 | R8 | `StatusView.known_world_line` for the entries of a quiet, a returned and a destroyed world; the text of the Known Worlds panel with the same three | The lines of `main_screen.md` R19. The panel's text is the three lines joined |
| T29 | R10 | Open the map and read the legend | The ten rows with the names, order and texts of R10. Every shape of T23 and every stage's color is in a sample |
| **The view** | | | |
| T30 | R11 | Load the scene, before opening | Hidden. The only texts are `Galactic Map` and `Close`; `Legend` is empty |
| T31 | R11 | Open; close with the button, with M, with Escape, with Enter. `open()` twice, `close()` twice | Open and closed as asked. `closed` is sent once for each closing, when the map is already hidden. The legend has ten rows also after the second opening |
| T32 | R11 | Open, then send M and Escape with `echo` set, then with Ctrl held | It stays open, and the events with `echo` are handled |
| T33 | R11 | Open; send Tab, the four arrows | `Close` has the focus after each |
| T34 | R11, R13 | The state of T2 and a generator: note `snapshot()`, the log and `rng.state`; open, move the pointer over every mark, click on each with every button, close | All three are equal afterwards. A button behind the map was not pressed. The map stayed open during the clicks |
| T35 | R8 | Open at 1280×720; move the pointer onto each mark of a state whose marks lie apart, then onto an empty place, then onto the legend | `HoverLine` shows the text of `hover_text` for each, then nothing, twice |
| T36 | R12 | Open at 1280×720 and 1920×1080 | Every node of R12 is there. Nothing visible lies outside the window or over another part. The chart's circle and names are inside `Chart`; the radius is that of T21. `MapLayout` needs at most 1280×720 |
| T37 | R12 | Open at 1280×720, make the window 1920×1080, wait two frames; count the drawings of `Chart` | At least one more drawing. The pointer finds a mark at its new place. The entries are the same |
| T38 | R12, `console_theme.md` | Read the theme, and type, variation, font and size of every node | The shared theme, and the table of `console_theme.md` R4 |

The checks of `tests/test_sources.gd` read every script and scene, so they cover those of
the map without a change.

### Splitting the work

1. **The entries:** `MapMarks`, the two ids, T1 to T17. Needs `signals.md` and `known_worlds.md` built: bearing, sector, distance as read, struck worlds.
2. **The chart:** `MapChart` with T18 to T22 and T26. Needs only `Ids.SECTORS`.
3. **The marks, the hover line and the legend:** the map's colors in `ConsolePalette`, `MapShapes`, `MapSample`, `StatusView.known_world_line`, and `galactic_map.gd` with nothing but `hover_text`; T23 to T25, T27 and T28. Needs 1 and 2.
4. **The view:** the scene, `MapCanvas` and the rest of `GalacticMap`; T29 to T38. Needs 3.

The button and the key on the play screen come after 4 (`main_screen.md`), and then the
manual's entry (`field_manual.md`).

### Stage 7 acceptance

| Line in `hub/roadmap.md`, Stage 7 | Tests |
|---|---|
| Every signal has a bearing; one for a known world; the replay and the balance check unchanged | `signals.md` |
| Eight sectors; the readout names the sector | `signals.md`, `main_screen.md`; the names on the chart: T20 |
| Worlds struck on first contact are recorded | `known_worlds.md`; that they are shown: T3 |
| The chart: rings, distances, lines, names, the point at four compass points and two distances | T18 to T21 |
| The markers: each its own shape, named in a legend | T23, T24, T29; quiet T4; returned T5; destroyed T6; struck T3; current signal T1, T7, T10; Hunter T12, T25 |
| A marker never shows more than the player has been told; the distance as last read | T4, T14 to T16 |
| The current signal is stretched, then sharp; natural and civilization alike | T10, T11, T15, T22 |
| Natural signals that were logged and left are not on the map | T9 |
| Hovering a marker shows its line; nothing can be done from the map | T27, T28, T34, T35 |
| The view fills the window, in the console theme | T36, T38 |
| Opened by the `Map` button and M; not over the game-over overlay | `main_screen.md` |
| Closed by its button, M and Escape | T31, T32; the way back: `main_screen.md` |
| Opening and closing change nothing, no random draw | T17, T34; from the play screen: `main_screen.md` |
| The Known Worlds panel stays as it is | T28; `main_screen.md` |
| The colors are named constants beside the palette | `console_theme.md` T1, T9 |
| The field manual explains the map | `field_manual.md` |
| Every earlier test still passes | the whole suite; tests that must follow are listed in `console_theme.md` and `main_screen.md` |

### For a person to look at

1. Can the marks be told apart at a glance, above all the triangle, the dart and the diamond?
2. Are the three stages plain for someone who does not tell red from green? The shape is the same for all three, and the hover line names the stage.
3. Is `STRUCK` dim enough to stay in the background and still easy to see?
4. Does the change from bar to diamond make a probe feel worth its price?
5. Do four rings and eight lines help, or are they in the way of the marks?
6. Is the hover line easy to find under the chart, or should it be beside the pointer?

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **How long is the stretched mark?** The roadmap says the reading's range error on each side. That error is rolled and can be 0, which would look verified, and its size together with the reading gives the true distance. Default: the range that the readout prints, 5 light-years to each side.
2. **The readout and the scope's rail.** As built today the readout also prints a nominal range, which is the exact distance, and the scope's rail places the signal by it, before anything is verified. The map does not show it. Whether those two keep it is for `signals.md`, `scope.md` and the owner. Default: the map follows its own rule whatever they do.
3. **What is drawn when the printed range is cut short,** or its high end is below its low end? Default: a bar of at least 20 pixels, from the low end outward, or from the rim inward. The hover line prints the numbers of the readout as they are, also `1–-2 ly`.
4. **Where is the hover line?** Default: in a fixed place under the chart. It covers no mark and never leaves the window.
5. **What if marks overlap?** Default: the nearest sharp mark, then the stretched one, and for equal distances the one on top. One line only; a list of all of them would be the alternative.
6. **Which shapes and sizes?** The owner gave none. Default: R7, tried in a drawing at 1280×720.
7. **Should a stage have a sign of its own besides the color?** Default: no, as the roadmap asks for a color. The hover line has the word.
8. **Should the legend list `emerging`,** which no world in play shows on the map? Default: yes, all three stages, as the order for this spec asks.
9. **Should the Hunter's line give its distance?** Default: no, only sector and turns left. The distance on the map is a picture of the countdown, not a reading.
10. **Is a world further than 100 light-years drawn on the rim?** A reading can be up to 108. Default: yes, with its number in the hover line.
11. **Does a repeated M, from the key held down, close the map?** Default: no.
