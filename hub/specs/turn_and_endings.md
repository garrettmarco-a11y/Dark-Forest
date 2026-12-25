# The turn and the endings

What a run starts with, what New Game resets, the order in which a turn happens,
which actions end a turn, the event log, and the six ways a run ends. It also
holds the index of every constant in the prototype's `GameConstants`, and the
balance check.

Written from `reference/darkforest.py`; "Source" lines name the function each
rule was read from. `hub/decisions.md` overrides the prototype.

Owned by other specs, and only given their place in the order here:

- `signals.md`: generating a signal, and the technosignature estimate.
- `archive.md`: the archive, and taking no action.
- `weapons.md`: strikes and the failed-strike choice.
- `reconnaissance.md`: the Stealth Probe, the Quantum Spy and their intel.
- `research_and_upgrades.md`: research, buying upgrades, hidden projects.
- `internal_security.md`: internal stability, the detection penalty, scramblers, secret police, retrieval teams, decoys, the emergency teleport.
- `hunters.md`: arrival, countdown and end of a Hunter.
- `anomalies.md`: ghost signal, spy probe, tomb world and their choices.
- `main_screen.md`: layout, buttons, the game-over message.

## What the player sees and does

The player presses New Game. Turn 1 starts by itself: a signal is on the scope,
the first income has arrived, and the log has its first line:

```
Turn 1: Income: +7.0 res, +0.5 RP, +8.0 UP.
```

The player may research, buy, use internal security and use reconnaissance, all
without ending the turn. Taking no action, a strike, or a choice about a failed
strike or an anomaly ends it, and the next signal follows at once.

A run goes on until one of six endings. The player then sees a title and a short
text, and the log gets one last line. Nothing more can be done until New Game:

| Title | |
|---|---|
| Mission Complete | victory |
| First Contact | victory |
| A New Path | victory |
| Detected | defeat |
| Resources Exhausted | defeat |
| Universe Collapse | defeat |

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below). "Chance p" is one call, `rng.randf() < p`.
- Rules return plain values and plain text, never markup.
- **No timers.** Everything an action causes, the next turn included, has happened when the call returns. (`hub/decisions.md`)
- "Start the next turn" means R4, all of it, unless the game is over.
- "The signal" is the one on the scope (`current_civ` in the prototype).
- Resources, RP, UP and detection are floating-point. The turn number, threats remaining, universe stability and internal stability are integers.

### R2. The state of a run

(Source: `GameConstants`, `GameState.__init__`, `Technology.__init__`,
`ResearchSystem.__init__`, `DefenseSystems.__init__`, `_init_game_state`.)

This is the whole state. "Start" is the value before turn 1; "Turn 1" is what the
player first sees, where it differs.

| State | Prototype name | Start | Turn 1 | Rules in |
|---|---|---|---|---|
| Turn number | `turns` | 0 | 1 | here |
| Resources | `resources` | 850.0 | 857.0 | here |
| Upgrade points | `upgrade_points` | 30.0 | 38.0 | `research_and_upgrades.md` |
| Research points | `available_points` | 5.0 | 5.5 | `research_and_upgrades.md` |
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
| Reconnaissance state, for each of two weapons (this is the intel too) | new | `UNUSED` | | `reconnaissance.md` |
| Hunter active | `hunter_active` | false | | `hunters.md` |
| The Hunter | `hunter_civ` | none | | `hunters.md` |
| Hunter turns remaining | `hunter_turns_remaining` | 0 | | `hunters.md` |
| Research in progress | `current_research` | none | | `research_and_upgrades.md` |
| Its progress | `research_progress` | 0 | | `research_and_upgrades.md` |
| Research queue | `research_queue` | empty | | `research_and_upgrades.md` |
| Unlocked upgrades | `unlocked_for_purchase` | empty | | `research_and_upgrades.md` |
| Bought upgrades | `purchased_upgrades` | none (each group's "Basic" counts as bought) | | `research_and_upgrades.md` |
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

The prototype's `decipher_attempts_remaining`, `decipher_solved` and
`decipher_reveals` belong to the frequency analyzer (Stage 2) and are left out.

All of it can be read at any time, also after an ending. Reading makes no roll
and changes nothing.

### R3. New Game

(Source: `start_new_game`, `_init_game_state`; `hub/decisions.md`, "Special
projects are per game".)

1. Every row of R2 goes back to its "Start" value, whatever the state was. Nothing carries over: not the archive, revealed projects, a pending failed-strike choice, a waiting anomaly, intel, a Hunter, decoys, a used teleport or the log.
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
2. **Clearing.** An anomaly left from the last turn is dropped, and its choice with it. Both reconnaissance states go back to `UNUSED`, which removes the intel (`hub/decisions.md`, "Intel is cleared when the next signal arrives").
3. **The signal is chosen.** The first case that applies:
   - *A Hunter is active:* it is put on the scope and its countdown falls by 1. No roll is made.
   - *Chance 0.12 (`SPECIAL_EVENT_CHANCE`):* an anomaly. Which one, and its fields, are in `anomalies.md`. It is on the scope and its choice is waiting. Message: `Anomalous signal detected: {anomaly name}`
   - *Otherwise:* an ordinary signal is generated (`signals.md`).
4. **The technosignature estimate** is made for the signal from step 3 (`signals.md`).
5. **Income:** +7.0 resources, +0.5 RP, +8.0 UP, on every turn without exception.
6. **The income message**, only if the turn number is 1 or 2, or a multiple of 10: `Income: +7.0 res, +0.5 RP, +8.0 UP.`
7. **Research** progresses, and may complete (`research_and_upgrades.md`).
8. **Hunter out of time:** if a Hunter is active with 0 turns or fewer remaining, detection becomes 100 and it is no longer active (`hunters.md`).
9. **Hunter arrival:** if no Hunter is active and detection is 55 or more, a Hunter may arrive and replace the signal on the scope (`hunters.md`). The estimate is not made again.
10. **Stability penalty:** low internal stability raises detection (`internal_security.md`). It uses the stability as it is now, before step 11.
11. **Stability decay**, only if the secret police are not active and the turn number is above 1: internal stability falls by a roll of 1 to 3 (`internal_security.md`).
12. **The ending check** (R6).

Then the player acts, or the game is over.

`hunters.md` R2 lists the same order with fewer, differently numbered steps. The
two agree.

What follows from the order:

- **Turn 1 is a full turn.** It brings income and its message. The penalty is 0 as stability starts at 80, there is no decay, and no Hunter can come as detection is 0.
- Decay starts on turn 2, so the first penalty comes on turn 3, unless something else has lowered stability.
- Income arrives before the ending check. So a new turn saves resources that are below zero by 7 or less (R6).
- Whatever brings a turn, the turn is the same: there is no smaller turn after a teleport or an anomaly.
- **A pending failed-strike choice is not cleared by a turn.** Only the emergency teleport can start a turn with one pending; it then applies to the new signal (`weapons.md`, edge case 16).

The rolls of one turn, in order:

| # | Rolls | Made only if |
|---|---|---|
| 1 | the anomaly chance | no Hunter was active at step 3 |
| 2 | the anomaly's kind and fields, or an ordinary signal's fields | as 1 |
| 3 | the estimate | an ordinary signal was generated |
| 4 | the Hunter arrival chance | no Hunter is active and detection is 55 or more at step 9 |
| 5 | the Hunter's fields | the Hunter arrives |
| 6 | the decay | no secret police, and the turn number is above 1 |

So a turn with a Hunter that is not out of time makes one roll, the decay, or none
with the secret police active.

The lines a turn can log, in order. All carry the new turn's number:

| Step | Line | Words in |
|---|---|---|
| 3 | the anomaly | `anomalies.md` |
| 6 | the income | here |
| 7 | research complete | `research_and_upgrades.md` |
| 8 | the Hunter's success | `hunters.md` |
| 9 | the Hunter's warning | `hunters.md` |
| 10 | the detection rise | `internal_security.md` |
| 12 | the ending | R6 |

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
| Strike that hits, a Hunter and a decoy included | yes | no |
| Strike that misses | no; the choice is pending | no |
| Emergency collapse, not affordable | no; still pending | no |
| Emergency collapse that hits | yes | no |
| Emergency collapse that misses | yes, unless the check ended the game | **yes** |
| Wait It Out | yes, unless the check ended the game | **yes** |
| Stealth Probe or Quantum Spy, any result | **no** (`hub/decisions.md`) | no |
| Ghost signal: Investigate, Ignore | yes | no |
| Spy probe: Attack | yes | no |
| Spy probe: Ignore, nothing comes of it | yes | no |
| Spy probe: Ignore, it broadcasts the location | no; detection is 100, so the check ends the game | **yes** |
| Spy probe: Contact, no answer | yes | no |
| Spy probe: Contact, answered | no; the game ends (First Contact) | not needed |
| Tomb world: Destroy, with or without the disaster | yes (`hub/decisions.md`) | no |
| Tomb world: Ignore | yes | no |
| Tomb world: Investigate | no; the game ends (A New Path) | not needed |
| Queue research | no | no |
| Buy an upgrade, the ghost project included | no | no |
| Upgrade scramblers, establish secret police, deploy a retrieval team, build a decoy | no | no |
| Emergency teleport | yes | no |
| Any refused action | no | no |

A direct check looks at all four conditions, not only the one the action changed.

An action must be resolvable without the next turn starting, so that its effects
can be tested alone. `weapons.md` R13 suggests that it reports `PLAYER_ACTS`,
`CHOICE_PENDING`, `NEXT_TURN` or `GAME_OVER`, and that the turn code acts on it.
Use this for every action in the table.

**The delay after a strike.** A strike that hits may bring threats remaining to
0, detection to 100 or universe stability to 0 or below. The game is not over at
that moment. With the strike on turn N:

1. Turn N+1 starts and goes through all of R4: a new signal or anomaly, its message, income, research, a possible Hunter, the penalty, the decay.
2. Only then, at step 12, is the state judged. The ending belongs to turn N+1: that is the turn number shown and the one on the last log line.
3. The new signal stays on the scope and can never be acted on.

The turn's processing cannot take the result back: threats remaining and
universe stability do not change in it, and detection never falls. Resources are
the exception, as they rise by 7. The turn can add to the result, though: if a
strike brings universe stability to 0 and the penalty then brings detection to
100, the ending is Detected (R6). In the same way, ordinary actions that bring
detection to 100 (a spy probe attacked, reconnaissance, a first miss) do not end
the game by themselves.

### R6. The endings

(Source: `_check_game_over`, `_end_game`, `handle_event_choice`.)

**The ending check.** If the game is over, do nothing. Otherwise test these four
in order; the first that holds ends the game, and the rest are not looked at:

| # | Ending id (proposed) | Condition | Victory |
|---|---|---|---|
| 1 | `MISSION_COMPLETE` | threats remaining ≤ 0 | yes |
| 2 | `DETECTED` | detection ≥ 100 (`MAX_DETECTION_LEVEL`) | no |
| 3 | `RESOURCES_EXHAUSTED` | resources < 0 | no |
| 4 | `UNIVERSE_COLLAPSE` | universe stability ≤ 0 | no |

**When two or more hold at once, the lowest number wins.** So destroying the last
threat is a victory even with detection at 100 and the universe collapsing.

**Two endings come from choices** and are not in the check. `anomalies.md` owns
when they happen. They end the game at once, whatever the four conditions say:

| Ending id (proposed) | From | Victory |
|---|---|---|
| `FIRST_CONTACT` | the spy probe, Contact, when it is answered | yes |
| `NEW_PATH` | the tomb world, Investigate, always | yes |

**The words:**

| Ending | Title | Body |
|---|---|---|
| `MISSION_COMPLETE` | Mission Complete | All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now. |
| `DETECTED` | Detected | A superior civilization has fixed your coordinates. There is no second chance in the dark. |
| `RESOURCES_EXHAUSTED` | Resources Exhausted | Your empire can no longer fund the watch. The silence you kept breaks. |
| `UNIVERSE_COLLAPSE` | Universe Collapse | Too many dimensional wounds. Reality unraveled — everyone loses. |
| `FIRST_CONTACT` | First Contact | The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion. |
| `NEW_PATH` | A New Path | The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here. |

| Ending | Log line |
|---|---|
| `MISSION_COMPLETE` | `VICTORY! All imminent threats neutralized.` |
| `DETECTED` | `DISASTER! A powerful civilization has detected you!` |
| `RESOURCES_EXHAUSTED` | `GAME OVER! You have exhausted your resources.` |
| `UNIVERSE_COLLAPSE` | `UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone.` |
| `FIRST_CONTACT` | `FIRST CONTACT! The probe responds with a message of peace.` |
| `NEW_PATH` | `A NEW PATH... Your teams retrieve the data core.` |

"—" is an em dash (U+2014); "..." is three full stops.

**Ending the game**, in order:

1. The game is over; the ending, title, body and victory are set.
2. A pending failed-strike choice is cleared.
3. The log line is added. It is the last line of the run.

Everything else stays as it was at that moment, for the player to read.

**Resources Exhausted cannot be reached in ordinary play.** Every purchase is
refused when it cannot be afforded, so resources never go below 0. The condition
is kept (`hub/decisions.md`, "Oddities kept for now"). Exactly 0 is not an ending.
When a turn starts, income comes first: −7.0 becomes 0.0 and the run goes on,
−7.5 becomes −0.5 and it ends.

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

Amounts in the income message have one decimal place: `7.0`, `0.5`, `8.0`. Format
them that way explicitly.

The prototype's look, for the interface only:

| Text | Colour | Bold part |
|---|---|---|
| `Turn {turn}:` | `#c8c8d4` | none |
| Income: ... | `#a0a0b0` | none |
| Anomalous signal detected: ... | yellow | none |
| VICTORY! ... | lime | none |
| DISASTER!, GAME OVER!, UNIVERSE COLLAPSE TRIGGERED! | red | none |
| FIRST CONTACT! ... | lime | `FIRST CONTACT!` |
| A NEW PATH... ... | purple | `A NEW PATH...` |
| Ending title, victory | `#88ff88` | all |
| Ending title, defeat | `#ff8888` | all |

### R9. Randomness

(Source: `hub/decisions.md`, "Randomness is injected".)

- One `RandomNumberGenerator` is passed in when the game object is made. Every roll in every rule uses it, and no rule uses Godot's global random functions, `Array.pick_random()` or `Array.shuffle()`.
- No rule seeds it, calls `randomize()`, or makes a generator of its own.
- **Two runs with the same seed and the same actions are identical**: the same state and the same log after every action. This holds for two game objects each with its own generator, seeded alike before New Game.
- Reading state, a refused action, and asking whether an action is available make no roll.

The Godot build need not give the runs the Python prototype gives for a seed.

### R10. The balance check

(Source: `hub/roadmap.md`, Stage 1 acceptance.)

A headless test plays 200 games with the fixed policy below and prints how they
ended. **It asserts only that every game ends.** No count, share or average is
asserted.

**One game.** For seed 1, 2, ... 200: a new `RandomNumberGenerator` with that seed,
a new game object with it, New Game. Then repeat the policy until the game is
over. No scene is loaded.

**The policy.** It uses no chance of its own and only what the player can see. The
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

The costs are those of `weapons.md`. The policy never uses reconnaissance,
research, upgrades or internal security. All three anomalies have the choice
Ignore.

**The limit.** A game counts as **not ended** if the turn number passes 100, or if
the game refuses an action the policy chose. Either fails the test, which names
the seed.

**Why it ends before that.** The policy never establishes the secret police and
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

**What to record**, printed as one block:

- the number of games for each of the six endings, zeros included, and the number not ended; they add up to 200
- the average turn number at the end, over the games that ended, to one decimal
- the lowest and highest turn number at the end

```
balance: 200 games, seeds 1-200
  Mission Complete: {n}
  Detected: {n}
  Resources Exhausted: {n}
  Universe Collapse: {n}
  First Contact: {n}
  A New Path: {n}
  not ended: {n}
  turns: average {x.x}, lowest {n}, highest {n}
```

For orientation only: this policy on the prototype itself, 20,000 games, gave
98.5% Detected and 1.5% Mission Complete, 23.3 turns on average and 50 at most.
First Contact and A New Path cannot happen as the policy ignores every anomaly.
The Godot build should come out near this, but no test compares it.

## Numbers

All belong in `scripts/sim/balance.gd`, except the last table.

### Index of `GameConstants`

Every entry of the prototype's `GameConstants`, all 30, with its value. Each keeps
its name. "Spec" is the file that gives the rule; where several use a constant,
the first is the main one. A pair is the lowest and highest value of a roll, both
included.

| Name | Value | Spec | Used by the Stage 1 rules |
|---|---|---|---|
| `INITIAL_RESOURCES` | 850.0 | `turn_and_endings.md` | yes |
| `RESOURCES_PER_TURN` | 7.0 | `turn_and_endings.md` | yes |
| `INITIAL_THREATS` | 10 | `turn_and_endings.md` | yes |
| `MAX_DETECTION_LEVEL` | 100 | `turn_and_endings.md`; also `weapons.md`, `reconnaissance.md`, `hunters.md`, `anomalies.md`, `internal_security.md` | yes |
| `RESEARCH_COMPLETION_TURNS` | 3 | `research_and_upgrades.md` | yes |
| `RESEARCH_POINTS_PER_TURN` | 0.5 | `research_and_upgrades.md`; also `turn_and_endings.md` | yes |
| `UPGRADE_POINTS_PER_TURN` | 8.0 | `research_and_upgrades.md`; also `turn_and_endings.md` | yes |
| `RELATIVISTIC_CIV_RESOURCE_BONUS` | (28, 50) | `weapons.md` | yes |
| `RELATIVISTIC_CIV_UP_BONUS` | (6, 11) | `weapons.md` | yes |
| `DIMENSIONAL_CIV_RESOURCE_BONUS` | (45, 75) | `weapons.md` | yes |
| `DIMENSIONAL_CIV_UP_BONUS` | (12, 20) | `weapons.md` | yes |
| `TOOLTIP_DURATION_MS` | 12000 | `main_screen.md` | **unused** (interface) |
| `DESPERATION_COLLAPSE_BONUS` | 35 | `weapons.md` | yes |
| `FAILURE_WAIT_DETECTION_BONUS` | 12 | `weapons.md` | yes |
| `DECIPHER_ATTEMPTS_PER_SIGNAL` | 2 | none until Stage 2 (analyzer) | **unused** |
| `DECIPHER_FAIL_DETECTION` | 10 | none until Stage 2 (analyzer) | **unused** |
| `DECIPHER_SUCCESS_RP` | 1.5 | none until Stage 2 (analyzer); named in `research_and_upgrades.md` | **unused** |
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

The eight unused entries still get a constant now: the Stage 1 acceptance list
asks for every number in `GameConstants`, with a test that reads it.
`TOMB_WORLD_CHANCE` is a weight among the anomalies, not a chance per turn
(`anomalies.md`).

`reconnaissance.md` has no entry of its own in `GameConstants`; it shares
`MAX_DETECTION_LEVEL`.

### Inline numbers of this spec

These are inline in the prototype; the names are proposed.

| Proposed name | Value | Prototype source |
|---|---|---|
| `INITIAL_DETECTION_LEVEL` | 0 | `GameState.__init__` |
| `INITIAL_UNIVERSE_STABILITY` | 100 | `Technology.__init__` |
| `INCOME_MESSAGE_FIRST_TURNS` | 2 (logged up to and including this turn) | `_process_turn_events` |
| `INCOME_MESSAGE_INTERVAL` | 10 (then on every multiple of this) | `_process_turn_events` |
| `VICTORY_THREATS` | 0 (at or below) | `_check_game_over` |
| `EXHAUSTED_RESOURCES` | 0.0 (below, not at) | `_check_game_over` |
| `COLLAPSE_UNIVERSE_STABILITY` | 0 (at or below) | `_check_game_over` |

Named elsewhere; do not define them twice: `INITIAL_RESEARCH_POINTS` 5.0 and
`INITIAL_UPGRADE_POINTS` 30.0 (`research_and_upgrades.md`); the 1 retrieval team,
the decay of 1 to 3 and its first turn 2, and the numbers of the penalty
(`internal_security.md`, from `DefenseSystems` and `_process_turn_events`).

### Numbers of the balance check

New; not from the prototype. They belong in the test, not in `balance.gd`.

| Proposed name | Value |
|---|---|
| `BALANCE_GAMES` | 200 |
| `BALANCE_FIRST_SEED` | 1 |
| `BALANCE_TURN_LIMIT` | 100 |

## Edge cases

1. **A run can end on turn 1.** If turn 1 brings a spy probe and the player ignores it, it may broadcast the location, and the direct check ends the game.
2. **The last threat and full detection together** are a victory (R6). The last threat can be destroyed even with detection already at 100, after a first miss or reconnaissance, since neither checks for an ending.
3. **A Hunter's warning, an anomaly's line or a research line just before an ending.** Steps 3 to 11 run in full before the check, so a turn that ends the game can log any of them first.
4. **Two checks close together.** After Wait It Out or a missed emergency collapse that does not end the game, the next turn starts and makes its own check. The penalty in that turn can still end the game, on turn N+1.
5. **Detection just below 100**, such as 99.95, is not an ending, though a screen that shows no fraction or rounds it may suggest otherwise. Detection has a fraction because the penalty has one.
6. **Threats remaining has no upper limit** and can pass 10.
7. **Universe stability can be below 0.** Any value at or below 0 is the same ending.
8. **A pending choice when a turn ends the game** (after a teleport, R4): it is cleared, and no choice is offered.
9. **An anomaly on the scope when the turn itself ends the game.** It stays on the scope and its choices are refused.
10. **Research that completes on the ending turn** is unlocked and logged, and can no longer be bought.
11. **The disaster of the tomb world** lowers internal stability by 50 and then starts a turn, so the higher penalty applies at once, in that turn's step 10.
12. **There is no limit on the number of turns.** With the secret police active and stability at 80 or more, a run can go on as long as the player likes.

## How to test

Requirements this puts on the build: a test can make a game with its own `rng`;
set every row of R2 directly; put a signal or an anomaly on the scope; start a
turn directly; make the ending check alone; resolve an action without the next
turn (R5); and read all of R2. A function that returns the whole state of R2 as
plain values makes the comparisons below simple; "snapshot" means that, together
with `rng.state`. No scene is needed.

**Fixing the rolls.** *By draws*: search for a seed whose first draws are the ones
wanted, with the helper in `weapons.md`, "How to test". *By result*, for whole
turns: for seed 1, 2, 3 and so on, set up a fresh game, set `rng.seed`, start the
turn, and stop at the first seed that gives the wanted events; fail if none is
found below 100,000. "Any seed" means that the expected result does not depend on
the rolls.

Unless stated, a test starts from: turn 12, a set ordinary signal on the scope,
detection 0, threats remaining 10, resources 850, universe stability 100, internal
stability 100 with the secret police active, no research, no Hunter.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R3 | A new game object and New Game, for seeds 1 to 50 | Turn 1; the "Turn 1" column of R2 each time, with resources 857.0, RP 5.5, UP 38.0, internal stability 80; a signal on the scope; not over; the income line in the log |
| T2 | R3 | Make every row of R2 differ from its start value, by setting it: archive, revealed project, pending choice, waiting anomaly, intel for both weapons, Hunter, all research and upgrade state, all internal security state, log. Seed 7, New Game. Beside it, a new game object with seed 7 and New Game. | The two snapshots are equal |
| T3 | R3 | As T2, starting from a game that has ended, for a victory and a defeat | Equal; not over; ending none, title and body `""`, victory false; actions are accepted again |
| T4 | R3 | New Game twice on one object with a generator seeded once with 1 | `rng.state` before the second New Game is what the first left, not the state after seeding; the two first signals differ in at least one field (choose another seed if they do not) |
| T5 | R4 | By result: an anomaly and a Hunter on one turn. Turn 9, detection 99, internal stability 40, no secret police, a research with progress 2. Start the turn. | Turn 10. The log lines, in this order, all of turn 10: anomaly, income, research complete, Hunter warning, low stability +2.0, `DISASTER! ...`. Internal stability 37 to 39. |
| T6 | R4 | As T5 with a Hunter active, 1 turn remaining, detection 60; by result: no second Hunter | Lines: income, research complete, `FAILURE! The Hunter tracked you down!`, low stability, `DISASTER! ...`. No anomaly line. |
| T7 | R4 | Any seed: internal stability 80, no secret police; start turn 13, then turn 14 | Detection 0 and stability 77 to 79 after turn 13: the penalty came before the decay. After turn 14, detection is (80 − the stability after turn 13) / 20. |
| T8 | R4 | New Game with seeds 1 to 50, then start turn 2 directly | Internal stability 80 on turn 1 each time; 77 to 79 on turn 2; detection 0 on both |
| T9 | R4 | Any seed: start turns 1 to 30, threats remaining 10, detection set to 0 before each | The income line on turns 1, 2, 10, 20 and 30 only, word for word with one decimal. Income on all 30: resources 850 + 210, RP 5 + 15, UP 30 + 240. |
| T10 | R4 | Intel recorded for both weapons, both states `SUCCEEDED`, a spy probe waiting; start a turn, by result: an ordinary signal | Both states `UNUSED`, no intel, no anomaly waiting |
| T11 | R4 | A failed-strike choice pending, any seed; start a turn directly | Still pending |
| T12 | R4 | Compare `rng.state` over a whole turn: a Hunter active with 5 remaining, secret police active; then without the police | Unchanged; then equal to a second generator that made the one decay roll |
| T13 | R5 | Each row of the R5 table, resolved without the next turn, rolls fixed as in the action's own spec; resources, points and upgrades set so that it is accepted | It reports the next turn, or not, as the table says. Then made in full: the turn number rises by 1, or not at all. |
| T14 | R5 | The rows that end the turn with no direct check: detection set to 100 first, then the action resolved without the next turn | Not over. After the next turn starts: over. |
| T15 | R5 | Detection 100, threats remaining 5; in fresh games: each reconnaissance weapon, queue a research, buy an upgrade, scramblers, secret police, retrieval team, decoy; points and upgrades set so that each is accepted; any seed | Not over after any of them; still turn 12 |
| T16 | R5, R6 | **Mission Complete.** Threats remaining 1; a hostile civilization, fragile, not powerful, distance 50, so that a Relativistic Strike hits at 100%. Any seed. Resolve the strike without the next turn, then start it. | After the strike: threats 0, not over, turn 12. Then: over, victory, turn 13; resources include one income; a new signal on the scope; the last line is `VICTORY! ...`, on turn 13. Title and body word for word. |
| T17 | R5, R6 | **Detected**, by a strike. Detection 75, threats remaining 5; a hostile civilization, powerful and fragile; seed by draws: hit roll 85 or less. As T16. | After the strike: detection 100, threats 4, not over, turn 12. Then: over, defeat, turn 13, `DISASTER! ...` last. |
| T18 | R5, R6 | **Detected**, by a direct check. Detection 90, a choice pending on a natural source; Wait It Out; any seed | Over in the same call, still turn 12, detection 100, resources unchanged as no turn started |
| T19 | R6 | **Resources Exhausted. The state is set directly, as ordinary play cannot reach it** (the test says so in a comment). Resources −7.5, then in fresh games −7.0 and −8.0; start a turn; any seed | −7.5: resources −0.5, over, defeat, title, body and line word for word. −7.0: resources 0.0, not over. −8.0: over. |
| T20 | R6 | Resources set to exactly the cost of a Relativistic Strike on a natural source, 100% effectiveness (fragile); resolve it without the next turn; make the ending check alone | Resources 0.0, not over |
| T21 | R6 | **Universe Collapse. Universe stability is set directly to 5**, as reaching it takes many collapses. Dimensional Collapse on a natural source, not powerful, no traits (100%); resources 850, distance 50; any seed. As T16. | After the strike: stability 0 or below, not over. Then: over, defeat, turn 13, title, body and line word for word. |
| T22 | R6 | **First Contact.** The spy probe on the scope with its choice waiting, set directly; universe stability 100; Contact; seed by draws as in `anomalies.md` for an answer | Over at once, victory, still turn 12, no income, title, body and line word for word, the line last |
| T23 | R6 | **A New Path.** The tomb world on the scope, set directly; Investigate; any seed | Over at once, victory, still turn 12, no income, title, body and line word for word, the line last |
| T24 | R6 | Set the state so that each of the 15 non-empty combinations of the four conditions holds, make the check alone | The ending is the lowest number that holds; exactly one ending line |
| T25 | R6 | The check alone: threats 1 and 0 and −1; detection 99.95 and 100; resources 0.0 and −0.01; universe stability 1, 0 and −3 | Not over, over, over; not over, over; not over, over; not over, over, over |
| T26 | R5, R6 | **Last threat and detection together.** As T17 with threats remaining 1 | After the strike: threats 0, detection 100, not over. Then: Mission Complete. |
| T27 | R7 | **Nothing changes after an ending.** Reach each of the six endings as in T16 to T23. Then set resources, RP and UP to 10,000 and the unlocked set to all upgrades, take a snapshot, and try every action of R5 except New Game: all four weapons, no action, both failed-strike choices, every choice of every anomaly, a research, a purchase, every internal security action, and starting a turn directly | Every one refused; the snapshot after each equals the one before, log and `rng.state` included. **This fails on the prototype's behaviour**, where buying a scrambler after an ending takes 75 resources. |
| T28 | R7 | After T22, choose Attack; after T23, choose Destroy; after a defeat with the spy probe on the scope, Contact with a seed for an answer | Detection, internal stability, ending, title and log unchanged. Fails on the prototype, whose choices do not check for an ending. |
| T29 | R6, edge case 8 | A choice pending and threats remaining 0, set directly; start a turn | Over; no choice pending |
| T30 | R7, R3 | A game object before its first New Game: every action of R5 except New Game | Refused; the snapshot unchanged; turn 0 |
| T31 | R8 | Turn 9, natural signal; take no action; by result: an ordinary signal on turn 10 | The no-action line has turn 9, the income line turn 10; entries are oldest first; each is an integer and a plain text |
| T32 | R1, R8 | Collect every log line, title and body from the tests above | None contains `<` or `[` |
| T33 | R9 | Two game objects, each with its own generator seeded 42; play the policy of R10 on both. On the second, read the whole state several times between actions. | Snapshots equal after every action, to the end. With seeds 1 to 10, not all ten final logs are the same. |
| T34 | R1, R5 | Any seed: take no action | When the call returns, the turn number is 13 and a new signal is on the scope; no frame is awaited |
| T35 | R4, R6 | **A full run with no scene.** Seed 1, New Game, the policy of R10 until the game is over; `current_scene` of the scene tree is null throughout | Starts on turn 1 with a signal; the turn number never falls and rises by 0 or 1 with each action; the game ends; the ending is one of the six; the last log line is that ending's; no turn above 100 |
| T36 | R10 | **The balance check**, as written in R10 | Every game ends. The block is printed. Nothing else is asserted. |
| T37 | Numbers | None needed: read all 30 constants of the index and the inline numbers | Equal to the tables, both ends of each pair |

T14 leaves out the emergency teleport's own effects (`internal_security.md`); its
turn is like any other.

The colours in R8 are appearance only and are checked by looking at the interface.

## Differences from the prototype

1. **Every action is refused after an ending.** In the prototype `next_turn`, `use_weapon` and `handle_failure_choice` check for this; `handle_event_choice`, `queue_research_action`, `purchase_upgrade_action`, `upgrade_scramblers`, `establish_secret_police`, `deploy_retrieval_team`, `build_decoy` and `emergency_teleport` do not, and only the game-over overlay covers their buttons. (`hub/decisions.md`, "An ending stops the game".)
2. **First Contact and A New Path are followed by nothing.** The prototype calls `_advance_after_action()` after them. (The copy in `reference/` finds the game over there and stops, so no player could tell.) (The same correction.)
3. **Destroying a tomb world always starts the next turn.** (`hub/decisions.md`, "Destroying a tomb world always moves the game on".)
4. **Reconnaissance does not end the turn, and the turn clears its intel and uses.** (`hub/decisions.md`, "Reconnaissance and the intel readout".) The prototype clears the analyzer's state at that point, just after the estimate; nothing depends on the exact place.
5. **What is revealed is part of the run's state**, not of shared data. (`hub/decisions.md`, "Special projects are per game".)
6. **No one-second pause after a hit.** (`hub/decisions.md`, "No timers in the rules".) In the prototype the player could use that second to act again before the result was judged, for example to buy the ghost project and add a threat after destroying the last one. That is no longer possible.
7. **The log is a list of plain values** instead of HTML in a text box, with the same words. (`hub/decisions.md`, "Rules never return markup".)
8. **Endings have ids**, so that no rule or test has to compare titles. (`hub/decisions.md`, "Display names and internal ids are distinct".)
9. **Random sequences need not match Python's.** (`hub/decisions.md`, "Randomness is injected".)
10. **The analyzer's state and its direct ending check** (`_on_decipher_guess`) are left out until Stage 2. (`hub/roadmap.md`.)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should destroying the last threat, or reaching 100 detection with a strike, end the game at once?** Default: no; it is judged after the next turn's processing, as in the prototype. The player sees a new signal appear behind the game-over message, and possibly a Hunter's warning just before a victory.
2. **Should victory win when the last threat falls and detection reaches 100 together?** Default: yes, as in the prototype.
3. **Should income be able to save a player whose resources are below zero (R6)?** Default: yes, as in the prototype's order. Ordinary play cannot get there.
4. **Should income be logged on every turn?** Default: no; turns 1, 2 and every tenth, as in the prototype.
5. **Should New Game be possible in the middle of a run?** Default: the rules allow it. The prototype offers it only on the title screen and after an ending.
6. **What should the button be called?** The prototype says "New Mission"; the roadmap says "New Game". Default: "New Game". `main_screen.md` settles it.
7. **Is the policy of the balance check the one the owner wants to see?** Default: yes; it is the simplest that plays towards winning. It loses about 98 games in 100, so it says more about how fast detection ends a careless run than about how a good player fares. Buying the three scramblers first raised its wins from 1.4% to 5.7% in 4,000 games of the prototype, at the price of a more complicated policy and a later guaranteed end (turn 97).
