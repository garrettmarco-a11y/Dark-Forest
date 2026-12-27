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
decays under the secret police.

Owned by other specs, and only given their place in the order here:

- `signals.md`: generating a signal, and the technosignature estimate.
- `archive.md`: the archive, and taking no action.
- `weapons.md`: strikes and the failed-strike choice.
- `reconnaissance.md`: the Stealth Probe, the Quantum Spy and their intel, and when a target is suppressed.
- `research_and_upgrades.md`: paying for research, the queue, owning upgrades, hidden projects.
- `internal_security.md`: internal stability, the detection penalty, scramblers, secret police, retrieval teams, decoys, the emergency teleport.
- `hunters.md`: arrival, countdown and end of a Hunter, and the decoy it takes.
- `anomalies.md`: ghost signal, spy probe, tomb world and their choices.
- `analyzer.md`: the frequency analyzer: its spectrum, answers, rewards, refusals and log lines.
- `scope.md`: the animated scope. It has no state in the rules.
- `main_screen.md`: layout, buttons, the game-over message.

## What the player sees and does

The player presses New Game. Turn 1 starts by itself: a signal is on the scope,
the first income has arrived, and the log has its first line:

```
Turn 1: Income: +7.0 res.
```

The player may queue research, use internal security, use reconnaissance and
answer on the frequency analyzer, all without ending the turn. Taking no action, a
strike, or a choice about a failed strike or an anomaly ends it, and the next
signal follows at once. A wrong answer on the analyzer raises detection by 10, and
ends the game on the spot if that brings it to 100.

If a Hunter's time runs out and the player owns a decoy, the Hunter takes the decoy
and is gone, and the turn brings the next signal as usual. Without a decoy the run
ends as Detected.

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
- **"Suppressed"** is said of a signal on which a Quantum Spy has succeeded, unless it is a Hunter or a hive mind (`reconnaissance.md`). A strike on it makes no detection roll and adds no detection when it hits (`weapons.md`).
- "Owned" is the state of an upgrade the player has. It is owned from the moment its research is complete; nothing more is paid or done. (`hub/decisions.md`, "One resource")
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
| Threats remaining | `threats_remaining` | 10 | | here |
| Universe stability | `universe_stability` | 100 | | here |
| Signal on the scope | `current_civ` | none | a signal or an anomaly | `signals.md` |
| Estimate | `current_tech_estimate` | none | the signal's | `signals.md` |
| Anomaly waiting for a choice | `active_event` | none | the anomaly, if one came | `anomalies.md` |
| Archive | `catalogued` | empty | | `archive.md` |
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

All of it can be read at any time, also after an ending. Reading makes no roll
and changes nothing.

### R3. New Game

(Source: `start_new_game`, `_init_game_state`; `hub/decisions.md`, "Special
projects are per game".)

1. Every row of R2 goes back to its "Start" value, whatever the state was. Nothing carries over: not the archive, revealed projects, a pending failed-strike choice, a waiting anomaly, intel, a Hunter, decoys, a used teleport or the log. `analyzer_attempts_left` is 2 and `analyzer_verified` is false again.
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
3. **The signal is chosen.** The first case that applies:
   - *A Hunter is active:* its countdown falls by 1.
     - If it is still above 0, or the player has no decoy, the Hunter is put on the scope. No roll is made.
     - If it is now 0 or less and the player has a decoy, then before anything is drawn: one decoy is spent, the Hunter is gone (none active, no Hunter kept, 0 turns remaining), and `A decoy was destroyed, saving you from the Hunter's attack!` is logged. This makes no roll and does not change detection. Step 3 then goes on with the next two cases, as with no Hunter active. (`hub/decisions.md`, "The oddities, settled")
   - *Chance 0.12 (`SPECIAL_EVENT_CHANCE`):* an anomaly. Which one, and its fields, are in `anomalies.md`. It is on the scope and its choice is waiting. Message: `Anomalous signal detected: {anomaly name}`
   - *Otherwise:* an ordinary signal is generated (`signals.md`).
4. **The technosignature estimate** is made for the signal from step 3 (`signals.md`).
5. **Income:** +7.0 resources, on every turn without exception.
6. **The income message**, only if the turn number is 1 or 2, or a multiple of 10: `Income: +7.0 res.`
7. **Research** progresses, and may complete (`research_and_upgrades.md`). An upgrade that completes is owned from this step on. If it is Decode Ghost Signal, threats remaining rise by 1 in this step.
8. **Hunter out of time:** if a Hunter is active with 0 turns or fewer remaining, detection becomes 100 and it is no longer active (`hunters.md`). The player then has no decoy, as step 3 would have spent it. Step 12 ends the game.
9. **Hunter arrival:** if no Hunter is active and detection is 55 or more, a Hunter may arrive and replace the signal on the scope (`hunters.md`). The estimate is not made again.
10. **Stability penalty:** low internal stability raises detection (`internal_security.md`). It uses the stability as it is now, before step 11.
11. **Stability decay**, only if the turn number is above 1: internal stability falls by one roll, to not less than 0. Without the secret police it is `rng.randi_range(1, 3)`; with them it is `rng.randi_range(0, 1)` (`SECRET_POLICE_DECAY_MIN`, `SECRET_POLICE_DECAY_MAX`; `internal_security.md`). (`hub/decisions.md`, "The oddities, settled")
12. **The ending check** (R6).

Then the player acts, or the game is over.

`hunters.md` R2 lists the same order with fewer, differently numbered steps. The
two agree.

What follows from the order:

- **Turn 1 is a full turn.** It brings income and its message. The penalty is 0 as stability starts at 80, there is no decay, and no Hunter can come as detection is 0.
- Decay starts on turn 2, with or without the secret police. Without them the first penalty comes on turn 3, unless something else has lowered stability. With them from turn 1, stability is 100 and falls by at most 1 a turn, so by decay alone no penalty comes before turn 23.
- **A decoy works in step 3, not in step 8.** So the turn on which it is spent is an ordinary one: a new signal or an anomaly, with an estimate of its own, is on the scope, and the player acts on it.
- **Another Hunter can arrive on that same turn**, in step 9, as none is active any more: with chance 0.2 if detection is 55 or more. It has a full countdown and takes no decoy on this turn.
- A decoy built while the countdown shows 1 is in time: step 3 of the next turn spends it.
- Resources play no part in the ending check (R6).
- **Research advances in step 7, and by a right answer on the analyzer**, which takes one turn off the project in progress (`analyzer.md`, `research_and_upgrades.md`). So an upgrade can become owned in the middle of a turn, in one way only: a right answer when its project had one turn left. It works from then on, for the signal on the scope too.
- **No upgrade becomes owned while a failed-strike choice is pending**, unless the emergency teleport starts a turn. The analyzer is closed while the choice is pending.
- Step 7 comes before the ending check. So Decode Ghost Signal can add a threat after the last one was destroyed and before that is judged (R5).
- Whatever brings a turn, the turn is the same: there is no smaller turn after a teleport or an anomaly.
- **A pending failed-strike choice is not cleared by a turn.** Only the emergency teleport can start a turn with one pending; it then applies to the new signal (`weapons.md`, edge case 16).

The rolls of one turn, in order:

| # | Rolls | Made only if |
|---|---|---|
| 1 | the anomaly chance | no Hunter was active at step 3, or a decoy has just been spent on it |
| 2 | the anomaly's kind and fields, or an ordinary signal's fields | as 1 |
| 3 | the estimate | an ordinary signal was generated |
| 4 | the Hunter arrival chance | no Hunter is active and detection is 55 or more at step 9 |
| 5 | the Hunter's fields | the Hunter arrives |
| 6 | the decay: `randi_range(1, 3)`, or `randi_range(0, 1)` with the secret police | the turn number is above 1 |

Clearing the intel and the suppression and resetting the analyzer in step 2 make no
roll, and neither does anything the analyzer does later in the turn (R9). Spending a
decoy makes none either.

So a turn with a Hunter that is not out of time makes one roll, the decay, with or
without the secret police. A turn on which a decoy is spent makes the same rolls as
a turn with no Hunter active. A turn on which a Hunter runs out of time and there is
no decoy makes roll 4, as detection is then 100, roll 5 if that brings another
Hunter, and roll 6.

The lines a turn can log, in order. All carry the new turn's number:

| Step | Line | Words in |
|---|---|---|
| 3 | the decoy, if one is spent | `hunters.md` |
| 3 | the anomaly | `anomalies.md` |
| 6 | the income | here |
| 7 | research complete | `research_and_upgrades.md` |
| 7 | the Nemesis line, straight after "research complete", if the upgrade is Decode Ghost Signal | `research_and_upgrades.md` |
| 8 | the Hunter's success, only if there was no decoy | `hunters.md` |
| 9 | the Hunter's warning | `hunters.md` |
| 10 | the detection rise | `internal_security.md` |
| 12 | the ending | R6 |

The decay of step 11 logs nothing.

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

An action must be resolvable without the next turn starting, so that its effects
can be tested alone. `weapons.md` R13 suggests that it reports `PLAYER_ACTS`,
`CHOICE_PENDING`, `NEXT_TURN` or `GAME_OVER`, and that the turn code acts on it.
Use this for every action in the table. An answer on the analyzer reports
`PLAYER_ACTS`, or `GAME_OVER` if its check ended the game, and never `NEXT_TURN`.

**The rolls of an action** are in its own spec. One thing concerns every strike, the
emergency collapse included: **on a suppressed target it makes no detection roll**,
whether it hits or misses, just as on a powerful target. Its other rolls are the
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
stability to 0 or below. The game is not over at
that moment. With the strike on turn N:

1. Turn N+1 starts and goes through all of R4: a new signal or anomaly, its message, income, research, which may complete, a possible Hunter, the penalty, the decay.
2. Only then, at step 12, is the state judged. The ending belongs to turn N+1: that is the turn number shown and the one on the last log line.
3. If that ends the game, the new signal stays on the scope and can never be acted on.

The turn's processing can take the result back in one case only:

- **Threats remaining, by Decode Ghost Signal.** If its research completes in step 7 of turn N+1, threats remaining rise by 1 before the check in step 12. **A run whose last threat was destroyed on turn N is then not won on turn N+1:** threats remaining are 1, and the run goes on until that threat is destroyed too, or another ending comes. If another condition of R6 holds on that turn, such as detection at 100, the ending is that defeat. Without the project the same run would have been a victory. (See Open question 8.)

Nothing else in it lowers detection or raises universe stability or threats
remaining. The turn can add to the result, though: if a strike brings universe
stability to 0 and the penalty then brings detection to 100, the ending is
Detected (R6).

**Detection at 100 without an ending.** Three things a player does can bring
detection to 100 and make no check themselves:

- **a strike that hits**, an emergency collapse included, on a target that is not suppressed;
- **a spy probe attacked** (the anomaly);
- **a first miss** against a threat, suppressed or not, which adds 20.

The first two start the next turn within the same call, and its step 12 judges the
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
then from the strike itself, if the target was not suppressed, from a first miss
before an emergency collapse that hits, or from the penalty of the new turn.
Reconnaissance is never the cause.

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
- The interface shows an entry as `Turn {turn}: {message}`.

The amount in the income message has one decimal place: `7.0`. Format it that way
explicitly.

The prototype's look, for the interface only:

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

(Source: `hub/roadmap.md`, Stage 1 and Stage 1b acceptance; `hub/decisions.md`,
"One resource", for the sensible policy.)

A headless test plays 200 games with each of the two policies below, the fixed one
and the sensible one, and prints how they ended. **It asserts only that every game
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

**The limits.** A game counts as **not ended** if the turn number passes the
policy's limit, or if the game refuses an action the policy chose. Either fails
the test, which names the policy and the seed.

| Policy | Limit, in turns |
|---|---|
| fixed | 100 |
| sensible | 300 |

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

**Why the sensible policy ends before 300.** The proof above does not hold for it:
it establishes the secret police on turn 1, having 857, which brings stability to
100, and from turn 2 on each decay is only 0 or 1. A decay can be 0 any number of
times, so no turn is certain to be the last. But a long game becomes very unlikely,
because detection never falls and playing on raises it:

- About 3 in 10 ordinary signals are ones it strikes. The steps always leave at least 200, and a strike costs at most 120 (distance 100, no upgrades), so they never cost it a strike. When it is too poor for one, the income pays for it within 18 turns.
- At least 37% of the hits on such a signal raise detection. Even with Precision, Silent and Improved Cloaking owned the rise is at least 4, or 13 for a powerful target. A miss raises it by at least 12 if the policy then waits it out.
- From 55 on, a Hunter comes with chance 0.2 on every turn without one. Hitting it adds 13 or more, and leaving it for 10 turns ends the game, as the policy builds no decoys.
- Each hit on a threat also brings victory closer, and an ignored spy probe can end the game on any turn.
- **Stability runs down.** It falls by 1 every second turn on average, and by 5 more for each hit on a harmless civilization, and nothing raises it again. Even with all three scrambler levels the penalty begins below 50 and grows from there. So even without strikes and Hunters nearly every game would be over well before turn 300 (edge case 12).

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
makes long games rarer. Beyond turn 80, each further 20 turns leave fewer than a
tenth of the games. So 300, more than twice the longest game seen, is out of reach in
practice and leaves room for later changes of the numbers. It cannot be 100: some
games are longer. A game that does pass 300 points to a fault, such as detection that
no longer rises. The policy cannot stall within a turn either: at most three steps
and two actions.

**What to record**, printed as one block for each policy, the fixed one first:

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

**The results to compare with**, for the seeds above:

| Policy | Mission Complete | Detected | The other three endings | Not ended | Average | Lowest | Highest |
|---|---|---|---|---|---|---|---|
| fixed | 5 | 195 | 0 each | 0 | 22.5 | 1 | 41 |
| sensible, with the decay of R4 | 77 | 123 | 0 each | 0 | 35.6 | 1 | 79 |

- **The fixed policy's row is the same as before Stage 3.** It never establishes the secret police, so the new decay does not reach it.
- **The sensible policy's row is new in Stage 3**, because that policy establishes the secret police. Stage 2 and Stage 2b left the old row as it was: 90 won, 110 detected, average 39.5, lowest 1, highest 98. The new one was measured as described under "How the number was found".
- **Stage 4b changes neither row.** Neither policy uses reconnaissance, so the Quantum Spy's price and detection do not reach them and no target of theirs is ever suppressed.
- **The decoy and the dropped ending change neither row.** Neither policy builds a decoy, and no game ended for want of resources. The dropped ending only takes one line out of each block.

The test does not assert these results, as later stages may change the balance.
Whoever builds or reviews a Stage 3 code order compares the printed blocks with this
table; a difference is a fault. The one exception is an order built before the decay
has changed: it still prints the old row for the sensible policy.

For orientation only: the fixed policy on the prototype itself, 20,000 games, gave
98.5% Detected and 1.5% Mission Complete, 23.3 turns on average and 50 at most.
For the sensible policy, `hub/decisions.md` gives 40.7% of games won over 600 games
with the new decay, and 46.5% before it; the measurement above gave 42.9% over the
100,000 games of its last row. First Contact and A New Path cannot happen as both policies ignore every
anomaly. The Godot build should come out near this, but these are not targets and no
test compares them.

## Numbers

All belong in `scripts/sim/balance.gd`, except the last table.

### Index of `GameConstants`

The 25 entries that stay of the 30 in the prototype's `GameConstants`, with their
values. The other five belong to the prototype's research economy and are dropped
(`hub/decisions.md`, "One resource"). Each entry keeps its name. "Spec" is the file that gives the rule; where several use a constant,
the first is the main one. A pair is the lowest and highest value of a roll, both
included.

| Name | Value | Spec | Used by the rules |
|---|---|---|---|
| `INITIAL_RESOURCES` | 850.0 | `turn_and_endings.md` | yes |
| `RESOURCES_PER_TURN` | 7.0 | `turn_and_endings.md` | yes |
| `INITIAL_THREATS` | 10 | `turn_and_endings.md` | yes |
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
| `SPARE_CIV_THREAT_CHANCE` | 0.45 | `archive.md` | yes |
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
the numbers of the penalty (`internal_security.md`); and the 1 decoy a Hunter takes
(`hunters.md`). There is no constant for a lower limit of resources.

### Numbers of the balance check

New; not from the prototype. They belong in the test, not in `balance.gd`.

| Proposed name | Value |
|---|---|
| `BALANCE_GAMES` | 200 |
| `BALANCE_FIRST_SEED` | 1 |
| `BALANCE_TURN_LIMIT` | 100 (the fixed policy) |
| `SENSIBLE_TURN_LIMIT` | 300 |
| `SENSIBLE_RESERVE` | 200 (left in hand after each payment of the three steps) |
| `SENSIBLE_STABILITY` | 80 (scramblers are raised below this, not at it) |
| `SENSIBLE_UPGRADES` | the list of seven in R10 |

## Edge cases

1. **A run can end on turn 1.** If turn 1 brings a spy probe and the player ignores it, it may broadcast the location, and the direct check ends the game.
2. **The last threat and full detection together** are a victory (R6). The last threat can be destroyed even with detection already at 100, by an emergency collapse after a first miss, since a first miss does not check for an ending. That is the only way: a Quantum Spy does not raise detection, and a wrong answer on the analyzer does check, so it leaves no such chance.
3. **A decoy's line, a Hunter's warning, an anomaly's line or a research line just before an ending.** Steps 3 to 11 run in full before the check, so a turn that ends the game can log any of them first.
4. **Two checks close together.** After Wait It Out or a missed emergency collapse that does not end the game, the next turn starts and makes its own check. The penalty in that turn can still end the game, on turn N+1.
5. **Detection just below 100**, such as 99.95, is not an ending, though a screen that shows no fraction or rounds it may suggest otherwise. Detection has a fraction because the penalty has one.
6. **Threats remaining has no upper limit** and can pass 10.
7. **Universe stability can be below 0.** Any value at or below 0 is the same ending.
8. **A pending choice when a turn ends the game** (after a teleport, R4): it is cleared, and no choice is offered.
9. **An anomaly on the scope when the turn itself ends the game.** It stays on the scope and its choices are refused.
10. **Research that completes on the ending turn** is owned and logged like any other. Its completion comes before the check, but only Decode Ghost Signal can change the result (edge case 13).
11. **The disaster of the tomb world** lowers internal stability by 50 and then starts a turn, so the higher penalty applies at once, in that turn's step 10.
12. **There is no limit on the number of turns, but no run lasts for ever.** The secret police slow the decay and do not stop it. They can be established only once, and nothing else raises stability, so it falls towards 0. Below 80, or below 50 with all three scrambler levels, each turn then raises detection, by up to 4.0 a turn, or 2.5 with the scramblers, once stability is 0; and nothing lowers detection. A player who does nothing but wait, with the police established on turn 1 and no Hunter or anomaly in the way, is Detected around turn 130 without scramblers and around turn 190 with all three levels. These are averages from a simulation of the stability step alone; the decay is a roll, so there is no last turn that can be named. In a real run Hunters come from detection 55 on, and it ends sooner.
13. **Decode Ghost Signal completes on the turn after the last threat was destroyed.** Threats remaining go from 0 to 1 in step 7, so step 12 finds no victory and the run goes on. With detection at 100, or universe stability at 0 or below, that turn ends in the defeat instead. If the project completes one turn later or more, the run has already been won.
14. **A right answer at detection 100.** Play no longer brings this about: detection is at 100 only while a failed-strike choice is pending, and then the analyzer is closed. If a test sets it, no check is made, so the game goes on and the project gains its turn. Unless the player destroys the last threat with this turn's action, the run ends as Detected on the next turn.
15. **A right answer just before the last strike.** If it takes Decode Ghost Signal from two turns left to one, the project completes in step 7 of the next turn, and edge case 13 applies: without the answer the run would have been won. If it finishes the project, the threat is added before the strike (R5).
16. **A game ended by a wrong answer** keeps the signal on the scope and the attempts left as they are after that answer: 1 or 0. `analyzer_verified` stays false.
17. **A decoy spent and a new Hunter on the same turn.** With detection at 55 or more the arrival roll of step 9 is made as usual. The lines are the decoy's, then the anomaly's if there is one, then the warning. A second decoy is not spent on this turn: the new Hunter has its full countdown.
18. **A decoy spent on a turn that ends the game.** Detection may be 100 already, the penalty of step 10 may bring it there, or universe stability may be 0 or below. The decoy is spent all the same and the game ends at step 12. A decoy answers the Hunter and nothing else: it does not lower detection.
19. **Several decoys.** One Hunter takes one. The others stay for later Hunters.
20. **Stability at 0 with the secret police.** The roll of step 11 is still made and changes nothing.
21. **A strike on a suppressed target with detection near 100.** A hit adds nothing, so a powerful target struck at 95 leaves 95, and the next turn does not end the run for it. A miss against a threat still adds 20 and brings detection to 100.
22. **The same Hunter stays on the scope for the next turn, or an anomaly comes.** Step 2 has cleared the spy's state all the same. The suppression never outlasts the turn, whatever is on the scope next.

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
detection 0, threats remaining 10, resources 850, universe stability 100, internal
stability 100 with the secret police active, no research, no Hunter,
`analyzer_attempts_left` 2, `analyzer_verified` false. "A right answer" is the
signal's own type id, "a wrong answer" the id of another of the analyzer's answers.
There are no decoys unless a test gives some.

With the secret police active, each turn started from turn 2 on makes one roll for
the decay and lowers stability by 0 or 1. From 100 that brings no penalty for the
first 20 such turns, so where a test starts fewer, detection is not touched by it.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R3 | A new game object and New Game, for seeds 1 to 50 | Turn 1; the "Turn 1" column of R2 each time, with resources 857.0, no upgrade owned, internal stability 80, `analyzer_attempts_left` 2, `analyzer_verified` false; a signal on the scope; not over; the line `Income: +7.0 res.` in the log |
| T2 | R3 | Make every row of R2 differ from its start value, by setting it: archive, revealed project, pending choice, waiting anomaly, intel for both weapons, `analyzer_attempts_left` 0, `analyzer_verified` true, Hunter, all research and upgrade state, all internal security state, log. Seed 7, New Game. Beside it, a new game object with seed 7 and New Game. | The two snapshots are equal, `analyzer_attempts_left` 2 and `analyzer_verified` false in both |
| T3 | R3 | As T2, starting from a game that has ended, for a victory and a defeat | Equal; not over; ending none, title and body `""`, victory false; actions are accepted again |
| T4 | R3 | New Game twice on one object with a generator seeded once with 1 | `rng.state` before the second New Game is what the first left, not the state after seeding; the two first signals differ in at least one field (choose another seed if they do not) |
| T5 | R4 | By result: an anomaly and a Hunter on one turn. Turn 9, detection 99, internal stability 40, no secret police, an upgrade other than Decode Ghost Signal in progress with progress 2. Start the turn. | Turn 10. The log lines, in this order, all of turn 10: anomaly, income, research complete, Hunter warning, low stability +2.0, `DISASTER! ...`. Internal stability 37 to 39. |
| T6 | R4 | As T5 with a Hunter active, 1 turn remaining, no decoys, detection 60; by result: no second Hunter | Lines: income, research complete, `FAILURE! The Hunter tracked you down!`, low stability, `DISASTER! ...`. No anomaly line and no decoy line. Internal stability 37 to 39. |
| T7 | R4 | Any seed: internal stability 80, no secret police; start turn 13, then turn 14 | Detection 0 and stability 77 to 79 after turn 13: the penalty came before the decay. After turn 14, detection is (80 − the stability after turn 13) / 20. |
| T8 | R4 | New Game with seeds 1 to 50, then start turn 2 directly | Internal stability 80 on turn 1 each time; 77 to 79 on turn 2; detection 0 on both |
| T9 | R4 | Any seed: start turns 1 to 30, threats remaining 10, detection set to 0 before each | The income line on turns 1, 2, 10, 20 and 30 only, word for word with one decimal. Income on all 30: resources 850 + 210. Other lines are not looked at: from turn 23 on the decay may have brought stability below 80. |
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
| T33 | R9 | Two game objects, each with its own generator seeded 42; play the fixed policy of R10 on both, then the same with the sensible policy. On the second, read the whole state several times between actions. | Snapshots equal after every action, to the end. With seeds 1 to 10, not all ten final logs are the same. |
| T34 | R1, R5 | Any seed: take no action | When the call returns, the turn number is 13 and a new signal is on the scope; no frame is awaited |
| T35 | R4, R6 | **A full run with no scene.** Seed 1, New Game, the fixed policy of R10 until the game is over; then the same with the sensible policy; `current_scene` of the scene tree is null throughout | Starts on turn 1 with a signal; the turn number never falls and rises by 0 or 1 with each action; the game ends; the ending is one of the five; the last log line is that ending's; no turn above the policy's limit |
| T36 | R10 | **The balance check**, as written in R10, with both policies | Every game ends within its policy's limit and no action is refused. Both blocks are printed, the fixed policy's first. Nothing else is asserted. |
| T37 | Numbers | None needed: read all 25 constants of the index and the inline numbers | Equal to the tables, both ends of each pair; `balance.gd` has no constant that no spec lists |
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
| T60 | R10 | During T36, look at both fields after every action | `analyzer_attempts_left` 2 and `analyzer_verified` false every time, for both policies |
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
7. **The log is a list of plain values** instead of HTML in a text box, with the same words. (`hub/decisions.md`, "Rules never return markup".)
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
9. **Is 300 turns the right limit for the sensible policy?** Default: yes. It is a safeguard found by simulation and not a proof (R10); with the decay of Stage 3 the longest of 100,000 games had 118 turns. If a later change makes games longer, raise it.
10. **Should a wrong answer end the game at once when a strike does not?** Default: yes, as in the prototype. A first miss that brings detection to 100 leaves the player the failed-strike choice, and an emergency collapse can still win the run, while a wrong answer that does so ends the run on the spot. (The Quantum Spy was part of this question until Stage 4b. It no longer raises detection.)
11. **Should the turn on which a decoy is spent be free of a new Hunter?** Default: no; the arrival roll is made as on any turn, so with detection at 55 or more another Hunter follows at once one time in five.
