# The field manual

A page of text and small live scopes that teaches the player to read the scope,
to use the frequency analyzer and the galactic map, what marks a threat, what becomes
of a civilization left alone, and what a strike leaves behind. It opens from the title
screen and during a run, and never affects a run.

Written from `hub/decisions.md` ("The title screen, the field manual and
music", "The scope and the frequency analyzer", "Reconnaissance and the intel
readout", "The console look", "Worlds that remember", "After the Stage 6 playtest",
"The galactic map", "Rules for sectors", "Who is a threat", "A strike that is seen") and Stages 4, 5, 6, 6b, 7, 7b, 8 and 8b of `hub/roadmap.md`. What it says of the Quantum Spy
follows the owner's change of 2026-12-26 for Stage 4b. The prototype has no
manual.

Owned by other specs, and only referred to here:

- `scope.md`: the shapes, how signals of one shape vary, the themes, how a scope moves, `trace_only`, and `ScopeTrace.example_signal`.
- `analyzer.md`, `reconnaissance.md`, `weapons.md`, `signals.md`, `hunters.md`, `anomalies.md`: the rules the manual describes. "What each statement rests on" names the rule for every sentence. If one of those rules changes, the sentence here changes with it.
- `known_worlds.md`: the rules of known worlds, which the manual describes in R7a. That spec is named here without rule numbers.
- `galactic_map.md`: the map itself, its marks, its legend and the line about a mark, which the manual describes in R7b. The bearing and the sector are in `signals.md`.
- `signals.md` R7 and `archive.md` R6: who is a threat, and what taking no action may bring, which the manual describes in R7d. `weapons.md` R11 has the same for waiting after a missed strike.
- `weapons.md` R9: what a strike that destroys a harmless civilization may bring, which the manual describes in R7d too. That spec also has the words of the log line; the manual does not quote it.
- `weapons.md` R17: the rule of the traces that strikes leave, which the manual describes in R7c, and the class `SectorTraces`. How the map shows them is in `galactic_map.md` R14, and the sector line of the readout in `main_screen.md`.
- `title_screen.md`, `main_screen.md`: the two Field Manual buttons, and hiding and showing the screen behind the manual. `main_screen.md` also has the click on the scope that opens the analyzer, the button `Map` and the key M.
- `music.md`: the music, which the manual does not touch.
- `console_theme.md`: the palette, the fonts, the shared theme, and what each type and type variation looks like.

## What the player sees and does

The player presses Field Manual. The manual fills the window, with its title and
a **Close** button at the top. Below, on one page that scrolls:

1. the six trace shapes, each moving, with a name and what it suggests;
2. the four colors of the Doppler shift and their meanings;
3. how the frequency analyzer works;
4. what the analyzer, the Stealth Probe and the Quantum Spy each reveal, and what a Quantum Spy does to its target;
5. what marks a threat: the signs, how sure they are, when taking no action is safe, and what destroying a harmless civilization risks;
6. known worlds: what becomes of a civilization that is left alone;
7. the galactic map: how to open it, what the chart is, what the marks mean, and what it does not tell;
8. traces of strikes: what leaves one, what it costs, how long it lasts, how to avoid it and where to see it.

At 1280×720 all six shapes are in view together when the manual opens. The rest
is reached with the mouse wheel, the scroll bar or the keyboard. Close brings
back the screen the manual was opened from, as it was.

The section on known worlds explains the rule. It is the same in every run and on
the title screen: it does not show which worlds the player has left alone. The
`Known Worlds` panel of the play screen and the map do that. In the same way the
section on the map holds no map and no mark, the one on traces does not say which
sectors have any, and the one on threats says nothing of the signal on the scope.

**Two things are called a trace:** the curve on the scope, and what a strike leaves in a
sector. In the player's texts the first is always "the trace" of the sections on shapes and
colors, and the second is introduced by its heading, `Traces of your strikes` (Open
question 20). In this spec the second is meant only in R7c and where a sector or a strike is
named.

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
| `static func templates() -> Dictionary` | every text of R4 to R7d that is typed in the manual, with its placeholders unfilled, under the keys of those tables |
| `static func numbers() -> Dictionary` | the eleven numbers of R3 as they are shown, by the name of their constant |
| `static func percent(share: float) -> int` | a share as a whole percentage, rounded (R3) |
| `static func fill(template: String, values: Dictionary) -> String` | the text with each `{NAME}` replaced by `values["NAME"]` |

- **It knows nothing of the run.** It is given no game, no state and no generator, and asks for none. It does not read the list of known worlds and does not use the class `KnownWorlds`, nor any class or scene of the map, nor `SectorTraces` or the list of traces, nor `Signals` or `Archive`. Of `scripts/sim/` it reads only constants: `Balance`, `Ids` and `Analyzer.ANSWER_LABELS`.
- It calls no action, starts no turn, writes no log line, makes no random draw of any kind, and does not touch the music.
- `field_manual.gd` does not contain the word `signal_type`. The existing check in `tests/test_sources.gd` (`main_screen.md` T57) allows it in the two scope files only. Passing an id to `example_signal` does not need it.

### R2. Opening and closing

**It starts closed,** which means that its own `visible` is false. That is set in
the scene file. The manual is open exactly while its own `visible` is true.

**`open()`,** when closed, in this order:

1. The first time only: fill `Page` with everything in R4 to R7d, and give each scope its signal.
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

| Placeholder | Constant in `scripts/sim/balance.gd` | Its value today | Shown as | Shown today |
|---|---|---|---|---|
| `{DECIPHER_ATTEMPTS_PER_SIGNAL}` | `DECIPHER_ATTEMPTS_PER_SIGNAL` | 2 | it is | 2 |
| `{DECIPHER_FAIL_DETECTION}` | `DECIPHER_FAIL_DETECTION` | 10 | it is | 10 |
| `{MAX_DETECTION_LEVEL}` | `MAX_DETECTION_LEVEL` | 100 | it is | 100 |
| `{QUANTUM_SPY_BASE_COST}` | `QUANTUM_SPY_BASE_COST` | 51 | it is | 51 |
| `{KNOWN_WORLD_GROWTH_CHANCE}` | `KNOWN_WORLD_GROWTH_CHANCE` | 0.10 | `percent(value)` | 10 |
| `{KNOWN_WORLD_RETURN_CHANCE}` | `KNOWN_WORLD_RETURN_CHANCE` | 0.50 | `percent(value)` | 50 |
| `{KNOWN_WORLD_ADVANCED_RETURN_CHANCE}` | `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` | 0.20 | `percent(value)` | 20 |
| `{KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER}` | `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` | 1.25 | `percent(value - 1.0)`, what it adds to the cost | 25 |
| `{KNOWN_WORLD_SHOUT_DETECTION}` | `KNOWN_WORLD_SHOUT_DETECTION` | 1 | it is | 1 |
| `{SECTOR_TRACE_TURNS}` | `SECTOR_TRACE_TURNS` | 5 | it is | 5 |
| `{SECTOR_TRACE_DETECTION}` | `SECTOR_TRACE_DETECTION` | 10 | it is | 10 |

- These eleven are the only numbers the player sees in the manual. All are whole and shown without decimals. Seven are the constant as it is; three chances and a multiplier are shown as a percentage.
- **`percent(share)` is `roundi(share * 100.0)`.** It rounds to the nearest whole number, and a half away from zero. Cutting off instead is wrong: 0.29 × 100 and (1.15 − 1.0) × 100 come out just below 29 and 15 as floats, and would show as 28 and 14.
- **`numbers()` returns the shown values,** all of type `int`: 10 for `KNOWN_WORLD_GROWTH_CHANCE`, not 0.1. It works them out from `Balance`. The `%` sign stands in the text, after the placeholder.
- No text in the script or the scene contains a digit or a number written as a word. The sizes of R8 are layout, not text, and are typed in the usual way, as are the 100.0 and the 1.0 of the conversion.
- **The section on the map has no number and no placeholder.** It says that the rings mark equal steps of distance, and gives neither the steps nor the number of rings or sectors. Beware of the interface's own words for a struck world, "struck on first contact": "first" is on the list of T7, so R7b says it in another way.
- The sentences are worded so that they stay correct English for any value. The one exception is the spy's cost, which would read wrongly at 1 ("1 resources"); a base cost of 1 is not to be expected.
- **The order of building.** `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` comes into `balance.gd` with the return rule of Stage 6b (`known_worlds.md` R7). Until then a script that reads it does not load. The click on the scope comes with the screen (`main_screen.md` R17). So the manual's texts are built after both, or they would say what is not yet true.
- Between the order for the return rule and the one for the manual, `KNOWN_WORLD_RETURN_CHANCE` is already 0.50, and the old `WorldsChances` shows it by itself. The order for the return rule changes only `20%` to `50%` in that text in `TEXTS` of `tests/test_field_manual.gd`. All else here is for the manual's own order.
- **For Stage 7** the texts of R7b are built last, after the map, its button and its key (`galactic_map.md`, "Splitting the work"), or the manual would tell of what is not there.
- **For Stage 7b** the texts of R7c and the change to `SourceSpy` (R7) are built last: after the trace rule with its two constants and `SectorTraces` (`weapons.md` R17), after the map's shading and its line (`galactic_map.md` R14), and after the readout's sector line (`main_screen.md`). Without the constants the script does not load; without the others the manual would tell of what is not there.
- **The section on threats has no number and no placeholder either** (R7d). It does not read `THREAT_SCORE_LIMIT` or any chance, `STRIKE_HARMLESS_THREAT_CHANCE` included, and `numbers()` keeps its eleven entries.
- **For Stage 8** the texts of R7d are built last, after the rule: `THREAT_SCORE_LIMIT` 85 (`signals.md` R7) and the second roll of taking no action for a threat only (`archive.md` R6). The script would load without them, but the manual would say what is not yet true: at the earlier limit of 60 most civilizations with a short range are threats without any other sign, and taking no action on a harmless one can add a latent threat. T39 and T40 fail until the rule is there.
- **For Stage 8b** the text `ThreatsStrike` of R7d is built last, after the rule is merged: `STRIKE_HARMLESS_THREAT_CHANCE` in, `STRIKE_HARMLESS_STABILITY_LOSS` and its log line out (`weapons.md` R9). The script would load without it, but the manual would say what is not yet true: before Stage 8b such a strike adds no threat and does cost Internal Stability. T44 fails until the rule is there.

### R4. The shapes

The texts at the top of the section:

| Key and node | Text |
|---|---|
| `ShapesHeading` | `The shapes` |
| `ShapesIntro` | `The shape of the trace shows the modulation. A shape alone never proves a civilization: the origin must be a habitable planet as well. Signals with the same modulation differ in how fast and how high the trace swings; the kind of shape is what counts.` |

The last sentence of `ShapesIntro` is there because each trace has a frequency, an amplitude
and a phase of its own (`scope.md` R15). It does not mention the phase, where the
pattern begins, as nobody would take that for another kind of shape.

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
- **The six example shapes are not varied** (`scope.md` R14, R15). They look as they did before Stage 6b.
- **The six lines are true of a varied trace too.** Each names what the variation leaves alone: jagged noise over a swell, even pulses, a swell and fade, flat steps at different levels, a fast wave under a slow envelope (at least 7.5 waves across the scope, against at most 6.0 in a `COMPLEX`). An echo is never varied in play, because the scope does not show it.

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
| `AnalyzerUse` | `Open Frequency Analyzer, or a click on the scope, shows the signal as bars, from low to high frequency. Compare the bars with the shape on the scope and pick the answer that fits. This costs no resources and does not end the turn.` | |
| `AnalyzerAttempts` | `Attempts on each signal: {DECIPHER_ATTEMPTS_PER_SIGNAL}. Each attempt shows the bars with fresh noise. When the attempts are used up, the analyzer stays closed for that signal.` | `Attempts on each signal: 2. Each attempt shows the bars with fresh noise. When the attempts are used up, the analyzer stays closed for that signal.` |
| `AnalyzerWrong` | `A wrong answer uses up an attempt and raises detection by {DECIPHER_FAIL_DETECTION}. If that takes detection to {MAX_DETECTION_LEVEL}, the run is over.` | `A wrong answer uses up an attempt and raises detection by 10. If that takes detection to 100, the run is over.` |
| `AnalyzerRight` | `A right answer adds the verified modulation to the readout, and whether a technosignature is present. It also takes a turn off the research project in progress, if there is a project.` | |
| `AnalyzerNoise` | `Distant signals are noisier: the farther away the source, the less the bars can be trusted. Look at the scope as well.` | |
| `AnalyzerClosed` | `The analyzer cannot be used on an anomaly or a Hunter, or while a failed strike waits for your decision.` | |

- **The click** does what the button does, whenever the button could be pressed (`main_screen.md` R17). So `AnalyzerClosed` and the end of `AnalyzerAttempts` hold for it as they stand. It is the scope of the play screen that is meant: the scopes of the manual do nothing with the mouse.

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
| `SourceSpy` | `Quantum Spy` | `The threat profile and the traits. It also suppresses the target until the next signal: a strike that succeeds adds no detection and leaves no trace in the sector. It cannot suppress a hive mind.` |

Under them:

| Key and node | Text | Today |
|---|---|---|
| `SourcesNote` | `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is {QUANTUM_SPY_BASE_COST} resources, and it rises with distance.` | `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is 51 resources, and it rises with distance.` |

- The names of the probe and the spy are read from `Ids.WEAPON_LABELS`. `Frequency Analyzer` is typed, and `templates()` has it under `SourceAnalyzerName`.
- The base cost is what `balance.gd` holds, before distance and before the Logistics upgrade. It is not what a spy costs on a given signal: the button on the play screen tells that.
- **"Leaves no trace in the sector"** is new in Stage 7b (R7c lists the change). That such a strike pays nothing for the traces already there needs no word here: it "adds no detection" at all.
- **What the probe and the analyzer do for the map is said in R7b only.** `SourcesIntro`, `SourceAnalyzer`, `SourceProbe` and `AnalyzerRight` speak of the readout, and stay as they are: neither adds a line about the range to it.

### R7a. Known worlds

(It has a letter so that R8 to R10 keep their numbers.) A heading and five texts, in this order:

| Key and node | Text | Today, if it has a number |
|---|---|---|
| `WorldsHeading` | `Known worlds` |  |
| `WorldsListed` | `A civilization you leave alone goes on the list of known worlds. That happens when you take no action, when you wait it out after a failed strike, and when an emergency collapse misses. Natural sources, Hunters and anomalies never go on the list.` |  |
| `WorldsThreats` | `Only a threat develops and returns to the scope. A harmless world stays quiet for the rest of the run. While a world is quiet, the list does not say which kind it is.` |  |
| `WorldsChances` | `A threat goes from emerging to developing to advanced. Each turn it moves up a stage with a chance of {KNOWN_WORLD_GROWTH_CHANCE}%, until it is advanced. It comes back to show each new stage, and then stays away until the next. Only an advanced world keeps coming back. On a turn that would bring an ordinary signal, the chance that a threat with a new stage to show returns instead is {KNOWN_WORLD_RETURN_CHANCE}%. If there is none, the chance that an advanced world returns is {KNOWN_WORLD_ADVANCED_RETURN_CHANCE}%.` | `A threat goes from emerging to developing to advanced. Each turn it moves up a stage with a chance of 10%, until it is advanced. It comes back to show each new stage, and then stays away until the next. Only an advanced world keeps coming back. On a turn that would bring an ordinary signal, the chance that a threat with a new stage to show returns instead is 50%. If there is none, the chance that an advanced world returns is 20%.` |
| `WorldsStages` | `A world that comes back is developing or advanced, and every strike on it costs {KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER}% more than usual. An advanced world is also powerful: as a rule a strike on it misses more often, and a hit raises detection more. Until it is destroyed, an advanced world adds {KNOWN_WORLD_SHOUT_DETECTION} to detection every turn, whether it is on the scope or not.` | `A world that comes back is developing or advanced, and every strike on it costs 25% more than usual. An advanced world is also powerful: as a rule a strike on it misses more often, and a hit raises detection more. Until it is destroyed, an advanced world adds 1 to detection every turn, whether it is on the scope or not.` |
| `WorldsReturn` | `A return is another chance to deal with a threat, at a higher price. A world that comes back is always a threat. If you take no action again, no new threat is added, but the world stays on the list. A world you destroy never returns.` |  |

- **The words of the stages,** emerging, developing and advanced, are typed here. They are those of `known_worlds.md`, which the readout and the panel show too (T24).
- **"A threat with a new stage to show"** is a world that is due in `known_worlds.md` R2: its stage is not the one it last showed on the scope. A world just added has none until it develops. One that moves up twice while it is away comes back for both at the same time, as advanced.
- **The two chances never apply on the same turn.** While any threat has a new stage to show, only such a threat can return; "if there is none" says so. Each is the chance that some world returns, however many there are, and not the chance of each world.
- `WorldsStages` does not speak of the price of an emerging world, as it did in Stage 6: since Stage 6b none comes back, so none can be struck again. `WorldsReturn` no longer says that the price rises as the world develops: it is the same for developing and advanced.
- "Every strike" is a Relativistic Strike, a Dimensional Collapse and an emergency collapse. The Stealth Probe and the Quantum Spy keep their price.
- "As a rule" is there because a strike with enough upgrades hits even a powerful target every time, and because a hit on a suppressed target adds no detection (R7).
- `WorldsThreats` says that *the list* does not tell the two kinds apart. The player may know from elsewhere, such as an earlier probe.
- `WorldsReturn` speaks of taking no action only. Waiting after a failed strike can add a threat, on a returning world too.
- The section does not explain the line in the log about broadcasting worlds, but `WorldsStages` gives its cause. It does not use the word "broadcast" either, which in this manual is the name of a shape.
- `WorldsListed` and `WorldsThreats` are as in Stage 6. "Only a threat develops and returns" says which worlds can return; `WorldsChances` says when.
- **The five texts stay as they are with the map** (Stage 7). A world on the list is on the map too, and a quiet one tells no more there; R7b says so.
- **They stay as they are in Stage 8 too.** R7d, which stands before them, tells whom to spare; its last part has the table of what was looked at.

### R7b. The galactic map

After `WorldsReturn`. A heading and five texts, in this
order:

| Key and node | Text |
|---|---|
| `MapHeading` | `The galactic map` |
| `MapOpening` | `During a run, the Map button beside Field Manual, or the M key, opens a chart of the run so far. Close, M or Escape goes back to the run. Opening the map does not end the turn and changes nothing, and nothing can be done to a world from it.` |
| `MapSpace` | `Your listening post is at the center. The rings mark equal steps of distance. The sectors are named like a compass, with N at the top, and the readout names the sector of a signal.` |
| `MapWorlds` | `The map shows whether a known world is quiet, has returned or is destroyed. A world that has returned is marked by the stage it last showed. A civilization you destroy before it is ever on the list of known worlds has a mark too. A world stands at the distance at which it was last read, which may be a little off.` |
| `MapSignal` | `The signal on the scope has a mark of its own, also when it is a known world that has returned. The mark is stretched over the estimated range until a Stealth Probe that succeeds, or a right answer on the analyzer, verifies the range. Then it is sharp. A Quantum Spy does not verify the range. A Hunter comes closer to the center each turn, and its mark shows the turns left.` |
| `MapLimits` | `The legend shows what each mark means, and pointing at a mark shows a line about it. A quiet world looks the same whether or not it is a threat. A natural source is on the map only while it is on the scope, and an anomaly never is.` |

- **The marks are described by what they mean,** not by a shape or a color. The legend of the map shows how they look, and `galactic_map.md` can change that without a change here. The exceptions are "stretched" and "sharp", which are the meaning itself: how sure the reading is.
- **"During a run"** is there because the manual can also be read from the title screen, where there is no map. When exactly the map can be opened is in `main_screen.md`.
- "Close" in `MapOpening` is the map's own button. M and Escape do nothing in the manual (R10).
- **"A civilization you destroy before it is ever on the list"** is a world struck on first contact. It gets a mark, but it does not become a known world, so `WorldsListed` stays true.
- **"Also when it is a known world that has returned":** while such a world is on the scope the map has only the mark of the signal for it, and not a second one (`galactic_map.md` R2).
- "The mark" in `MapSignal` is that of an ordinary signal or a returning world. A Hunter has its own, which is never stretched.
- "A Stealth Probe that succeeds": one that fails leaves the mark stretched.
- "A little off" speaks of known worlds and of those struck. It is the error of the reading, which stays if the range was not verified.
- `MapLimits` does not say that the map tells no more than the rest of the screen. That is the owner's rule for the map; what the player needs of it is the sentence on quiet worlds.
- `MapSpace` names only N. The words "listening post" are those of the legend.
- **The six texts stay as they are in Stage 7b.** The shading of a sector is not a mark, and R7c tells of it.

### R7c. Traces of strikes

The last section of the page, after `MapLimits`: it needs the words sector, readout and map,
and `MapSpace` explains the sectors. A heading and four texts, in this order:

| Key and node | Text | Today, if it has a number |
|---|---|---|
| `TracesHeading` | `Traces of your strikes` |  |
| `TracesLeft` | `A strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter. A miss leaves none. How many turns a trace is live, counting the turn of the strike itself: {SECTOR_TRACE_TURNS}.` | `A strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter. A miss leaves none. How many turns a trace is live, counting the turn of the strike itself: 5.` |
| `TracesCost` | `Each live trace adds {SECTOR_TRACE_DETECTION} detection to the next strike that hits in that sector, and to any later strike that hits there while the trace is live. This comes on top of what the strike adds by itself. Every strike weapon counts alike, the emergency collapse included.` | `Each live trace adds 10 detection to the next strike that hits in that sector, and to any later strike that hits there while the trace is live. This comes on top of what the strike adds by itself. Every strike weapon counts alike, the emergency collapse included.` |
| `TracesNone` | `A strike on a Hunter, or on a target that a Quantum Spy has suppressed, pays nothing for live traces and leaves none of its own.` |  |
| `TracesSeen` | `When the sector of the signal has live traces, the sector line of the readout tells how many, and what a hit would add for them. For a Hunter it tells neither. The map shades each sector with a live trace. Pointing at a free place in a shaded sector tells how many traces it has and when the next fades.` |  |

The rule is `weapons.md` R17. What the words mean:

- **"Whatever the target was"**: a threat, a harmless civilization, a natural source or a world that has returned.
- **"Counting the turn of the strike itself":** a trace made on turn T is live on the turns T to T+4, which are five. A strike that hits ends the turn, so the player has four turns to act in while it is live. The number stands at the end, after a colon, so that the sentence is right for 1 as well.
- **"The next strike that hits, and any later one":** paying does not use a trace up. "Next" alone could be read that way.
- **"Each live trace"** means those already there when the strike hits. A strike does not pay for the trace it leaves itself, so a hit in a sector without live traces costs nothing extra.
- **"Every strike weapon"** is the Relativistic Strike, the Dimensional Collapse and the emergency collapse.
- "On top of" is the amount of the rule. That detection is held at `MAX_DETECTION_LEVEL` is not said.
- `TracesNone` names both exceptions. For the rest "suppressed" is explained by `SourceSpy`; a hive mind cannot be suppressed, so a strike on it pays and leaves a trace as any other. The traces already in the sector stay.
- **`TracesSeen` tells what is shown, not how.** The look of the shading, the words of the map's line and those of the readout belong to `console_theme.md`, `galactic_map.md` R14 and `main_screen.md`, and can change without a change here. "A free place" is one with no mark within reach of the pointer, as a mark comes first.
- "What a hit would add for them" is the part for traces only, `SectorTraces.detection_on_hit`.
- **"For a Hunter it tells neither":** the sector line of a Hunter names the sector alone, also when the sector has live traces (`main_screen.md` R4). "Neither" is the count and the amount. Without this sentence the player would look for a count that is not there. The sentences on the map have no such exception: the map shades the sector whatever is on the scope.
- **The first two sentences hold for every kind of signal,** by `main_screen.md` R4:

| On the scope, in a sector with live traces | The sector line | In `TracesSeen` |
|---|---|---|
| an ordinary signal | the count and the amount | the first sentence |
| a world that has returned | the same | the first sentence |
| a target that a Quantum Spy has suppressed | the count as before, and `+0` | the first sentence: a hit would add nothing, and the line says so. `TracesNone` gives the reason |
| a Hunter | the sector alone | the second sentence |
| an anomaly | there is no sector line, and the player is told no sector | neither sentence speaks of it: there is no line to tell anything |

- The texts use neither "warm" nor "cold": the player meets "warm sector" in the legend of the map, which explains it.

**Texts that were there before.** One changes:

| Key | Old words | New words | Why |
|---|---|---|---|
| `SourceSpy` | `a strike that succeeds adds no detection. It cannot` | `a strike that succeeds adds no detection and leaves no trace in the sector. It cannot` | it tells what suppression does, and would leave out half of it |

These were looked at and stay, because they are still true and R7c tells the rest:
`WorldsStages` ("a hit raises detection more" for a powerful world is the strike's own
increase), `MapOpening` (looking at the map still changes nothing), `MapSpace` (the readout
still names the sector), `MapWorlds`, `MapSignal`, and `MapLimits`: its legend and its line are
about marks, and a natural source that was struck still has none, although its sector is shaded.

### R7d. What marks a threat

(It has the last letter so that R7a to R7c keep theirs.) **It stands between the three sources
and known worlds:** after `SourcesNote`, before `WorldsHeading`. It needs the shapes, the
colors, the analyzer and the two reconnaissance weapons, which come before it, and leads to
what becomes of a world that was spared. A heading and five texts, in this order:

| Key and node | Text |
|---|---|
| `ThreatsHeading` | `What marks a threat` |
| `ThreatsSigns` | `Each of these makes a civilization more likely to be a threat: a closing source, a broadcast, and a short range. A closing source has a blue trace, labeled BLUE SHIFT, and the Radial readout line speaks of closing geometry. A broadcast has the shape that the answer button of the analyzer calls Broadcast. The range is on the Range estimate line of the readout.` |
| `ThreatsHarmless` | `A civilization that is far away and receding, with an orange-red trace labeled RED SHIFT, and that is not a broadcast, is likely harmless.` |
| `ThreatsCertain` | `No reading is certain by itself. Some civilizations are threats whatever their signal looks like, and some that show these signs are harmless. A Stealth Probe or a Quantum Spy that succeeds can settle it: the Threat profile line then tells whether the civilization is a threat.` |
| `ThreatsNoAction` | `Taking no action on a harmless civilization is safe: it adds no latent threat. Taking no action on a threat is not safe: it can add a latent threat, and the world can develop and come back. Waiting it out after a failed strike is another matter: it can add a latent threat even when the civilization is harmless.` |
| `ThreatsStrike` | `Destroying a harmless civilization can add a latent threat as well, because the strike may be seen. If a Quantum Spy has suppressed the target, the strike is not seen and adds none. Destroying a harmless civilization costs no Internal Stability.` |

**How the player recognises each sign.** All are on the play screen, without an action or a cost:

| Sign | In the rule | On the scope | In the readout |
|---|---|---|---|
| a closing source | `phase` is `BLUE_SHIFT` | the blue trace and the label `◀◀ BLUE SHIFT · APPROACHING` | `Radial readout: spectral energy biased toward the observer (closing geometry suspected)` |
| a receding source | `phase` is `RED_SHIFT` | the orange-red trace and the label `RED SHIFT · RECEEDING ▶▶` | `Radial readout: … (receding geometry suspected)` |
| a broadcast | `signal_type` is `BROADCAST` | the shape that R4 shows under `Broadcast` | `Modulation family: unresolved`. Only after a right answer, which is the button `Broadcast`, does it say `Directed broadcast` |
| the range | `distance` | – | `Range estimate: … (nominal … ly)` |

What the words mean:

- **The words come from what is shown,** and are typed here: `BLUE SHIFT` and `RED SHIFT` are parts of the scope's labels, `Radial readout`, `Range estimate` and `Threat profile` are the readout's, `Broadcast` is the analyzer's (T38). The arrows and the word after the dot are left out, so that the text has no part of a label that may be changed for its looks. If one of the words changes on the screen, it changes here by hand.
- **The colors are named with the label beside them,** for players who cannot tell the colors apart, as in R5. The trace of a Hunter is red whatever its shift; the section speaks of civilizations, and `PhasesIntro` says that a Hunter is always hostile.
- **"More likely"** holds for each sign with everything else equal: a blue shift, a broadcast or a shorter range never turns a threat into a harmless civilization, and in some cases it does the reverse (`signals.md` R7). A neutral shift counts like a receding one. The text names only the receding source as a sign of a harmless one, as the owner does, and makes no claim about a neutral one.
- **"A civilization"** is the subject of every sentence. A natural source is never a threat, whatever its shift and range, and `ShapesIntro` says what makes a civilization.
- **"Likely harmless":** one that is receding, is no broadcast and is farther than 9 light-years is a threat only with the aggressive trait, which one civilization in ten has.
- **"No reading is certain by itself"** speaks of each reading: blue, a broadcast or a short range alone never proves a threat, and receding, another shape or a long range never proves a harmless one. "By itself" is there because the words must be true. A civilization that is closing and a broadcast and at most 57 light-years away is a threat even if it is stealthy, so all signs together can be certain; the text does not say so (Open question 27).
- **"Whatever their signal looks like"** is the aggressive trait. **"Some that show these signs are harmless"** are those whose signs do not reach the limit, by distance or because they are stealthy. The text names neither trait (Open question 26).
- **"Can settle it":** the threat profile is always true. The probe and the spy can fail, and then add nothing (`SourcesNote`).
- **"Safe" is said of taking no action only,** and means what follows the colon. The turn still passes. A latent threat is what the play screen counts under `Latent threats`.
- **"It can add a latent threat"** is a threat met for the first time, by either of its two rolls. On a world that has returned, taking no action adds none; `WorldsReturn` says so. "The world can develop and come back" is the other half of the price; how and when stands under `Known worlds`.
- **The last sentence** is there because `WorldsListed` counts waiting as leaving alone. Without it a player could take "safe" to cover waiting after a miss, which keeps its roll for a harmless civilization.
- **`ThreatsStrike` is new in Stage 8b** and stands last. It follows the sentence on waiting, which is also about a harmless civilization, and "as well" joins the two.
- **"Destroying"** is a strike that hits, by a Relativistic Strike, a Dimensional Collapse or an emergency collapse alike. A miss is not meant: what follows one is the choice between waiting, which `ThreatsNoAction` covers, and an emergency collapse.
- **"Can add" and "may be seen"** are one roll, `STRIKE_HARMLESS_THREAT_CHANCE`. The text gives no figure, like the other chances of this section (Open question 30). When the strike was seen the log says so (`weapons.md` R9).
- **"The strike" of the second sentence** is the one of the first: a strike that destroys a harmless civilization. The sentence does not promise that suppression keeps every latent threat away. After a miss, waiting can still add one, and so does an emergency collapse that misses a threat, whether the target is suppressed or not. What suppressing means, and that a hive mind cannot be suppressed, is in `SourceSpy`.
- **"Costs no Internal Stability"** speaks of the strike. The strike ends the turn, and what the next turn does to the meter it does after any action (`internal_security.md`). The name is written as on the screen, so that nobody takes it for Universe Stability, which a Dimensional Collapse does lower.
- The text does not say that a natural source, a threat or a Hunter brings no such risk. "A harmless civilization" is the only case it names.
- **"Quiet" and "leave alone" are not used here.** In this manual a quiet world is one on the list that is not on the scope, so a civilization that sends no broadcast is called "not a broadcast"; and leaving alone includes waiting.
- **No formula, no score and no limit.** The texts do not say how much a sign counts, nor how near is near.

**Texts that were there before.** None changed in Stage 8: under its rule each is still true.
These were looked at then:

| Key | Why it stays |
|---|---|
| `Shape_BROADCAST`, `Phase_BLUE_SHIFT`, `Phase_RED_SHIFT` | they say what is seen, not what it means for the danger. R7d says that, once |
| `PhasesIntro` | a color still says nothing about the modulation. It makes no claim about threats other than Hunters |
| `SourceAnalyzer` | it does not say what a modulation means. R7d does |
| `SourceProbe`, `SourceSpy` | they say what is revealed. `ThreatsCertain` says what it is good for: settling the question |
| `SourcesNote` | the probe and the spy can still fail, and a failure still adds nothing |
| `WorldsListed` | a harmless civilization is still put on the list, by all three ways. It says nothing of safety |
| `WorldsThreats` | still true. "Only a threat develops and returns" is the rule of the list; `ThreatsNoAction` names the return as a price of sparing a threat, in half a sentence |
| `WorldsChances`, `WorldsStages` | the rules of known worlds do not change |
| `WorldsReturn` | taking no action on a world that has returned still adds no threat. It speaks of returned worlds only, and `ThreatsNoAction` of threats in general |
| `MapLimits` | a quiet world still looks the same whether or not it is a threat |

**None changes in Stage 8b either.** Every text was read against the new rule. No text spoke of
what a strike on a harmless civilization costs, so none became untrue, and none contradicts
`ThreatsStrike`:

| Key | Why it stays |
|---|---|
| `SourceSpy` | "adds no detection and leaves no trace in the sector" is still true. It does not claim to be the whole of it, and `ThreatsStrike` tells the rest where the reader has just met the risk (Open question 31) |
| `SourceProbe`, `SourcesNote` | they speak of what the probe and the spy do themselves. Neither can be seen, and neither raises detection |
| `ThreatsSigns`, `ThreatsHarmless` | who is a threat does not change |
| `ThreatsCertain` | a probe or a spy can still settle the question. `ThreatsStrike` now gives a reason to ask it before a strike |
| `ThreatsNoAction` | taking no action on a harmless civilization still makes no roll, on a threat it keeps both, and waiting after a failed strike keeps its roll, also for a harmless civilization. "Safe" is said of taking no action only, and `ThreatsStrike` does not use the word |
| `WorldsListed` | it lists the ways of leaving a civilization alone. One that is destroyed is not left alone, and being seen puts nothing on the list |
| `WorldsThreats`, `WorldsChances` | growth and returning do not change |
| `WorldsStages` | "a hit raises detection more" is detection, not a latent threat |
| `WorldsReturn` | a world that comes back is always a threat, so destroying it is never seen in this sense. "No new threat is added" speaks of taking no action |
| `MapOpening`, `MapSpace`, `MapWorlds`, `MapSignal`, `MapLimits` | the map has no mark for a strike that was seen, and none of them says so or otherwise |
| `TracesLeft`, `TracesCost` | a trace is left and paid for as before, whether the strike was seen or not. They speak of detection only |
| `TracesNone` | it speaks of traces only. A suppressed strike still neither pays nor leaves one |
| `TracesSeen` | it tells how traces are shown. Its key is a node name, and the player does not read it |
| the texts of R4, R5 and R6 | they are about the scope and the analyzer, and say nothing of strikes, other than that a failed one waits for a decision |

**All texts.** With the title `Field Manual` and the button `Close`, R4 to R7d are
every word of the manual. There are no tooltips. No text uses the word "loyalty":
the meter is called Internal Stability everywhere (`hub/roadmap.md`, Stage 6b). The manual
speaks of it once, in the last sentence of `ThreatsStrike`, by that name, and does not explain
the meter (Open question 32). It does not explain the turn report, the income or
the log either. `templates()` has 51 entries,
in the order of the page (R8), so those of R7d stand between `SourcesNote` and `WorldsHeading`:

| Entries | Number | Go to |
|---|---|---|
| the "key and node" texts of R4 (2), R5 (2), R6 (7), R7 (3), R7a (6), R7b (6), R7c (5) and R7d (6) | 37 | the node with the name of the key |
| the lines of the shapes | 6 | `ShapeLine` inside the node of the key (R8) |
| the meanings of the phases | 4 | `PhaseMeaning` inside it |
| what each source reveals | 3 | `SourceReveals` inside it |
| `SourceAnalyzerName` | 1 | `SourceName` inside `SourceAnalyzer` |

`Field Manual` and `Close` stand in the scene.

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
               ├─ SourcesNote
               ├─ ThreatsHeading, ThreatsSigns, ThreatsHarmless, ThreatsCertain, ThreatsNoAction, ThreatsStrike
               ├─ WorldsHeading, WorldsListed, WorldsThreats, WorldsChances, WorldsStages, WorldsReturn
               ├─ MapHeading, MapOpening, MapSpace, MapWorlds, MapSignal, MapLimits
               └─ TracesHeading, TracesLeft, TracesCost, TracesNone, TracesSeen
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
| The eight headings | font size 18 |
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
| `ManualTitle`, the eight headings, `ShapeName`, `SourceName` | `Label` | none: the default font, in Text |
| `ShapesIntro`, `ShapeLine`, `PhasesIntro`, `PhaseMeaning`, `SourcesIntro`, `SourceReveals`, `SourcesNote`, the six `Analyzer…` texts, the five `Threats…`, the five `Worlds…`, the five `Map…` and the four `Traces…` texts under their headings | `Label` | none: the same |
| `PhaseLabel` | `Label` | none: the default font. Its color is the scope's (R5), set on the node |
| `Close` | `Button` | none: an ordinary button |
| The bar of `Scroll` | `VScrollBar` | none |
| `ShapeScope`, `PhaseSample` | – | the scope's own colors (R4, R5), which are not part of the palette and do not change |

- **No text of the manual is in the console font.** Its numbers stand inside sentences, and a number in a sentence keeps the font of the sentence (`console_theme.md` R4). There is no primary button.
- The font sizes above are set on the nodes. The scene holds no color. The only colors the script sets are the two it reads from `ScopeTrace.theme`.

**Measured** in Godot 4.8 with the shared theme, the looks above and the texts of R4
to R7d, in a trial that is not part of the repository. `ManualLayout` needs 980×72.

| Window | `Scroll` | `ShapeScope` | Both rows of shapes end at y | Height of `Page` | It scrolls by |
|---|---|---|---|---|---|
| 1280×720 | 1248×648, from y 56 | 400×150 | 365 and 624 | 2334 | 1686 |
| 1920×1080 | 1888×1008 | 614×150 | 319 and 555 | 1958 | 950 |
| 2560×1440 | 2528×1368 | 827×150 | 319 and 555 | 1797 | 429 |

At 1280×720 `Scroll` ends at y 704, so all six shapes are in view when the manual
opens. The sections on threats, on known worlds, on the map and on traces are below them and
move nothing above them.

**The section on threats,** from the top of its heading to the end of `ThreatsStrike`, is
258, 212 and 166 high at the three sizes; with the 8 above it, it adds 266, 220 and 174 to the
page. Its heading is 26 high. The lines of its five texts, in order: 2, 1, 2, 2 and 2 at 1280×720;
2, 1, 1, 2 and 1 at 1920×1080; one each at 2560×1440. No other text has more or fewer lines than
before. At 1280×720 the whole section is in view after Page Down pressed twice, and not after
End; at the two larger sizes it is in view after End.

**The section on traces,** from the top of its heading to the end of `TracesSeen`, is 207,
161 and 138 high at the three sizes; with the 8 above it, it adds 215, 169 and 146 to the
page. Its heading is 26 high. The lines of its four texts, in order: 2, 2, 1 and 2 at
1280×720; 1, 1, 1 and 2 at 1920×1080; one each at 2560×1440. The longer `SourceSpy` needs no
line more at any of them. This section and the one on the map are both whole in view after End
at all three sizes. On the way down with Page Down at 1280×720 both
are in view at the third press, which reaches the end; at the two larger sizes the first press reaches
the end, with both in view.

**The section on the map,** from the top of its heading to the end of `MapLimits`, is
281, 212 and 166 high at the three sizes; with the 8 above it, it adds 289, 220 and
174 to the page. Its heading is 26 high. The lines of its five texts, in order: 2, 1, 2,
3 and 2 at 1280×720; 1, 1, 2, 2 and 1 at 1920×1080; one each at 2560×1440. At 1280×720
the whole section is in view after End.

Before Stage 8b the page was 2283, 1930 and 1769 high and scrolled by 1635, 922 and 401;
`ThreatsStrike` with the 8 above it adds 51, 28 and 28.
Before Stage 8 the page was 2068, 1738 and 1623 high and scrolled by 1420, 730 and 255.
Before Stage 7b the page was 1853, 1569 and 1477 high and scrolled by 1205, 561 and 109.
Before Stage 7 it was 1564, 1349 and 1303 high and scrolled by 916, 341 and
nothing. So at 2560×1440 the page scrolls since Stage 7, which it did not before. Without the
section on known worlds as well it was 1275, 1129 and 1106 high.

Before Stage 6b the page was 1518, 1326 and 1280 high, and at 1280×720 the rows of
shapes ended at 342 and 601. Two texts have become a line longer. `ShapesIntro` has
two lines at 1280×720, which moves the shapes down by 23, and one at the larger
sizes. `WorldsChances` has three lines at 1280×720 and two at the others.

The theme changes none of the figures above the section on known worlds: the same measurement
without the theme gave the same before Stage 6. Side margins of a button from 3 to 12
were tried then and change nothing, and neither do upper and lower margins up to 6.
With 8, `Close` is 36 high and all below it moves down by 4; the shapes then end at
y 628, and all six are still in view.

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
- Escape does nothing (Open question 3), and neither does M: the manual handles neither key. That M does not open the map behind the open manual is for the play screen (`main_screen.md`).
- The mouse wheel and the scroll bar work as in any `ScrollContainer`, also with the pointer over a scope or a text.

## Numbers

This spec adds no number to the rules. The eleven that are shown are in R3; the five
of known worlds belong to `known_worlds.md`, and the two of traces to `weapons.md`. The constants behind R7d are
not shown and not read: `THREAT_SCORE_LIMIT` 85 (`signals.md`), `INACTION_THREAT_CHANCE` 0.35 and
`SPARE_CIV_THREAT_CHANCE` 0.45 (`archive.md`), `FAILURE_WAIT_THREAT_CHANCE` 0.55 and
`FAILURE_WAIT_CIV_CHANCE` 0.35 (`weapons.md`), and `STRIKE_HARMLESS_THREAT_CHANCE` 0.5
(`weapons.md`). The sizes of
R8 and the 40 pixels of R10 belong to the layout and stand beside the code that
uses them, not in `balance.gd`.

## What each statement rests on

| Statement | Rule |
|---|---|
| The shape shows the modulation; the color shows how the source moves and nothing about the modulation | `scope.md` R4, R7 |
| A shape alone never proves a civilization; natural noise and simple pulses are never one; the other three are one exactly when the origin is a habitable planet | `signals.md` R6. The readout names the true origin, `signals.md` R12 |
| The description of each shape | `scope.md`, "What the player sees and does", and R4; for a varied trace R15 |
| Signals with the same modulation differ in how fast and how high the trace swings; the kind of shape is what counts | `scope.md` R15: the frequency and the amplitude of each signal, and that the families stay distinct |
| No ordinary signal has an echo decay, so that answer is always wrong | `signals.md` R3, R4; `analyzer.md` R3 |
| It belongs to an anomaly, and the scope does not show those | `anomalies.md`, the ghost signal's fields; `scope.md` R8 |
| Blue, red and neutral shift | `signals.md` R3 |
| Blue squeezes some waves, red stretches them; the shape stays the same kind | `scope.md` R2, R4: the factor is 1.22 and 0.78, and changes `NATURAL`, `COMPLEX` and `BROADCAST` only |
| A Hunter shows a red alert whatever its shift, and is hostile whatever its shape | `scope.md` R7; `signals.md` R9 |
| The anomalous shift is on no ordinary signal, belongs to anomalies, and is not seen | `signals.md` R3; `anomalies.md`; `scope.md` R8 |
| The button and a click on the scope both show the bars | `main_screen.md` R15, R17 |
| The analyzer costs no resources and does not end the turn | `analyzer.md` R8, R9, R12 |
| Attempts; fresh noise for each; closed when they are used up | `analyzer.md` R2, R6, R7 |
| A wrong answer: an attempt, detection, and the end of the run at the limit | `analyzer.md` R9; `turn_and_endings.md` R6 |
| A right answer: the modulation, the technosignature, a turn off research | `analyzer.md` R8, R11; `research_and_upgrades.md` R7 |
| Distant signals are noisier | `analyzer.md` R4 |
| Closed on an anomaly, on a Hunter, and while a failed strike waits | `analyzer.md` R7 |
| What the probe and the spy reveal; a failure adds nothing | `reconnaissance.md` R5, R10 |
| The spy suppresses the target until the next signal | `reconnaissance.md` R13 (suppression), R11 (when it is cleared) |
| A strike that succeeds on a suppressed target adds no detection | `weapons.md` R6 (the detection increase of a strike), R8 |
| Such a strike leaves no trace in the sector | `weapons.md` R17; `reconnaissance.md` R13; `hub/decisions.md`, "Rules for sectors" |
| The spy cannot suppress a hive mind | `reconnaissance.md` R12, R13 (the Quantum Spy and a hive mind) |
| The probe and the spy cost resources, can fail, and learn nothing from a Hunter | `reconnaissance.md` R5, R8 |
| Neither ever raises detection | `reconnaissance.md` R2, R5; `weapons.md` R6 |
| The base cost of the spy, and that the cost rises with distance | `weapons.md` R4 (cost) and its "Numbers" |
| What is learned stays until the next signal | `reconnaissance.md` R11; `analyzer.md` R8 |
| **`ThreatsSigns`** | |
| A closing source, a broadcast and a short range each make a civilization more likely to be a threat | `signals.md` R7: +30 for `BLUE_SHIFT`, +30 for `BROADCAST`, and (100 − distance) / 2; `hub/decisions.md`, "Who is a threat" |
| A closing source has a blue trace, labeled BLUE SHIFT | `scope.md` R7 |
| The Radial readout line speaks of closing geometry | `signals.md` R12, the radial readout of `BLUE_SHIFT` |
| A broadcast has the shape that the answer button calls Broadcast | `scope.md` R4; `analyzer.md` R3 |
| The range is on the Range estimate line | `signals.md` R12 |
| **`ThreatsHarmless`** | |
| A far, receding civilization that is not a broadcast is likely harmless | `signals.md` R7, the short table: with neither sign a threat at distance 9 or less only, or if aggressive |
| A receding source has an orange-red trace, labeled RED SHIFT | `scope.md` R7 |
| **`ThreatsCertain`** | |
| No reading is certain by itself | `signals.md` R7: no value of the phase, the signal type or the distance alone decides |
| Some civilizations are threats whatever their signal looks like | `signals.md` R7, step 2: `AGGRESSIVE` |
| Some that show these signs are harmless | `signals.md` R7, examples 1, 5, 8, 13, 15 and 16: the limit, and `NATURALLY_STEALTHY` |
| A probe or a spy that succeeds can settle it, on the Threat profile line | `reconnaissance.md` R10: the line is `is_threat` in words |
| **`ThreatsNoAction`** | |
| Taking no action on a harmless civilization adds no latent threat | `archive.md` R6, steps 3 and 4: no roll for a signal that is not a threat; `hub/decisions.md`, "Who is a threat" |
| Taking no action on a threat can add a latent threat | `archive.md` R6, steps 3 and 4: `INACTION_THREAT_CHANCE`, then `SPARE_CIV_THREAT_CHANCE` |
| The world can develop and come back | `known_worlds.md` R5, R7 |
| Waiting it out after a failed strike can add a latent threat even for a harmless civilization | `weapons.md` R11, Wait It Out, step 4: `FAILURE_WAIT_CIV_CHANCE` |
| **`ThreatsStrike`** | |
| Destroying a harmless civilization can add a latent threat | `weapons.md` R9, case 2, item 4: one roll, `STRIKE_HARMLESS_THREAT_CHANCE`; `hub/roadmap.md`, Stage 8b, "may add a latent threat" |
| The reason is that the strike may be seen | `hub/decisions.md`, "A strike that is seen"; `weapons.md` R9, "When a strike can be seen" |
| On a target that a Quantum Spy has suppressed, the strike is not seen and adds none | `weapons.md` R9, "A suppressed strike is not seen": no roll; `reconnaissance.md` R13 for suppressed; `hub/roadmap.md`, Stage 8b, "A suppressed strike is not seen" |
| Destroying a harmless civilization costs no Internal Stability | `weapons.md` R9, case 2, item 4; `hub/roadmap.md`, Stage 8b, "It no longer costs stability". The name of the meter: `main_screen.md`, `InternalMeter` |
| **`WorldsListed`** | |
| A civilization goes on the list after no action, after waiting out a failed strike, and after an emergency collapse that misses | `known_worlds.md`, when a world is added |
| Natural sources, Hunters and anomalies never go on it | `known_worlds.md`, when a world is added |
| **`WorldsThreats`** | |
| Only a threat develops and returns; a harmless world stays quiet for the rest of the run | `known_worlds.md`, growth and returning; `hub/decisions.md`, "Worlds that remember" |
| The list does not say which kind a quiet world is | `known_worlds.md`, what the interface gets; `main_screen.md`, the panel |
| **`WorldsChances`** | |
| The three stages and their order | `known_worlds.md`, the record |
| The chance to move up a stage each turn, until advanced | `known_worlds.md`, growth |
| A threat comes back to show each new stage, then stays away until the next | `known_worlds.md`, when a world is due, and returning; `hub/decisions.md`, "After the Stage 6 playtest" |
| Only an advanced world keeps coming back | the same |
| The chance that a threat with a new stage returns in place of an ordinary signal, whatever the number of such threats | `known_worlds.md`, returning, line a |
| If there is none, the chance that an advanced world returns | `known_worlds.md`, returning, line b |
| **`WorldsStages`** | |
| A world that comes back is developing or advanced | `known_worlds.md`, returning |
| Every strike on it costs more, by the same share for both stages | `known_worlds.md`, what a strike on a returning world costs |
| An advanced world is powerful | `known_worlds.md`, the returning signal |
| A powerful target is harder to hit, and a hit raises detection more, as a rule | `weapons.md` R5, R6 |
| An advanced world adds to detection every turn until it is destroyed, on the scope or not | `known_worlds.md`, broadcasting |
| **`WorldsReturn`** | |
| A return is another chance, at a higher price | `hub/decisions.md`, "Worlds that remember"; `known_worlds.md`, cost and the returning signal |
| A world that comes back is always a threat | `hub/decisions.md`, "A return is honest information"; `known_worlds.md`, returning |
| No action on it adds no new threat, and the world stays on the list | `known_worlds.md`, taking no action on a returning world; `archive.md` |
| A destroyed world never returns | `known_worlds.md`, what a strike does |
| **`MapOpening`** | |
| During a run the `Map` button beside `Field Manual`, or the M key, opens the map | `hub/roadmap.md`, Stage 7, "The view"; `main_screen.md`, the Map button and the key M |
| It is a chart of the run so far | `hub/decisions.md`, "The galactic map": "the map is the record of the whole run" |
| Close, M or Escape goes back to the run | `hub/roadmap.md`, Stage 7, "The view"; `galactic_map.md` R11 |
| Opening it does not end the turn and changes nothing | the same |
| Nothing can be done to a world from it | `hub/roadmap.md`, Stage 7, "Hovering a marker"; `galactic_map.md` R8 |
| **`MapSpace`** | |
| The listening post is at the center | `hub/decisions.md`, "The galactic map", "A radial chart"; `galactic_map.md` R5 |
| The rings mark equal steps of distance | the same: 25, 50, 75 and 100 light-years |
| The sectors are named like a compass, with N at the top | the same; `signals.md` R14 |
| The readout names the sector of a signal | `hub/roadmap.md`, Stage 7, "Eight sectors"; `signals.md` R12 |
| **`MapWorlds`** | |
| The map shows whether a known world is quiet, has returned or is destroyed | `hub/roadmap.md`, Stage 7, "The markers"; `galactic_map.md` R2, R7 |
| A world that has returned is marked by the stage it last showed | the same; `galactic_map.md` R2: `seen_stage`, never `stage` |
| A civilization destroyed before it was ever a known world has a mark too | `hub/decisions.md`, "The galactic map", "Worlds struck on first contact"; `galactic_map.md` R2 |
| A world stands at the distance at which it was last read, which may be a little off | `hub/roadmap.md`, Stage 7, "A marker never shows more"; `galactic_map.md` R2; the error of a reading: `signals.md` R4, R12 |
| **`MapSignal`** | |
| The signal on the scope has a mark of its own, also when it is a known world that has returned | `hub/roadmap.md`, Stage 7, "The markers"; `galactic_map.md` R2 |
| The mark is stretched over the estimated range until a successful Stealth Probe or a right answer verifies the range | `hub/decisions.md`, "The galactic map", "The current signal's marker"; `galactic_map.md` R3, R6 |
| Then it is sharp | the same; `galactic_map.md` R3, R7 |
| A Quantum Spy does not verify the range | `galactic_map.md` R3 |
| A Hunter comes closer to the center each turn, and its mark shows the turns left | `hub/roadmap.md`, Stage 7, "The markers"; `galactic_map.md` R4, R7 |
| **`MapLimits`** | |
| The legend shows what each mark means, and pointing at a mark shows a line about it | `hub/roadmap.md`, Stage 7, "The markers" and "Hovering a marker"; `galactic_map.md` R8, R10 |
| A quiet world looks the same whether or not it is a threat | `hub/decisions.md`, "The galactic map", "The map never tells the player more"; `galactic_map.md` R13 |
| A natural source is on the map only while it is on the scope | `hub/decisions.md`, "The galactic map", "Natural signals"; `galactic_map.md` R2 |
| An anomaly is never on it | `galactic_map.md` R2 |
| **`TracesLeft`** | |
| A strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter | `hub/roadmap.md`, Stage 7b, "A trace"; `weapons.md` R17, the table of what leaves a trace |
| A miss leaves none | the same |
| How many turns a trace is live, the turn of the strike included | `hub/roadmap.md`, Stage 7b, "A trace"; `weapons.md` R17, "When a trace is live" |
| **`TracesCost`** | |
| Each live trace adds to the next strike that hits in that sector, and to later ones while it is live | `hub/roadmap.md`, Stage 7b, "The cost"; `weapons.md` R17: no entry is removed |
| It comes on top of what the strike adds by itself | the same; `weapons.md` R6, R17, steps 3 and 4 |
| Every strike weapon counts alike, the emergency collapse included | `hub/roadmap.md`, Stage 7b, "Every strike weapon counts alike"; `weapons.md` R17 |
| **`TracesNone`** | |
| A strike on a suppressed target pays nothing for traces and leaves none | `hub/roadmap.md`, Stage 7b, "A suppressed strike is silent here too"; `weapons.md` R17; `reconnaissance.md` R13 |
| A strike on a Hunter neither pays nor leaves one | `hub/roadmap.md`, Stage 7b, "A trace" and "The cost"; `weapons.md` R17 |
| **`TracesSeen`** | |
| When the signal's sector has live traces, the sector line of the readout tells how many and what a hit would add | `hub/roadmap.md`, Stage 7b, "The readout"; `main_screen.md` R4, "Live traces in the sector line"; `weapons.md` R17, `live_count` and `detection_on_hit` |
| For a Hunter it tells neither | `main_screen.md` R4: a Hunter's line is always the sector alone; `weapons.md` R17: a strike on a Hunter neither pays nor leaves a trace |
| The map shades each sector with a live trace | `hub/roadmap.md`, Stage 7b, "The map shades each sector"; `galactic_map.md` R14 |
| Pointing at a free place in such a sector tells how many traces it has and when the next fades | the same; `galactic_map.md` R14, the line for a warm sector |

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
11. **Everything fits without scrolling,** as in a window still higher than 2560×1440, where the page has scrolled a little since Stage 7. The scroll bar has nothing to move, and the scroll keys do nothing.
12. **The font has no `◀`, `▶` or `▲`.** As in `scope.md`, edge case 6.
13. **The scene is run by itself.** It shows nothing, because the manual starts hidden. A test calls `open()`.
14. **During a run with known worlds,** with a returning world on the scope or without. The manual says what it always says, and names no world and no stage of one. After closing, the list, the scope and the choices are the same.
15. **On the title screen, or with an empty list.** The sections on known worlds, on the map and on traces are there all the same.
16. **The owner sets a chance or the multiplier finer than a whole percent.** The manual shows it rounded: 0.125 as 13%, 0.004 as 0%. The rule still uses the exact value.
17. **The map and the manual.** They are never open together: each hides the content of the play screen with the other's button (`main_screen.md`). The manual shows nothing of the map's present marks, and reading it changes none.
18. **The rings or the sectors change,** in their number or their distances. The manual stays true as long as the steps are equal and the names are those of a compass.
19. **During a run with live traces.** The manual names no sector that has one and no count. Reading it takes no turn, so no trace fades meanwhile. With a Hunter on the scope from a sector with live traces the readout gives no count and the map shades the sector, as `TracesSeen` says.
20. **The owner changes the 5 or the 10 of the traces.** Both show the new value by themselves, and the sentences stay right for any whole number from 1 up.
21. **The owner changes the limit or a weight of the threat score.** The section stays true as long as the three signs count toward a threat, the aggressive trait alone is enough, and a far, receding civilization without a broadcast stays under the limit. T39 tells when it does not.
22. **A returned world, a Hunter or an anomaly is on the scope.** The section speaks of civilizations met for the first time. The readout says that a world has returned, and it is always a threat, however far and receding (`WorldsReturn`). A Hunter is always hostile (`PhasesIntro`).
23. **The manual is read while a failed strike waits for its choice.** The player finds "safe" for taking no action and, in the same text, that waiting is another matter. Do Nothing cannot be pressed then.
24. **The owner changes the chance of being seen.** The text stays true for every value above 0 and below 1. At 1, which the owner may still choose (`hub/decisions.md`, "A strike that is seen"), "can" and "may" would be too weak, and at 0 the text would be untrue. T44 fails at both, and the text is then revised.
25. **A harmless hive mind.** The spy cannot suppress it, so a strike that destroys it can be seen, also after a spy that succeeded. The text says "has suppressed", not "has spied on", and `SourceSpy` names the exception.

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
| T4 | R3 to R7d | Open a manual; compare every text with the tables, written out in the test with today's numbers. The one exception is the spy's cost in `SourcesNote`, which the test takes from `Balance.QUANTUM_SPY_BASE_COST` | All equal, character for character, and in the order of R8: the 37 texts, the six lines, the four meanings, the three names and what each reveals, `Field Manual` and `Close`. There is no other text, no tooltip, and exactly one `Button` |
| **Numbers** | | | |
| T5 | R3 | `numbers()`; then `fill` each of `templates()` with `numbers()` and compare with the open manual | Exactly the eleven keys of R3, each value an `int`. Seven equal their constant in `Balance`. `KNOWN_WORLD_GROWTH_CHANCE`, `KNOWN_WORLD_RETURN_CHANCE` and `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` equal `roundi(100 * …)` of theirs, and `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` equals `roundi(100 * (… - 1))` of its own; the test works these out itself, without `percent`. `templates()` has 51 entries, and each filled one is the text of its node |
| T6 | R3 | `fill` the templates `AnalyzerAttempts`, `AnalyzerWrong`, `SourcesNote`, `WorldsChances`, `WorldsStages`, `TracesLeft` and `TracesCost` with 7, 33, 444, 68, 3, 44, 12, 66, 5, 9 and 21 for the eleven names in the order of R3 | `Attempts on each signal: 7. Each attempt …`, the rest as in R6; `A wrong answer uses up an attempt and raises detection by 33. If that takes detection to 444, the run is over.`; `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is 68 resources, and it rises with distance.`; `A threat goes from emerging to developing to advanced. Each turn it moves up a stage with a chance of 3%, until it is advanced. It comes back to show each new stage, and then stays away until the next. Only an advanced world keeps coming back. On a turn that would bring an ordinary signal, the chance that a threat with a new stage to show returns instead is 44%. If there is none, the chance that an advanced world returns is 12%.`; `A world that comes back is developing or advanced, and every strike on it costs 66% more than usual. An advanced world is also powerful: as a rule a strike on it misses more often, and a hit raises detection more. Until it is destroyed, an advanced world adds 5 to detection every turn, whether it is on the scope or not.`; `A strike that hits leaves a trace in the sector of its target, whatever the target was, except a Hunter. A miss leaves none. How many turns a trace is live, counting the turn of the strike itself: 9.`; `Each live trace adds 21 detection to the next strike that hits in that sector, and to any later strike that hits there while the trace is live. This comes on top of what the strike adds by itself. Every strike weapon counts alike, the emergency collapse included.` |
| T7 | R3 | **The numbers are not typed again.** Look through every value of `templates()`, every string in `field_manual.gd`, and every `text = ` in `field_manual.tscn`. Then look in the code of `field_manual.gd`, without comments and strings, for the eleven constants | No string or text contains a digit, or one of these as a whole word in any case: zero, one, two, three, four, five, six, seven, eight, nine, ten, hundred, once, twice, first, second, both, double, half, third, quarter, twenty. The code contains `Balance.` followed by each of the eleven names |
| T23 | R3 | `percent` of 0.0, 0.07, 0.10, 0.125, 0.20, 0.29, 0.50, 1.0, 1.15 − 1.0 and 1.25 − 1.0 | 0, 7, 10, 13, 20, 29, 50, 100, 15, 25 |
| T24 | R7a | Read the three stage names where the rules keep them (`known_worlds.md`), and look for each as a whole word in the template `WorldsChances`; look for the second and third in `WorldsStages` too | Each is there, and in `WorldsChances` they stand in the order of the stages |
| T25 | R7a | Open a manual; look through every text for `loyal`, in any case | None has it |
| **The section on the map** | | | |
| T26 | R7b | The six keys of `templates()` before the last five. Open a manual; read the names of the children of `Page`, and look for each of the six keys among the names of all nodes and for each of the six texts of R7b, written out in the test, among every text | The keys are `MapHeading`, `MapOpening`, `MapSpace`, `MapWorlds`, `MapSignal`, `MapLimits`, in this order. Among the children of `Page` these six follow straight after `WorldsReturn`, in this order. Each name is there once. Each text is, letter for letter, the whole text of exactly one node, the one with the name of its key |
| T27 | R3, R7b | Look through the six templates of R7b for a digit, for the words of T7 and for `{` | None has any of them |
| T28 | R7b, R8, R10 | **Real input,** at 1280×720. Open a manual, two frames; send End. Then send Home, and Page Down until the position no longer changes, two frames after each | After End all six nodes lie whole inside `Scroll`. On the way down with Page Down each of the six lies whole inside `Scroll` at one stop at least |
| T29 | R7b | Read the texts of `MapButton` and `FieldManualButton` on the play screen, and the labels of the probe and the spy in `Ids.WEAPON_LABELS` | `MapOpening` contains `the {text of MapButton} button beside {text of FieldManualButton}`. `MapSignal` contains both labels |
| **The section on traces** | | | |
| T30 | R7c | The last five keys of `templates()`. Open a manual; read the names of the children of `Page`, and look for each of the five keys among the names of all nodes and for each of the five texts of R7c, written out in the test with today's numbers, among every text | The keys are `TracesHeading`, `TracesLeft`, `TracesCost`, `TracesNone`, `TracesSeen`, in this order. The last children of `Page` are `MapLimits` and then these five. Each name is there once. Each text is, letter for letter, the whole text of exactly one node, the one with the name of its key |
| T31 | R3, R7c | List every `{…}` in the five templates of R7c | `{SECTOR_TRACE_TURNS}` once, in `TracesLeft`, and `{SECTOR_TRACE_DETECTION}` once, in `TracesCost`. No other |
| T32 | R7c, R8, R10 | **Real input,** as T28 | After End all five nodes lie whole inside `Scroll`. On the way down with Page Down each of the five lies whole inside `Scroll` at one stop at least |
| T33 | R7c | **The numbers mean what the rule does.** By hand: an ordinary signal on the scope that is neither a Hunter nor suppressed, and in `sector_traces` one entry with its sector and turn 3. Let n be `numbers()["SECTOR_TRACE_TURNS"]`. For each turn from 3 to 3 + n, set the turn and read `SectorTraces.live_count` for the sector and `SectorTraces.detection_on_hit` | On the n turns from 3 to 2 + n the count is 1 and the detection equals `numbers()["SECTOR_TRACE_DETECTION"]`. On turn 3 + n both are 0 |
| T34 | R7, R7c | Look for the label of the spy in `Ids.WEAPON_LABELS` in `TracesNone`, and for `leaves no trace in the sector` in `SourceSpy` | Both are there |
| **The section on threats** | | | |
| T35 | R7d | Read the keys of `templates()`. Open a manual; read the names of the children of `Page`, and look for each of the six keys of R7d among the names of all nodes and for each of its six texts, written out in the test, among every text | In both lists `SourcesNote` is followed by `ThreatsHeading`, `ThreatsSigns`, `ThreatsHarmless`, `ThreatsCertain`, `ThreatsNoAction`, `ThreatsStrike` and then `WorldsHeading`. Each name is there once. Each text is, letter for letter, the whole text of exactly one node, the one with the name of its key |
| T36 | R3, R7d | Look through the six templates of R7d for a digit, for the words of T7, for `{` and `%`, and for the whole words `quiet` and `alone` in any case | None has any of them |
| T37 | R7d | Open a manual; look through every text for these as whole words in any case: score, scores, scored, scoring, limit, limits, threshold, thresholds, formula, formulas, point, points | None has any of them |
| T38 | R7d | **The words are those of the screen.** Work out `Signals.readout` for a `BLUE_SHIFT` signal and its text by `ReadoutFormat.signal_bbcode`, once with the block of a successful probe. Read `Analyzer.ANSWER_LABELS`, `Ids.WEAPON_LABELS`, and `ScopeTrace.theme(phase, false)` for blue and red | The readout has the labels `Radial readout`, `Range estimate` and `Threat profile`, each followed by a colon; `ThreatsSigns` contains `the Radial readout line` and `the Range estimate line`, and `ThreatsCertain` `the Threat profile line`. `closing geometry` is in the radial readout and in `ThreatsSigns`. `ThreatsSigns` contains `calls ` and the answer label of `BROADCAST`. The scope's label for blue contains `BLUE SHIFT` and that for red `RED SHIFT`; `ThreatsSigns` contains `labeled BLUE SHIFT`, `ThreatsHarmless` `labeled RED SHIFT`. `ThreatsCertain` contains the labels of the probe and the spy |
| T39 | R7d | **The signs mean what the rule does,** by `Signals.is_threat_for`, for civilizations put together by hand: the three phases, the three signal types of a civilization, distances 1 to 100, with no trait, with `NATURALLY_STEALTHY` and with `AGGRESSIVE`. For each, compare it with the same one with blue shift, with `BROADCAST`, and one light-year nearer | No threat becomes harmless by any of the three changes, and each of the three makes a threat of at least one that was harmless. Without a trait, red shift, no `BROADCAST` and distances 50 to 100: none is a threat; with `AGGRESSIVE` all are. Without a trait these are harmless although they show a sign: blue, `COMPLEX`, 100; red, `BROADCAST`, 100; red, `COMPLEX`, 20 |
| T40 | R7d | **Safe means safe.** A civilization on the scope by hand, turn 5, uncatalogued, `known_world` 0. For each of the seeds 1 to 100, with a fresh state: `Archive.take_no_action` with `is_threat` false; the same with `is_threat` true; and `Strikes.choose_after_failure` with `WAIT_IT_OUT` and `is_threat` false, with the choice pending. Add up by how much `threats_remaining` rises in each of the three | 0 for the harmless one spared. Above 0 for the threat spared, and above 0 for the harmless one after waiting |
| T41 | R7d | Split every template into sentences and list those with a word that begins with `safe`, in any case. Look in `ThreatsNoAction` for the sentence that begins `Waiting it out after a failed strike` | Exactly two, both in `ThreatsNoAction`: they begin `Taking no action on a harmless civilization is safe` and `Taking no action on a threat is not safe`. The third sentence is there and contains `can add a latent threat even when the civilization is harmless` |
| T42 | R7d, R8, R10 | **Real input,** at 1280×720. Open a manual, two frames; send Page Down until the position no longer changes, two frames after each | Each of the six nodes of R7d lies whole inside `Scroll` at one stop at least |
| T43 | R7d | **The text on destroying a harmless civilization.** Read the keys of `templates()`. Open a manual; read the names of the children of `Page`, and look for the text of `ThreatsStrike`, written out in the test, among every text | In both lists `ThreatsStrike` stands between `ThreatsNoAction` and `WorldsHeading`. The text is, letter for letter, the whole text of exactly one node, the one of that name |
| T44 | R7d | **It is true of the rule.** A harmless civilization on the scope by hand: distance 50, `COMPLEX`, `RED_SHIFT`, `FRAGILE`, so that no strike can miss. Turn 5, resources 5,000, internal stability 80, `known_world` 0. For each of the seeds 1 to 100, with a fresh state and a fresh generator: `Strikes.strike` with `RELATIVISTIC_STRIKE`; the same with `DIMENSIONAL_COLLAPSE`; and `Strikes.choose_after_failure` with `EMERGENCY_COLLAPSE`, with the choice pending. Then all of it again with the spy's state set to `SUCCEEDED`. The next turn is not started. For each of the six add up by how much `threats_remaining` rises | Every strike hits: confirmed strikes is 1. Each single rise is 0 or 1. Not suppressed: for each of the three kinds the sum is above 0 and below 100. Suppressed: 0 for each. Internal stability is 80 after every one of the 600 strikes |
| T45 | R7d | **It says the three things, in the words of the screen.** Split `ThreatsStrike` into sentences. Read the label of the spy in `Ids.WEAPON_LABELS` and the heading of `InternalMeter` in `scenes/main_screen.tscn`. Open a manual; look through every text for `stability`, in any case | Three sentences. The first begins `Destroying a harmless civilization can add a latent threat` and contains `the strike may be seen`. The second contains the label of the spy, `suppressed`, `is not seen` and `adds none`. The third is `Destroying a harmless civilization costs no ` with the heading of the meter and a full stop. Only `ThreatsStrike` has `stability` |
| **Opening and closing** | | | |
| T8 | R2 | Add an instance and do not open it; wait two frames | `visible` is false. `Page` has no children. Every text is `Field Manual` or `Close` |
| T9 | R2, edge cases 1, 2 | Count `closed`. `close()`; `open()`; two frames; scroll to 200; `open()`; press `Close`; `close()`; send `pressed` from `Close` by code | After the first `close()` the count is 0. The second `open()` leaves the scroll position at 200. After the press the manual is hidden and the count is 1, and it stays 1. When `closed` arrives, `visible` is already false |
| T10 | R2, edge case 3 | Open, two frames, scroll to 200, close, open, two frames | The scroll position is 0 and `Close` has the focus. The nodes in `Page` are the same objects as before: six in `Shapes`, four `Phase_` rows |
| T11 | R9 | A still manual. For each scope: `advance(1)`; close and `advance(1)`; open and `advance(1)` | `scroll_value()` is 0 at first, then 0.545455, 0.545455 and 1.090909, give or take 0.0001 |
| **Input** | | | |
| T12 | R10 | Open a manual, two frames. Send Tab, Left, Right, Escape, M. Then Down, Down, Up, End, Down, Home, Page Down | After each, `Close` has the focus and the manual is open. The first five leave the position at 0. Then it is 40, 80, 40, the end, the end, 0, and the smaller of the height of `Scroll` less 40 and the end. "The end" is the bar's `max_value` − `page` |
| T13 | R10 | Open a manual and send Enter; open it and send Space. Now that it is closed, send Down and Enter | Closed each time, `closed` sent twice in all. The last two keys do nothing |
| T14 | R8, R10 | Behind the manual, in the same window and before it in the tree, put a `Button` as large as the window. Open the manual and send a click at (600, 200), one at (4, 4), and a turn of the wheel at (600, 200) | The button is never pressed. The wheel moves the page down |
| **Layout** | | | |
| T15 | R8 | Open a manual at 1280×720, 1920×1080 and 2560×1440 | Every name in the tree of R8 is found. The manual and `Background` are as large as the window, and the `panel` box of `Background` has alpha 1. The least size of `ManualLayout` is at most 1280×720. Everything in `Page` lies within the left and right edges of `Scroll`, left of its bar. No two of the texts, scopes and samples overlap, other than a `PhaseLabel` in its `PhaseSample`. Each `ShapeScope` is 150 high and at least 300 wide |
| T16 | R8 | At 1280×720, straight after opening; then scrolled to the end | At first each of the six shapes' nodes lies whole inside `Scroll`. At the end `TracesSeen` does. `Close` is whole inside the window and at the same place both times |
| **It never affects a run** | | | |
| T17 | R1, edge cases 4 to 8, 14 | **In each situation of the table below,** with the play screen and a manual in one window: note `state.snapshot()`, the number of log entries and the generator's `state`; `open()`; 100 frames; scroll to the end; `close()`; note them again. Then redraw the play screen | The snapshots, the number of log entries and `rng.state` are equal before and after. Every text of the play screen is as before, and so is whether its analyzer panel is open |
| T18 | R1 | Read the code of `field_manual.gd`, without comments and strings | No random function, no `randomize`, `RandomNumberGenerator`, `Game`, `GameState`, `KnownWorlds`, `KnownWorld`, `known_worlds`, `GalacticMap`, `MapMarks`, `struck_worlds`, `SectorTraces`, `sector_traces`, `warm_sectors`, `Signals`, `Archive`, `THREAT_SCORE_LIMIT`, `STRIKE_HARMLESS_THREAT_CHANCE`, `is_threat`, `PlayScreen`, `TitleScreen`, `MusicPlayer`, `App`, `add_log` or `signal_type`, each as a whole word. The checks of `tests/test_sources.gd` pass |
| T19 | R6 | Compare the beginning of `AnalyzerUse` with the text of `OpenAnalyzer` in `scenes/main_screen.tscn` | It begins with that text, and has `a click on the scope` after it |
| **The look** | | | |
| T20 | R8 | Read the `theme` of the manual's root: loaded by itself, before it enters the tree and after `open()`; in the title screen, after Field Manual is pressed there; in `scenes/play.tscn` during a run, after Field Manual is pressed there | Each time the object `ConsoleTheme.shared()` |
| T21 | R8 | In the same three places, with the manual open, read the child of `FieldManual` named `Background`, by its path | A `Panel` with the variation `ScreenBackground` that stops the mouse. Its `panel` box has the color `ConsolePalette.BACKGROUND`, with alpha 1 |
| T22 | R8 | In the same three places, with the manual open, read variation, font and color of every `Label` and of `Close`, and the `normal` box of `Close` | There are 64 labels. No label and no button has a variation, so there is no primary button. Every font is the default one: that of `ShapesHeading`, `AnalyzerAttempts` (a sentence with a number) and `Close` among them. Every color is `ConsolePalette.TEXT`, except that of the four `PhaseLabel`s, which T3 checks. The box has the color `ConsolePalette.PANEL` |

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
| g | known worlds, one of them on the scope | two threats and a harmless world on the list, put there by hand; the first, developing, is the signal on the scope, made as `known_worlds.md` says |

T17 uses a manual of its own beside the play screen, so it can be written before
the play screen holds one. That the play screen's own button opens its own
manual, hides the content and brings it back is tested in `main_screen.md`, and
the same for the title screen in `title_screen.md`.

### Tests that exist already

**Existing tests that change for Stage 8b.** They were found in a trial copy with the rule of
`weapons.md` R9 and the text `ThreatsStrike`, run with the whole suite. These are the ones the
new text breaks:

| Test | Why | What it checks then |
|---|---|---|
| `test_t4_every_text` in `tests/test_field_manual.gd`, its table `TEXTS` | one text is new, before `WorldsHeading` | the 65 texts, not 64 |
| `test_t5_numbers_and_templates`, in the same file | 51 templates, not 50 | T5. The eleven numbers stay |
| `test_t22_labels_and_close_in_each_place`, in the same file | 64 labels, not 63 | T22 |
| `test_t35_the_section_on_threats` in `tests/test_field_manual_threats.gd`, and the list `THREATS_KEYS` in `tests/test_field_manual.gd` that it uses | the section has six nodes, not five | T35: `ThreatsStrike` in the list, and eight names in a row, from `SourcesNote` to `WorldsHeading`, not seven |
| `test_t18_variations_and_sizes_of_the_manual` in `tests/test_console_title_and_manual.gd` | 64 labels, not 63 | the same number. It is a test of the look, T18 of `console_theme.md`, whose words do not change; the number is that of T22 here |

These would pass unchanged, but would leave the new part unchecked or half checked, so
they are extended:

| Test | What is added |
|---|---|
| `test_t7_numbers_are_not_typed_again` in `tests/test_field_manual.gd` | more than 51 texts in the script, not 50 |
| `test_t18_knows_nothing_of_a_run`, in the same file | `STRIKE_HARMLESS_THREAT_CHANCE` in `FORBIDDEN` |
| `test_t15_layout_at_three_sizes` in `tests/test_field_manual_window.gd`, its list `NAMES` | the new name |
| `test_t36_the_section_on_threats_has_no_number` and `test_t42_the_section_on_threats_can_be_reached` | nothing of their own: they go through `THREATS_KEYS` |

T43 to T45 are new. With all these changes every test of the manual passed on the copy. With the
rule as it was before Stage 8b, T44 failed and T43 and T45 passed, as they should. The other
tests that failed on the copy do so for the rule and not for the text; they belong to
`weapons.md`, `turn_and_endings.md`, `known_worlds.md` and `turn_report.md`.

The parts on Stage 8 and the earlier stages below are the records of those stages. Their
counts are those of their time.

**With Stage 8** these tests had to change. They were found in a trial with the texts of R7d
and nothing else of the stage, run with the whole suite. Several copies of the suite ran at
the same time, and some tests of the music, which share a settings file, failed for that; run
alone they passed. All others passed as they stand.

| Test | Why | What it checks then |
|---|---|---|
| `test_t4_every_text` in `tests/test_field_manual.gd`, its table `TEXTS` | five texts are new, before `WorldsHeading` | the 64 texts, not 59 |
| `test_t5_numbers_and_templates`, in the same file | 50 templates, not 45 | T5. The eleven numbers stay |
| `test_t22_labels_and_close_in_each_place`, in the same file | 63 labels, not 58 | T22 |
| `test_t18_variations_and_sizes_of_the_manual` in `tests/test_console_title_and_manual.gd` | 63 labels, not 58 | the same number; its rule for the sizes covers `ThreatsHeading` by its ending |

These would pass unchanged, but would leave the new part unchecked or half checked, so
they are extended:

| Test | What is added |
|---|---|
| `test_t7_numbers_are_not_typed_again` in `tests/test_field_manual.gd` | more than 50 texts in the script, not 45 |
| `test_t18_knows_nothing_of_a_run`, in the same file | `Signals`, `Archive`, `THREAT_SCORE_LIMIT` and `is_threat` in `FORBIDDEN` |
| `test_t15_layout_at_three_sizes` in `tests/test_field_manual_window.gd`, its list `NAMES` | the five new names |

T35 to T42 are new. With the changes above and T35 to T42, all tests of the manual passed on a
copy that had the limit of 85 and the new second roll. On the earlier rule the same tests passed
except T39 and T40, as they should. T26, T28, T30 and T32 stay as they are, because the
new section stands before `WorldsHeading` and the sections on the map and on traces are still
the last. The tests that change with the rule itself, those of the balance and the replay among
them, belong to `signals.md`, `archive.md` and `turn_and_endings.md`.

**With Stage 7b** these tests had to change. They were found in a trial with the texts of R7c,
the new `SourceSpy` and the two constants, and nothing else of the trace rule, run with the
whole suite. With the changes below, with T30 and T32 worked into the tests of the map's
section, all passed except `test_no_constant_is_unchecked` in `tests/test_balance.gd`: that
one asks for the values of the two constants and belongs to the order that builds the trace
rule (`weapons.md`).

| Test | Why | What it checks then |
|---|---|---|
| `test_t4_every_text` in `tests/test_field_manual.gd`, its table `TEXTS` | five texts are new, at the end, and `SourceSpy` has changed | the 59 texts, not 54 |
| `test_t5_numbers_and_templates`, in the same file | 45 templates, not 40, and eleven numbers, not nine | T5 |
| `test_t22_labels_and_close_in_each_place`, in the same file | 58 labels, not 53 | T22 |
| `test_t26_the_section_on_the_map_is_the_last`, in the same file | it is no longer the last. The test looks for the section at the end of `templates()`, of `Page` and of `TEXTS`, and its name says so | T26, under a name that fits |
| `test_t18_variations_and_sizes_of_the_manual` in `tests/test_console_title_and_manual.gd` | 58 labels, not 53 | the same number; its rule for the sizes covers `TracesHeading` by its ending |

These would pass unchanged, but would leave the new part unchecked or half checked, so
they are extended:

| Test | What is added |
|---|---|
| `test_t6_other_numbers` in `tests/test_field_manual.gd` | the two values and the two texts (T6) |
| `test_t7_numbers_are_not_typed_again`, in the same file | the two constants, and more than 45 texts in the script, not 40 |
| `test_t18_knows_nothing_of_a_run`, in the same file | the three names of the traces in `FORBIDDEN` |
| `test_t15_layout_at_three_sizes` in `tests/test_field_manual_window.gd`, its list `NAMES` | the five new names |
| `test_t16_what_is_in_view`, in the same file | `TracesSeen` at the end, in place of `MapLimits` |

T30 to T34 are new. T31, T33 and T34 were not run in the trial; T33 needs `SectorTraces`,
which it did not have. T27, T28 and T29 stay as they are.

**With Stage 7** these tests had to change. They were found in a trial with the texts of
R7b in the manual and nothing else of the map, run with the whole suite. All others passed
as they stand, and with the changes below and T26 to T28 all passed.

| Test | Why | What it checks then |
|---|---|---|
| `test_t4_every_text` in `tests/test_field_manual.gd`, its table `TEXTS` | six texts are new, at the end | the 54 texts |
| `test_t5_numbers_and_templates`, in the same file | 40 templates, not 34 | T5. The nine numbers stay |
| `test_t22_labels_and_close_in_each_place`, in the same file | 53 labels, not 47 | T22 |
| `test_t18_variations_and_sizes_of_the_manual` in `tests/test_console_title_and_manual.gd` | the same | the same number; its rule for the sizes covers `MapHeading` by its ending |

These would pass unchanged, but would leave the new part unchecked or half checked, so
they are extended:

| Test | What is added |
|---|---|
| `test_t7_numbers_are_not_typed_again` in `tests/test_field_manual.gd` | more than 40 texts in the script, not 34. The search goes through all templates, so it covers the new ones by itself (T27) |
| `test_t18_knows_nothing_of_a_run`, in the same file | the three names of the map in `FORBIDDEN` |
| `test_t15_layout_at_three_sizes` in `tests/test_field_manual_window.gd`, its list `NAMES` | the six new names |
| `test_t12_keys_scroll_and_close_keeps_the_focus`, in the same file | the key M, after Escape |
| `test_t16_what_is_in_view`, in the same file | `MapLimits` at the end, in place of `WorldsReturn` |

T26 to T29 are new. T29 needs the button `Map`, which the trial did not have; there only
its parts on `FieldManualButton` and the two labels were tried. The section on Stage 6b
below gives the numbers of that stage.

**With Stage 6b** these tests had to change, all in `tests/test_field_manual.gd`.
They were found in a trial with the constants and texts of this spec, run with the
six test files that open the manual: `test_field_manual.gd`,
`test_field_manual_window.gd`, `test_field_manual_in_play.gd`,
`test_console_title_and_manual.gd`, `test_play_screen_manual.gd` and
`test_title_screen.gd`. All others in them passed as they stand, and with the changes
below all passed.

| Test | Why | What it checks then |
|---|---|---|
| `test_t4_every_text`, its table `TEXTS` | five texts are new: `ShapesIntro`, `AnalyzerUse`, `WorldsChances`, `WorldsStages`, `WorldsReturn` | the same 48 texts, as they read today |
| `test_t5_numbers_and_templates` | nine numbers, not eight | T5. There are still 34 templates |
| `test_t6_other_numbers` | the new texts of `WorldsChances` and `WorldsStages`, and a ninth value | T6 |

These would pass unchanged, but would leave the new parts unchecked, so they are
extended:

| Test | What is added |
|---|---|
| `test_t7_numbers_are_not_typed_again` | the ninth constant |
| `test_t23_percent_rounds` | 0.50 (T23) |
| `test_t19_names_the_button_that_opens_the_analyzer` | the click on the scope (T19) |

T25 is new. The number of texts, labels and nodes does not change, so T15, T16, T22
and their lists stay. `test_no_constant_is_unchecked` and
`test_every_number_has_the_value_in_the_specs` in `tests/test_balance.gd` change with
the constants and belong to the order that builds the return rule
(`known_worlds.md`).

The trial had no click on the scope and no new return rule, as neither was built.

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

### Stage 6 acceptance

| Line in `hub/roadmap.md`, Stage 6 | Rules | Tests |
|---|---|---|
| The field manual explains known worlds in a few lines | R7a | T4, T5, T24 |
| Its numbers are read from `scripts/sim/balance.gd` | R3 | T5, T6, T7, T23 |
| Nothing shown to the player tells the two kinds apart while a world is quiet | R1, R7a: the manual knows no world | T18; the list itself: `known_worlds.md`, `main_screen.md` |
| All six shapes in view at 1280×720 (Stage 4), and opening the manual changes nothing in a run | R1, R8 | T16, T17 |

### Stage 6b acceptance

| Line in `hub/roadmap.md`, Stage 6b | Rules | Tests |
|---|---|---|
| The field manual says what is true after this stage | R3, R4, R6, R7a; "What each statement rests on" | T4, T5, T6, T7, T19, T24, T25 |
| When a known world returns, with both chances | R3, R7a | T4, T5, T6; the rule itself: `known_worlds.md` |
| Clicking the scope opens the analyzer | R6 | T4, T19; the click itself: `main_screen.md` |
| Two signals of one family no longer look the same | R4 | T4; the six examples unvaried: T2 and `scope.md` |
| "Loyalty" is not used, the field manual included | R7a | T25 |
| Every test of earlier stages still passes | "Tests that exist already" | T1 to T24 |

### Stage 7 acceptance

| Line in `hub/roadmap.md`, Stage 7 | Rules | Tests |
|---|---|---|
| The field manual explains the map and its markers in a few lines | R7b; "What each statement rests on" | T4, T5, T26, T28, T29 |
| Each kind of marker is named in a legend | R7b points to the legend | T26; the legend itself: `galactic_map.md` |
| A marker never shows more than the player has been told | R1, R7b: the manual knows no mark, and says that quiet worlds look alike | T18, T26; the map itself: `galactic_map.md` |
| Every test of earlier stages still passes | "Tests that exist already" | T1 to T25 |

That the section has no number, which the order for it asks and R3 requires, is checked by
T7 and T27. All other lines of Stage 7 belong to `signals.md`, `known_worlds.md`,
`galactic_map.md`, `main_screen.md` and `console_theme.md`.

### Stage 7b acceptance

| Line in `hub/roadmap.md`, Stage 7b | Rules | Tests |
|---|---|---|
| The field manual explains traces in a few lines | R7c, R7 (`SourceSpy`); "What each statement rests on" | T4, T5, T30, T32, T34 |
| With its numbers read from `scripts/sim/balance.gd` | R3 | T5, T6, T7, T31; that they mean what the rule does: T33 |
| Every other test of earlier stages still passes | "Tests that exist already" | T1 to T29 |

All other lines of Stage 7b belong to `weapons.md`, `turn_and_endings.md`,
`reconnaissance.md`, `galactic_map.md`, `console_theme.md`, `main_screen.md` and
`turn_report.md`.

### Stage 8 acceptance

The line in `hub/roadmap.md`, Stage 8, "The field manual says what marks a threat", clause by clause:

| Clause | Text | Tests |
|---|---|---|
| In words and without the formula | all of R7d | T36, T37 |
| A source that is closing, a broadcast, and a short range each make a civilization more likely to be one | `ThreatsSigns` | T4, T35; that it is true: T39; the words of the screen: T38 |
| A far, receding, quiet one is likely harmless | `ThreatsHarmless`, with "not a broadcast" for "quiet" | T4, T35, T38, T39 |
| No reading is certain | `ThreatsCertain` | T4, T35, T39 |
| A probe or a spy can settle it | `ThreatsCertain` | T4, T35, T38 |
| Leaving a harmless civilization alone is safe | `ThreatsNoAction`, worded for taking no action | T4, T35, T40, T41 |
| Leaving a threat alone is not | `ThreatsNoAction` | T4, T35, T40, T41 |
| Any number it gives is read from `scripts/sim/balance.gd` | it gives none | T7, T36 |
| Every other test of earlier stages still passes | – | T1 to T34, with the changes in "Tests that exist already" |

All other lines of Stage 8 belong to `signals.md`, `archive.md` and `turn_and_endings.md`.

### Stage 8b acceptance

The line in `hub/roadmap.md`, Stage 8b, "The field manual", clause by clause:

| Clause | Text | Tests |
|---|---|---|
| In the section on what marks a threat or beside it | `ThreatsStrike`, the last text of that section | T4, T35, T43; that it can be reached: T42 |
| Destroying a harmless civilization can add a latent threat | `ThreatsStrike`, first sentence | T43, T45; that it is true: T44 |
| Because the strike may be seen | the same sentence | T43, T45 |
| A suppressed strike cannot | `ThreatsStrike`, second sentence | T43, T45; that it is true: T44 |
| It costs no stability | `ThreatsStrike`, third sentence, with the name of the meter | T43, T45; that it is true: T44 |
| Any number is read from `scripts/sim/balance.gd` | it gives none | T5, T7, T36 |
| Every other test of earlier stages still passes | – | T1 to T42, with the changes in "Tests that exist already" |

All other lines of Stage 8b belong to `weapons.md` and `turn_and_endings.md`.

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
11. After reading "Known worlds", can a new player say what may come of taking no action, and why detection rises without anything they did?
12. Does the section leave the choice open, or does it read as advice to strike everything?
13. Is `WorldsStages` clear at one reading, or does it say too much at once?
14. Is the section found at all, at the end of a page that is now longer?
15. After reading `WorldsChances`, can a new player say why a world that was spared a second time stays away, and why an advanced one does not? It has six sentences and three numbers.
16. Does a player who has learned the six fixed shapes recognise them on the play screen, where each signal is closer or wider, higher or lower?
17. After reading "The galactic map", can a new player say why the mark of a signal is stretched, and what to do about it?
18. Does the section say enough about the marks without naming a shape or a color, now that the map has its legend?
19. After reading "Traces of your strikes", can a new player say why the same strike cost more detection than the last one, and name two ways to avoid it: waiting, or a Quantum Spy before the strike?
20. Is it plain that these traces are not the trace on the scope?
21. After reading "What marks a threat", can a new player look at a signal, name the signs it shows, and say which way they point?
22. Can the player find each sign on the play screen from the words alone: the blue trace, the `Radial readout` line, the `Range estimate` line?
23. Does the player now hesitate before striking, and know when a probe is worth its price?
24. Is the difference between taking no action and waiting after a miss plain at one reading?
25. Is the section found, below the shapes and between the sources and known worlds, and does it read on well into "Known worlds"?
26. After reading `ThreatsStrike`, can a new player say why it matters whether a civilization is harmless before striking it, and name the way to strike it unseen?
27. When the log then says that a strike was seen, does the player connect it with this text?
28. Do the last two texts of the section, on taking no action, on waiting and on destroying, stay apart in the reader's mind, or is it too much about latent threats at once?

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Which name should a shape have?** The answer button says `Complex beat`, while the readout and the log then say `Complex modulation` (`Ids.SIGNAL_TYPE_NAMES`). Default: the answer button's, because that is the word the player must pick. The manual does not give the second name.
2. **Should the manual say what makes a civilization dangerous?** **Settled** by the owner on 2026-12-30 for Stage 8 (`hub/decisions.md`, "Who is a threat"): yes, in words. R7d does. The default until then was no.
3. **Should Escape close the manual?** The map is closed by Escape (Stage 7), and a player who knows that may expect it here. Default: no, as nobody has asked for it and `Close` has the focus, so Enter does it. If the owner wants it, it is a change to R10 and T12.
4. **Should `Echo decay` be shown at all,** since it is never a right answer? Default: yes, as the roadmap asks, with a line that says so. If the owner takes the sixth answer away (`analyzer.md`, Open question 1), its line changes too.
5. **Should each shape also be shown under a blue and a red shift?** Default: no. One sentence says what changes, and the six stay comparable.
6. **Should the manual open where the player left it?** Default: no, at the top, where the shapes are.
7. **Should the manual describe strikes, detection, research and the endings as well?** Default: no. The roadmap asks for the shapes, the colors, the analyzer, the three sources, what marks a threat, known worlds, the map and traces. Strikes and detection are mentioned only where a Quantum Spy, a known world or a trace changes them, and, since Stage 8b, for what destroying a harmless civilization risks. So "powerful" is explained in R7a, by what it does, and nowhere else.
8. **Are the new words about the Quantum Spy right?** The owner has decided the rules but not the wording. Default: `SourceSpy` and `SourcesNote` as they stand in R7. They do not say that a Hunter cannot be suppressed either, only that the spy learns nothing from one; nor that a strike that misses costs what it always did.
9. **Should the manual say outright that only threats return?** A player could find it out by playing. Default: yes, in `WorldsThreats` and `WorldsReturn`, as `hub/decisions.md` calls a return honest information, and a player who does not know the rule cannot use it.
10. **Should the manual give the chances and the price as numbers,** or only say that they exist? Default: as numbers, as the roadmap asks. A balance change then shows in the manual by itself.
11. **Should the manual say that a known world keeps its trace when it returns** (`scope.md` R15)? Default: no. The readout names the world, so nobody has to recognise the trace.
12. **Should the manual say what happens when several worlds have a new stage to show?** Default: no. The chance is the same however many there are, and the text is long enough.
13. **Where does the section on the map stand?** Default: last, after "Known worlds", as its order asks. It uses the words known world, returned and stage, which that section explains.
14. **Should the section give the distances of the rings, or the number of rings and sectors?** Default: no. The distances are written on the map, and the manual then needs no new number.
15. **How far should it describe the look of a mark?** Default: only "stretched" and "sharp". The legend shows the rest.
16. **What is a world struck on first contact called here?** The legend says `World struck on first contact`, but the manual allows no number word, and "first" counts as one (T7). Default: "A civilization you destroy before it is ever on the list of known worlds". The alternative is to let T7 pass that word in this text.
17. **Should the entries on the analyzer and the probe also say that they verify the range?** Default: no, only `MapSignal` does. Those entries tell what is added to the readout, and the screen should say each thing once.
18. **Should the manual say what the map leaves out?** Default: yes, in the last sentence of `MapLimits`, or a player would look for the natural sources they struck. Anomalies are named with them, as `galactic_map.md` gives them no mark.
19. **Should it say that a mark may lie under another, or that a far world stands on the rim?** Default: no. Both are rare, and the line about the mark gives the distance.
20. **"Trace" now has two meanings in the manual,** the curve on the scope and what a strike leaves. Default: the heading `Traces of your strikes` tells them apart, and no text explains the difference. The alternative is another word for one of them, but the roadmap, the log and the readout say "trace".
21. **Where does the section on traces stand?** Default: last, after the map, as its order suggests. It speaks of sectors and of the map.
22. **Should the manual advise how to avoid traces,** such as waiting or striking elsewhere? Default: no. It gives the rule, how long a trace lasts and what a spy does, and the player draws the conclusion.
23. **Should it say that a hit in a sector without live traces costs nothing extra?** Default: no. It follows from "each live trace adds", and the section is meant to be short.
24. **Where does the section on threats stand?** Default: between the three sources and known worlds. It uses the words of the sections above it, and known worlds continue it. The alternative is right after the colors, nearer the top, but then it would speak of the analyzer, the probe and the spy before they are explained.
25. **Should the section speak of waiting after a failed strike?** The roadmap does not ask for it. Default: yes, in one sentence, because the manual elsewhere counts waiting as leaving a civilization alone, and "safe" would be taken for both.
26. **Should it name the aggressive and the stealthy trait** as the reasons why no reading is certain? Default: no. Only a Quantum Spy shows the traits, and it shows the threat profile in the same block.
27. **Should it say how near is near, or that several signs together weigh more?** Default: no. Both lead toward the formula, and a distance would be a number. "Each of these makes … more likely" lets the player add them up.
28. **Should it name the buttons Do Nothing and Wait It Out?** Default: no. The manual says "take no action" and "wait it out" everywhere else, and so does the log for the former.
29. **Where does the text on destroying a harmless civilization stand?** Default: last in the section on threats, after `ThreatsNoAction`, so that what may come of sparing, of waiting and of destroying stand together. The alternative is right after `ThreatsCertain`, but then "latent threat" would be met first in the text about a mistake, and not in the one that says what is safe.
30. **Should it give the chance of being seen as a number?** The roadmap allows one. Default: no. The section gives none for the other ways to gain a latent threat, and a single one would invite a comparison that the manual does not support. If the owner wants it, it is a placeholder `{STRIKE_HARMLESS_THREAT_CHANCE}` with `percent(value)` in the table of R3, a twelfth entry of `numbers()`, and T5, T6, T7, T18 and T36 change with it.
31. **Should `SourceSpy` also say that a suppressed strike is not seen?** Default: no. It is still true as it stands, the new text says it, and at that point of the page the reader does not know yet what being seen brings.
32. **Should the manual explain Internal Stability,** now that it names it? Default: no. The meter is on the play screen under that name, and the sentence only says that it is not touched.
