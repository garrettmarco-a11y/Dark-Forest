# Anomalies

The ghost signal, the spy probe and the tomb world: when one appears, what the
player reads, the choices each offers, and exactly what every choice does.

Written from `reference/darkforest.py`; "Source" names the function each rule was
read from. `hub/decisions.md` overrides the prototype.

Owned by other specs, and only referred to here:

- `signals.md`: ordinary signals and the technosignature estimate.
- `archive.md`: the archive, and taking no action.
- `weapons.md`: strikes and the failed-strike choice.
- `reconnaissance.md`: the Stealth Probe and the Quantum Spy. (The spy probe here is an anomaly and has nothing to do with them.)
- `research_and_upgrades.md`: the price and effect of "Decode Ghost Signal".
- `internal_security.md`: internal stability, scramblers, secret police, retrieval teams, decoys, the emergency teleport.
- `hunters.md`: a Hunter arriving on an anomaly's turn.
- `turn_and_endings.md`: the full order of a turn, the ending check and the list of endings.
- `scope.md`: what the scope draws, standby included.
- `analyzer.md`: the frequency analyzer and its refusals.

## What the player sees and does

Now and then the turn brings an anomaly instead of an ordinary signal. The log
says so, the scope is on standby, the readout shows a text of its own, and the
anomaly's choices replace the weapons and Do Nothing. The frequency analyzer is
closed. The player picks one. It is carried out and the next
signal arrives, unless the choice ended the game.

| Anomaly | Choice | In short |
|---|---|---|
| Ghost Signal | Investigate | +100 to 250 resources; reveals the project "Decode Ghost Signal" |
| | Ignore | nothing |
| Spy Probe | Attack | +15 detection |
| | Ignore | 10%: detection goes to 100 and the game is lost; otherwise nothing |
| | Contact | 30%, and only if the universe is undamaged: the game is won. Otherwise nothing |
| Tomb World | Destroy | 25%: −50 internal stability; otherwise nothing |
| | Ignore | nothing |
| | Investigate | the game is won |

No choice costs resources, so every choice offered is always available.

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below).
- "Uniform integer a to b" includes both ends and is one call: `rng.randi_range(a, b)`.
- "Chance p" is one call, true when `rng.randf() < p`. A roll of exactly p is false.
- Make exactly the rolls the rules list, in that order, and no others.
- Rules return plain values and plain text, never markup. Code compares ids, never display names. (`hub/decisions.md`)
- Punctuation in all texts is exact: "—" is an em dash (U+2014); "..." is three full stops; "-" and "'" are the plain ASCII characters.
- Resources and detection are floating-point. Internal stability and universe stability are integers.

### R2. When an anomaly appears

(Source: `next_turn`.)

When a turn starts, after the turn number has gone up and the previous anomaly
has been cleared, what goes on the scope is decided in this order:

1. If a Hunter is active, the Hunter. No anomaly is drawn and **no roll is made**. A Hunter whose countdown has just run out and that takes a decoy is no longer active here, so the turn goes on with item 2 (`hunters.md` R7).
2. Otherwise, chance 0.12 (`SPECIAL_EVENT_CHANCE`). If true, an anomaly:
   1. choose the type by weight (R3), one call;
   2. create it, which for two of the three types rolls its distance (R4), one call;
   3. put it on the scope, waiting for a choice;
   4. log the arrival message (R5).
3. If that chance was false, an ordinary signal (`signals.md`).

This applies to every turn, the first included. Nothing limits how often a type
appears, and one anomaly may follow another.

The technosignature estimate is then set to its fixed text for an anomaly, with no
roll (`signals.md`, R11); no anomaly text shows it. The rest of the turn follows:
income, research, Hunter arrival, stability and the ending check
(`turn_and_endings.md`). The arrival message is therefore logged before any other
message of that turn, except the line for a decoy a Hunter has just taken
(`hunters.md` R7).

### R3. Which type

(Source: `next_turn`; the weights are passed to `random.choices`.)

A weighted choice, `rng.rand_weighted(weights)`, in this order. The weights add up
to 0.92, not 1, so the chance of each is its weight divided by 0.92:

| Index | Type id | Weight | Chance, given an anomaly | Chance per turn with no Hunter active |
|---|---|---|---|---|
| 0 | `GHOST_SIGNAL` | 0.5 | 0.543478 (54.3%) | 0.065217 (about 1 in 15) |
| 1 | `SPY_PROBE` | 0.4 | 0.434783 (43.5%) | 0.052174 (about 1 in 19) |
| 2 | `TOMB_WORLD` | 0.02 | 0.021739 (2.2%) | 0.002609 (about 1 in 383) |
| | Total | 0.92 | 1 | 0.12 |

The missing 0.08 does not mean "no anomaly". `TOMB_WORLD_CHANCE` keeps the
prototype's name, but it is a weight: the true chance per turn is not 0.02.

### R4. Fields

(Source: `SpecialEvent.__init__`, `EventType`, `SignalPhase`, `SignalSource`,
`SignalType`.)

| Field | Ghost Signal | Spy Probe | Tomb World |
|---|---|---|---|
| type id | `GHOST_SIGNAL` | `SPY_PROBE` | `TOMB_WORLD` |
| name | Ghost Signal | Spy Probe | Tomb World |
| phase | `ANOMALOUS` ("Anomalous") | `NEUTRAL` ("No significant shift") | `ANOMALOUS` ("Anomalous") |
| source | `EMPTY_SPACE` ("Empty Space") | `NEAR_SYSTEM` ("Near-System Object") | `SUBSPACE_ANOMALY` ("Subspace Anomaly") |
| signal type | `REPEATING_ECHO` ("Repeating Echo") | `SIMPLE` ("Simple repeating pattern") | `NATURAL` ("Natural phenomena") |
| distance | uniform integer 80 to 150 | uniform integer 1 to 5 | 0, **no roll** |

The same for all three: `is_event` true, `is_hunter` false, `is_threat` false,
`is_civilization` false, `is_powerful` true, no traits, `stage` 0.

Phase, source, signal type and distance are generated, with the rolls above, and
not shown. The scope does not use them, since it shows standby for an anomaly
(`scope.md` R8; `hub/decisions.md`, "The scope and the frequency analyzer"). The
readout does not use them either: its words are fixed texts (R5), and they differ
from the display names above. Keep the fields, and keep rolling the
distance. `is_powerful` has no effect, since no weapon can be used.

### R5. Arrival message and readout

(Source: `next_turn` for the message; `SpecialEvent.get_signal_description` for
the readouts.)

Arrival message: `Anomalous signal detected: {name}`, so one of

- `Anomalous signal detected: Ghost Signal`
- `Anomalous signal detected: Spy Probe`
- `Anomalous signal detected: Tomb World`

The readout is two labelled lines, an empty line and a paragraph. The rules return
the three parts as plain values. It has no archive status, range, technosignature
or operator note, and reading it uses no roll.

**Ghost Signal, stage 0**

```
Signal Source: Empty Space
Signal Type: Complex, repeating echo

A highly complex signal is emanating from a sector of space believed to be devoid of star systems. It repeats on a long, slow cycle. It could be a natural phenomenon, or something far stranger.
```

**Ghost Signal, stage 1** (see R7: in play, never left on screen)

```
Signal Source: Destroyed System
Signal Type: Decaying Echo

Your probe reveals the source: the shattered remnants of a star system. The signal is a ghost, an automated plea echoing from a dead world. The debris field is rich with resources. The signal itself contains vast amounts of data, which could be researched.
```

**Spy Probe**

```
Signal Source: Near-System Object
Signal Type: Faint, repeating pattern

A faint signal has been detected dangerously close to our system. It matches the profile of a stealth reconnaissance probe. We don't know its origin or purpose. It may be one of ours, or it may be hostile.
```

**Tomb World**

```
Signal Source: Subspace Anomaly
Signal Type: Gravitational Distortion

A rare subspace fold has been detected. Inside is a 'tomb world' - a planet encased in a protective shell, preserving the last remnants of a dead civilization. Interacting with it is extremely risky.
```

### R6. What the player can do

(Source: `_update_event_buttons`, `_update_ui`, `_can_decipher`,
`_event_choice_tooltip`, `handle_event_choice`.)

The choices, in the order shown. A choice is identified by the anomaly's type and
the choice id together.

| Type | Choice id | Button label | Description (`/` marks a line break) |
|---|---|---|---|
| `GHOST_SIGNAL` | `INVESTIGATE` | Investigate | Send a probe into empty space. / May reveal debris resources and unlock ghost-signal research. |
| `GHOST_SIGNAL` | `IGNORE` | Ignore | Dismiss the echo as natural noise and continue. |
| `SPY_PROBE` | `ATTACK` | Attack | Destroy the probe. Increases detection by 15. |
| `SPY_PROBE` | `IGNORE` | Ignore | Take no action. Small chance the probe exposes your location. |
| `SPY_PROBE` | `CONTACT` | Contact | Transmit a peaceful message. Rare alternative outcome. |
| `TOMB_WORLD` | `DESTROY` | Destroy | Collapse the tomb shell. Risk of home-system instability. |
| `TOMB_WORLD` | `IGNORE` | Ignore | Leave the anomaly undisturbed. |
| `TOMB_WORLD` | `INVESTIGATE` | Investigate | Retrieve the data core. Alternate ending path. |

The descriptions are the prototype's tooltips. Stage 1 need not display them
(`hub/roadmap.md`).

While an anomaly is waiting for a choice:

| Action | Available? |
|---|---|
| The anomaly's choices | Yes |
| Strikes | No. Refused (`weapons.md`) |
| Stealth Probe, Quantum Spy | No. Refused (`reconnaissance.md`) |
| Do Nothing | No. Refused (`archive.md`); Ignore takes its place |
| Frequency analyzer | No. Any answer is refused with `ANOMALY_WAITING`, which logs nothing and changes nothing (`analyzer.md` R7) |
| Queueing research | Yes (`research_and_upgrades.md` R6) |
| Scramblers, secret police, retrieval teams, decoys | Yes, on their usual terms (`internal_security.md`) |
| Emergency teleport | On its usual terms, so only when a Hunter has arrived this turn (`internal_security.md`) |

Queueing research and using internal security, apart from the teleport, leave the
anomaly waiting and do not advance the turn.

The failed-strike choice cannot arise from an anomaly, because no strike can be
made at one. It can only be carried over from an earlier signal (edge case 8).

### R7. Making a choice

(Source: `handle_event_choice`, `_advance_after_action`, `_update_ui`.)

**Refusals.** Check in this order. The first that holds refuses the choice:

1. the game is over
2. no anomaly is on the scope waiting for a choice: there never was one this turn, or it has already been answered
3. a failed-strike choice is pending (edge case 8)
4. the current anomaly does not offer that choice (R6)

A refused choice does nothing at all: no log line, no roll, no change to any
value, no new turn, and the anomaly, if any, goes on waiting.

**Otherwise** the choice is accepted. The anomaly is no longer waiting, the steps
in R8, R9 or R10 are carried out in order, and then:

- if the game has ended, nothing more happens. No turn starts, the anomaly offers no choices, and every action is refused until New Game. (`hub/decisions.md`, "An ending stops the game".)
- otherwise the next turn starts, always.

Only two choices can end the game in themselves by reaching an ending of their
own (Contact and the tomb world's Investigate), and one runs the ending check
(the spy probe's Ignore, in a crisis). **No other choice runs the ending check**;
the next one is at the end of the next turn's start (`turn_and_endings.md`).

As in `weapons.md` R13, resolving a choice must be callable without the next turn
starting, so that its effects can be tested alone. It reports what comes next:
`NEXT_TURN`, `GAME_OVER`, or `PLAYER_ACTS` for a refusal. There are no timers.

No choice in itself catalogues a signature, or changes the threats remaining, the
confirmed strikes, the research in progress, the research queue or the owned
upgrades.

### R8. Ghost signal

(Source: `handle_event_choice`, `GHOST_SIGNAL` branch.)

**Investigate**

1. `stage` becomes 1.
2. Roll the gain: uniform integer 100 to 250.
3. Resources go up by the gain.
4. Log `Probe reveals a destroyed system. Recovered {gain} resources from debris.`
5. Log `The ghost signal's data is available under Special Projects in Research.`
6. Reveal "Decode Ghost Signal" for the game in progress, with the operation in `research_and_upgrades.md` R13. If it is already revealed, this changes nothing, whether the project is available, queued, in progress or owned; steps 2 to 5 are the same. Revealing it adds no threat: the project does that when it finishes (`research_and_upgrades.md` R13).
7. The next turn starts.

The reveal belongs to the game in progress. New Game hides the project again, and
no other game is affected. (`hub/decisions.md`, "Special projects are per game".)

Between steps 1 and 7 the readout is the stage 1 text, which is what a caller sees
that resolves the choice alone. In play the next turn starts at once and replaces
it, as in the prototype, so the player never gets to read it (Open question 1).
At stage 1 no choices are offered.

**Ignore**

1. Log `The anomalous signal is dismissed as a natural phenomenon.`
2. The next turn starts.

No roll. The project is not revealed.

### R9. Spy probe

(Source: `handle_event_choice`, `SPY_PROBE` branch; `_check_game_over`; `_end_game`.)

**Attack**

1. Log `You destroy the probe. The energy signature will increase your detection level.`
2. Detection goes up by 15, to at most 100.
3. The next turn starts, even if detection is now 100 (edge case 1).

No roll. The 15 is not reduced by any upgrade.

**Ignore**

1. Log `You choose to ignore the probe, hoping it is friendly... or blind.`
2. Chance 0.1 of a crisis.
3. If there is a crisis:
   1. log `CRISIS! The probe broadcasts your location!`
   2. detection becomes 100, whatever it was;
   3. run the ending check (`turn_and_endings.md`). It finds the "Detected" ending, a defeat, and logs `DISASTER! A powerful civilization has detected you!`
   4. the game is over; nothing advances.
4. If not:
   1. log `It seems nothing has come of it.`
   2. the next turn starts.

**Contact**

1. Log `You send a simple, peaceful message to the probe...`
2. Make one roll, `rng.randf()`. It is made whatever the universe stability is.
3. The probe answers only if **both** hold:
   - the roll is **not** below 0.7 (a chance of 0.3), and
   - universe stability is at its full 100. Even 99 is not enough.
4. If it does not answer:
   1. log `The probe immediately accelerates and vanishes. Your message was not received... or was ignored.` (one message)
   2. the next turn starts.
5. If it answers, the game ends with **First Contact**:
   1. the game is over, a victory, with the title and body below;
   2. log `FIRST CONTACT! The probe responds with a message of peace.`
   3. nothing advances.

Title: `First Contact`. Body:

```
The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion.
```

Universe stability starts at 100, falls by at least 1 with every Dimensional
Collapse and never rises, so after one collapse this ending is out of reach for
the rest of the game. (Source: `use_weapon`.) The player is not told so.

### R10. Tomb world

(Source: `handle_event_choice`, `TOMB_WORLD` branch; `_end_game`.)

**Destroy**

1. Log `You destroy the tomb world. The resulting subspace shockwave is... concerning.`
2. Chance 0.25 of a disaster.
3. Only if there is a disaster:
   1. log `DISASTER! A chain reaction has destabilized your home system!`
   2. internal stability falls by 50, to no less than 0.
4. **Disaster or not, the next turn starts.** (`hub/decisions.md`, "Destroying a tomb world always moves the game on". The prototype does this only after a disaster.)

Without a disaster there is no second message.

**Ignore**

1. Log `You leave the tomb world undisturbed.`
2. The next turn starts.

No roll.

**Investigate**

1. The game is over, a victory, with the title and body below. There is no condition and no roll.
2. Log `A NEW PATH... Your teams retrieve the data core.`
3. Nothing advances.

Title: `A New Path`. Body:

```
The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here.
```

### R11. How long an anomaly stays

(Source: `next_turn`, `_init_game_state`, `start_new_game`.)

An anomaly waits as long as the player likes; it has no time limit, since nothing
passes until a turn starts. Every turn start clears it, however the turn was
brought about. New Game clears it too, and hides "Decode Ghost Signal".

### R12. Colours in the prototype (interface only)

(Source: `next_turn`, `handle_event_choice`, `_update_event_buttons`.) The
interface may use these; the rules do not know them.

- Log lines: arrival yellow; ghost Investigate lime, then green; all Ignore opening lines gray; Attack, a failed Contact and Destroy orange; Contact's opening line cyan; "CRISIS!" and "DISASTER!" lines red; "FIRST CONTACT!" lime; "A NEW PATH..." purple. The capitals at the start of the last four, with their punctuation, are bold. "It seems nothing has come of it." has no colour of its own.
- Buttons: ghost Investigate blue; every Ignore gray; Attack and Destroy red; Contact cyan; tomb world Investigate purple.

## Numbers

These keep the prototype's names:

| Name | Value | Prototype source |
|---|---|---|
| `SPECIAL_EVENT_CHANCE` | 0.12 | `GameConstants` |
| `TOMB_WORLD_CHANCE` (a weight) | 0.02 | `GameConstants` |
| `MAX_DETECTION_LEVEL` | 100 | `GameConstants`; written as 100 for Attack in `handle_event_choice` |

These are inline numbers in the prototype; the names are proposed:

| Proposed name | Value | Prototype source |
|---|---|---|
| `GHOST_SIGNAL_WEIGHT` | 0.5 | `next_turn` |
| `SPY_PROBE_WEIGHT` | 0.4 | `next_turn` |
| `GHOST_SIGNAL_DISTANCE_MIN`, `GHOST_SIGNAL_DISTANCE_MAX` | 80, 150 | `SpecialEvent.__init__` |
| `SPY_PROBE_DISTANCE_MIN`, `SPY_PROBE_DISTANCE_MAX` | 1, 5 | `SpecialEvent.__init__` |
| `TOMB_WORLD_DISTANCE` | 0 | `SpecialEvent.__init__` |
| `GHOST_SIGNAL_RESOURCES_MIN`, `GHOST_SIGNAL_RESOURCES_MAX` | 100, 250 | `handle_event_choice` |
| `SPY_PROBE_ATTACK_DETECTION` | 15 | `handle_event_choice` |
| `SPY_PROBE_CRISIS_CHANCE` | 0.1 | `handle_event_choice` |
| `SPY_PROBE_CONTACT_FAILURE_CHANCE` | 0.7 | `handle_event_choice` |
| `FIRST_CONTACT_UNIVERSE_STABILITY` | 100 | `handle_event_choice` |
| `TOMB_WORLD_DISASTER_CHANCE` | 0.25 | `handle_event_choice` |
| `TOMB_WORLD_DISASTER_STABILITY_LOSS` | 50 | `handle_event_choice` |

The least internal stability, 0, belongs to `internal_security.md`. The impossible
weapon cost of an anomaly (`SpecialEvent.get_weapon_cost`) belongs to `weapons.md`.

## Edge cases

1. **Attack takes detection to 100** (from 85 or more). The game is not over yet. The next turn starts, with its income and other events, and the check at its end finds "Detected". Nothing in that turn can lower detection. (Source: `handle_event_choice`, `next_turn`.)
2. **Attack takes detection to 55 or more.** A Hunter may arrive in the very next turn (`hunters.md`).
3. **Disaster with internal stability below 50.** It becomes 0, which is not an ending.
4. **What follows a disaster.** The next turn already feels it. With stability 80, no scramblers and no secret police: stability 30; then, in the next turn, detection rises by (80 − 30) / 20 = 2.5, and stability falls by a further 1 to 3. (Source: `_process_turn_events`, `calculate_detection_penalty`; owned by `internal_security.md`.)
5. **Contact in a damaged universe.** The roll is still made and cannot succeed. The message is the ordinary failure message.
6. **The game ends on the turn an anomaly arrives** (for example, detection reaches 100 through low stability). The arrival message has been logged, but the anomaly can no longer be answered.
7. **A Hunter arrives on the anomaly's turn.** The Hunter goes on the scope, but the anomaly is still waiting: its choices are the ones offered, and they work exactly as in R8 to R10 and do nothing to the Hunter. The next turn then belongs to the Hunter, with no anomaly roll. The analyzer is refused with `ANOMALY_WAITING`, as without the Hunter. What is displayed is for `hunters.md`. (Source: `_process_turn_events`, `_update_ui`.)
8. **A failed-strike choice carried over.** If the player misses a Hunter and then uses the emergency teleport, the failed-strike choice stays pending on whatever comes next (`weapons.md`, edge case 16). If that is an anomaly, only the failed-strike choice is offered, and the anomaly's choices are refused (R7, check 3). The analyzer is closed too, but its refusal is then `CHOICE_PENDING`, which is tested before `ANOMALY_WAITING` (`analyzer.md` R7). Wait It Out then starts the next turn and the anomaly is lost. (Source: `_update_ui`, which shows the failure buttons in preference to the anomaly's.)
9. **The emergency teleport while an anomaly waits.** It starts a new turn, so the anomaly is gone unanswered: no message and no effect.
10. **A second ghost signal in one game.** Investigate pays again and logs both messages again, though the project may already be queued, in progress or owned.
11. **The same choice sent twice** (a double click). The second is refused, unless the next turn has already brought an anomaly that offers it; then it is a choice about that one. The interface should therefore rebuild its buttons each turn.
12. **"Investigate" and "Ignore" belong to more than one anomaly.** What they do depends on the anomaly on the scope.
13. **A crisis with no threats remaining** would be a victory, because the ending check looks at threats first (`turn_and_endings.md`). It cannot happen in play: the game would have ended at the last check.

## How to test

Requirements this puts on the build: a test can put each type of anomaly on the
scope directly, waiting, with no roll; set every value directly, the owned
upgrades included; start a turn with its own `rng`; resolve a choice without the
next turn starting, and also with it; and read the log lines with their turn
numbers. The choice of type (R3) can be called alone. No scene is needed.

**Fixing the rolls.** Search for a seed; do not subclass `RandomNumberGenerator`.
Set up the state, then set `rng.seed` just before the action, so that the action's
rolls are the first draws. The first roll of every choice that rolls, and of every
turn start without a Hunter, is the one described here. Fail the test if no seed
is found below 100,000.

For a choice, replay its one call:

```gdscript
# First seed whose first randf() is in [low, high).
func seed_for_roll(low: float, high: float) -> int:
	var probe := RandomNumberGenerator.new()
	for candidate in range(1, 100000):
		probe.seed = candidate
		var roll := probe.randf()
		if roll >= low and roll < high:
			return candidate
	return -1
```

For the ghost signal's gain, do the same with `probe.randi_range(100, 250)` and
the gain wanted. For an arrival, replay the calls of R2 in order:

```gdscript
# First seed that brings the wanted type: 0 ghost, 1 spy probe, 2 tomb world.
func seed_for_arrival(wanted: int) -> int:
	var probe := RandomNumberGenerator.new()
	var weights := PackedFloat32Array([0.5, 0.4, 0.02])
	for candidate in range(1, 100000):
		probe.seed = candidate
		if probe.randf() < 0.12 and probe.rand_weighted(weights) == wanted:
			return candidate
	return -1
```

To fix the distance too, add `probe.randi_range(80, 150)` or
`probe.randi_range(1, 5)` as the third call.

"No roll" is checked by comparing `rng.state` before and after. "Statistical"
means a seed fixed in the test and 20,000 samples. "Alone" means resolved without
the next turn; "in play" means with it, and then the lines of the choice are those
stamped with the ended turn's number. In-play tests keep detection at 0, internal
stability at 80 or more and threats at 10 (a new game has 8, so the test sets it) unless stated, so that no Hunter arrives
and no other ending interferes.

"Nothing else changes" covers resources, detection, threats, both stabilities,
confirmed strikes, the archive, the research in progress and its progress, the
research queue, the owned upgrades and what is revealed.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R3, R5 | `seed_for_arrival` for each type; start a turn | That type on the scope and waiting; its arrival message exactly, first among that turn's lines |
| T2 | R2 | `seed_for_roll(0.12, 1.0)`; start a turn | An ordinary signal; no arrival message |
| T3 | R2 | Hunter active with 5 turns left, seed from `seed_for_arrival(0)`; start a turn | The Hunter on the scope, no anomaly, no arrival message |
| T4 | R2 | Statistical: turn starts without a Hunter, state reset each time | Share with an anomaly 0.12 ± 0.01 |
| T5 | R3 | Statistical: the choice of type alone | 0.5435 ± 0.015, 0.4348 ± 0.015, 0.0217 ± 0.005 |
| T6 | R2 | New games with seeds from `seed_for_arrival` | An anomaly can be the first signal of a game |
| T7 | R4 | Create each type | Every field as in the table |
| T8 | R4 | Create 20,000 ghost signals and 20,000 spy probes, one fixed seed | Distances all in 80 to 150 and 1 to 5, both ends of each seen |
| T9 | R4 | Create a tomb world | Distance 0; no roll |
| T10 | R5 | Put each type on the scope; read the readout twice | The texts exactly; no roll |
| T11 | R6 | Put each type on the scope | The choices, in order, with labels and descriptions as in the table |
| T12 | R6 | Each type waiting, resources 1,000: try both strikes, both reconnaissance weapons and Do Nothing | All refused; the anomaly still waiting; no failed-strike choice pending; resources, detection, archive, threats and turn number unchanged; no roll |
| T13 | R6 | Each type waiting, ample resources: queue a research, upgrade scramblers, establish secret police, deploy a retrieval team (any seed) | All accepted; the anomaly still waiting; turn number unchanged |
| T14 | R8 | Ghost, Investigate alone, resources 500; seeds for gains 100, 175 and 250 | Resources 600, 675, 750; the two messages in order with the gain; project revealed; next step `NEXT_TURN`; readout now the stage 1 text and no choices offered; nothing else changes |
| T15 | R8 | Ghost, Investigate in play, any seed | Turn number up by 1; the readout is the new signal's |
| T16 | R8 | Ghost, Ignore alone, then in play | One message; no roll; project still hidden; nothing else changes; `NEXT_TURN`. In play the turn number goes up by 1. |
| T17 | R8 | Ghost, Investigate alone, with the project already revealed; then in the queue, in progress, and owned, each set directly | Gain and both messages as before; the project's state unchanged |
| T18 | R9 | Spy probe, Attack alone, detection 0, 84, 85 and 95 | 15, 99, 100, 100; one message; no roll; `NEXT_TURN` and the game not over each time; nothing else changes |
| T19 | R9 | Attack alone from detection 0 with Improved Cloaking owned (set directly) | Detection 15 |
| T20 | R9, edge case 1 | Attack in play from detection 85, any seed | Turn number up by 1 and its income received; then the game is over with "Detected" |
| T21 | R9 | Spy probe, Ignore in play, detection 0; `seed_for_roll(0.0, 0.1)` | Three messages in order: the ignoring line, "CRISIS!", "DISASTER! A powerful civilization..."; detection 100; game over, a defeat, title "Detected"; turn number unchanged; exactly one roll |
| T22 | R9 | Spy probe, Ignore alone; `seed_for_roll(0.1, 1.0)`; then in play | Two messages in order; detection unchanged; one roll; nothing else changes; `NEXT_TURN`. In play the turn number goes up by 1. |
| T23 | R9 | Spy probe, Contact in play, universe stability 100; `seed_for_roll(0.7, 1.0)` | The sending line, then "FIRST CONTACT!"; game over, a victory, title and body exact; turn number unchanged; one roll |
| T24 | R9 | Contact alone, universe stability 100; `seed_for_roll(0.0, 0.7)` | The sending line, then the failure message; not over; nothing else changes; `NEXT_TURN` |
| T25 | R9, edge case 5 | Contact alone, universe stability **99**; `seed_for_roll(0.7, 1.0)` | As T24, and one roll made |
| T26 | R9, R10 | Statistical, each choice alone, state reset each time | Crisis 0.10 ± 0.01; First Contact at stability 100: 0.30 ± 0.015, at 99: never; disaster 0.25 ± 0.015 |
| T27 | R10 | **Destroy, disaster**, alone, internal stability 80; `seed_for_roll(0.0, 0.25)`; then in play | Both messages in order; internal stability 30; one roll; nothing else changes; `NEXT_TURN`. In play the turn number goes up by 1. |
| T28 | R10 | **Destroy, no disaster**, alone, internal stability 80; `seed_for_roll(0.25, 1.0)`; then in play | One message; internal stability 80; one roll; `NEXT_TURN`. In play the turn number goes up by 1, the turn's income arrives, and a new signal is on the scope. **Fails on the prototype**, where the turn number stays the same and the tomb world stays on the scope. |
| T29 | R10, edge case 3 | As T27 alone, internal stability 50, then 20 | 0 both times; the game not over |
| T30 | Edge case 4 | As T27 in play, internal stability 80, detection 0, no scramblers, no secret police | After the next turn has started: detection 2.5, internal stability 27 to 29 |
| T31 | R10 | Tomb world, Ignore alone, then in play | One message; no roll; nothing else changes; `NEXT_TURN`. In play the turn number goes up by 1. |
| T32 | R10 | Tomb world, Investigate in play | One message; game over, a victory, title and body exact; turn number unchanged; no roll |
| T33 | R7 | **An ending stops the game.** Reach each of the three endings by T21, T23 and T32. Then: ask which choices are offered; try every choice of that anomaly; try to start a turn | No choices offered; every choice refused; log, all values, title, turn number and `rng.state` unchanged. **Fails on the prototype**: it puts the choices back after the ending and still accepts them, so that Attack after First Contact logs a line and adds 15 detection. |
| T34 | R7 | With each type waiting, try the choices only the others offer (for example Contact on a ghost signal, Investigate on a spy probe) and an unknown id | Refused; `PLAYER_ACTS`; nothing changes; no roll; the anomaly still waiting |
| T35 | R7 | An ordinary signal on the scope; then no signal: try every choice | Refused; nothing changes; no roll |
| T36 | R7 | Resolve a choice alone, then make the same choice again before the next turn: each non-ending choice | The second is refused; nothing changes |
| T37 | R7, edge case 8 | An anomaly waiting and a failed-strike choice pending, set directly: try each of its choices | Refused; nothing changes; both still waiting |
| T38 | R8 | **The reveal belongs to one game.** Create games A and B; put a ghost signal in A and Investigate alone, any seed | Revealed in A, still hidden in B. **Fails on the prototype**, whose flag is shared by all games. |
| T39 | R8, R11 | Reveal the project by Investigate, then New Game | Hidden, and cannot be queued |
| T40 | R7 | Each of the eight choices alone, both outcomes where there is a roll, with an empty archive and then one holding three signatures | The archive as it was. No choice catalogues a signature. |
| T41 | Edge case 7 | Anomaly waiting and a Hunter active with 10 turns left, set directly; each choice that cannot end the game | The same effects as without the Hunter; the Hunter is on the scope next turn |
| T42 | R11, edge case 9 | Spy probe waiting, Hunter active, Emergency Teleport owned (set directly), resources 250, `seed_for_roll(0.12, 1.0)`; use the teleport | A new turn with an ordinary signal; no anomaly waiting; none of the probe's messages |
| T43 | R1 | Collect the messages of every test above | Word for word as given; none contains `<` or `[` |
| T44 | Numbers | None needed | A test reads each constant and compares it with the tables |
| T45 | R6, edge case 8 | Each type waiting, `analyzer_attempts_left` 2, `analyzer_verified` false: submit the anomaly's own signal type to the analyzer, then another of its answers. Then the same with a failed-strike choice pending as well, set directly | Refused with `ANOMALY_WAITING`, and with the choice pending `CHOICE_PENDING`; `PLAYER_ACTS` each time; the anomaly still waiting; nothing logged; nothing else changes, both analyzer fields and the turn number included; no roll |

All eight choices: ghost Investigate T14, T15, T17; ghost Ignore T16; spy probe
Attack T18 to T20; Ignore T21, T22; Contact T23 to T25; tomb world Destroy T27 to
T30; Ignore T31; Investigate T32.

T27 passes on the prototype's behaviour and T28 does not. Both are needed: a build
that moved on only when there was no disaster would pass T28 alone. R12 is
appearance only. The scope's standby is tested in `scope.md` (T9), and the
analyzer with both an anomaly and a Hunter in `hunters.md` (T42).

### Existing tests that change for Stage 8

Found by running all 1,416 tests on a trial
copy with the threat limit 85, the 8 starting threats and the second roll of taking no
action for threats only. No rule of this spec changes, and no test of it failed.

| File and helper | Why | What it becomes |
|---|---|---|
| `test_anomalies.gd`: `_state` | its tests pass, but it leaves the threats of a new `GameState`, and the start above has 10 | it sets `threats_remaining` to 10 |

## Differences from the prototype

1. **Destroying a tomb world always moves the game on** (R10; `hub/decisions.md`, "Destroying a tomb world always moves the game on"). In `handle_event_choice` the call to `_advance_after_action` is inside the disaster branch, so without a disaster the turn never advances, and the tomb world stays with its choices.
2. **An ending stops the game** (R7; `hub/decisions.md`, "An ending stops the game"). After First Contact, A New Path and the spy probe crisis the prototype still calls `_advance_after_action`. No turn starts, because that function returns when the game is over, but it first redraws the screen, which puts the anomaly's choices back, and `handle_event_choice` does not check that the game is over. In Godot no choice is offered or accepted after an ending.
3. **The revealed project belongs to the game in progress** (R8; `hub/decisions.md`, "Special projects are per game"). The prototype changes a flag in the class-level upgrade tree. The copy in `reference/` does set that flag back in `_init_game_state`, so a plain New Game there already hides the project; what is still wrong is that the flag is shared (T38).
4. **Refusals are complete** (R7). The prototype silently ignores a choice the anomaly does not offer, and any choice when there is no anomaly. Refusing after an ending comes from difference 2. Refusing an anomaly already answered, or while a failed-strike choice is pending, is done in the prototype only by which buttons are on screen.
5. **Plain values and plain text instead of HTML**, with the prototype's words (`hub/decisions.md`, "Rules never return markup").
6. **Ids instead of display texts.** The prototype identifies a choice by its button text (`hub/decisions.md`, "Display names and internal ids are distinct").
7. **Random sequences need not match Python's** (`hub/decisions.md`, "Randomness is injected").

The prototype's last-resort readout, "Anomalous Signal Detected.", cannot be
reached with these three types and is left out.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should the player get to read the ghost signal's second-stage text?** Default: no, as in the prototype: the next signal arrives at once and only the two log messages remain. Showing it would need a "Continue" step.
2. **Should Attack end the game at once when it takes detection to 100?** Default: no, as in the prototype; the check comes at the end of the next turn's start (edge case 1). The spy probe crisis does end it at once.
3. **Should the player be told that First Contact needs an undamaged universe?** Default: no, as in the prototype.
4. **Is 0.02 meant to be the tomb world's chance per turn?** Its name, `TOMB_WORLD_CHANCE`, suggests a chance, but it is used as a weight, which makes it about 0.0026. Default: keep the weight.
5. **Should the tomb world's Investigate always win?** It wins without condition, cost or roll, although the readout calls the world "extremely risky". Default: yes, as in the prototype.
6. **Should Improved Cloaking reduce the 15 detection from Attack?** Its description speaks of "offensive actions". Default: no, as in the prototype.
7. **Should a failed-strike choice carried over by the teleport block an anomaly?** Default: yes, as on the prototype's screen (edge case 8). The question goes away if `weapons.md`, Open question 4, is answered by cancelling the choice.
