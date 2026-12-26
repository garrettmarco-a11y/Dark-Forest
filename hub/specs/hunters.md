# Hunters

When a Hunter arrives, how long the player has, what each action does to it, and
the four ways it ends: destroyed, escaped by teleport, out of time, or the game
ending for another reason.

Written from `reference/darkforest.py`; "Source" lines name the function each
rule was read from. `hub/decisions.md` overrides the prototype.

Owned by other specs, and only referred to here:

- `signals.md`: how a Hunter's fields are generated, the readout and its banner, the technosignature estimate.
- `weapons.md`: strike cost, effectiveness, detection, the failed-strike choice.
- `reconnaissance.md`: the Stealth Probe and the Quantum Spy.
- `archive.md`: taking no action, cataloguing.
- `internal_security.md`: cost and conditions of decoys and the emergency teleport.
- `anomalies.md`: the anomalies and what their choices do.
- `turn_and_endings.md`: the full order of a turn, and the endings.
- `scope.md`: the red alert theme and the trace.
- `analyzer.md`: the frequency analyzer and its refusals.

## What the player sees and does

Once detection is 55 or more, each new turn has a one in five chance that a
Hunter takes the place of the signal that had just arrived:

```
WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns.
```

The panel title becomes `HUNTER ANALYSIS (10 turns remaining)`, and the readout
has a banner above it (`signals.md`). The scope turns to its red alert theme
(`scope.md`). The Hunter stays on the scope every turn, and no other signal
arrives until it is gone. The player can:

- **strike it.** A hit destroys it, unless the player owns a decoy. Then the decoy is used up and the Hunter stays.
- **use the emergency teleport**, if the Emergency Teleport upgrade is owned and the teleport has not been used. The Hunter loses the trail.
- **take no action**, which uses up a turn.
- queue research and use internal security, which use no turn, and use reconnaissance, which uses no turn and achieves nothing.

The frequency analyzer is closed on a Hunter, so the readout's modulation line
always says `unresolved`.

The player has 10 turns, counting the one on which the Hunter arrives. After
that the Hunter finds the post and the game is lost.

## Rules

### R1. Conventions and state

- All chance goes through one injected `RandomNumberGenerator` (`rng` below). "Chance p" is one call, `rng.randf() < p`.
- Rules return plain values and plain text, never markup.
- Any rise in detection is held at 100 (`MAX_DETECTION_LEVEL`).

(Source: `GameState.__init__`.) The game in progress keeps, with the prototype's
names:

| Field | Starts as | Meaning |
|---|---|---|
| `hunter_active` | false | a Hunter is tracking the post |
| `hunter_civ` | none | the Hunter, one signal object |
| `hunter_turns_remaining` | 0 | the countdown; means something only while `hunter_active` is true |

New Game resets all three. There is never more than one Hunter.

### R2. Where Hunters come into a turn

(Source: `next_turn`, `_process_turn_events`.)

`turn_and_endings.md` owns the full order. The order that matters here:

1. The turn number goes up by 1. An anomaly's choice left from the last turn is dropped.
2. **A Hunter is active:** it is put on the scope and the countdown falls by 1 (R5). No anomaly roll is made and no signal is generated.
   **No Hunter is active:** an anomaly or an ordinary signal is chosen and generated, with its rolls.
3. The technosignature estimate is made for what is on the scope (`signals.md`).
4. Income and research.
5. Out of time (R7).
6. Arrival (R3).
7. Detection rises if internal stability is low (`internal_security.md`).
8. Internal stability decays (`internal_security.md`).
9. The ending check.

Nothing the player does between turns moves the countdown or makes a Hunter
arrive.

### R3. Arrival

(Source: `_process_turn_events`; `GameConstants.HUNTER_SPAWN_THRESHOLD`,
`HUNTER_SPAWN_CHANCE`, `HUNTER_DURATION_TURNS`.)

At step 6 of R2:

1. If a Hunter is active, stop. No roll is made.
2. If detection is below 55, stop. No roll is made. **55 exactly is enough.** Detection can have a fraction; 54.9 is not enough.
3. Chance 0.2. If it fails, stop.
4. Generate a Hunter (`signals.md`, "How a Hunter's fields differ").
5. `hunter_active` becomes true, `hunter_civ` is the new Hunter, and `hunter_turns_remaining` becomes 10.
6. Message: `WARNING! Your activity has attracted a HUNTER! It will track you for 10 turns.` The number is `HUNTER_DURATION_TURNS`.
7. The Hunter replaces what is on the scope.

The detection looked at is what the player's actions left. The rise for low
internal stability comes later in the turn (step 7), so if that rise is what
takes detection to 55, the first roll is on the next turn.

The replaced signal is lost. It was generated and estimated, with all its rolls,
but it is never catalogued and cannot be acted on. The analyzer cannot have been
used on it either: the Hunter takes its place while the turn is still starting,
before the player can act. No message mentions it.

**The estimate is not made again.** For the rest of the arrival turn the
Hunter's readout shows the replaced signal's estimate: "low", "moderate" or
"elevated", or "non-standard — manual review advised" if it replaced an anomaly.
From the next turn it shows "anomalous — priority track". The Hunter's banner
and all its other lines are right from the start. (Source: `next_turn`, which
calls `assess_technosignature` before `_process_turn_events`; Open question 1.)

### R4. Arrival on an anomaly's turn

(Source: `next_turn`, `_process_turn_events`, `_update_ui`,
`_update_event_buttons`, `handle_event_choice`.)

Step 2 of R2 may have drawn an anomaly. A Hunter can still arrive in step 6 of
that turn. Then, until the turn ends:

| What | Shows or does |
|---|---|
| Log | `Anomalous signal detected: {anomaly}`, then the Hunter's warning |
| Signal on the scope, readout, banner | the Hunter's |
| Scope | the Hunter: the red alert theme with the Hunter's own trace, not the anomaly's standby (`scope.md` R8) |
| Estimate | non-standard — manual review advised |
| Panel title | `HUNTER ANALYSIS (10 turns remaining)` |
| Buttons | the anomaly's choices, with their own labels and descriptions |
| The anomaly's own description | not shown |
| Strikes, reconnaissance, Do Nothing | not offered; if tried, refused with no message, no roll and no change |
| Frequency analyzer | closed; any answer is refused with `ANOMALY_WAITING`, not `HUNTER`, with no message, no roll and no change (`analyzer.md` R7) |
| Queueing research, internal security, the teleport | available as usual |

The choices act on the anomaly exactly as without a Hunter (`anomalies.md`).
None of them touches the Hunter. Then:

- If the choice ends the game, that ending stands, even a victory.
- Otherwise the next turn starts: the anomaly is gone, the Hunter is on the scope, 9 turns remain, and all actions are offered. The analyzer stays closed, now with `HUNTER`.

So the player loses one of the 10 turns in which the Hunter could be struck.

Only the arrival turn can be like this, as no anomaly is drawn while a Hunter is
active.

### R5. The countdown

(Source: `next_turn`, `_process_turn_events`.)

It is set to 10 on arrival. It falls by 1 at the start of every later turn on
which the Hunter is active, **before** the test for running out. It does not fall
on the arrival turn, as arrival comes after the step that lowers it.

With T the turn of arrival, if the Hunter is never destroyed or escaped:

| Turn | Countdown at the start | After step 2 | After step 6 | The player can act |
|---|---|---|---|---|
| T | – | – | 10 (set on arrival) | yes, 1st turn (on an anomaly's turn, not against the Hunter) |
| T+1 | 10 | 9 | 9 | yes, 2nd |
| T+2 | 9 | 8 | 8 | yes, 3rd |
| T+3 | 8 | 7 | 7 | yes, 4th |
| T+4 | 7 | 6 | 6 | yes, 5th |
| T+5 | 6 | 5 | 5 | yes, 6th |
| T+6 | 5 | 4 | 4 | yes, 7th |
| T+7 | 4 | 3 | 3 | yes, 8th |
| T+8 | 3 | 2 | 2 | yes, 9th |
| T+9 | 2 | 1 | 1 | yes, 10th and last |
| T+10 | 1 | 0 | out of time in step 5 | **no: the game ends as the turn starts** |

So the player can act on exactly **10 turns**, and the number shown is always the
number of turns left to act in, this one included. If the Hunter came on an
anomaly's turn, 9 of them can be used against it.

What uses up a turn: a hit absorbed by a decoy, a missed strike once its choice
has been carried out, taking no action, and an anomaly's choice. A missed strike
whose choice is still pending has not used one yet.

### R6. The Hunter stays the same

(Source: `next_turn`, which puts `hunter_civ` back on the scope;
`Civilization.get_weapon_cost`.)

It is the same object each turn: the same phase, origin, modulation, distance,
traits, range error and confidence, and whether it is a civilization. So the
costs and effectiveness of the weapons against it change only when an upgrade
becomes owned. Turns pass while the Hunter is on the scope, so a project can
finish then, in step 4 of R2, and its effect applies against this same Hunter
from that moment (`research_and_upgrades.md` R8). It cannot finish in the middle
of such a turn: that takes a right answer on the analyzer, which is closed. Only
three things about it change from turn to turn: the countdown, the estimate (once, R3), and the
archive status, once it is catalogued.

**On the scope** a Hunter has the red alert theme, with the trace shape of its own
modulation. Theme and shape are the same on every turn, since the fields they are
made from do not change (`scope.md` R5, R8).

**The analyzer is closed for as long as a Hunter is on the scope.** Any answer is
refused with `HUNTER`, with no message, no roll and no change. Two other reasons
are tested before it (`analyzer.md` R7): `CHOICE_PENDING` after a missed strike,
and `ANOMALY_WAITING` in the case of R4. So the readout's modulation line says
`unresolved` on every turn.

### R7. Running out of time

(Source: `_process_turn_events`, `_check_game_over`.)

At step 5 of R2, if a Hunter is active and the countdown is 0 or less:

1. Message: `FAILURE! The Hunter tracked you down!`
2. Detection becomes 100, whatever it was.
3. `hunter_active` becomes false. The Hunter stays on the scope as the last signal.

The rest of the turn goes on. Two things follow:

- **Step 6 can bring another Hunter in the same turn.** None is active now and detection is 100, so the 0.2 chance is rolled. If it comes up, the warning is logged after the failure message, and the new Hunter is on the scope with 10 turns. It makes no difference to the result (Open question 3).
- **Step 9 ends the game in the same turn.** The ending check looks at threats remaining first and detection second:

| Threats remaining | Ending | Last message |
|---|---|---|
| 1 or more | defeat, "Detected" | `DISASTER! A powerful civilization has detected you!` |
| 0 or less | **victory, "Mission Complete"** | `VICTORY! All imminent threats neutralized.` |

The second row is what the order gives, but ordinary play cannot reach it.
Threats remaining falls only when a strike hits an ordinary signal, the check at
the start of the next turn then ends the game, and nothing lowers it while a
Hunter is on the scope. A test sets it directly.

Decoys do not help here. None is used up and none delays the end.

### R8. A strike that hits

(Source: `use_weapon`, the `civ.is_hunter` branch.)

This is the Hunter case of "A strike that hits" in `weapons.md`. By then the cost
is paid, a Dimensional Collapse has damaged the universe, the signature is
catalogued and the hit roll is made. It is the same for a Relativistic Strike, a
Dimensional Collapse and an emergency collapse.

**With no decoy:**

1. Message: `HUNTER DESTROYED! You are safe... for now.`
2. `hunter_active` becomes false and `hunter_civ` none.

**With one or more decoys:**

1. The number of decoys falls by 1.
2. Message: `A decoy was destroyed, saving you from the Hunter's attack!`
3. The Hunter stays active. Its countdown is not changed or reset.

**In both cases, then:** detection rises by the strike's increase
(`weapons.md`), with no message, and the next turn starts. The increase starts
from 30, as a Hunter is always powerful.

In both cases there is no salvage, and neither threats remaining nor the count of
confirmed strikes changes, even if the Hunter is a civilization. No salvage roll
is made. Internal stability does not change.

A Hunter cannot be destroyed while the player owns a decoy: two decoys mean the
first two hits are wasted and the third destroys it. This looks unintended, and
`hub/decisions.md` ("Oddities kept for now") keeps it.

### R9. A strike that misses

(Source: `use_weapon`, `handle_failure_choice`; `Civilization.__init__`, which
makes every Hunter a threat.)

`weapons.md` owns this. A Hunter follows it as any threat does, because **a
Hunter always counts as a threat**, even if it is not a civilization:

| Step | Detection | Threats remaining | The Hunter | Then |
|---|---|---|---|---|
| The miss | +20 | – | stays | the choice is pending; the countdown does not move |
| Emergency Dimensional Collapse, not affordable | – | – | stays | the choice is still pending |
| Emergency Dimensional Collapse, hits | + the strike's increase | – | R8, decoys included | the next turn starts |
| Emergency Dimensional Collapse, misses | +25 | +1 | stays | ending check, then the next turn |
| Wait It Out | +12 | +1 with chance 0.7075 if it is a civilization, 0.55 if not | stays | ending check, then the next turn |

A miss never uses up a decoy. When the next turn starts with the Hunter still
active, the countdown falls by 1 as usual. While the choice is pending the panel
title is `HUNTER — OPERATION FAILED — CHOOSE`.

### R10. Taking no action

(Source: `use_weapon`, `WeaponType.NONE` branch.)

`archive.md` owns this, chances included. Taking no action is allowed against a
Hunter, and the usual rolls for a new threat still apply. After them, one extra
message is logged:

`You cannot ignore a Hunter! It continues its approach.`

Then the next turn starts, and the countdown falls. The message is logged on the
last turn too, just before the loss.

### R11. The emergency teleport

(Source: `emergency_teleport`.)

`internal_security.md` owns its cost, its conditions, its other effects and its
message. For the Hunter: `hunter_active` becomes false, `hunter_civ` none, and
the next turn starts at once with a new signal or anomaly. Decoys are not used
up, detection is not changed by the teleport itself, and nothing is catalogued.

It works on any of the 10 turns, including the arrival turn, an anomaly's turn
(the anomaly then leaves without its choice being made) and while a failed-strike
choice is pending (`weapons.md`, edge case 16).

### R12. Reconnaissance

(Source: `hub/decisions.md`, "Against anomalies and Hunters".)

A Stealth Probe or Quantum Spy does nothing to a Hunter beyond its cost, and
uses no turn. It does not destroy the Hunter, use up a decoy or move the
countdown. `reconnaissance.md` has the details.

### R13. The next Hunter

(Source: `_process_turn_events`; `use_weapon`, `emergency_teleport`.)

There is no pause between Hunters. If one is destroyed or escaped on turn N, R3
applies in full on turn N+1. **The earliest turn for another Hunter is N+1**,
with chance 0.2 if detection is 55 or more, and with a fresh countdown of 10.

No rule lowers detection, so once it has reached 55 the chance is there on every
turn without a Hunter for the rest of the game.

### R14. The panel title

(Source: `_update_ui`, `_update_failure_buttons`.) The rules supply the state;
the interface picks the first line that applies:

| When | Title |
|---|---|
| a failed-strike choice is pending and a Hunter is active | `HUNTER — OPERATION FAILED — CHOOSE` |
| a failed-strike choice is pending and no Hunter is active | `Signal Unresolved — Command Decision Required` |
| a Hunter is active | `HUNTER ANALYSIS ({hunter_turns_remaining} turns remaining)` |
| otherwise | `Signal Analysis` |

The word is "turns" even for 1: `HUNTER ANALYSIS (1 turns remaining)`.

"—" is an em dash (U+2014). The three dots in "You are safe... for now." are
three full stops.

The prototype's look, for the interface only:

| Text | Colour | Bold part |
|---|---|---|
| WARNING! ... | red | all |
| FAILURE! The Hunter tracked you down! | red | all |
| HUNTER DESTROYED! You are safe... for now. | lime | `HUNTER DESTROYED!` |
| A decoy was destroyed ... | cyan | none |
| You cannot ignore a Hunter! ... | red | none |
| Title, a Hunter active | red | all |
| Title, a choice pending | `#ff8844` | all |

## Numbers

All belong in `scripts/sim/balance.gd`. These keep the prototype's names:

| Name | Value | Prototype source |
|---|---|---|
| `HUNTER_SPAWN_THRESHOLD` | 55 | `GameConstants` |
| `HUNTER_SPAWN_CHANCE` | 0.2 | `GameConstants` |
| `HUNTER_DURATION_TURNS` | 10 | `GameConstants` |
| `MAX_DETECTION_LEVEL` | 100 | `GameConstants` |

These are inline numbers in the prototype; the names are proposed:

| Proposed name | Value | Prototype source |
|---|---|---|
| `HUNTER_COUNTDOWN_STEP` | 1 | `next_turn` |
| `HUNTER_EXPIRED_TURNS` | 0 (out of time at or below this) | `_process_turn_events` |
| `HUNTER_DECOYS_PER_HIT` | 1 | `use_weapon` |

Owned elsewhere and repeated here only so the rules can be followed; do not
define them twice: the 30, 20, 25, 12, 0.55 and 0.35 of strikes (`weapons.md`,
from `use_weapon` and `handle_failure_choice`), and the numbers used to generate
a Hunter (`signals.md`).

## Edge cases

1. **A hit can still lose the game.** The strike's increase is added after "You are safe... for now.", and the check at the start of the next turn then finds 100. With no other rise, the player survives a hit only if detection before it was below:

   | Strike | Increase | Detection must be below |
   |---|---|---|
   | either strike, no upgrades | 30 | 70 |
   | either strike, Improved Cloaking only | 27 | 73 |
   | Relativistic Strike, Precision, Silent | 15 | 85 |
   | Relativistic Strike, Precision, Silent, Improved Cloaking | 13 | 87 |

2. **After one miss, only the teleport saves the player.** A Hunter arrives at 55 or more and detection never falls. A miss makes it at least 75. An emergency collapse then adds at least 27 on a hit and 25 on a miss: 100 either way. Wait It Out makes it at least 87, and the quietest possible hit adds 13: 100 again. This follows from the prototype's numbers and is kept (Open question 4).
3. **Detection already 100 when a Hunter arrives.** The warning is logged and the game ends in the same turn.
4. **Threats remaining reached 0 on the turn before a Hunter arrives.** The warning is logged, then the game is won in the same turn.
5. **The last turn (1 remaining).** A hit with no decoy still destroys the Hunter in time. A hit absorbed by a decoy, Wait It Out, or taking no action leads to the loss as the next turn starts.
6. **A first miss on the last turn.** The choice is still offered, and an emergency collapse that hits still destroys the Hunter, though edge case 2 then applies.
7. **Detection reaches 100 while a Hunter is active** by any other way. The game ends at the next ending check; the countdown does not matter.
8. **A decoy built while a Hunter is on the scope** counts at once, so it makes the next hit fail to destroy the Hunter.
9. **The arrival roll does not depend on the turn number.** Turn 1 cannot have a Hunter only because detection starts at 0.
10. **A failed-strike choice carried over by the teleport** (`weapons.md`, edge case 16) to a turn on which a new Hunter arrives applies to that Hunter. If an anomaly was drawn as well, the pending choice comes first; making it starts the next turn and the anomaly leaves without its own.
11. **The title on the turn time runs out** would be `Signal Analysis`, as no Hunter is active any more, or `HUNTER ANALYSIS (10 turns remaining)` if another arrived. The game-over message covers it.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
put a Hunter with every field set directly on the scope, with any countdown; set
detection, threats remaining, decoys, resources, internal stability and the owned
upgrades;
start a turn; resolve a strike without the next turn starting (`weapons.md`); and
read all state and the log. The Hunter part of a turn, steps 5 and 6 of R2, can
be called alone. No scene is needed.

**Fixing the rolls.** Two ways, both by choosing the seed:

- *By draws*, for steps called alone and for strikes: search for a seed whose first draws are the ones wanted, with the helper in `weapons.md`, "How to test". Step 6 alone draws `rng.randf()` first: below 0.2 a Hunter arrives, otherwise not. A Relativistic Strike on a Hunter draws only `randi_range(1, 100)`; a Dimensional Collapse draws `randi_range(5, 15)` first.
- *By result*, for whole turns, where the number of draws varies: for seed 1, 2, 3 and so on, set up a fresh game, start the turn, and stop at the first seed that gives the wanted arrival (for example "a spy probe and a Hunter"). Then check everything else. Fail if none is found below 100,000.

Unless stated, a test starts from: turn 12, detection 60, threats remaining 10,
resources 5000, no decoys, no upgrades owned, universe stability 100, internal
stability 100 with the secret police active (so detection does not rise and
stability does not decay by themselves), no research, an empty archive.

"The set Hunter" is neutral phase, gas giant, simple pattern (so not a
civilization), distance 50, Aggressive and Technologically Advanced, active, on
the scope, with 5 turns remaining unless stated. Against it a Relativistic Strike
costs 80 and hits on 40 or less; a Dimensional Collapse costs 400 and hits on 50
or less, or 85 or less as an emergency collapse.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R1 | None needed: with the set Hunter active, start a New Game | No Hunter active, `hunter_civ` none, countdown 0; an ordinary signal or anomaly on the scope |
| T2 | R3 | Step 6 alone; seed: first `randf() < 0.2`; detection 55, then in fresh games 54.9 and 100 | Arrives at 55 and 100. At 54.9 no Hunter, and `rng.state` unchanged. |
| T3 | R3 | Step 6 alone, detection 55; seed: first `randf() >= 0.2` | No Hunter, no message; exactly one draw (compare with a second generator) |
| T4 | R3 | Statistical: step 6 alone 20,000 times at detection 60, no Hunter active before each, one fixed seed | A Hunter in 0.20 ± 0.015 |
| T5 | R3 | By result: a turn on which a Hunter replaces an ordinary signal | Turn 13; active; countdown 10; the Hunter is the signal on the scope, and `is_hunter`, `is_threat` and `is_powerful` are true; the warning word for word, once; the archive empty; all actions accepted, apart from the analyzer (T41) |
| T6 | R3 | As T5, with a second game on the same seed and `HUNTER_SPAWN_CHANCE` replaced by 0, or the step skipped, to learn the replaced signal's estimate; then take no action | On the arrival turn the estimate is the replaced signal's; on the next "anomalous — priority track" |
| T7 | R2, R3 | Detection 54, internal stability 0; start a turn with each seed from 1 to 200 | Never a Hunter; detection 58 each time, as the rise of 4.0 comes after the arrival step. Starting one more turn with each seed gives a Hunter for some of them. |
| T8 | R1, R3 | The set Hunter active, detection 100; step 6 alone | Same Hunter, countdown unchanged, `rng.state` unchanged |
| T9 | R2 | The set Hunter active; start a turn | `rng.state` unchanged by the whole turn: no anomaly roll, no signal generated, no arrival roll |
| T10 | R4 | By result: a turn with a Hunter and, in turn, a ghost signal, a spy probe and a tomb world | The anomaly line, then the warning; the Hunter on the scope; estimate "non-standard — manual review advised"; countdown 10; the choices on offer are that anomaly's |
| T11 | R4 | As T10, spy probe. Try each strike, each reconnaissance weapon and Do Nothing | Refused; log, resources, detection, archive, countdown and `rng.state` unchanged |
| T12 | R4 | As T10, spy probe; choose Attack | Detection 75; then turn 14, the same Hunter on the scope with 9 remaining, no anomaly choice waiting, estimate "anomalous — priority track", a strike accepted |
| T13 | R4 | As T10, tomb world; choose Investigate | The game is over with the victory "A New Path", though a Hunter is active |
| T14 | R5, R7 | As T5, then take no action each turn, with any seed | Countdown 10, 9, 8, 7, 6, 5, 4, 3, 2, 1 on turns 13 to 22: 10 actions accepted, the game not over before the 10th. The 10th starts turn 23 and the game ends there. |
| T15 | R7 | **A Hunter not dealt with in time ends the game.** The set Hunter with 1 remaining; take no action; seed for the whole action, by result: no second Hunter arrives | Over, defeat, "Detected"; detection 100; the last two messages are the failure message, then the "DISASTER!" one, both on turn 13; no Hunter active; further actions refused |
| T16 | R7 | The set Hunter with 2 remaining; start a turn | Not over; 1 remaining; detection 60; no failure message |
| T17 | R7 | The set Hunter with 1 remaining, threats remaining set to 0; start a turn. Ordinary play cannot reach this; the state is set directly. | Failure message, detection 100, then the victory "Mission Complete" |
| T18 | R7 | The set Hunter with countdown 0; steps 5 and 6 alone; seed: first `randf() < 0.2`, then `>= 0.2` | First: failure message, then the warning; a different Hunter with 10 remaining. Second: failure message only. Then the ending check gives "Detected" both times. |
| T19 | R7 | The set Hunter with 1 remaining and 3 decoys; start a turn | "Detected"; still 3 decoys |
| T20 | R6 | As T14; compare every field, and all four weapons' cost and effectiveness, on each turn | All the same on every turn. (A project that finishes meanwhile: `research_and_upgrades.md` T19.) |
| T21 | R8 | The set Hunter, internal stability 80, no decoy; each strike with a seed for hit roll 1 | The destroyed message; no Hunter active; detection 90; resources down exactly 80 and 400; internal stability, threats remaining 10 and confirmed strikes 0 unchanged; next step `NEXT_TURN`. Then start the turn, by result with no second Hunter: a new signal. |
| T22 | R8 | As T21 with a Hunter that is a civilization (habitable planet, complex) | The same: no salvage, no confirmed strike, threats unchanged |
| T23 | R8 | **A decoy absorbs a Hunter.** The set Hunter with 1 decoy; each strike with a seed for hit roll 1; then start the turn | Decoys 0; the decoy message and not the destroyed one; the same Hunter active; detection 90; no salvage; threats and confirmed strikes unchanged; then turn 13 with 4 remaining |
| T24 | R8 | The set Hunter, 2 decoys, detection 0 set directly so that three hits fit; three Relativistic Strikes, each with a seed for hit roll 1 | Decoys 1, then 0, then 0; the Hunter still active after two and destroyed by the third |
| T25 | R8 | The set Hunter, no decoy, Advanced Decoys owned (set directly); build one, then hit | The decoy is used and the Hunter stays |
| T26 | R9 | The set Hunter, 1 decoy; Relativistic Strike with a seed for hit roll 41 | Detection 80; choice pending; decoys 1; still 5 remaining, still turn 12; the pending title |
| T27 | R9 | After T26, Wait It Out; seeds: first `randf() < 0.55`, then `>= 0.55`; then start the turn | Detection 92; threats 11, then 10, with one draw each; the same Hunter, 4 remaining, decoys 1 |
| T28 | R9 | The set Hunter, detection 30 set directly so that the game goes on; a miss as in T26; emergency collapse with a seed for hit roll 85, without and with a decoy | Without: destroyed, detection 80. With: decoy used, Hunter stays, detection 80. Threats 10 both times. |
| T29 | R9 | As T28, seed for hit roll 86; then start the turn | Detection 75, threats 11, decoys unchanged, the same Hunter with 4 remaining |
| T30 | R10 | The set Hunter; take no action; seeds: first `randf() < 0.35`, then `>= 0.35` | The Hunter line is the last of turn 12 both times. Threats 11 with the "latent threat" line before it, then 10 without. Turn 13, 4 remaining. |
| T31 | R11 | The set Hunter, 1 decoy, Emergency Teleport owned (set directly); use the teleport; by result: no second Hunter | No Hunter active; decoys 1; turn 13 with a new signal or anomaly; archive empty; detection 60 (internal stability 80 gives no rise) |
| T32 | R11 | As T10, spy probe, with Emergency Teleport owned (set directly); use the teleport | No Hunter from before active; the spy probe's choice no longer waiting; turn 14; detection 60 |
| T33 | R12 | The set Hunter, 1 decoy; each reconnaissance weapon | The same Hunter, 5 remaining, decoys 1, turn 12, `rng.state` unchanged |
| T34 | R13 | The set Hunter; hit it on turn 12, and in a fresh game teleport; by result: a Hunter arrives on turn 13 | Such a seed exists for both; a different Hunter, 10 remaining |
| T35 | R14 | The set Hunter with 10, then 1 remaining; then with a choice pending; then no Hunter with and without a choice pending | The five titles, word for word, "1 turns" included |
| T36 | Edge case 1 | The set Hunter, no upgrades, detection 69, then 70; a hit; start the turn | 99 and not over; 100 and "Detected" |
| T37 | Edge case 2 | The set Hunter, detection 55, every Relativistic Strike upgrade and Improved Cloaking owned (set directly). (a) Miss, emergency collapse hits, next turn. (b) Miss, emergency collapse misses. (c) Miss, Wait It Out, next turn, hit, next turn. Rolls fixed by draws. | "Detected" each time, with detection 100 |
| T38 | Edge case 4 | Threats remaining set to 0; by result: a Hunter arrives. Start one turn. | The warning, then the victory "Mission Complete" |
| T39 | Edge case 5 | The set Hunter with 1 remaining, no decoy, then 1 decoy; a hit with a seed for hit roll 1; start the turn | No decoy: not over. One decoy: failure message and "Detected". |
| T40 | R1, Numbers | None needed: collect the messages of the tests above; read each constant | Word for word as given; no `<` or `[` in any; constants equal the tables |
| T41 | R3, R6 | The set Hunter, an upgrade in progress with progress 0: submit its own signal type to the analyzer, then another of its answers. Take no action, any seed, and submit both again. In another game do the same on the arrival turn of T5. | Refused with `HUNTER` and `PLAYER_ACTS` every time; nothing logged; all state, the research progress and both analyzer fields included, and `rng.state` unchanged by each answer; the readout's modulation family `unresolved` on every turn |
| T42 | R4 | As T10, each of the three anomalies: submit the Hunter's own signal type, then another answer. Then, with the ghost signal, choose Ignore and submit both again. | Refused with `ANOMALY_WAITING`, and after Ignore, on turn 14, with `HUNTER`; `PLAYER_ACTS` every time; nothing logged and nothing changed by any answer, `rng.state` included; the anomaly's choice still waiting until Ignore |

In T37 the upgrades make a Relativistic Strike hit on 57 or less, so a miss needs
a hit roll of 58 or more.

The colours in R14 are appearance only and are checked by looking at the
interface. The scope is tested in `scope.md`: a Hunter's theme (T9), a Hunter on
an anomaly's turn (T17), and the same trace on every turn (T18).

## Differences from the prototype

1. **Reconnaissance cannot destroy a Hunter or use up a decoy.** In the prototype a successful probe or spy goes through the same branch of `use_weapon` as a strike and does both. (`hub/decisions.md`, "Reconnaissance and the intel readout".)
2. **On a turn with both an anomaly and a Hunter, weapons and Do Nothing are refused by the rules.** In the prototype only the hidden buttons prevent them; `use_weapon` itself would act on the Hunter. No player can tell the difference. The refusal keeps the rules right without an interface, and agrees with `archive.md` and `reconnaissance.md`.
3. **After such a turn's anomaly choice the game always moves on, or is over.** In the prototype, destroying a tomb world usually leaves the game stuck, and an ending does not stop everything. (`hub/decisions.md`, "Corrections to the prototype".)
4. **No one-second pause** after a Hunter is destroyed. (`hub/decisions.md`, "No timers in the rules".)
5. **Plain values and plain text instead of HTML**, with the prototype's words. (`hub/decisions.md`, "Rules never return markup".)
6. **Random sequences need not match Python's.** (`hub/decisions.md`, "Randomness is injected".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should the Hunter's readout show the replaced signal's estimate on the arrival turn (R3)?** Default: yes, as in the prototype, although it looks unintended.
2. **Should a Hunter be able to arrive on an anomaly's turn, showing the Hunter while offering the anomaly's choices (R4)?** Default: yes, as in the prototype. The player loses a turn against the Hunter and must choose without seeing the anomaly's description. The alternatives are to make no arrival roll on an anomaly's turn, or to drop the anomaly.
3. **Should another Hunter be able to arrive on the very turn the first one wins (R7)?** Default: yes, as in the prototype. It only adds a stray warning before the defeat.
4. **Is it intended that one missed strike on a Hunter cannot be recovered from without the teleport (edge case 2)?** Default: keep the prototype's numbers. With no upgrades a strike on a typical Hunter hits 40% or 50% of the time, so without the teleport such a Hunter ends the run at least half the time, and the emergency collapse never helps against one.
5. **Should "You are safe... for now." be said when the same hit takes detection to 100 (edge case 1)?** Default: yes, as in the prototype.
6. **Should "1 turns remaining" be corrected to "1 turn remaining"?** Default: no; keep the prototype's words.
