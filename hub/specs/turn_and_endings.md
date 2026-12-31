# The turn and the endings

What a run starts with, what New Game resets, the order in which a turn happens,
which actions end a turn, the event log, and the five ways a run ends. It also
holds the index of every constant in the prototype's `GameConstants`, and the
balance check.

Written from `reference/darkforest.py`; "Source" lines name the function each
rule was read from. `hub/decisions.md` overrides the prototype. Its section "One
resource" replaces the prototype's research economy: resources are the only
currency, and an upgrade is owned when its research is complete. Its section "The
oddities, settled" decides the five endings, what a decoy does, and how stability
decays under the secret police. Its section "Worlds that remember" adds the known
worlds of Stage 6; only their place in the state, in the turn and among the rolls is
given here. Its section "After the Stage 6 playtest" changes when a known world
returns, and Stage 6b of `hub/roadmap.md` changes the wording of three log lines. Its
section "The galactic map" adds two records to the state for Stage 7, which no rule reads. Its
section "Rules for sectors" adds the traces of strikes for Stage 7b; what they do is in
`weapons.md`, and only their place in the state, in the turn and before the endings is given here. Its
section "Who is a threat" changes three things for Stage 8: the limit above which a civilization is a
threat (`signals.md`), the second roll of taking no action (`archive.md`), and the number of threats a
run starts with, which is given here. Its section "A strike that is seen" changes one rule for Stage 8b:
a hit on a harmless civilization may add a latent threat and no longer costs stability. The rule is in
`weapons.md`; its place among the rolls is given here, and so is the third policy of the balance check.

Owned by other specs, and only given their place in the order here:

- `signals.md`: generating a signal, and the technosignature estimate.
- `archive.md`: the archive, and taking no action.
- `weapons.md`: strikes, what a hit on a harmless civilization brings and the words of its log lines, the failed-strike choice, and the traces that strikes leave in a sector: when one is made, when it is live, what it costs, its log line and the class `SectorTraces`.
- `reconnaissance.md`: the Stealth Probe, the Quantum Spy and their intel, and when a target is suppressed.
- `research_and_upgrades.md`: paying for research, the queue, owning upgrades, hidden projects.
- `internal_security.md`: internal stability, the detection penalty, scramblers, secret police, retrieval teams, decoys, the emergency teleport.
- `hunters.md`: arrival, countdown and end of a Hunter, and the decoy it takes.
- `anomalies.md`: ghost signal, spy probe, tomb world and their choices.
- `known_worlds.md`: what a known world is, its record and stages, when one is added, how it grows, broadcasts and returns; the distance as read and the list of worlds struck on first contact.
- `galactic_map.md`: the map, which shows them.
- `analyzer.md`: the frequency analyzer: its spectrum, answers, rewards, refusals and log lines.
- `scope.md`: the animated scope. It has no state in the rules.
- `main_screen.md`: layout, buttons, the game-over message.
- `turn_report.md`: the report of a turn and the class `TurnFacts`.

## What the player sees and does

The player presses New Game. Turn 1 starts by itself: a signal is on the scope,
the first income has arrived, and the log has its first line:

```
Turn 1
  Income: +7 res.
```

The log shows the turn once, as a heading over that turn's lines. `main_screen.md`
gives the exact form; the examples here only show which lines belong to which turn.

The player may queue research, use internal security, use reconnaissance and
answer on the frequency analyzer, all without ending the turn. Taking no action, a
strike, or a choice about a failed strike or an anomaly ends it, and the next
signal follows at once. A wrong answer on the analyzer raises detection by 10, and
ends the game on the spot if that brings it to 100.

If a Hunter's time runs out and the player owns a decoy, the Hunter takes the decoy
and is gone, and the turn brings the next signal as usual. Without a decoy the run
ends as Detected.

A civilization the player leaves alone becomes a known world. If it was a threat, it
can grow at the start of any later turn. Each time it has reached a stage that the
player has not seen yet, it can come back on the scope in place of a new signal. Once
it is advanced it adds 1 to detection on every turn until it is destroyed, and it goes
on coming back now and then, since it is broadcasting:

```
Turn 21
  Known worlds broadcasting: 1. Detection increased by 1.
  Known world KW-01 has returned to the scope.
```

A run goes on until one of five endings. The player then sees a title and a short
text, and the log gets one last line. Nothing more can be done until New Game:

| Title | |
|---|---|
| Mission Complete | victory |
| First Contact | victory |
| A New Path | victory |
| Detected | defeat |
| Universe Collapse | defeat |

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below), but for the analyzer's spectrum (R9). "Chance p" is one call, `rng.randf() < p`.
- Rules return plain values and plain text, never markup.
- **No timers.** Everything an action causes, the next turn included, has happened when the call returns. (`hub/decisions.md`)
- "Start the next turn" means R4, all of it, unless the game is over.
- "The signal" is the one on the scope (`current_civ` in the prototype).
- **"A living threat"** is a known world whose signal is a threat and that is not destroyed (`known_worlds.md`). It has nothing to do with the number "threats remaining".
- **"Due"** is said of a living threat whose `stage` differs from its `seen_stage`, the stage it had when it was last on the scope (`known_worlds.md`). There is something new to see. A world just added has `EMERGING` in both and is not due until it develops. This is worked out when needed, not stored.
- **"Suppressed"** is said of a signal on which a Quantum Spy has succeeded, unless it is a Hunter or a hive mind (`reconnaissance.md`). A strike on it makes no detection roll and adds no detection when it hits, and it is not seen: it cannot add a threat (`weapons.md`).
- "Owned" is the state of an upgrade the player has. It is owned from the moment its research is complete; nothing more is paid or done. (`hub/decisions.md`, "One resource")
- **Numbers in the log**, as on the play screen: a number that can have a fraction is formatted with one decimal place, and then a trailing `.0` is dropped. So 7.0 is `7`, 2.0 is `2` and 1.5 is `1.5`. (`hub/roadmap.md`, Stage 6b) This changes the text only, never the value.
- Resources and detection are floating-point. The turn number, threats remaining, universe stability and internal stability are integers.

### R2. The state of a run

(Source: `GameConstants`, `GameState.__init__`, `Technology.__init__`,
`ResearchSystem.__init__`, `DefenseSystems.__init__`, `_init_game_state`.)

This is the whole state. "Start" is the value before turn 1; "Turn 1" is what the
player first sees, where it differs.

| State | Prototype name | Start | Turn 1 | Rules in |
|---|---|---|---|---|
| Turn number | `turns` | 0 | 1 | here |
| Resources | `resources` | 850.0 | 857.0 | here |
| Detection | `detection_level` | 0 | | here |
| Threats remaining | `threats_remaining` | 8 (`INITIAL_THREATS`; 10 in the prototype and before Stage 8) | | here |
| Universe stability | `universe_stability` | 100 | | here |
| Signal on the scope | `current_civ` | none | a signal or an anomaly | `signals.md` |
| Estimate | `current_tech_estimate` | none | the signal's | `signals.md` |
| Anomaly waiting for a choice | `active_event` | none | the anomaly, if one came | `anomalies.md` |
| Archive | `catalogued` | empty | | `archive.md` |
| Known worlds: `known_worlds`, a list in the order they were added | new | empty | | `known_worlds.md` |
| Worlds struck on first contact: `struck_worlds`, a list in the order struck | new | empty | | `known_worlds.md` |
| Traces of strikes: `sector_traces`, an `Array[Dictionary]` in the order made | new | empty | | `weapons.md` |
| Confirmed strikes | `confirmed_civs_neutralized` | 0 | | `weapons.md` |
| Failed-strike choice pending | `pending_failure_resolution` | false | | `weapons.md` |
| Weapon that failed | `failed_weapon_label` | none | | `weapons.md` |
| Reconnaissance state, for each of two weapons (this is the intel too, and the spy's tells whether the signal is suppressed) | new | `UNUSED` | | `reconnaissance.md` |
| Analyzer attempts left: `analyzer_attempts_left` (integer) | `decipher_attempts_remaining` | 2 (`DECIPHER_ATTEMPTS_PER_SIGNAL`) | | `analyzer.md` |
| Signal verified by the analyzer: `analyzer_verified` | `decipher_solved` | false | | `analyzer.md` |
| Hunter active | `hunter_active` | false | | `hunters.md` |
| The Hunter | `hunter_civ` | none | | `hunters.md` |
| Hunter turns remaining | `hunter_turns_remaining` | 0 | | `hunters.md` |
| Research in progress | `current_research` | none | | `research_and_upgrades.md` |
| Its progress | `research_progress` | 0 | | `research_and_upgrades.md` |
| Research queue | `research_queue` | empty | | `research_and_upgrades.md` |
| Owned upgrades | new: `owned_upgrades` | none (each group's "Basic" counts as owned) | | `research_and_upgrades.md` |
| Revealed projects | `hidden` in `UPGRADE_TREES` | empty | | `research_and_upgrades.md` |
| Internal stability | `internal_stability` | 80 | | `internal_security.md` |
| Scrambler level | `scrambler_level` | 0 | | `internal_security.md` |
| Secret police | `secret_police_active` | false | | `internal_security.md` |
| Retrieval teams | `retrieval_teams` | 1 | | `internal_security.md` |
| Decoys | `decoys` | 0 | | `internal_security.md` |
| Teleport used | `teleport_used` | false | | `internal_security.md` |
| Game over | `game_over` | false | | here |
| Ending | new; the prototype keeps only the texts | none | | here |
| Ending title, body, victory | `game_over_title`, `game_over_reason`, `game_over_victory` | `""`, `""`, false | | here |
| Event log | `log_display` | empty | R8 | here |

The prototype's `decipher_reveals` has no row: what a right answer reveals is read
from the signal on the scope while `analyzer_verified` is true (`analyzer.md`).
Whether the analyzer's panel is open is interface state and is not in the table.
Opening or closing it changes nothing here and logs nothing.

Resources are the only currency in it. The prototype's research economy is
replaced (`hub/decisions.md`, "One resource").

Each record of `known_worlds` has the field `read_distance`, the distance at which the world
was last read (`known_worlds.md` R15). It has no row of its own. `struck_worlds` and
`read_distance` are for the galactic map only: no rule reads them.

Each entry of `sector_traces` is `{"sector": <id from Ids.SECTORS>, "turn": <int>}`: the sector
of the target and the turn of the strike. Entries are never removed during a run. Whether one
is live is worked out from the turn number when it is needed, and is not stored
(`weapons.md`). Unlike the two records for the map, the rules do read this one. What the traces
added to detection in a turn is in `TurnFacts.trace_detection` and `TurnFacts.trace_sector`
(`turn_report.md`), which are not part of the state.

All of it can be read at any time, also after an ending. Reading makes no roll
and changes nothing.

### R3. New Game

(Source: `start_new_game`, `_init_game_state`; `hub/decisions.md`, "Special
projects are per game".)

1. Every row of R2 goes back to its "Start" value, whatever the state was. Nothing carries over: not the archive, the known worlds, the worlds struck on first contact, the traces of strikes, revealed projects, a pending failed-strike choice, a waiting anomaly, intel, a Hunter, decoys, a used teleport or the log. `analyzer_attempts_left` is 2 and `analyzer_verified` is false again. The list of known worlds, `struck_worlds` and `sector_traces` are empty. Threats remaining are 8 (`INITIAL_THREATS`), also after a run that started with another number.
2. Turn 1 starts at once (R4). The player does nothing to start it.

New Game does **not** touch the generator. It neither seeds it nor replaces it, so
two New Games in a row give different runs. To repeat a run, seed the generator
before New Game (R9).

The rules accept New Game at any time, also in the middle of a run. `main_screen.md`
decides when it is offered.

Before the first New Game there is no run: the turn number is 0, there is no
signal, and every action is refused as in R7.

### R4. The turn, in order

(Source: `next_turn`, `_process_turn_events`.)

If the game is over, nothing happens. Otherwise:

1. **Turn number** rises by 1.
2. **Clearing.** An anomaly left from the last turn is dropped, and its choice with it. Both reconnaissance states go back to `UNUSED`, which removes the intel (`hub/decisions.md`, "Intel is cleared when the next signal arrives") and **ends the suppression** with it, since that is worked out from the spy's state and nothing else is kept. `analyzer_attempts_left` goes back to 2 (`DECIPHER_ATTEMPTS_PER_SIGNAL`) and `analyzer_verified` to false. All this happens on every turn, whatever step 3 or 9 then puts on the scope: also when the same Hunter stays, and with an anomaly.

   **2a. Known worlds** (`known_worlds.md`; `hub/decisions.md`, "Worlds that remember"). On every turn, also with a Hunter active, and in this order:
   - *Growth.* For each living threat that is not yet advanced, in list order: chance 0.10 (`KNOWN_WORLD_GROWTH_CHANCE`), one roll for each. If it succeeds, the world moves up one stage. No world moves up more than one stage in a turn. Growth logs nothing.
   - *Broadcasting.* Then each living threat that is advanced adds 1 to detection (`KNOWN_WORLD_SHOUT_DETECTION`), those that became advanced just now included. Detection is held at 100. If there is at least one, one line is logged: `Known worlds broadcasting: {count}. Detection increased by {amount}.` The amount is the count times 1, a whole number, also when the limit of 100 cuts the rise short (Open question 12). This makes no roll.
3. **The signal is chosen.** The first case that applies:
   - *A Hunter is active:* its countdown falls by 1.
     - If it is still above 0, or the player has no decoy, the Hunter is put on the scope. No roll is made.
     - If it is now 0 or less and the player has a decoy, then before anything is drawn in this step: one decoy is spent, the Hunter is gone (none active, no Hunter kept, 0 turns remaining), and `A decoy was destroyed, saving you from the Hunter's attack!` is logged. This makes no roll and does not change detection. Step 3 then goes on with the next three cases, as with no Hunter active. (`hub/decisions.md`, "The oddities, settled")
   - *Chance 0.12 (`SPECIAL_EVENT_CHANCE`):* an anomaly. Which one, and its fields, are in `anomalies.md`. It is on the scope and its choice is waiting. Message: `Anomalous signal detected: {anomaly name}`
   - *A known world returns* (`hub/decisions.md`, "After the Stage 6 playtest"). Which worlds can return, and with what chance, depends on the list as step 2a has left it. The first line that applies:
     - *At least one world is due:* one chance of 0.50 (`KNOWN_WORLD_RETURN_CHANCE`), however many are due. If it succeeds, one `rng.randi_range(0, n - 1)` over the n due worlds, in list order, picks the world.
     - *None is due, but at least one living threat is advanced:* one chance of 0.20 (`KNOWN_WORLD_ADVANCED_RETURN_CHANCE`). If it succeeds, one `rng.randi_range(0, n - 1)` over the n living advanced worlds, in list order, picks the world.
     - *Otherwise* no draw is made and no world returns.

     **At most one return roll is made in a turn.** If the roll for the due worlds fails, an ordinary signal comes; the advanced worlds get no roll of their own. The pick is made also when n is 1. The world's signal is put on the scope with a new range error and a new confidence, rolled in that order (`signals.md`, `known_worlds.md`). Its record notes this turn as the last on which it was seen and its stage as the stage last seen, at once, even if a Hunter replaces it in step 9. So it is no longer due. Once its signal is on the scope and before the line is logged, its `read_distance` is set to the distance as read (`known_worlds.md` R15); step 2 has cleared what was verified, so that is the distance with the new range error, at least 1. Message: `Known world {designation} has returned to the scope.`
   - *Otherwise:* an ordinary signal is generated (`signals.md`).
4. **The technosignature estimate** is made for the signal from step 3 (`signals.md`), for a returning world as for any ordinary signal.
5. **Income:** +7.0 resources, on every turn without exception.
6. **The income message**, only if the turn number is 1 or 2, or a multiple of 10: `Income: +7 res.`
7. **Research** progresses, and may complete (`research_and_upgrades.md`). An upgrade that completes is owned from this step on. If it is Decode Ghost Signal, threats remaining rise by 1 in this step.
8. **Hunter out of time:** if a Hunter is active with 0 turns or fewer remaining, detection becomes 100 and it is no longer active (`hunters.md`). The player then has no decoy, as step 3 would have spent it. Step 12 ends the game.
9. **Hunter arrival:** if no Hunter is active and detection is 55 or more, a Hunter may arrive and replace the signal on the scope (`hunters.md`). The estimate is not made again.
10. **Stability penalty:** low internal stability raises detection (`internal_security.md`). It uses the stability as it is now, before step 11.
11. **Stability decay**, only if the turn number is above 1: internal stability falls by one roll, to not less than 0. Without the secret police it is `rng.randi_range(1, 3)`; with them it is `rng.randi_range(0, 1)` (`SECRET_POLICE_DECAY_MIN`, `SECRET_POLICE_DECAY_MAX`; `internal_security.md`). (`hub/decisions.md`, "The oddities, settled")
12. **The ending check** (R6).

Then the player acts, or the game is over.

Step 2a was put in for Stage 6. It has a letter so that the others keep their
numbers, which other specs refer to.

`hunters.md` R2 lists the same order with fewer, differently numbered steps. The
two agree.

What follows from the order:

- **Turn 1 is a full turn.** It brings income and its message. The penalty is 0 as stability starts at 80, there is no decay, and no Hunter can come as detection is 0. The list of known worlds is empty, so step 2a does nothing and no world returns.
- Decay starts on turn 2, with or without the secret police. Without them the first penalty comes on turn 3, unless something else has lowered stability. With them from turn 1, stability is 100 and falls by at most 1 a turn, so by decay alone no penalty comes before turn 23.
- **A decoy works in step 3, not in step 8.** So the turn on which it is spent is an ordinary one: a new signal or an anomaly, with an estimate of its own, is on the scope, and the player acts on it.
- **Another Hunter can arrive on that same turn**, in step 9, as none is active any more: with chance 0.2 if detection is 55 or more. It has a full countdown and takes no decoy on this turn.
- A decoy built while the countdown shows 1 is in time: step 3 of the next turn spends it.
- **Broadcasting comes before the arrival of step 9 and counts for it.** From 54 it takes detection to 55, and a Hunter may then arrive on that same turn. The stability penalty of step 10 comes too late for that: it counts from the next turn on.
- **Known worlds do not wait for a Hunter to go.** With one active, step 2a makes its growth rolls and broadcasts as on any turn. Only a return is not possible, as the Hunter holds the scope.
- **A world added by the last action takes part at once, but returns only if it develops.** Its first growth roll is in step 2a of the turn that follows. If that roll succeeds, the world is due and may return in step 3 of that same turn. If not, it cannot: it is emerging, and was seen emerging.
- **Growth comes before the return.** So a world can become due and come back in the stage it reached on this very turn, and an advanced one has then already broadcast.
- **A world returns once for each new stage.** After a return it is not due until it grows again. A developing world that has been seen developing does not return before it is advanced.
- **An advanced world that has been seen advanced waits behind the due ones.** It can return only on a turn on which no world is due. As no world is due then, every living advanced world has been seen advanced, and all of them take part in the pick.
- **A world that is due stays due** until it returns or is destroyed. Failed rolls, anomalies and Hunters do not change that, and further growth does not either.
- On a turn without a Hunter a due world returns with chance 0.88 × 0.50 = 0.44, and an advanced one, when none is due, with chance 0.88 × 0.20 = 0.176. With several, that is the chance that one of them does.
- **A Hunter can replace a returning world** in step 9, like any signal. The world counts as seen on this turn, in the stage it has, so it is not due any more although the player could not act on it (Open question 13). Its line stays in the log, and it stays on the list as it is. It is not added again.
- Resources play no part in the ending check (R6).
- **Research advances in step 7, and by a right answer on the analyzer**, which takes one turn off the project in progress (`analyzer.md`, `research_and_upgrades.md`). So an upgrade can become owned in the middle of a turn, in one way only: a right answer when its project had one turn left. It works from then on, for the signal on the scope too.
- **No upgrade becomes owned while a failed-strike choice is pending**, unless the emergency teleport starts a turn. The analyzer is closed while the choice is pending.
- Step 7 comes before the ending check. So Decode Ghost Signal can add a threat after the last one was destroyed and before that is judged (R5).
- Whatever brings a turn, the turn is the same: there is no smaller turn after a teleport or an anomaly.
- **No step of the turn touches `sector_traces`.** None adds an entry, removes one or changes one, and none reads the list. A trace fades only because step 1 raises the turn number: one made on turn T is live on turns T to T+4 and not on turn T+5. Fading makes no roll and logs nothing.
- **A strike's trace detection counts for step 9 of the turn it brings**, like all detection of that strike: from 45, one live trace takes it to 55, and a Hunter may arrive.
- **A pending failed-strike choice is not cleared by a turn.** Only the emergency teleport can start a turn with one pending; it then applies to the new signal (`weapons.md`, edge case 16).

The rolls of one turn, in order:

| # | Rolls | Made only if |
|---|---|---|
| A | growth: one `randf()` for each living threat not yet advanced, in list order | there is such a world; also with a Hunter active |
| 1 | the anomaly chance | no Hunter was active at step 3, or a decoy has just been spent on it |
| B | the return chance: one `randf()`, below 0.50 if a world is due, below 0.20 if none is | as 1, roll 1 brought no anomaly, and a world is due or a living threat is advanced |
| C | the pick: `randi_range(0, n - 1)` over the n due worlds, or, if none is due, over the n living advanced worlds; in list order | roll B succeeded; also when n is 1 |
| D | the returning world's range error: `randi_range(-8, 8)` | as C |
| E | the returning world's confidence: `randf()` | as C |
| 2 | the anomaly's kind and fields, or an ordinary signal's fields | as 1, and no known world returned |
| 3 | the estimate | an ordinary signal was generated, or a known world returned |
| 4 | the Hunter arrival chance | no Hunter is active and detection is 55 or more at step 9 |
| 5 | the Hunter's fields | the Hunter arrives |
| 6 | the decay: `randi_range(1, 3)`, or `randi_range(0, 1)` with the secret police | the turn number is above 1 |

The rows with letters are new in Stage 6; the numbered ones keep their numbers. The
fields of a known world other than D and E are not rolled again.

**Rolls B and C in the three cases**, on a turn on which roll 1 was made and brought no
anomaly. "Due" and "advanced" are as they stand after roll A:

| Case | Roll B | Roll C, if B succeeds |
|---|---|---|
| one or more worlds are due, whatever else is on the list | `randf() < KNOWN_WORLD_RETURN_CHANCE` (0.50) | `randi_range(0, n - 1)`, n the number of due worlds |
| none is due, one or more living threats are advanced | `randf() < KNOWN_WORLD_ADVANCED_RETURN_CHANCE` (0.20) | `randi_range(0, n - 1)`, n the number of living advanced worlds |
| none is due and none is advanced | not made | not made |

If B fails, roll 2 follows directly, for an ordinary signal. In Godot 4.8
`randi_range(0, 0)` leaves the generator as it was, so roll C cannot be seen in
`rng.state` when n is 1. Make the call all the same.

**Without a living threat none of the rolls A to E is made**, and the turn makes
exactly the numbered rolls of the table. A list that is empty, or that holds only
harmless and destroyed worlds, adds none. With living
threats of which none is due and none advanced, only the growth rolls A are added.

**The rolls from taking no action to the end of the next turn.** `archive.md` R6 owns the rule of
the action; this is the order in which its rolls and those of the turn follow each other. The
first roll is `rng.randf() < INACTION_THREAT_CHANCE` (0.35), the second
`rng.randf() < SPARE_CIV_THREAT_CHANCE` (0.45). **Changed in Stage 8:** the second is made only for a
threat that is a civilization, was uncatalogued, is not a returning world, and whose first roll
failed. (`hub/decisions.md`, "Who is a threat"; in `reference/` and before Stage 8 a harmless
uncatalogued civilization makes it too.)

| The signal left alone | First roll | Second roll | What it adds to the rolls of the next turn |
|---|---|---|---|
| a natural source | not made | not made | nothing |
| a harmless civilization, uncatalogued or catalogued | not made | **not made** | nothing: it joins the list of known worlds, but is no living threat |
| a threat that is a civilization, uncatalogued | made | made if the first failed | its own growth roll, last in roll A |
| the same, catalogued | made | not made | the same |
| a returning world | not made | not made | nothing new: it is on the list already, with its growth roll unless it is advanced |
| a Hunter with the fields of a civilization, uncatalogued | made | made if the first failed | nothing; while it goes on tracking, the turn makes none of the rolls 1 to 5 and B to E |
| any other Hunter | made | not made | the same |

After these come the rolls of the next turn, in the order of the table above, beginning with roll A.
So after a harmless civilization is left alone with no living threat on the list and no Hunter
active, the very next draw of the generator is roll 1, the anomaly chance. Nothing is drawn and
thrown away in place of the roll that is gone. An anomaly cannot be left alone in this way.

Wait It Out keeps its rolls, also for a harmless civilization (`weapons.md` R11).

**The rolls from a hit on a harmless civilization to the end of the next turn.** `weapons.md` owns the rule;
this is the order in which the rolls follow each other. **New in Stage 8b:** the last roll of the strike is
`rng.randf() < STRIKE_HARMLESS_THREAT_CHANCE` (0.5), and if it succeeds threats remaining rise by 1.
(`hub/decisions.md`, "A strike that is seen"; `reference/` has no such roll.) For a target that is a
civilization, no threat, no Hunter and not suppressed:

| # | Roll | Relativistic Strike | Dimensional Collapse, emergency collapse |
|---|---|---|---|
| 1 | the damage to universe stability | not made | `randi_range(5, 15)` |
| 2 | the detection of the strike; not made if the target is powerful | `randf()` | `randf()` |
| 3 | whether it hits | `randi_range(1, 100)` | `randi_range(1, 100)` |
| 4 | the salvage, which is paid at once | `randi_range(28, 50)` | `randi_range(45, 75)` |
| 5 | **whether the strike was seen** | `randf()` | `randf()` |

After roll 5 come the rolls of the next turn, in the order of the table above, beginning with roll A. A
harmless civilization is never a living threat, so its destruction takes no growth roll away. With no living
threat on the list and no Hunter active, the draw after roll 5 is roll 1, the anomaly chance. An emergency
collapse comes after a miss, whose own rolls (1 to 3 of its weapon) were made by the action before.

Roll 5 comes after the line on limited strategic value, and the second log line, if there is one, directly
after that. Live traces are paid for and logged later (`weapons.md`), without a roll.

**Every other strike makes no roll 5**, and nothing is drawn and thrown away in its place:

| The strike | Rolls |
|---|---|
| a hit on a threat, a returning world included | 1 to 4 |
| a hit on a harmless civilization that is suppressed | 1, 3 and 4: roll 2 is not made on a suppressed target either |
| a hit on a natural source | 1 to 3; 1 and 3 if it is suppressed |
| a hit on a Hunter, also one with the fields of a civilization | 1 and 3: a Hunter is powerful |
| any miss, also on a harmless civilization | 1 to 3, without 2 if the target is powerful or suppressed |

Clearing the intel and the suppression and resetting the analyzer in step 2 make no
roll, and neither does anything the analyzer does later in the turn (R9). Spending a
decoy makes none either. The traces of strikes make no roll anywhere, neither in the turn
nor in a strike.

So a turn with a Hunter that is not out of time makes the growth rolls, if there are
living threats that can still grow, and then one more, the decay, with or without the
secret police. Without such worlds it makes the decay alone. A turn on which a decoy is spent makes the same rolls as
a turn with no Hunter active. A turn on which a Hunter runs out of time and there is
no decoy makes the growth rolls, then roll 4, as detection is then 100, roll 5 if that
brings another Hunter, and roll 6.

The lines a turn can log, in order. All carry the new turn's number:

| Step | Line | Words in |
|---|---|---|
| 2a | the known worlds broadcasting, if any does | `known_worlds.md` |
| 3 | the decoy, if one is spent | `hunters.md` |
| 3 | the anomaly | `anomalies.md` |
| 3 | the return of a known world; never on a turn with an anomaly's line | `known_worlds.md` |
| 6 | the income | here |
| 7 | research complete | `research_and_upgrades.md` |
| 7 | the Nemesis line, straight after "research complete", if the upgrade is Decode Ghost Signal | `research_and_upgrades.md` |
| 8 | the Hunter's success, only if there was no decoy | `hunters.md` |
| 9 | the Hunter's warning | `hunters.md` |
| 10 | the detection rise | `internal_security.md` |
| 12 | the ending | R6 |

The growth of step 2a and the decay of step 11 log nothing.

### R5. What each action does to the turn

(Source: every caller of `next_turn` and `_check_game_over`: `start_new_game`,
`_advance_after_action`, `use_weapon`, `handle_failure_choice`,
`handle_event_choice`, `emergency_teleport`, `_on_decipher_guess`.)

"Direct check" is R6 made as part of the action, before any new turn. Where the
column says no, whatever the action did is judged at step 12 of the next turn that
starts. For an action that ends the turn, that is within the same call.

| Action | Ends the turn? | Direct check? |
|---|---|---|
| New Game | starts turn 1 | no |
| Take no action, also against a Hunter | yes | no |
| Strike that hits. A Hunter is destroyed by it, with or without decoys, and no decoy is spent | yes | no |
| Strike that misses | no; the choice is pending | no |
| Emergency collapse, not affordable | no; still pending | no |
| Emergency collapse that hits | yes | no |
| Emergency collapse that misses | yes, unless the check ended the game | **yes** |
| Wait It Out | yes, unless the check ended the game | **yes** |
| Stealth Probe or Quantum Spy, any result | **no** (`hub/decisions.md`) | no |
| Analyzer, right answer | no | no |
| Analyzer, wrong answer, the first or the second | no | **yes** |
| Ghost signal: Investigate, Ignore | yes | no |
| Spy probe: Attack | yes | no |
| Spy probe: Ignore, nothing comes of it | yes | no |
| Spy probe: Ignore, it broadcasts the location | no; detection is 100, so the check ends the game | **yes** |
| Spy probe: Contact, no answer | yes | no |
| Spy probe: Contact, answered | no; the game ends (First Contact) | not needed |
| Tomb world: Destroy, with or without the disaster | yes (`hub/decisions.md`) | no |
| Tomb world: Ignore | yes | no |
| Tomb world: Investigate | no; the game ends (A New Path) | not needed |
| Queue an upgrade for research, the ghost project included | no | no |
| Upgrade scramblers, establish secret police, deploy a retrieval team, build a decoy | no | no |
| Emergency teleport | yes | no |
| Any refused action | no | no |

A direct check looks at all three conditions, not only the one the action changed.

**Which actions change the list of known worlds.** `known_worlds.md` has the rules;
this is only when it happens.

| Action | The list |
|---|---|
| Take no action | adds the signal |
| Wait It Out | adds the signal, before the direct check |
| Emergency collapse that misses | adds the signal, before the direct check |
| Strike that hits, or emergency collapse that hits, on a returning world | marks that world destroyed |
| Take no action, Wait It Out, or emergency collapse that misses, on a returning world | adds nothing; sets that world's `read_distance` again |
| Every other row of the table above | leaves it as it is |

- "Adds" is said of a civilization that is not on the list yet. A natural source, a Hunter, an anomaly and a returning world add nothing.
- It is the last thing the action does before the check, or before the next turn. The record has the number of the turn being ended. So a world is on the list also when the direct check then ends the game. No line is logged.
- A signal that a Hunter replaced on arrival, or that the emergency teleport leaves behind, was not left alone by an action and is not added.

**What is recorded for the galactic map, and when.** The same table is in
`known_worlds.md` R15 and `weapons.md` R16:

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

So the turn itself records something in step 3 only, when a known world returns. All else is
recorded by an action, before its direct check or before the next turn starts, and has the
number of the turn being ended.

**The traces of strikes, and when the list changes.** `weapons.md` has the rule; this is
only when it happens.

| Moment | `sector_traces` |
|---|---|
| New Game | emptied (R3) |
| A strike that hits, or an emergency collapse that hits, and leaves a trace by the rule of `weapons.md` | one entry is added at the end, with the number of the turn being ended |
| Every other action, and every step of the turn | left as it is |

- A strike that hits adds its trace detection and then its entry, both before the next turn starts. So both belong to the turn being ended, and so does the log line.
- **The emergency teleport does nothing to the traces.** It removes none and adds none. It starts a turn like any other, so each trace has one turn less left after it. If a failed-strike choice is still pending, an emergency collapse is then judged by the sector of the new signal.

An action must be resolvable without the next turn starting, so that its effects
can be tested alone. `weapons.md` R13 suggests that it reports `PLAYER_ACTS`,
`CHOICE_PENDING`, `NEXT_TURN` or `GAME_OVER`, and that the turn code acts on it.
Use this for every action in the table. An answer on the analyzer reports
`PLAYER_ACTS`, or `GAME_OVER` if its check ended the game, and never `NEXT_TURN`.

**The rolls of an action** are in its own spec. One thing concerns every strike, the
emergency collapse included: **on a suppressed target it makes no detection roll**,
whether it hits or misses, just as on a powerful target, **and no roll for having been seen**
when it hits a harmless civilization (R4). Its other rolls are the
same and in the same order (`weapons.md`). A Quantum Spy on an ordinary signal makes
one roll, its hit roll, as a Stealth Probe does (`reconnaissance.md`).

**A wrong answer can end the game** (`_on_decipher_guess`; `hub/decisions.md`, "The
scope and the frequency analyzer"). In order: the attempt is taken, detection rises
by 10 to at most 100, the lines of `analyzer.md` are logged, and the ending check is
made.

- If detection is now 100, the game ends as Detected on the same turn. No new turn starts: no income, no new signal, and the ending's line has the turn number of the answer.
- That is so from a detection of 90 upwards. If detection was already at 100, a wrong answer ends the game too. Play no longer brings that about: only a first miss leaves the player acting with detection at 100, and then the analyzer is closed (see "Detection at 100 without an ending"). The rule holds all the same, and a test sets the 100 directly (T53).
- If detection is below 100, the player goes on with the same signal.

**A right answer can finish Decode Ghost Signal in the middle of a turn.** Threats
remaining then rise by 1 at once, as part of the answer and so before any later
check. No check is made. If one threat was left, there are now two, and destroying
one of them on this turn does not win the run.

**The delay after a strike.** A strike that hits may bring threats remaining to
0, detection to 100 (not on a suppressed target, where a hit adds none) or universe
stability to 0 or below. Detection here is all that the hit adds, the trace detection
included. The game is not over at
that moment. With the strike on turn N:

1. Turn N+1 starts and goes through all of R4: known worlds grow and broadcast, a new signal, a returning world or an anomaly, its message, income, research, which may complete, a possible Hunter, the penalty, the decay.
2. Only then, at step 12, is the state judged. The ending belongs to turn N+1: that is the turn number shown and the one on the last log line.
3. If that ends the game, the new signal stays on the scope and can never be acted on.

The turn's processing can take the result back in one case only:

- **Threats remaining, by Decode Ghost Signal.** If its research completes in step 7 of turn N+1, threats remaining rise by 1 before the check in step 12. **A run whose last threat was destroyed on turn N is then not won on turn N+1:** threats remaining are 1, and the run goes on until that threat is destroyed too, or another ending comes. If another condition of R6 holds on that turn, such as detection at 100, the ending is that defeat. Without the project the same run would have been a victory. (See Open question 8.)

Nothing else in it lowers detection or raises universe stability or threats
remaining; the growth of a known world does not either. The turn can add to the
result, though: if a strike brings universe stability to 0 and broadcasting or the
penalty then brings detection to 100, the ending is Detected (R6).

**A hit on a harmless civilization can add a threat** (`weapons.md`; R4). It is part of the strike, on turn N,
so threats remaining have risen before the turn that follows and before its check. It cannot take back a
victory, since the strike destroyed no threat: with one threat left there are then two. It brings no ending
either. No direct check is made for it, as for any hit.

**When trace detection brings detection to 100.** It is added by the strike, on turn N,
so it is there before the ending check that judges this strike, step 12 of turn N+1. R6
decides as for any other detection:

- **Threats are left:** the run ends as Detected, on turn N+1.
- **The strike destroyed the last threat:** the run is won, Mission Complete, on turn N+1. Only if Decode Ghost Signal adds a threat in step 7 of that turn is the ending Detected.

No check is made at the strike itself, and nothing in the turn between lowers detection. If
detection was at 100 already, the strike changes nothing about it; the log line and the facts
of the turn still have the full amount (`weapons.md`, `turn_report.md`).

**Broadcasting after the last threat fell.** With threats remaining at 0 after turn N,
the worlds still living broadcast in step 2a of turn N+1 like on any turn, and their
line is logged. That may bring detection to 100. The check in step 12 still finds
threats remaining at 0 first, so the run is won. Only if Decode Ghost Signal has added
a threat in step 7 is the ending Detected. After a strike that was not the last, a
detection of 99 or more and one broadcasting world end the run as Detected on turn
N+1.

**Detection at 100 without an ending.** Three things a player does can bring
detection to 100 and make no check themselves:

- **a strike that hits**, an emergency collapse included, on a target that is not suppressed, by its own detection, its trace detection or both;
- **a spy probe attacked** (the anomaly);
- **a first miss** against a threat, suppressed or not, which adds 20.

Broadcasting, a Hunter out of time and the penalty can do so too, but inside a turn,
and step 12 of that turn judges the state.

The first two of the three start the next turn within the same call, and its step 12 judges the
state, so the player does not act in between. **Only after a first miss does the
player act with detection at 100.** The failed-strike choice is then pending and
the analyzer is closed. Wait It Out, and an emergency collapse that misses, make the
check at once. An emergency collapse that hits, or the emergency teleport, starts
the next turn, which judges.

**No reconnaissance weapon can bring detection to 100.** Neither the Stealth Probe
nor the Quantum Spy ever raises it, on a success or on a failure
(`hub/decisions.md`, "Reconnaissance and the intel readout").

The actions that make the check at once are the rows with "yes" above: Wait It Out,
an emergency collapse that misses, the spy probe's broadcast, and a wrong answer on
the analyzer.

### R6. The endings

(Source: `_check_game_over`, `_end_game`, `handle_event_choice`.)

**The ending check.** If the game is over, do nothing. Otherwise test these three
in order; the first that holds ends the game, and the rest are not looked at:

| # | Ending id (proposed) | Condition | Victory |
|---|---|---|---|
| 1 | `MISSION_COMPLETE` | threats remaining ≤ 0 | yes |
| 2 | `DETECTED` | detection ≥ 100 (`MAX_DETECTION_LEVEL`) | no |
| 3 | `UNIVERSE_COLLAPSE` | universe stability ≤ 0 | no |

**When two or more hold at once, the lowest number wins.** So destroying the last
threat is a victory even with detection at 100 and the universe collapsing, unless
Decode Ghost Signal adds a threat before the check (R5). Detection can be at 100
then from the strike itself, trace detection included, if the target was not suppressed, from a first miss
before an emergency collapse that hits, or from the broadcasting or the penalty of the
new turn. Reconnaissance is never the cause.

**Known worlds are not looked at.** Victory comes with threats remaining at 0, even
while a known world is alive and broadcasting (`hub/decisions.md`, "Worlds that
remember": "Victory does not change").

**Two endings come from choices** and are not in the check. `anomalies.md` owns
when they happen. They end the game at once, whatever the three conditions say:

| Ending id (proposed) | From | Victory |
|---|---|---|
| `FIRST_CONTACT` | the spy probe, Contact, when it is answered | yes |
| `NEW_PATH` | the tomb world, Investigate, always | yes |

**The words:**

| Ending | Title | Body |
|---|---|---|
| `MISSION_COMPLETE` | Mission Complete | All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now. |
| `DETECTED` | Detected | A superior civilization has fixed your coordinates. There is no second chance in the dark. |
| `UNIVERSE_COLLAPSE` | Universe Collapse | Too many dimensional wounds. Reality unraveled — everyone loses. |
| `FIRST_CONTACT` | First Contact | The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion. |
| `NEW_PATH` | A New Path | The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here. |

| Ending | Log line |
|---|---|
| `MISSION_COMPLETE` | `VICTORY! All imminent threats neutralized.` |
| `DETECTED` | `DISASTER! A powerful civilization has detected you!` |
| `UNIVERSE_COLLAPSE` | `UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone.` |
| `FIRST_CONTACT` | `FIRST CONTACT! The probe responds with a message of peace.` |
| `NEW_PATH` | `A NEW PATH... Your teams retrieve the data core.` |

"—" is an em dash (U+2014); "..." is three full stops.

**Ending the game**, in order:

1. The game is over; the ending, title, body and victory are set.
2. A pending failed-strike choice is cleared.
3. The log line is added. It is the last line of the run.

Everything else stays as it was at that moment, for the player to read.

**These five are all the endings there are**, and there are five ids. The check does
not look at resources (`hub/decisions.md`, "The oddities, settled"). Every action
that costs resources is refused when it cannot be afforded, research included, so
resources never go below 0. Having 0, or too few for any action that costs
something, ends nothing: the player can still take no action.

### R7. After an ending

(Source: `hub/decisions.md`, "An ending stops the game"; the `game_over` checks
in `next_turn`, `use_weapon`, `handle_failure_choice`, `_advance_after_action`.)

Once any ending is reached, nothing further happens until New Game:

- No turn starts, and the ending check does nothing.
- **Every action in R5 except New Game is refused.** A refusal here makes no roll, logs nothing, and changes nothing at all.
- The ending never changes. A choice about an anomaly still on the scope is refused like everything else, so it cannot turn a defeat into First Contact.

This check comes before all others in every action.

### R8. The event log

(Source: `log_message`; `start_new_game`, which clears it.)

- The log is a list of entries, oldest first. An entry has a turn number (integer) and a message (plain text), returned as two values.
- The turn number is the current one when the entry is added. So the lines of an action carry the turn it was made on, and those of the turn it brings carry the next.
- Entries are only ever added at the end. None is changed, removed or merged, and there is no limit on their number.
- New Game empties the log. Its first entries belong to turn 1: the anomaly line, if turn 1 brought one, then the income line.
- How the screen shows the entries, and groups them by turn, is in `main_screen.md`. The entries themselves do not change for it: each keeps its own turn and message.

The amount in the income message follows R1, "Numbers in the log": `7`, not `7.0`.
Format it that way explicitly, from `RESOURCES_PER_TURN`; do not write the 7 into the
text.

The prototype's look, for the interface only. It puts the turn before each message;
where the turn stands now is in `main_screen.md`:

| Text | Colour | Bold part |
|---|---|---|
| `Turn {turn}:` | `#c8c8d4` | none |
| Income: ... | `#a0a0b0` | none |
| Anomalous signal detected: ... | yellow | none |
| VICTORY! ... | lime | none |
| DISASTER!, UNIVERSE COLLAPSE TRIGGERED! | red | none |
| FIRST CONTACT! ... | lime | `FIRST CONTACT!` |
| A NEW PATH... ... | purple | `A NEW PATH...` |
| Ending title, victory | `#88ff88` | all |
| Ending title, defeat | `#ff8888` | all |

### R9. Randomness

(Source: `hub/decisions.md`, "Randomness is injected".)

- One `RandomNumberGenerator` is passed in when the game object is made. Every roll in every rule uses it, with the one exception below, and no rule uses Godot's global random functions, `Array.pick_random()` or `Array.shuffle()`.
- No rule seeds it or calls `randomize()`, and none makes a generator of its own, with the one exception below.
- **Two runs with the same seed and the same actions are identical**: the same state and the same log after every action. This holds for two game objects each with its own generator, seeded alike before New Game.
- Reading state, a refused action, and asking whether an action is available make no roll.

**The one exception: `scripts/sim/analyzer.gd`** (`hub/decisions.md`, "The analyzer
and the scope use none of the game's random draws"). This file, and no other under
`scripts/sim/`, may make a `RandomNumberGenerator` of its own and seed it, to draw
the noise of the spectrum. The seed is plain arithmetic on the signal's values and
the attempt number (`analyzer.md`), so a spectrum is the same each time it is asked
for. The file never reads or changes the game's generator, which is never passed to
it. So no use of the analyzer, its answers included, moves `rng.state`. The scope
needs no generator (`scope.md`).

**The replay.** (`hub/roadmap.md`, Stage 7b, Stage 8 and Stage 8b.) Six games played by a fixed policy are kept in
the repository as a recording: the whole state, the state of the generator and the new log
lines after every action. T73 plays the same games again and compares. **What it guards:
that a later stage does not change play by accident.** A stage that only shows something, or
that adds a rule these games do not reach, must leave every line as it is.

**The recording is made with the rules of Stage 8b.** One rule of play changes in that stage, and this is
what allows a new recording (`hub/decisions.md`, "A strike that is seen"): **a hit on a harmless civilization
makes one more roll and may add a latent threat, and no longer changes internal stability** (`weapons.md`).
Every game of the replay strikes harmless civilizations, so from the first such hit on every later draw of
the game moves.

There were three recordings before it: one of Stage 5, one of Stage 7b that was made by order 220, and one of
Stage 8 that was made by order 236. Each ended with the stage that changed a rule. Nothing of them is kept but
what the git history has.

*The files:*

| File | What it is |
|---|---|
| `tests/play_replay.gd` | `extends RefCounted`. The seeds, the policy and the function that plays all games and returns the lines of the recording as a `PackedStringArray`. The next two both use it, so there is one copy. |
| `tests/record_play_replay.gd` | `extends SceneTree`. Writes those lines to the file below and quits. It refuses, with an error and exit code 1 and without writing anything, if `GameState` has no field `sector_traces`, if the build does not have the rules of Stage 8 and Stage 8b (below), if the recording is there already, or if a game could not be played to its end. |
| `tests/fixtures/play_replay.jsonl` | the recording |
| `tests/test_play_replay.gd` | T73, T74 and T103 |

*How the recorder knows the rules of Stage 8 and Stage 8b.* It makes five checks, before it looks for the file
and beside the check of the field. All five must hold. The first three are those of Stage 8 and stay as they are:

1. `Balance.THREAT_SCORE_LIMIT` is 85.
2. `Balance.INITIAL_THREATS` is 8.
3. **A harmless civilization left alone makes no roll.** This cannot be read from a constant, so it is tried: a new `GameState` on turn 1 with a harmless, uncatalogued civilization on the scope (red shift, habitable planet, complex, distance 80, no traits, `is_threat` false), and a generator with seed 1. After `Archive.take_no_action`, without the next turn, `rng.state` is what it was.
4. **The constants of Stage 8b.** `STRIKE_HARMLESS_THREAT_CHANCE` is 0.5, and there is no `STRIKE_HARMLESS_STABILITY_LOSS`. Both are looked up by name among the constants of the script (`get_script_constant_map()` of `res://scripts/sim/balance.gd`). Written as `Balance.STRIKE_HARMLESS_THREAT_CHANCE`, the recorder would not even load on a build without the constant, and could not say why it refuses.
5. **A harmless hit is tried.** For each seed from 1 to 20: a new `GameState` on turn 1 with the civilization of check 3, but with the trait `FRAGILE`, so that a Relativistic Strike hits at 100%. `Strikes.strike`, without the next turn, must return `NEXT_TURN`. Beside it a second generator with the same seed makes the rolls of such a hit: `randf()`, `randi_range(1, 100)`, `randi_range(28, 50)`, `randf()`. Then `rng.state` is equal; threats remaining have risen by 1 if the last draw is below 0.5, and are what they were if not; internal stability is what it was. Among the 20 seeds both results occur.

The numbers 85, 8 and 0.5 are written in the recorder, since the constants are what it checks.

*The order of building.* Two orders, one after the other:

1. **The code order for the rule of Stage 8b** builds the rule, the careful policy of R10 and their tests.
   - *It deletes* `tests/fixtures/play_replay.jsonl`, `tests/test_play_replay.gd` and `tests/test_play_replay.gd.uid`. With the rule in, their comparison can no longer hold.
   - *It leaves as they are* `tests/play_replay.gd` and `tests/record_play_replay.gd`, with their `.uid` files. The test runner loads only files named `test_*.gd`, and no other test uses these two or the recording, so no test fails for want of it.
   - *It makes no recording* and adds no file in place of the test.
2. **A tool order for the recording**, once the rule is merged.
   - *It brings back* `tests/test_play_replay.gd` and its `.uid` file from the git history, at the parent of the commit of step 1: `git show <commit>^:tests/test_play_replay.gd`, and the same for the other. In it, T74 (b) gets rows 13 and 14 of the list below.
   - *It changes* the seeds in `tests/play_replay.gd` to those below, adds checks 4 and 5 to `tests/record_play_replay.gd`, and brings comments that no longer hold into line. The policy, the format and the list of fields left out stay.
   - *It makes* `tests/fixtures/play_replay.jsonl` with the recorder. It changes nothing under `scripts/`.
   - *It reports the first difference from the old recording:* in a copy, the old recording from the same parent commit, the old six seeds (8, 43, 108, 131, 1045, 9603), and the comparison of T73. (On a draft this was seed 8, record 3, in the log: the key `log.4.message`.)

**Between the two there is no replay.** What stands in for it:

- T36 with its printed blocks, compared as R10 says, the check with the old rule put back included;
- T108 and T109, the rolls from a strike into the next turn, and the tests of the rule in `weapons.md`;
- the tests that replay the rolls of a turn on a second generator: T12, T63, T65, T76 to T79, T92 and T107;
- T97 to T102 and the tests of the traces in `weapons.md`;
- the six whole games of `known_worlds.md` K34, with the values measured on the build of step 1.

*Making the recording:*

```
godot --headless --import
godot --headless -s tests/record_play_replay.gd
```

- **The recording is never made again to get a failing test to pass.** If T73 fails, the rules have changed, and the rules are what must be put right.
- **A later stage may make a new one only if the owner's roadmap changes a rule of play.** The spec says so first, and which rule it is; the old recording then goes with the order that builds the rule, and a tool order makes the new one from the merged rule and gives in its report the first difference between the two. A change of the interface, a new record that no rule reads, or a rewriting of the code is no such reason.
- **If a later stage changes the wording of a log line only,** the recording stays. This spec first gets a list of the changed wordings, and the test puts them into the lines read from the file, in memory, before it compares. There is no such list now, since the recording has the present wordings.
- **If a later stage adds a field to the state** and changes no rule that these games reach, the recording stays too. This spec first adds the name to the fields left out below.

*The seeds:* 30, 43, 108, 1457, 2261 and 4494, in this order. (In the recording of Stage 8 they were 8, 43,
108, 131, 1045 and 9603; see below.) Each is a new
`RandomNumberGenerator` with that seed, a new `GameState`, and New Game.

*The policy.* It is made for this test only, and is the one of the three replays before it. **It does not
change for Stage 8b:** it strikes harmless civilizations as it strikes threats, so it reaches the new rule in
nearly every game. It leaves one alone by taking no action when it is too poor to
strike, which is rare but happens (below). It uses
no chance of its own, and unlike the policies of R10 it reads the hidden truth. "A
civilization" is a signal whose `is_civilization` is true and that is not a Hunter. Until the
game is over, one action at a time, the first line that applies:

```
if a failed-strike choice is pending:
	if resources >= cost of a Dimensional Collapse on the signal: Emergency Dimensional Collapse
	else: Wait It Out
elif an anomaly's choice is waiting:
	if it is the ghost signal: Investigate
	else: Ignore
elif the signal is a civilization or a Hunter,
		and resources >= cost of a Relativistic Strike on the signal:
	Relativistic Strike
else:
	take no action
```

After each action the next turn is started if the outcome asks for it, as in play.

*How it affords this.* From play alone; the test never sets resources. A game starts
with 850. The policy buys nothing else: no research, no internal security, no
reconnaissance.

*A civilization may be spared.* Where
the policy is too poor to strike, or waits out a miss, the civilization becomes a known world,
and its growth, its broadcasts and its return are part of what the recording guards.

*A fault while playing.* If the game refuses an action of the policy, or passes turn 100
(`TURN_LIMIT`, which stays: on a draft of Stage 8b the longest of the games with seeds 1 to 20,000 had 47 turns), the
function stops and reports the seed and the turn. T73 then fails, and the recorder writes nothing.

*The records.* One after New Game and one after each action, when the turn it started, if
any, is complete. Each is a dictionary with exactly these keys:

| Key | Value |
|---|---|
| `seed` | the seed, an integer |
| `action` | `NEW_GAME`, `NO_ACTION`, `RELATIVISTIC_STRIKE`, `EMERGENCY_COLLAPSE`, `WAIT_IT_OUT`, `INVESTIGATE` or `IGNORE` |
| `rng_state` | `str(rng.state)`. As text, since JSON has no whole numbers of this size |
| `state` | `GameState.snapshot()` without the field left out below: every other row of R2, and every field of the signal, the anomaly, the Hunter and the known worlds |
| `log` | the entries added since the record before, each with `turn` and `message` |

*Left out of `state`:* `log_entries`, because `log` has its content, **and nothing else.**
`known_worlds`, `struck_worlds` and `sector_traces` of `GameState`, `known_world` of a signal
and `read_distance` of a known world are all recorded. The names left out are one list in
`play_replay.gd`.

*The format.* A text file, UTF-8, no header. Each record is one line,
`JSON.stringify(record, "", true)`, which sorts the keys, and each line ends with one
line feed, the last included. Before that, all of a record is made plain:

- a float is the text `"%.6f" % value`
- a `StringName` is a `String`
- a dictionary key that is an array of ids is those ids joined with `/`, such as `NEUTRAL/HABITABLE_PLANET/SIMPLE`
- a dictionary and an array are made plain item by item
- integers, booleans, texts and null stay as they are

So a trace is written `{"sector":"NE","turn":12}`. The start of a line, shortened, with
`{...}` for a number that the recording gives:

```
{"action":"NEW_GAME","log":[{"message":"Income: +7 res.","turn":1}],"rng_state":"{...}","seed":30,"state":{"active_event":null,
```

*What the recording must hold.* At least one of each. T74 (b) looks for all but row 10,
which the file cannot show. Rows 13 and 14 are new in Stage 8b:

| # | What | How it is seen in the file |
|---|---|---|
| 1 | each of the three anomalies | the line `Anomalous signal detected: ...` with its name |
| 2 | a Hunter in every game | its warning |
| 3 | a civilization missed and then hit by the emergency collapse | an `EMERGENCY_COLLAPSE` with a line that begins `Strike confirmed technosignature` |
| 4 | two different endings | a last record with `DETECTED` and one with `MISSION_COMPLETE` |
| 5 | a strike that pays for exactly one live trace | a line `Strike traced: sector {sector} was still warm. Detection +10.` |
| 6 | a strike that pays for two or more | such a line with 20 or more |
| 7 | a strike into a sector whose trace has faded | a record that adds a trace on turn t to a sector that had one or more, all of them made on turn t − 5 or before; no `Strike traced` line in it |
| 8 | both ends of the 5 turns | a strike that pays for a trace made exactly 4 turns before it; one that pays nothing with a trace made exactly 5 turns before it |
| 9 | a known world that broadcasts, one that returns, and one that is struck when it has returned | the two lines of `known_worlds.md`; a `destroyed_turn` above 0 in `known_worlds` |
| 10 | in at least two games, a Hunter that takes the place of a civilization on the turn it arrives | not in the file: the signal replaced leaves no mark. A temporary line in a copy shows it. |
| 11 | **a harmless civilization left alone by taking no action**, uncatalogued, so that before Stage 8 it would have made the second roll | a `NO_ACTION`. In the record before it, `current_signal` has `is_civilization` true, `is_threat` and `is_hunter` false and `known_world` 0, and its phase, source and signal type joined with `/` are not a key of `archive` |
| 12 | **an uncatalogued threat left alone by taking no action whose first roll fails**, so that the second is made | as row 11 with `is_threat` true; and no line `Inaction has allowed a latent threat to escalate!` among the new log lines. Whether the second roll succeeds does not matter. |
| 13 | **a harmless civilization hit, by a strike or an emergency collapse, whose roll adds a threat** | a record with the line `Strike confirmed technosignature, but post-action review suggests limited strategic value.` among its new log lines, and with `threats_remaining` in its `state` one higher than in the record before. Nothing else in these games can raise it in such a record: the policy researches nothing, and a turn by itself adds no threat. The second log line of `weapons.md` is there too. |
| 14 | **the same, whose roll adds none** | as row 13, with `threats_remaining` equal to that of the record before |

*Where the recording shows them.* Every turn in this table is that of the record after the action, which is
the `turn` in its `state`, with the number of the record in its game behind it, counted from 1 as T73 counts.
An action that starts a new turn was taken on the turn before, and a trace that it made has that turn.

| # | Seeds and turns |
|---|---|
| 1 | PENDING: after the tool order for the Stage 8b recording |
| 2 | PENDING: after the tool order for the Stage 8b recording |
| 3 | PENDING: after the tool order for the Stage 8b recording |
| 4 | PENDING: after the tool order for the Stage 8b recording |
| 5 | PENDING: after the tool order for the Stage 8b recording |
| 6 | PENDING: after the tool order for the Stage 8b recording |
| 7 | PENDING: after the tool order for the Stage 8b recording |
| 8 | PENDING: after the tool order for the Stage 8b recording |
| 9 | PENDING: after the tool order for the Stage 8b recording |
| 10 | PENDING: after the tool order for the Stage 8b recording |
| 11 | PENDING: after the tool order for the Stage 8b recording |
| 12 | PENDING: after the tool order for the Stage 8b recording |
| 13 | PENDING: after the tool order for the Stage 8b recording |
| 14 | PENDING: after the tool order for the Stage 8b recording |

For row 10 the tool order finds the places with a temporary line in `Hunters.maybe_arrive`, in a copy outside
the repository that still plays all lines of the recording. The line looks at the signal on the scope before
the Hunter takes its place.

*How the seeds were chosen.* This rests on a draft of the rule, not kept, and so do all counts in this
paragraph and in the table under it. On it the policy played seeds 1 to 20,000. No game stopped with a fault,
and the longest had 47 turns, so `TURN_LIMIT` (100) stays. The six seeds of Stage 8 no longer do: rows 6, 9, 11 and 12 are missing, no game ends in
`MISSION_COMPLETE` (row 4), no Tomb World comes (row 1), no strike meets a trace of exactly 5 turns before
(row 8), and seeds 8 and 9603 have no Hunter (row 2). The rarest: row 12 is in 44 of the 20,000 games and row 11
in 110; 39 games are won, 6 of them with a Hunter. No one, two or three new seeds close the gap, whichever of
the old ones they replace, so four are replaced. Of all sets of four that do, 30, 1457, 2261 and 4494 in place of 8, 131, 1045 and 9603
have the smallest sum. Seeds 43 and 108 stay.

| Seed, on the draft | Rows it shows |
|---|---|
| 30 | 1 (Spy Probe), 2, 3, 4 (`DETECTED`), 7, 9 (a broadcast, a return), 13, 14 |
| 43 | 1 (Ghost Signal, Spy Probe), 2, 4 (`DETECTED`), 5, 10, 13, 14 |
| 108 | 1 (Ghost Signal), 2, 3, 4 (`DETECTED`), 5, 13, 14 |
| 1457 | 1 (Tomb World, the only one), 2, 3, 4 (`DETECTED`), 5, 6 (the only one), 14 |
| 2261 | 1 (Ghost Signal), 2, 3, 4 (`MISSION_COMPLETE`, the only one), 7, 14 |
| 4494 | 1 (Ghost Signal, Spy Probe), 2, 3, 4 (`DETECTED`), 5, 7, 8 (both ends, the only one), 9 (a return, and the world struck), 10, 11 and 12 (the only ones), 13 |

If the merged rule does not give all fourteen rows with these seeds, the tool order first looks for a
difference between the rule and `weapons.md` or the order of draws in R4. If there is one, it reports it and
changes no rule. If there is none, it replaces as few seeds as possible, by the lowest seeds that close the
gap, and reports which and why.

*The recording, in figures.* Last turn, ending, threats and resources are those of the last record of each
seed; the last column counts the log lines that begin `Strike traced:`. The tool order gives them in its
report, and a later spec order copies them here.

| Seed | Lines | Last turn | Ending | Threats remaining | Resources | Strikes that paid for traces |
|---|---|---|---|---|---|---|
| 30 | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording |
| 43 | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording |
| 108 | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording |
| 1457 | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording |
| 2261 | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording |
| 4494 | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording | PENDING: after the tool order for the Stage 8b recording |

Lines in all: PENDING: after the tool order for the Stage 8b recording. Commit the recording was made from:
PENDING: after the tool order for the Stage 8b recording.

*The replay.* T73 calls the same function with the present rules and compares the lines
it returns with those of the file, as text, one by one. No number is read back from the file,
so nothing depends on how JSON reads numbers. At the first difference it fails and
names the seed, the number of the record in that game, and the first key that differs with both values.

*How a reviewer checks the tool order,* in copies outside the repository:

1. With the recording deleted and made again, the new file is the same, byte for byte. Without deleting it, the recorder refuses with exit code 1 and the file stays as it was.
2. With the recording deleted, the recorder refuses with exit code 1 and writes nothing in each of three copies: (a) `STRIKE_HARMLESS_THREAT_CHANCE` at 1.0; (b) the roll taken out, so that a harmless hit adds nothing; (c) the 5 stability of before Stage 8b taken again, beside the roll. On the build before the rule it refuses too, with a message and not with a script that does not load.
3. In the same three copies, with the recording in place, T73 fails.
4. The order changes nothing under `scripts/`, and no file or comment of the replay speaks of an earlier stage as what play is compared with.
5. T73, T74 and T103 pass, and so do the tests of carriage returns and of short messages in the same file.
6. All three blocks of T36 are those printed at the commit the order started from.

**The source check** in `tests/test_sources.gd` reads every `.gd` file under
`scripts/sim/`, without its comments and the contents of its strings, and fails on
any call in this table:

| Call | In `analyzer.gd` | In every other file |
|---|---|---|
| `RandomNumberGenerator.new(` | **allowed** | found |
| plain assignment to a generator's seed: `x.seed = ...` | **allowed** | found |
| any other assignment to it: `x.seed += ...` and so on | found | found |
| `set_seed(`, `randomize(`, `pick_random(`, `shuffle(`, on an object or not | found | found |
| the global `randf(`, `randi(`, `randf_range(`, `randi_range(`, `randfn(`, `seed(`, `rand_from_seed(` | found | found |

- A roll on a generator, such as `x.randi_range(1, 6)`, and a comparison, `x.seed == 7`, are allowed everywhere, as before.
- The exempt file is recognised by its whole path, `res://scripts/sim/analyzer.gd`. A file of that name in another folder, or one whose name only begins or ends like it, is not exempt.
- The check must therefore be given the path as well as the text. Suggested: one function that takes both, so that a test can try samples under any path. The two allowed calls are left out of the pattern for this one path; the file is not skipped.
- A text cannot show whose generator `x` is. That the game's is left alone is tested by what the analyzer does (T58).

The Godot build need not give the runs the Python prototype gives for a seed.

### R10. The balance check

(Source: `hub/roadmap.md`, Stage 1, Stage 1b and Stage 8b acceptance; `hub/decisions.md`,
"One resource", for the sensible policy, and "A strike that is seen" for the careful one.)

A headless test plays 200 games with each of the three policies below, the fixed one,
the sensible one and the careful one, and prints how they ended. **It asserts only that every game
ends**, within its policy's limit and with no action refused. No count, share or
average is asserted.

**One game.** For seed 1, 2, ... 200: a new `RandomNumberGenerator` with that seed,
a new game object with it, New Game. Then repeat the policy until the game is
over. No scene is loaded.

**The fixed policy.** It uses no chance of its own and only what the player can see. The
first line that applies:

```
if a failed-strike choice is pending:
	if resources >= cost of a Dimensional Collapse on the signal: Emergency Dimensional Collapse
	else: Wait It Out
elif an anomaly's choice is waiting:
	Ignore
elif (the signal is a Hunter
		or (origin is HABITABLE_PLANET and modulation is COMPLEX, MATHEMATICAL or BROADCAST))
		and resources >= cost of a Relativistic Strike on the signal:
	Relativistic Strike
else:
	take no action
```

The costs are those of `weapons.md`. The fixed policy never uses reconnaissance,
the analyzer, research or internal security, so it never owns an upgrade. All three anomalies have the choice
Ignore.

**The sensible policy.** Also without chance of its own. Once on each turn, before
its first action on that turn's signal, it takes the three steps below in this
order, each at most once. Then it follows the fixed policy for the rest of the
turn.

```
once per turn, before the first action on the turn's signal:
	# 1. secret police
	if the secret police are not active and resources >= 150 + 200:
		establish the secret police
	# 2. scramblers
	if internal stability < 80 and scrambler level < 3 and resources >= 75 + 200:
		upgrade the scramblers by one level
	# 3. research
	upgrade = the first of the list that is not owned, in progress or queued
	if there is one and its prerequisite is owned and resources >= its price + 200:
		queue it for research
then, for every action of the turn:
	the fixed policy
```

- Resources and internal stability are read afresh before each step, so step 2 sees what step 1 paid and the 20 stability it gave.
- **Step 3 never skips.** If the first upgrade that is neither owned, in progress nor queued cannot be queued now, for its price or its prerequisite, nothing is queued on that turn. A later, cheaper entry is not tried.
- A step whose condition does not hold does nothing. It does not attempt the action, so nothing is refused and nothing is logged.
- "Each turn" includes a turn with an anomaly or a Hunter on the scope. The steps are not repeated before the choice after a miss, which is the turn's second action.
- It never uses reconnaissance, the analyzer, retrieval teams, decoys or the teleport. It ignores every anomaly, so Decode Ghost Signal stays hidden from it.

The list, in order, with the prices of `research_and_upgrades.md`:

| # | Upgrade | Group id | Upgrade id | Price | Queued at resources of | Prerequisite |
|---|---|---|---|---|---|---|
| 1 | Relativistic Precision | `RELATIVISTIC_STRIKE` | `PRECISION` | 80 | 280 or more | none |
| 2 | Relativistic Logistics | `RELATIVISTIC_STRIKE` | `LOGISTICS` | 70 | 270 or more | none |
| 3 | Improved Cloaking | `CORE_SYSTEMS` | `IMPROVED_CLOAKING` | 200 | 400 or more | none |
| 4 | Relativistic Silent | `RELATIVISTIC_STRIKE` | `SILENT` | 200 | 400 or more | 1 |
| 5 | Dimensional Logistics | `DIMENSIONAL_COLLAPSE` | `LOGISTICS` | 120 | 320 or more | none |
| 6 | Dimensional Void | `DIMENSIONAL_COLLAPSE` | `VOID` | 200 | 400 or more | none |
| 7 | Advanced Decoys | `CORE_SYSTEMS` | `ADVANCED_DECOYS` | 250 | 450 or more | 3 |

The test reads the prices, the costs of internal security and the maximum
scrambler level from the game's data. The 200, the 80 and the list are the
policy's own.

**The careful policy.** New in Stage 8b (`hub/decisions.md`, "A strike that is seen"). It stands for a player
who reads the clues and has no probe or spy. It has no chance of its own either. Once on each turn, before its
first action on that turn's signal, it takes the three steps of the sensible policy, exactly as that policy
does: the same conditions, order, list and reserve, on every turn, and not again before the choice after a
miss. Then, for every action of the turn, the first line that applies:

```
once per turn, before the first action on the turn's signal:
	the three steps of the sensible policy
then, for every action of the turn:
	if a failed-strike choice is pending:
		if resources >= cost of a Dimensional Collapse on the signal: Emergency Dimensional Collapse
		else: Wait It Out
	elif an anomaly's choice is waiting:
		Ignore
	elif resources < cost of a Relativistic Strike on the signal:
		take no action
	elif the signal is a Hunter:
		Relativistic Strike
	elif the signal is a known world that has returned:
		Relativistic Strike
	elif origin is HABITABLE_PLANET and modulation is COMPLEX, MATHEMATICAL or BROADCAST,
			and visible score > THREAT_SCORE_LIMIT:
		Relativistic Strike
	else:
		take no action
```

- **"A known world that has returned"** is a signal whose `known_world` is above 0. The readout shows its designation. Its score is not looked at: only a threat returns, and the player knows that.
- **The visible score** is the score of `signals.md` R7, step 3, worked out from four things and nothing else: the source, the shift, the signal type, and the measured range, `maxi(distance + range_error, 1)`. The range is not held at 100. No trait is used, so nothing is multiplied by 0.7 and an aggressive civilization is not known as such. The true distance is used only in that sum.
- **Exactly the limit is not above it**, as in R7. So with the present numbers it strikes a new civilization with neither blue shift nor broadcast at a measured range of 9 or less, one with exactly one of the two at 69 or less, and one with both always. A test does not write these ranges into the policy.
- **The test takes the score's numbers from the game** and does not copy them. Suggested: a fresh `SignalData` that is given `phase`, `source`, `signal_type`, `is_civilization` true and the measured range as its `distance`, and nothing else; the answer is `Signals.is_threat_for` of it. That compares with the limit too. It makes no roll and does not touch the signal on the scope.
- **It never reads `is_threat`, `traits`, `is_powerful` or `threat_level`** of the signal on the scope. (The cost is that of the weapon, as shown to the player.) The estimate is not used: it does not tell a threat from a harmless civilization.
- After a miss, and with an anomaly, it does what the sensible policy does.
- A civilization it spares becomes a known world. If it was a threat, it may come back, and is then struck.

**The limits.** A game counts as **not ended** if the turn number passes the
policy's limit, or if the game refuses an action the policy chose. Either fails
the test, which names the policy and the seed.

| Policy | Limit, in turns |
|---|---|
| fixed | 100 |
| sensible | 300 |
| careful | 300 |

**Why the fixed policy ends before 100.** It never establishes the secret police and
nothing it does raises internal stability. So stability falls by at least 1 on
every turn from turn 2, and on turn t is at most 80 − (t − 2) when the penalty is
worked out. With no scramblers the penalty is (80 − stability) / 20, at least
(t − 2) / 20. Nothing lowers detection. After turn t it is therefore at least

(1 + 2 + ... + (t − 2)) / 20 = (t − 1)(t − 2) / 40

which is 97.65 on turn 64 and 100.8 on turn 65. **Every game is over by turn 65 at
the latest**, even if no action ever raises detection and every decay is the
smallest. The limit of 100 leaves room for later changes of the numbers. The
policy also cannot stall within a turn: each action it takes either ends the turn or is a miss, and
the choice after a miss always ends it. So a turn takes at most two actions.

**Known worlds leave this proof as it is.** They only ever raise detection, and they
touch neither the stability nor the actions a policy can take. A returning world is
struck, or passed over when the policy is too poor, like any signal. A developing one
costs 1.25 times as much, so this policy, which keeps no reserve, passes over a few
more. That changes who wins, not when the last game is over.

**So do the traces of strikes.** They only ever raise detection. They touch neither the
stability nor the resources, refuse no action and never make a turn longer. The sum above
is still a lower bound for detection, so every game is still over by turn 65.

**And so does Stage 8.** This policy goes by what the signal looks like, so it strikes the same signals as
before, and more of them are harmless. Fewer threats at the start can only end a game earlier. (Until
Stage 8b each hit on a harmless civilization also took 5 from internal stability, which could only make
the penalty larger.)

**And Stage 8b leaves it as it is.** A hit on a harmless civilization no longer changes internal stability. The
sum never counted that loss: it takes only the decay, at its smallest. So it is still a lower bound for
detection, though games now come less far below turn 65 than they did. The threat that such a hit may add makes a victory
later or rarer, and the proof does not rest on victory. The roll changes no action the policy can take. The
last turn is still 65 at the latest, and the limit of 100 stays.

**Why the sensible policy ends before 300.** The proof above does not hold for it:
it establishes the secret police on turn 1, having 857, which brings stability to
100, and from turn 2 on each decay is only 0 or 1. A decay can be 0 any number of
times, so no turn is certain to be the last. But a very long game is as good as impossible,
because detection never falls and stability runs down:

- **Stability alone ends a game in time.** Nothing raises it once the police are established, and the police are established once. It is lost to the decay only, half a point a turn on average: since Stage 8b a hit on a harmless civilization takes nothing from it. The penalty is smallest with all three scrambler levels, and is then (50 − stability) / 20 below 50. Take a run that has these three levels from the start, and in which nothing but the penalty ever raises detection. Worked out exactly over the rolls of the decay, it lasts 191 turns on average. The chance that its turn 200 starts is 22%, that its turn 250 starts 6 in a million, and that its turn 300 starts less than 1 in a million million. Every real game of this policy has at least as much detection on every turn, so it ends at least as surely.
- **Strikes and Hunters end most games long before that.** About 3 in 10 ordinary signals are ones it strikes, and so is every returning world, since only civilizations return. The steps always leave at least 200. A strike costs at most 120 (distance 100, no upgrades), or 150 on a returning world that is developing or advanced (120 × 1.25), so they never cost it a strike. When it is too poor for one, the income pays for it within 18 turns, or 22 for a strike of 150.
- At least 37% of the hits on such a signal raise detection. Even with Precision, Silent and Improved Cloaking owned the rise is at least 4, or 13 for a powerful target, which every advanced world is. A miss raises it by at least 12 if the policy then waits it out.
- From 55 on, a Hunter comes with chance 0.2 on every turn without one. Hitting it adds 13 or more, and leaving it for 10 turns ends the game, as the policy builds no decoys.
- **Victory comes later than it did, and the argument does not rest on it.** Each hit on a threat brings it closer, but since Stage 8 about every second new civilization is harmless, and since Stage 8b half the hits on those add a threat. So of four hits on new civilizations about two take a threat away and one adds one. An ignored spy probe can end the game on any turn.
- Known worlds and traces only ever raise detection: each advanced world by 1 on every turn, a hit into a warm sector by 10 for each live trace, whatever upgrades are owned. Hitting a world that returned brings victory closer like any threat. Nothing about them lowers detection or keeps a game going.

**Why the careful policy ends before 300.** The first point above holds for it word for word: it takes the
same steps, so the police are there from turn 1, and nothing it does raises stability later or lowers
detection. That point takes no strike into account, and so it covers a policy that spares many worlds. What
the policy spares makes its games longer, not endless: with fewer strikes there is less detection from
strikes, while the threats among the spared worlds grow, return, are struck, and broadcast once they are
advanced. So most games end by the stability, a Hunter or a victory, later than those of the sensible
policy, and 300 is as far out of reach. It cannot stall within a turn either: at most three steps, and two
actions, of which the second always ends the turn.

**How the number was found.** By playing the sensible policy with the build before
Stage 3, in which only the decay of step 11 was changed to that of R4; the change was
not committed. No action was refused in any game.

| Seeds | Games | Average | Longest | Over 80 turns | Over 100 | Over 120 | Over 150 |
|---|---|---|---|---|---|---|---|
| 1 to 200 | 200 | 35.6 | 79 | 0 | 0 | 0 | 0 |
| 1 to 2,000 | 2,000 | 38.2 | 95 | 11 | 0 | 0 | 0 |
| 1 to 20,000 | 20,000 | 38.7 | 104 | 113 | 7 | 0 | 0 |
| 1,000,001 to 1,100,000 | 100,000 | 38.8 | 118 | 656 | 19 | 0 | 0 |

Before the change the longest game of the last row had 129 turns, so the new decay
made long games rarer. Beyond turn 80, each further 20 turns left fewer than a
tenth of the games. So 300, then more than twice the longest game seen, was out of reach in
practice and left room for later changes of the numbers. **Stages 6 and 6b did not change
that.** A draft of its rules, which was not kept, played seeds 1 to 20,000 with both
policies: the longest sensible game had 104 turns, 102 games passed turn 80 and 4
passed turn 100; the longest fixed game had 48. A draft of the return rule of Stage 6b, not
kept either, played the same seeds: the longest sensible game had 104 turns, 98 passed
turn 80 and 5 passed turn 100; the longest fixed game had 48. No action was refused in
either. Both limits stay.
**Stage 7b does not change that either.** A draft of the trace rule, not kept, played seeds 1 to
20,000: the longest sensible game had 105 turns, 78 passed turn 80 and 4 passed turn 100; the
longest fixed game had 48. No action was refused.
**Nor does Stage 8.** A draft of its rules, not kept, played seeds 1 to 20,000 with both policies, and the
build of Stage 7b played them again beside it:

| Seeds 1 to 20,000 | Policy | Average | Longest | Over 80 turns | Over 100 | Over 120 |
|---|---|---|---|---|---|---|
| Stage 7b | fixed | 22.3 | 48 | 0 | 0 | 0 |
| draft of Stage 8 | fixed | 22.4 | 44 | 0 | 0 | 0 |
| Stage 7b | sensible | 35.9 | 105 | 78 | 4 | 0 |
| draft of Stage 8 | sensible | 38.0 | 104 | 135 | 3 | 0 |

No action was refused. The sensible policy's games are about two turns longer on average, and more of
them are long, but the longest is not longer. The games of about 53 turns in `hub/decisions.md`, "Who is
a threat", are those of other players, who spare some civilizations. Both limits stay. These are figures of a
draft; the results to compare with are the rows below.

**Nor does Stage 8b, although games are longer.** A draft of its rule, not kept, played seeds 1 to 20,000 with
the three policies, and the build of Stage 8 played the older two again beside it. **These are figures of a
draft**, not results to compare with:

| Seeds 1 to 20,000 | Policy | Average | Longest | Over 80 turns | Over 100 | Over 120 | Over 150 |
|---|---|---|---|---|---|---|---|
| Stage 8 | fixed | 22.4 | 44 | 0 | 0 | 0 | 0 |
| draft of Stage 8b | fixed | 23.9 | 49 | 0 | 0 | 0 | 0 |
| Stage 8 | sensible | 38.0 | 104 | 135 | 3 | 0 | 0 |
| draft of Stage 8b | sensible | 44.0 | 167 | 1,561 | 309 | 58 | 2 |
| draft of Stage 8b | careful | 56.6 | 178 | 3,994 | 1,416 | 411 | 28 |

No action was refused. Over seeds 1,000,001 to 1,050,000 the longest games of the draft had 51, 166 and 191
turns. The sensible policy's games are longer because its many hits on harmless civilizations no longer cost
it stability. 300 is no longer more than twice the longest game seen, but the exact figures for the stability
above show that it is still out of reach. So both limits stay, and the careful policy gets the same 300.

The limit of the sensible policy cannot be 100: some games are longer. A game that does pass 300 points to a fault, such as detection that
no longer rises. The policy cannot stall within a turn either: at most three steps
and two actions.

**What to record**, printed as one block for each policy, the fixed one first, the sensible one second and the careful one third:

- the number of games for each of the five endings, zeros included, and the number not ended; they add up to 200
- the average turn number at the end, over the games that ended, to one decimal
- the lowest and highest turn number at the end

```
balance: 200 games, seeds 1-200
  Mission Complete: {n}
  Detected: {n}
  Universe Collapse: {n}
  First Contact: {n}
  A New Path: {n}
  not ended: {n}
  turns: average {x.x}, lowest {n}, highest {n}
```

The second block has the same lines under a heading that names the policy:

```
balance, sensible policy: 200 games, seeds 1-200
  Mission Complete: {n}
  ...
```

And so has the third:

```
balance, careful policy: 200 games, seeds 1-200
  Mission Complete: {n}
  ...
```

**The results to compare with**, for the seeds above:

| Rules | Policy | Mission Complete | Detected | The other three endings | Not ended | Average | Lowest | Highest |
|---|---|---|---|---|---|---|---|---|
| Stage 5 | fixed | 5 | 195 | 0 each | 0 | 22.5 | 1 | 41 |
| Stage 5 | sensible, with the decay of R4 | 77 | 123 | 0 each | 0 | 35.6 | 1 | 79 |
| **Stage 6** | fixed | 5 | 195 | 0 each | 0 | 22.5 | 1 | 41 |
| **Stage 6** | sensible | 79 | 121 | 0 each | 0 | 34.4 | 1 | 80 |
| **Stage 6b** | fixed | 5 | 195 | 0 each | 0 | 22.6 | 1 | 41 |
| **Stage 6b** | sensible | 79 | 121 | 0 each | 0 | 34.7 | 1 | 71 |
| **Stage 7b** | fixed | 2 | 198 | 0 each | 0 | 21.5 | 1 | 39 |
| **Stage 7b** | sensible | 57 | 143 | 0 each | 0 | 32.6 | 1 | 70 |
| **Stage 8** | fixed | 0 | 200 | 0 each | 0 | 21.5 | 1 | 38 |
| **Stage 8** | sensible | 26 | 174 | 0 each | 0 | 34.8 | 1 | 77 |
| **Stage 8b** | fixed | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |
| **Stage 8b** | sensible | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |
| **Stage 8b** | careful | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule | PENDING: after the code order for the Stage 8b rule |

**The Stage 8b rows are the three blocks that T36 prints** with the rule of Stage 8b in. A later spec order
fills them in from the merged rule, because a code order may not change a spec. The careful policy has no row
for an earlier stage, as it was not there. **No number is tuned to the counts**, neither in `balance.gd` nor
in a policy. A new row may differ from Stage 8 for two reasons, and both come from the one rule: a harmless
hit adds a threat half the time, which makes victories rarer, and it no longer costs stability, which makes
games longer.

**The Stage 8 rows are the two blocks that T36 prints** with the three changes of Stage 8 in, which
order 233 built (commit `5dbd87c`). They were filled in on 2026-12-30 by order 238, a spec order, from
two equal runs of the tests at commit `e0248d1`, because a code order may not change a spec. Against the
Stage 7b rows, the fixed policy wins no game instead of 2 and the sensible one 26 instead of 57; every
other game ends in Detected. The average is 21.5 turns for the fixed policy, as before, and 34.8 instead
of 32.6 for the sensible one, and the highest turn is 38 instead of 39 and 77 instead of 70.

The rows differ because of the three changes and nothing else: with the old values, as in point 4 of the
reviewer's list below, the same build prints the Stage 7b rows. Both policies strike everything they can,
about half of what they strike has been harmless since Stage 8, and until Stage 8b each such hit cost 5 stability and brought
victory no closer. Even so, **no number is tuned to restore the old counts**, neither in `balance.gd` nor in the
policies. The policies, the seeds and the limits did not change.

**The Stage 7b rows are the two blocks that T36 prints** with the trace rule of `weapons.md` in,
which order 214 built (commit `62233cc`). They were filled in on 2026-12-29 by order 221, a spec
order, from two equal runs of the tests at commit `6fa559a`, because a code order may not change
a spec. Against the Stage 6b rows, the fixed policy wins 2 games instead of 5 and the sensible one
57 instead of 79; every game no longer won ends in Detected. The average is 21.5 instead of 22.6
turns for the fixed policy and 32.6 instead of 34.7 for the sensible one, and the highest turn is
39 instead of 41 and 70 instead of 71.

The rows differ because both policies strike everything they can, and now pay for a second strike
into a warm sector. The simulation in `hub/decisions.md`, "Rules for sectors", expects a fall of
about this size. The policies, the seeds and the limits did not change, and **no number is tuned
to restore the old counts**, neither in `balance.gd` nor in the policies.

**The Stage 6b rows are the two blocks that T36 prints** with the return rule of R4 in,
which order 169 built. They were filled in on 2026-12-28 by order 177, a spec order, from
two equal runs of the tests at commit `1b5867e`, because a code order may not change a spec.
Against the Stage 6 rows, the counts of the endings are the same for both policies. The average
is 22.6 instead of 22.5 turns for the fixed policy and 34.7 instead of 34.4 for the sensible
one, whose highest turn is 71 instead of 80.

**The Stage 6 rows are the two blocks that T36 prints** with all the rules of the known
worlds in: adding, growth, broadcasting, returning, and the changes to a strike and to
taking no action. They were filled in for the owner on 2026-12-27, beside order 152,
because a code order may not change a spec.

**Stage 7 has no rows of its own.** Its two records for the map make no draw and no rule reads them, so
both blocks stay as in the Stage 6b rows, digit for digit: 5 and 79 wins of 200. A draft of
the records, which was not kept, printed exactly these rows.

About the Stage 6 and Stage 6b rows:

- **They may differ from Stage 5.** Both policies leave a civilization alone when they are too poor to strike it, when they wait out a miss, and when the emergency collapse misses. From Stage 6 on they can meet it again.
- **No number is tuned to restore the old counts**, in Stage 6 or in Stage 6b, neither in `balance.gd` nor in the policies. The counts are a result, not a target.

**How a reviewer checked the Stage 6 rows:**

1. Run the tests on the order's branch. Both printed blocks equal the new rows and the ledger entry, digit for digit. The same seeds give the same blocks on every run.
2. In each row the five endings and "not ended" add up to 200, "not ended" is 0, and First Contact and A New Path are 0.
3. Run the tests at commit `c6e3af9`. The blocks equal the Stage 5 rows, so the difference comes from the order.
4. The two policies, their constants and the seeds in `tests/test_full_run.gd` are unchanged, and in `balance.gd` nothing is changed but the four constants added, with the values of `known_worlds.md`.
5. The replay of that time, which compared play with Stage 5, passes, so the difference comes from games in which a civilization was spared.

**How a reviewer checks an order that builds the return rule, and later the Stage 6b rows:**

1. Two runs of the tests print the same two blocks, and they equal those in the order's report.
2. In each block the five endings and "not ended" add up to 200, "not ended" is 0, and First Contact and A New Path are 0.
3. At the commit before the rule was built, the blocks equal the Stage 6 rows, so the difference comes from the rule.
4. The policies, their constants and the seeds in `tests/test_full_run.gd` are unchanged. Of the numbers of the rules in `balance.gd` only `KNOWN_WORLD_RETURN_CHANCE` has a new value, and only `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` is added.
5. The replay of that time, which compared play with Stage 5, passes.
6. For the spec order: the rows it fills in equal the printed blocks, digit for digit.

**How a reviewer checks the order that builds the trace rule, and the Stage 7b rows:**

1. Two runs of the tests print the same two blocks, and they equal those in the order's report.
2. In each block the five endings and "not ended" add up to 200, "not ended" is 0, and First Contact and A New Path are 0.
3. At the commit before the rule was built, the blocks equal the Stage 6b rows. The same holds, in a copy, for the order's own build with `SECTOR_TRACE_DETECTION` set to 0. So the difference comes from the trace detection and from nothing else.
4. The policies, their constants, the seeds and the limits in `tests/test_full_run.gd` are unchanged. Of the numbers of the rules in `balance.gd` none has a new value, and only `SECTOR_TRACE_TURNS` and `SECTOR_TRACE_DETECTION` are added, with 5 and 10.
5. The old replay files are gone, and nothing else that compares whole games is: K34 of `known_worlds.md` passes with the rows that this rule cannot change as they were.
6. For the rows: they equal the blocks printed at commit `6fa559a`, digit for digit.

**How a reviewer checks the code order that builds the rule of Stage 8:**

1. Two runs of the tests print the same two blocks, and they equal the Stage 8 rows.
2. In each block the five endings and "not ended" add up to 200, "not ended" is 0, and First Contact and A New Path are 0.
3. At the commit before the rule was built, the blocks equal the Stage 7b rows.
4. **The same holds for the order's own build with the old values.** In a copy, set `THREAT_SCORE_LIMIT` to 60 and `INITIAL_THREATS` to 10, and let the second roll of taking no action be made again for every uncatalogued civilization that is not a returning world. The blocks then equal the Stage 7b rows, digit for digit. So the difference comes from these three changes and from nothing else. The copy is not committed.
5. The policies, their constants, the seeds and the limits in `tests/test_full_run.gd` are unchanged. In `balance.gd` only `THREAT_SCORE_LIMIT` and `INITIAL_THREATS` have new values, 85 and 8, and no constant is added or gone.
6. The three files of step 1 of "The order of building" (R9) are gone, the two that stay are unchanged, and no test fails.

**How a reviewer checks the Stage 8 rows:**

1. They equal the blocks printed at commit `e0248d1`, digit for digit, in two runs.
2. In each row the five endings and "not ended" add up to 200, and the rows of the stages before are unchanged.
3. The text names the commit and the date, and compares the rows with those of Stage 7b.

**How a reviewer checks the code order that builds the rule of Stage 8b:**

1. Two runs of the tests print the same three blocks, the fixed policy's first and the careful one's third, and they equal those in the order's report. There is no row to compare them with yet.
2. In each block the five endings and "not ended" add up to 200, "not ended" is 0, and First Contact and A New Path are 0.
3. At the commit before the rule was built, the two blocks equal the Stage 8 rows.
4. **The same holds for the order's own build with the old rule.** In a copy, take the new roll and its threat out of a hit on a harmless civilization, and let such a hit take 5 from internal stability again, held at 0 at least. The fixed and the sensible block then equal the Stage 8 rows, digit for digit. So the difference comes from this rule and from nothing else, and the third policy has not touched the other two. The careful block has nothing to be compared with there. The copy is not committed. (This was tried on the draft.)
5. The fixed and the sensible policy, their constants, the seeds and their limits in `tests/test_full_run.gd` are unchanged. In `balance.gd` `STRIKE_HARMLESS_THREAT_CHANCE` is added with 0.5, `STRIKE_HARMLESS_STABILITY_LOSS` is gone, and no other value differs.
6. The careful policy is the pseudocode above, line for line. It reads none of the hidden fields named there, and no number of the score is written in the test.
7. The three files of step 1 of "The order of building" (R9) are gone, the two that stay are unchanged, and no test fails.

**How a reviewer checks the spec order that fills in the Stage 8b rows:**

1. They equal the blocks printed at the merged commit, digit for digit, in two runs. The text names the commit and the date.
2. In each row the five endings and "not ended" add up to 200, and the rows of the stages before are unchanged.

About the Stage 5 rows:

- **The fixed policy's row was the same before Stage 3.** It never establishes the secret police, so the new decay does not reach it.
- **The sensible policy's row is new in Stage 3**, because that policy establishes the secret police. Stage 2 and Stage 2b left the old row as it was: 90 won, 110 detected, average 39.5, lowest 1, highest 98. The new one was measured as described under "How the number was found".
- **Stage 4b changes neither row.** Neither policy uses reconnaissance, so the Quantum Spy's price and detection do not reach them and no target of theirs is ever suppressed.
- **The decoy and the dropped ending change neither row.** Neither policy builds a decoy, and no game ended for want of resources. The dropped ending only takes one line out of each block.

The test does not assert these results, as later stages may change the balance.
Whoever builds or reviews a code order compares the printed blocks with this table:

| The build | Compared with |
|---|---|
| before the return rule of Stage 6b is in, also with the new wordings, the screen or anything else of Stage 6b in | the Stage 6 rows. A difference is a fault. |
| with the return rule in, also with anything of Stage 7 in, but without the trace rule of Stage 7b | the Stage 6b rows. A difference is a fault. |
| with the trace rule in, also with anything else of Stage 7b in, but without the rule of Stage 8 | the Stage 7b rows. A difference is a fault. |
| with the rule of Stage 8 in, also with anything else of Stage 8b in, but without the rule of Stage 8b | the Stage 8 rows; the careful block, if it is there, with nothing. A difference is a fault. In a copy with the old values of Stage 8, as in point 4 of that list above, the Stage 7b rows. |
| with the rule of Stage 8b in, while its rows are `PENDING` | the blocks of the code order's report. In a copy with the old rule put back, as in point 4 of the Stage 8b list above, the Stage 8 rows for the fixed and the sensible policy. |
| the same, once the rows are filled in | the Stage 8b rows, all three. A difference is a fault. |

For orientation only, from before Stage 6: the fixed policy on the prototype itself, 20,000 games, gave
98.5% Detected and 1.5% Mission Complete, 23.3 turns on average and 50 at most.
For the sensible policy, `hub/decisions.md` gives 40.7% of games won over 600 games
with the new decay, and 46.5% before it; the measurement above gave 42.9% over the
100,000 games of its last row. First Contact and A New Path cannot happen as all three policies ignore every
anomaly. The Godot build should come out near this, but these are not targets and no
test compares them.

## Numbers

All belong in `scripts/sim/balance.gd`, except the last table.

### Index of `GameConstants`

The 25 entries that stay of the 30 in the prototype's `GameConstants`, with their
values in this game. Only `INITIAL_THREATS` differs from the prototype, which has 10. The other five belong to the prototype's research economy and are dropped
(`hub/decisions.md`, "One resource"). Each entry keeps its name. "Spec" is the file that gives the rule; where several use a constant,
the first is the main one. A pair is the lowest and highest value of a roll, both
included.

| Name | Value | Spec | Used by the rules |
|---|---|---|---|
| `INITIAL_RESOURCES` | 850.0 | `turn_and_endings.md` | yes |
| `RESOURCES_PER_TURN` | 7.0 | `turn_and_endings.md` | yes |
| `INITIAL_THREATS` | 8 (**changed** in Stage 8; 10 before) | `turn_and_endings.md` | yes |
| `MAX_DETECTION_LEVEL` | 100 | `turn_and_endings.md`; also `weapons.md`, `hunters.md`, `anomalies.md`, `internal_security.md` | yes |
| `RESEARCH_COMPLETION_TURNS` | 3 | `research_and_upgrades.md` | yes |
| `RELATIVISTIC_CIV_RESOURCE_BONUS` | (28, 50) | `weapons.md` | yes |
| `DIMENSIONAL_CIV_RESOURCE_BONUS` | (45, 75) | `weapons.md` | yes |
| `TOOLTIP_DURATION_MS` | 12000 | `main_screen.md` | **unused** (interface) |
| `DESPERATION_COLLAPSE_BONUS` | 35 | `weapons.md` | yes |
| `FAILURE_WAIT_DETECTION_BONUS` | 12 | `weapons.md` | yes |
| `DECIPHER_ATTEMPTS_PER_SIGNAL` | 2 | `analyzer.md`; also `turn_and_endings.md` | yes |
| `DECIPHER_FAIL_DETECTION` | 10 | `analyzer.md` | yes |
| `INITIAL_INTERNAL_STABILITY` | 80 | `internal_security.md`; also `turn_and_endings.md` | yes |
| `HUNTER_SPAWN_THRESHOLD` | 55 | `hunters.md` | yes |
| `HUNTER_SPAWN_CHANCE` | 0.2 | `hunters.md` | yes |
| `HUNTER_DURATION_TURNS` | 10 | `hunters.md` | yes |
| `SPECIAL_EVENT_CHANCE` | 0.12 | `anomalies.md`; also `turn_and_endings.md` | yes |
| `TOMB_WORLD_CHANCE` | 0.02 | `anomalies.md` | yes |
| `ASSESSMENT_ERROR_CHANCE` | 0.18 | `signals.md` | yes |
| `SPARE_CIV_THREAT_CHANCE` | 0.45 (since Stage 8 rolled for a threat only) | `archive.md` | yes |
| `INACTION_THREAT_CHANCE` | 0.35 | `archive.md` | yes |
| `WINDOW_WIDTH` | 1920 | `main_screen.md` | **unused** (interface) |
| `WINDOW_HEIGHT` | 1080 | `main_screen.md` | **unused** (interface) |
| `MIN_WINDOW_WIDTH` | 1280 | `main_screen.md` | **unused** (interface) |
| `MIN_WINDOW_HEIGHT` | 720 | `main_screen.md` | **unused** (interface) |

The five unused entries keep their constant: the Stage 1 acceptance list asks for
every number in `GameConstants`, with a test that reads it, and "One resource"
drops only the five.
`TOMB_WORLD_CHANCE` is a weight among the anomalies, not a chance per turn
(`anomalies.md`).

`reconnaissance.md` has no entry in `GameConstants`. It does not use
`MAX_DETECTION_LEVEL` either, as reconnaissance never changes detection.

### Inline numbers of this spec

These are inline in the prototype; the names are proposed.

| Proposed name | Value | Prototype source |
|---|---|---|
| `INITIAL_DETECTION_LEVEL` | 0 | `GameState.__init__` |
| `INITIAL_UNIVERSE_STABILITY` | 100 | `Technology.__init__` |
| `INCOME_MESSAGE_FIRST_TURNS` | 2 (logged up to and including this turn) | `_process_turn_events` |
| `INCOME_MESSAGE_INTERVAL` | 10 (then on every multiple of this) | `_process_turn_events` |
| `VICTORY_THREATS` | 0 (at or below) | `_check_game_over` |
| `COLLAPSE_UNIVERSE_STABILITY` | 0 (at or below) | `_check_game_over` |

Named elsewhere; do not define them twice: the threat that Decode Ghost Signal adds
and the prices of the upgrades (`research_and_upgrades.md`); the 1 retrieval team,
the costs of the secret police and the scramblers, the decay of 1 to 3, the decay of 0 to 1 with the secret police
(`SECRET_POLICE_DECAY_MIN`, `SECRET_POLICE_DECAY_MAX`), the first turn of both, 2, and
the numbers of the penalty (`internal_security.md`); the 1 decoy a Hunter takes
(`hunters.md`); the five numbers of the known worlds below (`known_worlds.md`); the two of the traces (`weapons.md`); the threat limit (`signals.md`); and the chance that a strike on a harmless civilization is seen (`weapons.md`). There is no constant for a lower limit of resources.

| Name | Value | Used here in |
|---|---|---|
| `KNOWN_WORLD_GROWTH_CHANCE` | 0.10 | R4, step 2a |
| `KNOWN_WORLD_SHOUT_DETECTION` | 1 | R4, step 2a |
| `KNOWN_WORLD_RETURN_CHANCE` | 0.50 (**changed** in Stage 6b; 0.20 before) | R4, step 3: a world is due |
| `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` | 0.20 (**new** in Stage 6b) | R4, step 3: none is due, one is advanced |
| `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` | 1.25 | R10 |
| `SECTOR_TRACE_TURNS` | 5 (**new** in Stage 7b) | R4, R9 |
| `SECTOR_TRACE_DETECTION` | 10 (**new** in Stage 7b) | R5, R9, R10 |
| `THREAT_SCORE_LIMIT` | 85 (**changed** in Stage 8; 60 before) | R9, R10 |
| `STRIKE_HARMLESS_THREAT_CHANCE` | 0.5 (**new** in Stage 8b) | R4, R9, R10 |

`STRIKE_HARMLESS_STABILITY_LOSS`, which was 5, is removed in Stage 8b. No other number of the rules changes in that stage.

### Numbers of the balance check

New; not from the prototype. They belong in the test, not in `balance.gd`.

| Proposed name | Value |
|---|---|
| `BALANCE_GAMES` | 200 |
| `BALANCE_FIRST_SEED` | 1 |
| `BALANCE_TURN_LIMIT` | 100 (the fixed policy) |
| `SENSIBLE_TURN_LIMIT` | 300 |
| `CAREFUL_TURN_LIMIT` | 300 (**new** in Stage 8b) |
| `SENSIBLE_RESERVE` | 200 (left in hand after each payment of the three steps) |
| `SENSIBLE_STABILITY` | 80 (scramblers are raised below this, not at it) |
| `SENSIBLE_UPGRADES` | the list of seven in R10 |

The last three are those of the careful policy too, which takes the same steps. It has no number of its own but the limit:
the score and `THREAT_SCORE_LIMIT` come from the game.

The six seeds of the replay (R9) belong in `tests/play_replay.gd`.

## Edge cases

1. **A run can end on turn 1.** If turn 1 brings a spy probe and the player ignores it, it may broadcast the location, and the direct check ends the game.
2. **The last threat and full detection together** are a victory (R6). The last threat can be destroyed even with detection already at 100, by an emergency collapse after a first miss, since a first miss does not check for an ending. That is the only way: a Quantum Spy does not raise detection, and a wrong answer on the analyzer does check, so it leaves no such chance.
3. **A broadcasting line, a decoy's line, a Hunter's warning, an anomaly's line, a returning world's line or a research line just before an ending.** Steps 2a to 11 run in full before the check, so a turn that ends the game can log any of them first.
4. **Two checks close together.** After Wait It Out or a missed emergency collapse that does not end the game, the next turn starts and makes its own check. Broadcasting or the penalty in that turn can still end the game, on turn N+1.
5. **Detection just below 100**, such as 99.95, is not an ending, though a screen that shows no fraction or rounds it may suggest otherwise. Detection has a fraction because the penalty has one.
6. **Threats remaining has no upper limit** and can pass the 8 it starts at.
7. **Universe stability can be below 0.** Any value at or below 0 is the same ending.
8. **A pending choice when a turn ends the game** (after a teleport, R4): it is cleared, and no choice is offered.
9. **An anomaly on the scope when the turn itself ends the game.** It stays on the scope and its choices are refused.
10. **Research that completes on the ending turn** is owned and logged like any other. Its completion comes before the check, but only Decode Ghost Signal can change the result (edge case 13).
11. **The disaster of the tomb world** lowers internal stability by 50 and then starts a turn, so the higher penalty applies at once, in that turn's step 10.
12. **There is no limit on the number of turns, but no run lasts for ever.** The secret police slow the decay and do not stop it. They can be established only once, and nothing else raises stability, so it falls towards 0. Below 80, or below 50 with all three scrambler levels, each turn then raises detection, by up to 4.0 a turn, or 2.5 with the scramblers, once stability is 0; and nothing lowers detection. A player who does nothing but wait, with the police established on turn 1, no known world broadcasting and no Hunter or anomaly in the way, is Detected around turn 130 without scramblers and around turn 190 with all three levels. These are averages from a simulation of the stability step alone; the decay is a roll, so there is no last turn that can be named. In a real run Hunters come from detection 55 on, and it ends sooner.
13. **Decode Ghost Signal completes on the turn after the last threat was destroyed.** Threats remaining go from 0 to 1 in step 7, so step 12 finds no victory and the run goes on. With detection at 100, also by broadcasting in step 2a of that turn, or universe stability at 0 or below, that turn ends in the defeat instead. If the project completes one turn later or more, the run has already been won.
14. **A right answer at detection 100.** Play no longer brings this about: detection is at 100 only while a failed-strike choice is pending, and then the analyzer is closed. If a test sets it, no check is made, so the game goes on and the project gains its turn. Unless the player destroys the last threat with this turn's action, the run ends as Detected on the next turn.
15. **A right answer just before the last strike.** If it takes Decode Ghost Signal from two turns left to one, the project completes in step 7 of the next turn, and edge case 13 applies: without the answer the run would have been won. If it finishes the project, the threat is added before the strike (R5).
16. **A game ended by a wrong answer** keeps the signal on the scope and the attempts left as they are after that answer: 1 or 0. `analyzer_verified` stays false.
17. **A decoy spent and a new Hunter on the same turn.** With detection at 55 or more the arrival roll of step 9 is made as usual. The lines are the decoy's, then the anomaly's or the returning world's if there is one, then the warning. A second decoy is not spent on this turn: the new Hunter has its full countdown.
18. **A decoy spent on a turn that ends the game.** Detection may be 100 already, broadcasting in step 2a or the penalty of step 10 may bring it there, or universe stability may be 0 or below. The decoy is spent all the same and the game ends at step 12. A decoy answers the Hunter and nothing else: it does not lower detection.
19. **Several decoys.** One Hunter takes one. The others stay for later Hunters.
20. **Stability at 0 with the secret police.** The roll of step 11 is still made and changes nothing.
21. **A strike on a suppressed target with detection near 100.** A hit adds nothing, so a powerful target struck at 95 leaves 95, and the next turn does not end the run for it. A miss against a threat still adds 20 and brings detection to 100.
22. **The same Hunter stays on the scope for the next turn, or an anomaly comes.** Step 2 has cleared the spy's state all the same. The suppression never outlasts the turn, whatever is on the scope next.
23. **Broadcasting takes detection to 55.** From 54 with one advanced world, the arrival roll of step 9 is made on the same turn. From 53.9 it is not: 54.9 is not enough.
24. **Broadcasting takes detection to 100.** The turn runs to its end, with its income and its new signal, and step 12 ends the run as Detected. If detection was 100 before, the line is logged all the same, with the full amount.
25. **The last threat has fallen and other known worlds still broadcast.** The run is won on the next turn, whatever they add (R5, R6). Threats remaining and the number of living known worlds are separate counts: there can be more of either.
26. **A world added at the end of turn N** has its first growth roll in step 2a of turn N+1. It can return in step 3 of that same turn only if that roll succeeded, and is then developing. A world never returns while it is emerging.
27. **A world that becomes advanced and returns on the same turn** has broadcast once, on this turn, and is on the scope as an advanced world.
28. **A Hunter replaces a returning world.** Its record has this turn as the last on which it was seen. The Hunter shows the estimate made for it until the next turn, as for any replaced signal (`hunters.md` R3).
29. **All living threats are advanced.** There are no growth rolls, but the return chance is still rolled on every turn that could bring an ordinary signal: against 0.50 while one of them has not been seen advanced, and against 0.20 once all have.
30. **An anomaly on a turn with a living threat.** Roll 1 brought it, so rolls B to E are not made. Growth and broadcasting were before it.
31. **A returning world is left alone again.** It is not added a second time. It can return on the very next turn if it grows in step 2a of that turn, or if it is advanced and no other world is due.
32. **The direct check ends the game after a civilization was left alone.** The world is on the list, so the player can read it there; it never grows.
33. **A due world beside advanced ones that have been seen.** Only the due one can return on that turn. If its roll fails, an ordinary signal comes, although an advanced world is alive.
34. **A world grows twice before it returns.** It is due once, not twice: it returns as advanced, and its stage of developing is never shown.
35. **A due world is destroyed.** This cannot happen in play, as only a world on the scope can be struck, and that has just been seen. If a test sets it, the world is no living threat any more and so not due.
36. **Living threats of which none is due and none advanced.** They make their growth rolls and nothing else. The turn is otherwise that of a run without them.
37. **The last threat is destroyed on first contact.** Its entry in `struck_worlds` is made by the strike, on turn N, so it is there when the run is won on turn N+1. It stays readable after the ending, like the rest of the state, until New Game.
38. **A Hunter replaces a returning world** (edge case 28). `read_distance` was set in step 3 and stays so. What is done to the Hunter afterwards records nothing.
39. **Trace detection takes detection to 100.** The strike ends nothing by itself. The next turn runs to its end, and step 12 decides: Detected if threats are left, Mission Complete if there are none (R5).
40. **An emergency collapse hits in a warm sector with detection at 100**, after a first miss. Detection stays at 100. The line and the facts have the full amount, and the trace is left like any other. If it destroyed the last threat, the run is won.
41. **Trace detection takes detection to 55.** The arrival roll of step 9 is made in the turn that this strike brings.
42. **The emergency teleport with live traces.** They stay, and each has one turn less left on the new turn.
43. **A trace made on the turn before an ending** stays in the state, readable like the rest, until New Game.
44. **A long run.** `sector_traces` holds faded traces too, one entry for each strike that left one. They cost nothing and are never cleared.
45. **A run in which only harmless civilizations are left alone.** Threats remaining stay at 8 as far as taking no action goes, and no roll of any turn is added, although the list of known worlds grows (R4).
46. **A hit on a harmless civilization with one threat left.** If the strike is seen there are two, and the next hit on a threat does not win the run. Threats remaining are read in step 12 of the next turn as they are then.
47. **The strike is seen and Decode Ghost Signal completes in the turn it brings.** Both add 1: threats remaining rise by 2 between the action and the check.
48. **A hit on a harmless civilization takes detection to 100.** The roll is made all the same and may add a threat. The run ends as Detected on the next turn, as threats are left in either case.
49. **An emergency collapse after a miss hits a harmless civilization.** It makes the roll like any hit. The miss before it made none, and a collapse that misses makes none.

## How to test

Requirements this puts on the build: a test can make a game with its own `rng`;
set every row of R2 directly; put a signal or an anomaly on the scope; start a
turn directly; make the ending check alone; resolve an action without the next
turn (R5); and read all of R2. A function that returns the whole state of R2 as
plain values makes the comparisons below simple; "snapshot" means that, together
with `rng.state`. It includes `analyzer_attempts_left` and `analyzer_verified`. No
scene is needed.

**Fixing the rolls.** *By draws*: search for a seed whose first draws are the ones
wanted, with the helper in `weapons.md`, "How to test". *By result*, for whole
turns: for seed 1, 2, 3 and so on, set up a fresh game, set `rng.seed`, start the
turn, and stop at the first seed that gives the wanted events; fail if none is
found below 100,000. "Any seed" means that the expected result does not depend on
the rolls.

Unless stated, a test starts from: turn 12, a set ordinary signal on the scope,
detection 0, threats remaining 10, set by hand, resources 850, universe stability 100, internal
stability 100 with the secret police active, no research, no Hunter,
`analyzer_attempts_left` 2, `analyzer_verified` false. "A right answer" is the
signal's own type id, "a wrong answer" the id of another of the analyzer's answers.
There are no decoys unless a test gives some, and the list of known worlds and `sector_traces` are empty.

**The 10 threats are not the start of a run, which is 8.** They are what these tests were
written with, and they stay, so that the numbers expected below (9 after a hit on a threat, 11 after one
more) stay too. A test that builds its state without New Game must therefore set them. Only T1, T2, T3 and T104
look at the value New Game gives. T38 to T42 and T62 to T67 expect numbers that follow from what is set.

With the secret police active, each turn started from turn 2 on makes one roll for
the decay and lowers stability by 0 or 1. From 100 that brings no penalty for the
first 20 such turns, so where a test starts fewer, detection is not touched by it.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R3 | A new game object and New Game, for seeds 1 to 50 | Turn 1; the "Turn 1" column of R2 each time, with resources 857.0, **threats remaining 8**, no upgrade owned, no known world, `struck_worlds` and `sector_traces` empty, internal stability 80, `analyzer_attempts_left` 2, `analyzer_verified` false; a signal on the scope; not over; the line `Income: +7 res.` in the log |
| T2 | R3 | Make every row of R2 differ from its start value, by setting it: archive, one known world, one entry in `struck_worlds`, one in `sector_traces`, revealed project, pending choice, waiting anomaly, intel for both weapons, `analyzer_attempts_left` 0, `analyzer_verified` true, Hunter, all research and upgrade state, all internal security state, log. Seed 7, New Game. Beside it, a new game object with seed 7 and New Game. | The two snapshots are equal, `analyzer_attempts_left` 2 and `analyzer_verified` false in both |
| T3 | R3 | As T2, starting from a game that has ended, for a victory and a defeat | Equal; not over; ending none, title and body `""`, victory false; actions are accepted again |
| T4 | R3 | New Game twice on one object with a generator seeded once with 1 | `rng.state` before the second New Game is what the first left, not the state after seeding; the two first signals differ in at least one field (choose another seed if they do not) |
| T5 | R4 | By result: an anomaly and a Hunter on one turn. Turn 9, detection 99, internal stability 40, no secret police, an upgrade other than Decode Ghost Signal in progress with progress 2. Start the turn. | Turn 10. The log lines, in this order, all of turn 10: anomaly, income, research complete, Hunter warning, `Low internal stability increased detection level by 2!`, `DISASTER! ...`. Internal stability 37 to 39. |
| T6 | R4 | As T5 with a Hunter active, 1 turn remaining, no decoys, detection 60; by result: no second Hunter | Lines: income, research complete, `FAILURE! The Hunter tracked you down!`, low stability, `DISASTER! ...`. No anomaly line and no decoy line. Internal stability 37 to 39. |
| T7 | R4 | Any seed: internal stability 80, no secret police; start turn 13, then turn 14 | Detection 0 and stability 77 to 79 after turn 13: the penalty came before the decay. After turn 14, detection is (80 − the stability after turn 13) / 20. |
| T8 | R4 | New Game with seeds 1 to 50, then start turn 2 directly | Internal stability 80 on turn 1 each time; 77 to 79 on turn 2; detection 0 on both |
| T9 | R4 | Any seed: start turns 1 to 30, threats remaining 10, detection set to 0 before each | The income line on turns 1, 2, 10, 20 and 30 only, word for word `Income: +7 res.` Income on all 30: resources 850 + 210. Other lines are not looked at: from turn 23 on the decay may have brought stability below 80. |
| T10 | R4 | Intel recorded for both weapons, both states `SUCCEEDED`, `analyzer_attempts_left` 1, `analyzer_verified` true, a spy probe waiting; start a turn, by result: an ordinary signal | Both states `UNUSED`, no intel, the signal not suppressed, no anomaly waiting, `analyzer_attempts_left` 2, `analyzer_verified` false |
| T11 | R4 | A failed-strike choice pending, any seed; start a turn directly | Still pending |
| T12 | R4 | Compare `rng.state` over a whole turn, seeds 1 to 20: a Hunter active with 5 remaining, secret police active; then without the police. Beside each, a second generator with the same seed that makes one `randi_range(0, 1)`; then one `randi_range(1, 3)`. | `rng.state` equal to the second generator's both times; internal stability is 100 less what that generator drew |
| T13 | R5 | Each row of the R5 table, a right answer and a wrong first and second answer on the analyzer included, resolved without the next turn, rolls fixed as in the action's own spec; resources and owned upgrades set so that it is accepted | It reports the next turn, or not, as the table says. Then made in full: the turn number rises by 1, or not at all. The three answers report `PLAYER_ACTS`. |
| T14 | R5 | The rows that end the turn with no direct check: detection set to 100 first, then the action resolved without the next turn | Not over. After the next turn starts: over. |
| T15 | R5 | Detection 100, threats remaining 5; in fresh games: each reconnaissance weapon, queue an upgrade for research, scramblers, secret police, retrieval team, decoy, a right answer on the analyzer; resources and owned upgrades set so that each is accepted; any seed | Not over after any of them; still turn 12 |
| T16 | R5, R6 | **Mission Complete.** Threats remaining 1; a hostile civilization, fragile, not powerful, distance 50, so that a Relativistic Strike hits at 100%. Any seed. Resolve the strike without the next turn, then start it. | After the strike: threats 0, not over, turn 12. Then: over, victory, turn 13; resources include one income; a new signal on the scope; the last line is `VICTORY! ...`, on turn 13. Title and body word for word. |
| T17 | R5, R6 | **Detected**, by a strike. Detection 75, threats remaining 5; a hostile civilization, powerful and fragile; seed by draws: hit roll 85 or less. As T16. | After the strike: detection 100, threats 4, not over, turn 12. Then: over, defeat, turn 13, `DISASTER! ...` last. |
| T18 | R5, R6 | **Detected**, by a direct check. Detection 90, a choice pending on a natural source; Wait It Out; any seed | Over in the same call, still turn 12, detection 100, resources unchanged as no turn started |
| T19 | R6 | **Resources never go below 0, and the check does not look at them.** (a) In fresh games, each purchase below with resources at its price − 0.01. (b) A failed-strike choice pending on a natural source at distance 50, resources 399.99: the emergency collapse. (c) Resources set directly to −0.01, then in a fresh game to −8.0 (the test says in a comment that play cannot reach this): make the ending check alone. (d) Resources −8.0; start a turn. Any seed. | (a) Refused every time: resources exactly as they were, `rng.state` unchanged, still turn 12, not over, what was to be bought not there. (b) Refused with `CHOICE_PENDING`; resources as they were; the choice still pending; not over. (c) Not over, no ending, no line. (d) Turn 13, resources −1.0, not over. |
| T20 | R6 | Resources set to exactly the cost of a Relativistic Strike on a natural source, 100% effectiveness (fragile); resolve it without the next turn; make the ending check alone; then start the next turn | Resources 0.0, not over; then turn 13, resources 7.0, not over |
| T21 | R6 | **Universe Collapse. Universe stability is set directly to 5**, as reaching it takes many collapses. Dimensional Collapse on a natural source, not powerful, no traits (100%); resources 850, distance 50; any seed. As T16. | After the strike: stability 0 or below, not over. Then: over, defeat, turn 13, title, body and line word for word. |
| T22 | R6 | **First Contact.** The spy probe on the scope with its choice waiting, set directly; universe stability 100; Contact; seed by draws as in `anomalies.md` for an answer | Over at once, victory, still turn 12, no income, title, body and line word for word, the line last |
| T23 | R6 | **A New Path.** The tomb world on the scope, set directly; Investigate; any seed | Over at once, victory, still turn 12, no income, title, body and line word for word, the line last |
| T24 | R6 | Set the state so that each of the 7 non-empty combinations of the three conditions holds, make the check alone; then the same with resources set directly to −1 | The ending is the lowest number that holds; exactly one ending line; the same ending with resources at −1 |
| T25 | R6 | The check alone: threats 1 and 0 and −1; detection 99.95 and 100; universe stability 1, 0 and −3 | Not over, over, over; not over, over; not over, over, over |
| T26 | R5, R6 | **Last threat and detection together.** As T17 with threats remaining 1 | After the strike: threats 0, detection 100, not over. Then: Mission Complete. |
| T27 | R7 | **Nothing changes after an ending.** Reach each of the five endings as in T16, T17, T21, T22 and T23. Then set resources to 10,000 and make every upgrade owned except the Relativistic Strike's Logistics, set `analyzer_attempts_left` to 2 and `analyzer_verified` to false, take a snapshot, and try every action of R5 except New Game: all four weapons, no action, both failed-strike choices, every choice of every anomaly, queueing that Logistics, every internal security action, every answer of the analyzer, and starting a turn directly | Every one refused; the snapshot after each equals the one before, log and `rng.state` included. **This fails on the prototype's behaviour**, where raising the scramblers after an ending takes 75 resources. |
| T28 | R7 | After T22, choose Attack; after T23, choose Destroy; after a defeat with the spy probe on the scope, Contact with a seed for an answer | Detection, internal stability, ending, title and log unchanged. Fails on the prototype, whose choices do not check for an ending. |
| T29 | R6, edge case 8 | A choice pending and threats remaining 0, set directly; start a turn | Over; no choice pending |
| T30 | R7, R3 | A game object before its first New Game: every action of R5 except New Game | Refused; the snapshot unchanged; turn 0 |
| T31 | R8 | Turn 9, natural signal; take no action; by result: an ordinary signal on turn 10 | The no-action line has turn 9, the income line turn 10; entries are oldest first; each is an integer and a plain text |
| T32 | R1, R8 | Collect every log line, title and body from the tests above | None contains `<` or `[` |
| T33 | R9 | Two game objects, each with its own generator seeded 42; play the fixed policy of R10 on both, then the same with the sensible and with the careful policy. On the second, read the whole state several times between actions. | Snapshots equal after every action, to the end. With seeds 1 to 10, not all ten final logs are the same. |
| T34 | R1, R5 | Any seed: take no action | When the call returns, the turn number is 13 and a new signal is on the scope; no frame is awaited |
| T35 | R4, R6 | **A full run with no scene.** Seed 1, New Game, the fixed policy of R10 until the game is over; then the same with the sensible and with the careful policy; `current_scene` of the scene tree is null throughout | Starts on turn 1 with a signal; the turn number never falls and rises by 0 or 1 with each action; the game ends; the ending is one of the five; the last log line is that ending's; no turn above the policy's limit |
| T36 | R10 | **The balance check**, as written in R10, with all three policies | Every game ends within its policy's limit and no action is refused. All three blocks are printed: the fixed policy's first, the sensible one's second, the careful one's third. Nothing else is asserted. |
| T37 | Numbers | None needed: read all 25 constants of the index, the inline numbers, the five numbers of the known worlds, the two of the traces, and the two named beside them, `THREAT_SCORE_LIMIT` and `STRIKE_HARMLESS_THREAT_CHANCE` | Equal to the tables, both ends of each pair; `balance.gd` has no constant that no spec lists, and so no `STRIKE_HARMLESS_STABILITY_LOSS` |
| T38 | R4, R5, edge case 13 | **The ghost project after the last threat.** As T16, with Decode Ghost Signal revealed and in progress, its progress 2. Any seed. Resolve the strike without the next turn, then start it. | After the strike: threats 0, not over. Then: turn 13, not over, no victory line; Decode Ghost Signal owned; threats 1. The log of turn 13 has `Research complete: Decode Ghost Signal.` and the Nemesis line straight after it. |
| T39 | R5, edge case 13 | As T38 with progress 1 | Over on turn 13, Mission Complete, threats 0; the project is not owned |
| T40 | R5, R6, edge case 13 | As T38, with detection set to 100 after the strike and before the turn; in a fresh game universe stability set to 0 instead | Turn 13, threats 1, defeat: Detected; then Universe Collapse |
| T41 | R4 | As T5 with Decode Ghost Signal, revealed, as the upgrade in progress | The lines of T5 in the same order, with the Nemesis line between research complete and the Hunter warning; threats remaining 11 |
| T42 | R4 | A failed-strike choice pending, an upgrade in progress with progress 2; Wait It Out resolved without the next turn, then the turn started. In a fresh game, the same with an active Hunter on the scope and Emergency Teleport owned: the teleport, in full, in place of Wait It Out. Any seed. | Not owned while the choice is pending, nor after it is resolved; owned once turn 13 has started. With the teleport: owned on turn 13, and if the game is not over the choice is still pending. |

**The steps of the sensible policy.** These tests take the three steps of R10 alone,
without the fixed policy's action after them, so any seed will do. Unless stated,
all seven upgrades of the list are owned; the secret police are active, stability is
100 and the scrambler level 0, as in the general starting state. "Nothing" means
that the snapshot is unchanged, the log included.

| Test | Rule | Set up | Expect |
|---|---|---|---|
| T43 | R10, step 1 | Police not active; resources 350, then 349.99. Then police active, resources 850. | Active, resources 200; nothing; nothing |
| T44 | R10, step 2 | Stability 79, resources 275, then 274.99. Then resources 850 with: stability 80; stability 79 and level 2; stability 79 and level 3; stability 10 and level 0. | Level 1, resources 200; nothing. Then: nothing; level 3; nothing; level 1 only, one level a turn |
| T45 | R10, step 3 | For each entry of the list: the entries before it owned, it and those after it not; resources at its price + 200, that is 280, 270, 400, 400, 320, 400 and 450; then 0.01 less | That entry in progress, resources 200, one line `Queued research: {name}`; then nothing. For entry 3 at 399.99, entry 5, at 320, is not queued instead. |
| T46 | R10, step 3 | Resources 850: (a) entry 1 in progress and entry 2 waiting, no upgrade owned; (b) entry 1 in progress, entries 2 and 3 owned; (c) as (b) with entry 1 owned and nothing in progress; (d) all seven owned | (a) entry 3 joins the queue; (b) nothing: entry 4 lacks its prerequisite, and entry 5 is not tried; (c) entry 4 is queued; (d) nothing |
| T47 | R10, order | No upgrade owned, police not active, level 0. (a) Stability 55, resources 850. (b) Stability 60, resources 850. | (a) Police, stability 75; level 1; entry 1 in progress; resources 545; the three log lines in that order. (b) Police, stability 80, so the level stays 0; entry 1 in progress; resources 620 |
| T48 | R10, read afresh | No upgrade owned, police not active, level 0. (a) Stability 55, resources 425, then 424.99. (b) Stability 100, resources 430, then 429.99. | (a) Police and level 1, resources 200, nothing queued; then police only, resources 274.99. (b) Police and entry 1 queued, resources 200; then police only, resources 279.99 |

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T49 | R10, once per turn | The whole sensible policy. Stability 10, police active, no upgrade owned, resources 850; a habitable planet with a complex pattern, distance 40, not powerful, no traits; seed by draws: the strike misses. Let the policy act until the turn number changes. | Turn 12 has one `Signal scramblers upgraded.` line and one `Queued research: Precision` line, both before the strike's first line, although the policy acted twice |
| T50 | R10, anomalies and Hunters | The whole policy for one action. Police not active, all seven owned, resources 850; a spy probe waiting; in a fresh game a Hunter active and on the scope. Any seed. | The police are established on turn 12, before the first line of Ignore, or of the strike |

**The analyzer in the turn.** What an answer does by itself is tested in
`analyzer.md`.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T51 | R4, step 2 | **The reset on each kind of turn.** `analyzer_attempts_left` 0 and `analyzer_verified` true, then in fresh games 1 and false; start a turn directly. By result: an ordinary signal; an anomaly; with detection 60, a Hunter that arrives after an ordinary signal, and one that arrives after an anomaly. Any seed: a Hunter active with 5 turns remaining; one with 1 turn remaining and a decoy. Beside each, a game with the same seed whose fields were 2 and false before the turn. | `analyzer_attempts_left` 2 and `analyzer_verified` false every time; the snapshots of the two games are equal, `rng.state` and log included, so the reset makes no roll and logs nothing |
| T52 | R5, R6 | **Detected, by a wrong answer.** Threats remaining 5; detection 89.9, 90 and 100, in fresh games; one wrong answer; any seed. The same three with `analyzer_attempts_left` 1. | 89.9: detection 99.9, `PLAYER_ACTS`, not over. 90 and 100: detection 100, `GAME_OVER`, over, defeat, Detected; the last line is `DISASTER! ...`, on turn 12, straight after the answer's own lines. All six: still turn 12, the same signal, resources and `rng.state` unchanged, one attempt fewer, `analyzer_verified` false. |
| T53 | R5 | **A wrong answer with detection already at 100.** Detection 95, threats remaining 5, a hostile and powerful civilization without traits at distance 50, no upgrades; Quantum Spy, any seed; then **detection set directly to 100** (the test says in a comment that play cannot reach this: until Stage 4b the spy itself did); then a wrong answer | After the spy: detection exactly 95, not over. After the answer: over, Detected, still turn 12. |
| T54 | R5 | A wrong answer looks at all three conditions. Threats remaining 0, set directly as play cannot reach it; detection 90 | Over, Mission Complete, turn 12 |
| T55 | R4, R5 | **The ghost project in the middle of a turn.** The signal of T16, threats remaining 1; Decode Ghost Signal revealed and in progress with progress 2. A right answer; then the strike of T16, in full. Any seed. | After the answer: `PLAYER_ACTS`, turn 12, the project owned, threats 2, not over; the last two lines are `Research complete: Decode Ghost Signal.` and the Nemesis line, on turn 12. After the strike: turn 13, threats 1, not over. |
| T56 | R5, edge case 15 | As T55 with progress 1; in a fresh game the same without the answer | With the answer: progress 2 after it; after the strike turn 13, the project owned, threats 1, not over. Without it: Mission Complete on turn 13. |
| T57 | R4 | An upgrade other than Decode Ghost Signal in progress with progress 2. (a) A right answer. (b) In a fresh game a failed-strike choice is pending; the same answer. | (a) Owned, still turn 12. (b) Refused; the snapshot is unchanged and the upgrade not owned. |
| T58 | R9 | **The game's generator is left alone.** Two games as in T33, with the fixed policy. On the second, before each action with an ordinary signal on the scope, ask for the spectra of both attempts. Then, on an ordinary signal: a right answer; in a fresh game two wrong ones; a refused answer. | Snapshots equal after every action, to the end. `rng.state` unchanged by every spectrum and every answer. |
| T59 | R9 | **The source check and its exception.** No chance. Give the check each sample below under each path named. | As the table below says; and the check of the real files under `scripts/sim/` finds nothing |
| T60 | R10 | During T36, look at both fields after every action | `analyzer_attempts_left` 2 and `analyzer_verified` false every time, for all three policies |
| T61 | R5 | **A Stealth Probe leaves detection alone.** The start of T53, with the Stealth Probe in place of the spy. Seed by draws: the hit roll, its only draw, is 30 or less, a success; in a fresh game above 30, a failure. No wrong answer after it. | Detection exactly 95 both times, `PLAYER_ACTS`, not over, still turn 12, the same signal; resources 790.0 |

**The purchases of T19 (a).** The signal is a natural source at distance 50, not
powerful, without traits. The prices are those of the specs that own them.

| Purchase | Price | What it needs besides resources, set directly |
|---|---|---|
| Relativistic Strike | 80 | nothing |
| Dimensional Collapse | 400 | nothing |
| Stealth Probe | 60 | nothing |
| Quantum Spy | 102 | nothing |
| the upgrade Precision of the Relativistic Strike | 80 | nothing |
| scramblers, one level | 75 | nothing |
| secret police | 150 | the secret police not active |
| retrieval team | 50 | nothing |
| decoy | 100 | Advanced Decoys owned |

The emergency teleport is refused in the same way (`internal_security.md`).

**The quiet spy and the suppression.** "The target of T53" is its civilization:
hostile, powerful, without traits, at distance 50.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T69 | R5 | **A Quantum Spy leaves detection alone.** The start of T53. Seed by draws: the hit roll, its only draw, is 50 or less, a success; in a fresh game above 50, a failure. No wrong answer after it. | Detection exactly 95 both times, `PLAYER_ACTS`, not over, still turn 12, the same signal; resources 748.0; `rng.state` equals that of a second generator with the same seed after one `randi_range(1, 100)` |
| T70 | R4, step 2 | **The turn ends the suppression.** The target of T53, detection 10; a Quantum Spy that succeeds, as in T69. Then start a turn directly, in fresh games by result: an ordinary signal; an anomaly. In a third game New Game instead, any seed. After the ordinary signal: put the target of T53 on the scope again without touching the reconnaissance states, set detection to 10, and resolve a Relativistic Strike without the next turn, seed by draws: the hit roll is 60 or less. In a fourth game the same strike straight after the spy, with no turn between. | Suppressed after the spy. After each of the three: the spy's state `UNUSED`, no intel, not suppressed. The strike after the turn: detection 40. The strike in the fourth game: detection 10. |
| T71 | R5, R6, edge case 21 | **A suppressed target does not end the run.** The start of T17, with threats remaining 5 and then in a fresh game 1. First a Quantum Spy, seed by draws: the hit roll is 50 or less. Then the strike of T17, with its seed, resolved without the next turn; then start the turn, any seed. | After the strike: detection 75, threats 4, then 0, not over, turn 12. After the turn: with 5 threats, turn 13, not over, detection 75. With 1: Mission Complete on turn 13, detection 75. Without the spy the first is the defeat of T17. |
| T72 | R5, R6, edge case 2 | **Detection at 100 after a first miss.** The target of T53, detection 85, threats remaining 1. (a) A Relativistic Strike, seed by draws: the hit roll is above 60, a miss. Then the emergency collapse, resolved without the next turn, any seed: its effectiveness is 70 + 35, held at 100. Then start the turn. (b) The same miss; then a wrong answer; then Wait It Out | After the miss: detection 100, the choice pending, not over, turn 12. (a) After the collapse: threats 0, not over. Then Mission Complete, turn 13. (b) The answer is refused and changes nothing. Wait It Out: over in the same call, Detected, turn 12. |

The Stage 4b acceptance lines of `hub/roadmap.md` that concern the turn:

| Acceptance | Tests |
|---|---|
| A Quantum Spy never changes detection, and makes one draw | T53, T69 |
| Suppression lasts until the next signal arrives | T10, T70 |
| A strike that hits a suppressed target adds no detection | T70, T71 |
| Both blocks of the balance check are printed and unchanged | T36, compared with the table of results in R10 |

**The decoy, the decay and the five endings.**

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T62 | R4, steps 3 and 8 | **Time runs out with a decoy.** Turn 19; a Hunter active and on the scope, 1 turn remaining; decoys 2; detection 40, so that no Hunter can arrive. Start the turn. Seed by draws: (a) the first `randf()` is 0.12 or more; (b) it is below 0.12. | Both: turn 20; decoys 1; no Hunter active, 0 turns remaining; detection 40; threats 10; resources 857.0; internal stability 99 or 100; not over. (a) An ordinary signal, not the Hunter, on the scope, no choice waiting; the lines of turn 20 are exactly the decoy's, `A decoy was destroyed, saving you from the Hunter's attack!`, and the income line. (b) An anomaly on the scope with its choice waiting; the lines are the decoy's, the anomaly's, the income's. No `FAILURE!` line in either. |
| T63 | R4, rolls | **A decoy makes no roll.** As T62 with detection 60, for seeds 1 to 100. Beside each, a game with the same seed, 1 decoy and no Hunter; start its turn too. | `rng.state` equal; the two snapshots equal but for the decoy line, which only the first has, before all others of that turn. Among the seeds, some bring a new Hunter: it has 10 turns remaining and decoys are still 1. |
| T64 | R4, step 8 | **Time runs out without a decoy.** As T62 with decoys 0. Seed by draws: the first `randf()`, here the arrival roll, is 0.2 or more. | Turn 20; decoys 0; detection 100; no Hunter active, the old one still on the scope; resources 857.0; over, Detected, defeat. The lines of turn 20 are exactly: income, `FAILURE! The Hunter tracked you down!`, `DISASTER! ...`. `rng.state` equals that of a second generator with the same seed after `randf()` and `randi_range(0, 1)`. |
| T65 | R4, rolls | **A Hunter still tracking, with the police.** Detection 60, a Hunter active with 5 turns remaining, decoys 0; seeds 1 to 50; start one turn. The same with 2 turns remaining and decoys 1. Beside each, a second generator with the same seed that makes one `randi_range(0, 1)`. | `rng.state` equal to the second generator's; internal stability is 100 less what it drew, and both 0 and 1 are drawn among the seeds; detection 60; the same Hunter active and on the scope with 4 turns, then 1, remaining; decoys unchanged; no line logged |
| T66 | R6 | No chance: read the list of ending ids | Exactly `MISSION_COMPLETE`, `DETECTED`, `UNIVERSE_COLLAPSE`, `FIRST_CONTACT` and `NEW_PATH`, in any order; each has the title, body, victory and log line of R6, and no other id has any |
| T67 | R4, edge case 18 | As T62 with decoys 1 and detection 100; any seed | Decoys 0; over, Detected, turn 20; the decoy's line is the first of the turn, `DISASTER! ...` the last, and there is no `FAILURE!` line |
| T68 | R4, step 11 | **The decay with the police from the start.** New Game with seeds 1 to 50, establish the secret police, then start turn 2 directly | Internal stability 100 on turn 1 each time; 99 or 100 on turn 2, and both occur; detection 0 on both |

**The replay.** It is described in R9. T73 and T74 keep their numbers from the replay of Stage 5,
which they tested until Stage 7b. Between the two orders of Stage 8b (R9, "The order of building") the three tests below
do not exist, as was so in Stage 8; the second order brings them back. T89 tested the changed wordings of the recording of Stage 5 and is
gone with them; its number is not used again.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T73 | R4, R5, R9 | **Play has not changed since the recording.** The six seeds and the policy of R9, by `play_replay.gd`. | The lines are those of `tests/fixtures/play_replay.jsonl`: the same number, each equal as text. No game stopped with a fault. |
| T74 | R9 | **The comparison can fail, and the recording covers enough.** No chance: read the file. (a) Give the comparison of T73 the lines of the file with one digit of one `rng_state` changed, that of the tenth record of seed 43; then with the `turn` of one entry of `sector_traces` changed; then with the last line missing; then with one line more. (b) Look through the records. | (a) A difference is reported each time, the first two with their seed, record and key; the lines compared with themselves give none. (b) Rows 1 to 9 and 11 to 14 of "What the recording must hold" in R9. |
| T103 | R9 | **The plain form, and what is left out.** No chance: a dictionary with a float, a whole number, a `StringName`, null, a key that is an array of ids, a list, and the fields `known_worlds`, `struck_worlds`, `sector_traces`, a `known_world` inside a list and `log_entries`. Then read the first record of the file. | The text of R9 for each, with every one of these fields there but `log_entries`. The keys of `state` in the record are those of `snapshot()` without `log_entries`. |

**The start and the rolls of Stage 8.** The rule of taking no action itself is tested in
`archive.md`, the limit in `signals.md`.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T104 | R2, R3, Numbers | **`INITIAL_THREATS`.** Read the constant. Then New Game with seeds 1 to 50; and with seed 7 on a game whose threats remaining were set to 3, and to 12 | The constant is 8. Threats remaining are 8 on turn 1 each time. |
| T105 | Numbers | **`THREAT_SCORE_LIMIT`.** None needed: read the constant | 85. What the limit does: `signals.md` T10 and T11 |
| T106 | R4, Numbers | **`STRIKE_HARMLESS_THREAT_CHANCE`.** (Until Stage 8b this test read `STRIKE_HARMLESS_STABILITY_LOSS`, which is gone.) Read the constant. Then the target of T16, but harmless, not a threat; a Relativistic Strike, resolved without the next turn; seeds 1 to 200 | The constant is 0.5. Internal stability 100, unchanged, every time. Threats remaining 10, as set, or 11; both occur. |
| T107 | R4, rolls | **The rolls from taking no action into the next turn.** Each signal of the table below, with seeds 1 to 200. Beside each a second generator with the same seed, on which the test makes the rolls of the table of R4 by hand. Take no action, resolved without the next turn; compare. Then start the turn, and make the next rolls on the second generator: `randf()` for growth if the table says so; then, with a Hunter, `randi_range(0, 1)`, and otherwise `randf()` for the anomaly. | After the action: `rng.state` equal; threats remaining 11 if a roll succeeded, otherwise 10. After the turn: the world has grown exactly if the growth draw is below 0.10; an anomaly is on the scope exactly if the anomaly draw is below 0.12; with a Hunter internal stability is 100 less its draw, and `rng.state` is equal again. Among the seeds each signal shows every outcome of the table. |

The signals of T107. "Civilization" has a habitable planet, a complex pattern, red shift, distance 40
and no traits. The Hunters are active with 5 turns remaining. The returning world is a developing
threat, seen developing, the only one on the list.

| Signal | Number of rolls in the action, and threats added | Then a growth roll? |
|---|---|---|
| natural source | 0 rolls, +0 | no |
| harmless civilization, uncatalogued | 0 rolls, +0 | no |
| harmless civilization, catalogued | 0 rolls, +0 | no |
| threat, uncatalogued | 1 roll, +1; 2 rolls, +1; 2 rolls, +0 | yes |
| threat, catalogued | 1 roll, +1; 1 roll, +0 | yes |
| returning world | 0 rolls, +0 | yes |
| Hunter with the fields of a civilization, uncatalogued | 1 roll, +1; 2 rolls, +1; 2 rolls, +0 | no |
| the same, catalogued | 1 roll, +1; 1 roll, +0 | no |
| Hunter that is no civilization | 1 roll, +1; 1 roll, +0 | no |

T107 fails on the rule before Stage 8, at the uncatalogued harmless civilization. Both this and that it
passes on the new rule were tried on the draft.

The Stage 8 acceptance lines of `hub/roadmap.md` that this spec owns, or has a part in:

| Acceptance | Rules | Tests |
|---|---|---|
| A game starts with 8 latent threats | R2, R3 | T1, T2, T104 |
| The three numbers are constants in `balance.gd`, each with a test of its value | Numbers | T104 (`INITIAL_THREATS`), T105 (`THREAT_SCORE_LIMIT`), T106 as it was until Stage 8b (`STRIKE_HARMLESS_STABILITY_LOSS`) |
| No other number of the rules changes | Numbers | T37 |
| No roll for a harmless civilization; the new order of draws | R4 | T107; the rule itself: `archive.md` |
| Striking a harmless civilization cost what it did before; changed in Stage 8b | R10 | T106 as it was until Stage 8b; the strike: `weapons.md` |
| The replay test gets a new recording, by a tool order | R9 | T73, T74 and T103 as they were until Stage 8b, which has a recording of its own |
| The balance check prints both blocks; the new counts are in the spec; no number is tuned | R10 | T35, T36, compared with the Stage 8 rows of R10 |
| Every other test of earlier stages still passes | R9 | "Existing tests that change for Stage 8" below |

**The strike that is seen, in Stage 8b.** The rule itself, its log lines and each case without a roll are
tested in `weapons.md`. Here: the rolls up to and into the next turn. "The harmless target" is a
civilization, not a threat: habitable planet, complex pattern, red shift, distance 40, not powerful, with the trait
`FRAGILE`, so that every strike on it hits at 100%. No upgrade is owned. The emergency collapse starts from a pending choice, set directly. Threats remaining are set to 10.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T108 | R4, rolls | **The rolls from a harmless hit into the next turn.** The harmless target; a Relativistic Strike, a Dimensional Collapse and an emergency collapse; each with an empty list of known worlds and with one emerging threat on it; seeds 1 to 200. Beside each a second generator with the same seed makes the rolls of the first table of R4's "a hit on a harmless civilization": for the last two `randi_range(5, 15)`; then `randf()`, `randi_range(1, 100)`, the salvage, `randf()`. Resolve the strike without the next turn; compare. Then start the turn, and draw on the second generator: with the threat on the list `randf()` for its growth; then `randf()` for the anomaly. | After the strike: `rng.state` equal; threats remaining 11 if the last draw is below 0.5, otherwise 10; internal stability 100. After the turn: the world has grown exactly if its draw is below 0.10; an anomaly is on the scope exactly if its draw is below 0.12. For each strike all four pairs of a threat or none and an anomaly or none occur. |
| T109 | R4, rolls | **No other strike makes that roll.** The three strikes, seeds 1 to 200, each on: a threat with the fields of the harmless target; the harmless target suppressed by a spy (its state set to `SUCCEEDED`); a natural source, fragile; a powerful, fragile Hunter that is no civilization, and one with the fields of a civilization; and, for a miss, a powerful harmless civilization with the trait `TECHNOLOGICALLY_ADVANCED` in place of `FRAGILE`, using only the seeds whose hit roll is above 40, 50 and 85. A second generator makes the rolls of the second table there. | `rng.state` equal every time, without a further draw. Threats remaining 9 after a hit on the threat, otherwise 10. Internal stability 100. At least 5 seeds miss for each strike. |

T108 fails on the build before Stage 8b, and on one that makes the roll before the salvage. T109 fails on one
that makes the roll for a suppressed target.

**The careful policy.** Unless stated: the general starting state, all seven upgrades of the list owned, so
that the three steps do nothing, resources 850, no traits, `is_threat` false, `range_error` 0. "Strikes" and
"spares" are read from the first log line of the action: that of a Relativistic Strike that hits or misses,
or `No action taken.` Any seed.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T110 | R10, careful, the score | **What it strikes and what it spares.** One action on each signal of the table below | As the table says |
| T111 | R10, careful, visible values only | **What is hidden does not change its choice.** (a) Each signal of T110's table with each of: no trait, `AGGRESSIVE`, `NATURALLY_STEALTHY`; each with `is_threat` false and true. (b) The ordinary signals generated from seeds 1 to 2,000; each compared with copies of it in which, one at a time: `AGGRESSIVE` is added or taken away; the same for `NATURALLY_STEALTHY`; `is_threat` is turned round; `is_powerful` is turned round; `distance` and `range_error` are changed so that their sum stays | (a) The choice of T110's table every time. (b) The copy gets the same choice as the signal. Among the civilizations both choices occur (302 struck and 289 spared on the draft, for orientation). |
| T112 | R10, careful, Hunters, returning worlds and the price | (a) A Hunter that is a gas giant with a simple pattern, and (b) a returning world, a developing threat with red shift, complex, distance 40, whose score is far below the limit; (c) a blue, complex civilization at distance 40. Each with resources at exactly the cost of a Relativistic Strike on it, then 0.01 less, with the secret police active and stability 100 | Struck at the cost; spared at 0.01 less, never refused |
| T113 | R10, careful, a miss and an anomaly | (a) A choice pending on the civilization of (c), resources at the cost of a Dimensional Collapse on it, then 0.01 less; the same on a civilization that it would have spared. (b) Each of the three anomalies waiting | (a) The emergency collapse; Wait It Out; the same for both. (b) Ignore. In each case the state after the action, `rng.state` included, equals that of the sensible policy from the same start. |
| T114 | R10, careful, the steps | T49 with the careful policy, its civilization with blue shift, so that the policy strikes it; T50 with the careful policy, and in a third game with a civilization that it spares. In a fresh game a step that the game refuses, as the tests of the sensible policy make it | As T49 and T50: the steps are taken once, before the first line of the action, also before `No action taken.` The refused step fails the game. |

The signals of T110. "Planet" is a habitable planet. The score is what the policy sees:

| Shift | Source | Type | Distance | Range error | Measured | Score | Choice |
|---|---|---|---|---|---|---|---|
| blue | planet | complex | 69 | 0 | 69 | 85.5 | strikes |
| blue | planet | complex | 70 | 0 | 70 | 85 | spares |
| blue | planet | complex | 61 | +8 | 69 | 85.5 | strikes |
| blue | planet | complex | 62 | +8 | 70 | 85 | spares, though its true distance gives 89 |
| blue | planet | mathematical | 77 | −8 | 69 | 85.5 | strikes, though its true distance gives 81.5 |
| blue | planet | mathematical | 78 | −8 | 70 | 85 | spares |
| neutral | planet | broadcast | 69 | 0 | 69 | 85.5 | strikes |
| red | planet | broadcast | 70 | 0 | 70 | 85 | spares |
| red | planet | complex | 9 | 0 | 9 | 85.5 | strikes |
| red | planet | complex | 10 | 0 | 10 | 85 | spares |
| neutral | planet | mathematical | 4 | −8 | 1, not −4 | 89.5 | strikes |
| blue | planet | broadcast | 100 | +8 | 108 | 96 | strikes |
| blue | gas giant | broadcast | 5 | 0 | 5 | not looked at | spares: it does not look civilized |
| blue | planet | simple | 5 | 0 | 5 | not looked at | spares |
| blue | planet | natural | 5 | 0 | 5 | not looked at | spares |

That a measured range below 1 is held at 1 cannot be seen in the choice: at such a range the score is above
the limit either way. T108 to T112 were tried on the draft.

The Stage 8b acceptance lines of `hub/roadmap.md` that this spec owns, or has a part in:

| Acceptance | Rules | Tests |
|---|---|---|
| The roll comes after the salvage is paid; its place in the order of draws | R4 | T108; the rule itself: `weapons.md` |
| It no longer costs stability | R4, Numbers | T106, T108; the rule itself: `weapons.md` |
| No roll for a threat, a Hunter, a suppressed target or a miss, here in the order of draws | R4 | T109; the rule itself: `weapons.md` |
| `STRIKE_HARMLESS_THREAT_CHANCE` is a constant with a test of its value | Numbers | T37, T106 |
| The balance check has a third player, the careful policy | R10 | T110 to T114, T33, T35, T36, T60 |
| The fixed and the sensible policy are unchanged | R10 | T43 to T50, T36, with point 4 of the reviewer's list in R10 |
| The replay test gets a new recording, by a tool order | R9 | T73, T74, T103 |
| The balance check prints three blocks; the rows are filled in later; no number is tuned | R10 | T36, compared with the Stage 8b rows of R10 once they are filled in |
| Every other test of earlier stages still passes | R9 | "Existing tests that change for Stage 8b" below |

**Existing tests that change for Stage 8b.** Found by running all 1,432 tests on a draft of the rule, which was
not kept: 10 fail. Four are this spec's and are below. The other six belong to `weapons.md`, `turn_report.md`
and `known_worlds.md`, and the spec that owns a test says how it changes. None is weakened, and none is removed but the replay test, which comes
back with the tool order (R9).

| File and test | Why | Change |
|---|---|---|
| `test_balance.gd`: `test_every_number_has_the_value_in_the_specs`, `test_no_constant_is_unchecked` (T37) | one constant is gone and one is new | `STRIKE_HARMLESS_STABILITY_LOSS` leaves the list; `STRIKE_HARMLESS_THREAT_CHANCE` joins it with 0.5 |
| `test_endings_in_play.gd`: `test_a_strike_on_a_harmless_civilization` (T106) | it reads the constant that is gone, so the whole file no longer loads, and it expects stability 95 | T106 as it is now |
| `test_play_replay.gd`: `test_t73_play_has_not_changed_since_the_recording` (T73) | play has changed | the file goes with the code order and comes back with the tool order (R9) |
| `test_full_run.gd`: `POLICIES`; T33, T35, T36 and T60, which go through it; `_play` | they pass, but know two policies | the careful policy is the third entry, with the limit 300 and the heading `balance, careful policy`. The functions of the fixed and the sensible policy, and all their tests, stay as they are. T58 stays with the fixed policy. |

New are T108 and T109, for which `test_turn.gd` is the place, and T110 to T114 in `test_full_run.gd`. T107 and all other tests of
this spec pass as they are.

**Existing tests that change for Stage 8.** Found by running all 1,416 tests on a draft of the rule, which was
not kept: 92 fail. With only the limit changed 7 fail, with only the starting threats 76, and with only
the second roll changed 14; five of them fail for two reasons. None is weakened, and none is
removed but the replay test, which order 236 brought back (R9). An order that builds the rule differently from the draft may find a few fewer or more
in the same groups.

*For the starting threats: they look at the value of New Game or of a new state.* 8 is expected instead of 10.

| File and test | Change |
|---|---|
| `test_turn.gd`: `test_first_turn` (T1) | 8 |
| `test_game.gd`: `test_new_game` | 8 |
| `test_game_state.gd`: `test_start_values`, `test_snapshot_holds_every_field_and_no_other`, `test_changes_do_not_reach_another_object_or_an_earlier_snapshot`, `test_changing_a_snapshot_does_not_change_the_state` | 8 in `START` |
| `test_balance.gd`: `test_every_number_has_the_value_in_the_specs` | `INITIAL_THREATS` 8 and `THREAT_SCORE_LIMIT` 85 |
| `test_research.gd`: `test_new_game_hides_the_ghost_project_again` (`research_and_upgrades.md` T32) | 8 |
| `test_research.gd`: `test_the_ghost_project_adds_its_threat_on_finishing` (`research_and_upgrades.md` T31) | 8 when queued, 8 on turn 3 and 9 on turn 4. It starts from New Game, so no helper that sets 10 mends it. |
| `test_turn_facts.gd`: `test_t12_nothing_before_and_right_after_new_game` | 8 before and after |
| `test_play_screen.gd`: `test_t4_texts_of_turn_1`, `test_press_security_and_new_game`, `test_t33_new_game_after_an_ending`, `test_t68_main_menu_only_sends_its_signal`; `test_status_view.gd`: `test_t4_header_and_meters_on_turn_1` | `Latent threats: 8` |

*For the starting threats: they relied on the start value without looking at it.* Their state is not made by New Game, and
they expect 10, or a number counted from it. **The function in the file that makes the state sets threats
remaining to 10, and what they expect stays.** With that they pass on the draft, but for the two of
`test_turn_facts.gd` in the table of the second roll.

| File | Tests |
|---|---|
| `test_turn.gd` | `test_time_runs_out_with_a_decoy` (T62) |
| `test_strikes.gd` | 19, among them `test_worked_run_a_a_hit` and `test_wait_it_out_for_each_kind_of_signal` |
| `test_rules_together.gd` | 11, among them `test_strike_after_a_probe` and `test_no_action_after_a_probe` |
| `test_turn_facts.gd` | the other 11: T1 to T9 and the two named `test_edge_...` |
| `test_research.gd` | `test_a_project_has_no_effect_before_it_is_finished`, `test_a_finished_project_is_owned_at_once`, `test_the_ghost_project_adds_one_threat_once`: the function is `_game`. `test_a_right_answer_without_a_project_is_not_kept`, `test_a_right_answer_moves_the_ghost_project` (`research_and_upgrades.md` T45, T46): the function is `_analyzer_game`; they still expect 10, and 11 after the ghost project |
| `test_analyzer_on_screen.gd` | `test_t61_a_strike_spends_no_decoy` (`main_screen.md` T61): the function is `_put_hunted_run`; the test still expects `Latent threats: 10` |
| `test_hunters.gd` | `test_a_decoy_saves_the_player_when_time_runs_out`, `test_taking_no_action` |
| `test_known_worlds_acting.gd`, `test_weapons_known_worlds.gd`, `test_sector_traces.gd`: the function is in `test_known_worlds_support.gd` | 4: `test_a_hit_destroys_a_developing_world`, `test_an_emergency_collapse_on_an_advanced_world`, `test_a_miss_and_then_waiting`, `test_sparing_a_returning_world_never_adds_a_threat`. 4: `test_wait_it_out_records_a_civilization`, `test_a_missed_emergency_collapse_records_a_civilization`, `test_a_listed_world_is_not_added_again`, `test_worked_run_e`. 1: `test_t114_worked_run_f` |

*For the second roll.*

| File and test | Why | Change |
|---|---|---|
| `test_turn.gd`: `test_rolls_of_taking_no_action` (`archive.md` T18) | it expects one draw for an uncatalogued harmless civilization | none |
| `test_archive.gd`: `test_harmless`, `test_share_of_threats_added`, `test_number_of_draws`; `test_archive_known_worlds.gd`: `test_a_civilization_left_alone_is_added_whatever_the_rolls_give`; `test_known_worlds.gd`: `test_the_three_ways_add_civilizations_only`; `test_reconnaissance.gd`: `test_no_action_after_reconnaissance` | the same, or the threat that the roll may add | no roll, no threat and no second line for a harmless civilization left alone by taking no action, as `archive.md` says. Wait It Out, which `test_the_three_ways_add_civilizations_only` also tries, keeps its roll (`known_worlds.md`). |
| `test_turn_facts.gd` and `test_turn_report.gd`: `test_t6_a_spared_signal_is_not_told` | its rise of the threats comes from a harmless civilization, which can no longer bring one | the case "a rise" is kept for the threat only; for the harmless civilization there is never a rise |
| `test_turn_facts.gd` and `test_turn_report.gd`: `test_t9_worlds_that_broadcast`; `test_turn_report_in_play.gd`: `test_t9_a_broadcast` | they leave a harmless civilization alone and fix its roll before those of the turn | that first draw is left out of the draws they search a seed for |
| `test_app.gd`: `test_t19_main_menu_and_another_run`, `test_t24_without_a_track_list` | with the generator's seed 1 the second run now opens with an anomaly, as the first run made one draw fewer | the log of the second run is exactly `Turn 1`, `Anomalous signal detected: Spy Probe` and `Income: +7 res.` This was found with all three changes of the stage in. It takes precedence over the row in `archive.md`, which came from a draft with only the second roll changed and allows the line of the anomaly without requiring it. |

*For the limit, and for all three.*

| File and test | Why | Change |
|---|---|---|
| `test_signals.gd`: `test_t10_worked_examples`, `test_t11_threat_limits`, `test_t12_what_does_not_matter_for_a_threat`, `test_t13_shares_of_civilizations_and_threats` | the limit | as `signals.md` says |
| `test_known_worlds_runs.gd`: `test_a_game_that_spares_nothing_plays_as_measured` (`known_worlds.md` K34) | whole games with fixed values | the same six games, with the values of the build that has all three changes; order 233 put them into the test, and the table of K34 gives them. All six still spare nothing. |
| `test_play_replay.gd`: `test_t73_play_has_not_changed_since_the_recording` | play has changed | the file went with order 233 and came back with order 236 (R9) |

In `test_full_run.gd` nothing changes: T33, T35, T36 and T60 hold as they are, and only what T36
prints is different.

**The traces of strikes in the turn.** What a strike pays, what it leaves and which strikes do
neither is tested in `weapons.md`; the facts of a turn in `turn_report.md`. "A trace" here is an
entry put on `sector_traces` directly. "The target of T16" is its civilization: hostile,
fragile, not powerful, distance 50, so that a Relativistic Strike hits at 100%. "No detection of
its own" means a seed by draws: the strike's detection roll, its first, is 0.3 or more.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T97 | R2, R3 | **New Game empties the list.** A new game object; then a strike on the target of T16 that hits, resolved without the next turn; take a snapshot; New Game, seed 7 | Empty at first; one entry, the target's sector and turn 12; empty after New Game, whatever turn 1 brings. The snapshot still has its entry. |
| T98 | R4 | **No step of the turn touches a trace; only the turn number does.** Traces: `N` turn 8, `NE` turn 9, `N` turn 11, `N` turn 12. Start turns 13 to 17 directly, detection set to 0 before each; seeds 1 to 20. Beside each a game with the same seed and no trace. | After every turn: the four entries as they were, in their order; `rng.state` equal, and the snapshots equal but for `sector_traces`, log included. `SectorTraces.warm_sectors` is as in the table below. |
| T99 | R5, edge case 42 | **The teleport does nothing to the traces.** Traces: `N` turn 8, `NE` turn 11. A Hunter active and on the scope, 5 turns remaining; Emergency Teleport owned, resources 850. The teleport, in full; any seed. Beside it the same game without traces. | Turn 13; both entries as they were; warm is only `NE`, count 1, turns left 3. The snapshots are equal but for `sector_traces`, `rng.state` equal. |
| T100 | R5, R6, edge case 39 | **Trace detection and the endings.** The target of T16, two traces in its sector, turns 10 and 11; no detection of its own. In fresh games: (a) detection 80, threats remaining 5; (b) detection 80, threats remaining 1; (c) detection 79.9, threats remaining 5. Resolve the strike without the next turn, then start it. | After the strike, each time: not over, turn 12, three traces, the last log line `Strike traced: sector {sector} was still warm. Detection +20.` with the target's sector. Detection 100, 100 and 99.9; threats 4, 0 and 4. Then turn 13: (a) over, Detected, `DISASTER! ...` last; (b) over, Mission Complete, `VICTORY! ...` last, detection 100; (c) not over. |
| T101 | R4, edge case 41 | **Trace detection counts for the Hunter's arrival.** The target of T16, detection 45, one trace in its sector, turn 8; no detection of its own. Resolve the strike without the next turn, then give the generator seeds 1 to 200, each in a fresh game, and start the turn. The same without the trace. | After the strike: detection 55, and 45 without the trace. With the trace a Hunter arrives on turn 13 on some seeds; without it on none. |
| T102 | R5, R6, edge case 40 | **An emergency collapse at detection 100.** T72 (a) with one trace, turn 8, in the target's sector; threats remaining 1, then in a fresh game 5 | After the miss: detection 100, still one trace. After the collapse: detection 100, two traces, the last log line `Strike traced: sector {sector} was still warm. Detection +10.` Then turn 13: Mission Complete; with 5 threats, Detected. |

What T98 expects of `warm_sectors`, as sector, count and turns left:

| Turn | `N` | `NE` |
|---|---|---|
| 12, before the first | 3, 1 | 1, 2 |
| 13 | 2, 3 | 1, 1 |
| 14 | 2, 2 | not warm |
| 15 | 2, 1 | not warm |
| 16 | 1, 1 | not warm |
| 17 | not warm | not warm |

The Stage 7b acceptance lines of `hub/roadmap.md` that this spec owns, or has a part in:

| Acceptance | Rules | Tests |
|---|---|---|
| A trace is kept in the game's state with the turn it was made; it is live while the current turn minus its turn is less than 5; a new game has none | R2 to R5 | T1, T2, T97, T98, T99; what makes one: `weapons.md` |
| The cost: here, when it counts for the endings and for a Hunter | R4 to R6 | T100, T101, T102; the amount: `weapons.md` |
| The rule makes no random draw, here in the turn; the two numbers | R4, Numbers | T98, T37; in a strike: `weapons.md` |
| The replay test has a new recording made on this stage, and its name and comments say what it guards | R9 | T73, T74 and T103 as they were until Stage 8, which has a recording of its own |
| The balance check prints both blocks; the new counts are in the spec; no number is tuned | R10 | T35, T36, compared with the Stage 7b rows of R10 |
| Every other test of earlier stages still passes | R9 | "Existing tests that change for Stage 7b" below |

**Existing tests that change for Stage 7b.** Found by running all 1,343 tests on a draft of the
rule, which was not kept: 32 fail because of it. No other test changes. Apart from the old
replay, which this spec replaces, none is weakened or removed. An order that builds the rule
differently from the draft may find a few fewer or more in the same groups.

| File and test | Why | Change |
|---|---|---|
| `test_game_state.gd`: `test_snapshot_holds_every_field_and_no_other`, `test_changes_do_not_reach_another_object_or_an_earlier_snapshot`, `test_changing_a_snapshot_does_not_change_the_state` | their list of fields is that of R2 | `START` gets `sector_traces`, `[]`, and `_change_everything` an entry |
| `test_turn.gd`: `test_new_game_resets_everything` (T2) | it demands that every field of the state differs from its start | `_used_state` gets one entry |
| `test_turn.gd`: `test_first_turn` (T1) | it passes either way | `sector_traces`, `[]`, in its list of fields |
| `test_stage_5_replay.gd`: `test_t73_a_game_without_sparing_plays_as_in_stage_5` | detection differs when two strikes share a sector, so the comparison has lost its subject | the file goes, with the three others of the old replay (R9). The tool order writes T73, T74 and T103 in `test_play_replay.gd`. Its tests of carriage returns and of short messages move there unchanged. The tests of T89 and of what counts as sparing have nothing left to test. |
| `test_known_worlds_runs.gd`: `test_a_game_that_spares_nothing_plays_as_in_stage_5` | four of its six games strike twice into a warm sector | as `known_worlds.md` K34 says |
| `test_balance.gd`: `test_no_constant_is_unchecked` | there are two new constants | the two, with 5 and 10 |
| `test_turn_facts.gd`: `test_the_fields_and_what_is_empty` | there are two new fields | as `turn_report.md` says |
| `test_strikes.gd`: 21 tests; `test_rules_together.gd`: `test_strike_after_a_probe`, `test_a_strike_on_the_next_signal_adds_detection_again`, `test_a_hit_at_detection_100_ends_the_game_on_the_next_turn` | they compare the whole state after a hit, which now leaves a trace | the entry of `sector_traces` is expected; as `weapons.md` says |

In `test_full_run.gd` nothing changes: T33, T35, T36 and T60 hold as they are, and only what
T36 prints is different.

**Known worlds in the turn.** What the record holds, and how a stage or a return changes a
signal, is tested in `known_worlds.md`. "A threat" here is a record put on the list directly: its
signal is a hostile civilization at a habitable planet with a complex pattern, red
shift, distance 40, without traits, not powerful unless the stage is advanced; first
logged and last seen on turn 5; not destroyed. **Its `seen_stage` is emerging** unless the
row says "seen developing" or "seen advanced". So a developing or an advanced threat is
due, "a developing threat, seen developing" is not, and an emerging one is not. "A
harmless world" is the same but for its signal, which is no threat, and is emerging. The
number of the record is its place in the list, from 1.

Where a row gives draws, they are the first draws of the turn, in order. "Seed" is the
first seed from 0 on that gives them in Godot 4.8, for orientation; the test
searches for it with the helper. A window such as 0.20 to 0.50 means at least 0.20 and
below 0.50. It is chosen so that a build with the chances swapped, or with that of
Stage 6, fails. A draw that brings no growth is 0.10 to 0.20 for the same reason: a build in
which a world grows with chance 0.20 instead of 0.10 fails too.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T75 | R4, order of 2a and 3 | Turn 19; a Hunter active and on the scope, 1 turn remaining; decoys 1; detection 40; one advanced threat. Start the turn. Seed by draws: `randf()` 0.12 or more, no anomaly; `randf()` 0.20 to 0.50, a return, as the world is due (seed 1). | Turn 20; detection 41; decoys 0; no Hunter. The lines of turn 20 are exactly: `Known worlds broadcasting: 1. Detection increased by 1.`, the decoy's, `Known world KW-01 has returned to the scope.`, the income's. The world is on the scope, last seen on turn 20, not over. |
| T76 | R4, roll A | **Growth with a Hunter active.** Two emerging threats with an advanced one between them; a Hunter with 5 turns remaining; detection 0; seeds 1 to 200. Beside each a second generator with the same seed: `randf()`, `randf()`, `randi_range(0, 1)`. | `rng.state` equal. The first emerging world is developing if the first draw is below 0.10, the second if the second is; otherwise unchanged; both happen among the seeds. Detection 1. The only line is the broadcasting line. The Hunter is on the scope with 4 turns remaining. |
| T77 | R4, rolls | **No living threat, no new roll.** Seeds 1 to 100, with detection 0 and then 60: a list of a harmless world and a destroyed, advanced threat. Beside each, a game with the same seed and an empty list. The same with a Hunter active, 5 turns remaining. | `rng.state` equal; the snapshots equal but for `known_worlds`; the two records as they were; no broadcasting line |
| T78 | R4, rolls | **Every roll of a turn with known worlds.** The three lists below. Each with seeds 1 to 400, with detection 0 and then 60. Replay on a second generator, by the table of rolls: A, one for each living threat that can grow; 1; then 2 for an anomaly. Otherwise work out from the stages after A which of the three cases holds, and make B against its chance, or not at all; then C over the worlds of that case, D, E and 3, with the weights of a civilization; or 2 and 3 for an ordinary signal. Then with detection 60 rolls 4 and 5; then 6. | `rng.state` equal every time. What came is what the replay says: an anomaly, an ordinary signal or a return; on a return the world picked, its range error and its confidence, its `seen_stage` equal to its stage, and its `read_distance` its distance plus the range error of the replay; the `read_distance` of every other world as it was; the `seen_stage` of every other world as it was; a Hunter or none; the fall of stability. Among the seeds each list gives what the table below asks for. |
| T79 | R4, roll C | **A single world.** One advanced threat. (a) It is due. Seed by draws: `randf()` 0.12 or more, `randf()` 0.20 to 0.50 (seed 1). (b) It has been seen advanced: 0.12 or more, below 0.20 (seed 0). A second generator with the same seed: those two, `randi_range(0, 0)`, `randi_range(-8, 8)`, `randf()`, the estimate (`signals.md`), `randi_range(0, 1)`. | The world is on the scope both times, with the range error and the confidence of the replay, and `rng.state` is equal. (A missing pick would not show, since `randi_range(0, 0)` leaves the generator as it was; any other roll would.) |
| T80 | R4, edge case 23 | **Broadcasting makes a Hunter possible.** One advanced threat, detection 54; by result: a Hunter arrives (seed 5). Then, for seeds 1 to 200: detection 53.9 with the advanced threat; detection 54 with a harmless world in its place. | The Hunter is there on turn 13 with 10 turns remaining, detection 55; the broadcasting line comes before the warning. In the other two no Hunter ever arrives. |
| T81 | R4, R6, edge case 24 | Threats remaining 5; any seed; start a turn. (a) One advanced threat, detection 99. (b) One, detection 98.5. (c) Two, detection 98.5. (d) One, detection 100. | (a), (c), (d): over, Detected, turn 13, detection 100, resources 857.0; the first line is the broadcasting line, with `1` and `1`, with `2` and `2`, and with `1` and `1`; the last is `DISASTER! ...`. (b) Not over, detection 99.5. |
| T82 | R5, R6, edge case 25 | **Victory while a world broadcasts.** The start of T16, with one advanced threat on the list besides the signal struck, and detection 99.5. As T16. | After the strike: threats 0, not over. Then: over, Mission Complete, turn 13, detection 100; the first line of turn 13 is the broadcasting line, the last `VICTORY! ...`. The world on the list is not destroyed. |
| T83 | R5 | **The delay after a strike that is not the last.** As T82 with threats remaining 5 and detection 99. Seed by draws: the strike's detection roll is 0.3 or more. In a fresh game the same with an empty list. | After the strike: detection 99, threats 4, not over. Then: Detected on turn 13. With the empty list: not over, detection 99. |
| T84 | R5, edge case 13 | As T38, with one advanced threat on the list and detection set to 99 after the strike | Turn 13, threats 1, over, Detected |
| T85 | R5, the list | Each action resolved without the next turn, rolls fixed as in its own spec; resources and upgrades set so that it is accepted. On a harmless civilization and on a hostile one: no action; Wait It Out; an emergency collapse that misses; the last two also at detection 90. On the same: a strike that hits, a strike that misses, an emergency collapse that hits, a Stealth Probe. On a natural source, on a Hunter that has the fields of a civilization, and on a returning world: no action and Wait It Out. The emergency teleport; every choice of every anomaly. | The first group: one record, first logged and last seen on turn 12, emerging, with the distance as read as its `read_distance`, also where the direct check ended the game; no line for it. Everything else: no record is added. |
| T86 | R4, edge case 28 | One advanced threat, detection 60; by result: the world returns and a Hunter arrives (seed 12) | The lines of turn 13: broadcasting, the return, the warning. The Hunter is on the scope; the record says last seen on turn 13, `seen_stage` advanced, and is not destroyed; the list still has one record. The estimate is one of low, moderate and elevated, the one made for the world; on the next turn it is the Hunter's. |
| T87 | R4, edge case 26 | **Back on the next turn only if it has developed.** A hostile civilization on the scope; take no action, in full; seeds 1 to 1,000 | On some seeds the world returns on turn 13 (54 of them, the first is 29). On each of these: one record, first logged on turn 12, last seen on turn 13, its stage and its `seen_stage` developing; it is on the scope. It never returns emerging. |
| T88 | R9 | **Same seed, same run, with sparing.** As T33 for seeds 1 to 10, with a policy that takes no action on a signal and ignores an anomaly, until the game is over | Snapshots, known worlds included, and `rng.state` equal after every action. In at least one of the runs a known world returned. |
| T90 | R4, edge case 33 | **A due world beside one seen advanced.** The list: an advanced threat, seen advanced; an advanced threat, which is due. No growth roll is made. Seed by draws: (a) `randf()` 0.12 or more, `randf()` 0.20 to 0.50 (seed 1); (b) 0.12 or more, 0.50 or more, and the next `randf()` below 0.20, so that a second return roll would succeed (seed 29). | (a) `KW-02` is on the scope, its `seen_stage` advanced, last seen on turn 13, its `read_distance` that of the signal on the scope; the record of `KW-01` is as it was. (b) An ordinary signal; no line of a return; both records as they were, so `KW-02` is still due. Detection 2 both times. |
| T91 | R4, rolls B and C | **None due, some advanced.** The list: an advanced threat, seen advanced; a developing threat, seen developing; a harmless world; an advanced threat, seen advanced. Seed by draws: `randf()` 0.10 to 0.20, no growth; `randf()` 0.12 or more; then (a) `randf()` below 0.20 and `randi_range(0, 1)` 0 (seed 58), and in a fresh game 1 (seed 62); (b) `randf()` 0.20 to 0.50 (seed 42). | (a) `KW-01` returns, then `KW-04`: the pick counts the advanced ones only. (b) An ordinary signal: the chance is 0.20, not 0.50. |
| T92 | R4, edge case 36 | **No return draw while living threats are undeveloped.** The list: an emerging threat; a developing threat, seen developing. (a) Seed by draws: `randf()` 0.10 to 0.20, no growth, twice; 0.12 or more; and the next `randf()` below 0.20, so that a return roll would succeed (seed 1241). (b) Seeds 1 to 400, without those on which one of the first two `randf()` is below 0.10; 322 are left. Beside each, a game with an empty list whose generator has the same seed and has made two `randf()` before the turn. | (a) An ordinary signal, no line of a return, both records as they were. (b) `rng.state` equal, and the snapshots equal but for `known_worlds`: apart from the two growth rolls the turn makes the rolls of a turn without known worlds. |
| T93 | R4, roll C | **The pick among several due worlds.** The list: a developing threat, due; an advanced threat, seen advanced; an advanced threat, seen developing and so due. Seed by draws: `randf()` 0.10 to 0.20, no growth; 0.12 or more; 0.20 to 0.50; `randi_range(0, 1)` 0 (seed 42), and in a fresh game 1 (seed 103). | `KW-01` returns, then `KW-03`; never `KW-02` |
| T94 | R4, edge case 31 | **Once for each new stage.** One emerging threat, detection 0. Five turns in a row, 13 to 17, each started with a new generator whose seed is found by draws, as in the table below. | As the table below says; detection 3 at the end, from the broadcasts of turns 15, 16 and 17 |

**The records for the galactic map.** When each is made and what it holds is tested in
`known_worlds.md` (K70 to K77) and `weapons.md` (T94 to T96).

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T95 | R2, R3 | **New Game empties the list.** A new game object; then two entries in `struck_worlds`, made by two strikes that hit as in `weapons.md` T96; take a snapshot; New Game, seed 7 | Empty at first; two entries; empty after New Game, whatever turn 1 brings. The snapshot still has its two entries. |
| T96 | R2, R4, R5, R9 | **Nothing depends on the records.** Two games as in T33, for seeds 1 to 20. The policy, for both: a pending choice, Wait It Out; a waiting anomaly, Ignore; otherwise on every third action of the game, counted from 1 with all actions, a Relativistic Strike if it is not refused; otherwise take no action. After each action, its next turn included, set in the second game every `read_distance` to 999 and `struck_worlds` to one entry `{"bearing": 0, "distance": 1, "turn": 1}`. Until the game is over. | After every action the snapshots are equal but for `struck_worlds` and the `read_distance` of the records, log included, and `rng.state` is equal. Some games end with both a known world and a struck one, and in some a world returned (16 and 19 of the 20 on a draft of Stage 7, with 502 actions in all; the counts have changed since). |

T96 shows that no rule reads the records. That making them adds no draw, no line and no
other change is shown by the tests that compare with fixed values or with a replay of the
rolls: T73, T76 to T79 and both blocks of T36.

The lists of T78, in order, and what the seeds must bring among them:

| List | Worlds | To be seen among the seeds |
|---|---|---|
| i | an emerging threat; a harmless world; a developing threat, due; a destroyed emerging threat; an advanced threat, seen advanced | an anomaly; an ordinary signal; a return of the third, and of the first, which must have grown; never one of the fifth; a Hunter after a return |
| ii | an advanced threat, seen advanced; a harmless world; a developing threat, seen developing; a destroyed advanced threat; an advanced threat, seen advanced | an anomaly; an ordinary signal; a return of the first and of the fifth, both only if the third has not grown; a return of the third, only if it has grown; a Hunter after a return |
| iii | an emerging threat; a harmless world; a developing threat, seen developing; a destroyed advanced threat | an anomaly; an ordinary signal, also without a return roll before it; a return of the first and of the third, each only if it has grown; a Hunter after a return |

The turns of T94:

| Turn | Draws | Seed | Expect |
|---|---|---|---|
| 13 | below 0.10, growth; 0.12 or more; 0.20 to 0.50 | 13 | the world returns, developing, `seen_stage` developing |
| 14 | 0.10 to 0.20, no growth; 0.12 or more; and the next below 0.20 | 58 | an ordinary signal: it is not due, and no return roll is made |
| 15 | below 0.10, growth; 0.12 or more; 0.20 to 0.50 | 13 | the world returns, advanced, `seen_stage` advanced |
| 16 | 0.12 or more; 0.20 to 0.50 | 1 | an ordinary signal: the chance is now 0.20 |
| 17 | 0.12 or more; below 0.20 | 0 | the world returns, still advanced |

The Stage 6 acceptance lines of `hub/roadmap.md` that concern the turn:

| Acceptance | Tests |
|---|---|
| The order of random draws; none for known worlds without a living threat | T76 to T79 |
| A seeded game with no sparing, compared with Stage 5 | T73 and T74 as they were until Stage 7b, when that comparison ended (R9); since then T77 |
| Broadcasting before the ending check, one line | T75, T81 |
| Victory and the other endings unchanged | T24, T66, T82 |
| Both blocks of the balance check, with the new counts in the spec | T36, compared with the Stage 6 rows of R10 |

The Stage 6b acceptance lines of `hub/roadmap.md` that concern this file:

| Acceptance | Tests |
|---|---|
| A living threat is due when its stage differs from the stage last seen; one due world, evenly chosen, returns with chance 0.50 | T75, T78, T79, T93 |
| None due, but an advanced world alive: one of those returns with chance 0.20 | T78, T79, T91, T94 |
| Otherwise no draw is made | T78, T92 |
| At most one return roll, also with a due world beside a seen advanced one | T78, T90 |
| A world just added is not due until it develops | T87 |
| Everything else about a return is as in Stage 6 | T75 to T77, T80 to T86, T88 |
| A game in which nothing is spared plays as in Stage 5 | T73, T74 and T89 as they were until Stage 7b, when that comparison ended (R9); since then T77 |
| Both blocks of the balance check are printed and equal the Stage 6b rows; no number is tuned | T36, compared with the Stage 6b rows of R10 |
| Whole numbers without `.0`, here in the log | T1, T5, T9 |
| `No action taken.`; the log's entries are unchanged for the grouping by turn | T31; the grouping itself in `main_screen.md` |
| The two constants | T37 |

The Stage 7 acceptance lines of `hub/roadmap.md` that concern this file:

| Acceptance | Tests |
|---|---|
| The replay test still passes, and both blocks of the balance check are printed and unchanged | T73 as it was until Stage 7b; T36, compared with the Stage 6b rows of R10 |
| Worlds struck on first contact are recorded in the state, and no rule reads the record | T1, T2, T95, T96; `weapons.md` T94 to T96 |

**Existing tests that had to change for Stage 7.** This is done and kept for the record; the files of the old replay named here are gone since Stage 7b. Found by running all 1,207 tests on a draft
of the two records, which was not kept: 44 fail because of it. No test is weakened or removed. Those of this
spec are below; the others are in `known_worlds.md`, "Existing tests that change", and in
`weapons.md`.

| File and test | Why | Change |
|---|---|---|
| `test_game_state.gd`: `test_snapshot_holds_every_field_and_no_other`, `test_changes_do_not_reach_another_object_or_an_earlier_snapshot`, `test_changing_a_snapshot_does_not_change_the_state` | their list of fields is that of R2 | `START` gets `struck_worlds`, `[]`, and `_change_everything` an entry |
| `test_turn.gd`: `test_new_game_resets_everything` (T2) | it demands that every field of the state differs from its start | `_used_state` gets one entry |
| `test_turn.gd`: `test_first_turn` (T1) | it passes either way | `struck_worlds`, `[]`, in its list of fields |
| `tests/stage_5_replay.gd`: `LEFT_OUT`; `test_stage_5_replay.gd`: T73, `test_plain_form_of_each_value` | the new field is not in the recording | the name `struck_worlds` joins the list; T73 also counts the entries, with the field named as text only; the sample of the plain form gets the field and still gives the same text. `record_stage_5_replay.gd` and the recording stay as they are. |
| `test_turn_known_worlds.gd`: `test_t78_every_roll_of_a_turn_with_known_worlds`, `test_t85_a_civilization_left_alone_is_added`, `test_t90_a_due_world_beside_one_seen_advanced` | they compare whole records | `read_distance` as in the tables above |
| `test_turn_known_worlds.gd`: `test_t85_other_signals_left_alone_add_nothing` | its returning world has a `read_distance` that no return would give it | the helper `_returned` (`known_worlds.md`) |

In `test_full_run.gd` nothing changes.

**Existing tests that had to change for Stage 6b.** This is done and kept for the record; the old replay and T89 are gone since Stage 7b. Found by running the tests on a draft of
the return rule and of the three wordings, which was not kept: 58 of 1,086 fail. With the old
texts in the tests replaced and the constants of `test_balance.gd` brought up to date, 16 are left:
the 13 that fail for the rule, `test_return_chance`, `test_penalty_line` and T73. No test is weakened or removed. An
order that builds only a part changes only the tests of that part.

| File and test | Why | Change |
|---|---|---|
| `test_turn_known_worlds.gd`: T78 | rule | rewritten as above, with the three lists |
| `test_turn_known_worlds.gd`: T75, T79, T87 | they pass, but their draws or checks do not tell the new rule from the old | as above |
| `test_turn_known_worlds.gd`: `_put` | the tests need worlds that have been seen | it can also set `seen_stage`, emerging unless given |
| `test_turn_known_worlds.gd`: new | rule | T90 to T94 |
| `test_stage_5_replay.gd`: T73 | wording | the changed wordings of R9 come before the comparison. T74 stays as it is, on the unchanged lines of the file |
| `test_stage_5_replay.gd`: new | wording | T89 |
| `test_balance.gd`: `EXPECTED_NUMBERS`; `test_known_worlds.gd`: `test_return_chance` | the constants | 0.50, and the new constant with 0.20 |
| `test_known_worlds_turn.gd`: `test_a_world_returns`, `test_the_pick_counts_living_threats`, `test_share_of_returns`, `test_a_return_on_the_turn_of_a_decoy`, `test_an_advanced_world_is_powerful`, `test_the_reading_is_new`, `test_grown_and_back_on_the_next_turn`, `test_the_draws_of_a_turn`; `test_known_worlds_acting.gd`: `test_a_new_visit_starts_without_intel`, `test_a_returning_world_that_is_not_catalogued` | rule: they wait for an emerging world to return, or replay the old rolls | as `known_worlds.md` says |
| `test_main_known_worlds_signal.gd`: `test_t94_spared_returned_and_destroyed_by_play` (T94 of `main_screen.md`) | rule: its world returns emerging | as `main_screen.md` says |
| `test_field_manual.gd`: `test_t4_every_text` | rule: the manual names the return chance | as `field_manual.md` says |
| `test_turn.gd`: `INCOME`, `NO_ACTION` and the amounts given to `PENALTY`; `test_turn_known_worlds.gd` and `test_game.gd`: `INCOME`; `test_endings_in_play.gd`: `PENALTY_2` | wording | the new texts, such as `Income: +7 res.` and `... by 2!` |
| `test_full_run.gd`: `NO_ACTION` | wording | the new text; the policies, the seeds and the limits stay |
| `test_archive.gd`, `test_archive_known_worlds.gd`, `test_known_worlds.gd`, `test_known_worlds_acting.gd`, `test_known_worlds_support.gd`, `test_rules_together.gd`, `test_hunters.gd`, `test_game.gd`: the line of taking no action | wording | the new text (`archive.md`) |
| `test_internal_security.gd`: the penalty lines, all 260 cases among them; `test_hunters.gd`: `test_a_decoy_does_not_stop_the_stability_penalty` | wording | the new text where the decimal is 0 (`internal_security.md`) |
| `test_play_screen.gd`: `test_press_actions`, `test_t33_new_game_after_an_ending` | wording, and the turn as a heading | as `main_screen.md` says |

**Existing tests that had to change for Stage 6.** This is done and kept for the record. Found by running the tests of Stage 5 against the
draft named in R10: 20 of 952 fail. All others must pass as they are, and none is
weakened or removed. An order that builds the rules differently from the draft, for
instance the text form of a signal, may find a few fewer or more in the same groups.

| File and test | Why | Change |
|---|---|---|
| `test_turn.gd`: `test_new_game_resets_everything` (T2) | it demands that every field of the state differs from its start | `_used_state` gets one known world |
| `test_turn.gd`: `test_rolls_of_taking_no_action` (`archive.md` T18) | three of its cases leave a threat alone, so the turn that follows makes a growth roll and may make rolls B to E | in those cases the game beside it starts its turn with the same record on its list |
| `test_game_state.gd`: `test_snapshot_holds_every_field_and_no_other`, `test_changes_do_not_reach_another_object_or_an_earlier_snapshot`, `test_changing_a_snapshot_does_not_change_the_state` | their list of fields is that of R2 | `START` gets `known_worlds`, `[]`, and `_change_everything` a record |
| `test_balance.gd`: `test_no_constant_is_unchecked` | there are four new constants | the four, with their values |
| `test_signal_data.gd`: `test_to_dict_holds_every_field`, `test_to_dict_is_a_copy`, `test_reading_changes_nothing`; `test_scope_trace.gd`: `test_t24_example_signal_fields` | a signal has the new field `known_world` (`signals.md`) | the field, 0 unless set |
| `test_archive.gd`: `test_costs_nothing_and_leaves_the_rest_alone`; `test_rules_together.gd`: `test_no_action_after_a_probe` | they list what taking no action changes, and it now adds a civilization to the list (`archive.md`) | the record is expected |
| `test_strikes.gd`: `test_worked_run_b_two_misses`, `test_worked_run_c_a_miss_then_waiting`, `test_wait_it_out_for_each_kind_of_signal`, `test_a_carried_over_choice_is_about_the_new_signal`, `test_detection_100_on_a_first_miss_ends_nothing_until_the_choice`, `test_a_missed_emergency_collapse_can_end_the_game`, `test_a_miss_costs_the_same_on_a_suppressed_target`, `test_every_message_is_plain_and_word_for_word` | the same for Wait It Out and for an emergency collapse that misses (`weapons.md`) | the record is expected |

`test_first_turn` (T1) passes either way, but gets `known_worlds` in its list of fields.
In `test_full_run.gd` nothing changes: T33, T35, T36 and T60 hold as they are.

The samples of T59. "Exempt" is `res://scripts/sim/analyzer.gd`. "Other" is each of
`res://scripts/sim/signals.gd`, `res://scripts/sim/analyzer_data.gd`,
`res://scripts/sim/my_analyzer.gd` and `res://scripts/sim/old/analyzer.gd`. Each
sample is one line of a small script; "found" is exactly one find, on that line.

| Samples | Exempt | Other |
|---|---|---|
| `var own := RandomNumberGenerator.new()`; `own.seed = 7`; `own.seed=seed_value` | nothing | found |
| `own.seed += 1`; `own.set_seed(7)`; `own.randomize()`; `randomize()`; `seed(7)`; `rand_from_seed(7)` | found | found |
| `var a := randf()`; `var a := randi() % 6`; `var a := randf_range(0.0, 1.0)`; `var a := randi_range(1, 6)`; `var a := randfn(0.0, 1.0)`; `var a = list.pick_random()`; `list.shuffle()` | found | found |
| `var a := own.randi_range(-12, 12)`; `if own.seed == 7: return`; `# randomize()`; `var a := "own.seed = 7"` | nothing | nothing |

T14 leaves out the emergency teleport's own effects (`internal_security.md`); its
turn is like any other.

The colours in R8 are appearance only and are checked by looking at the interface.

## Differences from the prototype

1. **Every action is refused after an ending.** In the prototype `next_turn`, `use_weapon` and `handle_failure_choice` check for this; `handle_event_choice`, `queue_research_action`, `upgrade_scramblers`, `establish_secret_police`, `deploy_retrieval_team`, `build_decoy` and `emergency_teleport` do not, and only the game-over overlay covers their buttons. (`hub/decisions.md`, "An ending stops the game".)
2. **First Contact and A New Path are followed by nothing.** The prototype calls `_advance_after_action()` after them. (The copy in `reference/` finds the game over there and stops, so no player could tell.) (The same correction.)
3. **Destroying a tomb world always starts the next turn.** (`hub/decisions.md`, "Destroying a tomb world always moves the game on".)
4. **Reconnaissance does not end the turn, and the turn clears its intel and uses.** It never raises detection; in the prototype the Stealth Probe and the Quantum Spy both can, so there they can bring it to 100. (`hub/decisions.md`, "Reconnaissance and the intel readout".)
5. **What is revealed is part of the run's state**, not of shared data. (`hub/decisions.md`, "Special projects are per game".)
6. **No one-second pause after a hit.** (`hub/decisions.md`, "No timers in the rules".) In the prototype the player could use that second to act again before the result was judged. That is no longer possible. Decode Ghost Signal can still add a threat in between, but only by completing in step 7 of the next turn (R5).
7. **The log is a list of plain values** instead of HTML in a text box, with the same words but for item 19. (`hub/decisions.md`, "Rules never return markup".)
8. **Endings have ids**, so that no rule or test has to compare titles. (`hub/decisions.md`, "Display names and internal ids are distinct".)
9. **Random sequences need not match Python's.** (`hub/decisions.md`, "Randomness is injected".)
10. **The analyzer's state is reset in step 2 of the turn**, with the intel. The prototype does it just after the estimate; nothing depends on the exact place. Its `decipher_reveals` is not kept (R2). A right answer takes a turn off the project in progress, so it can finish one in the middle of a turn. (`hub/decisions.md`, "One resource" and "The scope and the frequency analyzer".) The direct ending check after a wrong answer is the prototype's.
11. **Resources are the only currency**, in the state, the income and the income line. This replaces the prototype's research economy; resources themselves start and grow as before. (`hub/decisions.md`, "One resource".)
12. **An upgrade is owned when its research completes**, in step 7 of a turn or by a right answer on the analyzer, so Decode Ghost Signal adds its threat there and not by a purchase. (The same decision.)
13. **Five entries of the prototype's `GameConstants` are dropped.** (The same decision.)
14. **There are five endings.** The prototype's check has one more condition, for resources below zero, with an ending of its own. No play could reach it, since every purchase that cannot be afforded is refused. It is gone: no id, no condition, no words, no constant and no line in the balance blocks. (`hub/decisions.md`, "The oddities, settled".)
15. **A decoy saves the player when a Hunter's time runs out**, in step 3, before anything is drawn. In the prototype a decoy did nothing then; it was spent when a strike hit a Hunter, and the Hunter stayed. Now such a strike destroys the Hunter and spends no decoy. The line logged has the prototype's words. (The same decision.)
16. **The secret police slow the decay to 0 or 1 a turn.** In the prototype they end it, and no roll is made. Now one roll is made on every turn from turn 2. (The same decision.)
17. **A successful Quantum Spy suppresses the signal until the next turn starts.** A strike on it makes no detection roll and adds no detection when it hits, and step 2 of the turn ends it. The prototype has no such rule. The Quantum Spy also costs half as much, 102 at distance 50. (`hub/decisions.md`, "Reconnaissance and the intel readout", changed by the owner on 2026-12-26 for Stage 4b.)
18. **Known worlds.** The prototype forgets a signal once the player has decided. Now the state holds the civilizations left alone, step 2a lets the threats among them grow and broadcast, and step 3 can bring one back in place of an ordinary signal. The endings are the same. (`hub/decisions.md`, "Worlds that remember" and "After the Stage 6 playtest".)
19. **Three log lines are worded differently.** After `No action taken.` the prototype has a second sentence about the archive, and it shows the income and the rise from low stability always with one decimal. Now the second sentence is gone, and a whole number has no `.0`. (`hub/roadmap.md`, Stage 6b.)
20. **Two records for the galactic map**, `struck_worlds` and the `read_distance` of each known world (R2, R5). The prototype has no map. They change nothing in how a run plays. (`hub/decisions.md`, "The galactic map".)
21. **The traces of strikes**, `sector_traces` (R2, R5). The prototype has neither sectors nor traces, and there a strike never costs more for the strikes before it. The order of the turn and the endings are the same. (`hub/decisions.md`, "Rules for sectors".)
22. **A run starts with 8 threats, not 10**, and leaving a harmless civilization alone makes no roll (R2, R4). The limit above which a civilization is a threat is 85, not 60. (`hub/decisions.md`, "Who is a threat".)
23. **A strike on a harmless civilization may be seen.** A hit adds a latent threat with a chance of 0.5, by one roll after the salvage, unless the target is suppressed. The prototype makes no such roll and takes internal stability instead. (`hub/decisions.md`, "A strike that is seen".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should destroying the last threat, or reaching 100 detection with a strike, end the game at once?** Default: no; it is judged after the next turn's processing, as in the prototype. The player sees a new signal appear behind the game-over message, and possibly a Hunter's warning just before a victory.
2. **Should victory win when the last threat falls and detection reaches 100 together?** Default: yes, as in the prototype.
3. **Do resources play a part in the endings?** Answered by `hub/decisions.md`, "The oddities, settled": no.
4. **Should income be logged on every turn?** Default: no; turns 1, 2 and every tenth, as in the prototype.
5. **Should New Game be possible in the middle of a run?** Default: the rules allow it. The prototype offers it only on the title screen and after an ending.
6. **What should the button be called?** The prototype says "New Mission"; the roadmap says "New Game". Default: "New Game". `main_screen.md` settles it.
7. **Is the policy of the balance check the one the owner wants to see?** Answered by `hub/decisions.md`, "One resource": the fixed policy stays, and a second, sensible policy is played beside it, so that each stage shows how a player who uses the systems fares (R10).
8. **Should Decode Ghost Signal be able to take back a victory (R5, edge case 13)?** If it completes on the turn after the last threat was destroyed, the run is not won, and may even end in a defeat on that turn. Default: yes; it follows from the order of the turn. The player can avoid it by not queueing the project so late. The alternative is to judge the last threat before research advances.
9. **Is 300 turns the right limit for the sensible policy?** Default: yes. With the decay of Stage 3 the longest of 100,000 games had 118 turns, and with drafts of Stage 6, Stage 6b and Stage 8 the longest of 20,000 had 104. With a draft of Stage 8b it had 167. R10 shows from the stability alone that a game beyond 300 is out of reach. If a later change slows the decay or raises stability, look at the limit again.
10. **Should a wrong answer end the game at once when a strike does not?** Default: yes, as in the prototype. A first miss that brings detection to 100 leaves the player the failed-strike choice, and an emergency collapse can still win the run, while a wrong answer that does so ends the run on the spot. (The Quantum Spy was part of this question until Stage 4b. It no longer raises detection.)
11. **Should the turn on which a decoy is spent be free of a new Hunter?** Default: no; the arrival roll is made as on any turn, so with detection at 55 or more another Hunter follows at once one time in five.
12. **Which amount does the broadcasting line name when detection reaches its limit?** Default: the full amount, the number of broadcasting worlds times 1, as the line for low stability does. At detection 99.5 one world logs an increase of 1 although only 0.5 is left. The run ends on that turn in any case, unless it is won.
13. **Should a world that a Hunter replaces on its return stay due?** Default: no. The return counts as in Stage 6: its line is in the log and the stage it showed is noted, so it comes back only when it has grown again, or at 0.20 once it is advanced. The player never had the chance to act on it. The alternative is to note the stage only if the world is still on the scope when the turn is complete.
14. **Should trace detection that reaches 100 end the game at once?** Default: no. It is part of the strike and is judged like the rest of it, after the next turn's processing (question 1), so the last threat still wins the run.
15. **Should the emergency teleport shake off the traces?** Default: no. They stay in the sectors they were made in, and the post's flight does not cool the sky. The alternative, clearing the list, would give the teleport a second use.
16. **Should faded traces be dropped from the state?** Default: no; the list keeps them, which is simplest and lets a test or a later stage see where the run has struck. A run has a few dozen at most.
17. **Should the replay also hold games of a second policy**, one that uses reconnaissance, research and internal security? Default: no; the policy stays as it was, also in Stage 8b. So the replay does not notice a change in those rules, nor whether a strike on a suppressed target stays unseen; their own tests and T109 do, and the sensible and the careful policy of T36 use two of them.
18. **Should the policy of the replay spare harmless civilizations on purpose?** It reads the hidden truth, so it could. Default: no. It leaves one alone often enough when it is poor for one of the six games to show it, and it goes on striking harmless ones, which the recording should guard too, since Stage 8b more than before. The price is that a single game holds both rows 11 and 12: seed 4494 on the draft of Stage 8b. T107 tests the rolls themselves for every kind of signal.
19. **Should a policy of the balance check spare what looks harmless?** Answered by `hub/decisions.md`, "A strike that is seen": yes. The careful policy is played beside the other two, which stay for comparison (R10).
20. **What should the turn limit of the careful policy be?** The roadmap names none. Default: 300, that of the sensible policy, as the same argument holds for both (R10).
21. **Should the careful policy hold the measured range at 100, the largest true distance?** Default: no; it takes the measured range with only the lower end held, at 1. No choice depends on it with the present numbers: beyond 100 a civilization with both blue shift and broadcast stays above the limit, and every other stays below.
