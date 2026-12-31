# Internal security

Internal stability, what it does to detection, and the five internal security
actions: scramblers, secret police, retrieval team, decoy and emergency teleport.

Written from `reference/darkforest.py`. `hub/decisions.md` overrides the
prototype.

Owned by other specs, and only referred to here:

- `hunters.md`: when a Hunter appears, how long it stays, how it ends, and how a decoy or a teleport affects it in full.
- `research_and_upgrades.md`: the upgrades Advanced Decoys and Emergency Teleport, their prices, and how they come to be owned.
- `turn_and_endings.md`: the order of events within a turn, and the endings.
- `weapons.md`: strikes, what a hit brings, and the failed-strike choice. None of it changes stability.
- `anomalies.md`: the anomalies and their choices, and the stability lost through the tomb world.
- `main_screen.md`: what the screen shows of all this, word for word.

## What the player sees and does

A bar headed **Internal Stability** reads `80%` at the start. It falls a little on
most turns. Below 80, each new turn raises detection and says so in the log, under
the heading of that turn:

```
Turn 9
Low internal stability increased detection level by 0.7!
```

The **Internal Security** panel has a list of buttons. The line beside each button
gives its cost and, where there is something to tell, what the player has already:
the scrambler level, whether the secret police are active, the number of teams
(R14). The decoys have one line of their own.

| Button | Cost | What it does |
|---|---|---|
| Upgrade Scramblers | 75 | Weakens the effect of low stability on detection. Three levels. |
| Secret Police | 150 | Stability +20 once, and slower decay from then on. Once per game. |
| Retrieval Team | 50 | 60% chance to bring back 20 to 80 resources. Any number of times. |
| Build Decoy | 100 | Adds a decoy, which saves the player when a Hunter's time runs out. Any number of times, once Advanced Decoys is owned. |
| Emergency Teleport | 250 | Shakes off an active Hunter, for 20 stability. Once per game, once Emergency Teleport is owned. |

The first four do not use up the turn. The teleport brings the next turn at once.

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below).
- Rules return plain values, never markup. Log lines are plain text with the prototype's words (`hub/decisions.md`). One differs in its number only: the penalty line drops a `.0` (R5).
- "Uniform integer a to b" includes both ends: `rng.randi_range(a, b)`.
- "Stability" means internal stability. Universe stability is a different number and nothing here touches it.
- A log line belongs to the turn in progress when it is logged.
- "Owned" means the upgrade's project has finished (`research_and_upgrades.md` R7). Its condition here is met from that moment, and the player does nothing more for it. A project that is queued or in progress is not enough. This differs from the prototype's research economy (`hub/decisions.md`, "One resource").

### R2. What is kept

(Source: `DefenseSystems.__init__`, `GameConstants`, `_init_game_state`.)

| Field | Type | At the start of a game |
|---|---|---|
| `internal_stability` | int, 0 to 100 | 80 |
| `scrambler_level` | int, 0 to 3 | 0 |
| `secret_police_active` | bool | false |
| `retrieval_teams` | int | 1 |
| `decoys` | int, 0 or more | 0 |
| `teleport_used` | bool | false |

New Game sets all six back to these values.

`retrieval_teams` is always 1. Nothing in the prototype changes it and no rule
reads it; it is only shown. It is not a limit on the retrieval team action.

### R3. What changes stability

Stability is always a whole number. Every loss stops at 0 and the gain stops at
100. Reaching 0 is not an ending and has no effect beyond the penalty in R5.

| Cause | Change | Source |
|---|---|---|
| Decay, each turn from turn 2, without the secret police | −1, −2 or −3 (R6) | `_process_turn_events` |
| Decay, each turn from turn 2, with the secret police active | 0 or −1 (R6) | `hub/decisions.md`, "The oddities, settled" |
| Establishing the secret police | +20 (R9) | `establish_secret_police` |
| Emergency teleport | −20 (R12) | `emergency_teleport` |
| The tomb world | in `anomalies.md` | `handle_event_choice` |

The secret police are the only thing that ever raises it.

**No strike changes stability,** whatever it hits and whether it hits or misses. This
differs from `reference/` (`use_weapon`), and from this game before Stage 8b, where a hit on a
harmless civilization took 5. Such a hit may now add a latent threat instead
(`weapons.md` R9; `hub/decisions.md`, "A strike that is seen").

### R4. The stability step of a turn

(Source: the end of `_process_turn_events`.)

Every turn has one stability step: **first the penalty (R5), then the decay
(R6).** So a turn's penalty is worked out from stability as it was before that
turn's decay. This holds with and without the secret police.

It is the last thing that happens to the state in a new turn before the ending
check. In particular it comes after the check for a Hunter's arrival. The full
order is in `turn_and_endings.md`.

### R5. The detection penalty

(Source: `DefenseSystems.calculate_detection_penalty`; `_process_turn_events` for
applying and logging it.)

1. If stability is 80 or more, the penalty is 0.
2. Otherwise it is (80 − stability) / 20 − 0.5 × scrambler level, and never less than 0.
3. If the penalty is more than 0, add it to detection, to at most 100, and log `Low internal stability increased detection level by {penalty}!`, for example `Low internal stability increased detection level by 1!` or `Low internal stability increased detection level by 1.9!`
4. If it is 0, change nothing and log nothing.

| Stability | Scramblers 0 | 1 | 2 | 3 |
|---|---|---|---|---|
| 80 (or more) | 0 | 0 | 0 | 0 |
| 79 | 0.05 | 0 | 0 | 0 |
| 60 | 1 | 0.5 | 0 | 0 |
| 40 | 2 | 1.5 | 1 | 0.5 |
| 20 | 3 | 2.5 | 2 | 1.5 |
| 0 | 4 | 3.5 | 3 | 2.5 |

What follows from the formula:

- Each scrambler level is worth 10 points of stability: there is no penalty at 80 or more with level 0, 70 or more with level 1, 60 or more with level 2, 50 or more with level 3.
- The largest penalty is 4 a turn.
- **The penalty is a fraction, and so detection is a fractional number.** Keep detection as a `float` and add the penalty unrounded. In GDScript, dividing two ints drops the fraction, so divide by `20.0`.
- The rule has no turn condition. Turn 1 has no penalty only because stability is then 80.
- The secret police do not stop the penalty or make it smaller. They only slow the decay.
- Everything that compares detection with a limit uses the unrounded number: 99.95 is not 100.

**What is shown.** `{penalty}` is the penalty rounded to one decimal place, and then
a trailing `.0` is dropped: 1 is shown as `1`, 1.9 as `1.9` and 0.05 as `0.1`. It is
the whole penalty even when detection was stopped at 100. Only the text is rounded,
never the penalty that is added.

**First the rounding.** It is that of the prototype's `f"{detection_penalty:.1f}"`:
the exact value of the 64-bit float, rounded to the nearest tenth, and an exact half
to the even tenth. So 0.25 is `0.2` and 0.75 is `0.8`. **Then the `.0`,** which is
dropped from the rounded result and not judged from the penalty itself: at
stability 39 with level 0 the penalty is 2.05, which is rounded to `2.0` and so shown
as `2`. (`hub/roadmap.md`, Stage 6b; it differs from `reference/`, which keeps the
`.0`.) Two things decide the last digit:

- **Work the penalty out in the prototype's order**, `(80 - stability) / 20.0 - scrambler_level * 0.5`. Most of these fractions have no exact float, and the last digit depends on which side of the half the result falls. At stability 51 with level 0 the penalty is a hair under 1.45 and reads `1.4`; at stability 31 with level 2 it is a hair over and reads `1.5`.
- **Do not use GDScript's `"%.1f" % penalty`.** It leaves the rounding to the platform. Godot 4.8 on Windows gives a different text from the prototype in 17 of the 260 cases, for example `0.3` for 0.25 and `1.5` at stability 51 with level 0.

This function uses whole numbers only, so it gives the same text on every
platform. Its rounding was compared with the prototype's expression for every
stability and scrambler level that has a penalty, and is the same in all 260. In 28
of them the prototype's text ends in `.0` and this one does not; the other 232 texts
are the same. `NumberFormat` of `main_screen.md` R3 is not used here, since it rounds
with `"%.1f"`.

```gdscript
# For 0 and for penalties from 0.05 to 4.0. Multiplying by 2^57 is exact.
func penalty_text(penalty: float) -> String:
	var one := 1 << 57
	var scaled := int(penalty * float(one)) * 10
	var tenths := scaled >> 57
	var rest := scaled & (one - 1)
	var half := one >> 1
	if rest > half or (rest == half and tenths % 2 == 1):
		tenths += 1
	if tenths % 10 == 0:
		return "%d" % (tenths / 10)
	return "%d.%d" % [tenths / 10, tenths % 10]
```

**No penalty is shown as zero.** None is shown as `0.0` today either: the smallest
penalty there is, 0.05, reads `0.1`, and a penalty of 0 logs no line. Asked for the
text of 0 directly, the function gives `0`, where it gave `0.0`.

The detection meter shows detection with the fraction dropped, `int(detection)`:
99.95 reads 99 (source: `_update_ui`).

### R6. Decay

(Source: `_process_turn_events` for the decay without the secret police;
`hub/decisions.md`, "The oddities, settled", for the decay with them.)

After the penalty, if the turn number is `STABILITY_DECAY_FIRST_TURN` (2) or
more, make one roll and subtract it from stability, to not less than 0:

| Secret police | Roll | Result |
|---|---|---|
| not active | `rng.randi_range(STABILITY_DECAY_MIN, STABILITY_DECAY_MAX)` | 1, 2 or 3, with equal chance |
| active | `rng.randi_range(SECRET_POLICE_DECAY_MIN, SECRET_POLICE_DECAY_MAX)` | 0 or 1, with equal chance |

- **On turn 1 there is no decay and no roll,** with or without the secret police.
- **From turn 2 on there is exactly one roll a turn,** with or without them. It is the only roll in the stability step.
- Which roll is made depends on whether the secret police are active when the step runs. Established during a turn, they count from the next turn's step.
- A roll of 0 leaves stability as it is.
- At stability 0 the roll is still made and changes nothing.
- Decay is not logged, whatever the roll.

The roll with the secret police differs from `reference/`, where they stop the
decay and its roll for the rest of the game.

So in a game without the secret police, where nothing else touches stability:
turn 1 leaves it at 80; turn 2 has no penalty and leaves it at 77 to 79; the first
penalty, 0.05 to 0.15, comes on turn 3.

### R7. When the five actions are allowed

(Source: `_update_internal_security_ui`, which looks at neither
`pending_failure_resolution` nor `active_event`.)

| Situation | Scramblers, police, retrieval, decoy | Teleport |
|---|---|---|
| An ordinary signal on the scope | allowed | refused, as there is no Hunter |
| A Hunter on the scope | allowed | allowed |
| A failed-strike choice pending, no Hunter active | allowed | refused, as there is no Hunter |
| A failed-strike choice pending against the Hunter | allowed | allowed (R13) |
| An anomaly on the scope, no Hunter active | allowed | refused, as there is no Hunter |
| A Hunter that arrived on the same turn as an anomaly | allowed | allowed (edge case 9) |
| The game is over | **refused** | **refused** |

"Allowed" means that the situation does not prevent it; each action's own
conditions still apply.

After the game is over each action is refused silently: no log line and no
change. The prototype holds this only in the interface: the buttons are disabled
in `_update_internal_security_ui` and the end-of-game overlay covers them. Here
it is a rule.

**Every refusal.** A refused action costs nothing, makes no roll and changes no
state. At most one line is logged: that of the first check that fails, in the
order given for each action. Resources exactly equal to a cost are enough.

**Asking without acting.** The rules let a caller ask whether an action would be
refused, and why, without attempting it and without logging. The interface uses
this for its buttons (R14).

**Actions that do not end the turn.** After scramblers, secret police, a
retrieval team or a decoy, the turn number, the signal on the scope, its intel, a
pending choice and a Hunter's countdown are as before. Nothing that belongs to a
new turn happens and no ending is checked. There is no limit on how many of these
actions are taken in one turn.

### R8. Scramblers

(Source: `upgrade_scramblers`.)

| # | Refused when | Log line |
|---|---|---|
| 1 | the game is over | none |
| 2 | the scrambler level is 3 | `Signal scramblers are at maximum level.` |
| 3 | resources are less than 75 | `Not enough resources.` |

At maximum level with too few resources, only the maximum-level line appears.

Otherwise: subtract 75 from resources, add 1 to the scrambler level, log `Signal
scramblers upgraded.` Every level costs the same, 225 for all three. The level
counts from the next turn's stability step. It does not change stability.

### R9. Secret police

(Source: `establish_secret_police`.)

| # | Refused when | Log line |
|---|---|---|
| 1 | the game is over | none |
| 2 | the secret police are already active | `Secret police are already active.` |
| 3 | resources are less than 150 | `Not enough resources.` |

Already active with too few resources, only the already-active line appears.

Otherwise: subtract 150 from resources, make the secret police active, add 20 to
stability, to at most 100, and log `Secret police established. Internal stability
increased.`

They stay active for the rest of the game. From the next turn's stability step on
they slow the decay to 0 or 1 a turn (R6). They change nothing else: losses
from strikes, the tomb world and the teleport are unchanged.

### R10. Retrieval team

(Source: `deploy_retrieval_team`.)

| # | Refused when | Log line |
|---|---|---|
| 1 | the game is over | none |
| 2 | resources are less than 50 | `Not enough resources.` |

Otherwise, in this order:

1. Subtract 50 from resources.
2. Roll `rng.randf() < 0.6`.
3. If it succeeds, the amount is a uniform integer 20 to 80. Add it to resources and log `Retrieval team recovered materials worth {amount} resources!`, with the amount as a whole number.
4. If it fails, make no second roll and log `Retrieval team found nothing of value.`

It can be repeated as often as the player can pay, also within one turn. The net
result is between −30 and +30 on success and −50 on failure, on average −20.
Nothing done earlier in the game affects it, although the tooltip speaks of
"prior operations".

### R11. Decoy

(Source: `build_decoy`; check 2 from `_update_internal_security_ui`.)

| # | Refused when | Log line |
|---|---|---|
| 1 | the game is over | none |
| 2 | Advanced Decoys is not owned | none |
| 3 | resources are less than 100 | `Not enough resources to build a decoy.` |

Otherwise: subtract 100 from resources, add 1 to the decoys, log `Constructed one
high-energy decoy.`

There is no maximum. A decoy can be built with or without a Hunter active.

**What it is for.** When an active Hunter's countdown runs out and the player has
a decoy, one decoy is spent, the Hunter leaves, detection does not change by it,
and the game goes on. So a decoy built while a Hunter is active still counts
against that Hunter. A strike that hits a Hunter destroys it and spends no decoy.
`hunters.md` (R7, R8) owns this rule. It differs from `reference/`, where a
successful strike on a Hunter spent the decoy and the Hunter stayed.

In the prototype `build_decoy` never looks at the upgrade. The button is simply
not created until the player has Advanced Decoys. Here it is a rule. It has no
line, since the prototype has no words for it.

### R12. Emergency teleport

(Source: `emergency_teleport`; checks 2 and 4 from
`_update_internal_security_ui`.)

| # | Refused when | Log line |
|---|---|---|
| 1 | the game is over | none |
| 2 | the Emergency Teleport upgrade is not owned | none |
| 3 | the teleport has already been used in this game | `Cannot activate teleport. Check resources or if it has already been used.` |
| 4 | no Hunter is active | none |
| 5 | resources are less than 250 | `Cannot activate teleport. Check resources or if it has already been used.` |

Checks 3 and 5 share one line, as in the prototype, so it does not matter to the
player which of the two applied. A caller asking for the reason (R7) is told
which. A used teleport logs the line whether or not a Hunter is active.

In the prototype `emergency_teleport` tests only checks 3 and 5. Check 2 is held
by the button, which is not created until the player has the upgrade. Check 4
is held by the button being visible only while `hunter_active` is true. Here both
are rules. They have no line, since the prototype has no words for them.

Otherwise, in this order:

1. Subtract 250 from resources.
2. Mark the teleport as used.
3. The Hunter is no longer active and is forgotten (`hunters.md`).
4. Subtract 20 from stability, to not less than 0.
5. Log `Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society.`
6. Start the next turn at once (`turn_and_endings.md`).

What it does not do: it makes no roll of its own; it does not lower detection;
it does not use up decoys; it does not add anything to the archive
(`archive.md`); and it does not settle a pending failed-strike choice (R13).

What follows from step 6:

- The next turn's stability step sees the loss immediately. From stability 80 with no scramblers, the new turn adds 1 to detection.
- The Hunter being gone, the new turn brings a new signal or an anomaly.
- If detection is still high enough, the ordinary arrival check of the new turn can bring a new Hunter at once.
- The new turn brings a new signal, so any suppression by a Quantum Spy is gone (`reconnaissance.md` R11, R13).

### R13. The teleport while a failed-strike choice is pending

(Source: `emergency_teleport` and `next_turn`, neither of which reads or clears
`pending_failure_resolution`; `_update_ui`; `handle_failure_choice`.)

When a strike on the Hunter has failed, the player owes a choice between
"Emergency Dimensional Collapse" and "Wait It Out". The teleport is allowed at
that moment, and works exactly as in R12. **The choice is not cancelled.** After
the teleport:

1. The next turn arrives in full: the turn number goes up by 1, income is paid, the stability step runs, and there is something new on the scope.
2. The choice is still pending, now about whatever is on the scope. The name of the weapon that failed, shown in the choice's description, is still the old one.
3. Until it is made, everything a pending choice refuses is refused for the new signal: strikes, reconnaissance and taking no action. The first four security actions stay allowed. The teleport has been used.
4. Both options act on the new target, by the rules in `weapons.md`. The cost and effectiveness of the collapse, and the chances and results of either option, are those of the new signal, not of the Hunter that is gone.
5. Making the choice clears it and the game goes on normally.

The new turn can put three special things in front of the player. Which target
the choice is about depends only on what is on the scope, never on whether an
anomaly is active.

**An anomaly, and no Hunter arriving on the same turn.** The anomaly is on the
scope, so the choice is about it:

- The player is offered the two failed-strike options and not the anomaly's own choices. The anomaly's choices are refused while the other is pending. (`_update_ui` shows the failure buttons in preference to the event buttons.)
- "Emergency Dimensional Collapse" cannot be paid for: an anomaly's cost is 99999 (`SpecialEvent.get_weapon_cost`). It is refused with `Insufficient resources for emergency dimensional collapse.` and the choice stays pending. Refuse it whenever the target on the scope is an anomaly, whatever the player's resources.
- "Wait It Out" has its usual effect on detection, adds no threat, since an anomaly is neither a threat nor a civilization, and starts the next turn. The anomaly is then gone without having been answered.

**A new Hunter, and no anomaly.** The choice is about that Hunter, by the rules
in `weapons.md` for a strike on a Hunter.

**An anomaly and a new Hunter on the same turn.** `next_turn` first makes the
anomaly active and puts it on the scope; the arrival check in
`_process_turn_events` then replaces it on the scope with the Hunter, and the
anomaly stays active behind it. This needs detection of at least
`HUNTER_SPAWN_THRESHOLD` (`hunters.md`). The choice is about the Hunter:

- The player is offered the two failed-strike options. The anomaly's own choices are refused, as above.
- "Emergency Dimensional Collapse" costs what it costs against the Hunter. It is accepted if the player can pay that, and is carried out against the Hunter. If not, it is refused with the line above and stays pending. The active anomaly does not prevent it.
- "Wait It Out" treats the Hunter as the threat it is: detection rises as usual, and a threat can be added, with the first roll at the 0.55 chance for a threat (`handle_failure_choice`; `weapons.md`).
- Either option, once accepted, brings the next turn, and that removes the anomaly. **The anomaly always goes unanswered.** After "Wait It Out" the Hunter is on the scope again, with one turn less on its countdown.

If the new turn ends the game, nothing is pending any more
(`_show_game_over_overlay`).

### R14. What the interface shows

(Source: `create_status_bars`, `create_internal_security_panel`, `_update_ui`,
`_update_internal_security_ui`.)

**Texts**

| What | Text |
|---|---|
| The meter's heading | `Internal Stability` |
| The meter | `{stability}%` and nothing else: `80%` |
| Panel, and its one part | `Internal Security`; `Actions` |

The meter has no other name anywhere, tooltips and log included.

**What the player has stands in the detail line of the button that adds to it.**
There is no list of status lines (`hub/roadmap.md`, Stage 6b; `hub/decisions.md`,
"After the Stage 6 playtest"). `main_screen.md` R8 owns these texts and says where
they stand and when they are shown. They are given here once, so that it is clear
which values the rules supply:

| Button | Detail line | Values from the rules |
|---|---|---|
| `Upgrade Scramblers` | `75 res · level 0 / 3` | cost, `scrambler_level`, `MAX_SCRAMBLER_LEVEL` |
| `Secret Police` | `150 res · inactive` or `150 res · active` | cost, `secret_police_active` |
| `Retrieval Team` | `50 res · 1 team` | cost, `retrieval_teams`, always 1 |
| `Build Decoy` | `100 res` | cost |
| `Emergency Teleport` | `250 res` | cost |

The decoys have one line of their own, `Decoys: {n}`, from `decoys`. Nothing says
whether the teleport has been used; its button is then gone.

**Buttons**

| Button | Shown | Enabled |
|---|---|---|
| `Upgrade Scramblers` | always | when the action would not be refused |
| `Secret Police` | always | the same |
| `Retrieval Team` | always | the same |
| `Build Decoy` | when Advanced Decoys is owned | the same |
| `Emergency Teleport` | when its upgrade is owned, it has not been used, and a Hunter is active | the same |

As a refused action's button is disabled, the refusal lines are hardly ever seen
in ordinary play. The rules still give them.

**Tooltips** ("/" marks a line break; tooltips beyond cost and effectiveness are
out of scope for Stage 1 in `hub/roadmap.md`, and the words are kept here for
later; the prices use `res`, and the secret police slow the "stability decay", which
differs from `reference/`: `hub/roadmap.md`, Stage 6b)

| Button | Text |
|---|---|
| Upgrade Scramblers | Upgrade signal scramblers (75 res). / Each level reduces detection drift from low internal stability. / Current level: {level} / 3 (the last "/" is part of the text) |
| Secret Police | Establish secret police (150 res). / One-time purchase: +20 internal stability and slower stability decay. |
| Retrieval Team | Deploy a salvage team (50 res). / 60% chance to recover 20–80 resources from prior operations. |
| Build Decoy | Construct a high-energy decoy (100 res). / Absorbs one Hunter strike before your homeworld is hit. |
| Emergency Teleport | Emergency displacement (250 res). One use only. / Breaks an active Hunter lock; costs 20 internal stability. |

"20–80" has an en dash (U+2013).

**The prototype's look**, for the interface only: the stability bar is `#C55`
below 50 and `#5C5` from 50 up. Log lines: scramblers upgraded, police
established and decoy built cyan; at maximum level and already active yellow;
resources refusals and the teleport refusal red; recovered materials lime;
nothing of value and the detection penalty orange; the teleport purple, with
"Emergency Teleport Activated!" bold.

## Numbers

All of these belong in `scripts/sim/balance.gd`.

| Name | Value | Prototype source |
|---|---|---|
| `INITIAL_INTERNAL_STABILITY` | 80 | `GameConstants` |
| `MAX_DETECTION_LEVEL` | 100 | `GameConstants` |

The owner's numbers, which are not in the prototype. They come from
`hub/decisions.md`, "The oddities, settled":

| Name | Value | What it is |
|---|---|---|
| `SECRET_POLICE_DECAY_MIN` | 0 | the least decay in a turn with the secret police active |
| `SECRET_POLICE_DECAY_MAX` | 1 | the most |

Proposed names for numbers written inline in the prototype:

| Proposed name | Value | Prototype source |
|---|---|---|
| `MAX_INTERNAL_STABILITY` | 100 | `establish_secret_police` |
| `STABILITY_PENALTY_THRESHOLD` | 80. Not the same constant as the starting value, though equal to it. | `calculate_detection_penalty` |
| `STABILITY_PENALTY_DIVISOR` | 20.0 | `calculate_detection_penalty` |
| `SCRAMBLER_PENALTY_REDUCTION` | 0.5 per level | `calculate_detection_penalty` |
| `STABILITY_DECAY_MIN`, `STABILITY_DECAY_MAX` | 1, 3, without the secret police | `_process_turn_events` |
| `STABILITY_DECAY_FIRST_TURN` | 2, with and without the secret police (the prototype tests `turns > 1`) | `_process_turn_events` |
| `SCRAMBLER_COST` | 75 | `upgrade_scramblers` |
| `MAX_SCRAMBLER_LEVEL` | 3 | `upgrade_scramblers` |
| `SECRET_POLICE_COST` | 150 | `establish_secret_police` |
| `SECRET_POLICE_STABILITY_BONUS` | 20 | `establish_secret_police` |
| `INITIAL_RETRIEVAL_TEAMS` | 1 | `DefenseSystems.__init__` |
| `RETRIEVAL_TEAM_COST` | 50 | `deploy_retrieval_team` |
| `RETRIEVAL_SUCCESS_CHANCE` | 0.6 | `deploy_retrieval_team` |
| `RETRIEVAL_RESOURCES_MIN`, `RETRIEVAL_RESOURCES_MAX` | 20, 80 | `deploy_retrieval_team` |
| `DECOY_COST` | 100 | `build_decoy` |
| `EMERGENCY_TELEPORT_COST` | 250 | `emergency_teleport` |
| `EMERGENCY_TELEPORT_STABILITY_COST` | 20 | `emergency_teleport` |

The bar's colour limit, 50 (`_update_ui`), belongs to the interface.

The log lines, all of them:

| Text | Prototype source |
|---|---|
| Low internal stability increased detection level by {penalty}! With `{penalty}` as in R5: `1`, `1.9` | `_process_turn_events`; without a trailing `.0` (`hub/roadmap.md`, Stage 6b) |
| Signal scramblers upgraded. | `upgrade_scramblers` |
| Signal scramblers are at maximum level. | `upgrade_scramblers` |
| Secret police established. Internal stability increased. | `establish_secret_police` |
| Secret police are already active. | `establish_secret_police` |
| Not enough resources. | `upgrade_scramblers`, `establish_secret_police`, `deploy_retrieval_team` |
| Retrieval team recovered materials worth {amount} resources! | `deploy_retrieval_team` |
| Retrieval team found nothing of value. | `deploy_retrieval_team` |
| Constructed one high-energy decoy. | `build_decoy` |
| Not enough resources to build a decoy. | `build_decoy` |
| Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society. | `emergency_teleport` |
| Cannot activate teleport. Check resources or if it has already been used. | `emergency_teleport` |

## Edge cases

1. **Spending the last resource.** An action that brings resources to exactly 0 is allowed, and 0 is not an ending (`turn_and_endings.md`). None of these actions can bring resources below 0.
2. **A retrieval team must be paid for in advance.** With 49 resources it is refused, although it might have brought back 80.
3. **Secret police at the starting 80** give exactly 100, until the next turn's decay. With stability above 80 the gain would stop at 100; ordinary play cannot get there first, because only the police raise stability.
4. **Secret police on turn 1.** Turn 1 has no decay. From turn 2 on stability falls by 0 or 1 a turn, on average by a half. From 100, with no other loss and no scramblers, the first penalty comes on turn 23 at the earliest, when all 21 rolls of turns 2 to 22 were 1 and stability is 79.
5. **Secret police bought late.** At stability 30 they give 50, and it goes on falling from there by 0 or 1 a turn. With no scramblers the next turn's penalty is 1.5. After that each turn's penalty is the same as the last or 0.05 higher, up to 4 at stability 0. The purchase does not end the penalty; it slows its growth.
6. **Penalty and Hunter arrival.** The arrival check comes before the penalty in the same turn. Detection that the penalty lifts to the arrival threshold can bring a Hunter from the next turn on, not in this one.
7. **The penalty can end the game.** Detection at 99 with a penalty of 1 becomes 100, and the ending check of the same turn finds it. At 99.5 with a penalty of 0.05 it is 99.55 and the game goes on.
8. **On the turn the game ends** the stability step has still run in full, including the decay and its roll, with or without the secret police.
9. **A Hunter that arrived with an anomaly.** Both are present: the Hunter is on the scope and the anomaly's choice is waiting. The teleport is allowed. The next turn removes the anomaly unanswered, as every new turn does (`next_turn`). If the pair arrives through a teleport made while a failed-strike choice was pending, that choice is also waiting; it comes first and is about the Hunter (R13).
10. **Teleport at stability below 20.** Allowed; stability becomes 0.
11. **Teleport with detection already 100.** Possible after a first miss on the Hunter with detection at 80 or more: a Hunter counts as a threat, so the miss adds 20, and no ending is checked while the choice is pending (`weapons.md` R10 and its edge case 5). Reconnaissance cannot bring it about, as it never raises detection (`reconnaissance.md` R7). Allowed; the check at the end of the new turn then ends the game (T52).
12. **Teleport and a new Hunter in the same turn.** Possible, and the teleport is then spent. The new Hunter has its full countdown. A failed-strike choice still pending is then about the new Hunter, also when an anomaly arrived with it (R13).
13. **Retrieval while a choice is pending.** The resources can make the emergency collapse affordable. The choice's cost is compared with resources when the choice is made, not when the strike failed.
14. **An upgrade whose project is queued or in progress** does not unlock its action. The action is open from the moment the project finishes, at the start of a turn, also against a Hunter already on the scope.
15. **Floating-point sums.** Repeated penalties add up with the usual tiny errors. Compare with `is_equal_approx` in tests, and with plain `>=` in the rules.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
set and read every field in R2, resources, detection, the turn number and the
pending failed-strike choice; put an upgrade in the owned set, in progress or in
the research queue; set a Hunter active; put an anomaly on the scope; run the
stability step (R4) on its own; and read the log lines with their turn numbers.
No scene is needed.

**Fixing the rolls.** Search for a seed, as in `archive.md`. Each draw is
`["randf", low, high]`, with high excluded, or `["int", from, to, low, high]`,
with both ends included:

```gdscript
func seed_for(draws: Array) -> int:
	var probe := RandomNumberGenerator.new()
	for candidate in range(1, 1000000):
		probe.seed = candidate
		var fits := true
		for d in draws:
			if d[0] == "int":
				var n := probe.randi_range(d[1], d[2])
				fits = n >= d[3] and n <= d[4]
			else:
				var x := probe.randf()
				fits = x >= d[1] and x < d[2]
			if not fits:
				break
		if fits:
			return candidate
	return -1
```

Set up the state first, then set `rng.seed` just before the action or step, so
that its rolls are the first draws. A test fails if the helper returns -1.

DECAY-n fixes the decay without the secret police, POLICE-n the decay with them.
The penalty makes no roll, so in a stability step run on its own the decay is the
first draw. For a police decay of exactly 0 use
`seed_for([["int", 0, 1, 0, 0]])`, and of exactly 1
`seed_for([["int", 0, 1, 1, 1]])`.

| Name | Draws |
|---|---|
| DECAY-n (n is 1, 2 or 3) | int 1 to 3, equal to n |
| POLICE-n (n is 0 or 1) | int 0 to 1, equal to n |
| FOUND-n | randf 0.0–0.6, then int 20 to 80, equal to n |
| NOTHING | randf 0.6–1.0 |

A teleport starts a whole turn, whose draws belong to other specs. Tests of it
keep detection low enough that no Hunter arrives, and make the secret police
active, so that the new turn's decay is only 0 or 1. It comes after that turn's
penalty, so the detection they check holds for any seed, and the stability they
check is given as the two values it can have. Where
the new turn must bring something in particular, try seeds 1, 2, 3, … in fresh
copies of the same state until one does, and fail after 5,000.

Unless stated, a test starts from: turn 6, resources 850, detection 10,
threats remaining 10 (a new game has 8, so the test sets it), stability 80, scramblers 0, no secret police, no decoys, no Hunter, an ordinary
signal that is not a civilization, both upgrades **not** owned. "HUNTER state"
means: both upgrades owned (set directly), a Hunter active with 5 turns left,
and the secret police active.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2 | None needed: start a game; then change all six fields and choose New Game | Both times the values in R2 |
| T2 | R5 | Secret police active, any seed; the decay comes after the penalty, so detection does not depend on it. Set stability afresh before each step. Stability step at each stability and scrambler level in the table, detection 10 | Detection is 10 plus the table's value, within 0.0001. A log line exactly when the value is not 0. Also stability 100: detection 10, no line. |
| T3 | R5 | The same, at stability 79, 60 and 40 with level 0, and 40 with level 3 | The number in the line is `0.1`, `1`, `2`, `0.5`; the second line is exactly `Low internal stability increased detection level by 1!`. T44 covers every other case. |
| T4 | R5 | Secret police active, any seed; stability 60; detection 99.5, then in a fresh game 98.5 | 100 exactly, with the line still saying `1`; then 99.5, with the same line. |
| T5 | R5 | Secret police active, any seed, stability set afresh before each step: stability 70, 60, 50 with levels 1, 2, 3; then 69, 59, 49 | No penalty; then 0.05 each |
| T6 | R4 | Stability 80; step with DECAY-3; then again with DECAY-3 | After the first: stability 77, detection 10, no line. After the second: stability 74, detection 10.15 (from 77, not from 74). |
| T7 | R6 | DECAY-1, DECAY-2, DECAY-3 on turn 2 | Stability 79, 78, 77; nothing logged |
| T8 | R6 | Turn 1, any seed | Stability 80; `rng.state` unchanged |
| T9 | R6 | Secret police active, turn 6, stability 80, any seed, 50 steps. (Replaced: this test used to expect no decay and no draw.) | After every step stability is lower by the next `randi_range(0, 1)` of a second generator with the same seed. At the end stability is 80 minus the sum of those 50 draws, and so between 30 and 80, and the two `rng.state` are equal. |
| T10 | R6 | No secret police. Stability 2 with DECAY-3; then stability 0 with any seed | 0 both times; in the second, `rng.state` equals that of a second generator with the same seed after one `randi_range(1, 3)` |
| T11 | R6 | Statistical: 20,000 steps from stability 80, one `rng` with a fixed seed | Falls of 1, 2 and 3 each have a share of 0.333 ± 0.015; no other value |
| T12 | R8 | None needed: upgrade four times | Levels 1, 2, 3, 3; resources 775, 700, 625, 625; three upgraded lines, then the maximum line; stability 80 |
| T13 | R8 | None needed: resources 75; then 74.9; then level 3 with resources 0 | Accepted, resources 0; refused with "Not enough resources."; refused with the maximum line only |
| T14 | R9 | None needed: stability 50, then establish twice | First: stability 70, resources 700, active, the established line. Second: the already-active line, nothing changed. |
| T15 | R9, R3 | None needed: stability 80; stability 90; resources 149.9; resources 150; already active with resources 0 | 100; 100; refused with "Not enough resources."; accepted, resources 0; the already-active line only |
| T16 | R10 | FOUND-20, FOUND-80, FOUND-37 | Resources 820, 880, 837; the line with `20`, `80`, `37`, without a decimal point |
| T17 | R10 | NOTHING | Resources 800; the nothing line; `rng.state` equals that of a second generator with the same seed after one `randf()` |
| T18 | R10 | randf 0.55–0.6, then in a fresh game randf 0.6–0.65 | Success, then failure |
| T19 | R10 | Resources 50 with NOTHING; resources 49.9 with any seed | Accepted, resources 0; refused with "Not enough resources.", `rng.state` unchanged |
| T20 | R10 | NOTHING, set again before each of five uses in one turn | All accepted; resources 600; turn 6; `retrieval_teams` still 1 |
| T21 | R10 | Statistical: 20,000 uses, resources reset to 850 before each, one `rng` with a fixed seed | Success share 0.60 ± 0.015; mean amount 50 ± 1; smallest 20 and largest 80 |
| T22 | R11 | None needed: build without the upgrade; with its project in the queue behind another; with its project in progress; with it owned (each set directly) | Refused with no line and no change until it is owned; then accepted: decoys 1, resources 750, the decoy line |
| T23 | R11 | None needed: upgrade owned (set directly), resources 1,000, build ten; then an eleventh; and without the upgrade at resources 0 | Decoys 10, resources 0; refused with the decoy resources line; refused with no line |
| T24 | R12 | HUNTER state, stability 80, any seed | Turn 7; resources 850 − 250 + 7 = 607; stability 60 or 59 (60 after the loss, then the new turn's decay of 0 or 1); detection 11 (10, plus the new turn's penalty of 1); teleport used; no Hunter active; the old Hunter not on the scope; decoys unchanged. The teleport line is stamped turn 6 and the penalty line turn 7. |
| T25 | R12 | After T24, set a Hunter active again and resources to 850, and teleport again; then with no Hunter active | **The first use worked; the second is refused** with "Cannot activate teleport. …". Resources, stability, turn, the Hunter and `rng.state` unchanged. The same line without a Hunter. |
| T26 | R12 | None needed. HUNTER state changed so that: the upgrade is not owned; no Hunter is active; resources 249.9; no Hunter is active and resources 0 | Refused with no line; no line; the teleport line; no line. Nothing changed, `teleport_used` false. |
| T27 | R12 | HUNTER state, resources 250, stability 15, any seed | Accepted; resources 7; stability 0; detection 14 |
| T28 | R12 | HUNTER state without the secret police, stability 80, any seed | Stability 57, 58 or 59, and detection 11: the penalty is worked out after the loss and before the decay |
| T29 | R12 | HUNTER state, detection 60; try seeds until a Hunter is active after the teleport | One is found; it is not the old Hunter, and it has `HUNTER_DURATION_TURNS` turns left |
| T30 | R7 | None needed, except NOTHING for the retrieval team. Both upgrades owned (set directly). With a failed-strike choice pending, and with each of the three anomalies on the scope: scramblers, police, retrieval, decoy, then teleport with no Hunter active | The four are accepted with their usual effects; the same signal, turn 6, the choice or anomaly still waiting. The teleport is refused with no line. |
| T31 | R7 | None needed. HUNTER state, secret police off, game over; all five actions | All refused; log, all fields, resources, turn and `rng.state` unchanged |
| T32 | R7 | None needed. Ask whether each action would be refused in the states of T13, T15, T19, T22, T23, T26 and T31 | The reason of the first check that fails; no line and no change |
| T33 | R13 | HUNTER state, stability 100, a failed-strike choice pending; try seeds until the new signal is ordinary and not a civilization | Turn 7; stability 80 or 79; detection 10; the choice still pending. A strike, a probe and taking no action are refused; scramblers are accepted, which makes the level 1. Then "Wait It Out" is accepted: turn 8, nothing pending, detection 22 (the 12 of `weapons.md`, and no penalty at 80 or at 79, since the level is 1). |
| T34 | R13 | The same (detection 10, so no Hunter can arrive), trying seeds until the new turn brings an anomaly; resources set to 1,000,000 after the teleport | The anomaly's own choices are refused. The emergency collapse is refused with the insufficient-resources line and stays pending. "Wait It Out": threats remaining unchanged, turn 8. |
| T35 | R13 | As T33, detection 60, trying seeds until a new Hunter is active and no anomaly is | The choice is pending and the new Hunter is on the scope |
| T36 | R13 | As T33, stability 0, detection 99, any seed | The game is over, "Detected"; nothing pending |
| T37 | R7, R12 | HUNTER state with an anomaly's choice also waiting, any seed | Teleport accepted; turn 7; the old anomaly's choice is gone |
| T38 | R14 | None needed. Advanced Decoys owned (set directly). Read `scrambler_level`, `secret_police_active`, `retrieval_teams` and `decoys` at the start, and after buying two scrambler levels, the police and three decoys | 0, false, 1, 0; then 2, true, 1, 3. The lines the screen makes of them are tested in `main_screen.md`, T25 and T107. |
| T39 | R1, Numbers | None needed. Collect all log lines from all the other tests; read each constant | The texts equal the table exactly; no line contains `<` or `[`; the constants equal the tables |
| T40 | R13 | As T33, detection 60, resources 5,000, trying seeds until an anomaly **and** a new Hunter are both active. This state is the start of T41 and T42. | Turn 7; resources 4,757; stability 80 or 79; detection 60; the choice pending; the new Hunter, not the anomaly, on the scope, with `HUNTER_DURATION_TURNS` turns left. The anomaly's own choices are refused and change nothing. |
| T41 | R13 | From T40, the emergency collapse: with resources set to 10; then with resources 4,757, any seed | First: refused with the insufficient-resources line, still pending, turn 7, nothing spent. Second: accepted; turn 8; nothing pending; resources 4,757 − the collapse's cost against the Hunter + 7; universe stability lower; the old anomaly no longer active and never answered. |
| T42 | R13 | From T40, with stability set to 80 so that the next turn has no penalty: "Wait It Out", `rng.seed` set just before it: randf 0.0–0.55; then in a fresh copy randf 0.55–1.0 followed by randf 0.35–1.0 | Threats remaining 1 higher; then unchanged. Both times: turn 8, detection 72, nothing pending, no anomaly active, the same Hunter on the scope with one turn less left. |
| T43 | R7 | NOTHING for the retrieval team, otherwise none needed. HUNTER state, secret police off: scramblers, police, retrieval, decoy | All accepted; the Hunter still active and on the scope with 5 turns left; turn 6; `teleport_used` false |
| T44 | R5 | Secret police active, any seed; the decay comes after the penalty, so the line does not depend on it. Set stability and detection afresh before each step. At each scrambler level, the stability step at every stability from the highest that has a penalty (79, 69, 59, 49) down to 0, detection 10 | The number in the line is the entry of `PENALTY_TENTHS` below, written as below: with one decimal place, or without one if it is a whole number. Among them, at level 0: stability 75 `0.2`, 65 `0.8`, 55 `1.2`, 51 `1.4`, 41 `1.9`, 35 `2.2`, 15 `3.2`; and at stability 31: level 1 `2`, level 2 `1.5`. In 28 of the 260 there is no decimal point. The same on Windows and on Linux. The text of 0, asked for directly, is `0`. |
| T45 | R6 | Secret police active, stability 80. One stability step with POLICE-0, then in a fresh game with POLICE-1; both on turn 2 and on turn 6 | POLICE-0: stability 80. POLICE-1: stability 79. Each time detection 10 and nothing logged. |
| T46 | R6 | Secret police active, stability 80. One stability step with POLICE-0, then in a fresh game with POLICE-1; both on turn 2 and on turn 6 | `rng.state` equals that of a second generator with the same seed after one `randi_range(0, 1)` |
| T47 | R6 | Turn 1, secret police active (set directly), stability 80, then in a fresh game 100; any seed; one stability step | Stability unchanged, 80 and 100; `rng.state` unchanged; nothing logged |
| T48 | R6 | Turn 6, secret police active, stability 0, detection 10, POLICE-1; one stability step | Stability 0; detection 14, with the line's number `4`; `rng.state` equals that of a second generator with the same seed after one `randi_range(0, 1)` |
| T49 | R6 | Statistical: turn 6, secret police active, 2,000 stability steps, stability reset to 100 before each, one `rng` with a fixed seed | Every fall is 0 or 1; both occur; each has a share of 0.5 ± 0.05 |
| T50 | R6, R9 | Turn 6, stability 50, no secret police: establish them, then take no action, `rng.seed` set just before that. Do this in fresh copies of the state with seeds 1 to 200. | After establishing: stability 70 and `rng.state` unchanged. After the new turn has started: turn 7, detection 10.5 (the penalty at 70), and stability 70 or 69 for every seed, never 68 or 67. Both values occur. |
| T51 | R4, R6 | Turn 6, secret police active, stability 80, detection 10; one stability step with POLICE-1; then another with POLICE-1 | After the first: stability 79, detection 10, no line. After the second: stability 78, detection 10.05 (from 79, not from 78), and the line with `0.1`. |
| T52 | R12, R13, edge case 11 | HUNTER state, resources 5,000, detection 85, no upgrade of the strike: a Relativistic Strike on the Hunter, `rng.seed` set just before it: int 1 to 100, equal to 100; then the teleport, any seed | After the miss: detection 100, the choice pending, the game not over, turn 6. The teleport is accepted; then turn 7, the game over, "Detected", nothing pending. |

`PENALTY_TENTHS` for T44 was made with the prototype's own expression in Python.
There is one list for each scrambler level, 0 to 3. The first entry is for
stability 79, 69, 59 and 49 respectively, and each next entry is for one less,
down to 0. The entries stay as they are: they are the prototype's rounding, in
tenths. **The expected text is the prototype's without a trailing `.0`.** Work it out
from the whole number: for an entry `t` it is `"%d" % (t / 10)` if `t % 10` is 0, and
otherwise `"%d.%d" % [t / 10, t % 10]`. So 10 is `1`, 40 is `4` and 19 is `1.9`. Do
not take the expected text from the function under test.

```gdscript
const PENALTY_TENTHS := [
	[1, 1, 1, 2, 2, 3, 3, 4, 5, 5, 6, 6, 7, 7, 8, 8, 8, 9, 9, 10, 11, 11, 11, 12, 12, 13, 14, 14, 14, 15, 16, 16, 16, 17, 18, 18, 19, 19, 19, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25, 25, 26, 26, 27, 28, 28, 29, 29, 30, 30, 30, 31, 31, 32, 32, 33, 34, 34, 35, 35, 35, 36, 36, 37, 38, 38, 39, 39, 40, 40],
	[1, 1, 2, 2, 2, 3, 3, 4, 4, 5, 6, 6, 6, 7, 8, 8, 9, 9, 9, 10, 11, 11, 11, 12, 12, 13, 14, 14, 14, 15, 15, 16, 16, 17, 18, 18, 19, 19, 20, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25, 25, 26, 26, 27, 28, 28, 29, 29, 30, 30, 30, 31, 31, 32, 32, 33, 34, 34, 35, 35],
	[1, 1, 1, 2, 2, 3, 4, 4, 4, 5, 6, 6, 6, 7, 8, 8, 9, 9, 9, 10, 10, 11, 11, 12, 12, 13, 14, 14, 15, 15, 15, 16, 16, 17, 18, 18, 19, 19, 20, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25, 25, 26, 26, 27, 28, 28, 29, 29, 30, 30],
	[1, 1, 1, 2, 2, 3, 4, 4, 4, 5, 5, 6, 6, 7, 8, 8, 9, 9, 10, 10, 10, 11, 11, 12, 12, 13, 14, 14, 15, 15, 15, 16, 16, 17, 18, 18, 19, 19, 20, 20, 20, 21, 21, 22, 22, 23, 24, 24, 25, 25],
]
```

**What changes for the new wording** (Stage 6b). The penalty line is in
`stability_step` in `scripts/sim/internal_security.gd` and its number comes from
`penalty_text` there. Only `penalty_text` changes, with its comment. The tooltips of
R14 are not in the code. These tests in `tests/` change, only in the text they expect:

| File | Where |
|---|---|
| `test_internal_security.gd` | `test_penalty_line` (T3), `test_penalty_stops_at_the_maximum` (T4), `test_penalty_on_turn_1`, `test_police_decay_stops_at_zero` (T48), `test_decay_stops_at_zero` (T10), `test_penalty_text_in_all_260_cases` (T44), `test_penalty_text_of_zero` (T44: `0`). `PENALTY` and `PENALTY_TENTHS` stay |
| `test_turn.gd` | the amounts `2.0` and `1.0` given to `PENALTY`, which become `2` and `1` |
| `test_endings_in_play.gd` | the constant `PENALTY_2`, which ends `by 2!` |
| `test_hunters.gd` | `test_a_decoy_does_not_stop_the_stability_penalty`, which expects `by 4!` |

The recording of the replay is made in Stage 7b and has the present texts
(`turn_and_endings.md` R9). Tests of the interface are
named in `main_screen.md`.

### Existing tests that change for Stage 8b

None. No test of this spec strikes a harmless civilization, and all pass on a trial copy with the
rule built. That such a hit leaves stability as it was is tested in `weapons.md` (T26, T118, T119).

### Existing tests that change for Stage 8

Found by running all 1,416 tests on a trial
copy with the threat limit 85, the 8 starting threats and the second roll of taking no
action for threats only. No rule of this spec changes.

| File and helper | Why | What it becomes |
|---|---|---|
| `test_rules_together.gd`: `_security_state`, for `test_the_choice_after_a_miss_outlives_the_teleport` (T33), `test_a_pending_choice_comes_before_an_anomalys` (T34), `test_a_collapse_with_an_anomaly_and_a_new_hunter` (T41) and `test_waiting_with_an_anomaly_and_a_new_hunter` (T42) | it leaves the threats of a new `GameState`, and the tests start from 10 | it sets `threats_remaining` to 10 before it applies the test's own fields; the tests stay as they are |
| `test_internal_security.gd`: `_state` | its tests pass, but the start above has 10 threats | it sets `threats_remaining` to 10 |

## Differences from the prototype

1. **The game being over refuses all five actions by rule.** The prototype's functions do not check it; only the buttons and the overlay prevent it (`_update_internal_security_ui`, `_show_game_over_overlay`). The interface implements no rules (`hub/decisions.md`, "Rules and interface are separate").
2. **Advanced Decoys is needed to build a decoy, by rule.** In the prototype only the missing button holds this. It also leaks: the button is never removed, so after a game in which it was shown it is still there in the next one, before the player has the upgrade. That cannot happen here.
3. **The Emergency Teleport upgrade and an active Hunter are needed to teleport, by rule.** In the prototype only the button's existence and visibility hold this. Same decision.
4. **No one-second pause.** In the prototype the security buttons stay live, and not refreshed, during the second after a successful action. In that time a teleport could be started against a Hunter already destroyed, moving the game on twice. There are no timers in the rules (`hub/decisions.md`), so this cannot happen here.
5. **Plain values instead of HTML**; the words are the prototype's (`hub/decisions.md`, "Rules never return markup").
6. **With an anomaly on the scope, the emergency collapse is refused whatever the resources** (R13). This does not apply when a Hunter has taken the anomaly's place on the scope. In the prototype the impossible cost of 99999 does this. The result is the same for any sum a player can reach.
7. **Random sequences need not match Python's** (`hub/decisions.md`, "Randomness is injected").
8. **An anomaly's own choices are refused by rule while a failed-strike choice is pending** (R13). In the prototype `handle_event_choice` does not check this; only the buttons shown by `_update_ui` hold it. Same decision as item 1.

9. **The secret police slow the decay and do not stop it** (R6; `hub/decisions.md`, "The oddities, settled"). In the prototype `_process_turn_events` makes no decay roll once they are active, so stability never falls by itself again. Here it falls by 0 or 1 a turn, with one roll.
10. **A decoy is spent when a Hunter's time runs out, not by a strike that hits** (R11; `hunters.md`; same decision). What a decoy costs and needs is unchanged.
11. **The words are tidied** (`hub/roadmap.md`, Stage 6b). The penalty line has no `.0` (R5), the meter and the Secret Police tooltip use the one name, stability, prices are in `res`, and the list of status lines is gone: what the player has stands beside the buttons (R14).
12. **A hit on a harmless civilization costs no stability** (R3; `hub/decisions.md`, "A strike that is seen"). In the prototype `use_weapon` takes 5.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should the teleport cancel a failed-strike choice that is pending against the Hunter?** Default: no, as in the prototype. The turn advances and the choice is still pending on the new signal, which the player has not struck (R13). It looks unintended: the player must spend a collapse on, or take 12 detection from, a signal unrelated to the failure, and an anomaly that arrives then cannot be answered, whether or not a new Hunter arrives with it. The alternative is for the teleport to clear the choice.
2. **Should the refusals the prototype holds only by hiding a button have a message?** This covers a missing upgrade, no active Hunter, and the game being over. Default: no message, since the prototype has no words for them and the button is not shown.
3. **Should the retrieval team count mean anything?** Default: no. It is shown as `1 team` and never changes, as in the prototype.
4. **Should decoys have a maximum?** Default: none, as in the prototype.
5. **Answered: the Secret Police tooltip promises a slower decay, but in the prototype the decay stops altogether.** The owner settled it on 2026-12-26 (`hub/decisions.md`, "The oddities, settled"): the decay is slowed to 0 or 1 a turn (R6), so the promise is true and stays. Since Stage 6b it reads "slower stability decay", as the meter has only one name (R14). The owner may tune the two numbers after playing.
6. **Should the retrieval team be worth using?** It loses 20 resources on average, so its only use is a gamble when a little more is needed. Default: keep the prototype's numbers.
