# Known worlds

Which civilizations the post remembers, how the hostile ones develop, broadcast
and come back to the scope, what a return changes, and which of all this the
interface may show. Also what the run records for the galactic map: the distance at which
each known world was last read, and the civilizations struck on first contact.

Source: `hub/decisions.md`, "Worlds that remember" and "After the Stage 6 playtest",
and Stages 6 and 6b in `hub/roadmap.md`; for R15 and R16 "The galactic map" and Stage 7. The Python prototype has nothing like it, so no rule here is
read from `reference/`. Stage 8 ("Who is a threat") changes no rule of this spec, only
its tests and measured games.

Owned by other specs, and only referred to here:

- `turn_and_endings.md`: the order of a turn, the ending check, New Game, the log, the balance check.
- `archive.md`: taking no action, its two escalation rolls, the archive and the two counts.
- `weapons.md`: cost, effectiveness and detection of a strike, the choice after a miss.
- `signals.md`: the fields of a signal, its bearing, how its reading and its estimate are rolled, the base readout.
- `galactic_map.md`: the map, and `MapMarks.entries(state)`, through which it gets what R15 and R16 record.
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

A world that was harmless stays quiet for the rest of the run, and leaving it alone has cost
nothing (`archive.md` R7). A world that was a
threat develops, from emerging to developing to advanced, without a word in the
log. Once it has reached a new stage it may come back to the scope in place of a new
signal, usually within a few turns. The readout then gives its designation, the turn
it was first logged and its stage, and the player decides again: strike, now at a
higher price since the world has developed, or leave it alone once more. It does not
come back with the same reading: after a return it stays away until it has developed
further. Only an advanced world keeps coming back, now and then. It is powerful, and
until it is destroyed it broadcasts: every turn it adds 1 to detection, on the scope
or not.

A log over several turns. Lines that have nothing to do with known worlds are
left out:

```
Turn 6: No action taken.
Turn 9: No action taken.
Turn 14: Known world KW-01 has returned to the scope.
Turn 14: No action taken.
Turn 21: Known worlds broadcasting: 1. Detection increased by 1.
Turn 22: Known worlds broadcasting: 1. Detection increased by 1.
Turn 22: Known world KW-01 has returned to the scope.
Turn 22: Salvage from confirmed civilization: +41 resources.
Turn 22: Strike confirmed technosignature. Relativistic strike neutralized a hostile civilization.
```

Two civilizations were spared, on turns 6 and 9. The first was a threat. It was
developing when it came back on turn 14, was spared again, became advanced on
turn 21, and was destroyed on turn 22. It could not have come back between turn 14 and
turn 21, as it had nothing new to show. From turn 23 on nothing broadcasts. What the
list gives for the two worlds:

| When | KW-01, first logged turn 6 | KW-02, first logged turn 9 | At the top |
|---|---|---|---|
| turn 13 | quiet since turn 6 | quiet since turn 9 | KW-02 |
| turn 14 | returned turn 14, developing | quiet since turn 9 | KW-01 |
| turn 21 | returned turn 14, developing | quiet since turn 9 | KW-01 |
| turn 23 | destroyed turn 22 | quiet since turn 9 | KW-01 |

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
| `read_distance` | int, 1 or more | the distance as read (R15) | R15, which names every moment: R7, R10 and R11 |

- The field cannot be called `signal`, which is a keyword of GDScript. `signal_data` is the proposed name; the other names are fixed.
- **`signal_data` is a copy**, its list of traits included, so that nothing done later to the signal on the scope reaches the record. Its `known_world` (R4) is 0, as it was.
- The record with number n is at index n − 1 of the list.
- **`read_distance` is not `signal_data.distance`.** That is the true distance, which the player may never have learned.
- **The record has no field for a bearing.** It is `signal_data.bearing()` (`signals.md`), the same at every return.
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
`destroyed_turn` is 0. **A world is due** if it is a living threat whose `stage`
differs from its `seen_stage`: it has something new to show. Both are worked out when
needed, not stored. A world just added has both stages at `EMERGING`, so it is not due
until it develops.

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
the scope is not changed by it. The record's `read_distance` is set in the same step (R15).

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

Growth comes before the choice of the signal, so a world can return on the very turn
it develops, and then shows the stage it has just reached. A world added on turn N makes its first roll on turn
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
3. **A known world returns,** if the one roll below is made and succeeds. That world is the signal (R8).
4. **Otherwise** an ordinary signal is generated.

The roll of case 3. The first line that applies, and only that one:

| | When | Roll | If it succeeds, pick |
|---|---|---|---|
| a | at least one world is due (R2) | one `randf()` against `KNOWN_WORLD_RETURN_CHANCE` (0.50) | `rng.randi_range(0, n − 1)`, an index into the n due worlds, in the order of the list |
| b | none is due, and at least one living threat is `ADVANCED` | one `randf()` against `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` (0.20) | `rng.randi_range(0, n − 1)`, an index into the n living advanced worlds, in the order of the list |
| c | otherwise | none | |

(`hub/decisions.md`, "After the Stage 6 playtest": a returning world should bring
something new, and an advanced world keeps returning because it is broadcasting.)

- **There is at most one return roll in a turn.** If the roll of line a fails, an ordinary signal comes. The advanced worlds get no roll of their own on that turn.
- In line a only the due worlds are in the pick, each equally likely, whatever their stage. An advanced world that is not due waits until no world is due.
- In line b every living advanced world is in the pick. None of them is due, or line a would apply.
- A world stays due, with a roll on every turn that gets this far, until it returns or is destroyed.
- The pick is made also when n is 1, so that there is one rule for every n. (In Godot 4.8 `randi_range(0, 0)` returns 0 and leaves the generator as it was. So this one call cannot be seen in `rng.state`; see "How to test".)
- **A returning world is always developing or advanced.** An emerging world has never been anything else, so it is never due.
- On a turn on which a decoy has just been spent, no Hunter is active any more, and cases 2 to 4 apply as on any turn.
- Turn 1 has an empty list and so never a return.

When a world is picked, at once:

1. its `last_seen_turn` becomes the turn, and its `seen_stage` its `stage`
2. the signal of R8 is made and put on the scope
3. its `read_distance` becomes the distance as read (R15). Step 2 of the turn has just cleared what was verified, so this is always the new signal's `distance + range_error`, at least 1.
4. log: `Known world {designation} has returned to the scope.`

From then on the world is no longer due. All this stands **even if a Hunter then
replaces it** in step 9. The world did return and the log has said so.

With no Hunter active, the chance of a return on a turn is 0.88 × 0.50 = 0.44 if a
world is due, however many are. It is 0.88 × 0.20 = 0.176 if none is due and an
advanced one is alive, and otherwise 0.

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

- An emerging world costs what it always did. By R7 none comes back, so in play every strike on a returning world costs × 1.25. The rule still asks for the stage. Every new signal, a Hunter and an anomaly cost the usual.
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

- **A hit** by any strike sets `destroyed_turn` to the turn of the strike, and `read_distance` to the distance as read (R15). Everything else is `weapons.md` R9, for a hostile civilization: one confirmed strike, salvage, one threat fewer, the detection increase. This adds no roll and no line of its own.
- A destroyed world stays on the list. It never grows, broadcasts or returns again. As it is marked before the next turn starts, it does not broadcast in that turn.
- **A miss** follows `weapons.md` R10 to R12 without a change: 20 detection as it is a threat, the choice, and the rolls or losses of the choice. Wait It Out makes its two rolls on a returning world too, since the decision lifts only those of taking no action. The first miss changes no field of the record. The choice, if the world survives it, sets `read_distance` (R15) and no other field. The world stays on the list, is not added again (R3), and can return again as R7 says: once it has developed further, or if it is advanced.
- A strike on a new civilization that hits touches no record: there is none, and none is made. It adds an entry to `struck_worlds` (R16).

### R11. Taking no action on a returning world

It logs its usual line, `No action taken.`, adds the
signature to the archive as always, and starts the next turn. **It makes neither of
the two escalation rolls** of `archive.md` R6 (steps 3 and 4), whether or not the
signature was in the archive. So it can never add a threat. (`hub/decisions.md`:
"The world itself is now the consequence.")

It is allowed and refused as in `archive.md` R5. Of the record only `read_distance`
changes: it is set to the distance as read (R15), in the step in which a new civilization
would be added (`archive.md` R6, step 5a).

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

The readout and the panel read known worlds through two functions and nothing else. Both
use no chance and change nothing. The galactic map gets its marks through
`MapMarks.entries(state)`, which `galactic_map.md` owns. Neither function below gives
`read_distance` or anything of `struck_worlds`.

**`KnownWorlds.readout_values(state)`**, for the readout. An empty dictionary when
the signal on the scope has `known_world` 0, which covers a new signal, a Hunter
and an anomaly, and when there is no signal. Otherwise:

| Key (proposed) | Value |
|---|---|
| `designation` | text, `KW-01` |
| `first_turn` | int |
| `stage_name` | `emerging`, `developing` or `advanced` |

**`KnownWorlds.panel_entries(state)`**, for the panel. An array with one dictionary
for each record, empty if there is none. **Every entry has the same five keys:**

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

**The order: the world that changed most recently comes first.** The entries go by
`status_turn` from high to low. For equal turns the higher number comes first. The
order of `GameState.known_worlds` itself never changes (R2).

- The changes that count are being added, returning and being destroyed, since these set `status_turn`. Growth is not one, and nothing in the order may show it.
- In play no two worlds have the same `status_turn`. A turn has one signal that can be added, struck or returned, and a Hunter that replaces it is never added. The rule for equal turns only makes the order certain.

The words around these values are in `main_screen.md`.

**These must never reach the interface**, under any key, in any log line, as a
difference between two entries, or through their order:

- whether a quiet world is a threat, or its `threat_level`
- the present `stage` of a world that is not on the scope, or that it differs from `seen_stage`, which is that the world is due
- which worlds are broadcasting
- how many living threats there are
- the result of any growth roll, return roll or pick
- `is_powerful`, the traits and the modulation of a recorded signal. While the world is on the scope, the usual ways of learning these are the only ones.
- `known_world`, `number` as a value of its own, and the record or its signal as an object
- the true distance of a recorded signal. The map gets `read_distance` in its place.

`stage_name` is `""` for a quiet world and not left out or filled in, since a stage
there would be wrong for some worlds and would tell the threats from the others.

**What the player can work out, and may:**

- A world on the list is a civilization (Open question 3).
- A world that has returned is a threat (`hub/decisions.md`: "A return is honest information").
- A world that has returned as developing and returns again is advanced. Until then the list does not say whether it has developed further.
- An advanced world is powerful.
- The broadcast line gives how many living worlds are advanced. If only one world on the list is left, or if the count is that of all that are left, it also tells which (Open question 5).
- What other rules told while the signal was on the scope: the probe's intel, 20 detection for a miss, or a rise in latent threats after taking no action, with either of its lines, which only a threat can cause (`archive.md` R7). The list does not repeat it.
- A world quiet for long is more likely harmless. It is never certain.

### R14. The draws of a turn

All draws of one turn, in order. Those in bold are new; `turn_and_endings.md` owns
the full table.

| # | Step | Call | Made only if |
|---|---|---|---|
| 1 | 2a | **`randf()` against 0.10, once for each world** | it is a living threat and not advanced; in list order |
| 2 | 3 | `randf()` against 0.12, the anomaly | no Hunter is active, or a decoy has just been spent on it |
| 3 | 3 | the anomaly's type and distance | 2 succeeded |
| 4 | 3 | **one `randf()`, the return: against 0.50 if a world is due, otherwise against 0.20** | 2 was made and failed, and a world is due or a living threat is advanced |
| 5 | 3 | **`randi_range(0, n − 1)`, the pick: n is the number of due worlds, or with none due of living advanced ones** | 4 succeeded |
| 6 | 3 | **`randi_range(-8, 8)`, the range error** | 4 succeeded |
| 7 | 3 | **`randf()` against 0.25, the confidence** | 4 succeeded |
| 8 | 3 | an ordinary signal's fields (`signals.md` R4) | 2 failed, and 4 failed or was not made |
| 9 | 4 | the estimate (`signals.md` R11) | 6 and 7, or 8, were made |
| 10 | 9 | the Hunter's arrival and its fields | as before |
| 11 | 11 | the decay of stability | as before |

**With no living threat none of 1, 4, 5, 6 and 7 is made.** A list that is empty, or
holds only harmless and destroyed worlds, leaves every roll of the game where it
was. So in a game in which nothing is spared the rules of this spec make no difference.

**If no world is due and no living threat is advanced, 4 to 7 are not made,** though 1
is, for every emerging or developing threat. Whether a world is due is decided after all rolls of 1.

Adding, broadcasting, destroying, taking no action on a returning world, the cost
and both functions of R13 make no draw.

The lines a turn can log get two new places: the broadcast line comes before all
others of the turn, a decoy's line included. The line for a return comes where an
anomaly's would.

What R15 and R16 record makes no draw and logs no line, so this table and the lines are
the same as before Stage 7.

### R15. The distance as last read

(`hub/decisions.md`, "The galactic map"; `hub/roadmap.md`, Stage 7: a world is placed "at
the distance as it was last read, not at its true distance".)

**The range of the signal on the scope is verified** once a Stealth Probe has succeeded
on it (its reconnaissance state is `SUCCEEDED`) or the analyzer has verified it
(`analyzer_verified`). A failed probe does not verify it, nor does a Quantum Spy, whether
it succeeds or fails. Step 2 of each turn clears both states, so a range is verified for
one visit only.

**The distance as read** is `KnownWorlds.read_distance(state)`, an int, for the signal on
the scope:

- its `distance` if its range is verified
- otherwise `distance + range_error`, at least 1

There is no upper limit: distance 100 with a range error of 8 reads 108. The function uses
no chance and changes nothing. It is not called when there is no signal on the scope.

**What is recorded for the galactic map, and when.** The same table is in `weapons.md`
R16 and `turn_and_endings.md` R5:

| Moment | Step | What is recorded |
|---|---|---|
| New Game | `turn_and_endings.md` R3, step 1 | `struck_worlds` is emptied, and so is the list of known worlds |
| A civilization becomes a known world | taking no action: `archive.md` R6, step 5a. Wait It Out: `weapons.md` R11, step 4a. An emergency collapse that misses: `weapons.md` R12, step 3a. | the new record's `read_distance` is set to the distance as read |
| A known world returns | `turn_and_endings.md` R4, step 3, once its signal is on the scope and before the line is logged | its `read_distance` is set to the distance as read |
| A returning world is left alone | the same three steps as for a civilization that becomes a known world | its `read_distance` is set to the distance as read |
| A strike hits a returning world | `weapons.md` R9, case 2, item 5 | its `read_distance` is set to the distance as read, together with `destroyed_turn` |
| A strike hits a civilization that is not a known world | `weapons.md` R9, case 2, item 6 | one entry is added at the end of `struck_worlds`: the bearing, the distance as read and the turn |

Nothing is recorded at any other moment. None of this makes a roll or logs a line, and
no rule reads `read_distance` or `struck_worlds`: they are for the galactic map only.

The functions that do it, all in `known_worlds.gd`. No other file writes either record,
but for `GameState.reset()`, which empties them:

| Function | Called for | Does |
|---|---|---|
| `add_from_scope(state)` | the three ways to leave a signal alone (R3) | a new civilization: adds the record, with `read_distance`. A returning world (`known_world` above 0): sets its `read_distance` and nothing else. Any other signal: nothing. |
| `maybe_return(state, rng)` | step 3 of the turn (R7) | sets `read_distance` of the world that returns, after its signal is on the scope |
| `mark_destroyed(state, target)` | a hit on a civilization that is not a Hunter (`weapons.md` R9, case 2) | a returning world: `destroyed_turn` and `read_distance`. A civilization with `known_world` 0: the entry of R16. |

Every way in which a returning world can leave the scope:

| Way | `read_distance` |
|---|---|
| taking no action | set again, in `archive.md` R6, step 5a |
| a miss, then Wait It Out | not by the miss; set again by the choice, before its ending check |
| a miss, then an emergency collapse that misses | the same |
| a miss, then an emergency collapse that hits | not by the miss; set again by the hit |
| a strike that hits | set again by the hit |
| a Hunter takes its place in step 9 of the turn on which it returned | stays as the return set it. The signal on the scope is then the Hunter's, with `known_world` 0, so nothing done to the Hunter reaches the record. |
| the game ends while it is on the scope, by a wrong answer on the analyzer | stays as the return set it, also if a probe had verified the range |

- So what was verified during a visit counts from the end of that visit. **While the world is on the scope its record still has the reading of the return**, also after a probe has succeeded.
- If nothing was verified, setting it again gives the same number, since the signal has not changed.
- **A later return replaces a verified distance by a new reading**, which may be wrong again (Open question 13).
- Between visits it does not change, whatever the world does: growth and broadcasts do not touch it.

### R16. Worlds struck on first contact

`GameState.struck_worlds` is an array with one entry for each civilization that a strike
destroyed without its ever having been a known world, in the order struck. It is empty at
the start and New Game empties it. Nothing else removes or changes an entry. Each entry is
a dictionary with exactly these keys:

| Key | Type | Value |
|---|---|---|
| `bearing` | int, 0 to 359 | `bearing()` of the signal that was struck (`signals.md`) |
| `distance` | int, 1 or more | the distance as read at the strike (R15) |
| `turn` | int | the turn of the strike |

- **An entry is added** in `weapons.md` R9, case 2, item 6: for a hit by a Relativistic Strike, a Dimensional Collapse or an emergency collapse on a civilization that is not a Hunter and has `known_world` 0, whether or not it was a threat.
- **None is added** for a returning world, whose own record is marked destroyed; for a natural source; for a Hunter, even one that is a civilization; for an anomaly; for a miss or a refused strike.
- A struck world is not a known world. It has no number and no designation, and `panel_entries` never has it.
- The entry does not say whether the world was a threat.
- It is part of the state, and `GameState.snapshot()` holds it by value.

## Numbers

All in `scripts/sim/balance.gd`. Source: `hub/decisions.md`, "Worlds that remember",
and for the two return chances "After the Stage 6 playtest".

| Name | Value | Used in |
|---|---|---|
| `KNOWN_WORLD_GROWTH_CHANCE` | 0.10 | R5 |
| `KNOWN_WORLD_SHOUT_DETECTION` | 1 | R6 |
| `KNOWN_WORLD_RETURN_CHANCE` | 0.50 (0.20 in Stage 6) | R7, a world is due |
| `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` | 0.20 (new in Stage 6b) | R7, none is due and an advanced one is alive |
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

1. **Added on turn N, grown and back on turn N + 1.** Possible: chance 0.10 × 0.44 = 0.044 with no Hunter. It returns as `DEVELOPING` and a strike costs × 1.25 at once. Its entry says returned on N + 1. Without the growth it cannot return on N + 1.
2. **A return on the turn a Hunter arrives.** The return line, then the Hunter's warning. The Hunter is on the scope, the readout has no known-world values, and the list says that the world returned this turn. The player had no chance to act on it. It is still a living threat, but it has been seen at its stage and is no longer due: a developing one stays away until it is advanced, and an advanced one comes back only by the roll of 0.20. The estimate stays the returned world's until the next turn, as for any replaced signal (`signals.md` R11).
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
14. **A return for the same world on the next turn.** Possible in two ways: it develops again in step 2a of that turn, or it is advanced and no world is due. The entry then has the later turn. A world that is still `EMERGING` never returns.
15. **Spared again and again.** `first_turn` never changes. `last_seen_turn` is the turn of the last return, not of the last action.
16. **The game ends on Wait It Out or on a missed emergency collapse.** The world has been added before the check and is on the list after the ending. The signal still on the scope is a new one and has no known-world values. If it was a returning world, it keeps them.
17. **The ghost project** adds to `threats_remaining` (`research_and_upgrades.md`). It adds no world.
18. **All living threats are destroyed.** The new draws stop from the next turn on, and a harmless world left on the list starts none of them again.
19. **New Game** empties the list in any state. The next world is `KW-01` again.
20. **Two stages without a return.** A world that becomes developing and then advanced before it comes back is due the whole time and returns once for both, as `ADVANCED`. It is never shown as developing.
21. **A world develops while a Hunter or an anomaly holds the scope.** It is due and stays so. The first turn that gets as far as R7, case 3, has the roll of 0.50.
22. **A due world and an advanced one already seen.** The roll is 0.50 and only the due world can return. The other has no chance on that turn, also if the roll fails.
23. **A reading below 1.** Distance 3 with a range error of −5 is read as 1. Once verified it is 3.
24. **A world verified on one visit and not on the next.** Verified at 50 on turn 14, it has `read_distance` 50 from the end of that turn's action. If it returns on turn 21 with a range error of −5, it has 45 from then on, and keeps it if it is left alone without being verified.
25. **A quiet world whose range was verified before it was left alone** has its true distance as `read_distance`. Whether it is a threat plays no part, here as in every rule of R15.
26. **A returning world after an emergency teleport, with a choice still pending** (edge case 7). The return has set `read_distance`. Neither the probe nor the analyzer is open while the choice is pending, so the choice sets the same number again.
27. **A game that ends on Wait It Out or on a missed emergency collapse.** `read_distance` has been set before the check, of a new record as of an old one.
28. **Two struck worlds alike in every field** are two entries. So is one that is alike to a known world.

## How to test

Requirements this puts on the build: a test can make a `GameState` without a scene;
set every field of a signal; add the signal on the scope to the list; set the
fields of a record; run step 2a alone, and the choice of step 3 alone; start a whole
turn; resolve an action without the next turn (`turn_and_endings.md` R5); and read
`panel_entries` and `readout_values`. All tests are headless and load no scene.

**The start** of each test unless it says otherwise: turn 12, detection 0, threats
remaining 10, resources 850, universe stability 100, internal stability 100 with the
secret police active, no upgrades, no Hunter, an empty list and an empty archive. The 10
threats are set by the test itself and are not the number a game starts with
(`INITIAL_THREATS`, 8). So
each turn started makes one decay draw, `randi_range(0, 1)`, and low stability adds
nothing to detection.

**A returning world that a test puts on the scope itself** has the `read_distance` that its
return would have given it: that of its signal, not verified. So where a test below says
that a record is as it was, `read_distance` is included, unless the range was verified in
between.

**The signals:**

| Name | Fields |
|---|---|
| **T**, a threat | blue shift, habitable planet, complex, distance 50, no traits, `threat_level` 50, `range_error` 3, confidence high, civilization, threat, not powerful |
| **H**, harmless | red shift, habitable planet, complex, distance 80, the rest as T, but not a threat |
| **N**, natural | as T with a gas giant as source; neither a civilization nor a threat |

"A world T, advanced, from turn 5" is a record made by adding T on turn 5, whose
stage is then set directly. Its `seen_stage` is still `EMERGING`, so **a developing or
advanced world T is due** unless the test says "seen". "**Seen**" means that `seen_stage`
is set to the stage too, and for a developing or advanced world `last_seen_turn` to 9.
An emerging world is always seen. Where no turn is given it is turn 5.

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
| BACK | `{"randf": [0.20, 0.50]}` | a world is due: one returns |
| AWAY | `{"randf": [0.50, 1.0]}` | a world is due: none returns |
| AGAIN | `{"randf": [0.10, 0.20]}` | none is due, one is advanced: it returns |
| REST | `{"randf": [0.20, 0.50]}` | none is due, one is advanced: none returns |
| PICK i of n | `{"randi": [0, n - 1], "in": [i, i]}` | the world at index i of the n that can be picked (R7) |

The narrow windows are on purpose. STAY and AGAIN are one window, which fails a roll of
0.10 and passes one of 0.20. BACK and REST are one window, which fails a roll of 0.20
and passes one of 0.50. So no two of the three constants can be swapped unnoticed. The
list for a turn follows R14: one GROW or STAY for each living threat not yet advanced,
then PLAIN, then BACK and PICK, or AWAY, if a world is due after the growth; AGAIN and
PICK, or REST, if none is due and one is advanced; and nothing more if neither. With one
threat (the last column is the first seed that `seed_for` finds in Godot 4.8, trying 0,
1, 2 and so on; a test looks for it and does not write it down):

| The world | Wanted | Draws | Seed |
|---|---|---|---|
| emerging | it grows and returns | GROW, PLAIN, BACK | 13 |
| emerging, or developing and seen | it does not grow, so there is no return roll | STAY, PLAIN | 27 |
| emerging | it grows and does not return | GROW, PLAIN, AWAY | 39 |
| emerging | it grows and an anomaly comes | GROW, EVENT | 367 |
| developing | it does not grow and returns | STAY, PLAIN, BACK | 42 |
| developing | it does not grow and does not return | STAY, PLAIN, AWAY | 27 |
| advanced, seen | it returns | PLAIN, AGAIN | 0 |
| advanced, seen | it does not return | PLAIN, REST | 1 |

The longest list, that of K24, has the seeds 11735, 8373 and 490 for its three picks.

What comes later in the turn, such as a Hunter, is found **by result**
(`turn_and_endings.md`, "How to test"): try seed 1, 2, 3 and so on until the turn
gives it, and fail if none below 100,000 does.

**Counting the draws** is done by replaying: a second generator with the same seed
makes the calls of R14 in order, and the two `rng.state` must be equal. The replay works
out from the records, after its growth rolls, which worlds are due and which are
advanced, and so whether it makes the return roll, against which chance and with which
n. It never asks the rules. Do not count
steps of the generator. `randi_range(0, 0)`, the pick from one world, moves it by
none, and other calls may move it by more than one.

**Statistical** tests use one generator with seed 1 and 20,000 samples. The fixed
seed makes them give the same result on every run. On a draft of the rules K25 gave
0.4378 and 0.4997, and K61 0.1715 and 0.1955.

### The record and adding

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K1 | R2 | None needed: a new `GameState`; then New Game on it, seeds 1 to 20 | The list is empty both times; the signal's `known_world` is 0 |
| K2 | R2, edge case 19 | Worlds T advanced, H, and T destroyed on the list and a returning world on the scope; New Game, any seed. Then add T. | List empty after New Game, no broadcast or return line in the log. The added world is number 1, `KW-01`. |
| K3 | R2, R3 | T on the scope with trait `FRAGILE`; take no action without the next turn, any seed. Then change the signal on the scope: distance 1, `AGGRESSIVE` added to its traits. | One record: number 1, `first_turn` and `last_seen_turn` 12, `stage` and `seen_stage` `EMERGING`, `destroyed_turn` 0, `read_distance` 53. `signal_data` equals the signal as it was before the change, in every field, and is another object. No log line but those of `archive.md`. |
| K4 | R2, edge case 12 | None needed: records with numbers 1, 9, 10, 99, 100 and 101 | `KW-01`, `KW-09`, `KW-10`, `KW-99`, `KW-100`, `KW-101` |
| K5 | R3 | For each of T, H, N and a Hunter made from T, all powerful and with `TECHNOLOGICALLY_ADVANCED`, in fresh games: (a) take no action; (b) a choice pending, Wait It Out; (c) a choice pending, the emergency collapse, seed: damage any, hit roll 86 to 100, a miss at 85%. Without the next turn. | For all three ways the length of the list is 1, 1, 0, 0. `rng.state` is that of the rolls of `archive.md` R6 and `weapons.md` R11 and R12 alone, so adding draws nothing. For (a) these are: T, one, and a second if the first failed; H and N, none. |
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
| K22 | R7, R8 | World T, developing, from turn 5 with trait `FRAGILE`; seed: STAY, PLAIN, BACK. Start turn 13. | A new object on the scope with `known_world` 1. `threat_level`, `phase`, `source`, `signal_type`, `distance`, `traits`, `is_civilization`, `is_threat` are the record's; not powerful, no Hunter, no event. The record: `last_seen_turn` 13, `first_turn` 5, `seen_stage` `DEVELOPING`. One line `Known world KW-01 has returned to the scope.` on turn 13. Appending a trait to the signal does not change the record. |
| K23 | R7 | World T, developing; seed: STAY, PLAIN, AWAY; and STAY, EVENT | An ordinary signal, then an anomaly; `known_world` 0; `last_seen_turn` still 5 and `seen_stage` still `EMERGING`, so it is still due; no return line |
| K24 | R7 | Worlds H; T developing; T advanced, destroyed on turn 8; T developing, seen; T advanced; T emerging; T advanced. Seeds: STAY three times, PLAIN, BACK and PICK 0, 1 and 2 of 3 | `known_world` 2, 5, 7: the pick counts due worlds only, in list order |
| K25 | R7 | Statistical: 20,000 times a fresh start with worlds T, H, T, T, each T developing; start turn 13 | Returns on 0.44 ± 0.01 of all turns, and on 0.50 ± 0.01 of those without an anomaly. Of the returns, worlds 1, 3 and 4 have 1/3 each ± 0.03. World 2 never returns. |
| K26 | R7 | Only worlds H, T advanced but destroyed, and H; seeds 1 to 500; start turn 13 | No return on any seed |
| K27 | R7 | A Hunter active with 1 turn left, one decoy, world T, developing; seed: STAY, PLAIN, BACK. Start turn 13. | The decoy's line, then the return line; decoys 0; the world on the scope |
| K28 | R8, edge case 9 | World T, once powerful and once not. Developing and advanced: bring it back, seed by result, and keep only a turn on which its stage did not change. Emerging: make the signal of R8 from the record directly, as no turn brings it. | `is_powerful`: false, false, true for emerging, developing, advanced when it was not; true three times when it was. The record's `is_powerful` is never changed. |
| K29 | R8 | World T, developing; seeds 1 to 500, by result keep those on which it returns. A second generator replays R14. | `range_error`, `confidence` and the turn's estimate are those of the replay. More than one value of each occurs. |
| K30 | R5, R7, edge case 1 | T added on turn 12 by taking no action, then the seed: GROW, PLAIN, BACK, then start turn 13. In a fresh game STAY, PLAIN. | Returned on turn 13 with `stage` and `seen_stage` `DEVELOPING`, a Relativistic Strike costs 100. Then an ordinary signal; the record has `last_seen_turn` 12 and both stages `EMERGING`. |
| K31 | R7, R13, edge case 2 | World T advanced from turn 5, detection 54; by result: it returns and a Hunter arrives | The lines of turn 13, in order: broadcast, return, the Hunter's warning. The Hunter is on the scope with `known_world` 0. `readout_values` empty. `last_seen_turn` 13, `seen_stage` `ADVANCED`; the entry is `RETURNED`, 13, `advanced`. |

### When a world is due

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K58 | R7, R2 | **A world just added does not return.** One T emerging; seeds 1 to 500; start turn 13 | No return on any seed on which it is still `EMERGING`. Of the seeds on which it grew, a return on some and an ordinary signal on some. |
| K59 | R7 | **A due world returns at 0.50.** One T developing, seed: STAY, PLAIN, then `randf()` in `[0.45, 0.50]`; in a fresh game `[0.50, 0.55]`. One T advanced, not seen, seed: PLAIN, `[0.45, 0.50]`. | Returns; an ordinary signal; returns: the 0.50 is that of a due world, also when it is advanced |
| K60 | R7 | **A world seen at its stage waits until it develops again.** One T developing, seen; seeds 1 to 500; start turn 13. Then in a fresh game the seed: GROW, PLAIN, BACK. | No return on any seed on which it is still `DEVELOPING`; on some of the others. Then it returns, with `last_seen_turn` 13 and `seen_stage` `ADVANCED`. |
| K61 | R7 | **An advanced world already seen returns at 0.20.** One T advanced, seen, seed: PLAIN, then `[0.15, 0.20]`; in a fresh game `[0.20, 0.25]`. Statistical: as K25, each T advanced and seen. | Returns; an ordinary signal. Returns on 0.176 ± 0.01 of all turns, and on 0.20 ± 0.01 of those without an anomaly; worlds 1, 3 and 4 have 1/3 each ± 0.03, world 2 none. |
| K62 | R7, edge case 22 | **Due and seen together: one roll.** Worlds T advanced, seen; T developing; T advanced, seen; T advanced. Seed: STAY, PLAIN, BACK and PICK 0 and 1 of 2. In a fresh game STAY, PLAIN, AWAY and then `[0.0, 0.20]`, a draw that would make a second return roll succeed; beside it a second generator replays R14. | `known_world` 2, then 4. Then an ordinary signal, no return line, `rng.state` equal. |
| K63 | R14 | **No return roll when nothing can return.** Worlds T emerging; T developing, seen; H; T advanced but destroyed. Seeds 1 to 200; keep those on which the first two `randf()` are both 0.10 or more. Beside each an empty list, whose generator has first made two `randf()`. Start turn 13 in both. | `rng.state` equal, and the two snapshots equal but for `known_worlds`. 165 seeds are kept. |
| K64 | R7, edge case 2 | **A return counts also if a Hunter replaces it.** One T developing, detection 60; by result: it returns still developing, and a Hunter arrives. Then take the Hunter away, set detection to 0, and start turn 14 with seeds 1 to 200. | After turn 13 `seen_stage` is `DEVELOPING`. On turn 14 no return on any seed on which it is still `DEVELOPING`. It becomes `ADVANCED` on some seeds. |
| K65 | R5, R7, edge case 14 | **From turn to turn.** One T emerging. Start turns 13 to 17 with a seed for each: GROW, PLAIN, BACK; STAY, PLAIN; GROW, PLAIN, BACK; PLAIN, REST; PLAIN, AGAIN. | A return on turns 13, 15 and 17, an ordinary signal on 14 and 16. The entry after each turn: returned 13, 13, 15, 15, 17, with `developing` twice, then `advanced`. |
| K66 | R7, edge case 20 | **Two stages without a return.** One T emerging. Turns 13 to 15, a seed for each: GROW, PLAIN, AWAY; GROW, PLAIN, BACK; PLAIN, REST | An ordinary signal; a return as `ADVANCED`; an ordinary signal. One return line in all. |

### The draws

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K32 | R14 | Seeds 1 to 200, start turn 13, beside each a second generator that replays R14 from the lists: (a) one T emerging; (b) one T advanced, seen; (c) T emerging, H, T developing, T advanced; (d) as (c) with a Hunter active, 5 turns left; (e) as (c) with detection 60; (f) T emerging, T developing, T advanced, T advanced, all seen | `rng.state` equal on every seed, and the return line names the world of the replay. In (a), (b), (c), (e) and (f) an anomaly, a return and a new signal all occur among the seeds; the returns are 6, 40, 80, 80 and 48. |
| K33 | R14, edge case 18 | Seeds 1 to 200, start turns 13 to 15 without an action between: a list of H, H and T destroyed; beside it an empty list | `rng.state` equal, and the two snapshots equal but for `known_worlds` |
| K34 | R14 | **A game that spares nothing is not touched by the known worlds.** The fixed and the sensible policy of `turn_and_endings.md` R10, played to the end with the seeds of the table below. | The list is empty at the end of each. Every value as in the table. |
| K35 | R10, R11, R13, R14 | `rng.state` before and after: `readout_values`, `panel_entries` and the cost of each weapon, with a returning world on the scope; and taking no action on it, without the next turn | Unchanged |

Each row for K34 is one game (Godot 4.8). Resources and detection are compared with a
tolerance of 0.001, all others exactly.

All six games change with Stage 8b. Each of them strikes harmless civilizations, and such a hit now
makes one more roll, may add a latent threat and no longer costs stability (`weapons.md` R9). So
from the first such hit on every later draw moves. The figures of Stage 8 no longer hold and are
not kept here.

**Where the values come from.** The code order that builds the rule plays the same six games on its
build, puts the values into `GAMES_THAT_SPARE_NOTHING` in `tests/test_known_worlds_runs.gd`, in
the order of the columns below, and gives them in its report. A later spec order fills in this
table from there. Until then the test's own rows are what counts.

| Policy | Seed | Turn | Ending | Resources | Detection | Threats | Universe | Internal | Catalogued | Confirmed | Log entries | `rng.state` |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| fixed | 1 | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |
| fixed | 11 | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |
| fixed | 27 | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |
| sensible | 1 | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |
| sensible | 5 | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |
| sensible | 27 | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |

**The seeds stay.** The point of the test is a game that spares nothing. On a trial copy with the
rule of Stage 8b, which was not kept, all six games end within the turn limits of their policies
with an empty list, so no seed has to be replaced. The test checks the empty list apart from the
measured values. If the build, or a later change, makes one of the six leave a world on the list,
the lowest seed of that policy that is not in the table and gives an empty list takes its place,
and the report of the order says so.

**The policies stay too:** the fixed and the sensible one. The careful policy, which
`turn_and_endings.md` R10 has since Stage 8b, spares civilizations on purpose and has no game here.

If the owner later changes a number of another rule, this table is measured again.

### Acting on a returning world

The rules on cost, power and strikes are tested for all three stages. A turn brings no
emerging world back (R7), so those games start with the world already on the scope.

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
| K43 | R11 | Each stage, the signature not in the archive, then in it; take no action, seed: `[0.0, 0.35]` twice, which would make both escalation rolls succeed | Threats 10; one line, `No action taken.`; the signature in the archive; `NEXT_TURN`; `rng.state` unchanged. With `known_world` 0 the same seed adds a threat. |
| K44 | R12 | Advanced, detection 10. The probe, seed: hit roll 30; in a fresh game 31. The spy, seed: hit roll 50; then a Relativistic Strike, seed: hit roll 60. | The probe succeeds, then fails. The spy succeeds and the signal is suppressed. The strike costs 100, hits, and detection is still 10. |
| K45 | R12 | Emerging, spied on with success and verified by the analyzer; take no action; seed of the next turn: GROW, PLAIN, BACK | On turn 13 the same world, now `DEVELOPING`: both reconnaissance states `UNUSED`, not suppressed, two attempts, not verified, modulation `unresolved`. The probe is accepted, and a right answer is accepted. |
| K46 | edge case 7 | A choice pending and carried over to turn 13, with on the scope in fresh games: T; N; a Hunter; an anomaly; a returning world, developing. Wait It Out. Then the emergency collapse with a hit on T, and on the returning world. | Records added with `first_turn` 13: 1, 0, 0, 0, 0. The hit on T: none. The hit on the returning world: paid × 1.25, `destroyed_turn` 13. |
| K47 | edge case 11 | T added by Wait It Out as in K46, its signature not in the archive; bring it back on the next turn, seed: GROW, PLAIN, BACK; read the base readout; take no action, seed as K43 | "Uncatalogued — not in mission archive" together with `readout_values` for `KW-01`. No threat added; then catalogued. |

### What the interface gets

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K48 | R13 | None needed: on the scope a returning world from turn 5 with each stage; then T, N, a Hunter, an anomaly, no signal | `KW-01`, 5 and the stage's name, and no other key; then an empty dictionary five times |
| K49 | R13 | Records set directly: added 5; added 5, last seen 9 as developing, `stage` now advanced; the same destroyed on 11; added 6 and destroyed on 7 without a return | In this order: KW-03 `DESTROYED`, 11, `""`; KW-02 `RETURNED`, 9, `developing`; KW-04 `DESTROYED`, 7, `""`; KW-01 `QUIET`, 5, `""`. Each entry has exactly the five keys. An empty list gives an empty array. |
| K50 | R13 | **A quiet threat and a quiet harmless world.** Two games, each with T added on turn 5, but in the second `is_threat` false, and nothing else different. Compare the entries at once. Then in the first set the stage to each of the three ids. Then start turn 13 in both, by result: no return in the first. | The two arrays are equal every time, keys, values and types |
| K51 | R13 | World T from turn 5, last seen 9 as emerging; step 2a with GROW, twice | The entry is the same before, between and after |
| K52 | R13 | No chance: every value of `panel_entries` and `readout_values` for T with `HIVE_MIND`, powerful, and for H | Every value is an int, a text or an id, never an object. None holds the name or id of a modulation, a trait or a phase, and no key names a threat. |
| K53 | R13 | No chance: read every `.gd` file under `scripts/ui/`, without comments and the contents of strings | None reads `.known_worlds` or `.known_world`, or calls a function of the class `KnownWorlds` other than `readout_values` and `panel_entries`. Its constants may be read. |
| K54 | R13 | Take a snapshot and `rng.state`; call both functions; change the returned values | Both unchanged |
| K67 | R13 | **The order of the entries.** Records set directly: KW-01 added 5; KW-02 added 6, last seen 14; KW-03 added 7, destroyed 14; KW-04 added 14; KW-05 added 9; KW-06 added 8, last seen 10, destroyed 12 | KW-04, KW-03, KW-02, KW-06, KW-05, KW-01: the latest first, and of the three with turn 14 the higher number first |
| K68 | R13 | **Growth moves nothing.** Worlds T emerging from turn 5; H from 6; T emerging from 6; T developing from 7, seen on 9. Read the entries; step 2a alone, seed: GROW three times; read them again. | The three have grown: `DEVELOPING`, `DEVELOPING`, `ADVANCED`. Both times KW-04, KW-03, KW-02, KW-01, and the two arrays are equal in keys, values, types and order. |
| K69 | R13 | **The order in play.** Worlds T developing from turn 5; H from 6; H from 8. Read the entries. Seed: STAY, PLAIN, BACK; start turn 13; read. A Relativistic Strike that hits, without the next turn; read. Start turn 14, put H on the scope, take no action without the next turn; read. | KW-03, KW-02, KW-01. Then KW-01, KW-03, KW-02. The same order, KW-01 now `DESTROYED`, 13. Then KW-04, KW-01, KW-03, KW-02. |
| K55 | R1, R6, R7 | Collect the log lines of K12 to K31 and K58 to K66 | No line contains `<` or `[`; the two texts match "Numbers" word for word |

### The distance as last read

"Verified" and "not verified" mean the settings of the table under K70.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K70 | R15 | **What verifies a range.** T on the scope. First without chance: the settings of the table below, set directly, each in a fresh game. Then by play, a fresh game each: the probe, seed: hit roll 1 to 60, then 61 to 100; the spy, seed: hit roll 1 to 80, then 81 to 100; the right answer `COMPLEX`; the wrong answer `SIMPLE`. Read `KnownWorlds.read_distance(state)`. | The table. By play: 50, 53; 53, 53; 50; 53. Reading changes neither the snapshot nor `rng.state`. |
| K71 | R15, edge case 23 | **The limits.** No chance: `distance` and `range_error` set to (1, −8), (7, −8), (8, −8), (9, −8), (10, −8), (50, −8), (100, 8); not verified, then `analyzer_verified` true | 1, 1, 1, 1, 2, 42, 108; then the distance: 1, 7, 8, 9, 10, 50, 100 |
| K72 | R3, R15, edge case 25 | **When a world is added.** T, and in fresh games H, both powerful and with `TECHNOLOGICALLY_ADVANCED`; each setting of the table below; then each of the three ways of K5. Afterwards set the distance of the signal on the scope to 1 and `analyzer_verified` to true. | One record. `read_distance` for T 53 not verified and 50 verified; for H 83 and 80. The same after the last change. `struck_worlds` empty. |
| K73 | R7, R15 | **When it returns with another reading.** World T, developing, from turn 5, so with `read_distance` 53; the probe's state `SUCCEEDED` and `analyzer_verified` true, left from turn 12. Seed: STAY, PLAIN, BACK, PICK 0 of 1, then the range error `{"randi": [-8, 8], "in": [-5, -5]}`. Start turn 13. In a fresh game the same with distance 3, so with 6 before. | 45; then 1. The `range_error` of the record's `signal_data` is still 3. |
| K74 | R10, R11, R15 | **After a visit.** World T with `TECHNOLOGICALLY_ADVANCED`, advanced, on the scope as in "Acting on a returning world", with the signal's `range_error` −5 and `read_distance` 45 set directly. Each setting of the table below. Then, a fresh game each: (a) take no action; (b) a choice pending, Wait It Out, any seed; (c) a choice pending, the emergency collapse, seed: damage any, hit roll 86 to 100; (d) a Relativistic Strike, seed: hit roll 1 to 40; (e) the same with a hit roll 41 to 100, then the emergency collapse, seed: damage any, hit roll 1 to 85. | Before the action, and in (e) after the miss, 45 every time. After (a) to (e) 50 if verified, otherwise 45. `destroyed_turn` 12 in (d) and (e), otherwise 0. Still one record, all its other fields as before; `struck_worlds` empty. |
| K75 | R15, edge case 27 | **When the game ends.** As K74 with the probe's state `SUCCEEDED` and detection 90: Wait It Out, any seed; in a fresh game the wrong answer `SIMPLE` | Over both times. 50; then 45. |
| K76 | R7, R15, edge case 2 | **A Hunter in its place.** World T, developing, detection 60; seeds 1 to 400; start turn 13. Beside each a second generator with the same seed: `randf()`, `randf()`; and if the return line is there, `randf()`, `randi_range(0, 0)` and `randi_range(-8, 8)`, the range error e. Where a Hunter has arrived, set the probe's state to `SUCCEEDED`, then for odd seeds take no action, for even ones use a Dimensional Collapse, without the next turn. | Without a return line 53. With one 50 + e, also after what was done to the Hunter. `struck_worlds` empty. A Hunter took the place of the world on some seeds (45 on a draft). |
| K77 | R15, R16 | **Only the map reads them.** No chance: read every `.gd` file under `scripts/`, without comments and the contents of strings | The name `struck_worlds`, and `.read_distance` as a field or as a function, occur in no file but `known_world.gd`, `known_worlds.gd`, `game_state.gd` and the file of the class `MapMarks` |

The settings, and what K70 expects for each:

| Probe's state | Spy's state | `analyzer_verified` | Verified? | K70 |
|---|---|---|---|---|
| `UNUSED` | `UNUSED` | false | no | 53 |
| `FAILED` | `UNUSED` | false | no | 53 |
| `UNUSED` | `SUCCEEDED` | false | no | 53 |
| `UNUSED` | `FAILED` | false | no | 53 |
| `FAILED` | `SUCCEEDED` | false | no | 53 |
| `SUCCEEDED` | `UNUSED` | false | yes | 50 |
| `UNUSED` | `UNUSED` | true | yes | 50 |
| `FAILED` | `FAILED` | true | yes | 50 |
| `SUCCEEDED` | `SUCCEEDED` | true | yes | 50 |

The entries of `struck_worlds` (R16) are tested in `weapons.md`, T94 to T96. That New Game
empties the list, and that a game plays the same whatever the two records hold, is tested in
`turn_and_endings.md`, T95 and T96.

On a draft of these rules, which was not kept, K70 to K76 gave the values above (K72 and K74 with five of the nine settings).

### Whole runs and numbers

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| K56 | all | **A player who spares everything.** Seeds 1 to 50: take no action on every signal and Ignore every anomaly until the game is over; check after every action | Every game ends by turn 100. Numbers run 1, 2, 3 without a gap; no stage ever falls, and none rises by more than one on a turn; a harmless world is always `EMERGING` and `QUIET`; the living advanced threats counted after step 2a match the line of the turn, or there is no line for 0. A world that returns on a turn was due after the growth of that turn, or none was due and it is `ADVANCED`; the test compares with the `seen_stage` of before the turn. The entries go by `status_turn` from high to low, and no two are equal; look up a world's entry by its designation. Some games have a return and some a broadcast. (On a draft of the Stage 8 rule all 50 games ended, the longest on turn 48; 44 had a return and 42 a broadcast, with 94 returns as developing and 141 as advanced. These are for orientation and the test does not compare them.) |
| K57 | Numbers | None needed: read the five constants, one test each | The table in "Numbers" |
| K78 | R3, R5, R7, R14 | **A spared harmless world for 50 turns.** Seeds 1 to 20, each with H uncatalogued, and in a fresh game with its signature in the archive. Set the seed, take no action, start turn 13. Then 49 times: set detection to 0 and threats remaining to 10, clear an anomaly that waits, put N on the scope, take no action, start the next turn. Beside it, with the same seed and the same steps, a game that has N in place of H on turn 12. Then the same with T in place of H, uncatalogued only. | **H:** after the first action `rng.state` as before it, threats remaining 10, one record. The game is not over and the turn is 62, 50 turns on. After every turn: one record, equal in every field to what it was when added, so `EMERGING`, `last_seen_turn` 12 and never due; its entry `QUIET`, 12, `""`; no line that begins with `Known world`; no Hunter. `rng.state` equal to that of the game beside it. **T:** some worlds return and some become `ADVANCED`, so the test can fail (on a draft T returned in all 20 games). |

**What keeps the run of K78 from ending:** threats remaining are never 0; detection is set to
0 before each action, and low stability alone adds less than 2 in a turn, so it reaches
neither 55, where a Hunter can come, nor 100; nothing touches universe stability; and an
anomaly is cleared without a choice. N in place of each later signal keeps any other world
off the list, so a return line could only be that of the world under test.

### Existing tests that change for Stage 8b

Found by running all tests on a trial copy with the rule built, and once more with the outcome of
the new roll turned round, so that a test that passes only by its seed shows too. Of the tests of
this spec one fails. It is not weakened.

| File and test | Why | What it becomes |
|---|---|---|
| `test_known_worlds_runs.gd`: `test_a_game_that_spares_nothing_plays_as_measured` (K34) | its six games hit harmless civilizations | the rows of `GAMES_THAT_SPARE_NOTHING` get the values of the new build, for the same policies and seeds. The comment above them, which names Stage 8, is brought into line. The test itself stays as it is |

All other tests of this spec pass as they are. Those that strike with a fixed outcome strike a threat
or a Hunter, for which no new roll is made.

### Existing tests that change for Stage 8

Found by running all tests against a draft of the whole Stage 8 rule: the limit of 85, the 8
starting threats and the second roll for threats only. No test is weakened or removed. These
are the tests of this spec; others that fail for the same reasons belong to the specs that own them.

| File and test | Rests on | Change |
|---|---|---|
| `test_known_worlds_support.gd` (no tests): `_state` | the starting threats: it takes them from a new `GameState` | it sets `threats_remaining` to 10. This alone mends `test_a_hit_destroys_a_developing_world` (K38), `test_an_emergency_collapse_on_an_advanced_world` (K40), `test_a_miss_and_then_waiting` (K42) and `test_sparing_a_returning_world_never_adds_a_threat` (K43) in `test_known_worlds_acting.gd`. |
| `test_known_worlds.gd`: `_leave_alone`, used by `test_the_three_ways_add_civilizations_only` (K5) | the old second roll: for taking no action it makes the draw also for H | the second draw only for a threat whose first failed. For Wait It Out it stays as it is. |
| `test_known_worlds_runs.gd`: `test_a_game_that_spares_nothing_plays_as_measured` (K34) | all three | the values of the new build, for the same six seeds. The comment on where the rows come from is brought into line. |
| `test_known_worlds_runs.gd`: `test_a_player_who_spares_everything` (K56) | all three, for the course of its games | none: it passes as it stands |

K78 is new in `test_known_worlds_runs.gd`. All other tests of this spec set the truth of their
signals themselves or do not depend on it, and pass as they are.

### Existing tests that change

**For Stage 7.** Done, and kept for the record; `test_stage_5_replay.gd` is gone since Stage 7b. Found by running all 1,207 tests against a draft of R15 and R16: 44 fail
because of it. They compare the whole state, or a whole record, field by field. No test is weakened or
removed: each gets the new field or the new entry in what it expects. This is the whole
list; `weapons.md` and `turn_and_endings.md` say more of their own tests.

| File and test | Change |
|---|---|
| `test_known_worlds_support.gd` (no tests): `_returned`; `test_archive_known_worlds.gd`: `_returning` | they set `read_distance` of the record to that of the signal they put on the scope ("How to test"). This alone mends `test_a_returning_world_is_not_added_again` (K10) in `test_known_worlds.gd`; `test_a_miss_and_then_waiting` (K42) and `test_sparing_a_returning_world_never_adds_a_threat` (K43) in `test_known_worlds_acting.gd`; `test_a_returning_world_never_escalates_and_is_not_added_again` in `test_archive_known_worlds.gd`; `test_t85_other_signals_left_alone_add_nothing` in `test_turn_known_worlds.gd`; `test_a_listed_world_is_not_added_again` (T89) and `test_a_choice_carried_over_by_the_teleport` (T93) in `test_weapons_known_worlds.gd` |
| `test_known_worlds.gd`: `test_the_record_of_a_spared_threat` (K3) | `read_distance` 53 in the record |
| `test_archive_known_worlds.gd`: `test_taking_no_action_after_a_probe` (`archive.md` T36) | a returning world whose probe succeeded ends with `read_distance` 50, its true distance; after a failed probe the record is as before |
| `test_archive.gd`: `test_costs_nothing_and_leaves_the_rest_alone`; `test_rules_together.gd`: `test_no_action_after_a_probe` | `read_distance` in the record expected |
| `test_rules_together.gd`: `test_strike_after_a_probe`, `test_intel_is_cleared_however_the_turn_ends`, `test_a_strike_on_the_next_signal_adds_detection_again` | the entry of `struck_worlds`, best in `_destroy_hostile` and in the changes of the third |
| `test_weapons_known_worlds.gd`: `test_a_hit_marks_the_world_whatever_the_strike` (T84) | besides `_returned`: the second game has an entry in `struck_worlds`, which is left out of "the rest" and checked on its own |
| `test_strikes.gd`: 21 tests | `weapons.md` |
| `test_turn_known_worlds.gd`: `test_t78_every_roll_of_a_turn_with_known_worlds`, `test_t85_a_civilization_left_alone_is_added`, `test_t90_a_due_world_beside_one_seen_advanced`; `test_turn.gd`: `test_new_game_resets_everything`; `test_game_state.gd`: three tests; `test_stage_5_replay.gd`: `test_t73_a_game_without_sparing_plays_as_in_stage_5` | `turn_and_endings.md` |

`test_a_snapshot_holds_the_records_by_value` in `test_known_worlds_interface.gd` compares
the keys of `to_dict()` with the fields of the record in their order, so `read_distance` has
the same place in both. K70 to K77 are new.

**For Stage 6b.** Done, and kept for the record. Found by running all 1,086 tests of Stage 6 against a draft of the return rule and of
the order of the entries: 23 fail. The change of the log line makes others fail; see
below the table. No test is weakened or removed.

| File and test | Why | Change |
|---|---|---|
| `test_known_worlds_support.gd` (no tests) | the windows and the log line | BACK and AWAY as above, AGAIN and REST new; `NO_ACTION` is `No action taken.`; a way to add a world as "seen". T75 and T79 of `turn_and_endings.md` use BACK with a due world and pass with the new window. |
| `test_known_worlds_turn.gd`: `test_a_world_returns` (K22), `test_the_pick_counts_living_threats` (K24), `test_share_of_returns` (K25), `test_a_return_on_the_turn_of_a_decoy` (K27), `test_an_advanced_world_is_powerful` (K28), `test_the_reading_is_new` (K29), `test_grown_and_back_on_the_next_turn` (K30), `test_the_draws_of_a_turn` (K32) | an emerging world no longer returns, and the chance is 0.50 | the set-ups and values above; `_replay` follows R14, with the due and the advanced worlds |
| `test_known_worlds_turn.gd`: `test_no_return` (K23), `test_harmless_and_destroyed_worlds_never_return` (K26) | they pass as they are, but no longer prove anything: an emerging world makes no return roll | the set-ups above |
| `test_known_worlds_turn.gd`: `test_lines_are_plain_and_word_for_word` (K55) | it reads what the tests before it logged | it stays the last test of the file, after K58 to K66 |
| `test_known_worlds_acting.gd`: `test_a_new_visit_starts_without_intel` (K45), `test_a_returning_world_that_is_not_catalogued` (K47) | they bring back an emerging world | GROW in place of STAY |
| `test_known_worlds_interface.gd`: `test_panel_entries` (K49) | the order of the entries | the order above |
| `test_known_worlds_runs.gd`: `test_a_player_who_spares_everything` (K56) | `_check_worlds` takes entry i for world i | it looks up the entry by designation, and checks the returns and the order |
| `test_known_worlds.gd`: `test_return_chance` (K57); `test_balance.gd`: `test_every_number_has_the_value_in_the_specs`, `test_no_constant_is_unchecked` | the value 0.50 and the new constant | 0.50; `KNOWN_WORLD_ADVANCED_RETURN_CHANCE`, 0.20, in both files |
| `test_turn_known_worlds.gd`: `test_t78_every_roll_of_a_turn_with_known_worlds` | its replay of the return roll | `turn_and_endings.md` |
| `test_field_manual.gd`: `test_t4_every_text` | the text shows the constant | `field_manual.md` |
| `test_main_known_worlds_panel.gd`: `test_t86_every_status`, `test_t87_a_full_list_fits`, `test_t88_nothing_tells_a_quiet_threat`, `test_t89_scrolling`, `test_r19_a_world_added_by_the_last_choice`; `test_main_known_worlds_signal.gd`: `test_t94_spared_returned_and_destroyed_by_play` | the order of the entries; T94 waits for an emerging world to return | `main_screen.md` |

The log line is a rule of `archive.md`, which owns the tests that change with it. In the
files of this spec they are `test_the_record_of_a_spared_threat` (K3) and
`test_sparing_a_returning_world_never_adds_a_threat` (K43), and the constant
`NO_ACTION` is all they need.

K58 to K66 are new in `test_known_worlds_turn.gd`, K67 to K69 in
`test_known_worlds_interface.gd`.

## How the roadmap maps to this spec

Stage 8b in `hub/roadmap.md` changes no rule of this spec. Its rule for a hit on a harmless
civilization is in `weapons.md` R9; here only the measured games of K34 follow it.

The acceptance lines of Stage 8 in `hub/roadmap.md` that concern this spec:

| Acceptance line | Rules | Tests, or the spec that owns it |
|---|---|---|
| Known worlds follow without a change to their rules: a spared harmless civilization is still recorded and never develops | R3, R5, R7 | K78; K5, K12, K26, K33 |
| Sparing a harmless civilization costs nothing | none here | `archive.md` R6, R7; K78 for the first action |
| Every other test of earlier stages still passes | | "Existing tests that change for Stage 8" |

The acceptance lines of Stage 7 in `hub/roadmap.md` that concern this spec:

| Acceptance line | Rules | Tests, or the spec that owns it |
|---|---|---|
| Every signal has a bearing; a known world keeps one for the whole run | R2 | `signals.md` |
| Worlds struck on first contact are recorded | R16 | `weapons.md` T94 to T96; `turn_and_endings.md` T95 |
| This record is for the map only and no rule reads it | R15, R16 | K77; `turn_and_endings.md` T96 |
| A world is placed at the distance as it was last read | R15 | K70 to K76; `galactic_map.md` for the marker |
| The replay test still passes, and the balance check is unchanged | R14 | `turn_and_endings.md` T36, and T73 as it was until Stage 7b |
| Every test of earlier stages still passes | | "Existing tests that change" |

The acceptance lines of Stage 6b in `hub/roadmap.md` that concern this spec:

| Acceptance line | Rules | Tests, or the spec that owns it |
|---|---|---|
| A known world returns only when there is something new to see | R2, R7, R14 | K22 to K25, K30, K32, K58 to K66; K57 for the two chances |
| Everything else about a return is as in Stage 6 | R8 to R12 | K26 to K29, K31, K36 to K47 |
| A game in which nothing is spared plays as in Stage 5 | R14 | K33, K34. The replay test compared play with Stage 5 until Stage 7b; since then it has a recording of its own (`turn_and_endings.md` R9) |
| The balance check | none here | `turn_and_endings.md` |
| The known-worlds panel: the most recent change at the top | R13 | K49, K67, K68, K69; `main_screen.md` for the lines and the size |
| The known-worlds panel: only spared worlds are listed | R3 | K5, K7 |
| `No action taken.` | R11 | K43; `archive.md` |
| Every test of earlier stages still passes | | "Existing tests that change" |
| The field manual says what is true | the numbers | `field_manual.md` |

The acceptance lines of Stage 6 in `hub/roadmap.md`:

| Acceptance line | Rules | Tests, or the spec that owns it |
|---|---|---|
| The record | R2 | K1 to K4 |
| Adding | R3, R4 | K3, K5 to K11 |
| Only a threat develops | R5, R13 | K12 to K15; K50 and K51 for what is shown |
| Broadcasting | R6 | K16 to K21 |
| Returning, as changed in Stage 6b | R7, R8 | K22 to K31, K58 to K66 |
| A strike on a returning world | R8, R9, R10 | K28, K36 to K42; `weapons.md` |
| Taking no action on a returning world | R11 | K43; `archive.md` |
| Reconnaissance, the analyzer and suppression | R12 | K44, K45; `reconnaissance.md`, `analyzer.md` |
| The readout | R13 for the values | K48; `main_screen.md` for the lines, `signals.md` for the base readout |
| The known-worlds panel | R13 for the values and their order | K49 to K53, K67 to K69; `main_screen.md` for the panel, `console_theme.md` for its look |
| The field manual | the numbers | `field_manual.md` |
| Victory and the other endings unchanged | R12 | K18, K19; `turn_and_endings.md` R6 |
| The order of random draws; no draw without a living threat; the replay of Stage 5, which ended with Stage 7b | R14 | K32, K33, K34; `turn_and_endings.md` R4, R9 |
| The balance check | none here | `turn_and_endings.md` R10 |
| The four numbers, with the fifth of Stage 6b | Numbers | K57 |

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
9. **Should a world be kept from returning on two turns in a row?** Mostly settled by the owner: a world returns once for each new stage. Two cases are left (edge case 14). Default: no further rule. An advanced world may return on two turns in a row, with a chance of 0.176 at most for the second.
10. **Should a return count as seen when a Hunter replaced it at once?** Default: yes. The log and the list have said that it returned, and at which stage. The cost is that the player loses that chance to act, and a developing world then stays away until it is advanced.
11. **Should a world that went through two stages unseen return twice?** Default: no, once, as advanced. It has only its present stage to show. After that it returns as any advanced world does.
12. **Should there be a chance to strike a spared world at the usual cost?** With the new rule there is none, since a world comes back only once it has developed. Default: no. It follows from the owner's decision, and the delay is what sparing costs.
13. **Should a distance that was once verified be kept when the world returns with a new reading?** Default: no. The map shows the distance as last read, so a world verified at 50 may stand at 45 after its next return, until it is verified again. The alternative is that a verified distance is never replaced.
