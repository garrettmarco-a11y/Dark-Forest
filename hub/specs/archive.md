# The archive and taking no action

The archive of signatures the player has dealt with, what adds to it, and the
"Do Nothing" action: leaving a signal alone and what that can cost.

Written from `reference/darkforest.py`. `hub/decisions.md` overrides the
prototype. What concerns known worlds is not in the prototype: its source is
`hub/decisions.md`, "Worlds that remember", and for the distance at which a world was
last read "The galactic map". That a harmless civilization costs nothing to leave alone is
"Who is a threat" there (Stage 8).

Owned by other specs, and only referred to here:

- `signals.md`: how a signal is generated, its fields, and the readout, including the archive status line.
- `weapons.md`: strikes, their refusals and outcomes, and the failed-strike choice.
- `reconnaissance.md`: the Stealth Probe and the Quantum Spy.
- `hunters.md`: when a Hunter appears, how long it stays, how it ends.
- `anomalies.md`: ghost signal, spy probe, tomb world and their choices.
- `turn_and_endings.md`: everything the next turn does, and the endings.
- `main_screen.md`: how the screen shows the log and the buttons.
- `known_worlds.md`: the record of a civilization left alone, how it develops, broadcasts and returns, and the values the interface gets. Also `read_distance` and "the distance as read" (R15).

## What the player sees and does

Every signal's readout says whether its signature is already in the archive. The
header shows how many signatures are in the archive and how many civilizations
the player has destroyed:

```
Catalogued: 4 · Confirmed strikes: 2
```

One of the action buttons is **Do Nothing**. It costs nothing and is always
available for an ordinary signal or a Hunter. Its description is:

> Log the signature to the archive and advance without firing.
> Uncatalogued technosignatures may escalate if left alone.

Pressing it catalogues the signature and brings the next signal. If the signal was a
threat, it may also add one to the latent threats. Leaving a natural source or a harmless
civilization alone costs nothing, now or later. The log shows the turn once, as a heading over that turn's lines
(`main_screen.md` R10). A run of it might read:

```
Turn 6
No action taken.
An uncatalogued technosignature was left intact — strategic risk increased.
```

So a rise in latent threats after taking no action tells the player that the signal was
a threat. This is accepted: the log line and the figure existed before, and by then the
signal is gone. No rise tells nothing: there is no second line, whether the signal was
natural, a harmless civilization, or a threat and the player was lucky.

A civilization that is left alone also goes on the list of known worlds
(`known_worlds.md`). The log does not say so. If it was a threat it may come back
to the scope on a later turn. Leaving it alone again then logs the first line and
nothing else, because the world itself is now the consequence:

```
Turn 14
Known world KW-01 has returned to the scope.
No action taken.
```

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below).
- Rules return plain values, never markup. Log lines are plain text with the prototype's words (`hub/decisions.md`), except for the line of step 1 in R6, which is shorter (`hub/roadmap.md`, Stage 6b).
- "A roll of `CHANCE`" is one call, `rng.randf() < CHANCE`. Strictly less than.
- "The signal" is the one on the scope (`current_civ` in the prototype).
- "**A returning world**" is a known world that is on the scope again. It is recognised by its field `known_world`, which is above 0, and by nothing else. For every other signal, Hunters and anomalies included, the field is 0 (`signals.md` R2, R13).

### R2. What a signature is

(Source: `signal_fingerprint`.)

A signature is the signal's phase, origin and modulation: `phase`, `source`,
`signal_type`, in that order. Nothing else is part of it, so signals that differ
only in distance, traits, threat or power share one signature. A Hunter's
signature is made the same way and is not marked as a Hunter's.

Signatures are compared by value. In GDScript an array of the three ids works as
a dictionary key; a `RefCounted` object does not, since two equal ones would
count as different.

### R3. The archive

(Source: `GameState.__init__`, field `catalogued`; `_init_game_state`;
`start_new_game`.)

- The archive is a set of signatures. Adding one that is already there changes nothing.
- It belongs to the game in progress. It starts empty, and New Game empties it and sets the count of confirmed strikes to 0.
- Nothing removes a signature during a game.
- It holds signatures, not signals. A signature catalogued from one signal counts for every later signal that shares it, whatever that signal really is.

### R4. Which actions catalogue

(Source: `use_weapon`, except where stated.)

| What the player does | Catalogues the signal's signature? |
|---|---|
| Takes no action | Yes (R6, step 5) |
| Strikes, and succeeds | Yes |
| Strikes, and fails | Yes, before the failed-strike choice is offered |
| Uses the Stealth Probe or Quantum Spy, and succeeds or fails | Yes (`hub/decisions.md`, "Signatures are catalogued by reconnaissance as by any other action") |
| Any of the above with a Hunter on the scope | Yes |
| Tries any of these and is refused | No |
| Makes a failed-strike choice | Nothing new; the failed strike already did it (`handle_failure_choice`) |
| Makes any choice about an anomaly | No (`handle_event_choice` never touches the archive) |
| Queues research, or uses internal security | No (none of those functions touches the archive) |

"Strike" is a Relativistic Strike or a Dimensional Collapse. The refusals are in
`weapons.md` and `reconnaissance.md`: too few resources, no effectiveness against
the target, a failed-strike choice pending, a weapon already used on this signal,
game over.

For a strike or reconnaissance, the signature is added after the cost has been
paid and before the success roll. For a strike that is also after its detection
increase has been worked out; reconnaissance has none. So the result never decides
whether it is catalogued. No log line says that a strike or
reconnaissance catalogued anything.

A signal that leaves the scope without the player acting on it is not catalogued.
That happens when a Hunter replaces it as it arrives, or when the player uses the
emergency teleport.

### R5. When taking no action is refused

(Source: the first two checks in `use_weapon`; for anomalies, `_update_ui`, which
hides the action buttons.)

Taking no action is refused when any of these holds:

- the game is over
- there is no signal
- a failed-strike choice is pending
- an anomaly's choice is waiting to be made

A refused action does nothing at all: no log line, no roll, no cataloguing, no
known world, no new turn.

Otherwise it is always allowed. It costs 0 resources, so it is never refused for
want of resources, and the "ineffective" refusal does not apply to it
(`Civilization.get_weapon_cost` gives it cost 0 and effectiveness 0, and
`use_weapon` skips both checks for `WeaponType.NONE`). It is allowed after
reconnaissance on the same signal (`hub/decisions.md`).

### R6. Taking no action, in order

(Source: `use_weapon`, `WeaponType.NONE` branch. Step 5a and the case of a
returning world: `hub/decisions.md`, "Worlds that remember"; `read_distance` in step 5a:
"The galactic map" there, and `known_worlds.md` R15. That step 4 is for a threat only:
"Who is a threat" there. They differ from `reference/`.)

1. Log: `No action taken.` This is logged whether or not the signature was already in the archive. The line does not mention the archive, but the signature is catalogued all the same, in step 5.
2. Note whether the signature is **uncatalogued** at this moment, before this action adds it.
   **If the signal is a returning world (`known_world` above 0), go to step 5**, and from there through step 5a and the rest like any signal. Neither step 3 nor step 4 is reached, whatever the archive says.
3. If the signal is a threat, make a roll of `INACTION_THREAT_CHANCE` (0.35). If it succeeds, add 1 to the threats remaining, log `Inaction has allowed a latent threat to escalate!`, and go to step 5.
4. If the signal is a threat (whose roll in step 3 has then failed) **and** a civilization **and** was uncatalogued in step 2, make a roll of `SPARE_CIV_THREAT_CHANCE` (0.45). If it succeeds, add 1 to the threats remaining and log `An uncatalogued technosignature was left intact — strategic risk increased.`
5. Add the signature to the archive.
   - **5a.** If the signal is a civilization, is not a Hunter, is not an anomaly and has `known_world` 0, add it to the known worlds, with the number of the turn being ended (`known_worlds.md` R2, R3), its `read_distance` set to the distance as read. If it is a returning world, its `read_distance` is set to the distance as read instead (`known_worlds.md` R15), and nothing else of its record changes. This makes no roll and logs nothing.
6. If a Hunter is active, log `You cannot ignore a Hunter! It continues its approach.`
7. Start the next turn (`turn_and_endings.md`). This happens whether or not a Hunter is active.

What follows from this order:

- **A signal that is not a threat goes straight from step 2 to step 5.** No roll is made for a harmless civilization, whether or not it was catalogued, so `rng` is where it was when the next turn starts. In the prototype, and here until Stage 8, an uncatalogued one made the roll of step 4.
- **Step 4 is made only by a threat whose first roll failed,** as the second of its two rolls. That much is as in the prototype, where it is an `elif` after `civ.is_threat and roll`.
- At most one threat is added per action, and at most one of the two threat lines is logged.
- A roll is made only when its step is reached and its condition holds: none for a natural source, none for a harmless civilization, and none for a returning world.
- The lines logged in steps 1 to 6 belong to the turn being ended, not the one step 7 starts. (`log_message` stamps each line with the turn number at that moment.)
- **A world is added whatever the rolls gave.** A threat whose escalation succeeded in step 3 or 4 becomes a known world like one whose rolls failed. So does a civilization whose signature was catalogued already.
- A returning world never adds a threat, and is not added to the list again. Step 5a only sets its `read_distance`.
- **Step 5a comes before the next turn,** which clears what a probe or the analyzer verified (`known_worlds.md` R15). So a range verified during this visit counts: `read_distance` is then the true distance. If nothing was verified, a returning world gets the number it already had.
- `read_distance` is for the galactic map only. No rule reads it.

The number of rolls, complete:

| The signal is | Uncatalogued | Catalogued |
|---|---|---|
| a natural source | 0 | 0 |
| a harmless civilization | **0** | 0 |
| a threat that is a civilization | 1 if step 3 succeeds, otherwise 2 | 1 |
| a Hunter that is not a civilization | 1 | 1 |
| a returning world | 0 | 0 |

**A returning world and the archive.** The signature of a returning world is in the
archive already, since the post catalogued the world when it first dealt with it.
There is one rare exception (edge case 11). The rule must not rely on the archive,
for two reasons:

- A returning world is always a threat, and **a catalogued threat still makes the first roll** (step 3, 0.35). Only the second roll looks at the archive. Without the case in step 2, each return left alone could add a threat.
- The other way round, a new signal can share the signature of a known world. It is a new signal, with the rolls of one.

So the test is `known_world`, never `is_catalogued` and never a comparison of
signatures or fields.

Taking no action changes nothing else itself. Detection, resources, stability and
the count of confirmed strikes are as they were until the next turn starts. On a
returning world only `read_distance` of its record changes; `last_seen_turn` stays.

The prototype's colours, for the interface only: step 1 gray; the lines in steps
3, 4 and 6 red.

### R7. The chance of a new threat

(Follows from R6.)

| The signal is | Uncatalogued | Catalogued |
|---|---|---|
| a natural source (not a civilization, not a threat) | 0 | 0 |
| a harmless civilization (a civilization, not a threat) | **0** | **0** |
| a threat that is a civilization | 0.35 + (1 − 0.35) × 0.45 = **0.6425** | **0.35** |
| a returning world (always a civilization and a threat) | **0** | **0** |

For an uncatalogued threat the 0.6425 is made of 0.35 from the first roll and
0.65 × 0.45 = 0.2925 from the second. Nothing happens the other 0.3575 of the
time.

The first three rows are for signals with `known_world` 0. The harmless civilization's 0
differs from `reference/`, where it is 0.45 for an uncatalogued one (`hub/decisions.md`,
"Who is a threat"). The other two rows are the prototype's.

**What a rise tells.** Only a threat can add a threat here. So when the latent threats rise
after taking no action, by either line, the signal was a threat. This is accepted, since
the log line and the figure existed before; nothing is added to hide it.

"Catalogued" means before the action. An ordinary signal is never a threat
without being a civilization (`signals.md`), so these are all the ordinary cases.
Hunters are in R8.

### R8. Taking no action against a Hunter

(Source: `use_weapon`, `WeaponType.NONE` branch; `Civilization.__init__` with
`is_hunter=True`.)

R6 applies unchanged. A Hunter is always a threat, but it is a civilization only
if its origin and modulation happen to make it one (`signals.md`). So:

| The Hunter is | Uncatalogued | Catalogued |
|---|---|---|
| a civilization | 0.6425 | 0.35 |
| not a civilization | 0.35 | 0.35 |

A Hunter that is not a civilization faces the first roll and never the second,
because step 4 asks for a civilization.

The same Hunter is on the scope each turn, so the first time it is ignored its
signature is catalogued. From then on every ignored turn has a 0.35 chance of a
new threat, whichever kind it is.

The Hunter's line comes after the threat line, if there is one. The Hunter stays
and its countdown goes on. What happens when the countdown runs out, with and
without a decoy, is in `hunters.md` (R7).

**A Hunter is never added to the known worlds,** not even one that is a
civilization, however often it is ignored. Its `known_world` is always 0, so its
rolls are those of the table above.

### R9. Taking no action after reconnaissance

(Source: `hub/decisions.md`, "Reconnaissance and the intel readout"; differs from
the prototype, where reconnaissance ends the turn.)

Reconnaissance catalogues the signal and leaves it on the scope. If the player
then takes no action, the signature is already in the archive in step 2, so the
roll in step 4 is not made. **Probing or spying on a threat, even without success,
removes the 0.45 roll for leaving it alone.** A harmless civilization makes no roll with or
without reconnaissance:

| The signal is | No action at once (uncatalogued) | No action after reconnaissance |
|---|---|---|
| a natural source | 0 | 0 |
| a harmless civilization | 0 | 0 |
| a threat | 0.6425 | 0.35 |
| a returning world | 0 | 0 |

A refused probe or spy catalogues nothing and changes none of this.

**What the archive still does for the player:** a threat whose signature is in it, by
reconnaissance or from an earlier signal, adds a latent threat with a chance of 0.35 instead
of 0.6425 when it is left alone. It plays no part for any other signal.

A civilization that was probed or spied on and is then left alone becomes a known
world like any other (R6, step 5a). Reconnaissance alone adds nothing to the list.
On a returning world the probe is of no use against the escalation rolls, as there
are none. For either kind of world, a probe that succeeded makes the `read_distance` set
in step 5a the true distance; a failed probe or a spy does not (`known_worlds.md` R15).

### R10. The two counts

(Source: `_update_ui`, `catalogue_label`; `use_weapon`, success branch.)

The header shows, with both numbers as plain integers:

`Catalogued: {catalogued} · Confirmed strikes: {confirmed strikes}`

- **Catalogued** is the number of different signatures in the archive. It starts at 0 and cannot pass 75, the number of ordinary signatures (`signals.md`).
- **Confirmed strikes** starts at 0 and goes up by 1 when a strike succeeds against a civilization that is not a Hunter, threat or not. An emergency Dimensional Collapse that succeeds counts too.
- **A returning world** changes neither rule. Leaving it alone adds the same signature again, so Catalogued stays as it is (edge case 11 has the exception). A strike that destroys it raises the confirmed strikes by 1, as for any civilization. As it never returns after that, each world counts once.
- The known worlds are counted in neither number. Two known worlds may share one signature.

These do not raise the confirmed strikes: a failed strike, a strike on a natural
source, a strike on a Hunter (even one that is a civilization, and whether or not
the player has decoys), reconnaissance, and taking no action.
`weapons.md` says when in a strike the count goes up.

The rules return the two integers; the interface builds the text. The dot is a
middle dot (U+00B7).

## Numbers

All of these belong in `scripts/sim/balance.gd`.

| Name | Value | Prototype source |
|---|---|---|
| `INACTION_THREAT_CHANCE` | 0.35 | `GameConstants` |
| `SPARE_CIV_THREAT_CHANCE` | 0.45 | `GameConstants` |

Proposed names for numbers written inline:

| Proposed name | Value | Prototype source |
|---|---|---|
| `NO_ACTION_COST` | 0 | `Civilization.get_weapon_cost`, `_compute_weapon_cost` |
| `INACTION_THREATS_ADDED` | 1, for either roll | `use_weapon`, `WeaponType.NONE` branch |

Stage 8 changes neither chance, only which signals `SPARE_CIV_THREAT_CHANCE` is rolled for.

The combined chances in R7 are worked out from the first two and are not
constants of their own. The 0 of a harmless civilization and of a returning world is not a
number either: the rolls are not made.

The four constants of known worlds are in `known_worlds.md`. None is used here.

Player-facing text. Known worlds change none of it and add none here:

| Where | Text | Prototype source |
|---|---|---|
| Button | Do Nothing | `create_operations_panel` |
| Description, two lines | Log the signature to the archive and advance without firing. / Uncatalogued technosignatures may escalate if left alone. | `Technology.WEAPON_DESCRIPTIONS` |
| Log, step 1 | No action taken. | `use_weapon`, shortened (`hub/roadmap.md`, Stage 6b) |
| Log, step 3 | Inaction has allowed a latent threat to escalate! | `use_weapon` |
| Log, step 4 | An uncatalogued technosignature was left intact — strategic risk increased. | `use_weapon` |
| Log, step 6 | You cannot ignore a Hunter! It continues its approach. | `use_weapon` |
| Header | Catalogued: {n} · Confirmed strikes: {n} | `_update_ui` |

"—" is an em dash (U+2014). The "/" in the description marks a line break.

## Edge cases

1. **A catalogued threat is still dangerous.** The archive removes only the second roll. The description mentions only uncatalogued signatures and does not say that only threats escalate; keep its words.
2. **A new signal with an old signature.** If the player catalogued a harmless civilization, a different civilization with the same three values counts as catalogued, even if it is a threat, and then makes one roll instead of up to two. So leaving a harmless civilization alone can help with a later threat, and never harms.
3. **Hunters and ordinary signals share signatures.** Ignoring a Hunter catalogues that signature for later ordinary signals, and the other way round.
4. **The first encounter.** The action's own cataloguing (step 5) must not cancel its own second roll. Check before adding. This matters for a threat only.
5. **A roll of exactly 0.35 or 0.45** is not a success.
6. **No upper limit on threats remaining.** It can pass the starting number.
7. **An ending on the next turn.** Taking no action checks for no ending itself. The next turn does, and may end the game (`turn_and_endings.md`). The signature and any added threat stand.
8. **After a failed strike.** The signature is in the archive while the choice is pending, so the readout already says so. Taking no action is refused; "Wait It Out" is a separate choice with its own chances (`weapons.md`).
9. **A Hunter that arrives on the same turn as an anomaly.** The anomaly's choice is still waiting, so taking no action is refused by R5. What the player can do is for `hunters.md` and `anomalies.md`.
10. **A spy probe signal has ordinary-looking parts** (no shift, simple pattern) but an origin no ordinary signal has. No anomaly's signature ever enters the archive or counts towards it.
11. **A returning world that is not catalogued.** It needs a failed-strike choice carried over to a new civilization by the emergency teleport, and then Wait It Out, which adds the world (`weapons.md` R11) but catalogues nothing. When that world returns, its status is "Uncatalogued". Taking no action still makes no roll, and now catalogues it.
12. **A new signal with the signature of a known world,** or alike in every field, has `known_world` 0. It makes the rolls of R7 and becomes a second known world.
13. **A threat that escalates and is recorded.** With step 3 or 4 successful, the threats remaining go up by 1 and the world is on the list as well. Both consequences stand. Being on the list does not itself change the threats remaining.
14. **An ending on the next turn** leaves the world on the list, as it leaves the signature and the threat (edge case 7).
15. **A returning world replaced by a Hunter on arrival.** The signal on the scope is the Hunter, with `known_world` 0, so taking no action is R8. The world was not left alone by the player and its record is not touched here: step 5a does nothing for a Hunter, and `read_distance` stays as the return set it.
16. **A harmless civilization that shares its signature with a threat** met before or after makes no roll either way. Whether step 4 applies depends on the signal's own `is_threat`, never on its signature.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
put a signal on the scope with every field set directly; read and add to the
archive; set a Hunter active; read the threats remaining, the counts, the
turn number and the log lines with their turn numbers; set and read the known
worlds and their records (`known_worlds.md`, "How to test"); and take no action without the next turn
starting. No scene is needed.

**Fixing the rolls.** Do not subclass `RandomNumberGenerator`: its `randf` is a
native method and overriding it is not reliable. Search for a seed instead. This
helper returns the first seed whose first draws fall in the given windows:

```gdscript
func seed_for(windows: Array) -> int:
	var probe := RandomNumberGenerator.new()
	for candidate in range(1, 100000):
		probe.seed = candidate
		var fits := true
		for w in windows:
			var draw := probe.randf()
			if draw < w[0] or draw >= w[1]:
				fits = false
				break
		if fits:
			return candidate
	return -1
```

Set up the state first, then set `rng.seed` just before the action, so that the
action's rolls are the first draws. The windows used below:

| Name | First draw | Second draw |
|---|---|---|
| LOW | 0.0 to 0.35 | any |
| MID | 0.35 to 0.45 | any |
| MID-MID | 0.35 to 0.45 | 0.35 to 0.45 |
| MID-HIGH | 0.35 to 0.45 | 0.45 to 1.0 |
| LOW-LOW | 0.0 to 0.35 | 0.0 to 0.35 |

MID passes a roll of 0.45 and fails one of 0.35, so it also catches the two
constants being swapped. LOW-LOW makes both rolls succeed if they are made, so with it a
signal that adds nothing has made no roll that counts.

The next turn starts inside the action and may add log lines and draws of its
own. Check the lines stamped with the ended turn's number, the threats remaining,
the archive and the counts; the next turn changes none of these. Keep detection
at 0 so that no Hunter arrives, unless the test sets one. The next turn can change
the known worlds, by growth or a return, so T30 to T36 take the action without it.

"Natural", "harmless" and "threat" mean a set signal with those truths, as in R7,
and with `known_world` 0. "The step 1 line" is exactly `No action taken.`, with nothing
after the full stop. "**Returning**" means a threat with `known_world` 1, whose
record is number 1 on the list, first logged on turn 3, last seen on turn 6, with
the stage given and with the `read_distance` its return gave it: the reading of the signal
on the scope, `distance + range_error`, at least 1. Its range is not verified unless the
test uses a probe. The turn is 6 in T30 to T37.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R3 | Set fields; no chance in what is checked: take no action on two natural signals alike in phase, origin and modulation but not in distance and traits; then on three more, each changing one of the three | Catalogued 1 after the first two, then 2, 3, 4 |
| T2 | R3, R10 | None needed: put signatures in the archive and set confirmed strikes to 3, then New Game | Archive empty, both counts 0 |
| T3 | R4 | Success or failure of a Relativistic Strike fixed as in `weapons.md` | Signature in the archive after a success, and after a failure while the choice is pending |
| T4 | R4 | Success or failure of each reconnaissance weapon fixed as in `reconnaissance.md` | Signature in the archive in all four cases; the same signal still on the scope |
| T5 | R4 | None needed: set resources to 0 and try each weapon; then with ample resources, the Quantum Spy on a hive mind, with no upgrades owned | All refused; archive empty |
| T6 | R4 | Each choice of each anomaly in turn; the rolls in them do not matter, so any seed | Archive as it was before the choice |
| T7 | R4 | Any seed. Ample resources, a Hunter active, Advanced Decoys and Emergency Teleport owned (set directly): retrieval team, scrambler, decoy, secret police, queue a research, then the teleport | Archive empty throughout |
| T8 | R5 | None needed: take no action when (a) the game is over, (b) a failed-strike choice is pending, (c) an anomaly is waiting, (d) there is no signal | Each time: log, threats, archive, turn number and `rng.state` unchanged |
| T9 | R5, R6 | Resources set to 0, detection 5, internal stability 80, natural signal, any seed | Accepted; turn number up by 1; resources equal to one turn's income; detection still 5 |
| T10 | R6, R7 | Natural, uncatalogued, then again catalogued; LOW | No threat added; the only line is `No action taken.`, both times; catalogued |
| T11 | R6, R7 | Harmless, uncatalogued; LOW-LOW | No threat added; step 1 line only; `rng.state` unchanged; catalogued |
| T12 | R6, R7 | Harmless, catalogued; LOW-LOW | The same |
| T13 | R6, R7 | Threat, uncatalogued; LOW | One threat added, not two; step 1 line then step 3 line; no step 4 line |
| T14 | R6, R7 | Threat, uncatalogued; MID-MID | One threat added; step 1 line then step 4 line; no step 3 line |
| T15 | R6, R7 | Threat, uncatalogued; MID-HIGH | None added; step 1 line only |
| T16 | R6, R7 | Threat, catalogued; LOW, then in a fresh game MID-MID | LOW: one added, step 3 line. MID-MID: none added, since there is no second roll. |
| T17 | R7 | Statistical: 20,000 fresh uncatalogued threats, one `rng` with a fixed seed, threats added by each | Share 0.6425 ± 0.015. Same for a catalogued threat 0.35. For an uncatalogued harmless one exactly 0 of 20,000. The fixed seed makes the result repeat. |
| T18 | R6 | Two games with the same state and the same seed. In one, take no action; in the other, call `rng.randf()` the given number of times, add the signal to the known worlds if it is a civilization, then start the next turn directly | `rng.state` equal at the end. Number of draws: natural 0; catalogued harmless 0; uncatalogued harmless 0; threat with LOW 1; uncatalogued threat with MID-MID 2; catalogued threat with MID 1 |
| T19 | R6 | Turn number 6, threat, LOW | Step 1 and step 3 lines carry turn 6; the turn number is then 7 |
| T20 | R8 | Active Hunter set as not a civilization, uncatalogued, 5 turns left; MID-MID | None added; lines are step 1 then step 6; the Hunter still on the scope; the turn number up by 1 |
| T21 | R8 | The same Hunter; LOW | One added; lines are step 1, step 3, step 6 in that order |
| T22 | R8 | Active Hunter set as a civilization, uncatalogued, 5 turns left; MID-MID, then set the seed to MID-MID again and take no action again | First time one added (step 4 line, then step 6 line); second time none, because it is now catalogued |
| T23 | R9 | Harmless, uncatalogued. Use the Stealth Probe (success or failure fixed as in `reconnaissance.md`; do both), then set the seed to LOW-LOW and take no action. In a fresh game the same without the probe. | No threat added and `rng.state` unchanged by the action, all three times: the probe makes no difference |
| T24 | R9 | Threat, uncatalogued. Stealth Probe, then set the seed to MID-MID and take no action | No threat added. Without the probe the same seed adds one. |
| T25 | R9 | Threat, uncatalogued, resources 0: the probe is refused; then the seed to MID-MID and take no action | One threat added, by the second roll: a refused probe has catalogued nothing |
| T26 | R10 | Success fixed as in `weapons.md`. Successful strikes on a threat, a harmless civilization, a natural source, and a Hunter set as a civilization, one after another | Confirmed strikes 1, 2, 2, 2 |
| T27 | R10 | Fixed as in `weapons.md` and `reconnaissance.md`: a failed strike; a successful probe and spy on a threat; no action on a threat; a successful emergency collapse on a harmless civilization | Confirmed strikes unchanged by all but the last, which adds 1 |
| T28 | R1 | Collect the log lines from T20 to T22 | No line contains `<` or `[`; the texts match the table in "Numbers" exactly, so the first of each action is `No action taken.` |
| T29 | Numbers | None needed | A test reads each constant and compares it with the tables |
| T30 | R6, R7, edge case 11 | **No escalation on a returning world.** Returning, each of the three stages, its signature not in the archive and then in it; LOW-LOW, with which both rolls would succeed if they were made. Beside each, the same signal with `known_world` 0 | Returning, all six times: no threat added; only the step 1 line; `NEXT_TURN`; catalogued; `rng.state` unchanged. With `known_world` 0: one threat added every time. |
| T31 | R6, step 5a | **No second record.** The six games of T30 | One record, equal in every field to what it was before. That includes `read_distance`: nothing was verified, so step 5a sets the same number again. |
| T32 | R6, step 5a | **A civilization is added.** Threat, uncatalogued: LOW, MID-MID, MID-HIGH; threat, catalogued: MID; harmless, uncatalogued and catalogued: LOW-LOW. A fresh game each | Every time one record: number 1, `first_turn` and `last_seen_turn` 6, `EMERGING`, not destroyed, `read_distance` the signal's `distance + range_error`, at least 1, its signal equal to the one on the scope, whose `known_world` is still 0. Threats added 1, 1, 0, 0, 0, 0. The lines are those of T11 to T16 and no more. |
| T33 | R6, R8 | **Nothing else is added.** Natural, uncatalogued and catalogued; an active Hunter that is a civilization, ignored twice; an active Hunter that is not; any seed | The list is empty each time |
| T34 | R5 | None needed: each case of T8 with a threat on the scope where there is a signal; then (a) and (b) of T8 with a returning world | Refused. The list is empty; for the returning world its one record is unchanged, as step 5a is not reached. |
| T35 | R6, edge case 12 | On the list a known world, living and then in a fresh game destroyed, made from a threat; its signature in the archive. On the scope a threat equal to it in every field, `known_world` 0; LOW | One threat added; step 1 and step 3 lines; two records, numbers 1 and 2 |
| T36 | R9, R10 | Harmless, then threat, with a Stealth Probe before (success or failure fixed as in `reconnaissance.md`; do both); then no action, seed MID-MID. Then returning, the signature in the archive, confirmed strikes 2: a Stealth Probe, then no action, LOW-LOW | After the probe the list is empty, after the action it has one record; no threat added. The action makes no draw for the harmless one and one for the threat, whose second roll, which would succeed, is not made. For the returning world no threat added, Catalogued still 1, confirmed strikes still 2, one record. **`read_distance` after the action,** for the new record and for that of the returning world: after a successful probe the true distance, 50 for a returning world at distance 50; after a failed probe the reading, which for the returning world is that of its return, so its record is as before. After the probe and before the action the returning world still has the reading of its return. Its other fields are as before every time. |
| T37 | R6, step 5a | Threat, turn 6, the whole action with the next turn. By result: seeds 1, 2, 3 and so on until the next turn brings an ordinary signal with `known_world` 0; fail after 1,000 | The turn is 7 and the record's `first_turn` and `last_seen_turn` are 6. Every line of the action carries turn 6. |
| T38 | R6, R7 | **Sparing a harmless civilization costs nothing.** Seeds 1 to 1000. For each seed the nine harmless civilizations (three phases, habitable planet, complex, mathematical and broadcast), each uncatalogued in a fresh game: set the seed, take no action without the next turn. Beside each, the same signal as a threat. | Harmless, all 9,000 times: `rng.state` as it was before the action, the threats remaining as they were, the step 1 line only, `NEXT_TURN`, catalogued, one known world. Threat: `rng.state` has changed every time. What follows with the next turn is T18. |

**Existing tests that changed for known worlds** (Stage 6; done, and kept for the record):

| Test | Why |
|---|---|
| T18 | The next turn now rolls for the growth and return of a living threat on the list (`known_worlds.md` R14). The second game must have the same world on its list, or the two generators part. The number of draws of the action itself is as before. |
| `test_costs_nothing_and_leaves_the_rest_alone` in `tests/test_archive.gd` | It allows only the archive, the log and the threats to change. For its threat the known worlds change too; for its natural source they must not. |
| `test_no_action_after_a_probe` in `tests/test_rules_together.gd` | The same: it compares the whole state after a civilization is left alone. |

All other tests above stayed as they were.

**Existing tests that change for `read_distance`** (Stage 7). The whole list is in
`known_worlds.md`, "Existing tests that change". Those of taking no action:

| Test | Change |
|---|---|
| `_returning` in `tests/test_archive_known_worlds.gd`, used by T30, T31, T34 and T36 | it sets `read_distance` of the record to the reading of the signal it puts on the scope |
| `test_taking_no_action_after_a_probe` (T36) in the same file | a returning world whose probe succeeded ends with `read_distance` 50, its true distance; after a failed probe the record is as before |
| `test_costs_nothing_and_leaves_the_rest_alone` in `tests/test_archive.gd`, `test_no_action_after_a_probe` in `tests/test_rules_together.gd` | `read_distance` in the record expected |

**What changes for the shorter line** (Stage 6b). The text is in `take_no_action` in
`scripts/sim/archive.gd`; nothing else in `scripts/sim/` holds it. These tests in
`tests/` have the former text and get the new one. Nothing else in them changes.

| File | Where |
|---|---|
| `test_archive.gd` | the constant `LOGGED`; the tests of T10 to T16, T20 to T22 and T28 use it |
| `test_known_worlds_support.gd` | the constant `NO_ACTION`, also used by `test_archive_known_worlds.gd` (T30 to T37), `test_known_worlds.gd` and `test_known_worlds_acting.gd` |
| `test_rules_together.gd`, `test_hunters.gd`, `test_turn.gd`, `test_full_run.gd` | the constant `NO_ACTION` in each |
| `test_game.gd` | the text itself, in one test |

The recording of the replay is made in Stage 7b and has the present text
(`turn_and_endings.md` R9). Tests of the interface are
named in `main_screen.md`.

### Existing tests that change for Stage 8b

No rule of this spec changes, and no words of a test above. Since Stage 8b a hit on a harmless
civilization makes one more roll and costs no stability (`weapons.md` R9), so one test needs
another draw. `weapons.md` has the same row, since the test is in `test_strikes.gd`.

| File and test | Why | What it becomes |
|---|---|---|
| `test_strikes.gd`: `test_confirmed_strikes_after_a_miss_and_an_emergency_collapse` (T27) | its emergency collapse hits a harmless civilization, and it expects internal stability 75 and the log line that is gone | the new roll, 0.5 or more, stands after the salvage among the draws; internal stability does not change; the line on limited strategic value is the last. Confirmed strikes as before |

### Existing tests that change for Stage 8

Found by running all tests against a draft in which only step 4 of R6 was changed. No test is
weakened or removed. Tests that change for the limit of a threat or for the starting threats
belong to `signals.md` and `turn_and_endings.md`; those of known worlds are in
`known_worlds.md`.

| File and test | Why | Change |
|---|---|---|
| `test_archive.gd`: `test_harmless` (T11, T12) | an uncatalogued harmless civilization added a threat with MID | T11 and T12 above. The constant `HIGH` is no longer needed; `LOW_LOW` is new. |
| `test_archive.gd`: `test_share_of_threats_added` (T17) | the share 0.45 of a harmless one | exactly 0 |
| `test_archive.gd`: `test_number_of_draws` (T18) | 1 draw for an uncatalogued harmless one | 0 |
| `test_archive_known_worlds.gd`: `test_a_civilization_left_alone_is_added_whatever_the_rolls_give` (T32) | the harmless rows with MID and HIGH | one uncatalogued and one catalogued, both LOW-LOW, no threat added, the step 1 line only |
| `test_archive_known_worlds.gd`: `test_taking_no_action_after_a_probe` (T36) | it passes, but its MID leaves the second draw open and so does not show that no second roll is made | MID-MID, and the number of draws |
| `test_reconnaissance.gd`: `test_no_action_after_reconnaissance` (T23 to T25) | a harmless one added a threat without the probe, and after a refusal | T23 and T25 above |
| `test_turn.gd`: `test_rolls_of_taking_no_action` (T18) | 1 draw for an uncatalogued harmless one | 0 |
| `test_turn_facts.gd` and `test_turn_report.gd`: `test_t6_a_spared_signal_is_not_told` in each (`turn_report.md` T6) | the pair "a rise" has a harmless civilization that adds a threat, which cannot happen now | without a rise the harmless one has no draw before those of the next turn, and the two reports are still equal. With a rise only the threat is left, with its own expected report. |
| `test_turn_facts.gd` and `test_turn_report.gd`: `test_t9_worlds_that_broadcast` in each; `test_turn_report_in_play.gd`: `test_t9_a_broadcast` (`turn_report.md` T9) | they spare a harmless civilization, and the first entry of their draws was its roll | that entry is left out. What they expect stays. |
| `test_turn_facts.gd`, `test_turn_report.gd`, `test_turn_report_in_play.gd`, `test_turn_report_panel.gd`: any other test that puts a draw against escalation (`NOTHING_ESCALATES`) first for an uncatalogued harmless one | it passes, but its first draw is now one of the next turn | the entry is left out |
| `test_app.gd`: `test_t19_main_menu_and_another_run`, `test_t24_without_a_track_list` (`title_screen.md` T19, T24) | the second run goes on with the generator of the first, which now makes other draws. It then opened with an anomaly, whose line the expected log does not have. | the expected log of turn 1 may have the line of an anomaly before `Income: +7 res.`; the heading and the income line are still required, and nothing else is allowed |

T38 is new in `test_archive.gd`.

### Stage 8 in the roadmap

| Acceptance line | Rules | Tests |
|---|---|---|
| Sparing a harmless civilization costs nothing: the second roll is made only for a threat that is a civilization, was uncatalogued, and whose first roll failed | R6, step 4; R7; R9 | T11, T12, T17, T23, T32, T38 for the harmless one; T13 to T16, T24, T25 for the threat |
| For a signal that is not a threat no roll is made at all | R6, the table of rolls | T10, T11, T12, T18, T38; the order of the draws of a turn: `turn_and_endings.md` |
| The log line of that roll is unchanged | R6, step 4; Numbers | T14, T28 |

## Differences from the prototype

1. **Reconnaissance no longer ends the turn**, so the player can take no action on a signal already catalogued by a probe or spy (R9). (`hub/decisions.md`, "Reconnaissance and the intel readout".)
2. **Reconnaissance never raises the confirmed strikes.** In the prototype `use_weapon` counts a successful probe or spy on a civilization as a strike. The decision says these weapons "gather intelligence and nothing else".
3. **Taking no action during an anomaly is refused by the rules.** In the prototype only the hidden buttons prevent it; `use_weapon` itself would accept it, catalogue the anomaly and move on. No player can tell the difference. The refusal keeps the rules right without an interface.
4. **Plain values instead of HTML**; the words are the prototype's. (`hub/decisions.md`, "Rules never return markup".)
5. **Random sequences need not match Python's**, only the rules and probabilities. (`hub/decisions.md`, "Randomness is injected".)
6. **A civilization left alone is recorded as a known world** (R6, step 5a). In the prototype it is gone for good. (`hub/decisions.md`, "Worlds that remember".)
7. **A known world can be on the scope again, and leaving it alone then makes no escalation roll** (R6, R7). The prototype has no such signal. (The same decision: "Sparing a returning world does not repeat the escalation rolls.") Of its record only `read_distance` is set again, for the galactic map (R6, step 5a). (`hub/decisions.md`, "The galactic map".)
8. **The line of taking no action is shorter** (R6, step 1). After `No action taken.` the prototype has a second sentence, about the archive. What is catalogued, and when, is the same. (`hub/roadmap.md`, Stage 6b.)
9. **A harmless civilization left alone makes no roll and adds no threat** (R6, step 4; R7). In the prototype an uncatalogued one adds a threat with a chance of 0.45. (`hub/decisions.md`, "Who is a threat".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. *No longer applies since Stage 8.* It asked whether a probe should make a harmless civilization safe to leave alone. It is safe without one. For a threat, a probe or spy still removes the second roll (R9), as reconnaissance catalogues.
2. **After reconnaissance the readout of the same signal says "Catalogued — prior encounter on record"**, although the encounter is the present one. Default: keep it; the status is looked up at each reading (`signals.md`).
3. **Should a catalogued signature protect the player from a different civilization that shares it?** Default: yes, as in the prototype. Only nine signatures belong to civilizations (three phases, one origin, three modulations), so in a long game the second roll of a threat stops mattering.
4. **Should the description say that threats can escalate even when catalogued?** Default: no; keep the prototype's words.
5. **"Confirmed strikes" counts harmless civilizations as well as threats**, so it is not the number of threats removed. Default: keep it, as in the prototype.
6. **Should the button's description mention known worlds?** It says that uncatalogued technosignatures may escalate if left alone. A spared threat can now also return, catalogued or not, and a returning world does not escalate in this way. Default: no; keep the words. The field manual explains known worlds (`field_manual.md`).
7. **Should the log say that a civilization was added to the known worlds?** The line would tell the player at once that the signal was a civilization. The list tells it anyway (`known_worlds.md`, Open question 3). Default: no line.
