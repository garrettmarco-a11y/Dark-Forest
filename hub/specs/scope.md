# The scope

The animated oscilloscope at the top of the signal panel: the height of its
trace, its themes, how it moves and how it is drawn. It shows the modulation by
the **shape** of the trace and the Doppler phase by **colour**.

The scope is used in two ways: with its texts and its rail in a run, and as the
trace alone (**trace-only**, R13) on the title screen and in the field manual.
Where a rule does not name one of them, it holds for both.

Written from `reference/scope_widget.py` and `_refresh_scope` in
`reference/darkforest.py`. `hub/decisions.md` ("The scope and the frequency
analyzer") overrides the prototype. The trace-only scope and the example
signals (R14) are not in the prototype; they follow "The title screen, the field
manual and music" in the same file. Neither is the variation within a family
(R15), which follows "After the Stage 6 playtest".

Owned by other specs, and only referred to here:

- `signals.md`: the fields and ids of a signal, the readout, how a returning world's signal is made (R13).
- `hunters.md`, `anomalies.md`: when a Hunter or an anomaly is there.
- `analyzer.md`: the spectrum and the answers. The scope and the analyzer share no code and no seed.
- `main_screen.md`: where the scope sits, how large it is, and what a click on it does.
- `title_screen.md`, `field_manual.md`: where the trace-only scopes sit, how large they are, which shape each shows and when.

## What the player sees and does

In a run: a dark panel with a moving line on it. Above the line is a label for the Doppler
phase, below it a rail from `NEAR` to `FAR` with a marker at the signal's
distance:

```
            ◀◀ BLUE SHIFT · APPROACHING
   ┌──┐    ┌──┐    ┌──┐    ┌──┐    ┌──┐
   │  │    │  │    │  │    │  │    │  │
 ──┘  └────┘  └────┘  └────┘  └────┘  └──
  ─────────────────●────────────────────────
  NEAR           ~42 ly                  FAR
```

- **The shape tells the modulation.** The field manual teaches the six shapes, and the analyzer's verdicts confirm them in play:

| Signal type | Shape |
|---|---|
| `NATURAL` | jagged noise over a slow swell |
| `SIMPLE` | even square pulses |
| `COMPLEX` | a wave that swells and fades |
| `MATHEMATICAL` | flat steps at eight different levels |
| `BROADCAST` | a fast wave under one slow, wide envelope |
| `REPEATING_ECHO` | one burst that dies away (not seen in play, but shown on the title screen and in the field manual, R8) |

- **Two signals of one shape do not look the same.** Each has its own frequency, amplitude and phase: its waves, pulses or steps are closer or wider, higher or lower, and begin elsewhere. The same signal always looks the same, and so does a known world that comes back.
- **The colour, the background, the label and the movement tell the Doppler phase.** A Hunter is red, with its own label.
- During an anomaly the scope is on standby.
- **On the title screen and in the field manual** the same scope shows the trace alone: no label, no rail, no marker and no text. The title screen shows the six shapes one after another, the field manual all six at once, both in the neutral colours. The names of the shapes in the manual are written by the manual, beside the scope and not on it.

The scope has no buttons and no tooltip, and it never says which modulation it
shows. A `ScopeView` does nothing with the mouse by itself; the play screen makes
its own scope clickable (`main_screen.md` R17).

## Rules

### R1. Conventions

- "Height" is the trace's value at one point: -1 is the bottom of its range, 0 the middle, 1 the top.
- "Position" `p` is 0 at the left edge of the scope and 1 at the right.
- "Time" `t` is the scroll value of R6, not seconds. It can be negative.
- "Seed" `s` is an integer from R5. It is used as a plain number; nothing is generated from it.
- All angles are in radians. All arithmetic is in GDScript `float` (64 bits), except where a rule says integer.
- The functions of R2 to R8 and R15 are static functions in `scripts/ui/scope_trace.gd` (`class_name ScopeTrace`). They draw nothing, keep nothing between calls, change nothing they are given and take no random generator.
- `example_signal` (R14) is a static function in the same file, and the same holds for it, except that it makes a new object and returns it.

Suggested signatures. (`seed` is a built-in GDScript function, so the parameter
is `seed_value`.)

| Function | Returns | Rule |
|---|---|---|
| `height(signal_type, phase, seed_value, position, time, frequency := 1.0, amplitude := 1.0, shift := 0.0)` | float, -1 to 1 | R2 to R4 |
| `variation_for(signal_data)` | `{frequency, amplitude, shift}`, three floats | R15 |
| `seed_for(signal_data)` | int | R5 |
| `theme(phase, is_hunter)` | `{trace_color, wash, label, scroll_speed}` | R7 |
| `is_standby(signal_data)` | bool | R8 |
| `theme_for(signal_data)` | as `theme` | R8 |
| `marker_color(distance)`, `marker_fraction(distance)` | Color, float 0 to 1 | R11 |
| `example_signal(signal_type, phase)` | `SignalData`, new each time | R14 |

### R2. Two helpers

**Remainders.** Red shift runs time backwards, so the values below are often
negative. The prototype's `%` in Python always gives a remainder from 0 up to
the divisor. GDScript's `%` and `fmod` do not: `-3 % 8` is -3 and
`fmod(-0.05, 0.14)` is -0.05. Use:

- `fposmod(a, b)` for floats: `fposmod(-0.05, 0.14)` is 0.09.
- `posmod(a, b)` for integers: `posmod(-3, 8)` is 5.

**`int()` cuts toward zero** in both languages: `int(-0.48)` is 0 and
`int(-19.2)` is -19. Where a formula says `int`, use `int`, not `floor`. The
noise formula is the only one that uses `floor`.

**The Doppler factor** `f`, by phase:

| Phase | `f` |
|---|---|
| `BLUE_SHIFT` | 1.22 |
| `RED_SHIFT` | 0.78 |
| `NEUTRAL`, or an unknown id | 1.0 |
| `ANOMALOUS` | 1.0 + 0.35 × sin(2.7 × t + s) |

(Source: `_wave_y`.)

### R3. Noise

(Source: `_noise`.)

```
n = sin(q × 12.9898 + s × 0.13 + t × 3.1) × 43758.5453
noise(q, s, t) = (n − floor(n)) × 2 − 1
```

From -1 up to but not including 1. Only `NATURAL` uses it, with `q = p × 80`. It
is the same each time for the same values.

### R4. The height

(Source: `_wave_y`.)

With `x = p × TAU + t`, and with the three factors of R15: the frequency `v`, the
amplitude `a` and the shift `w`. **The height is `a` × the value of this table.**
A clamp comes before `a` is multiplied in.

| Signal type | Value | Clamped |
|---|---|---|
| `NATURAL` | 0.35 × sin(x × 3.1 × f × v + s + w × TAU) + 0.25 × sin(x × 7.7 × v + s × 0.5) + 0.45 × noise(p × 80, s, t) | to -1…1 |
| `SIMPLE` | with P = 0.14 ÷ v: 0.85 if `fposmod(p + t × 0.15 + w × P, P)` < P × 0.45, otherwise -0.85 | no |
| `COMPLEX` | sin(x × 5.5 × f × v + s × 0.1) × (0.55 + 0.45 × sin(x × 1.2 + t × 0.8 + w × TAU)) | no |
| `MATHEMATICAL` | `LEVELS[posmod(int((p + t × 0.08) × 8 × v + 8 × w) + s, 8)]` | no |
| `BROADCAST` | sin(x × 9.0 × f × v + s) × (0.35 + 0.65 × abs(sin((p + t × 0.12 + w) × PI))) | no |
| `REPEATING_ECHO` | c × exp(−(p − 0.35)² × 40) + c × Σ aₖ × exp(−(p − oₖ)² × 55), with c = sin(x × 4.0 × v + s + w × TAU) | to -1…1 |
| none (`&""`) or an unknown id | 0.0 | no |

`LEVELS` = 0.2, 0.55, -0.3, 0.75, -0.65, 0.4, -0.15, 0.9.
The three echoes (oₖ, aₖ) are (0.22, 0.5), (0.38, 0.28), (0.52, 0.14).

Those marked "no" cannot leave -1 to 1, so they need no clamp. As `a` is never
above 1, no height leaves -1 to 1.

**With v = 1, a = 1 and w = 0**, the defaults of `height`, these are exactly the
prototype's formulas. These three are called the **neutral factors**.

**What uses the Doppler factor:** the first term of `NATURAL`, and the fast
wave of `COMPLEX` and of `BROADCAST`. `SIMPLE`, `MATHEMATICAL` and
`REPEATING_ECHO` have the same shape in every phase. What the factors of R15 do is
in the tables there.

**What uses the seed:** all but `SIMPLE`, whose pulses are the same for every
signal; and the slow swell of `COMPLEX` and the envelope of `BROADCAST` do not
use it either. In `MATHEMATICAL` it only chooses where in the list of levels the
trace begins, so only its remainder by 8 counts.

Worked example: `COMPLEX`, `NEUTRAL`, seed 1141, p = 0.2, t = 0, neutral factors.
x = 1.256637; sin(6.911504 + 114.1) = 0.998189; the swell is
0.55 + 0.45 × sin(1.507964) = 0.999112; the height is their product, 0.997303.
This is case A of T1. An example with factors of its own is in R15.

### R5. The seed

The seed sets where the waves of a trace begin and what its noise is, and keeps
them the same at every redraw. In integer arithmetic:

```
seed = ((distance − 1)
      + 800
      + 1700 × source_index
      + 8500 × phase_index) & 0xFFFF
```

| Index | `phase_index` | `source_index` |
|---|---|---|
| 0 | `BLUE_SHIFT` | `HABITABLE_PLANET` |
| 1 | `RED_SHIFT` | `GAS_GIANT` |
| 2 | `NEUTRAL` | `NEUTRON_STAR` |
| 3 | `ANOMALOUS` | `ROGUE_PLANET` |
| 4 | | `BINARY_SYSTEM` |
| 5 | | `EMPTY_SPACE` |
| 6 | | `NEAR_SYSTEM` |
| 7 | | `SUBSPACE_ANOMALY` |

An id not in the table counts as 0.

- **Range:** 800 to 24699 for an ordinary signal or a Hunter, a different seed for each of the 1,500 combinations of the three values. Never outside 0 to 65535 for any input.
- **Worked example:** distance 42, source `NEUTRON_STAR` (2), phase `RED_SHIFT` (1): 41 + 800 + 1700 × 2 + 8500 × 1 = **12741**.
- **Inputs:** only values the readout already shows the player. The modulation, the traits, the threat level and whether the signal is a threat are left out, so the trace cannot hint at them other than by its shape.
- **The range error is not in it, and neither is the confidence.** Both are rolled anew when a known world returns (`signals.md` R13), and the world would then not be recognised. Until Stage 6b the seed had 100 × (range error + 8) in place of the 800. The 800 is what a range error of 0 gave, so the example signals (R14) keep their seeds.
- Two signals alike in all three values have the same seed. If their modulation is the same too, their traces are the same. That is harmless.
- **It is worked out from the signal's fields each time.** None of them changes while a signal is on the scope, so it is the same at each redraw. A Hunter is one object for as long as it stays (`hunters.md` R6), so its seed is the same every turn.
- It never uses `hash`, an object's id, the turn number, the clock or a random draw.

(Differs from `_refresh_scope`, which uses Python's `hash` of the signature. See
`hub/decisions.md`, "Corrections to the prototype".)

### R6. Scroll

The prototype adds a step to `t` on every 33 ms tick. Here the step becomes a
speed: step ÷ 0.033, per second.

| Phase | Prototype's step | Speed per second | Hunter's speed (× 1.35) |
|---|---|---|---|
| `BLUE_SHIFT` | 0.032 | 0.969697 | 1.309091 |
| `RED_SHIFT` | -0.028 | -0.848485 | -1.145455 |
| `NEUTRAL`, or an unknown id | 0.018 | 0.545455 | 0.736364 |
| `ANOMALOUS` | 0.022, wobbling | 0.666667 | 0.9 |
| standby | none | 0 | – |

`ANOMALOUS` uses the middle of the prototype's wobble and leaves the wobble out,
since it is not seen in play (R8).

**Direction.** `p` and `t` are added together in every formula. So as `t` grows,
the trace moves **left**: blue shift and neutral move left, red shift moves
right. The prototype's opening comment says the opposite. The formula wins, and
it agrees with the labels, whose arrows point left for blue and right for red.
(In `REPEATING_ECHO` the wave moves but the burst stays where it is. The noise
of `NATURAL` flickers and does not move.) The factors of R15 do not change the
speed: they stretch the pattern, and `t` moves it as before.

**Timing.** (Source: `_on_tick`.)

1. `t` starts at 0 when the scope is created.
2. On each frame while the animation runs (R12), add the frame's length in seconds to a counter.
3. When the counter is 0.033 or more, add speed × counter to `t`, set the counter to 0, and redraw. Never more than once a frame.

So `t` advances by the same amount per second at any frame rate. The scope is
redrawn about 30 times a second as in the prototype, which matters because the
noise of `NATURAL` changes completely with each redraw: at 144 a second it would
blur into a band.

`t` is not reset by a redraw, a new signal, standby or New Game, as in the
prototype. When the signal changes, `t` goes on from where it is at the new
speed. All of this holds for a trace-only scope too: when one example signal
replaces another, `t` goes on. Each scope has its own `t` and its own counter.

### R7. Themes

(Source: `_doppler_theme`.) Colours are red, green, blue, 0 to 255.

| Theme | Trace colour | Wash | Label | Scroll speed |
|---|---|---|---|---|
| `BLUE_SHIFT` | 80, 160, 255 | 8, 18, 42 | `◀◀ BLUE SHIFT · APPROACHING` | 0.969697 |
| `RED_SHIFT` | 255, 100, 70 | 42, 12, 8 | `RED SHIFT · RECEEDING ▶▶` | -0.848485 |
| `NEUTRAL` | 170, 170, 180 | 16, 16, 22 | `— NEUTRAL DOPPLER —` | 0.545455 |
| `ANOMALOUS` | 190, 110, 255 | 28, 10, 38 | `▲ ANOMALOUS DOPPLER ▲` | 0.666667 |
| Hunter alert | 255, 70, 70 | 40, 8, 12 | `◀◀ HOSTILE TRACK` | its phase's speed × 1.35 |
| Standby | 160, 160, 170 | 12, 12, 18 | `— STANDBY —` | 0 |

- `theme(phase, false)` gives the first four rows. An unknown phase gives `NEUTRAL`. No phase (`&""`) gives standby, and so does `theme(&"", true)`.
- `theme(phase, true)` gives the Hunter's row, with the speed from the phase.
- **The theme never takes the modulation.** It is not a parameter, and no colour on the scope depends on it.
- `RECEEDING` is spelled as in the prototype (Open question 1).
- The label is drawn in the trace colour. The prototype's table also holds a fourth colour for each label, which it never uses; leave it out.

### R8. What is on the scope

(Source: `_refresh_scope`, `set_signal`, `clear`.)

Decided from the signal on the scope now (`current_signal`) and nothing else, in
this order:

1. **No signal:** standby.
2. **A Hunter** (`is_hunter`): the Hunter alert, with the trace shape of the Hunter's own modulation and the Doppler factor of its own phase.
3. **An anomaly** (`is_event`): standby.
4. **Any other signal:** the theme of its phase, and the shape of its modulation.

On an anomaly's turn on which a Hunter arrives, the Hunter is the signal on the
scope (`hunters.md` R4), so the Hunter is shown although the anomaly's choice is
waiting. Do not look at the waiting anomaly to decide.

**Standby** has no trace. The text `Awaiting signal…` stands in its place, and
the rail has no marker and no distance (R11).

**What does not occur in play now:** the `ANOMALOUS` phase and the
`REPEATING_ECHO` type belong to anomalies only, and those show standby. The
functions still give the theme and the shape, and tests cover them.
`REPEATING_ECHO` is nevertheless seen by the player: the title screen and the
field manual show it as an example signal (R14), which is not an anomaly and so
has a trace by point 4. The `ANOMALOUS` phase is shown on no scope.

**With `trace_only`** the same four points decide, in the same order. Standby
then has neither a trace nor `Awaiting signal…` (R13).

A failed-strike choice, intel, or the analyzer's verdict changes nothing on the
scope. A verified modulation is not written on it either.

### R9. Layout

The view is a `Control` in `scripts/ui/scope_view.gd`. Everything is drawn
inside its own rectangle, `w` wide and `h` high, in pixels, with clipping on. It
works at every height from 100 up and every width from 300 up. `main_screen.md`
sets the size.

| Part | Place |
|---|---|
| Label | y from 4 to 22, x from 8 to w − 8, centred; font size 12 |
| Trace area | y from 24 to h − 32, x from 0 to w |
| Middle of the trace | y = (24 + h − 32) ÷ 2 |
| Reach of the trace, up and down | 0.45 × the height of the trace area |
| Rail line | y = h − 24, x from 24 to w − 24 |
| Rail texts | y from h − 17 to h − 1; font size 11 |

| h | Trace area | Middle | Reach |
|---|---|---|---|
| 100 | 24 to 68 | 46 | 19.8 |
| 130 | 24 to 98 | 61 | 33.3 |
| 160 | 24 to 128 | 76 | 46.8 |
| 300 | 24 to 268 | 146 | 109.8 |

Only the trace area grows with the scope. The texts and the rail keep their size
and stay at the top and bottom edges.

The font is the one the rest of the screen uses, Godot's default. In Godot 4.8
it is 17 high at size 12 and 16 at size 11, and the longest label is 186 wide.
Text is placed by its baseline, which is the top of its box plus
`font.get_ascent(size)`.

A static function `layout(size: Vector2, distance: int)` in the view returns
these places, so that tests can read them without drawing.

**With `trace_only`** the trace area is the whole view, since there is no label
and no rail to leave room for:

| Part | Place |
|---|---|
| Trace area | y from 0 to h, x from 0 to w |
| Middle of the trace | y = h ÷ 2 |
| Reach of the trace, up and down | 0.45 × h |

| h | Trace area | Middle | Reach |
|---|---|---|---|
| 100 | 0 to 100 | 50 | 45 |
| 130 | 0 to 130 | 65 | 58.5 |
| 160 | 0 to 160 | 80 | 72 |
| 300 | 0 to 300 | 150 | 135 |
| 720 | 0 to 720 | 360 | 324 |

The trace stays 0.05 × h away from the top and the bottom, at least 5 pixels,
so the glow, 2 pixels to each side, is always inside. The smallest size is
300×100, as for the ordinary scope.

`layout` gets a third parameter for this: `layout(size: Vector2, distance: int,
trace_only: bool = false)`.

- Without it, or with false, it returns exactly what it returns now. Present calls stay as they are.
- With true it returns only `trace_area`, `trace_middle` and `trace_reach`. The places of the label, the rail and the marker are left out, because those parts do not exist. The distance is not used.

### R10. Drawing

(Source: `paintEvent`, `_draw_grid`, `_draw_doppler_banner`, `_draw_trace`.)

In this order, later parts over earlier ones:

1. **Wash:** the whole rectangle, a straight vertical gradient from the theme's wash at the top to (5, 5, 8) at the bottom.
2. **Grid,** colour (35, 38, 52), 1 pixel: vertical lines at x = 0, 40, 80 and so on, below w, over the height of the trace area; and five horizontal lines across the full width, at 0, ¼, ½, ¾ and all of the trace area's height.
3. **Label,** in the trace colour.
4. **Trace,** or on standby `Awaiting signal…` centred in the trace area, font size 14, colour (100, 100, 110).
5. **Rail** (R11).
6. **Border:** 1 pixel, (58, 58, 80), just inside the edge.

**With `trace_only`** draw 1, 2, 4 and 6 in this order, and leave out 3 and 5. On
standby leave out 4 as well: only the wash, the grid and the border are drawn.
The grid follows the trace area as always, so its vertical lines run the full
height and its five horizontal lines stand at 0, ¼, ½, ¾ and all of h. The
border covers the first and the last of them.

**The trace.** Take points at x = 0, step, 2 × step and so on below w, and a last
one at x = w. The step is the larger of 2 and w ÷ 400 rounded down. For each
point the position is x ÷ w, and y = middle − height × reach: positive heights go
**up**. Join neighbouring points with straight lines, twice:

1. the glow: 4 pixels wide, the trace colour at opacity 60 of 255;
2. the line: 2 pixels wide, the trace colour, on top.

Draw both smoothed, one `draw_line` per pair of points. In a trial,
`draw_polyline` with smoothing left gaps in the steep parts of `NATURAL`.

### R11. The range rail

(Source: `_draw_range_rail`, `set_signal`.)

- The line: 1 pixel, (60, 62, 78).
- `NEAR` at the left end and `FAR` at the right end of the row below it, in (160, 162, 175). They are always shown.
- **Marker:** a filled circle of radius 5 on the line, at x = 24 + `marker_fraction` × (w − 48), where `marker_fraction` = distance ÷ 100 as a float, held to 0…1.
- **Distance:** `~{distance} ly`, for example `~42 ly`, centred in the same row as `NEAR` and `FAR`, in the trace colour. It is the signal's own `distance`, the readout's nominal range.

| Distance | Marker colour |
|---|---|
| below 30 | 255, 80, 80 |
| 30 to 69 | 255, 170, 80 |
| 70 and more | 90, 210, 120 |

On standby there is no marker and no distance, only the line, `NEAR` and `FAR`.

**With `trace_only`** nothing of this rule is drawn, whatever the signal: no
line, no `NEAR` or `FAR`, no marker and no distance.

The marker is the one thing on the scope whose colour does not come from the
theme. It depends on the distance alone. **Nothing on the scope depends on the
modulation except the shape of the trace.**

### R12. When it moves

(Source: `_on_tick`, `set_animation_enabled`.)

- The animation runs while a signal is shown, the game is not over and the scope is visible. It also runs while a failed-strike choice waits.
- On standby `t` stands still and nothing is redrawn frame by frame.
- **When the game is over** `t` stops. The last trace stays on the scope, frozen. New Game starts it again.
- The screen gives the scope the signal and whether the game is over at each redraw. A new signal shows at once, without waiting for the next step. Giving it the same signal again changes nothing the player can see: no jump and no restart.
- The scope only reads. It changes no field of the game, writes no log line, and uses none of the game's random draws and no random function of Godot's.
- **A trace-only scope moves by the same rules.** The title screen and the field manual have no run to report on: they always give "not over", also when the manual is opened over a run that has ended.
- **When one shape is replaced by another,** the new one is there at once at the present `t`, as for any new signal. There is no fade and no restart.

### R13. The scope without text

`ScopeView` has a property `trace_only: bool`, **false by default**. With false
the scope is exactly the one of R1 to R12.

With true:

| Part | Trace-only | Rule |
|---|---|---|
| Wash, grid, trace, border | drawn | R10 |
| Doppler label, rail, `NEAR`, `FAR`, marker, distance, `Awaiting signal…` | never drawn | R10, R11 |
| Trace area | the whole view | R9 |
| `texts()` | always an empty list | |
| `marker()` | always an empty dictionary | |
| `trace_points()` | as always, in the larger trace area; none on standby | R10 |
| Shape, seed, the three factors, colours, scroll, speed, when it moves | the same | R4 to R8, R12, R15 |
| Smallest size, clipping, nothing done with the mouse, no tooltip | the same | R9 |

- "Always" covers every signal, a Hunter, an anomaly, no signal, and a game that is over.
- A Hunter would be shown in its red theme, without `◀◀ HOSTILE TRACK`. Neither of the two screens shows one.
- **It may be set at any time.** Setting it redraws the scope and changes nothing else: the signal, `t` and the counter of R6 stay as they are. Setting it back to false gives the ordinary scope again.
- **It does not decide whether a trace is varied.** That comes from the signal alone (R15): a trace-only scope given a real signal shows it varied, and an ordinary scope given an example shows it unvaried.
- **It is one view with a switch, not a second view.** The trace is worked out by the same code, so the title screen and the field manual cannot show another shape than the game does.
- The scope carries no name for the shape it shows. On the title screen the shapes are therefore shown and not explained; in the field manual the text beside each scope explains it. (`hub/decisions.md`, "The title screen, the field manual and music".)

### R14. Example signals

`ScopeTrace.example_signal(signal_type: StringName, phase: StringName) -> SignalData`
makes a signal to show on a scope outside a run. Its fields:

| Field | Value |
|---|---|
| `signal_type`, `phase` | as given |
| `distance` | 50 |
| `range_error` | 0 |
| `source` | `NEUTRON_STAR` |
| `is_hunter`, `is_event` | false |
| `is_civilization`, `is_threat`, `is_powerful` | false |
| `threat_level`, `stage` | 0 |
| `traits` | empty |
| `confidence`, `anomaly_type` | `&""` |

All but the first four rows are what `SignalData.new()` gives, so the function
sets only `signal_type`, `phase`, `distance`, `range_error` and `source`. The
source is one that never holds a civilization (`signals.md` R6), so
`is_civilization` is right for all six types.

- **It is of a class of its own.** The function makes a `ScopeTrace.ExampleSignal`, an inner class of `scope_trace.gd` that extends `SignalData` and adds nothing: no field and no method. It is there because an example has the fields of a possible real signal, one 50 light years away at a neutron star, and must still be told apart from it.
- **It is not varied.** `variation_for` (R15) gives every `ExampleSignal` the neutral factors. So the title screen and the field manual look exactly as before Stage 6b, and neither of them, nor `SignalData`, nor any rule needs a change for it.
- **A new object each time.** Two calls share nothing, and nothing is kept.
- **No chance, and no run.** It reads no game state. The signal is given to a scope and to nothing else: never to the rules, the archive or the state.
- The ids are not checked. One the scope does not know behaves as in edge case 3.

**The seed** by R5 is 49 + 800 + 1700 × 2 + 8500 × `phase_index`. The type is
not in it, so all six types have the same seed in one phase:

| Phase | Seed |
|---|---|
| `BLUE_SHIFT` | 4249 |
| `RED_SHIFT` | 12749 |
| `NEUTRAL` | **21249** |
| `ANOMALOUS` | 29749 |

The title screen and the field manual use `NEUTRAL` only.

**Each shape is typical of its kind with this seed.** Worked out with the formula
of R4 at 401 positions, for seed 21249 in `NEUTRAL`, at every step of 0.018 in
`t` from 0 to 54, which is 99 seconds:

| Signal type | What is on the scope at every one of these times |
|---|---|
| `NATURAL` | jagged: the trace crosses the middle at least 81 times |
| `SIMPLE` | even pulses between 0.85 and -0.85, with 14 or 15 edges |
| `COMPLEX` | 11 crossings of the middle; the swell always reaches at least 0.97 somewhere |
| `MATHEMATICAL` | all eight levels, from -0.65 to 0.9 (at `t` = 0, from the left: 0.55, -0.3, 0.75, -0.65, 0.4, -0.15, 0.9, 0.2) |
| `BROADCAST` | 18 crossings of the middle; the envelope always reaches at least 0.99 somewhere |
| `REPEATING_ECHO` | the burst reaches both 1 and -1, and right of position 0.8 the trace is flat, within 0.003 of 0 |

### R15. The variation within a family

(New. Source: `hub/decisions.md`, "After the Stage 6 playtest". Not in the
prototype.)

`ScopeTrace.variation_for(signal_data) -> Dictionary` gives the three factors that
the trace of this signal has in R4. The view works them out where it works out the
seed, and gives them to `height`.

**1. Three shares.** With d = distance − 1 and i = the `source_index` of R5, in
integer arithmetic:

```
frequency_share = posmod(37 × d + 20 × i, 100)
amplitude_share = posmod(41 × d + 40 × i, 100)
shift_share     = posmod(71 × d + 60 × i, 100)
```

Each is a whole number from 0 to 99. The multipliers are chosen so that signals at
neighbouring distances are far apart.

**2. The factors.**

```
frequency v = low + (high − low) × frequency_share ÷ 99
amplitude a = 0.70 + 0.30 × amplitude_share ÷ 99
shift     w = shift_share ÷ 100
```

The limits `low` and `high` belong to the family. Both ends are reached. The
amplitude is from 0.70 to 1, and the shift from 0 up to 0.99, for every family.

| Signal type | low | high | Seen across the scope, over all signals and the three phases of play |
|---|---|---|---|
| `NATURAL` | 0.75 | 1.25 | 1.8 to 4.7 waves of the slow swell, 5.8 to 9.6 of the faster one, under the noise |
| `SIMPLE` | 0.75 | 1.25 | 5.4 to 8.9 pulses |
| `COMPLEX` | 0.75 | 0.89 | **3.2 to 6.0** waves |
| `MATHEMATICAL` | 1.00 | 1.40 | 8 to 11.2 steps, so all eight levels are always there |
| `BROADCAST` | 1.07 | 1.30 | **7.5 to 14.3** waves |
| `REPEATING_ECHO` | 0.75 | 1.25 | 3 to 5 waves, most of them hidden by the burst's edges (never varied in play) |

A type the function does not know gets the neutral factors; its trace is flat
anyway.

**3. What each factor does.**

| Signal type | Frequency `v` | Shift `w` | Amplitude `a` |
|---|---|---|---|
| `NATURAL` | both waves under the noise are closer or wider; the noise is as dense as ever | moves the slow swell by up to one wave | the whole trace, noise included, is lower |
| `SIMPLE` | the pulses are narrower or wider; high and low keep their shares of 45% and 55% | moves the pulses by up to one pulse | the pulses are lower: 0.595 to 0.85 |
| `COMPLEX` | the fast wave is closer or wider; the swell keeps its length | moves the swell, so the trace is thin elsewhere | the whole trace is lower |
| `MATHEMATICAL` | the steps are narrower or wider | begins up to eight steps later in the list | the levels lie closer together; their order and proportions stay |
| `BROADCAST` | the fast wave is closer or wider; the envelope keeps its length | moves the envelope, so the trace is widest elsewhere | the whole trace is lower |
| `REPEATING_ECHO` | the wave in the burst is closer or wider; the burst keeps its place and width | moves the wave in the burst | the burst is lower |

`SIMPLE` uses neither the seed nor the Doppler factor. All its variety comes from
here.

**4. Where it comes from.**

- **Only the distance and the source** make the shares. The Doppler phase works through `f` and the seed. The readout shows the player all three.
- **The modulation only picks the row of limits.** The shares are the same whatever it is, so the factors say no more about it than the shape does.
- Never used: the traits, the threat level, `is_threat`, `is_powerful`, `is_civilization`, `is_hunter`, `known_world`, the range error, the confidence, the turn, the clock, `t`, `hash`, an object's id or a random draw. So the game plays the same.
- **They are worked out from the signal each time** and are the same at each redraw. A Hunter is varied like any signal and keeps its trace over all its turns.
- **A known world that returns looks as it did when it was first seen.** `signals.md` R13 keeps its distance, source, phase and modulation, and nothing else enters the factors or the seed. So the same trace comes back, its noise and its beginning included; only the scroll value `t` is another. A stage gained changes nothing.
- **An example signal (R14) gets the neutral factors.** The function asks `signal_data is ExampleSignal`, and does not compare fields.
- It is asked only for a signal with a trace. On standby (R8) there is no trace and the view does not call it.

**5. The families stay distinct.** Take the heights of a trace at the 401 positions
i ÷ 400, at one time, and from them four **features**:

| Feature | What it is |
|---|---|
| **levels** | how many different heights there are, each rounded to 4 decimals |
| **turns** | how often the trace changes between rising and falling. Neighbours less than 1e-9 apart are passed over |
| **crossings** | how often a height of 0 or more is followed by one below 0, or the other way round |
| **tail** | the largest distance from 0 at positions 0.8 and above ÷ the largest anywhere |

A trace is told by the first of these that fits:

1. levels at most 2: `SIMPLE`;
2. levels at most 8: `MATHEMATICAL`;
3. turns at least 100: `NATURAL`;
4. tail below 0.03: `REPEATING_ECHO`;
5. crossings at most 13: `COMPLEX`; 14 or more: `BROADCAST`.

This holds for every signal in every phase of play. Measured in Godot 4.8 with all
distances from 1 to 100, the five sources and the three phases of play, at 9 times
each from -200 to 200, which is 13,500 traces of each family:

| Signal type | Levels | Turns | Crossings | Tail | Largest height |
|---|---|---|---|---|---|
| `NATURAL` | 378 to 401 | **236** to 298 | 82 to 163 | 0.595 to 1 | 0.595 to 1 |
| `SIMPLE` | **2** | 9 to 17 | 10 to 18 | 1 | 0.595 to 0.85 |
| `COMPLEX` | 363 to 401 | 6 to 12 | 6 to **12** | 0.112 to 1 | 0.651 to 1 |
| `MATHEMATICAL` | **8** | 6 to 11 | 5 to 10 | 0.222 to 1 | 0.63 to 0.9 |
| `BROADCAST` | 375 to 401 | 15 to 29 | **15** to 29 | 0.470 to 1 | 0.696 to 1 |
| `REPEATING_ECHO` | 258 to 301 | 6 to 11 | 6 to 10 | 0.0003 to **0.0022** | 0.7 to 1 |

The **distinctness** of two families is the gap in the feature that parts them,
between any trace of the one and any of the other, whatever their distances,
sources, phases and times:

| Pair | Feature | Least gap |
|---|---|---|
| `SIMPLE` and `MATHEMATICAL` | levels | 2 against 8 |
| `SIMPLE` and each of the other four | levels | 2 against 258 or more |
| `MATHEMATICAL` and each of the other four | levels | 8 against 258 or more |
| `NATURAL` and `COMPLEX` | turns | 236 against 12 |
| `NATURAL` and `BROADCAST` | turns | 236 against 29 |
| `NATURAL` and `REPEATING_ECHO` | turns | 236 against 11 |
| `REPEATING_ECHO` and `COMPLEX` | tail | 0.0022 against 0.112 |
| `REPEATING_ECHO` and `BROADCAST` | tail | 0.0022 against 0.470 |
| `COMPLEX` and `BROADCAST` | crossings | **12 against 15** |

**`COMPLEX` and `BROADCAST` set the limits.** The Doppler factor is multiplied with
`v`, so what counts is the product: at most 1.22 × 0.89 = 1.0858 for `COMPLEX`, and
at least 0.78 × 1.07 = 0.8346 for `BROADCAST`.

- The closest `COMPLEX` has 5.5 × 1.0858 = 5.97 waves, and the widest `BROADCAST` 9 × 0.8346 = 7.51. A wave crosses the middle twice, and neither envelope reaches 0, so that is at most 12 crossings against at least 15, at every time.
- Within one phase the gap is wider: `BROADCAST` has at least 9 × 1.07 ÷ (5.5 × 0.89) = 1.97 times the waves of `COMPLEX`.
- Without the variation it was 6.71 waves in blue shift against 7.02 in red. So in play the two are now further apart than before. One range around 1 for both would make them overlap from ±2.3% on; that is why their ranges lie on two sides of 1.
- The envelopes still differ as before: `COMPLEX` thins to a tenth of its greatest width, `BROADCAST` never to less than about a third.

`ANOMALOUS` is not covered: its factor swings from 0.65 to 1.35, and it is on no
scope.

**6. It can be read at every size.** On the play screen at 1280×720 the scope is
249 high (`main_screen.md`, Sizes), so the reach (R9) is 86.85 pixels. With the
lowest amplitude the pulses of `SIMPLE` are 103 pixels from top to bottom, and the
smallest step between two neighbouring levels of `MATHEMATICAL` is 21. On a scope
100 high, the smallest there is, these are 23.6 and 4.9 pixels; the line is 2.

**7. The variation can be seen.** The **difference** of two traces is the mean of
the distance between their heights at the 101 positions i ÷ 100, at the same time.
For signals alike but for their distance or source, the least over the three
phases and the times 0, 0.3, 2, 10, -7.3 and -40:

| Signal type | 42 ly and 43 ly, both habitable planet | habitable planet and gas giant, both 42 ly | habitable planet 20 ly, neutron star 80 ly |
|---|---|---|---|
| `NATURAL` | 0.346 | 0.290 | 0.341 |
| `SIMPLE` | 0.694 | 0.617 | 0.741 |
| `COMPLEX` | 0.314 | 0.284 | 0.226 |
| `MATHEMATICAL` | 0.272 | 0.453 | 0.495 |
| `BROADCAST` | 0.499 | 0.370 | 0.457 |

So it is at least **0.2** for each of the five families of play. Between any two
sources at one distance, and between neighbouring distances of one source, at least
one of the three shares is 40 or more apart. (The shift goes round: 99 and 0 are 1
apart.) No two of the 500 combinations of distance and source have the same three
shares. Some lie close: in about 1% of all pairs no share is 15 or more apart. Such two
look much alike, but for where the waves begin, and are unlikely to follow each
other.

**Worked example:** distance 42, `NEUTRON_STAR`, so d = 41 and i = 2. The shares
are 1557, 1761 and 3031 by 100: 57, 61 and 31. For `COMPLEX`
v = 0.75 + 0.14 × 57 ÷ 99 = **0.830606**, a = 0.70 + 0.30 × 61 ÷ 99 =
**0.884848**, w = **0.31**. In red shift the product with `f` is 0.647873, which
gives 3.6 waves.

**Worked height:** `COMPLEX`, `NEUTRAL`, distance 42, `HABITABLE_PLANET`, p = 0.2,
t = 0. The seed is 41 + 800 + 0 + 17000 = 17841. The shares are 17, 81 and 11, so
v = 0.774040, a = 0.945455, w = 0.11. x = 1.256637; the wave is
sin(1.256637 × 5.5 × 0.774040 + 1784.1) = -0.951486; the swell is
0.55 + 0.45 × sin(1.507964 + 0.691150) = 0.914058; the height is their product × a,
**-0.822274**. This is case G of T30.

## Numbers

None of these is a balance number: no rule of the game reads them. So they live
beside the code that uses them, not in `balance.gd`.

In `scripts/ui/scope_trace.gd`:

| Name | Value | Rule |
|---|---|---|
| `FREQ_BLUE_SHIFT`, `FREQ_RED_SHIFT`, `FREQ_NEUTRAL` | 1.22, 0.78, 1.0 | R2 |
| `FREQ_ANOMALOUS_SWING`, `FREQ_ANOMALOUS_RATE` | 0.35, 2.7 | R2 |
| `NOISE_POSITION`, `NOISE_SEED`, `NOISE_TIME`, `NOISE_SCALE` | 12.9898, 0.13, 3.1, 43758.5453 | R3 |
| `NATURAL_SLOW_AMP`, `NATURAL_SLOW_FREQ` | 0.35, 3.1 | R4 |
| `NATURAL_FAST_AMP`, `NATURAL_FAST_FREQ`, `NATURAL_FAST_SEED` | 0.25, 7.7, 0.5 | R4 |
| `NATURAL_NOISE_AMP`, `NATURAL_NOISE_DENSITY` | 0.45, 80 | R4 |
| `SIMPLE_LEVEL`, `SIMPLE_PERIOD`, `SIMPLE_DUTY`, `SIMPLE_DRIFT` | 0.85, 0.14, 0.45, 0.15 | R4 |
| `COMPLEX_FREQ`, `COMPLEX_SEED` | 5.5, 0.1 | R4 |
| `COMPLEX_SWELL_BASE`, `COMPLEX_SWELL_AMP`, `COMPLEX_SWELL_FREQ`, `COMPLEX_SWELL_TIME` | 0.55, 0.45, 1.2, 0.8 | R4 |
| `MATHEMATICAL_LEVELS`, `MATHEMATICAL_DRIFT` | the eight levels of R4, 0.08 | R4 |
| `BROADCAST_FREQ`, `BROADCAST_ENVELOPE_BASE`, `BROADCAST_ENVELOPE_AMP`, `BROADCAST_DRIFT` | 9.0, 0.35, 0.65, 0.12 | R4 |
| `ECHO_FREQ`, `ECHO_MAIN_CENTER`, `ECHO_MAIN_WIDTH`, `ECHO_WIDTH` | 4.0, 0.35, 40, 55 | R4 |
| `ECHOES` | (0.22, 0.5), (0.38, 0.28), (0.52, 0.14) | R4 |
| `SEED_BASE`, `SEED_SOURCE`, `SEED_PHASE`, `SEED_MASK` | 800, 1700, 8500, 0xFFFF. `SEED_RANGE_ERROR` and `SEED_RANGE_ERROR_SHIFT` are removed | R5 |
| `SEED_PHASES`, `SEED_SOURCES` | the two orders of R5 | R5 |
| `TICK_SECONDS` | 0.033 | R6 |
| `STEP_BLUE_SHIFT`, `STEP_RED_SHIFT`, `STEP_NEUTRAL`, `STEP_ANOMALOUS` | 0.032, -0.028, 0.018, 0.022; a speed is a step ÷ `TICK_SECONDS` | R6 |
| `HUNTER_SPEED_FACTOR` | 1.35 | R6 |
| `THEMES`, `HUNTER_THEME`, `STANDBY_THEME` | the table of R7 | R7 |
| `MARKER_NEAR_BELOW`, `MARKER_MIDDLE_BELOW`, `RAIL_FULL_DISTANCE` | 30, 70, 100 | R11 |
| `MARKER_NEAR_COLOR`, `MARKER_MIDDLE_COLOR`, `MARKER_FAR_COLOR` | the table of R11 | R11 |
| `EXAMPLE_DISTANCE`, `EXAMPLE_RANGE_ERROR`, `EXAMPLE_SOURCE` | 50, 0, `NEUTRON_STAR` | R14 |
| `FREQUENCY_LIMITS` | by type, low and high: `NATURAL`, `SIMPLE` and `REPEATING_ECHO` 0.75, 1.25; `COMPLEX` 0.75, 0.89; `MATHEMATICAL` 1.00, 1.40; `BROADCAST` 1.07, 1.30 | R15 |
| `AMPLITUDE_MIN`, `AMPLITUDE_MAX` | 0.70, 1.0 | R15 |
| `FREQUENCY_BY_DISTANCE`, `FREQUENCY_BY_SOURCE` | 37, 20 | R15 |
| `AMPLITUDE_BY_DISTANCE`, `AMPLITUDE_BY_SOURCE` | 41, 40 | R15 |
| `SHIFT_BY_DISTANCE`, `SHIFT_BY_SOURCE` | 71, 60 | R15 |
| `VARIATION_STEPS` | 100: the shares are remainders by it, a frequency or amplitude share is divided by 99, a shift share by 100 | R15 |

The numbers of the features in R15, part 5, are for tests only and are not in the
game's code.

In `scripts/ui/scope_view.gd`:

| Name | Value | Rule |
|---|---|---|
| `MIN_HEIGHT`, `MIN_WIDTH` | 100, 300 | R9 |
| `LABEL_TOP`, `LABEL_BOTTOM`, `LABEL_MARGIN` | 4, 22, 8 | R9 |
| `TRACE_TOP`, `TRACE_BOTTOM_MARGIN`, `TRACE_REACH` | 24, 32, 0.45 | R9 |
| `RAIL_BOTTOM_MARGIN`, `RAIL_SIDE_MARGIN`, `RAIL_TEXT_TOP_MARGIN`, `RAIL_TEXT_BOTTOM_MARGIN` | 24, 24, 17, 1 | R9 |
| `LABEL_FONT_SIZE`, `RAIL_FONT_SIZE`, `STANDBY_FONT_SIZE` | 12, 11, 14 | R9, R10 |
| `GRID_SPACING`, `GRID_ROWS` | 40, 4 | R10 |
| `TRACE_STEP_MIN`, `TRACE_POINTS_MAX` | 2, 400 | R10 |
| `TRACE_WIDTH`, `GLOW_WIDTH`, `GLOW_ALPHA` | 2, 4, 60 of 255 | R10 |
| `MARKER_RADIUS` | 5 | R11 |
| `WASH_BOTTOM_COLOR`, `GRID_COLOR`, `BORDER_COLOR` | (5, 5, 8), (35, 38, 52), (58, 58, 80) | R10 |
| `RAIL_COLOR`, `RAIL_TEXT_COLOR`, `STANDBY_TEXT_COLOR` | (60, 62, 78), (160, 162, 175), (100, 100, 110) | R10, R11 |
| `STANDBY_TEXT` | `Awaiting signal…` | R8 |

The trace-only scope has no numbers of its own. It uses `TRACE_REACH`,
`MIN_HEIGHT` and `MIN_WIDTH` as they are, and 0 in place of `TRACE_TOP` and
`TRACE_BOTTOM_MARGIN`.

## Edge cases

1. **Time below zero.** Under red shift `t` soon is. All six shapes work there, given the remainders of R2.
2. **A double-width step.** Because `int` cuts toward zero, a `MATHEMATICAL` trace has one step twice as wide where p + 0.08 × t crosses −w ÷ v. That point is on the scope only while `t` is between −12.5 × (1 + w ÷ v) and −12.5 × w ÷ v, which is about 15 seconds of red shift. For an example signal that is from -12.5 to 0. All eight levels are on the scope then too. This is the prototype's behaviour (Open question 5).
3. **A phase or type the functions do not know** gives the neutral theme, or a flat line at 0. Neither happens in play.
4. **A distance outside 1 to 100** (anomalies, not drawn): the marker stays at the end of the rail and the text shows the number as it is. The shares of R15 are remainders and stay from 0 to 99.
5. **A long pause between frames,** such as a dragged window: `t` moves by speed × the whole pause in one step. The trace jumps, and nothing else follows from it.
6. **The font has no `◀`, `▶` or `▲`.** Godot's default font lacks them and borrows them from the operating system. This was seen to work on Windows. If a build shows boxes instead, draw them as triangles of the same colour; do not change the words.
7. **A new signal just like the last one** in modulation, phase, source and distance looks as if nothing happened on the scope, also when its range error or its confidence is another. The rest of the screen shows the new turn.
8. **The game ends on standby or with a Hunter on the scope.** That stays, and does not move.
9. **A trace-only scope that was never given a signal** is on standby: the wash of the standby theme, the grid and the border, and nothing else. It is empty, not broken.
10. **A trace-only scope that is hidden,** such as one in a closed field manual, does not move. When it is shown again its trace goes on from where it was (R12).
11. **Several scopes at once,** as in the field manual: each has its own `t`. Those created together, in the same phase and always visible together, stay in step. Nothing depends on it.
12. **A real signal at 50 light years from a neutron star** has the fields of an example, but it is varied: v by its family, a = 0.969697, w = 0.99. The two are told apart by their class (R14).

## How to test

Tests are headless. T1 to T10, T24, T25 and T29 to T36 call `ScopeTrace` alone. "The six types" are the
six of R4 and "the four phases" those of R7. `Color8(r, g, b)` makes the
colours to compare with.

"The three phases of play" are `BLUE_SHIFT`, `RED_SHIFT` and `NEUTRAL`, and "the
five sources" those from `HABITABLE_PLANET` to `BINARY_SYSTEM` in R5. "The factors
of a signal" are what `variation_for` gives for it, and "its height" is `height`
with its type, phase, seed and factors.

**T1. Fixed heights** (R2 to R4), tolerance 0.0001, **with the neutral factors**,
once left out and once given as 1, 1 and 0. The values come from the prototype's
own `_wave_y` and are the same as before Stage 6b.

| Case | Phase | Seed | Position | Time |
|---|---|---|---|---|
| A | `NEUTRAL` | 1141 | 0.2 | 0.0 |
| B | `BLUE_SHIFT` | 1141 | 0.2 | 2.0 |
| C | `RED_SHIFT` | 1141 | 0.2 | -2.0 |
| D | `ANOMALOUS` | 1141 | 0.2 | 2.0 |
| E | `RED_SHIFT` | 13041 | 0.8 | -40.0 |
| F | `NEUTRAL` | 13041 | 0.47 | 10.0 |

| Signal type | A | B | C | D | E | F |
|---|---|---|---|---|---|---|
| `NATURAL` | 0.656350 | -0.010116 | 0.252898 | 0.382114 | 0.307368 | -0.508573 |
| `SIMPLE` | 0.85 | -0.85 | 0.85 | -0.85 | -0.85 | 0.85 |
| `COMPLEX` | 0.997303 | -0.178679 | -0.226829 | 0.228638 | -0.886967 | -0.062579 |
| `MATHEMATICAL` | -0.15 | 0.9 | 0.4 | 0.9 | -0.15 | 0.75 |
| `BROADCAST` | 0.445808 | 0.962134 | -0.429486 | -0.963093 | 0.076554 | 0.504367 |
| `REPEATING_ECHO` | 0.574458 | -0.823848 | 0.656680 | -0.823848 | 0.002171 | -0.857400 |

Case E catches the wrong remainder: with `fmod` its `SIMPLE` value is 0.85, and
with `floor` in place of `int` its `MATHEMATICAL` value is 0.4.

The noise alone, with q = p × 80: A 0.225709, B 0.784811, C 0.200698, E 0.603437,
F -0.364582.

| # | Covers | Do | Expect |
|---|---|---|---|
| T2 | R4 | Neutral factors. For seeds 0, 1141 and 13041 and each of the four phases, at time 0.3, take each type's height at the 40 positions (i + 0.5) ÷ 40 | For every pair of the six types the largest difference is over 0.5 (the smallest found was 0.956) |
| T3 | R4, R15 | Every type and phase; the neutral factors, and each of the 8 sets of the lowest or highest v of the type, a = 0.7 or 1, and w = 0 or 0.99; seeds 0, 1, 7, 13041, 65535; positions 0 to 1 in steps of 0.01; times -300, -2, 0, 0.7, 300 | Every height is from -1 to 1 and is a finite number |
| T4 | R1, R3, R4 | Call every function twice with the same values, with other calls between | The same results, exactly |
| T5 | R2, R4 | Neutral factors. `SIMPLE`, `MATHEMATICAL` and `REPEATING_ECHO` in each phase; `NATURAL`, `COMPLEX` and `BROADCAST` in blue, red and neutral at case A | The first three do not differ between phases; the other three do. An unknown type and `&""` give 0.0; an unknown phase gives the same as `NEUTRAL` |
| T6 | R5 | Signals made by hand | Distance 42, neutron star, red shift: 12741. The same with habitable planet and blue shift: 841. Distance 1, habitable planet, blue shift: 800. Distance 100, binary system, neutral: 24699. Each is the same with range error -8, 0, 3 and 8 |
| T7 | R5 | One signal; change in turn its modulation, traits, threat level, `is_threat`, `is_civilization`, `is_powerful`, range error, confidence, `known_world`; then its phase, source and distance | The seed stays the same for the first nine and changes for each of the last three. All 1,500 combinations of the three give different seeds, all from 800 to 24699 |
| T8 | R6, R7 | **The theme for every phase with every modulation.** `theme_for` a signal of each of the four phases with each of the six types; `theme` for a Hunter in each phase; `theme(&"", false)`; an unknown phase | Colours, wash, label and speed as in R7 and R6 (speeds within 0.000001). For each phase all six types give the same theme. The four phases, the Hunter and standby give six different trace colours and labels |
| T9 | R8 | `theme_for` and `is_standby`: no signal; each of the three anomalies; an ordinary signal; a Hunter of each modulation | Standby for the first four; the phase's theme; the Hunter's theme with its phase's speed × 1.35 |
| T10 | R11 | `marker_color` and `marker_fraction` for 1, 29, 30, 69, 70, 100, and 0 and 150 | Red, red, orange, orange, green, green; 0.01, 0.29, 0.3, 0.69, 0.7, 1.0. For 0 and 150: red and green; 0.0 and 1.0 |
| T11 | R9 | `layout` at every height from 100 to 400, at widths 300, 640 and 1280, with distances 1, 50 and 100 | Label box, trace area, the marker's circle and the row of rail texts are all inside the rectangle and none overlaps another, and the trace at height ±1 with half the glow's width stays in the trace area. The four rows of the table in R9 are matched. At width 300 the longest label fits its box, and `NEAR`, `~100 ly` and `FAR` do not touch |
| T12 | R6 | A scope with each phase and with a Hunter; feed it 3 seconds in frames of 1/30, 1/60 and 1/144 | Each time `t` is between 2.967 and 3 times the speed, give or take 0.0001 |
| T13 | R6, R12 | Give the scope a signal, run it 1 second, give it the same signal again; then another signal | `t`, theme and seed are unchanged by the second; the third changes theme and seed at once and leaves `t` where it was |
| T14 | R12 | Run it 1 second each: on standby; with the game over; with a failed-strike choice waiting; after New Game with an ordinary signal | `t` stands still in the first two and moves in the last two. With the game over the signal is still shown |
| T15 | R12 | A game with a set seed and a signal on the play screen; note `state.snapshot()` and `rng.state`; call every `ScopeTrace` function and run 100 frames of the scope | Both unchanged; no new log line |
| T16 | R1, R5 | Read the code of `scope_trace.gd` and the scope view, without comments and strings | No random function, no `RandomNumberGenerator`, no `hash(`, no `get_instance_id` |
| T17 | R8 | A turn on which an anomaly is drawn and a Hunter arrives (by result: try seeds until one does, as in `hunters.md` T10) | The Hunter alert, not standby. After the choice, the next turn shows the same Hunter with the same seed |
| T18 | R5, R8 | A Hunter on the scope; take no action until the countdown is 1 | The seed, the three factors, the theme and the height at case A's position and time are the same on all 10 turns |
| T19 | R8, R11 | For each of the six types, collect every text the scope shows, its tooltip and its accessible name | None contains a signal type's display name or id. For signals alike except in the type, the texts, colours and layout are all equal |
| T20 | R8 | The layout scene by itself, with no game | Standby: no trace, no marker, no distance |
| T21 | R9, R13 | `layout` with `trace_only` true at every height from 100 to 400 and at 720 and 1080, at widths 300, 640 and 1280, with distances 1, 50 and 100 | Only `trace_area`, `trace_middle` and `trace_reach`; the area is (0, 0, w, h); the same for the three distances. The trace at height ±1 with half the glow's width (2) stays between 0 and h. The five rows of the trace-only table in R9 are matched |
| T22 | R8, R10, R13 | A trace-only scope with: a signal of each of the six types in each of the four phases; a Hunter of each type; no signal; each of the three anomalies. Each with the game not over and over | `texts()` is an empty list and `marker()` an empty dictionary every time; tooltip and accessible name are empty. `trace_points()` is empty for no signal and the anomalies, and for no other |
| T23 | R4, R6, R13 | Two scopes of 640×160, one ordinary and one trace-only. Give both the same signal and the same frames for 1 second. For each of the six types in `NEUTRAL` and in `RED_SHIFT`, and for a Hunter | The scroll values are equal. Both have the same number of points at the same x. At each point (middle − y) ÷ reach is the same for both, and is the signal's height, with its own factors, at x ÷ 640 and the scroll value, within 0.0001. Middle and reach are 76 and 46.8 on the ordinary one, 80 and 72 on the other |
| T24 | R5, R8, R14 | `example_signal` for each of the six types in each of the four phases | Every field as in the table of R14. The seeds are 4249, 12749, 21249 and 29749 by phase, the same for all six types. `is_standby` is false and `theme_for` gives the phase's theme. The factors are 1, 1 and 0, exactly. In `NEUTRAL` the heights with these factors are those of the table below, within 0.0001. In each phase, at time 0.3 and the 40 positions of T2, the largest difference is over 0.5 for every pair of types (the smallest found was 0.900 in `NEUTRAL`) |
| T25 | R14 | Call `example_signal` twice with the same values; then change the first one's distance and add a trait to it; then call a third time | Two different objects with equal `to_dict()`. The second is not changed by the change to the first, and the third equals the second. (For this function, "the same results" in T4 means equal `to_dict()`) |
| T26 | R6, R12, R13 | A trace-only scope with `example_signal(NATURAL, NEUTRAL)`. Run it 1 second; give it the example of `SIMPLE`; run it 1 second; then 1 second each: with the game over; on standby; hidden. Last, shown with a signal and visible, set `trace_only` to false and back to true | After the first second `t` is between 0.967 and 1 times 0.545455, give or take 0.0001. The second signal's shape is there at once and `t` goes on from where it was. `t` stands still in the three last cases. Setting `trace_only` leaves `t` and the signal as they were, and with true again the trace points are the same as before |
| T27 | R12, R14 | A game with a set seed; note `state.snapshot()` and `rng.state`; make all six examples, show each on a trace-only scope and run 100 frames of it | Both unchanged; no new log line |
| T28 | R9, R13 | A new `ScopeView`, with nothing set | `trace_only` is false. `layout` with two arguments equals `layout` with false as the third, and has the places of T11. With a signal in `NEUTRAL` at distance 42 the texts are `— NEUTRAL DOPPLER —`, `NEAR`, `FAR`, `~42 ly`, and there is a marker; on standby they are `— STANDBY —`, `NEAR`, `FAR`, `Awaiting signal…`, and there is none. The smallest size is 300×100, with `trace_only` false and true |
| T29 | R15 | `variation_for` signals made by hand, each of the six types | The table for T29 below, within 0.000001. Over all distances 1 to 100 and the five sources: v is never outside the limits of its type and reaches both; a is from 0.7 to 1 and reaches both; w is from 0 to 0.99 and reaches both. An unknown type: 1, 1, 0 |
| T30 | R4, R15 | The heights of the signals of the table for T30 below | As in the table, within 0.0001 |
| T31 | R15 | **The families are distinct.** All distances 1 to 100, the five sources, the three phases of play and the six types, at one time each: 0, 0.3, 10, -7.3 or -40 for a distance whose remainder by 5 is 0, 1, 2, 3 or 4. Work out the four features of R15 from 401 heights | Every height is from -1 to 1. Every trace is told as its own type by the five steps of R15. The least and the largest of each feature: `SIMPLE` has 2 levels; `MATHEMATICAL` 8; the other four at least 200. `NATURAL` has at least 200 turns; the other five at most 40. The tail of `REPEATING_ECHO` is below 0.01, that of `COMPLEX` and `BROADCAST` above 0.05. `COMPLEX` has at most 12 crossings, `BROADCAST` at least 15. The largest height of every trace is at least 0.5 |
| T32 | R15 | **Two signals of one family differ.** The three pairs of the table in R15, part 7, for the five types of play, in the three phases and at the six times given there | The difference is at least 0.2 each time. The factors of the two signals of a pair are not equal in any of v, a and w |
| T33 | R5, R15 | **A returning world is recognised.** For each of the five types: a signal in red shift, gas giant, distance 73, range error -8, confidence `HIGH`; a record of it at the stage `DEVELOPING`, and one at `ADVANCED`; make its returning signal (`Signals.generate_returning`) with generators of seeds 0 to 19 | The three factors, the seed and the height at 40 positions at time 0.3 are exactly those of the first signal, every time. Among the 20 there are at least two different range errors and both confidences, or the test proves nothing |
| T34 | R14, R15 | A signal made by hand with the fields of the example (`NEUTRAL`, neutron star, distance 50, range error 0), and the example, for each of the six types | Their `to_dict()` are equal. The example has 1, 1 and 0, the other a = 0.969697 and w = 0.99. `ScopeTrace.example_signal` returns an `ExampleSignal`; `SignalData.new()` is none |
| T35 | R15 | One signal of each type; change in turn its traits, threat level, `is_threat`, `is_civilization`, `is_powerful`, `is_hunter`, range error, confidence, `known_world` and phase; then its distance and its source. Then its type, with the share of v worked out as (v − low) ÷ (high − low) | The three factors stay exactly the same for the first ten. Each of distance (42 to 43) and source (habitable planet to gas giant) changes all three. With another type a and w are the same, and the share of v is the same within 0.000001 |
| T36 | R4, R15 | For each type, from the neutral factors at seed 1141, `NEUTRAL`, time 0.3 and 401 positions: v to the type's highest, then a to 0.7, then w to 0.5, one at a time | Each changes the trace: the largest difference is over 0.1. With a = 0.7 every height is 0.7 times the one before, within 0.000001 |

T16 covers `variation_for` as it stands: the source of `scope_trace.gd` has no
random function and no `hash(`.

**For T29.** Distance and source, then the factors:

| Distance, source | a | w | v: `NATURAL`, `SIMPLE`, `REPEATING_ECHO` | v: `COMPLEX` | v: `MATHEMATICAL` | v: `BROADCAST` |
|---|---|---|---|---|---|---|
| 42, `HABITABLE_PLANET` | 0.945455 | 0.11 | 0.835859 | 0.774040 | 1.068687 | 1.109495 |
| 7, `GAS_GIANT` | 0.960606 | 0.86 | 0.962121 | 0.809394 | 1.169697 | 1.167576 |
| 42, `NEUTRON_STAR` | 0.884848 | 0.31 | 1.037879 | 0.830606 | 1.230303 | 1.202424 |
| 100, `BINARY_SYSTEM` | 0.757576 | 0.69 | 0.967172 | 0.810808 | 1.173737 | 1.169899 |
| 50, `NEUTRON_STAR` | 0.969697 | 0.99 | 1.017677 | 0.824949 | 1.214141 | 1.193131 |

**For T30.** Computed in Godot 4.8 with the formulas of R4, R5 and R15:

| Case | Phase | Source | Distance | Seed | Position | Time |
|---|---|---|---|---|---|---|
| G | `NEUTRAL` | `HABITABLE_PLANET` | 42 | 17841 | 0.2 | 0.0 |
| H | `BLUE_SHIFT` | `GAS_GIANT` | 7 | 2506 | 0.2 | 2.0 |
| I | `RED_SHIFT` | `NEUTRON_STAR` | 42 | 12741 | 0.8 | -40.0 |
| J | `NEUTRAL` | `BINARY_SYSTEM` | 100 | 24699 | 0.47 | 10.0 |

| Signal type | G | H | I | J |
|---|---|---|---|---|
| `NATURAL` | 0.007336 | 0.257230 | 0.051490 | -0.145551 |
| `SIMPLE` | 0.803636 | 0.816515 | -0.752121 | 0.643939 |
| `COMPLEX` | -0.822274 | -0.092656 | -0.132626 | 0.530570 |
| `MATHEMATICAL` | 0.709091 | -0.624394 | 0.176970 | -0.492424 |
| `BROADCAST` | 0.102925 | 0.068590 | -0.732482 | -0.631579 |
| `REPEATING_ECHO` | 0.889317 | -0.856364 | -0.000061 | -0.495455 |

Heights for T24, with `NEUTRAL` and seed 21249. The values come from the
prototype's formula, as those of T1 do.

| Signal type | p = 0.2, t = 0 | p = 0.8, t = 0.3 | p = 0.35, t = 2 | p = 0.47, t = 10 |
|---|---|---|---|---|
| `NATURAL` | -0.194752 | 0.152550 | 0.118160 | -0.004055 |
| `SIMPLE` | 0.85 | 0.85 | -0.85 | 0.85 |
| `COMPLEX` | 0.970264 | -0.566876 | -0.532929 | -0.016809 |
| `MATHEMATICAL` | -0.3 | 0.9 | 0.4 | 0.75 |
| `BROADCAST` | -0.668869 | -0.055125 | -0.581616 | 0.348938 |
| `REPEATING_ECHO` | -0.861888 | 0.002172 | -0.519851 | 0.639602 |

### Existing tests that change with Stage 6b

Found by building R4, R5, R14 and R15 in a temporary copy of the game and running
all its tests: these seven fail, and no other.

| Test | What changes |
|---|---|
| `test_scope_trace.gd`: `test_t6_fixed_seeds` | the seeds of T6: 12741, 841, 800, 24699, and 841 for the two unknown ids |
| `test_scope_trace.gd`: `test_t7_what_the_seed_depends_on` | the range error no longer changes the seed; it moves to the fields that do not |
| `test_scope_trace.gd`: `test_t7_every_ordinary_seed_differs` | 1,500 combinations of phase, source and distance, from 800 to 24699 |
| `test_scope_view.gd`: `test_r10_trace_points` | the seed is 9341 (41 + 800 + 8500), and the heights need the signal's factors |
| `test_scope_view.gd`: `test_t13_same_signal_again_then_another` | the expected height needs the signal's factors |
| `test_scope_view.gd`: `test_t23_same_trace_with_and_without_text` | the same, in the helper `_trace_problem` |
| `test_analyzer_on_screen.gd`: `test_t56_movement_and_redraws_leave_each_other_alone` | the expected height needs the signal's factors |

These pass as they are and are extended for the new parts of T1, T3, T4 (with
`variation_for` in `_all_results`), T18 and T24: `test_t1_fixed_heights`,
`test_t3_heights_stay_in_range`, `test_t4_same_values_give_same_results`,
`test_t18_hunter_stays_the_same` and `test_t24_example_signal_heights`. The values
of T1 and T24 stay. The tests of the title screen, of the field manual and of the
analyzer do not change for this.

### Stage 2 acceptance

| Line in `hub/roadmap.md`, Stage 2 | Tests |
|---|---|
| Trace colour, wash and label depend on the Doppler phase only, or on the Hunter alert; every phase and modulation checked | T8, T9, T19 |
| The height function gives the prototype's six shapes; fixed values; the six differ | T1, T2 |
| Nothing names the modulation until it is verified (the scope's part) | T19 |
| None of the game's random draws are used (the scope's part) | T15, T16 |
| The layout scene alone shows no sample values (the scope's part) | T20 |

### Stage 4 acceptance

Only the scope's part of each line. The rest is in `title_screen.md` and
`field_manual.md`.

| Line in `hub/roadmap.md`, Stage 4 | Tests |
|---|---|
| A scope on the title screen shows each of the six modulations in turn, in the stable-drift theme, with no label that names the modulation | T21 to T24, T26 |
| The field manual shows a small live scope drawing the shape of each of the six modulations | T21, T23, T24, T26 |
| Opening or closing the manual during a run changes nothing in the run | T25, T27 |
| `scenes/play.tscn` still works (its scope is as before) | T28, and T11 to T20 unchanged |

### Stage 6b acceptance

Only the scope's part. Clicking the scope and its fixed size are in
`main_screen.md`.

| Part of the line "Two signals of one family no longer look the same" in `hub/roadmap.md`, Stage 6b | Tests |
|---|---|
| Each signal's trace has its own frequency, amplitude and phase | T29, T30, T32, T36 |
| Within limits, so that the six families stay distinct | T3, T31 |
| They come from the signal's own data, not from the game's random draws | T7, T15, T16, T35 |
| A signal looks the same every time it is shown | T4, T13, T18, T33 |
| The game plays the same | T15 |
| The reader test of the analyzer still passes at its present thresholds | T38 of `analyzer.md`, unchanged; the two share no code |
| The title screen's cycling scopes are unchanged | T24, T34, and the tests of `title_screen.md` and `field_manual.md`, unchanged |

### For a person to look at

1. At 1280×720, over a dozen signals: can the five shapes seen in play be told apart at a glance, with their variation? Look hardest at `COMPLEX` against `BROADCAST`, which are both waves that swell and fade.
2. Are the shapes still clear at the height the scope has at 1280×720, and at the largest window?
3. Can the label and the rail's texts be read, and do the arrows show as arrows?
4. Can red shift (orange-red) be told from the Hunter alert (red) without reading the label?
5. Does blue shift move left, red shift right, and neutral slowly? Is it calm enough to have on screen for a whole game?
6. Does the noise of a natural signal look alive, not flat and not distracting?
7. Does the trace freeze at the end of the game and move again after New Game?
8. On a trace-only scope, on the title screen and at the size it has in the field manual: is each of the six shapes clear, does the trace use the whole height without touching the border, and is there really no text?
9. Over a dozen signals: do two of one shape now look like two different signals? Is one with a low amplitude still easy to read, and does it look like a weaker signal and not like a fault?
10. When a known world returns, does its trace look familiar?
11. In the field manual, does each shape still teach what the varied ones in play look like, above all `COMPLEX` with 5.5 waves and `BROADCAST` with 9?

## Differences from the prototype

1. **The trace is in the theme's colour.** The prototype colours it by modulation (`_wave_color`), which gives the answer away. A Hunter's trace is (255, 70, 70), not (255, 90, 90). (`hub/decisions.md`, "The scope and the frequency analyzer".)
2. **Anomalies show standby.** The prototype shows a trace for them. (Same decision.)
3. **The seed is plain arithmetic** on the signal's values, not Python's `hash`. (`hub/decisions.md`, "Corrections to the prototype".) It also includes the distance, so that signals with the same signature differ, and leaves out the modulation.
4. **Speeds are per second,** and `t` follows the frame's real length.
5. **Standby has no marker and no distance.** The prototype leaves the last signal's there.
6. **The scope stops when the game is over.** The prototype's goes on.
7. **More room for the trace.** The distance stands between `NEAR` and `FAR` and not above the rail, the margins are a little smaller, and the trace reaches 0.45 of its area each way instead of 0.38. At 100 pixels high the trace is 40 pixels from top to bottom instead of 27. The prototype was never less than 200 high.
8. **The horizontal grid lines divide the trace area into four,** instead of standing 24 pixels apart from the top with a separate middle line.
9. **The glow is under the whole line.** The prototype draws it over every second piece.
10. **The trace always reaches the right edge.** The prototype can stop a few pixels short.
11. **`ANOMALOUS` scrolls steadily,** without the wobble. It is not seen in play.
12. **No modulation, or one it does not know, gives a flat line.** For an unknown one the prototype draws a plain sine.
13. **Font sizes are in Godot's pixels,** chosen to match the prototype's 9, 8 and 11 points or fit the space.
14. **The scope can be shown without text,** and there are example signals for it. The prototype has a scope only in a run. (`hub/decisions.md`, "The title screen, the field manual and music".)
15. **Signals of one family differ in frequency, amplitude and phase** (R15). In the prototype they differ only by the seed, and all `SIMPLE` traces are the same. With the neutral factors the formulas are the prototype's. (`hub/decisions.md`, "After the Stage 6 playtest".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should `RECEEDING` be corrected to `RECEDING`?** Default: no; keep the prototype's word.
2. **Should the scope have a key to the shapes?** Answered by the owner on 2026-12-26: the field manual teaches the shapes (`hub/decisions.md`, "The title screen, the field manual and music"). The scope itself still has no key. The prototype's works by colour, which no longer means anything.
3. **Should a Hunter's scope also name its Doppler phase?** Default: no, as in the prototype. The direction of the trace and the readout's radial line still tell it.
4. **Is the red of the Hunter alert too close to red shift's?** Default: keep both colours, as decided; the label and the readout's banner also set them apart. The owner judges by playing.
5. **Should the double-width step (edge case 2) be removed,** by using `floor`? Default: no; keep the prototype's formula.
6. **Should `COMPLEX` and `BROADCAST` be made less alike?** Default: their formulas stay, by decision. In play the limits of R15 now keep their numbers of waves apart, at most 6.0 against at least 7.5. The owner judges by playing.
7. **Should there be a setting to stop the movement,** for players it disturbs? Default: no; there is no settings screen yet.
8. **Should the example signals have other fixed values?** Default: distance 50, range error 0, neutron star (R14). They only choose where in its pattern each trace begins; the six shapes are typical with them.
9. **Is the variation strong enough, or too strong?** Default: the limits of R15. `NATURAL`, `SIMPLE` and the amplitude have room for more. `COMPLEX` can only go lower and `BROADCAST` only higher, or the two meet.
10. **Should the frequency or the amplitude mean something,** such as a weaker trace for a distant signal? Default: no; neighbouring distances are made to look different, and the rail shows the distance.
11. **Should the example signals stay at 5.5 and 9 waves,** although no `COMPLEX` or `BROADCAST` in neutral shift has exactly these in play (4.1 to 4.9 and 9.6 to 11.7)? Default: yes, as the roadmap says that the title screen does not change.
