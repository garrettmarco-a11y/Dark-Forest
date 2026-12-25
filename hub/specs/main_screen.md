# The main screen

The one screen of the game: plain Godot `Control` nodes, text and buttons, on
which a run can be played from the first signal to an ending and started again.

Labels are from `reference/darkforest.py` unless marked **new** or **changed**.
"Source" lines name the function a label or behaviour was read from.
`hub/decisions.md` overrides the prototype, and research follows
`research_and_upgrades.md` and not the prototype.

The rules, and the words of every message, belong to other specs. This one says
where they appear and which buttons can be pressed:

- `signals.md`: the base readout. `reconnaissance.md`: the intel blocks.
- `archive.md`: Do Nothing, and the archive counts.
- `weapons.md`: cost, effectiveness, strikes, the failed-strike choice.
- `research_and_upgrades.md`: upgrade ids, states, prices, turns left, and when queueing is refused. The labels are here (R9).
- `internal_security.md`: the five security actions and their status texts.
- `hunters.md`: Hunters and the signal panel's title. `anomalies.md`: anomalies and their choices.
- `turn_and_endings.md`: the turn, the log's entries, the endings and their words.

## What the player sees and does

The game opens on this screen with a run already started: turn 1, a signal on the
scope. There is no title screen.

From top to bottom the player sees the figures of the run, three meters, the
signal with the event log beside it, the actions, and at the bottom internal
security and research. Everything is on one screen; no part opens or closes.

The player reads the signal and presses a button. The screen shows the result at
once. Most actions bring the next signal; reconnaissance, research and most of
internal security do not. Research is paid for in resources when it is queued,
and works by itself once it is finished. A failed strike or an anomaly replaces the five
action buttons with choices. When the run ends, a message with a title, a text
and a **New Game** button appears, and nothing else can be pressed.

## Layout

### The tree of regions

(Source: `create_dashboard`, `create_header`, `create_status_bars`,
`create_signal_display`, `create_operations_panel`,
`create_internal_security_panel`, `create_research_panel`, `create_log`,
`_create_game_over_overlay`.)

The names are node names, so that tests can find the nodes. "Heading" is a label
at the top of a panel. Containers used only for spacing may be added.

```
MainScreen                    fills the window
├─ Header                     one row of labels
│  └─ TurnLabel  ResourcesLabel  ThreatsLabel  ArchiveLabel
├─ Meters                     one row, three equal parts
│  ├─ DetectionMeter          heading, Bar, ValueLabel
│  ├─ UniverseMeter           heading, Bar, ValueLabel
│  └─ InternalMeter           heading, Bar, ValueLabel
├─ Centre                     one row; takes all spare height
│  ├─ (left column)
│  │  ├─ SignalPanel          SignalTitle, Readout; takes the column's spare height
│  │  └─ ActionsPanel         heading "Operations"
│  │     ├─ ActionButtons     DoNothing, QuantumSpy, StealthProbe, RelativisticStrike, DimensionalCollapse
│  │     └─ ChoiceButtons     the failed-strike or anomaly choices
│  └─ LogPanel                heading "Event Log", LogText
├─ Bottom                     one row
│  ├─ SecurityPanel           heading "Internal Security"
│  │  ├─ SecurityActions      heading "Actions"; Scramblers, SecretPolice, RetrievalTeam, BuildDecoy, EmergencyTeleport
│  │  └─ DefenseStatus        heading "Defense Status"; ScramblerStatus, PoliceStatus, RetrievalStatus, DecoyStatus
│  └─ ResearchPanel           heading "Research & Development"
│     ├─ ResearchStatus       CurrentLabel, QueueLabel
│     └─ UpgradeTrees         Weapons, Defensive, SpecialProjects
└─ GameOver                   lies over the rest; hidden during a run
   └─ GameOverPanel           GameOverTitle, GameOverText, NewGameButton
```

- `Readout` is a `RichTextLabel` with BBCode on. `LogText` is a `RichTextLabel` with BBCode off. Both scroll.
- Each action, choice and security action is a `Button` with a **detail label** beside or under it, named after the button with `Detail` added: `StealthProbe` and `StealthProbeDetail`.
- An upgrade's button is named by its two ids (`research_and_upgrades.md` R2), as in `RELATIVISTIC_STRIKE_PRECISION`.

### Sizes

- The window opens at 1280×720, can be resized and maximized, and cannot be made smaller than 1280×720 (`MIN_WINDOW_WIDTH`, `MIN_WINDOW_HEIGHT`). Nothing is scaled: a larger window gives larger regions and the same size of text.
- At 1280×720 and at every larger size all regions are fully inside the window and none overlaps another, except `GameOver`.
- Extra height goes to `Centre`, and in it to the readout and the log. Extra width is shared by the left column and the log, about 17 to 5 (source: `create_dashboard`), and in `Bottom` goes to research. The log is at least 300 wide.
- The font size is 14, and 12 on the upgrade buttons. Godot's default of 16 does not fit. A trial of this tree in Godot 4.8 needed **1263×555** with these sizes, and 1559×642 at 16. It had every button shown and, on each upgrade button, the longest of its labels (R9). That is wider than play can get, as only one upgrade is in progress at a time.
- The labels of R9 have two lines because one line does not fit: with price and state behind the name, the same trial needed 1668 pixels of width. An upgrade button is 42 high.
- In that trial at 1280×720 the readout is 165 high, which is eight lines, and 259 high while Special Projects is hidden.
- No text may widen the window. Long lines in the readout and the log wrap. `QueueLabel` is cut with an ellipsis if it is too long; its `text` is still the whole queue.
- `GameOverPanel` is centred, at most 560 wide, with an opaque background. Its text wraps.

Apart from the colours named below, everything uses Godot's default theme.

## Rules for each region

### R1. The boundary

(Source: `hub/decisions.md`, "Rules and interface are separate".)

Code for this screen is in `scripts/ui/`. It calls the rules in `scripts/sim/`
and shows what they return. It works out no cost, chance, condition or effect.
`scripts/sim/` never refers to `scripts/ui/`.

**What the screen reads**

| For | Values |
|---|---|
| Header | turn number, resources, threats remaining, the two archive counts |
| Meters | detection, universe stability, internal stability |
| Mode | whether the game is over; whether a failed-strike choice is pending; whether an anomaly is waiting for a choice; whether a Hunter is active, and its turns remaining |
| Readout | the values of the base readout; the values of each intel block; or the three parts of an anomaly's readout |
| Actions | for each weapon, its cost and effectiveness against the signal on the scope |
| Failed-strike choice | the cost and effectiveness of the emergency collapse |
| Anomaly choices | the choices the anomaly offers: id and label, in order |
| Security | scrambler level, secret police active, retrieval teams, decoys, teleport used, whether Advanced Decoys and Emergency Teleport are owned, and the costs |
| Research | each upgrade's ids, name, state, price, prerequisite name and turns left; the item in progress, its progress and the number of turns it takes; the queue |
| Log | the entries: turn number and message |
| Game over | the ending's title, text, and whether it is a victory |
| Every button | **whether pressing it would be refused now, and why**, asked without attempting it, logging anything or making a roll |

**What the screen calls**

New Game; take no action; use one of the four weapons; emergency collapse; wait
it out; make one of the anomaly's choices; queue research; and the five security
actions. Nothing else changes the game.

**The rule for every action button:** it is enabled exactly when the rules say
the action would not be refused, with the one exception in R5. The screen never
compares resources with a cost or a price itself, and never uses a number after
formatting it for display.

### R2. Starting, redrawing and pressing

1. **Launch.** The project's main scene is this screen, `scenes/play.tscn`. When it enters the scene tree it makes a game with a `RandomNumberGenerator`, calls New Game, and redraws. In the shipped game the generator is randomized once, at launch.
2. **For tests**, a generator can be handed to the screen before it enters the tree. It then uses that one and does not seed or randomize it. The game object can be read from the screen, and a redraw can be asked for.
3. **A press** calls one action of the rules and then redraws the whole screen, once, also if the action was refused. There is no pause, timer or animation (`hub/decisions.md`, "No timers in the rules").
4. **A redraw** makes every region match the present state. It may be repeated any number of times: it never uses the rules' generator, never changes the game, and gives the same screen each time. Nothing on the screen is kept from an earlier signal or run.

### R3. Header and meters

(Source: `_update_ui`, `create_status_bars`.)

| Node | Text | On turn 1 |
|---|---|---|
| `TurnLabel` | `Turn: {turn}` | `Turn: 1` |
| `ResourcesLabel` | `Resources: {1 decimal}` | `Resources: 857.0` |
| `ThreatsLabel` | `Latent threats: {threats remaining}` | `Latent threats: 10` |
| `ArchiveLabel` | `Catalogued: {n} · Confirmed strikes: {n}` | `Catalogued: 0 · Confirmed strikes: 0` |

"1 decimal" means `"%.1f" % value`, here and everywhere below. All other numbers
are whole. "·" is U+00B7.

| Meter | Heading | `ValueLabel` | On turn 1 |
|---|---|---|---|
| `DetectionMeter` | Detection Level | `{n}%` | `0%` |
| `UniverseMeter` | Universe Stability | `Stability: {n}%` | `Stability: 100%` |
| `InternalMeter` | Internal Stability | `Loyalty: {n}%` | `Loyalty: 80%` |

- Each bar runs from 0 to 100 and stands at `{n}`. The bar's own percentage text is off.
- Detection drops its fraction: 99.95 is `99%`. So `100%` is shown only when detection is 100.
- `{n}` is held at 0 to 100. Universe stability can go below 0 while a failed-strike choice is pending; it is shown as `Stability: 0%`.

### R4. The signal panel

**`SignalTitle`** is the first line that applies (source: `_update_ui`,
`_update_failure_buttons`; `hunters.md` R14):

| When | Title | Colour |
|---|---|---|
| a failed-strike choice is pending and a Hunter is active | `HUNTER — OPERATION FAILED — CHOOSE` | `#ff8844` |
| a failed-strike choice is pending | `Signal Unresolved — Command Decision Required` | `#ff8844` |
| a Hunter is active | `HUNTER ANALYSIS ({n} turns remaining)` | red |
| otherwise | `Signal Analysis` | default |

**`Readout`** shows what is on the scope. For an ordinary signal or a Hunter it
is the lines of `signals.md` R12 in that order, one per line, then the intel
blocks of `reconnaissance.md` R10, with one empty line before each block. For an
anomaly it is the two labelled lines, an empty line and the paragraph of
`anomalies.md` R5, and nothing else.

The interface builds the BBCode; the rules supply values only:

| Part | BBCode |
|---|---|
| Hunter banner | `[color=#FF4444][b]{banner}[/b][/color]` |
| A label, up to and including its colon | `[b]{label}:[/b]` |
| Archive status | `[color=#88AAFF]` when catalogued, `[color=#FFAA44]` when not |
| Technosignature index | `[color=#CCCCFF]` |
| Operator note, the whole line | `[i]…[/i]` |
| Heading of an intel block | `[color=#88ffcc][b]{heading}[/b][/color]` |
| `Technosignature` in a block | `[color=lime]` when a civilization, `[color=#888]` when not |
| `Threat profile` in the spy's block | `[color=red]` when a threat, `[color=#8c8]` when not |
| Everything else | plain |

For example, the first and fifth lines of an ordinary signal:

```
[b]Archive status:[/b] [color=#FFAA44]Uncatalogued — not in mission archive[/color]
[b]Range estimate:[/b] 40–50 ly (nominal 42 ly)
```

Every value from the rules has `[` replaced by `[lb]` before it is put in the
BBCode, so a text can never act as markup.

**Scrolling.** After a redraw on a new turn or a new run the readout is at its
top. When a redraw adds an intel block, it is at its bottom, so that the new
block is visible at 1280×720. Any other redraw leaves the position alone.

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
Cost: {1 decimal} resources
Effectiveness: {n}%
```

Both are for the signal on the scope now, with every owned upgrade counted. So
they change with each signal, and an upgrade counts from the turn on which its
research finishes, also for a Hunter that was on the scope before.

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

### R6. The failed-strike choice

(Source: `_update_failure_buttons`, `_update_ui`; `weapons.md` R11, R14.)

While the choice is pending, `ActionButtons` is hidden and `ChoiceButtons` shows,
left to right:

| Node | Label | Detail label | Disabled when |
|---|---|---|---|
| `EmergencyCollapse` | `Emergency Dimensional Collapse` | `Cost: {1 decimal} resources` and `Effectiveness: {n}%`, on two lines | the rules would refuse it: resources are less than its cost, or an anomaly is on the scope (edge case 4) |
| `WaitItOut` | `Wait It Out` | empty | never |

The effectiveness is the emergency one, with its bonus, as the rules return it.
If resources change while the choice is pending, the button follows. Queueing
research can therefore make the emergency collapse unaffordable. An upgrade can become
owned while the choice is pending only when the emergency teleport starts a turn;
the detail then counts it.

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
empty. The buttons are made anew at each redraw, so that none is left over from
an earlier anomaly. A button cannot be freed inside its own `pressed` signal:
take the old ones out of the tree, then `queue_free` them.

### R8. Internal security

(Source: `create_internal_security_panel`, `_update_internal_security_ui`;
`internal_security.md` R14.)

| Node | Label | Detail label | Shown | Enabled |
|---|---|---|---|---|
| `Scramblers` | `Upgrade Scramblers` | `75 resources` | always | when the rules would not refuse it |
| `SecretPolice` | `Secret Police` | `150 resources` | always | the same |
| `RetrievalTeam` | `Retrieval Team` | `50 resources` | always | the same |
| `BuildDecoy` | `Build Decoy` | `100 resources` | once Advanced Decoys is owned in this run | the same |
| `EmergencyTeleport` | `Emergency Teleport` | `250 resources` | while its upgrade is owned, it has not been used, and a Hunter is active | the same |

The costs are values from the rules, shown as whole numbers. The prototype has
these words in its tooltips; showing them beside the button is **new**. A detail
label is hidden with its button.

These buttons work in every mode except game over, also while a choice is
waiting.

| Node | Text |
|---|---|
| `ScramblerStatus` | `Signal Scrambler Level: {level} / 3` |
| `PoliceStatus` | `Secret Police: Active` or `Secret Police: Inactive` |
| `RetrievalStatus` | `Retrieval Teams: {n}` |
| `DecoyStatus` | `Decoys Available: {n}` |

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

The button's label has two lines, separated by `\n`. The first is the same in
every state, and the second tells the state:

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
| `CANNOT_AFFORD` | `Cannot afford` | `Silent · 200 res` / `Cannot afford` | no | nothing |
| `AVAILABLE` | `Available` | `Silent · 200 res` / `Available` | yes, except after the game is over | queues it |

"/" stands for the line break. A seventh state, `HIDDEN`, has no label: the
button is not shown.

- `{price}` is a whole number, and "res" is the word of the income line. `{n}` is the turns left that the rules return: 3, 2 or 1.
- **Only an `AVAILABLE` upgrade can be pressed.** The press queues it, which takes its price from resources at once, and the redraw shows it as `IN_PROGRESS` or `QUEUED`. There is nothing more to press: when the research finishes, the redraw of that turn shows `OWNED`.
- After the game is over the labels still show the states, and every button is disabled (R11).
- The label is the only thing that tells the state. There is no tooltip and no colour of its own.

**Hidden projects are not shown.** While no upgrade of a category is visible, the
whole category is hidden, name and group title too. At present that is Special
Projects, until a ghost signal is investigated. (**Changed:** the prototype draws
the empty boxes.)

Research works in every mode except game over, also while a choice is waiting.

### R10. The event log

(Source: `create_log`, `log_message`.)

`LogText` shows every entry of the run, oldest at the top, one per line:

`Turn {turn}: {message}`

After a redraw that added entries, the log is scrolled to its end, wherever the
player had scrolled it, so the newest entry is visible. A redraw that added none
leaves the position alone. After New Game only the new run's entries are there.

The text is plain, in one colour. In Godot, `scroll_following` alone is not
enough: it stops following once the player has scrolled up. Scroll to the last
line explicitly.

### R11. Game over

(Source: `_create_game_over_overlay`, `_show_game_over_overlay`,
`start_new_game`; words in `turn_and_endings.md`.)

When the game is over, `GameOver` is shown:

- `GameOverTitle`: the ending's title, `#88ff88` for a victory and `#ff8888` for a defeat.
- `GameOverText`: the ending's text.
- `NewGameButton`: `New Game` (**changed**; the prototype has `New Mission`).

**Every other button on the screen is disabled.** `ChoiceButtons` is empty.
`ActionButtons` is shown again with its five buttons disabled and their detail
labels empty. The rest of the screen shows the final state, the ending's log line
last. The area around `GameOverPanel` does not catch the mouse, so the log and
the readout can still be scrolled.

Pressing `NewGameButton` calls New Game on the same generator and redraws. The
message disappears, turn 1 of a new run is on the screen, and nothing of the old
run is left. New Game is offered nowhere else.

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
| Upgrade buttons, not hidden | if `AVAILABLE` (R9) | if `AVAILABLE` (R9) | if `AVAILABLE` (R9) | if `AVAILABLE` (R9) | off |
| New Game | — | — | — | — | enabled |

(a) "If allowed" when a Hunter is active as well: it arrived on the anomaly's
turn, or it is the target of the failed strike.
(b) "Off" if a Hunter is still active when the game ends.

### R13. The layout scene by itself

(**New.** Source: `hub/roadmap.md`, Stage 1b, "The layout scene".)

`scenes/main_screen.tscn` holds the layout only. `scenes/play.tscn` is the same
scene with a game connected to it, and is the one that is played. The layout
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
| | `ValueLabel` of `UniverseMeter` | `Stability: —` |
| | `ValueLabel` of `InternalMeter` | `Loyalty: —` |
| Signal | `SignalTitle` | `Signal: —` |
| Actions | `DoNothingDetail` | `—` |
| | `QuantumSpyDetail`, `StealthProbeDetail`, `RelativisticStrikeDetail`, `DimensionalCollapseDetail` | `Cost: —` and `Effectiveness: —`, on two lines |
| Internal security | `ScramblersDetail`, `SecretPoliceDetail`, `RetrievalTeamDetail`, `BuildDecoyDetail`, `EmergencyTeleportDetail` | `— resources` |
| | `ScramblerStatus` | `Signal Scrambler Level: —` |
| | `PoliceStatus` | `Secret Police: —` |
| | `RetrievalStatus` | `Retrieval Teams: —` |
| | `DecoyStatus` | `Decoys Available: —` |
| Research | `CurrentLabel` | `Researching: —` |
| | `QueueLabel` | `Queue: …` |

- These are 24 labels. "—" is U+2014 and "…" is U+2026. `QueueLabel` differs from the others because `Queue: —` is a real text, that of an empty queue (R9).
- `Readout`, `LogText`, `GameOverTitle` and `GameOverText` are empty.
- The three bars stand at 0.
- The headings, the group titles and the labels of the buttons are fixed and stay as they are.
- There are no upgrade buttons and no choice buttons: the connected screen makes them. `ChoiceButtons`, `BuildDecoy`, `EmergencyTeleport`, their detail labels, `SpecialProjects` and `GameOver` are hidden.

The first redraw of the connected screen, at launch, replaces every stand-in,
those of hidden labels too. So a player never sees one.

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

## Edge cases

1. **A Hunter that arrives on an anomaly's turn.** The title and the readout are the Hunter's; the buttons are the anomaly's choices; the teleport is shown if its upgrade is owned. (`hunters.md` R4.) No special code is needed: title, readout and buttons each follow their own rule.
2. **A failed-strike choice and an anomaly together**, after a teleport. The failed-strike choice is shown and the anomaly's is not. The readout is that of whatever is on the scope. (`internal_security.md` R13.)
3. **A failed-strike choice carried to a new signal** by the teleport. Cost and effectiveness in the detail label are for the new signal.
4. **The emergency collapse with an anomaly on the scope** is always disabled. Its detail label shows the values the rules return, such as `Cost: 99999.0 resources`.
5. **The emergency collapse is unaffordable.** It is disabled; Wait It Out and the security buttons are not. If a retrieval team brings in enough, the next redraw enables it.
6. **The cost shown equals the resources shown, and the button is disabled.** Costs are not rounded in the rules (`weapons.md`, edge case 2). The same can happen with the price of an upgrade, which then says `Cannot afford`. Do not work around it.
7. **Reconnaissance takes detection to 100.** The meter says `100%`, no message appears, and the player goes on (`reconnaissance.md` R7).
8. **A strike that ends the run.** The next turn has already started, so a new signal and the new turn number are behind the message (`turn_and_endings.md`).
9. **The game ends on turn 1**, when an ignored spy probe gives the post away. The message is shown as at any other time.
10. **A double click on an action** presses the button twice. If the first press brought the next signal, the second acts on that signal if the button is still there and enabled. See Open question 1.
11. **After a strike has failed** the readout says the signature is catalogued, because the status is looked up at each redraw (`signals.md` R12). Intel gained earlier stays.
12. **A refused press.** Only a 0% weapon can be refused by pressing an enabled button. The log gets its line and nothing else changes.
13. **Queueing the last affordable project.** Its price leaves resources at once, also when the project has to wait. The same redraw disables every button that can no longer be paid for, in all regions, and upgrades that have become too dear change from `Available` to `Cannot afford`.
14. **New Game after a run with everything owned.** Build Decoy, the teleport and Special Projects are gone again, and no upgrade says `Owned`. In the prototype Build Decoy stays (`internal_security.md`, Differences).
15. **A double click on an available upgrade** queues it once and pays once. After the first press the button is disabled.
16. **Research finishes on the turn the game ends.** The upgrade says `Owned` behind the message (`research_and_upgrades.md`, edge case 10).

## How to test

### Headless

Tests load the real scene, set the state through the screen's game object, ask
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

**Reading.** `Readout.get_parsed_text()` gives the text without BBCode. Text,
visibility and enabled state are right as soon as the redraw returns. Sizes and
scroll positions need `await process_frame`, twice after adding the scene.
"At its end" means `value + page >= max_value` on the vertical scroll bar.

A **snapshot** is the whole state of the run, log included, and the generator's
`state`. The outcome of a roll is fixed as in the spec that owns it, by searching
for a seed, set just before the press.

"Plain signal" below is an ordinary one at distance 50, not powerful, without
traits, on a habitable planet with complex modulation.

"Owned" in the "Do" column means put directly into the owned set
(`research_and_upgrades.md`, "How to test"), unless the test plays the turns.
"Start a turn" means to start the next turn directly in the rules, and to redraw.
In the texts of upgrade buttons "/" stands for the line break.

| Test | Rule | Do | Expect |
|---|---|---|---|
| **Start** | | | |
| T1 | R2 | Load the scene named as the project's main scene, with seed 1 | It is this screen; `Turn: 1`; the readout is not empty; `GameOver` hidden; nothing was pressed |
| T2 | Layout | Load it; look up every name in the tree of regions | All found, with the headings given; `Readout` has BBCode on, `LogText` off |
| T3 | Layout | At 1280×720 and 1920×1080, with Advanced Decoys and Emergency Teleport owned, the ghost project revealed and a Hunter on the scope; redraw, then set the text of each of the 16 upgrade buttons to the longest of its labels in R9, `In progress: 3 turns left` included; again with the failed-strike choice, and again after an ending | Every visible region, button and label lies inside the screen; no two of `Header`, `Meters`, `SignalPanel`, `ActionsPanel`, `LogPanel`, `SecurityPanel`, `ResearchPanel` overlap; the screen's combined minimum size is at most 1280×720 |
| **Header and meters** | | | |
| T4 | R3 | A new run | The seven texts in the "On turn 1" columns (choose a seed whose first signal is ordinary) |
| T5 | R3 | Set turn 37, resources 123.44, threats 11, detection 99.95, universe stability −3, internal stability 41; redraw | `Turn: 37`, `Resources: 123.4`, `Latent threats: 11`, `99%`, `Stability: 0%`, `Loyalty: 41%`; bars at 99, 0 and 41 |
| **Signal** | | | |
| T6 | R4 | A plain signal, uncatalogued, then catalogued | The parsed text is the seven lines of `signals.md` R12 for it; the raw text has `#FFAA44`, then `#88AAFF` |
| T7 | R4 | The three example targets of `reconnaissance.md` R10, each with no, probe, spy and both intel | The parsed text is the base lines, then exactly the blocks given there, one empty line before each |
| T8 | R4 | Each anomaly | The parsed text is that of `anomalies.md` R5 and nothing more |
| T9 | R4 | Hunter with 7 turns; Hunter with 1; failed strike on a plain signal; failed strike on a Hunter; plain signal | The titles of R4, `HUNTER ANALYSIS (1 turns remaining)` included; the banner is the readout's first line for a Hunter only |
| T10 | R4 | Hand the function that builds the BBCode a value containing `[b]x` | The parsed text contains `[b]x` |
| T11 | R4 | At 1280×720, press Stealth Probe and then Quantum Spy, both succeeding; then Do Nothing with an ordinary signal following | The readout is at its end after each success, and at its top on the new turn |
| **Actions** | | | |
| T12 | R5 | Plain signal, resources 850 | Five buttons shown and enabled, labels in order; details `No cost`; `Cost: 204.0 resources` and `Effectiveness: 80%`; 120.0 and 60%; 80.0 and 90%; 400.0 and 100% |
| T13 | R5 | The same with Logistics and Precision of the Relativistic Strike owned | `Cost: 65.6 resources`, `Effectiveness: 100%` |
| T14 | R5 | Plain signal; resources 80, then 79 | Only Do Nothing and Relativistic Strike enabled; then only Do Nothing |
| T15 | R5 | Resources 850; press Stealth Probe, once with a seed that hits and once with one that misses | Turn unchanged; Stealth Probe disabled, the other four enabled; no choice buttons. Then press Quantum Spy: it is disabled as well. Then press Do Nothing: if the next signal is ordinary, both are enabled again |
| T16 | R5 | Hive mind, resources 850; press Quantum Spy | It was enabled and showed `Effectiveness: 0%`; afterwards the log has the refusal of `reconnaissance.md` R4, resources are 850, and the button is still enabled |
| **Choices** | | | |
| T17 | R6 | Plain signal, resources 850; press Relativistic Strike with a seed that misses | `ActionButtons` hidden; exactly the two choices, with the labels of R6; `Cost: 400.0 resources` and `Effectiveness: 100%`; both enabled; turn unchanged |
| T18 | R6 | As T17 with resources set to 399, redraw; then to 400, redraw | The emergency collapse disabled, then enabled; Wait It Out enabled both times |
| T19 | R6 | As T17; press Wait It Out. Again; press Emergency Dimensional Collapse | The turn number rises by 1 and those two buttons are gone, or the game-over message is shown |
| T20 | R7 | Each anomaly | `ActionButtons` hidden; exactly its choices, in order, all enabled |
| T21 | R7 | Press each choice of each anomaly, each in a fresh run, the tomb world's Destroy once with and once without the disaster | The turn number rises by 1 and the buttons are those of the new signal's mode (R12), or the game-over message is shown |
| T22 | R12, edge cases 1, 2 | An anomaly waiting and a Hunter active, with 10 turns; then also a failed-strike choice pending | The Hunter's title and readout with the anomaly's choices; then the title `HUNTER — OPERATION FAILED — CHOOSE` with only the failed-strike choices |
| **Internal security** | | | |
| T23 | R8 | A new run; then Advanced Decoys owned; then Emergency Teleport owned as well; then a Hunter active; then the teleport used | Three buttons; four; four; five; four. Labels, costs and the four status lines as in R8 |
| T24 | R8 | Resources 74, 75, 49, 50, 149, 150, and scrambler level 3 | Each button enabled exactly from its own cost up; Scramblers disabled at level 3 |
| T25 | R8 | Press each button once, with enough resources | The status line, the header and the log follow at once; the turn changes only for the teleport |
| T26 | R8 | Press Retrieval Team during an anomaly and during a failed-strike choice | It works, and the choices are still there |
| **Research** | | | |
| T27 | R9 | A new run | 15 upgrade buttons, no Special Projects. Nine are `Available` and enabled: the four Logistics, Advanced, Cloaked, Precision, Void and Improved Cloaking. The other six say `Needs …` with the name of their prerequisite and are disabled. `Idle`; `Queue: —` |
| T28 | R9 | Put the Relativistic Strike's Silent in each visible state and redraw each time: owned; in progress with progress 0, 1 and 2; in the queue; Precision not owned; Precision owned with resources 199.9, then 200. Then, with the ghost project revealed, each of the 16 upgrades in each visible state it can have | For Silent the examples of R9, with `3 turns left`, `2 turns left` and `1 turn left`; its labels in the six states all differ; it is enabled only when `Available`. Every label of every upgrade has the first line `{name} · {price} res` with the price of `research_and_upgrades.md` R3 |
| T29 | R9 | A new run, resources 370, redraw; press Precision, then Relativistic Logistics; start three turns. Set resources to 199, redraw; to 200, redraw; press Silent | `Resources: 290.0`, then `Resources: 220.0`; `Researching: Precision (0/3)` and `Queue: Logistics`; Precision says `In progress: 3 turns left`, Logistics `Queued`, Silent `Needs Precision`, all disabled. After one and two turns `(1/3)` and `2 turns left`, `(2/3)` and `1 turn left`. After the third, with no other press: `Precision · 80 res` / `Owned`, `Researching: Logistics (0/3)`, `Queue: —`, `Resources: 241.0`. Silent is then disabled with `Cannot afford` at 199, and enabled with `Available` at 200. After the press `Resources: 0.0`, `Queued` and `Queue: Silent` |
| T30 | R9 | Reveal the ghost project; then New Game | Special Projects appears with `Decode Ghost Signal · 50 res` / `Available`; then it is gone |
| T42 | R9, edge cases 13, 15 | Plain signal, resources 150; redraw; press Precision; then emit `pressed` on it once more | Before: Stealth Probe, Relativistic Strike, Scramblers, Secret Police, Retrieval Team and Stealth's Logistics (85) are enabled. After the first press: `Resources: 70.0`, the turn unchanged, the log's last line `Queued research: Precision`; of those six only Retrieval Team is still enabled; Stealth's Logistics says `Cannot afford`; Relativistic Logistics (70) is still `Available`. The second changes nothing |
| **Log** | | | |
| T31 | R10 | 60 entries, one of them containing `[b]`; redraw. Scroll to the top; redraw; then add one entry and redraw | 60 lines, each `Turn {n}: …`, `[b]` shown as it is; at its end; then still at the top; then at its end again |
| **Game over** | | | |
| T32 | R11 | Reach each of the six endings through the rules, setting the state where play cannot | Title and text of `turn_and_endings.md`; `NewGameButton` is the only enabled button on the whole screen (walk the tree); the last log line is the ending's |
| T33 | R11 | After an ending with every upgrade owned, press New Game | As T4, with `GameOver` hidden, only turn 1 in the log, 15 upgrade buttons, none of them `Owned`, three security buttons |
| **All modes** | | | |
| T34 | R12 | Put the run in each of the five modes, resources ample | The set of shown buttons and the set of enabled ones match the table's column. A mode that shows any other button fails. |
| T35 | R2 | In each mode take a snapshot, redraw 20 times, take another | The snapshots are equal, and so is every text on the screen |
| T36 | R2 | Two games with seed 42. On the first, press the policy of T37 up to 30 times, redrawing five extra times after each press. On the second, without a scene, call the matching actions of the rules. | Equal snapshots after every action |
| T37 | R2, R11 | Seed 1; until the game is over, press the first enabled one of Relativistic Strike, Wait It Out, Ignore, Do Nothing; then New Game | It ends within 500 presses, with the message shown; after New Game, `Turn: 1` |
| T38 | R1 | Read the source files | No file in `scripts/ui/` calls `randf`, `randi`, `randf_range`, `randi_range`, `randfn`, `rand_weighted`, `pick_random` or `shuffle`; no file in `scripts/sim/` mentions `scripts/ui` |
| T41 | R14 | Read every `.gd` file under `scripts/` and every `.tscn` file under `scenes/`, with all folders below them, as plain text, comments and strings included. Also run the check on short samples written in the test: at least two for each of the four patterns (a constant's name, a variable, a node name, a text shown, a comment), and all the ordinary words of R14 | No file has a match, and the test fails if it finds no `.gd` or no `.tscn` file to read. The message names the file, the line and the match. Every bad sample is found and no ordinary one is |
| **The layout scene** | | | |
| T39 | R13 | Load `scenes/main_screen.tscn` without a game, add it to the tree and wait two frames. Walk every `Label`, `Button` and `RichTextLabel`, hidden ones included | No text contains a digit 0 to 9; the 24 stand-ins are exactly those of R13; the four empty nodes are empty; the three bars stand at 0; no upgrade and no choice buttons |
| T40 | R13 | Load `scenes/play.tscn` with seed 1 and add it to the tree; press nothing | Each of the 24 labels, hidden ones included, has a text other than its stand-in |

The look of the colours and the window's smallest size are checked by a person.

### By a person

1. Start the game. A signal, the figures and the log are there, and no title screen.
2. Drag the window smaller, then maximize it. It stops at 1280×720; nothing is cut off or overlaps.
3. Press Stealth Probe, then Quantum Spy. The turn stays, each used button goes dead, and any intel is visible without scrolling by hand.
4. Press Do Nothing. A new signal arrives and both buttons are back.
5. Press Precision under Relativistic. 80 resources go at once and the button counts the turns left. Play three turns: it says `Owned` without another press, and the strike's effectiveness is 12 higher from then on, unless that would pass 100%.
6. Raise the scramblers, establish the secret police, and send a retrieval team. Figures, status lines and log agree. Queue research until little is left: everything that costs more goes dead at once.
7. Strike until one misses. Read the choice; take Wait It Out once and, in another case, the emergency collapse.
8. When an anomaly comes (about one turn in eight), read it and choose.
9. Keep striking. Past 55 detection a Hunter may come: check the red title and its countdown.
10. Play to the end. Read the message, scroll the log behind it, try some other buttons, and press New Game.
11. In the editor, open `scenes/main_screen.tscn` and run it by itself ("Run Current Scene"). It shows headings, buttons and dashes, and no number anywhere.

## Differences from the prototype

1. **No title screen, scope, trace key, analyzer, music, styled buttons or Main Menu button.** Out of scope for Stages 1 and 1b (`hub/roadmap.md`). The line under the header ("Protocol: read waveform + Doppler …") is left out too, as it describes the scope and the analyzer.
2. **Cost and effectiveness are on the screen** instead of in tooltips. There are no tooltips. The notes in brackets about discounts and bonuses, and the line about detection on use, are left out with them.
3. **Costs of internal security are shown** beside the buttons.
4. **Research is paid for once, in resources**, and each button shows the price and one of six states in words (R9). This replaces the labels, the status text and the second press of the prototype's research economy. (`hub/decisions.md`, "One resource".)
5. **A used Stealth Probe or Quantum Spy is disabled** and the turn stays open (`hub/decisions.md`, "Reconnaissance and the intel readout").
6. **No one-second pause** after a successful action, and no floating number when resources are spent (`_advance_after_action`, `animate_resource_change`).
7. **After an ending every button but New Game is disabled**, the research buttons included. The prototype disables only some and covers the rest with an overlay (`_show_game_over_overlay`). (`hub/decisions.md`, "An ending stops the game".)
8. **The game-over message is a panel, not a cover** over the whole window, so the final state can be read.
9. **`New Game`** instead of `New Mission`.
10. **An empty Special Projects category is hidden.**
11. **Universe stability below 0 is shown as 0%.** The prototype's bar ignores a value outside its range and goes on showing the old one.
12. **The log is in one colour**, and the bars do not change colour when low.
13. **The window opens at 1280×720**, not 1920×1080 (`WINDOW_WIDTH`, `WINDOW_HEIGHT`, which stay in `balance.gd` unused).
14. **Redrawing uses no chance.** The prototype rolls the range error and the confidence again at each redraw (`signals.md`, Differences).

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should there be a pause after an action?** The prototype waits one second before the next signal after a successful action, with the buttons dead. Default: no pause. It makes results easy to miss, since the next signal is there at once and only the log tells what happened; and a double click can act on two signals (edge case 10). If a pause is wanted, it belongs to this screen.
2. **Should a weapon at 0% effectiveness be disabled?** Default: no, as in the prototype and `weapons.md`. The player sees `Effectiveness: 0%`, and pressing costs nothing.
3. **Should the choices explain themselves?** The prototype's tooltips (`_event_choice_tooltip`, `_update_failure_buttons`) say, for example, that Attack raises detection by 15 and Wait It Out by 12. Default: not shown, since tooltips beyond cost and effectiveness are out of scope for Stages 1 and 1b. The words are kept in `anomalies.md` and `weapons.md`.
4. **Should the log be coloured?** The other specs record the prototype's colours, but the rules return only a turn number and a message. Default: one colour. Colouring would need the rules to return a kind for each entry as well.
5. **Should New Game be offered during a run?** Default: no, as in the prototype.
6. **Should the window open larger, or maximized?** Default: 1280×720, which fits on any monitor the game supports. The prototype's 1920×1080 window does not fit on a 1920×1080 monitor together with its title bar.
7. **Should a used Stealth Probe or Quantum Spy say why it is disabled?** Default: no. The log and the readout show that it was used.
8. **The queue and `Researching:` do not say which weapon a Logistics belongs to** (`research_and_upgrades.md`, Open question 1). Default: keep the prototype's words. `Queued` or `In progress` on the button itself shows it.
9. **Are the words on the upgrade buttons right?** The decision gives the states but no words. Default: those of R9, with the price as `80 res`, in the short form of the income line, and not `80 resources`, which is wider.
10. **Is the readout high enough while Special Projects is shown?** The second line on the upgrade buttons takes height from it: eight lines at 1280×720, where the readout of a signal has seven and an intel block up to six more. Default: yes, since it scrolls to a new block (R4).
