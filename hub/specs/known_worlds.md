# Known worlds

Which civilizations the post remembers, how the hostile ones develop, broadcast
and come back to the scope, what a return changes, and which of all this the
interface may show.

Source: `hub/decisions.md`, "Worlds that remember", and Stage 6 in
`hub/roadmap.md`. The Python prototype has nothing like it, so no rule here is
read from `reference/`.

Owned by other specs, and only referred to here:

- `turn_and_endings.md`: the order of a turn, the ending check, New Game, the log, the balance check.
- `archive.md`: taking no action, its two escalation rolls, the archive and the two counts.
- `weapons.md`: cost, effectiveness and detection of a strike, the choice after a miss.
- `signals.md`: the fields of a signal, how its reading and its estimate are rolled, the base readout.
- `reconnaissance.md`: the Stealth Probe, the Quantum Spy, their intel, and suppression.
- `analyzer.md`: the frequency analyzer.
- `hunters.md`, `anomalies.md`, `internal_security.md`: Hunters, anomalies, the emergency teleport.
- `main_screen.md`: the known-worlds panel, the readout's lines and their words.
- `field_manual.md`: what the manual says of known worlds.

## What the player sees and does

The player leaves a civilization alone. It goes on a list of known worlds, with a
designation: `KW-01`, `KW-02` and so on. The list says when the world was first
logged and that it has been quiet since. It does not say whether the world is
dangerous.

A world that was harmless stays quiet for the rest of the run. A world that was a
threat develops, from emerging to developing to advanced, without a word in the
log. On some later turn it may come back to the scope in place of a new signal.
The readout then gives its designation, the turn it was first logged and its
stage, and the player decides again: strike, now at a higher price if the world
has developed, or leave it alone once more. An advanced world is powerful, and
until it is destroyed it broadcasts: every turn it adds 1 to detection, on the
scope or not.

A log over several turns. Lines that have nothing to do with known worlds are
left out:

```
Turn 6: No action taken. Signal logged to archive.
Turn 9: No action taken. Signal logged to archive.
Turn 14: Known world KW-01 has returned to the scope.
Turn 14: No action taken. Signal logged to archive.
Turn 21: Known worlds broadcasting: 1. Detection increased by 1.
Turn 22: Known worlds broadcasting: 1. Detection increased by 1.
Turn 22: Known world KW-01 has returned to the scope.
Turn 22: Salvage from confirmed civilization: +41 resources.
Turn 22: Strike confirmed technosignature. Relativistic strike neutralized a hostile civilization.
```

Two civilizations were spared, on turns 6 and 9. The first was a threat. It was
developing when it came back on turn 14, was spared again, became advanced on
turn 21, and was destroyed on turn 22. From turn 23 on nothing broadcasts. What
the list gives for the two worlds:

| When | KW-01, first logged turn 6 | KW-02, first logged turn 9 |
|---|---|---|
| turn 13 | quiet since turn 6 | quiet since turn 9 |
| turn 14 | returned turn 14, developing | quiet since turn 9 |
| turn 21 | returned turn 14, developing | quiet since turn 9 |
| turn 23 | destroyed turn 22 | quiet since turn 9 |

On turn 21 the list still says "developing". That was the stage when the world was
last seen. The broadcast line tells the player that some world is advanced, not
which one.

## Rules

### R1. Conventions

- All chance goes through the injected `RandomNumberGenerator` (`rng` below). "A roll of p" is one call, true when `rng.randf() < p`. A roll of exactly p is false.
- Make exactly the rolls the rules list, in that order, and no others.
- Rules return plain values and plain text, never markup. Code compares ids, never display names.
- "The turn" of an event is the turn number (`GameState.turn`) when it happens.
- "Step" followed by a number is a step of `turn_and_endings.md` R4. Step **2a** is new and stands between steps 2 and 3. The other steps keep their numbers.
- "Strike" is a Relativistic Strike, a Dimensional Collapse, or the emergency collapse after a miss.
- **A returning world** is the signal on the scope when it came there by R7. Everywhere else in the specs, "ordinary signal" means a signal that is neither a Hunter nor an anomaly, so a returning world is one. Only its making differs.
- The rules are in `scripts/sim/known_worlds.gd` (`class_name KnownWorlds`), without state of their own. One record is a `KnownWorld`, in `scripts/sim/known_world.gd`. Both extend `RefCounted`.

### R2. The record

The list is `GameState.known_worlds`: an array of records in the order they were
added. It is empty at the start and New Game empties it. Nothing ever removes a
record or changes the order.

| Field | Type | When added | Changed by |
|---|---|---|---|
| `number` | int: 1, 2, 3 ... | the length of the list, itself included | never |
| `signal_data` | a `SignalData` | a copy of the signal as it was | never |
| `first_turn` | int | the turn | never |
| `last_seen_turn` | int | the turn | R7 |
| `stage` | stage id | `EMERGING` | R5 |
| `seen_stage` | stage id | `EMERGING` | R7 |
| `destroyed_turn` | int, 0 while it is not destroyed | 0 | R10 |

- The field cannot be called `signal`, which is a keyword of GDScript. `signal_data` is the proposed name; the other names are fixed.
- **`signal_data` is a copy**, its list of traits included, so that nothing done later to the signal on the scope reaches the record. Its `known_world` (R4) is 0, as it was.
- The record with number n is at index n − 1 of the list.
- **The designation** is `KW-` followed by the number with at least two digits: `KW-01`, `KW-09`, `KW-10`, `KW-99`, `KW-100`. (`"KW-%02d" % number`)
- A record is part of the game's state, so `GameState.snapshot()` must hold it by value. For that, `KnownWorld` has a `to_dict()` that returns every field by name, as `SignalData` has.

| Stage id | Shown as |
|---|---|
| `EMERGING` | emerging |
| `DEVELOPING` | developing |
| `ADVANCED` | advanced |

The stages always go in this order. They have nothing to do with the trait
`TECHNOLOGICALLY_ADVANCED`, which a world of any stage may have, nor with the
field `stage` of an anomaly, which is an integer on the signal.

**A living threat** is a record whose `signal_data.is_threat` is true and whose
`destroyed_turn` is 0. This is worked out when needed, not stored.

### R3. When a world is added

A civilization that is still there when its turn ends becomes a known world. In
exactly three places, the signal on the scope is offered to the list:

| After | Place | Why there |
|---|---|---|
| taking no action | after the signature has gone into the archive (`archive.md` R6, step 5) | the action's rolls and lines are done |
| Wait It Out | after its rolls, before its ending check (`weapons.md` R11) | the list is right also when the check ends the game |
| an emergency collapse that misses | after its detection and its threat, before its ending check (`weapons.md` R12) | the same |

It is added only if **all** of these hold:

1. it is a civilization (`is_civilization`)
2. it is not a Hunter, even one that is a civilization
3. it is not an anomaly
4. its `known_world` is 0, so it is not on the list already (R4)

Adding makes no roll and logs nothing. `first_turn` and `last_seen_turn` are the
number of the turn being ended, since the next turn has not started. The signal on
the scope is not changed by it.

Whether the world is a threat plays no part: both kinds are added in the same way.

**Not added:**

- a signal that a strike destroys
- a signal after a first miss while the choice is pending. It is added, or not, by the choice.
- a signal that is only probed, spied on or analyzed. What then ends the turn decides.
- a signal that a Hunter replaces as it arrives. The player never had it on the scope.
- whatever the emergency teleport leaves behind. In play that is always a Hunter.
- anything on a refused action

### R4. The link from a signal to its record

`SignalData` gets one more field, `known_world`, an int. It is 0 for every signal
that is generated, for a Hunter and for an anomaly. For a returning world it is
the number of its record. `to_dict()` includes it.

The link is on the signal and not beside it in the state, so that whatever
replaces the signal takes the link away with it: a Hunter that arrives in step 9
has 0, and needs no rule here.

The signal just added by R3 keeps 0. It leaves the scope with the next turn. If
the game ends instead, it stays on the scope as the new signal it was.

`known_world` changes nothing in the analyzer, the scope, the signature or the
estimate.

### R5. Growth

Step 2a, first half. For each living threat whose stage is not `ADVANCED`, in the
order of the list: a roll of `KNOWN_WORLD_GROWTH_CHANCE` (0.10). If it succeeds,
the stage moves up by one.

- One roll for each such world and turn, so at most one stage a turn.
- No roll for a world that is not a threat, is destroyed, or is advanced already. A world that is not a threat stays `EMERGING` for ever.
- It happens on every turn, also with a Hunter active and also if the turn then brings an anomaly.
- It logs nothing, and nothing else tells the player (R13).
- `seen_stage` does not change.

Growth comes before the choice of the signal, so a world that returns shows the
stage it has just reached. A world added on turn N makes its first roll on turn
N + 1. On average each stage takes 10 turns.

### R6. Broadcasting

Step 2a, second half, after all growth rolls. Count the living threats that are
`ADVANCED`, those included that became so a moment ago. If the count is 0, nothing
happens. Otherwise:

1. The amount is count × `KNOWN_WORLD_SHOUT_DETECTION` (1). Detection rises by it, held at 100 (`MAX_DETECTION_LEVEL`).
2. Log, with the new turn's number: `Known worlds broadcasting: {count}. Detection increased by {amount}.`

Both are whole numbers without a decimal place. The line gives the full amount also
when the limit has cut the rise short, as the line for low internal stability does.
It is one line however many worlds broadcast, and it names none. No roll is made.

It happens on every turn, also with a Hunter active, also if one of these worlds
then returns on the same turn.

**Why before step 3:** the rise is there when step 9 compares detection with 55, so
a broadcast can bring a Hunter on the same turn, and when step 12 checks for an
ending. No ending check is made in step 2a itself. The turn runs to its end.

The earliest broadcast of a world added on turn N is on turn N + 2.

### R7. Returning

Step 3 has a new case between the anomaly and the ordinary signal. The first case
that applies:

1. **A Hunter is active** (and no decoy sends it away now): the Hunter. No return, no roll for one.
2. **The anomaly roll succeeds:** an anomaly. No roll for a return.
3. **There is a living threat:** a roll of `KNOWN_WORLD_RETURN_CHANCE` (0.20). If it succeeds, pick one: `rng.randi_range(0, n − 1)`, an index into the n living threats in the order of the list. That world is the signal (R8).
4. **Otherwise** an ordinary signal is generated.

- With no living threat, case 3 makes no roll at all.
- The pick is made also when n is 1, so that there is one rule for every n. (In Godot 4.8 `randi_range(0, 0)` returns 0 and leaves the generator as it was. So this one call cannot be seen in `rng.state`; see "How to test".)
- Every living threat is equally likely, whatever its stage and however recently it was seen. A world may return on two turns in a row.
- On a turn on which a decoy has just been spent, no Hunter is active any more, and cases 2 to 4 apply as on any turn.
- Turn 1 has an empty list and so never a return.

When a world is picked, at once:

1. its `last_seen_turn` becomes the turn, and its `seen_stage` its `stage`
2. the signal of R8 is made and put on the scope
3. log: `Known world {designation} has returned to the scope.`

This stands **even if a Hunter then replaces it** in step 9. The world did return
and the log has said so.

The chance on a turn with a living threat and no Hunter is 0.88 × 0.20 = 0.176,
however many living threats there are.

### R8. The returning signal

It is a new `SignalData`. The record's own is never put on the scope.

| Field | Value |
|---|---|
| `threat_level`, `phase`, `source`, `signal_type`, `distance`, `traits` | the record's; the traits as a copy, in the same order |
| `is_civilization`, `is_threat` | the record's, not worked out again |
| `is_powerful` | true if the record's is true **or** the stage is `ADVANCED` |
| `range_error`, then `confidence` | rolled anew, in this order, as in `signals.md` R4 steps 10 and 11 |
| `known_world` | the record's number |
| all others | as for any ordinary signal |

`is_powerful` in the record stays as it was, so that the record goes on holding the
signal as it was first met.

Step 4 then rolls the technosignature estimate as for any civilization. So the
reading is new and can be wrong again, while the world is the same. Its trace has
the same shape and theme, but its details and the analyzer's spectrum come from the
signal's values, `range_error` among them, and so usually differ
(`scope.md` R5, `analyzer.md` R5).

**An advanced world is powerful with everything the existing rules give a powerful
target** (`weapons.md` R5, R6): 30 less effectiveness for all four weapons, and 30
detection from a strike that hits, without a detection roll. A world that was
powerful already loses the 30 once, not twice.

### R9. What a strike on a returning world costs

The usual cost (`weapons.md` R4, Logistics included) of a Relativistic Strike, a
Dimensional Collapse and an emergency collapse is multiplied by
`KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` (1.25) if the world's stage is
`DEVELOPING` or `ADVANCED`.

- An emerging world costs what it always did. So does every new signal, a Hunter and an anomaly.
- **The Stealth Probe and the Quantum Spy keep their cost.** They are not strikes.
- Advanced is not dearer than developing: 1.25, not 1.25 twice.
- The result is not rounded. This one cost is what is shown, compared with the resources and paid.

| Strike | Distance | Usual | × 1.25 | Usual, Logistics | × 1.25 |
|---|---|---|---|---|---|
| Relativistic Strike | 1 | 40.8 | 51 | 33.456 | 41.82 |
| | 50 | 80 | 100 | 65.6 | 82 |
| | 100 | 120 | 150 | 98.4 | 123 |
| Dimensional Collapse, emergency or not | 1 | 204 | 255 | 167.28 | 209.1 |
| | 50 | 400 | 500 | 328 | 410 |
| | 100 | 600 | 750 | 492 | 615 |

The stage cannot change while the world is on the scope: growth comes in step 2a,
and step 3 always puts something on the scope after it.

### R10. What a strike does

- **A hit** by any strike sets `destroyed_turn` to the turn of the strike. Everything else is `weapons.md` R9, for a hostile civilization: one confirmed strike, salvage, one threat fewer, the detection increase. This adds no roll and no line of its own.
- A destroyed world stays on the list. It never grows, broadcasts or returns again. As it is marked before the next turn starts, it does not broadcast in that turn.
- **A miss** follows `weapons.md` R10 to R12 without a change: 20 detection as it is a threat, the choice, and the rolls or losses of the choice. Wait It Out makes its two rolls on a returning world too, since the decision lifts only those of taking no action. The world stays on the list as it was, is not added again (R3), and can return.
- A strike on a new civilization that hits touches no record: there is none.

### R11. Taking no action on a returning world

It logs its usual line, `No action taken. Signal logged to archive.`, adds the
signature to the archive as always, and starts the next turn. **It makes neither of
the two escalation rolls** of `archive.md` R6 (steps 3 and 4), whether or not the
signature was in the archive. So it can never add a threat. (`hub/decisions.md`:
"The world itself is now the consequence.")

It is allowed and refused as in `archive.md` R5. No field of the record changes.

### R12. What a return means for the rest

| What | On a returning world | Rule in |
|---|---|---|
| Stealth Probe, Quantum Spy | as on any civilization, once each for every time it is on the scope. Costs as usual. An advanced world is powerful, so their effectiveness is 30 less. | `reconnaissance.md` R3 to R5 |
| Intel | what was learned on an earlier visit is not kept. Step 2 has cleared it. | `reconnaissance.md` R11 |
| Suppression | works, for this visit only. A hit on a suppressed advanced world adds no detection from the strike. It does not stop the broadcasts, and the cost stays × 1.25. | `reconnaissance.md` R13, `weapons.md` R6 |
| Analyzer | open, with two attempts, and the modulation is `unresolved` again. A right answer works and rewards as usual. | `analyzer.md` R2, R7, R8 |
| Archive status | looked up by signature as always, almost always "Catalogued" (edge case 11) | `signals.md` R12 |
| Catalogued | the same signature again changes nothing | `archive.md` R10 |
| Confirmed strikes | one more for a hit, once for each world, as a destroyed world never returns | `archive.md` R10 |
| Victory and the other endings | unchanged. The list is not looked at. | `turn_and_endings.md` R6 |

The number of living threats and `threats_remaining` are two different things.
Adding a world, its growth and its return do not change `threats_remaining`.

### R13. What the interface gets

The interface reads known worlds through two functions and nothing else. Both use
no chance and change nothing.

**`KnownWorlds.readout_values(state)`**, for the readout. An empty dictionary when
the signal on the scope has `known_world` 0, which covers a new signal, a Hunter
and an anomaly, and when there is no signal. Otherwise:

| Key (proposed) | Value |
|---|---|
| `designation` | text, `KW-01` |
| `first_turn` | int |
| `stage_name` | `emerging`, `developing` or `advanced` |

**`KnownWorlds.panel_entries(state)`**, for the panel. An array with one dictionary
for each record, in the order of the list, empty if there is none. **Every entry
has the same five keys:**

| Key (proposed) | Value |
|---|---|
| `designation` | text, `KW-01` |
| `first_turn` | int |
| `status` | `QUIET`, `RETURNED` or `DESTROYED` |
| `status_turn` | int, below |
| `stage_name` | the name of `seen_stage` for `RETURNED`, otherwise `""` |

The status is the first that applies:

| Status | When | `status_turn` |
|---|---|---|
| `DESTROYED` | `destroyed_turn` is above 0 | `destroyed_turn` |
| `RETURNED` | `last_seen_turn` is above `first_turn` | `last_seen_turn` |
| `QUIET` | otherwise | `last_seen_turn`, which is then `first_turn` |

The words around these values are in `main_screen.md`.

**These must never reach the interface**, under any key, in any log line, or as a
difference between two entries:

- whether a quiet world is a threat, or its `threat_level`
- the present `stage` of a world that is not on the scope, or that it differs from `seen_stage`
- which worlds are broadcasting
- how many living threats there are
- the result of any growth roll, return roll or pick
- `is_powerful`, the traits and the modulation of a recorded signal. While the world is on the scope, the usual ways of learning these are the only ones.
- `known_world`, `number` as a value of its own, and the record or its signal as an object

`stage_name` is `""` for a quiet world and not left out or filled in, since a stage
there would be wrong for some worlds and would tell the threats from the others.

**What the player can work out, and may:**

- A world on the list is a civilization (Open question 3).
- A world that has returned is a threat (`hub/decisions.md`: "A return is honest information").
- An advanced world is powerful.
- The broadcast line gives how many living worlds are advanced. If only one world on the list is left, or if the count is that of all that are left, it also tells which (Open question 5).
- What other rules told while the signal was on the scope: the probe's intel, 20 detection for a miss, or the line `Inaction has allowed a latent threat to escalate!`. The list does not repeat it.
- A world quiet for long is more likely harmless. It is never certain.

### R14. The draws of a turn

All draws of one turn, in order. Those in bold are new; `turn_and_endings.md` owns
the full table.

| # | Step | Call | Made only if |
|---|---|---|---|
| 1 | 2a | **`randf()` against 0.10, once for each world** | it is a living threat and not advanced; in list order |
| 2 | 3 | `randf()` against 0.12, the anomaly | no Hunter is active, or a decoy has just been spent on it |
| 3 | 3 | the anomaly's type and distance | 2 succeeded |
| 4 | 3 | **`randf()` against 0.20, the return** | 2 was made and failed, and there is a living threat |
| 5 | 3 | **`randi_range(0, n − 1)`, the pick** | 4 succeeded |
| 6 | 3 | **`randi_range(-8, 8)`, the range error** | 4 succeeded |
| 7 | 3 | **`randf()` against 0.25, the confidence** | 4 succeeded |
| 8 | 3 | an ordinary signal's fields (`signals.md` R4) | 2 failed, and 4 failed or was not made |
| 9 | 4 | the estimate (`signals.md` R11) | 6 and 7, or 8, were made |
| 10 | 9 | the Hunter's arrival and its fields | as before |
| 11 | 11 | the decay of stability | as before |

**With no living threat none of 1, 4, 5, 6 and 7 is made.** A list that is empty, or
holds only harmless and destroyed worlds, leaves every roll of the game where it
was. So a game in which nothing is spared plays exactly as it did in Stage 5.

Adding, broadcasting, destroying, taking no action on a returning world, the cost
and both functions of R13 make no draw.

The lines a turn can log get two new places: the broadcast line comes before all
others of the turn, a decoy's line included. The line for a return comes where an
anomaly's would.

## Numbers

All in `scripts/sim/balance.gd`. Source: `hub/decisions.md`, "Worlds that remember".

| Name | Value | Used in |
|---|---|---|
| `KNOWN_WORLD_GROWTH_CHANCE` | 0.10 | R5 |
| `KNOWN_WORLD_SHOUT_DETECTION` | 1 | R6 |
| `KNOWN_WORLD_RETURN_CHANCE` | 0.20 | R7 |
| `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` | 1.25 | R9 |

The two digits of a designation are its format and not a balance number.

Texts, all new:

| Where | Text |
|---|---|
| Log, step 2a | `Known worlds broadcasting: {count}. Detection increased by {amount}.` |
| Log, step 3 | `Known world {designation} has returned to the scope.` |
| Stage names | `emerging`, `developing`, `advanced` |
| Designation | `KW-` and the number, at least two digits |

## Edge cases

1. **Added on turn N, grown and back on turn N + 1.** Possible: chance 0.10 × 0.176 = 0.0176. It returns as `DEVELOPING` and a strike costs × 1.25 at once. Its entry says returned on N + 1. Without the growth it returns as `EMERGING` at the usual cost.
2. **A return on the turn a Hunter arrives.** The return line, then the Hunter's warning. The Hunter is on the scope, the readout has no known-world values, and the list says that the world returned this turn. The player had no chance to act on it. It is not lost: it is still a living threat. The estimate stays the returned world's until the next turn, as for any replaced signal (`signals.md` R11).
3. **A Hunter on the scope while worlds grow and broadcast.** Step 2a runs in full on each of the Hunter's turns. Nothing returns until it is gone. Ignoring a Hunter for its 10 turns with two advanced worlds costs 20 detection.
4. **Broadcasting takes detection to 55 or past it.** From 54 with one advanced world, step 9 of the same turn finds 55 and rolls for a Hunter.
5. **Broadcasting takes detection to 100.** The turn runs on: a signal, income, research, the arrival roll, the decay. Step 12 then ends the game as Detected on that turn. The player sees the new signal but cannot act on it.
6. **Victory while a world is broadcasting.** The last threat is destroyed on turn N. On turn N + 1 the other world still broadcasts, with its line and its detection, and step 12 finds Mission Complete first, even at detection 100. The list stays readable after the ending.
7. **A choice still pending after an emergency teleport** is about what the new turn brought (`weapons.md`, edge case 16):
   - *a new civilization:* Wait It Out, or an emergency collapse that misses, adds it, with the new turn's number, although the player never struck it. A collapse that hits does not.
   - *a natural source, a Hunter or an anomaly:* never added.
   - *a returning world:* the collapse costs × 1.25 from developing on and destroys it on a hit. Otherwise it stays on the list and is not added again.
8. **A missed strike on a returning world, then Wait It Out.** Detection rises by 20 and 12, and the two rolls of `weapons.md` R11 can add a threat. One record before, one after.
9. **An advanced world that was powerful before.** A Relativistic Strike without upgrades has 60%, as for any powerful target, not 30%. While such a world is emerging or developing it is powerful as well.
10. **A world destroyed by an emergency collapse** is destroyed like any other, with the turn of the collapse. The cost was × 1.25 if it was developing or advanced.
11. **A returning world that is not catalogued.** The signature of a spared civilization is in the archive, except after edge case 7: Wait It Out catalogues nothing. Such a world can come back with "Uncatalogued — not in mission archive" beside its designation. Both are true. Taking no action on it still makes no escalation roll and now catalogues it.
12. **More than 99 worlds.** `KW-100` follows `KW-99`. There is no limit, and no number is used twice.
13. **Two spared worlds alike in every field** are two records. A signal is recognised by its `known_world`, never by comparing fields or signatures. A new signal with the signature of a known world is a new signal.
14. **A return for the same world on the next turn**, or while it is still `EMERGING`. Both can happen. The entry then has the later turn.
15. **Spared again and again.** `first_turn` never changes. `last_seen_turn` is the turn of the last return, not of the last action.
16. **The game ends on Wait It Out or on a missed emergency collapse.** The world has been added before the check and is on the list after the ending. The signal still on the scope is a new one and has no known-world values. If it was a returning world, it keeps them.
17. **The ghost project** adds to `threats_remaining` (`research_and_upgrades.md`). It adds no world.
18. **All living threats are destroyed.** The new draws stop from the next turn on, and a harmless world left on the list starts none of them again.
19. **New Game** empties the list in any state. The next world is `KW-01` again.

## How to test

Requirements this puts on the build: a test can make a `GameState` without a scene;
set every field of a signal; add the signal on the scope to the list; set the
fields of a record; run step 2a alone, and the choice of step 3 alone; start a whole
turn; resolve an action without the next turn (`turn_and_endings.md` R5); and read
`panel_entries` and `readout_values`. All tests are headless and load no scene.

**The start** of each test unless it says otherwise: turn 12, detection 0, threats
remaining 10, resources 850, universe stability 100, internal stability 100 with the
secret police active, no upgrades, no Hunter, an empty list and an empty archive. So
each turn started makes one decay draw, `randi_range(0, 1)`, and low stability adds
nothing to detection.

**The signals:**

| Name | Fields |
|---|---|
| **T**, a threat | blue shift, habitable planet, complex, distance 50, no traits, `threat_level` 50, `range_error` 3, confidence high, civilization, threat, not powerful |
| **H**, harmless | red shift, habitable planet, complex, distance 80, the rest as T, but not a threat |
| **N**, natural | as T with a gas giant as source; neither a civilization nor a threat |

"A world T, advanced, from turn 5" is a record made by adding T on turn 5, whose
stage is then set directly.

**Fixing the draws.** Set up the state, find a seed with the helper in
`tests/helpers.gd`, set `rng.seed`, then start the turn, so that its draws are the
first. An entry `{"randf": [low, high]}` fits when low <= draw < high, and
`{"randi": [from, to], "in": [low, high]}` when the integer lies within both ends.

| Name | Entry | Outcome |
|---|---|---|
| GROW | `{"randf": [0.0, 0.10]}` | the world grows |
| STAY | `{"randf": [0.10, 0.20]}` | it does not |
| EVENT | `{"randf": [0.0, 0.12]}` | an anomaly |
| PLAIN | `{"randf": [0.12, 1.0]}` | no anomaly |
| BACK | `{"randf": [0.10, 0.20]}` | a world returns |
| AWAY | `{"randf": [0.20, 1.0]}` | none returns |
| PICK i of n | `{"randi": [0, n - 1], "in": [i, i]}` | the living threat at index i |

STAY and BACK are the same narrow window on purpose. It fails a roll of 0.10 and
passes one of 0.20, so the two constants cannot be swapped unnoticed. The list for a
turn follows R14: one GROW or STAY for each living threat not yet advanced, then
PLAIN, then BACK and PICK, or AWAY. With one emerging threat:

| Wanted | Draws |
|---|---|
| it grows and returns | GROW, PLAIN, BACK |
| it stays emerging and returns | STAY, PLAIN, BACK |
| it grows and does not return | GROW, PLAIN, AWAY |
| it grows and an anomaly comes | GROW, EVENT |

What comes later in the turn, such as a Hunter, is found **by result**
(`turn_and_endings.md`, "How to test"): try seed 1, 2, 3 and so on until the turn
gives it, and fail if none below 100,000 does.

**Counting the draws** is done by replaying: a second generator with the same seed
makes the calls of R14 in order, and the two `rng.state` must be equal. Do not count
steps of the generator. `randi_range(0, 0)`, the pick from one world, moves it by
none, and other calls may move it by more than one.

**Statistical** tests use one generator with seed 1 and 20,000 samples. The fixed
seed makes them give the same result on every run.

### The record and adding

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K1 | R2 | None needed: a new `GameState`; then New Game on it, seeds 1 to 20 | The list is empty both times; the signal's `known_world` is 0 |
| K2 | R2, edge case 19 | Worlds T advanced, H, and T destroyed on the list and a returning world on the scope; New Game, any seed. Then add T. | List empty after New Game, no broadcast or return line in the log. The added world is number 1, `KW-01`. |
| K3 | R2, R3 | T on the scope with trait `FRAGILE`; take no action without the next turn, any seed. Then change the signal on the scope: distance 1, `AGGRESSIVE` added to its traits. | One record: number 1, `first_turn` and `last_seen_turn` 12, `stage` and `seen_stage` `EMERGING`, `destroyed_turn` 0. `signal_data` equals the signal as it was before the change, in every field, and is another object. No log line but those of `archive.md`. |
| K4 | R2, edge case 12 | None needed: records with numbers 1, 9, 10, 99, 100 and 101 | `KW-01`, `KW-09`, `KW-10`, `KW-99`, `KW-100`, `KW-101` |
| K5 | R3 | For each of T, H, N and a Hunter made from T, all powerful and with `TECHNOLOGICALLY_ADVANCED`, in fresh games: (a) take no action; (b) a choice pending, Wait It Out; (c) a choice pending, the emergency collapse, seed: damage any, hit roll 86 to 100, a miss at 85%. Without the next turn. | For all three ways the length of the list is 1, 1, 0, 0. `rng.state` is that of the same calls without this spec, so adding draws nothing. |
| K6 | R3 | An anomaly waiting, any seed: (a) take no action; (b) a choice pending as well, Wait It Out | (a) refused, list empty. (b) list empty |
| K7 | R3 | T on the scope, in fresh games, without the next turn: a strike that hits; a strike that misses, choice pending; then the emergency collapse with resources 10, refused; the probe and the spy, hit and miss; a right and a wrong analyzer answer; taking no action with the game over | List empty after each |
| K8 | R3 | Detection 60, list empty; start turn 13 for seeds 1 to 200; then for each seed a Hunter active and on the scope, and the emergency teleport with its turn | List empty every time. A Hunter arrived on some seeds. |
| K9 | R3, edge case 16 | Detection 90, a choice pending on T; Wait It Out in full, any seed. The same with N. | Over, Detected, turn 12. One record with `first_turn` 12, then none. `readout_values` empty. |
| K10 | R3, R4, edge cases 8, 15 | World T, emerging, from turn 5, returned on turn 12 and on the scope (`known_world` 1), powerful and with `TECHNOLOGICALLY_ADVANCED`. The three ways of K5 in fresh games. | The list has one record each time, equal to what it was before in every field |
| K11 | R3, edge case 13 | T added on turn 12; a second signal equal to T in every field, added on turn 13 | Two records, numbers 1 and 2, first turns 12 and 13 |

### Growth and broadcasting

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K12 | R5 | Six worlds from turn 5: T emerging, T developing, T advanced, H, T destroyed on turn 8, T emerging. Seed: GROW, STAY, GROW. Step 2a alone. | Stages: `DEVELOPING`, `DEVELOPING`, `ADVANCED`, `EMERGING`, `EMERGING`, `DEVELOPING`. `rng.state` is that after three `randf()`. Every `seen_stage` as it was. The only new line is the broadcast of the third. |
| K13 | R5 | As K12 with only the two emerging worlds; seed: GROW, STAY; then in a fresh game STAY, GROW | Only the first grows; only the second grows. The rolls are in list order. |
| K14 | R5 | One T emerging; step 2a twice, seed: GROW, GROW | `DEVELOPING` after the first, `ADVANCED` after the second. No line after the first. |
| K15 | R5 | Statistical: 20,000 worlds T, emerging, on one list; step 2a once | Share that is `DEVELOPING` 0.10 ± 0.01; none is `ADVANCED` |
| K16 | R6 | Turn 13, detection 10. Worlds: T advanced; T developing; T advanced, destroyed; T developing; H. Seed: GROW, STAY. Step 2a alone. | Detection 12. Exactly one new line, on turn 13: `Known worlds broadcasting: 2. Detection increased by 2.` |
| K17 | R6 | Worlds T developing, H, and T advanced but destroyed; seed: STAY; step 2a alone | Detection unchanged, no line |
| K18 | R6, edge case 5 | Two worlds T advanced, detection 99.5, threats remaining 5; start turn 13, any seed | The line says 2 and 2. Detection 100. Step 3 has put something new on the scope, resources 857. Over, Detected, turn 13. The first line of the turn is the broadcast, the last the ending. |
| K19 | R6, edge case 6 | As K18 with threats remaining 0 | Over, Mission Complete, turn 13, with the same first line. `panel_entries` has both worlds. |
| K20 | R6, edge case 4 | One world T advanced, detection 54; start turn 13 for seeds 1 to 100. Beside it the same with the world destroyed. | Detection is 55 at least on every seed. With the living world a Hunter arrives on some seeds; with the destroyed one on none. |
| K21 | R5, R6, edge case 3 | A Hunter active with 5 turns left, detection 10, worlds T emerging and T advanced; seed: GROW. Start turn 13. | First world `DEVELOPING`; detection 11; the broadcast line; the Hunter on the scope with 4 turns left; no return line. `rng.state` is that after `randf()` and `randi_range(0, 1)`. |

### Returning

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K22 | R7, R8 | World T from turn 5 with trait `FRAGILE`; seed: STAY, PLAIN, BACK. Start turn 13. | A new object on the scope with `known_world` 1. `threat_level`, `phase`, `source`, `signal_type`, `distance`, `traits`, `is_civilization`, `is_threat` are the record's; not powerful, no Hunter, no event. The record: `last_seen_turn` 13, `first_turn` 5. One line `Known world KW-01 has returned to the scope.` on turn 13. Appending a trait to the signal does not change the record. |
| K23 | R7 | The same; seed: STAY, PLAIN, AWAY; and STAY, EVENT | An ordinary signal, then an anomaly; `known_world` 0; `last_seen_turn` still 5; no return line |
| K24 | R7 | Worlds H, T emerging, T destroyed, T advanced, T developing. Seeds: STAY, STAY, PLAIN, BACK and PICK 0, 1 and 2 of 3 | `known_world` 2, 4, 5: the pick counts living threats only, in list order |
| K25 | R7 | Statistical: 20,000 times a fresh start with worlds T, H, T, T, all emerging; start turn 13 | Returns on 0.176 ± 0.01 of all turns, and on 0.20 ± 0.01 of those without an anomaly. Of the returns, worlds 1, 3 and 4 have 1/3 each ± 0.03. World 2 never returns. |
| K26 | R7 | Only worlds H, and T destroyed; seeds 1 to 500; start turn 13 | No return on any seed |
| K27 | R7 | A Hunter active with 1 turn left, one decoy, world T; seed: STAY, PLAIN, BACK. Start turn 13. | The decoy's line, then the return line; decoys 0; the world on the scope |
| K28 | R8, edge case 9 | World T with each stage, once powerful and once not; bring it back, seed by result | `is_powerful`: false, false, true for emerging, developing, advanced when it was not; true three times when it was. The record's `is_powerful` is never changed. |
| K29 | R8 | World T; 500 seeds, by result keep those on which it returns. A second generator replays R14. | `range_error`, `confidence` and the turn's estimate are those of the replay. More than one value of each occurs. |
| K30 | R5, R7, edge case 1 | T added on turn 12 by taking no action, then the seed: GROW, PLAIN, BACK, then start turn 13. In a fresh game STAY, PLAIN, BACK. | Returned on turn 13 with `stage` and `seen_stage` `DEVELOPING`, a Relativistic Strike costs 100; then `EMERGING` and 80 |
| K31 | R7, R13, edge case 2 | World T advanced from turn 5, detection 54; by result: it returns and a Hunter arrives | The lines of turn 13, in order: broadcast, return, the Hunter's warning. The Hunter is on the scope with `known_world` 0. `readout_values` empty. `last_seen_turn` 13, `seen_stage` `ADVANCED`; the entry is `RETURNED`, 13, `advanced`. |

### The draws

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K32 | R14 | Seeds 1 to 200, start turn 13, beside each a second generator that replays R14 from the lists: (a) one T emerging; (b) one T advanced; (c) T emerging, H, T developing, T advanced; (d) as (c) with a Hunter active, 5 turns left; (e) as (c) with detection 60 | `rng.state` equal on every seed. In (a), (b), (c) and (e) an anomaly, a return and a new signal all occur among the seeds. |
| K33 | R14, edge case 18 | Seeds 1 to 200, start turns 13 to 15 without an action between: a list of H, H and T destroyed; beside it an empty list | `rng.state` equal, and the two snapshots equal but for `known_worlds` |
| K34 | R14 | **A game that spares nothing plays as in Stage 5.** The two policies of `turn_and_endings.md` R10, played to the end with the seeds of the table below. | The list is empty at the end of each. Every value as in the table. |
| K35 | R10, R11, R13, R14 | `rng.state` before and after: `readout_values`, `panel_entries` and the cost of each weapon, with a returning world on the scope; and taking no action on it, without the next turn | Unchanged |

The values for K34 were measured on the build of Stage 5, before any rule of this
spec existed (Godot 4.8). Each row is one game. Resources and detection are
compared with a tolerance of 0.001, all others exactly.

| Policy | Seed | Turn | Ending | Resources | Detection | Threats | Universe | Internal | Catalogued | Confirmed | Log entries | `rng.state` |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| fixed | 1 | 12 | `DETECTED` | 280.8 | 100 | 8 | 93 | 53 | 9 | 3 | 34 | -1210433449768061765 |
| fixed | 11 | 27 | `DETECTED` | 575.6 | 100 | 3 | 93 | 25 | 17 | 7 | 74 | 8432204524433088288 |
| fixed | 27 | 26 | `MISSION_COMPLETE` | 684.2 | 63.6 | 0 | 100 | 40 | 19 | 10 | 65 | -6131431726149805014 |
| sensible | 1 | 30 | `DETECTED` | 192.6 | 100 | 2 | 100 | 79 | 20 | 9 | 61 | 1148150380745901246 |
| sensible | 5 | 64 | `MISSION_COMPLETE` | 194.728 | 34.3 | 0 | 100 | 53 | 36 | 13 | 151 | 2560034869020232619 |
| sensible | 27 | 26 | `MISSION_COMPLETE` | 283.48 | 31 | 0 | 100 | 88 | 19 | 10 | 48 | -3702151252477562691 |

If the owner later changes a number of another rule, this table is measured again.

### Acting on a returning world

"On the scope" here means a returning world with `known_world` 1, made by R8 from
a world T from turn 5 with the stage given, its record's `last_seen_turn` 12 and
`seen_stage` equal to `stage`. Actions are resolved without the next turn.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K36 | R9 | No chance: every cell of the table in R9, for each stage; the emergency collapse by paying for it; the probe and the spy; a new signal T; a Hunter | The table, tolerance 0.001, with the usual cost for `EMERGING`. Probe 60 and spy 102 at distance 50 for every stage. New signal and Hunter: the usual cost. |
| K37 | R9 | Developing. Resources 100, then 99.99; a Relativistic Strike, any seed. A choice pending; resources 500, then 499.99; the emergency collapse. | The strike: accepted and paid in full; then refused with the usual line. The collapse: accepted and paid in full; then refused with its usual line, and the choice stays pending. |
| K38 | R10 | Developing, detection 10; a Relativistic Strike, seed: detection roll `[0.3, 1.0]`, hit roll 1 to 90 | `destroyed_turn` 12; confirmed strikes 1; threats 9; detection 10; resources 750 plus 28 to 50. The lines are the two of `weapons.md` R9 and no more. `rng.state` is that after the detection, hit and salvage calls. |
| K39 | R8, R10 | Advanced, detection 10; a Relativistic Strike, seed: hit roll 60; then in a fresh game 61 | Effectiveness 60. Hit: detection 40, destroyed, no detection roll made. Miss: detection 30, choice pending, `destroyed_turn` 0. |
| K40 | R10, edge case 10 | Advanced and with `TECHNOLOGICALLY_ADVANCED`, a choice pending; the emergency collapse, seed: damage any, hit roll 1 to 85; in a fresh game 86 to 100 | Resources down by 500 before salvage. Hit: `destroyed_turn` 12, threats 9. Miss: `destroyed_turn` 0, threats 11, one record. |
| K41 | R10 | After K38, K39 and K40 with a hit: start 100 turns, setting detection to 0 before each and threats remaining to 10 | The world never returns, its stage never changes, and there is no broadcast line |
| K42 | R10, edge case 8 | Developing, detection 10, a strike that misses (hit roll 91 to 100), then Wait It Out, seed: `[0.55, 1.0]`, then `[0.0, 0.35]` | Detection 42; threats 11; one record, not destroyed, its stage and turns as before |
| K43 | R11 | Each stage, the signature not in the archive, then in it; take no action, seed: `[0.0, 0.35]` twice, which would make both escalation rolls succeed | Threats 10; one line, `No action taken. Signal logged to archive.`; the signature in the archive; `NEXT_TURN`; `rng.state` unchanged. With `known_world` 0 the same seed adds a threat. |
| K44 | R12 | Advanced, detection 10. The probe, seed: hit roll 30; in a fresh game 31. The spy, seed: hit roll 50; then a Relativistic Strike, seed: hit roll 60. | The probe succeeds, then fails. The spy succeeds and the signal is suppressed. The strike costs 100, hits, and detection is still 10. |
| K45 | R12 | Emerging, spied on with success and verified by the analyzer; take no action; seed of the next turn: STAY, PLAIN, BACK | On turn 13 the same world: both reconnaissance states `UNUSED`, not suppressed, two attempts, not verified, modulation `unresolved`. The probe is accepted, and a right answer is accepted. |
| K46 | edge case 7 | A choice pending and carried over to turn 13, with on the scope in fresh games: T; N; a Hunter; an anomaly; a returning world, developing. Wait It Out. Then the emergency collapse with a hit on T, and on the returning world. | Records added with `first_turn` 13: 1, 0, 0, 0, 0. The hit on T: none. The hit on the returning world: paid × 1.25, `destroyed_turn` 13. |
| K47 | edge case 11 | T added by Wait It Out as in K46, its signature not in the archive; bring it back; read the base readout; take no action, seed as K43 | "Uncatalogued — not in mission archive" together with `readout_values` for `KW-01`. No threat added; then catalogued. |

### What the interface gets

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K48 | R13 | None needed: on the scope a returning world from turn 5 with each stage; then T, N, a Hunter, an anomaly, no signal | `KW-01`, 5 and the stage's name, and no other key; then an empty dictionary five times |
| K49 | R13 | Records set directly: added 5; added 5, last seen 9 as developing, `stage` now advanced; the same destroyed on 11; added 6 and destroyed on 7 without a return | In order: `QUIET`, 5, `""`; `RETURNED`, 9, `developing`; `DESTROYED`, 11, `""`; `DESTROYED`, 7, `""`. Each entry has exactly the five keys. An empty list gives an empty array. |
| K50 | R13 | **A quiet threat and a quiet harmless world.** Two games, each with T added on turn 5, but in the second `is_threat` false, and nothing else different. Compare the entries at once. Then in the first set the stage to each of the three ids. Then start turn 13 in both, by result: no return in the first. | The two arrays are equal every time, keys, values and types |
| K51 | R13 | World T from turn 5, last seen 9 as emerging; step 2a with GROW, twice | The entry is the same before, between and after |
| K52 | R13 | No chance: every value of `panel_entries` and `readout_values` for T with `HIVE_MIND`, powerful, and for H | Every value is an int, a text or an id, never an object. None holds the name or id of a modulation, a trait or a phase, and no key names a threat. |
| K53 | R13 | No chance: read every `.gd` file under `scripts/ui/`, without comments and the contents of strings | None reads `.known_worlds` or `.known_world`, or calls a function of the class `KnownWorlds` other than `readout_values` and `panel_entries`. Its constants may be read. |
| K54 | R13 | Take a snapshot and `rng.state`; call both functions; change the returned values | Both unchanged |
| K55 | R1, R6, R7 | Collect the log lines of K12 to K31 | No line contains `<` or `[`; the two texts match "Numbers" word for word |

### Whole runs and numbers

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K56 | all | **A player who spares everything.** Seeds 1 to 50: take no action on every signal and Ignore every anomaly until the game is over; check after every action | Every game ends by turn 100. Numbers run 1, 2, 3 without a gap; no stage ever falls, and none rises by more than one on a turn; a harmless world is always `EMERGING` and `QUIET`; the living advanced threats counted after step 2a match the line of the turn, or there is no line for 0. Some games have a return and some a broadcast. |
| K57 | Numbers | None needed: read the four constants, one test each | The table in "Numbers" |

## How the roadmap maps to this spec

The acceptance lines of Stage 6 in `hub/roadmap.md`:

| Acceptance line | Rules | Tests, or the spec that owns it |
|---|---|---|
| The record | R2 | K1 to K4 |
| Adding | R3, R4 | K3, K5 to K11 |
| Only a threat develops | R5, R13 | K12 to K15; K50 and K51 for what is shown |
| Broadcasting | R6 | K16 to K21 |
| Returning | R7, R8 | K22 to K31 |
| A strike on a returning world | R8, R9, R10 | K28, K36 to K42; `weapons.md` |
| Taking no action on a returning world | R11 | K43; `archive.md` |
| Reconnaissance, the analyzer and suppression | R12 | K44, K45; `reconnaissance.md`, `analyzer.md` |
| The readout | R13 for the values | K48; `main_screen.md` for the lines, `signals.md` for the base readout |
| The known-worlds panel | R13 for the values | K49 to K53; `main_screen.md` for the panel, `console_theme.md` for its look |
| The field manual | the numbers | `field_manual.md` |
| Victory and the other endings unchanged | R12 | K18, K19; `turn_and_endings.md` R6 |
| The order of random draws; no draw without a living threat; the replay of Stage 5 | R14 | K32, K33, K34; `turn_and_endings.md` R4 |
| The balance check | none here | `turn_and_endings.md` R10 |
| The four numbers | Numbers | K57 |

## Sentences in other specs that this rule makes untrue

In specs that this plan does not revise. Until they are revised, read them as in the
last column.

| Where | It says | Correct reading |
|---|---|---|
| `anomalies.md` R2, item 3 | "If that chance was false, an ordinary signal" | a known world may return instead (R7) |
| `anomalies.md` R2, last paragraph | the arrival message is logged "before any other message of that turn, except the line for a decoy a Hunter has just taken" | the broadcast line comes before both (R14) |
| `internal_security.md` R12, "What follows from step 6" | "the new turn brings a new signal or an anomaly"; "The new turn brings a new signal, so any suppression ... is gone" | it may bring a returning world. The suppression is gone all the same, as step 2 clears it. |
| `internal_security.md` R13, items 1, 3 and 4 | "there is something new on the scope", "the new signal" | it may be a returning world. The pending choice is then about that one (edge case 7). |
| `analyzer.md`, edge case 12 | the teleport "brings a new signal" | the same |
| `reconnaissance.md`, edge case 16 | "HOSTILE indicators" implies a civilization, but "no value, block or log line says it" | true of reconnaissance. For a returning world the return line and the readout say it already (Open question 3). |
| `reconnaissance.md`, Open question 13 | "powerful" "can only be inferred from the effectiveness on the weapons' buttons" | the stage `advanced` in the readout tells it as well (R8) |

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should an emergency collapse that misses add the world?** The roadmap's examples name only taking no action and waiting. Default: yes. The roadmap's general sentence, "a civilization that is still there when its turn ends", covers it, and the line logged says that the target endures.
2. **Should a signal be added that a Hunter's arrival replaces, or that the teleport leaves behind?** Default: no. The player did not spare it. The cost is that a threat can slip away unseen.
3. **May the list tell the player that a spared signal was a civilization?** A natural source that is left alone does not appear on it, so the list answers, after the fact, what the analyzer answers before. Default: yes. It follows from the decision that every spared civilization is listed.
4. **Should the list give the present stage of a returned world?** Default: no, the stage at its last return. The present one would show growth the post has not observed, and which world is broadcasting.
5. **May the broadcast line give a world away?** The roadmap wants the line to say how many, and also that nothing tells a quiet threat from a quiet harmless world. When only one world on the list is left undestroyed, the first breaks the second. Default: keep the line as the roadmap gives it. The player has earned the conclusion, and the list still does not draw it.
6. **Should the broadcast line give the amount actually added when detection is held at 100?** Default: no, the full amount. The game is lost on that turn unless it is won.
7. **Should Wait It Out on a returning world still make its two rolls?** Default: yes. The decision lifts only the rolls of taking no action, and the roadmap says that a failed strike follows the existing rules. So waiting after a miss is worse than having done nothing.
8. **Should a right answer on the analyzer be rewarded again on each return?** A player who noted the modulation the first time can take a turn off the research project without a risk. Default: yes. The roadmap says that the analyzer works on a returning world as on any civilization.
9. **Should a world be kept from returning on two turns in a row?** Default: no. Each turn is a roll of its own.
