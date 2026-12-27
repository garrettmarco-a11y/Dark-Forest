# The archive and taking no action

The archive of signatures the player has dealt with, what adds to it, and the
"Do Nothing" action: leaving a signal alone and what that can cost.

Written from `reference/darkforest.py`. `hub/decisions.md` overrides the
prototype.

Owned by other specs, and only referred to here:

- `signals.md`: how a signal is generated, its fields, and the readout, including the archive status line.
- `weapons.md`: strikes, their refusals and outcomes, and the failed-strike choice.
- `reconnaissance.md`: the Stealth Probe and the Quantum Spy.
- `hunters.md`: when a Hunter appears, how long it stays, how it ends.
- `anomalies.md`: ghost signal, spy probe, tomb world and their choices.
- `turn_and_endings.md`: everything the next turn does, and the endings.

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

Pressing it logs the signal, may add one to the latent threats, and brings the
next signal. A run of the log might read:

```
Turn 6: No action taken. Signal logged to archive.
Turn 6: An uncatalogued technosignature was left intact — strategic risk increased.
```

The player is told that a threat was added, but not which signals were safe:
when nothing is added there is no second line, whether the signal was natural or
the player was lucky.

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below).
- Rules return plain values, never markup. Log lines are plain text with the prototype's words. (`hub/decisions.md`)
- "A roll of `CHANCE`" is one call, `rng.randf() < CHANCE`. Strictly less than.
- "The signal" is the one on the scope (`current_civ` in the prototype).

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
new turn.

Otherwise it is always allowed. It costs 0 resources, so it is never refused for
want of resources, and the "ineffective" refusal does not apply to it
(`Civilization.get_weapon_cost` gives it cost 0 and effectiveness 0, and
`use_weapon` skips both checks for `WeaponType.NONE`). It is allowed after
reconnaissance on the same signal (`hub/decisions.md`).

### R6. Taking no action, in order

(Source: `use_weapon`, `WeaponType.NONE` branch.)

1. Log: `No action taken. Signal logged to archive.` This is logged even if the signature was already in the archive.
2. Note whether the signature is **uncatalogued** at this moment, before this action adds it.
3. If the signal is a threat, make a roll of `INACTION_THREAT_CHANCE` (0.35). If it succeeds, add 1 to the threats remaining, log `Inaction has allowed a latent threat to escalate!`, and go to step 5.
4. If the signal is a civilization **and** was uncatalogued in step 2, make a roll of `SPARE_CIV_THREAT_CHANCE` (0.45). If it succeeds, add 1 to the threats remaining and log `An uncatalogued technosignature was left intact — strategic risk increased.`
5. Add the signature to the archive.
6. If a Hunter is active, log `You cannot ignore a Hunter! It continues its approach.`
7. Start the next turn (`turn_and_endings.md`). This happens whether or not a Hunter is active.

What follows from this order:

- A signal that is not a threat goes straight from step 2 to step 4.
- **Step 4 is still reached by a threat whose first roll failed.** In the prototype it is an `elif` after `civ.is_threat and roll`, so it is skipped only when the first roll was made and succeeded, not whenever the signal is a threat.
- At most one threat is added per action, and at most one of the two threat lines is logged.
- A roll is made only when its step is reached: none for a natural source, and none for a catalogued harmless civilization.
- The lines logged in steps 1 to 6 belong to the turn being ended, not the one step 7 starts. (`log_message` stamps each line with the turn number at that moment.)

Taking no action changes nothing else itself. Detection, resources, stability and
the count of confirmed strikes are as they were until the next turn starts.

The prototype's colours, for the interface only: step 1 gray; the lines in steps
3, 4 and 6 red.

### R7. The chance of a new threat

(Follows from R6.)

| The signal is | Uncatalogued | Catalogued |
|---|---|---|
| a natural source (not a civilization, not a threat) | 0 | 0 |
| a harmless civilization (a civilization, not a threat) | **0.45** | 0 |
| a threat that is a civilization | 0.35 + (1 − 0.35) × 0.45 = **0.6425** | **0.35** |

For an uncatalogued threat the 0.6425 is made of 0.35 from the first roll and
0.65 × 0.45 = 0.2925 from the second. Nothing happens the other 0.3575 of the
time.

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

### R9. Taking no action after reconnaissance

(Source: `hub/decisions.md`, "Reconnaissance and the intel readout"; differs from
the prototype, where reconnaissance ends the turn.)

Reconnaissance catalogues the signal and leaves it on the scope. If the player
then takes no action, the signature is already in the archive in step 2, so the
uncatalogued roll in step 4 is not made. **Probing or spying on a signal, even
without success, removes the 0.45 roll for leaving it alone:**

| The signal is | No action at once (uncatalogued) | No action after reconnaissance |
|---|---|---|
| a natural source | 0 | 0 |
| a harmless civilization | 0.45 | 0 |
| a threat | 0.6425 | 0.35 |

A refused probe or spy catalogues nothing and changes none of this.

### R10. The two counts

(Source: `_update_ui`, `catalogue_label`; `use_weapon`, success branch.)

The header shows, with both numbers as plain integers:

`Catalogued: {catalogued} · Confirmed strikes: {confirmed strikes}`

- **Catalogued** is the number of different signatures in the archive. It starts at 0 and cannot pass 75, the number of ordinary signatures (`signals.md`).
- **Confirmed strikes** starts at 0 and goes up by 1 when a strike succeeds against a civilization that is not a Hunter, threat or not. An emergency Dimensional Collapse that succeeds counts too.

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

The combined chances in R7 are worked out from the first two and are not
constants of their own.

Player-facing text:

| Where | Text | Prototype source |
|---|---|---|
| Button | Do Nothing | `create_operations_panel` |
| Description, two lines | Log the signature to the archive and advance without firing. / Uncatalogued technosignatures may escalate if left alone. | `Technology.WEAPON_DESCRIPTIONS` |
| Log, step 1 | No action taken. Signal logged to archive. | `use_weapon` |
| Log, step 3 | Inaction has allowed a latent threat to escalate! | `use_weapon` |
| Log, step 4 | An uncatalogued technosignature was left intact — strategic risk increased. | `use_weapon` |
| Log, step 6 | You cannot ignore a Hunter! It continues its approach. | `use_weapon` |
| Header | Catalogued: {n} · Confirmed strikes: {n} | `_update_ui` |

"—" is an em dash (U+2014). The "/" in the description marks a line break.

## Edge cases

1. **A catalogued threat is still dangerous.** The archive removes only the second roll. The description mentions only uncatalogued signatures; keep its words.
2. **A new signal with an old signature.** If the player catalogued a harmless civilization, a different civilization with the same three values counts as catalogued, even if it is a threat.
3. **Hunters and ordinary signals share signatures.** Ignoring a Hunter catalogues that signature for later ordinary signals, and the other way round.
4. **The first encounter.** The action's own cataloguing (step 5) must not cancel its own second roll. Check before adding.
5. **A roll of exactly 0.35 or 0.45** is not a success.
6. **No upper limit on threats remaining.** It can pass the starting number.
7. **An ending on the next turn.** Taking no action checks for no ending itself. The next turn does, and may end the game (`turn_and_endings.md`). The signature and any added threat stand.
8. **After a failed strike.** The signature is in the archive while the choice is pending, so the readout already says so. Taking no action is refused; "Wait It Out" is a separate choice with its own chances (`weapons.md`).
9. **A Hunter that arrives on the same turn as an anomaly.** The anomaly's choice is still waiting, so taking no action is refused by R5. What the player can do is for `hunters.md` and `anomalies.md`.
10. **A spy probe signal has ordinary-looking parts** (no shift, simple pattern) but an origin no ordinary signal has. No anomaly's signature ever enters the archive or counts towards it.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
put a signal on the scope with every field set directly; read and add to the
archive; set a Hunter active; and read the threats remaining, the counts, the
turn number and the log lines with their turn numbers. No scene is needed.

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
| HIGH | 0.45 to 1.0 | any |
| MID-MID | 0.35 to 0.45 | 0.35 to 0.45 |
| MID-HIGH | 0.35 to 0.45 | 0.45 to 1.0 |

MID passes a roll of 0.45 and fails one of 0.35, so it also catches the two
constants being swapped.

The next turn starts inside the action and may add log lines and draws of its
own. Check the lines stamped with the ended turn's number, the threats remaining,
the archive and the counts; the next turn changes none of these. Keep detection
at 0 so that no Hunter arrives, unless the test sets one.

"Natural", "harmless" and "threat" mean a set signal with those truths, as in R7.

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
| T10 | R6, R7 | Natural, uncatalogued, then again catalogued; LOW | No threat added; only the step 1 line; catalogued |
| T11 | R6, R7 | Harmless, uncatalogued; MID, then in a fresh game HIGH | MID: one threat added, step 1 line then step 4 line. HIGH: none, step 1 line only. Catalogued both times. |
| T12 | R6, R7 | Harmless, catalogued; LOW | No threat added |
| T13 | R6, R7 | Threat, uncatalogued; LOW | One threat added, not two; step 1 line then step 3 line; no step 4 line |
| T14 | R6, R7 | Threat, uncatalogued; MID-MID | One threat added; step 1 line then step 4 line; no step 3 line |
| T15 | R6, R7 | Threat, uncatalogued; MID-HIGH | None added; step 1 line only |
| T16 | R6, R7 | Threat, catalogued; LOW, then in a fresh game MID-MID | LOW: one added, step 3 line. MID-MID: none added, since there is no second roll. |
| T17 | R7 | Statistical: 20,000 fresh uncatalogued threats, one `rng` with a fixed seed, threats added by each | Share 0.6425 ± 0.015. Same for a catalogued threat 0.35 and an uncatalogued harmless one 0.45. The fixed seed makes the result repeat. |
| T18 | R6 | Two games with the same state and the same seed. In one, take no action; in the other, call `rng.randf()` the given number of times, then start the next turn directly | `rng.state` equal at the end. Number of draws: natural 0; catalogued harmless 0; uncatalogued harmless 1; threat with LOW 1; uncatalogued threat with MID-MID 2; catalogued threat with MID 1 |
| T19 | R6 | Turn number 6, threat, LOW | Step 1 and step 3 lines carry turn 6; the turn number is then 7 |
| T20 | R8 | Active Hunter set as not a civilization, uncatalogued, 5 turns left; MID-MID | None added; lines are step 1 then step 6; the Hunter still on the scope; the turn number up by 1 |
| T21 | R8 | The same Hunter; LOW | One added; lines are step 1, step 3, step 6 in that order |
| T22 | R8 | Active Hunter set as a civilization, uncatalogued, 5 turns left; MID-MID, then set the seed to MID-MID again and take no action again | First time one added (step 4 line, then step 6 line); second time none, because it is now catalogued |
| T23 | R9 | Harmless, uncatalogued. Use the Stealth Probe (success or failure fixed as in `reconnaissance.md`; do both), then set the seed to LOW and take no action | No threat added. Without the probe the same seed adds one. |
| T24 | R9 | Threat, uncatalogued. Stealth Probe, then set the seed to MID-MID and take no action | No threat added. Without the probe the same seed adds one. |
| T25 | R9 | Harmless, resources 0: the probe is refused; then the seed to LOW and take no action | One threat added |
| T26 | R10 | Success fixed as in `weapons.md`. Successful strikes on a threat, a harmless civilization, a natural source, and a Hunter set as a civilization, one after another | Confirmed strikes 1, 2, 2, 2 |
| T27 | R10 | Fixed as in `weapons.md` and `reconnaissance.md`: a failed strike; a successful probe and spy on a threat; no action on a threat; a successful emergency collapse on a harmless civilization | Confirmed strikes unchanged by all but the last, which adds 1 |
| T28 | R1 | Collect the log lines from T20 to T22 | No line contains `<` or `[`; the texts match the table in "Numbers" exactly |
| T29 | Numbers | None needed | A test reads each constant and compares it with the tables |

## Differences from the prototype

1. **Reconnaissance no longer ends the turn**, so the player can take no action on a signal already catalogued by a probe or spy (R9). (`hub/decisions.md`, "Reconnaissance and the intel readout".)
2. **Reconnaissance never raises the confirmed strikes.** In the prototype `use_weapon` counts a successful probe or spy on a civilization as a strike. The decision says these weapons "gather intelligence and nothing else".
3. **Taking no action during an anomaly is refused by the rules.** In the prototype only the hidden buttons prevent it; `use_weapon` itself would accept it, catalogue the anomaly and move on. No player can tell the difference. The refusal keeps the rules right without an interface.
4. **Plain values instead of HTML**; the words are the prototype's. (`hub/decisions.md`, "Rules never return markup".)
5. **Random sequences need not match Python's**, only the rules and probabilities. (`hub/decisions.md`, "Randomness is injected".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Is it intended that a probe or spy, even a failed one, makes a harmless civilization entirely safe to leave alone?** Default: yes. It follows from the decision that reconnaissance catalogues. It gives the probe a second use, as a way to pay to avoid the 0.45 roll.
2. **After reconnaissance the readout of the same signal says "Catalogued — prior encounter on record"**, although the encounter is the present one. Default: keep it; the status is looked up at each reading (`signals.md`).
3. **Should a catalogued signature protect the player from a different civilization that shares it?** Default: yes, as in the prototype. Only nine signatures belong to civilizations (three phases, one origin, three modulations), so in a long game the 0.45 roll stops mattering.
4. **Should the description say that threats can escalate even when catalogued?** Default: no; keep the prototype's words.
5. **"Confirmed strikes" counts harmless civilizations as well as threats**, so it is not the number of threats removed. Default: keep it, as in the prototype.
