# The turn report

A small panel that tells, after each turn, what the action did and what changed
(**new**; `hub/roadmap.md`, Stage 6b; `hub/decisions.md`, "After the Stage 6
playtest"). The prototype has nothing like it.

`main_screen.md` only places the node `TurnReport` in `MainScreen`, after `Content` and
before `GameOver`. All the rest is here. What its parts look like is in
`console_theme.md` R4. The rules and the log lines it repeats belong to the specs of
those rules.

## What the player sees

The player presses Relativistic Strike. The next signal comes up, and over the scope
lies a small panel:

```
Relativistic Strike hit: a threat was destroyed.
Resources: −33 res
Latent threats: −1
```

After four seconds it fades. Any click or key closes it sooner, and still does what it
would have done without it. The event log keeps the history.

## Files

| File | What |
|---|---|
| `scripts/sim/turn_facts.gd` (new), `TurnFacts` | the plain values of one turn (R3) |
| `scripts/ui/turn_report_format.gd` (new), `TurnReportFormat` | static; turns a `TurnFacts` into the two texts (R2, R4) |
| `scripts/ui/turn_report.gd` (new), `TurnReport` | the node: shows two texts, counts the time, closes (R5 to R7) |
| `scenes/main_screen.tscn` | the nodes of R5 |
| `scripts/sim/game.gd`, `archive.gd`, `strikes.gd`, `anomalies.gd`, `internal_security.gd`, `known_worlds.gd`, `ids.gd`, `balance.gd` | R3; the two times of R6 |
| `scripts/ui/play_screen.gd` | R1 and R7 |
| `tests/test_turn_report.gd` (new) | the tests below |

## Rules

### R1. When there is a report

- After an action that ends the turn, once the next turn has started and the player can act. That is: the action returned `NEXT_TURN`, and the game is not over afterwards.
- **Never** after New Game, after a refused action, after an action that leaves the turn open (a probe, a spy, research, the analyzer, the other four security actions), or at an ending, whether the action or the new turn brought it.
- A strike that misses leaves the turn open. The report comes after the choice and tells of both.

### R2. The outcome

One line, from this table. `{Weapon}` is the label of the button, `Relativistic Strike`
or `Dimensional Collapse`; for the emergency collapse it is `Emergency collapse`.

| What happened | Result id | Text |
|---|---|---|
| A strike or the emergency collapse hit a threat, also a returning world | `HIT_THREAT` | `{Weapon} hit: a threat was destroyed.` |
| … a harmless civilization | `HIT_HARMLESS` | `{Weapon} hit: a harmless civilization.` |
| … a natural source | `HIT_NATURAL` | `{Weapon} hit: likely a natural source.` |
| … a Hunter | `HIT_HUNTER` | `{Weapon} hit: the Hunter is destroyed.` |
| The emergency collapse missed, whatever the target | `COLLAPSE_MISSED` | `Emergency collapse missed. The target endures.` |
| Wait It Out, whatever the target | `WAITED` | `You held fire. The signal is unresolved.` |
| No action, on any ordinary signal | `NO_ACTION` | `No action taken.` |
| No action, on a returning world | `NO_ACTION_RETURNED` | `No action taken. {KW-01} was left alone again.` |
| No action, on a Hunter | `NO_ACTION_HUNTER` | `No action taken. A Hunter cannot be ignored.` |
| Ghost Signal: Investigate | `GHOST_INVESTIGATED` | `Ghost Signal: debris salvaged, project revealed.` |
| Ghost Signal: Ignore | `GHOST_IGNORED` | `Ghost Signal dismissed.` |
| Spy Probe: Attack | `PROBE_ATTACKED` | `Spy Probe destroyed.` |
| Spy Probe: Ignore, and nothing comes of it | `PROBE_IGNORED` | `Spy Probe ignored. Nothing came of it.` |
| Spy Probe: Contact, without an answer | `PROBE_CONTACTED` | `Spy Probe contacted. It vanished, no answer.` |
| Tomb World: Destroy | `TOMB_DESTROYED` | `Tomb World destroyed.` |
| Tomb World: Destroy, with the disaster | `TOMB_DISASTER` | `Tomb World destroyed. Your home is unstable.` |
| Tomb World: Ignore | `TOMB_IGNORED` | `Tomb World left undisturbed.` |
| Emergency Teleport | `TELEPORTED` | `Emergency Teleport: the Hunter lost your trail.` |

The three other choices end the game and bring no report: Ignore when the Spy Probe
broadcasts the location, Contact when it is answered, Investigate on the Tomb World.

**The line before it.** If a failed-strike choice was pending when the action was
pressed, the text begins with a line of its own, `{Weapon} missed.`, for the weapon that
missed:

```
Relativistic Strike missed.
Emergency collapse hit: a threat was destroyed.
```

**It never tells more than the log and the header do.**

- `NO_ACTION`, `WAITED` and `COLLAPSE_MISSED` are the same for a threat, a harmless civilization and a natural source, and the report does not hint which it was. A rise in latent threats shows as a figure (R4), as in the header.
- `HIT_HARMLESS` says what the log says with "limited strategic value" and "possible false positive".

### R3. Where the words come from

The screen does not read the outcome out of log lines, and works out no rule.

- **`TurnFacts`** (`RefCounted`) holds: `result`, an id of R2 from `Ids`; `weapon`, the weapon that hit, or `EMERGENCY_COLLAPSE`; `missed_weapon`; `designation`, for `NO_ACTION_RETURNED` only; resources, detection and threats, each `_before` and `_after`, not rounded; and `broadcasting`, a count. What does not apply is `&""`, `""` or 0. It holds nothing else, so for a spared signal it does not say what the signal was.
- **The rule that carries out the action sets `result`, `weapon` and `designation`,** at the place where it knows them. `Archive.take_no_action`, `Strikes.strike`, `Strikes.choose_after_failure`, `Anomalies.choose` and `InternalSecurity.emergency_teleport` get one more parameter, the last, `facts := TurnFacts.new()`. Their return value stays as it is, and so do all calls without the parameter.
- **`Game` does the rest.** `Game.turn_facts` is the finished `TurnFacts` if the last call of a method of `Game` meets R1, and `null` after every other call. `missed_weapon` is `state.failed_weapon` as it was before the action.
- `Game.mark_turn_start()` takes the three `_before` figures from the state. `Game` calls it at the end of `new_game()` and after each turn that has started. Tests call it after they have changed the state by hand.
- `broadcasting` is `KnownWorlds.broadcasting_count(state)`, new: the number of living threats that are `ADVANCED`. No world changes its stage after step 2a of the turn (`turn_and_endings.md` R4), so once the turn has started this is the count of its log line.
- **Nothing of this is in `GameState`**, as every field there is in `snapshot()` and would break the Stage 5 replay. No random draw and no log line is added.

### R4. The changes

One line for each of these, in this order, and only if it applies:

| Line | Example | Shown if |
|---|---|---|
| `Resources: {±n} res` | `Resources: −42.2 res` | the change is not 0 |
| `Detection: {±n}%` | `Detection: +12%` | the change is not 0 |
| `Latent threats: {±n}` | `Latent threats: +1` | the change is not 0 |
| `Known worlds broadcasting: {count}` | `Known worlds broadcasting: 2` | the count is above 0 |

- `+` for a rise, `−` (U+2212) for a fall. At most one decimal, and no `.0`.
- **The text of every number comes from `NumberFormat.text`** (`main_screen.md` R3), the count of the last line included. `turn_report_format.gd` rounds nothing by a format of its own and does not contain `%.1f`.
- **The sign is added by the report.** `NumberFormat.text` writes a fall with an ordinary minus, so it is only ever given the size of the change, without its sign: `+` or `−` is chosen by whether the difference is above or below 0, and `NumberFormat.text` of its absolute value follows.
- **The turn** is counted from the moment the player got it to the moment the next one is theirs. So the figures include the purchases, the probe's cost and the analyzer's penalty of the turn, the action itself, and of the next turn the broadcast, the income, a finished research project and the stability penalty.
- **Each change is the difference between two numbers the player has seen**, never the rounded difference of the exact values:
  - *Resources:* the difference of the two texts of the header, worked out in whole tenths. For each value, `tenths = roundi(NumberFormat.text(value).to_float() * 10.0)`, an `int`. The difference is `tenths` after minus `tenths` before. If it is 0 there is no line; otherwise the number is `NumberFormat.text(absi(difference) / 10.0)`, behind its sign. Take the tenths from the text and never from the value: a value that ends in a half tenth is then rounded once only, by the header's own function, and no `−58.599999` appears. So 850.75 and then 807.04, in the header `850.8` and `807`, give `−43.8`, although the values differ by 43.71.
  - *Detection:* both values lose their fraction and are held to 0 to 100, as in the meter (`main_screen.md` R3), and are then subtracted. From 49.9 to 50.4 is `+1%`. From 0 to 0.15 is no change and no line, although the log has one.
  - *Latent threats:* the number in the header.
- If nothing applies, only the outcome is shown.
- Other events of the new turn are not told: an arriving Hunter, a spent decoy, finished research, a return. They are in the log.

### R5. The nodes and their place

```
TurnReport                 Control, fills the window, hidden at the start
└─ TurnReportPanel         PanelContainer
   └─ (margin 6, 4, 6, 6)  as in the other panels
      └─ (column)
         ├─ ReportOutcome  Label: the text of R2, one or two lines
         └─ ReportChanges  Label: the lines of R4; hidden if there are none
```

- `TurnReport` is a plain `Control` with no least size, so it takes no space from any region and `Centre` keeps its size. It is not the panel itself, because `MainScreen` is a container and would stretch it over the window.
- **The panel is 351 wide**, as high as its text, and **centred on `Scope`**, with both coordinates of its upper left corner rounded down to a whole pixel. It is placed when it is shown and again in each step of R6, so it follows a change of the window's size.
- **Why there:** the eye is near the actions, and the readout, the log, the meters and every button stay free. The trace is covered for the time of the report.
- No text wraps. The widest line, `Dimensional Collapse hit: the Hunter is destroyed.`, is 339 wide, and with 6 at each side this gives the 351. A longer text would need a new measurement: at 1280×720 the panel ends 2 pixels before the readout, so it can be at most 5 wider.

Measured in Godot 4.8, headless, with the longest text, two lines and all four changes,
and with `Scope` as `main_screen.md`, "Sizes", has it for Stage 6b. There the scope has
the same rectangle in every mode, with Special Projects shown or hidden, and so has the
panel:

| Window | `Scope`, position and size | The panel | `Readout` begins at | Top of `ActionButtons` |
|---|---|---|---|---|
| 1280×720 | 14, 102; 339×249 | 8, 153; 351×**146** | 361 | 391 |
| 1920×1080 | 14, 102; 578×609 | 127, 333; 351×146 | 600 | 751 |

With one line and two changes it is 77 high. At 1280×720 the panel is wider than the
scope by 6 pixels at each side. They lie over the margin of the signal panel and the gap
before the readout, where there is nothing to read or to press.

### R6. Time

- `TURN_REPORT_SECONDS` is 4 and `TURN_REPORT_FADE_SECONDS` is 0.5, both in `scripts/sim/balance.gd` under "Not used by the rules".
- The report is fully visible for 4 seconds. Then its opacity falls evenly to 0 in 0.5 seconds: at 4.25 it is 0.5. At 4.5 it is hidden.
- `advance(seconds)` does all of this. `_process` only calls it. A test stops the node with `set_process(false)` and steps it.
- A new report replaces the one that is shown, at full opacity, and its time starts at 0.

### R7. Closing

- **Any press of a mouse button or a key closes it at once**, also while it fades. Not the release, not the repeats of a key held down, not the wheel in any of its four directions, and not a movement of the pointer.
- **The press still does its work.** `TurnReport` sees it in `_input` and does not mark it as handled. All of its nodes have the mouse filter `IGNORE` and none takes the focus. So the click reaches what lies under the panel, and the key the button that has the focus.
- A button acts on the release. So if the closing press ends another turn, the press closes the old report and the release brings the new one.
- **Whatever the player starts by a button leaves no old report.** The play screen closes the report before it calls any action, before it opens the field manual and before it sends `main_menu_requested`, also when the button's signal is sent by code. After the action and the redraw it shows a new one if `Game.turn_facts` is not `null`.
- Pointer and keys work on `Content` as without the report, and a run plays the same with and without it.

## Edge cases

1. **The emergency teleport while a choice is pending.** It ends the turn, so its report has two lines: `Relativistic Strike missed.` and the teleport's. The choice stays pending, and the report after it names the missed weapon again. The costs of the miss are in the first report only.
2. **A click on the panel is a click on the scope,** except on the 6 pixels at each side that lie beside it at 1280×720 (R5), where it only closes the report. Once the scope opens the analyzer (`main_screen.md`), such a click closes the report and opens the analyzer, if its button is enabled then.
3. **The Hunter was left alone and a decoy sent it away** on the new turn: the text is still `NO_ACTION_HUNTER`. The log has the decoy.
4. **Decode Ghost Signal is finished** on the turn a threat was destroyed: latent threats fell by 1 and rose by 1, so there is no line for them.
5. **A purchase while the report is shown** closes it. Its cost is in the next report.

## How to test

In `tests/test_turn_report.gd`, on `scenes/play.tscn` with the helpers of
`main_screen.md`, "How to test". Stop the scope and `TurnReport` with
`set_process(false)`.

**The plain signal** is at distance 50, a civilization, not powerful, without traits;
"threat" or "harmless" says the rest. With it: turn 1, resources 850, detection 0,
stability 80, latent threats 10, no upgrades, no known worlds. Then call
`mark_turn_start()` and redraw. **Fix chance** by a seed whose first draws are the ones
named, found as in `tests/helpers.gd`; "no anomaly" is a `randf()` of 0.12 or more.
A strike draws `randf()` for detection (0.3 or more: no rise), then 1 to 100 for the hit.
`−` in the texts is U+2212, and `/` below stands for a new line.

| # | Rule | Do | Expect |
|---|---|---|---|
| T1 | R2, R4 | Threat; Relativistic Strike; no rise, a hit, salvage 40, no anomaly | `Relativistic Strike hit: a threat was destroyed.` and `Resources: −33 res / Latent threats: −1` (−80 + 40 + 7) |
| T2 | R2 | The same on a harmless one | `Relativistic Strike hit: a harmless civilization.` and `Resources: −33 res` |
| T3 | R1, R2 | Threat; Relativistic Strike misses (roll 91 or more). Then Wait It Out, `randf()` below 0.55, no anomaly | After the miss no report. Then `Relativistic Strike missed. / You held fire. The signal is unresolved.` and `Resources: −73 res / Detection: +32% / Latent threats: +1` |
| T4 | R2 | Threat, powerful and Technologically Advanced; Relativistic Strike misses; Emergency Collapse, stability damage any, misses (roll 86 or more) | `Relativistic Strike missed. / Emergency collapse missed. The target endures.` and `Resources: −473 res / Detection: +45% / Latent threats: +1` |
| T5 | R2 | Every other row of R2 once: the emergency collapse on each of the four targets, Dimensional Collapse, a natural source, a Hunter hit and left alone, a returning world `KW-01`, each anomaly choice that has a row, the disaster (`randf()` below 0.25), the teleport | The text of the row, letter for letter, with the line before it exactly after a miss |
| T6 | R2, R3 | No action on a threat and on a harmless one, once without a rise in threats (each `randf()` high) and once with it (the first low) | Without: `No action taken.` and `Resources: +7 res` for both. With: `Latent threats: +1` as well, for both. In each pair every field of `turn_facts` is equal |
| T7 | R4 | Harmless; Stealth Probe (60) succeeds; then no action, nothing escalates, no anomaly | After the probe no report, and `turn_facts` is `null`. Then `No action taken.` and `Resources: −53 res` |
| T8 | R4 | As T7 with the Stealth Probe's Logistics owned (cost 49.2) | `Resources: −42.2 res` |
| T9 | R4 | Harmless, and two living threats on the list that are `ADVANCED`; no action, nothing escalates, an anomaly comes | `Resources: +7 res / Detection: +2% / Known worlds broadcasting: 2`. The log line has the same count |
| T10 | R4 | No action from detection 49.9 with stability 70; from 0 with stability 77. Then give `TurnReportFormat` facts with resources from 850.75 to 807.04; from 100.04 to 107.75; from 100.01 to 100.04 | `Detection: +1%`; no line for detection, though the log has one. Every figure is the difference of the header's or the meter's texts before and after. By facts: `Resources: −43.8 res`; `Resources: +7.8 res`; no line for resources |
| T11 | R4 | Give `TurnReportFormat` facts with all figures equal and no broadcast | The changes are empty, and `ReportChanges` is hidden |
| T12 | R1 | After opening the screen; after New Game by its button; a press on a strike that is only ineffective; a purchase; an analyzer answer; no action at detection 100; the Spy Probe's crisis | No report each time, and `turn_facts` is `null` |
| T13 | R6 | Show a report and step 3.9, 0.35, 0.25 seconds | Visible with opacity 1; visible with 0.5; hidden. A second turn at 4.25 shows its report with opacity 1, and it is still there 4 seconds later |
| T14 | R7 | With real input at 1280×720 and a report shown, move the panel over `DoNothing` and send there: a movement, a turn of the wheel, a press, the release | The first two leave it open. The press closes it and the turn is the same. The release ends the turn, and the new report is shown. Then the same with the report at 4.25 seconds |
| T15 | R7 | `DoNothing` has the focus and a report is shown: Enter; then the key A; then a repeat (`echo`) with a report shown | Enter ends the turn and shows the new report. A closes it and does nothing else. The repeat leaves it open |
| T16 | R7 | With a report shown: a click on `FieldManualButton`, then close the manual; the same by code; New Game by code | No report behind any of them |
| T17 | R5 | At 1280×720 and 1920×1080, Special Projects shown and hidden, the longest text of R5 | The panel is 351 wide, placed on `Scope` as in R5, inside the window, and overlaps neither `ActionsPanel` nor `Readout`. Every text of R2, with `KW-100`, is at most 339 wide. The rectangles of all regions and the least size of the screen are the same with and without it |
| T18 | R3, R7 | Play one seed to its end twice by a fixed policy: on the screen, and with `Game` alone. After every action compare `snapshot()`, the log and `rng.state` | Equal at every step. `tests/test_stage_5_replay.gd` passes unchanged |
| T19 | R3, R4 | Search `turn_report.gd` and `turn_report_format.gd` for `log_entries` and `add_log`, `turn_report_format.gd` for `%.1f`, and `scripts/sim/` for `TurnReport` | Nothing |

**Tests that exist already.** In a trial build these failed, only because of the new nodes
and constants, and follow this spec:

| Test | Change |
|---|---|
| `test_balance.gd`: `test_no_constant_is_unchecked` | the two constants of R6 |
| `test_main_screen_layout.gd`: `test_hidden_at_start`, `test_content_holds_every_region` | `TurnReport` |
| `test_game_over_overlay.gd`: `test_t2_order_of_the_layers` | `TurnReport` between `Content` and `GameOver` |
| `test_console_play_screen.gd`: `test_main_t76_theme_t18_look_of_every_node` | the three rows of `console_theme.md` R4 |
| `test_main_known_worlds_signal.gd`: `test_t95_a_broadcast` | `ReportChanges` may say `broadcasting` too |

**Stage 6b acceptance**

| Part of "The turn report" in `hub/roadmap.md` | Tests |
|---|---|
| After every action that ends a turn, the outcome in one or two lines | T1 to T7 |
| The changes in resources, detection and latent threats, each only if it changed | T1, T3, T8 to T11 |
| Fades after 4 seconds | T13 |
| Closes on any click or key, which also does its work | T14, T15 |
| Not at an ending | T12 |
| Lines for a hit, a miss, a spared signal, a probe, a turn with a broadcast | T1, T3, T6, T7, T9 |
| A click through it presses the button under it | T14 |
| Earlier tests pass | T18, the whole suite |

**For a person to look at:** does it help or get in the way; are four seconds right; is it
seen at once over the scope, and does it matter that it hides the trace?

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should a Stealth Probe or a Quantum Spy bring a report?** It does not end the turn. Default: no report by itself; its cost is in the report of the turn it was used in.
2. **Is over the scope the right place?** A click on the panel then also opens the analyzer (edge case 2). Default: yes. Over the known-worlds panel a click would do nothing, but the report would be as easy to miss as the log.
3. **Should it tell of a Hunter's arrival, a spent decoy or finished research?** Default: no, since the roadmap names only the outcome and the changes.
4. **Should it show the change in the two stabilities?** Default: no, for the same reason.
