# Weapons, strikes and the failed-strike choice

What each weapon costs, how likely it is to work and how much it exposes the
post; what happens, step by step, when the player strikes; and the choice that
follows a missed strike.

Written from `reference/darkforest.py`; "Source" lines name the function each
rule was read from. `hub/decisions.md` overrides the prototype. Known worlds are not
in the prototype: what concerns them comes from `hub/decisions.md`, "Worlds that
remember". The traces that strikes leave in the sky are not in it either: they come from
`hub/decisions.md`, "Rules for sectors". What a strike on a harmless civilization risks
comes from `hub/decisions.md`, "A strike that is seen".

Owned by other specs, and only referred to here:

- `signals.md`: the signal's fields, its bearing and sector, what is a civilization, a threat, powerful.
- `archive.md`: the archive, and taking no action.
- `reconnaissance.md`: what a Stealth Probe or Quantum Spy does on success or failure, and when a signal is **suppressed** (its R13).
- `research_and_upgrades.md`: upgrade data, prices, queueing research, and when an upgrade becomes owned.
- `hunters.md`: the result of hitting a Hunter.
- `anomalies.md`: ghost signal, spy probe, tomb world.
- `internal_security.md`: internal stability, decoys, the emergency teleport.
- `turn_and_endings.md`: starting a turn, the ending check and its order.
- `analyzer.md`: the frequency analyzer, its answers and its refusals.
- `known_worlds.md`: the record of a civilization left alone, its stages, how it develops, broadcasts and returns; the distance as read; the list of worlds struck on first contact, `struck_worlds`.
- `galactic_map.md`: the map that shows what R16 records, and the warm sectors of R17.
- `turn_report.md`: `TurnFacts`, the facts of a turn, and the report made from them.
- `main_screen.md`: the sector line of the readout, which says what R17 would add.

## What the player sees and does

With an ordinary signal or a Hunter on the scope, the player has five actions:
Do Nothing (`archive.md`) and four weapons. Each weapon shows its cost and
effectiveness before it is used.

| Weapon | For | Base cost | Base effectiveness |
|---|---|---|---|
| Stealth Probe | reconnaissance, without raising detection | 30 | 60% |
| Quantum Spy | reconnaissance, without raising detection; suppresses the target | 51 | 80% |
| Relativistic Strike | killing | 40 | 90% |
| Dimensional Collapse | killing, at the price of universe stability | 200 | 100% |

The last two are **strikes**. A strike that hits destroys the target and the next
signal arrives. It can also raise detection, and it leaves a trace in the target's part
of the sky, its sector. For the next four turns another hit in that sector is easier to
trace back to the post: it raises detection by 10 more for each such trace.

**Destroying a harmless civilization is a mistake that can be seen.** The salvage is paid,
but no latent threat is gone, and in half of all cases someone else saw the strike: there
is then one latent threat more. The log first says that the strike was of limited strategic
value, and if it was seen a second line says so. Internal stability does not change.

A Quantum Spy that has suppressed the target first prevents all of this: the detection, the
trace and being seen.

A strike that misses leaves the player with one decision and no other weapon action until
it is made:

- **Emergency Dimensional Collapse**: pay for a collapse at +35% effectiveness. If that misses too, exposure rises sharply and the moment has passed.
- **Wait It Out**: pay nothing, accept 12 detection and the risk of a new threat.

A civilization that survives the choice, because the player waited or the emergency
collapse missed, is remembered as a known world (`known_worlds.md`). If it was a
threat it can come back. Striking it then costs a quarter more once it has
developed, and once it is advanced it is powerful as well: harder to hit, and loud
to destroy. The weapons show the higher cost and the lower effectiveness before
they are used, as for any target. A strike that hits ends that world for good.

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below).
- "Uniform integer a to b" includes both ends and is one call: `rng.randi_range(a, b)`.
- "Chance p" is one call, true when `rng.randf() < p`.
- Make exactly the rolls the rules list, in that order, and no others. A roll marked "only if" is not made otherwise. Tests rely on this (see "How to test").
- Rules return plain values and plain text, never markup. Code compares ids, never display names.
- Resources are the only currency (`hub/decisions.md`, "One resource").
- An upgrade the player has is **owned** (state field `owned_upgrades`). One that is in progress or waiting in the research queue is not owned and changes nothing in this spec.
- Resources and detection are floating-point. Universe stability, internal stability and the number of threats are integers.
- "Truncate" means drop the fraction: `int(x)`.
- "The signal" is always the signal on the scope at that moment.
- "**A returning world**" is a known world that is on the scope again: a signal whose `known_world` is above 0 (`signals.md` R2, R13). Its **stage** is the one in its record: `EMERGING`, `DEVELOPING` or `ADVANCED`. For every other signal `known_world` is 0, and nothing in R4 to R12 differs for it from what it was before known worlds, except that a civilization can be added to the list (R11, R12).
- **The stage `ADVANCED` is not the trait `TECHNOLOGICALLY_ADVANCED`.** In the tables of R5, and in the tests up to T78, "advanced" means the trait. The stage is called "an advanced world" or "stage `ADVANCED`".
- "Suppressed" is the answer of `reconnaissance.md` R13: a Quantum Spy has succeeded on this signal, and it is neither a Hunter nor a hive mind. It is asked for each time it is needed, never kept.
- `internal_security.md` owns internal stability and `turn_and_endings.md` owns universe stability, which starts at 100. This spec only lowers universe stability. It never changes internal stability.

### R2. Ids and names

(Source: `WeaponType`, `create_operations_panel`.)

| Weapon id | Button label | Name in messages |
|---|---|---|
| `STEALTH_PROBE` | Stealth Probe | Stealth probe |
| `QUANTUM_SPY` | Quantum Spy | Quantum spy device |
| `RELATIVISTIC_STRIKE` | Relativistic Strike | Relativistic strike |
| `DIMENSIONAL_COLLAPSE` | Dimensional Collapse | Dimensional collapse |

The two names differ, in capitals and for the spy in words. `{weapon}` in a
message below is always the name in messages.

| Choice id (proposed) | Button label |
|---|---|
| `EMERGENCY_COLLAPSE` | Emergency Dimensional Collapse |
| `WAIT_IT_OUT` | Wait It Out |

### R3. What upgrades feed in

(Source: `Technology.weapon_cost_reduction`, `weapon_effectiveness_bonus`,
`weapon_detection_multiplier`, `dimensional_stability_multiplier`.)

For each weapon, four values are worked out from the upgrades owned **for that
weapon**:

| Value | How | With no upgrade |
|---|---|---|
| cost reduction | sum of `cost_reduction`, then at most 0.55 | 0.0 |
| effectiveness bonus | sum of `effectiveness_bonus` | 0 |
| detection multiplier | product of `detection_multiplier` | 1.0 |
| stability multiplier (Dimensional Collapse only) | product of `stability_multiplier` | 1.0 |

`research_and_upgrades.md` owns the data. The values, repeated so the examples
below can be followed. They are the prototype's, except that Cloaked, Phantom,
Advanced and Singularity have lost their detection reductions
(`hub/decisions.md`, "Reconnaissance and the intel readout"):

| Weapon | Logistics | Second upgrade | Third upgrade (needs the second) |
|---|---|---|---|
| Stealth Probe | cost −0.18 | Cloaked: +8 | Phantom: +15 |
| Quantum Spy | cost −0.18 | Advanced: +10 | Singularity: +20 |
| Relativistic Strike | cost −0.18 | Precision: +12, detection ×0.85 | Silent: +5, detection ×0.6 |
| Dimensional Collapse | cost −0.18 | Void: +12, stability ×0.85 | Oblivion: +18, stability ×0.7 |

No upgrade of the Stealth Probe or the Quantum Spy has a `detection_multiplier`,
so for both the detection multiplier is always 1.0. Nothing uses it, as neither
ever raises detection (R6).

**These values can change in the middle of a turn.** An upgrade becomes owned in
the research step of a new turn, or at a right answer on the frequency analyzer
that finishes the project in progress (`research_and_upgrades.md` R7, R8). It works
from that moment, so the cost, effectiveness and detection of a weapon against the
signal already on the scope can change before the player acts on it. Work them out
each time they are shown or used, and do not keep them for the turn. While a
failed-strike choice is pending this cannot happen (R11).

One general upgrade also matters: Improved Cloaking, used in R6. The Quantum
Spy upgrade "Advanced" has nothing to do with the trait "Technologically
Advanced".

### R4. Cost

(Source: `Civilization.get_weapon_cost`, `DarkForestGame._compute_weapon_cost`.
The base costs of the Stealth Probe and the Quantum Spy are changed by
`hub/decisions.md`, "Reconnaissance and the intel readout": 30 and 51, each half
the prototype's. The multiplier of a returning world: `hub/decisions.md`, "Worlds
that remember"; it is not in `reference/`.)

```
usual cost = (base cost × (1.0 + distance / 50.0)) × (1.0 − cost reduction)
cost       = usual cost × world multiplier
```

The **world multiplier** is 1.25 (`KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER`) when
both of these hold, and otherwise 1:

- the weapon is a Relativistic Strike or a Dimensional Collapse, the emergency collapse included (R11)
- the signal is a returning world whose stage is `DEVELOPING` or `ADVANCED`

| The signal is | Stealth Probe | Quantum Spy | Relativistic Strike | Dimensional Collapse, emergency or not |
|---|---|---|---|---|
| any signal with `known_world` 0, a Hunter included | usual | usual | usual | usual |
| a returning world, `EMERGING` | usual | usual | usual | usual |
| a returning world, `DEVELOPING` | usual | usual | **usual × 1.25** | **usual × 1.25** |
| a returning world, `ADVANCED` | usual | usual | **usual × 1.25** | **usual × 1.25** |

An advanced world is not dearer than a developing one. The multiplier comes last,
after the reduction, so Logistics saves the same share as always. An anomaly keeps
its fixed cost (R7).

Divide by `50.0`, not `50`: GDScript drops the fraction when both are integers.
The cost is not rounded, neither when compared nor when paid. The interface shows
one decimal. Traits, "powerful" and being a Hunter do not change it.

**There is one cost, from one function.** The number that is compared with the
resources (R7, R11), the number that is paid (R8) and the number that is shown
(R14) are the same, the world multiplier included. None of the three applies the
multiplier itself.

Worked examples of the usual cost (compare with a tolerance of 0.001):

| Weapon | Logistics | Distance 1 | Distance 50 | Distance 100 |
|---|---|---|---|---|
| Stealth Probe | no | 30.6 | 60 | 90 |
| Stealth Probe | yes | 25.092 | 49.2 | 73.8 |
| Quantum Spy | no | 52.02 | 102 | 153 |
| Quantum Spy | yes | 42.6564 | 83.64 | 125.46 |
| Relativistic Strike | no | 40.8 | 80 | 120 |
| Relativistic Strike | yes | 33.456 | 65.6 | 98.4 |
| Dimensional Collapse | no | 204 | 400 | 600 |
| Dimensional Collapse | yes | 167.28 | 328 | 492 |

At distance 75 a Stealth Probe without Logistics costs 75. A Quantum Spy costs
127.5 there, and 104.55 with Logistics.

The two strikes on a returning world that is developing or advanced:

| Strike | Logistics | Distance 1 | Distance 50 | Distance 100 |
|---|---|---|---|---|
| Relativistic Strike | no | 40.8 × 1.25 = **51** | 80 × 1.25 = **100** | 120 × 1.25 = **150** |
| Relativistic Strike | yes | 33.456 × 1.25 = **41.82** | 65.6 × 1.25 = **82** | 98.4 × 1.25 = **123** |
| Dimensional Collapse | no | 204 × 1.25 = **255** | 400 × 1.25 = **500** | 600 × 1.25 = **750** |
| Dimensional Collapse | yes | 167.28 × 1.25 = **209.1** | 328 × 1.25 = **410** | 492 × 1.25 = **615** |

One worked out in full, a Relativistic Strike at distance 100 with Logistics:
40 × (1 + 100 / 50) = 120; 120 × (1 − 0.18) = 98.4; 98.4 × 1.25 = 123.

The 0.55 cap cannot be reached with the prototype's data, where each weapon has
one 0.18 reduction. Build it anyway.

### R5. Effectiveness

(Source: `Civilization.get_weapon_cost`, `DarkForestGame._compute_weapon_cost`.)

An integer percentage, worked out in this order for every weapon:

1. Start with the base effectiveness.
2. −30 if the signal is powerful.
3. −20 if it has `TECHNOLOGICALLY_ADVANCED`.
4. +25 if it has `FRAGILE`.
5. If the weapon is the Quantum Spy and the signal has `HIVE_MIND`: set to 0, whatever steps 1 to 4 gave.
6. Hold between 0 and 100.
7. Add the weapon's effectiveness bonus (R3).
8. Hold at 100 at most.

`HIVE_MIND` does nothing to the other three weapons. `AGGRESSIVE` and
`NATURALLY_STEALTHY` do nothing here.

Because the bonus is added in step 7, after the hive-mind override:

- a Quantum Spy with no effectiveness upgrade is at 0% against a hive mind, and is refused (R7): the target is immune;
- with Advanced it is at 10%, and with Singularity as well 30%, and can be used.

Logistics gives no effectiveness, so it does not lift the immunity.

Worked examples with no upgrades:

| Signal | Stealth Probe | Quantum Spy | Relativistic Strike | Dimensional Collapse |
|---|---|---|---|---|
| plain | 60 | 80 | 90 | 100 |
| powerful | 30 | 50 | 60 | 70 |
| advanced | 40 | 60 | 70 | 80 |
| fragile | 85 | 100 | 100 | 100 |
| powerful, advanced (most Hunters) | 10 | 30 | 40 | 50 |
| powerful, fragile | 55 | 75 | 85 | 95 |
| advanced, fragile | 65 | 85 | 95 | 100 |
| powerful, advanced, fragile (Hunters only) | 35 | 55 | 65 | 75 |
| hive mind | 60 | **0** | 90 | 100 |
| hive mind, powerful | 30 | **0** | 60 | 70 |
| hive mind, fragile | 85 | **0** | 100 | 100 |

With both effectiveness upgrades (bonuses +23, +30, +17, +30):

| Signal | Stealth Probe | Quantum Spy | Relativistic Strike | Dimensional Collapse |
|---|---|---|---|---|
| plain | 83 | 100 | 100 | 100 |
| powerful | 53 | 80 | 77 | 100 |
| advanced | 63 | 90 | 87 | 100 |
| fragile | 100 | 100 | 100 | 100 |
| powerful, advanced | 33 | 60 | 57 | 80 |
| hive mind | 83 | **30** | 100 | 100 |

With only the second upgrade (+8, +10, +12, +12), a powerful, advanced signal
gives 18, 40, 52, 62, and a hive mind gives the Quantum Spy 10.

A strike is never at 0% against an ordinary signal or a Hunter; the lowest are 40
and 50.

**An advanced world is a powerful signal.** `signals.md` R13 sets `is_powerful` on a
returning world whose stage is `ADVANCED`, and step 2 does the rest. There is no
further step for known worlds here, and no weapon looks at the stage for its
effectiveness. So all four weapons have 30 points less than against the same world
before, unless it was powerful already: the 30 are taken once. With no upgrades:

| A returning world without traits | Stealth Probe | Quantum Spy | Relativistic Strike | Dimensional Collapse | Emergency collapse (R11) |
|---|---|---|---|---|---|
| not powerful when first met, `EMERGING` or `DEVELOPING` | 60 | 80 | 90 | 100 | 100 |
| not powerful when first met, `ADVANCED` | 30 | 50 | 60 | 70 | 100 |
| powerful when first met, any stage | 30 | 50 | 60 | 70 | 100 |

One with the trait `TECHNOLOGICALLY_ADVANCED` and the stage `ADVANCED` has the row
"powerful, advanced" of the first table: 10, 30, 40 and 50, and 85 for the emergency
collapse.

### R6. Detection increase of a strike

(Source: `DarkForestGame.use_weapon`. Changed for the Stealth Probe and the
Quantum Spy, and for a suppressed target, by `hub/decisions.md`, "Reconnaissance
and the intel readout".)

**The Stealth Probe and the Quantum Spy never raise detection.** For both the
increase is always 0, with no roll: for any signal, powerful or not, and with any
upgrades. Nor does either have a fixed amount for a failure. This differs from
`reference/`.

The rest of this rule is for the **two strikes**. The increase is worked out
before the hit roll, in this order:

1. If the signal is suppressed, the increase is 0, and no roll is made. Stop here.
2. If the signal is powerful, it is 30, and no roll is made.
3. Otherwise chance 0.3: it is 10 if true, 0 if not.
4. Multiply by the strike's detection multiplier (R3).
5. If Improved Cloaking is owned, multiply by 0.9.
6. Truncate to an integer, once, at the end.

**This increase is applied only when the strike hits.** If it misses the increase
is thrown away, though its roll has been made, and the fixed amounts in R10 and
R12 are used instead. What a hit adds for live traces in the sector is not part of the
increase: it comes on top, after it, and none of the steps above touches it (R17). Multipliers,
Improved Cloaking, "powerful" and suppression do not change the fixed amounts.

**An advanced world is powerful here too** (`signals.md` R13), by step 2 and without
a rule of its own: a strike that hits it raises detection by 30 before the
multipliers, with no roll. If it is suppressed, step 1 comes first and the increase
is 0. A developing world that was not powerful when first met takes step 3 like any
other signal. The world multiplier of R4 does not touch detection.

As step 1 comes before the hit roll, a strike on a suppressed target skips the
detection roll on a miss as well as on a hit. Nothing is lost by that: on a miss
the roll would have been thrown away.

**Suppression prevents three things, all of them on a hit:** the increase of this rule with
its roll, the traces of R17, which a hit on a suppressed target neither pays for nor leaves,
and being seen, with its roll, when the target is a harmless civilization (R9).
**It changes nothing else about a strike:** not its cost (R4), its
effectiveness (R5) or its salvage (R9), not the damage to the universe (R8), not
the 20 of a first miss against a threat (R10), not the choice, not the 12 of Wait
It Out (R11), and not the 25 of an emergency collapse that misses (R12).

Any detection rise, here and in every other rule, is held at 100
(`MAX_DETECTION_LEVEL`).

Before multipliers, and without the traces of R17, a signal that is not powerful gives:

| | +0 | +10 |
|---|---|---|
| Stealth Probe, Quantum Spy | always | never |
| a strike, target suppressed | always | never |
| a strike, target not suppressed | 0.70 | 0.30 |

Worked examples for the strikes on a target that is not suppressed. "Base" is the
value after step 3:

| Weapon and upgrades | Improved Cloaking | Base | Product | Increase |
|---|---|---|---|---|
| either strike, no upgrades | no | 30 | 30 | 30 |
| either strike, no upgrades | yes | 30 | 27 | 27 |
| either strike, no upgrades | yes | 10 | 9 | 9 |
| Relativistic Strike, Precision | no | 30 | 25.5 | **25** |
| Relativistic Strike, Precision | yes | 30 | 22.95 | **22** |
| Relativistic Strike, Precision, Silent | no | 30 | 15.3 | **15** |
| Relativistic Strike, Precision, Silent | yes | 30 | 13.77 | **13** |
| Relativistic Strike, Precision, Silent | yes | 10 | 4.59 | **4** |

Truncating after each step instead of once is wrong: a Relativistic Strike with
Precision and Silent, no cloaking and base 10 gives 5 (10 × 0.51 = 5.1), but 4 if
8.5 is cut to 8 first.

Dimensional Collapse has no detection multiplier, so only Improved Cloaking
changes its increase.

### R7. Refusals

(Source: `DarkForestGame.use_weapon`.)

When the player uses a weapon, check in this order and stop at the first that
applies:

| # | Condition | Message |
|---|---|---|
| 1 | the game is over, or there is no signal | none |
| 2 | a failed-strike choice is pending | none |
| 3 | resources < cost | `Not enough resources for {weapon}.` |
| 4 | effectiveness is 0 | `{weapon} is ineffective against this target's traits.` |

A refusal costs nothing: no resources, no roll, no detection, no cataloguing, no
turn. Only the message is added.

Resources exactly equal to the cost are enough. When 3 and 4 both apply the
player sees message 3.

These refusals apply to all four weapons. `reconnaissance.md` adds its own limit
of one use per signal. Refusal 4 can only happen to a Quantum Spy against a hive
mind; keep the check general.

**Anomalies cannot be targeted** (`hub/decisions.md`). For an anomaly every
weapon has cost 99999 and effectiveness 0, upgrades are not applied, and it never
counts as affordable, so any attempt meets refusal 3. The interface shows the
anomaly's own choices instead of the weapons. (Source:
`SpecialEvent.get_weapon_cost`, `_update_ui`.)

### R8. A strike, in order

(Source: `DarkForestGame.use_weapon`.)

For `RELATIVISTIC_STRIKE` and `DIMENSIONAL_COLLAPSE`, whether chosen normally or
as the emergency collapse (R11):

1. Work out cost (R4) and effectiveness (R5).
2. Refusals (R7).
3. Pay: resources fall by the cost.
4. Dimensional Collapse only: universe stability damage. Roll a uniform integer 5 to 15, multiply by the stability multiplier (R3), truncate, and take at least 1. Universe stability falls by that. Message: `Universe stability decreased by {damage}`. This is paid whether or not the strike then hits.
5. Work out the detection increase (R6), with its roll if it has one. On a suppressed signal it is 0 and there is no roll.
6. Catalogue the signal's signature (`archive.md`), hit or miss.
7. Hit roll: uniform integer 1 to 100. A hit if the roll is **less than or equal to** the effectiveness. The roll is made even at 100%.
8. A hit: R9, with the traces of R17. A miss: R10, or R12 for an emergency collapse.

Universe stability is not held at 0; it can go below. With the prototype's
upgrades the damage is:

| Upgrades | Roll 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| none (×1.0) | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 | 13 | 14 | 15 |
| Void (×0.85) | 4 | 5 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 11 | 12 |
| Void, Oblivion (×0.595) | 2 | 3 | 4 | 4 | 5 | 5 | 6 | 7 | 7 | 8 | 8 |

So the "at least 1" cannot be reached with this data. Build it anyway.

The rolls of one strike, complete:

| # | Call | Made only if |
|---|---|---|
| 1 | `randi_range(5, 15)` | Dimensional Collapse |
| 2 | `randf()` against 0.3 | the signal is neither powerful nor suppressed |
| 3 | `randi_range(1, 100)` | always |
| 4 | salvage, `randi_range` (R9) | a hit on a civilization that is not a Hunter |
| 5 | `randf()` against 0.5, `STRIKE_HARMLESS_THREAT_CHANCE` (R9) | a hit on a civilization that is not a Hunter, not a threat and not suppressed |

A returning world adds no roll and takes none away: an advanced one has the rolls of
a powerful signal, because it is one. It is always a threat, so roll 5 is never made for it.

A suppressed signal therefore takes the same rolls as a powerful one, except that a hit on
a suppressed harmless civilization does not make roll 5, and a hit on a powerful one that is
not suppressed does. Traces add no roll (R17).

Roll 5 is the last roll of a strike. The next roll after it is the first of the next turn.

A hit on a civilization makes exactly one salvage roll. This differs from
`reference/`, which makes two (`hub/decisions.md`, "One resource").

### R9. A strike that hits

(Source: `DarkForestGame.use_weapon`, `_grant_strike_civ_bonuses`. The salvage is
changed by `hub/decisions.md`, "One resource". Item 5 of case 2: `hub/decisions.md`,
"Worlds that remember". Item 4 of case 2: `hub/decisions.md`, "A strike that is seen"; in
`reference/` such a hit costs 5 internal stability instead.)

Take the first case that applies:

1. **A Hunter:** the result is in `hunters.md`, even if the Hunter is a civilization. No salvage, no confirmed strike, no change in threats, and nothing for or from traces (R17).
2. **A civilization, hostile or harmless:**
   1. The confirmed-strike count rises by 1.
   2. Salvage: one roll, a uniform integer in the range of the strike. Add it to resources. Nothing else is rolled or paid for a kill.

      | Strike | Resources |
      |---|---|
      | Relativistic Strike | 28 to 50 |
      | Dimensional Collapse | 45 to 75 |

      Message: `Salvage from confirmed civilization: +{resources} resources.`
   3. If it is a threat (**hostile**): threats remaining falls by 1. Message: `Strike confirmed technosignature. {weapon} neutralized a hostile civilization.`
   4. If it is not (**harmless**): threats remaining does not fall. Message: `Strike confirmed technosignature, but post-action review suggests limited strategic value.` Then, only if the target is not suppressed (`reconnaissance.md` R13), one roll: chance 0.5 (`STRIKE_HARMLESS_THREAT_CHANCE`). If true, the strike was **seen**: threats remaining rises by 1, with a second message, `The strike was seen by unknown observers — strategic risk has increased.` This is the **seen line**; the rest of this spec calls it that. If the roll fails or is not made, nothing more is logged and threats remaining stays as it was. Internal stability does not change in any case.
   5. If it is a returning world: its record is marked destroyed, with the number of the current turn (`destroyed_turn`, `known_worlds.md` R10), and its `read_distance` is set to the distance as read (`known_worlds.md` R15). This makes no roll and logs nothing. It is done before the next turn starts, so the world no longer grows, broadcasts or returns. Everything else in this case is as for any hostile civilization, which a returning world always is.
   6. If it is not a known world (`known_world` 0), hostile or harmless: one entry is added at the end of `struck_worlds`, with the bearing of the signal, the distance as read and the number of the current turn (R16; `known_worlds.md` R16). This makes no roll and logs nothing.
3. **Anything else (a natural source):** nothing is gained or lost beyond what was paid and the detection below. Message: `Action completed. No technosignature confirmed — likely natural source.`

Before the case is carried out, the live traces in the target's sector are counted
(R17, step 1). After it, in this order:

1. In all three cases detection rises by the increase from R6, which is 0 if the signal was suppressed. No message is shown for this, nor for its absence.
2. In cases 2 and 3, unless the signal was suppressed, detection rises by 10 for each trace counted, with the message of R17 if there was one, and the strike's own trace is added.
3. The next turn starts (R13).

This holds for a Relativistic Strike, a Dimensional Collapse and an emergency
collapse alike. A hit on a civilization with `known_world` 0 touches no record of a known
world: there is none, and none is made. Items 5 and 6 exclude each other, and cases 1 and
3 have neither.

**When a strike can be seen.** Only by item 4 of case 2, so only a hit on a harmless
civilization, and for all three kinds of strike alike. Being powerful, traits and upgrades
do not change the 0.5.

| What happens | The roll | Threats remaining |
|---|---|---|
| A hit on a harmless civilization | one, chance 0.5 | +1 if true, else unchanged |
| The same while it is suppressed | none | unchanged |
| A hit on a threat, a returning world included | none | −1 |
| A hit on a natural source | none | unchanged |
| A hit on a Hunter, even one that is a civilization | none | unchanged |
| Any miss, an emergency collapse that misses included | none by this rule | R10 to R12 |

**A suppressed strike is not seen.** "Suppressed" is the same question as for the detection
of R6 and the traces of R17, asked of the target before the next turn starts. After a spy that
failed the target is not suppressed, and a hive mind never is, so both make the roll.

The interface shows the count as `Confirmed strikes: {count}`. It starts at 0
each game. (Source: `GameState.__init__`, `_update_ui`.)

### R10. A strike that misses

(Source: `DarkForestGame.use_weapon`.)

For a strike that was not the emergency collapse:

1. Remember which weapon failed. (The choice's text names it, R14.)
2. The choice is now pending.
3. Message: `Failure! {weapon} did not neutralize the signal.`
4. Message: `Command demands a decision: authorize emergency dimensional collapse or hold position and wait it out.`
5. If the signal is a threat (a Hunter always is), detection rises by 20, suppressed or not. Otherwise detection does not change.

The turn does not advance, the signal stays on the scope, and the ending check is
**not** called (R13). What was paid stays paid.

**No known world is added or changed by a first miss.** The choice decides (R11,
R12). A returning world is not marked destroyed, its `read_distance` does not change, and
nothing is added to `struck_worlds`. A miss leaves no trace and pays for none (R17), and neither
does the choice, unless it is an emergency collapse that hits.

### R11. The pending choice

(Source: `DarkForestGame.handle_failure_choice`, `use_weapon`, `_update_ui`,
`_can_decipher`.)

- While it is pending every weapon and Do Nothing is refused without a message.
- The frequency analyzer is closed while it is pending. Any answer is refused with `CHOICE_PENDING`, which logs nothing and changes nothing (`analyzer.md` R7).
- Queueing research and internal security stay available, and both spend resources as usual.
- The cost and effectiveness of the emergency collapse are worked out when it is chosen, not at the miss, from the resources and the owned upgrades of that moment.
- **Research queued now does not help with this choice.** An upgrade becomes owned in the research step of a new turn (`turn_and_endings.md` R4, step 7) or by a right answer on the analyzer. Making the choice comes before the next turn, and the analyzer is closed until it is made. The one exception is a turn started by the emergency teleport, which leaves the choice pending (edge cases 11 and 16).
- **A suppressed signal is still suppressed while the choice is pending,** as nothing clears the spy's state before the next turn (`reconnaissance.md` R11, R13). The one exception is again the emergency teleport, whose new turn ends the suppression (edge case 16).
- Making a choice when none is pending, or after the game is over, does nothing.
- An ending clears a pending choice.

**Emergency Dimensional Collapse:**

1. Work out the cost of a Dimensional Collapse (R4), Logistics included. There is no emergency surcharge. On a returning world that is developing or advanced the cost is × 1.25, as for a Dimensional Collapse chosen normally: 500 instead of 400 at distance 50.
2. If resources < cost: message `Insufficient resources for emergency dimensional collapse.` Nothing else happens and **the choice is still pending**. The player may choose again.
3. Otherwise the choice is no longer pending. Message: `EMERGENCY AUTHORIZATION — dimensional collapse initiated.`
4. Carry out a Dimensional Collapse as in R8, stability damage included, with effectiveness = min(100, R5 result + 35). The 35 (`DESPERATION_COLLAPSE_BONUS`) is added after the upgrade bonus. On a suppressed signal it makes no detection roll, and a hit adds no detection, leaves no trace and is not seen, as in R6, R9 and R17.
5. A hit gives everything in R9 and R17, as for any Dimensional Collapse. On a harmless civilization it can be seen (R9). It pays for the traces live in the sector of the signal now on the scope, and leaves one. A miss: R12.

Its effectiveness with no upgrades: powerful and advanced without fragile 85
(97 with Void, 100 with Void and Oblivion); every other signal 100. So only a
target that is both powerful and advanced can survive one. "Advanced" is the trait:
an advanced world can survive one only if it has `TECHNOLOGICALLY_ADVANCED` too.

**Wait It Out:**

1. The choice is no longer pending. Message: `You hold fire. The signal remains on scope — unresolved.`
2. Detection rises by 12 (`FAILURE_WAIT_DETECTION_BONUS`), for any signal, suppressed or not.
3. Only if the signal is a threat: chance 0.55. If true, threats remaining rises by 1, with the message `The threat matrix worsens while you hesitate.`, and step 4 is skipped.
4. Only if step 3 did not add a threat, and the signal is a civilization: chance 0.35. If true, threats remaining rises by 1, with the message `An uncatalogued technosignature gains strategic momentum.`
   - **4a.** If the signal is a civilization, is not a Hunter, is not an anomaly and has `known_world` 0, it is added to the known worlds, with the number of the turn being ended (`known_worlds.md` R2, R3), its `read_distance` set to the distance as read. If it is a returning world, its `read_distance` is set to the distance as read instead, and nothing else of its record changes (`known_worlds.md` R15). No roll and no message.
5. Ending check. If the game is not over, the next turn starts.

**A threat that escapes step 3 still faces step 4** if it is a civilization, as
every threat except some Hunters is. At most one threat is added.

**Wait It Out keeps its roll for a harmless civilization on purpose, and so differs from
taking no action,** where since Stage 8 a harmless civilization makes no roll and adds no
threat (`archive.md` R6): here the player has already fired at it and missed. A strike can
give the post away whether it hits or not. This is the same reasoning as for a hit that is
seen (R9), but a rule of its own: its chance stays 0.35, its message stays, and suppression
does not prevent it. The roll of R9 is not made when the player waits.

**A returning world makes the rolls of steps 3 and 4 like any hostile civilization.**
Only taking no action spares it its rolls (`archive.md` R6). It is on the list
already, so step 4a does not add it again. Of its record only `read_distance` changes.

Step 4a does not depend on the rolls: a civilization is added whether or not a
threat was. It comes before the ending check, so the list is right also when waiting
ends the game.

| Signal | Rolls made | Chance a threat is added |
|---|---|---|
| hostile civilization (or a Hunter that is a civilization) | 0.55, then 0.35 if that was false | 0.55 + 0.45 × 0.35 = **0.7075** |
| Hunter that is not a civilization | 0.55 | **0.55** |
| harmless civilization | 0.35 | **0.35** |
| natural source | none | **0** |

### R12. An emergency collapse that misses

(Source: `DarkForestGame.use_weapon`, the `desperation` branch.)

1. Message: `Emergency collapse failed. The target endures — the sector will not forget this energy signature.`
2. Detection rises by 25, for any signal, suppressed or not. The 20 from R10 is not added again.
3. If the signal is a threat, threats remaining rises by 1.
   - **3a.** If the signal is a civilization, is not a Hunter, is not an anomaly and has `known_world` 0, it is added to the known worlds, exactly as in R11, step 4a. If it is a returning world, its `read_distance` is set to the distance as read instead, as there. No roll and no message.
4. Ending check. If the game is not over, the next turn starts.

A returning world is not added again and is not marked destroyed. It stays on the
list, with only its `read_distance` set again, and can return as `known_worlds.md` R7
says: once it has developed further, or if it is advanced.

There is no second choice. Resources and universe stability stay paid. In spite of the
words of the message, no trace is left (R17; Open question 19).

### R13. What comes next, and when endings are checked

(Source: `DarkForestGame.use_weapon`, `handle_failure_choice`,
`_advance_after_action`, `next_turn`.)

| Point | Ending check there? | Then |
|---|---|---|
| Refusal | no | the player acts again |
| Hit (normal or emergency) | no | the next turn starts; its own check comes at its end |
| First miss | no | the choice is pending |
| Emergency collapse refused | no | the choice is still pending |
| Emergency collapse missed | **yes**, after R12 step 3a | the next turn, unless the game ended |
| Wait It Out | **yes**, after R11 step 4a | the next turn, unless the game ended |

After a hit, the next turn's income and other events happen before anything is
checked (`turn_and_endings.md`).

**A threat added because the strike was seen (R9) counts at once,** before the next turn
starts and so before the endings are checked. The check of the next turn sees the higher
number.

**No timers.** The prototype waits one second before the next signal after a hit.
That is not a rule: the next turn follows at once (`hub/decisions.md`).

Resolving a strike or a choice must be callable without the next turn starting,
so that its effects can be tested alone. The simplest way is for it to report
what comes next and for the turn code to act on that. Suggested ids:
`PLAYER_ACTS`, `CHOICE_PENDING`, `NEXT_TURN`, `GAME_OVER`.

### R14. Texts shown before acting

(Source: `Technology.WEAPON_DESCRIPTIONS`, `_update_weapon_buttons`,
`_update_failure_buttons`.) The rules supply the values; the interface puts them
in these words. Reading them uses no rolls and changes nothing.

For each weapon, its description, an empty line, then the lines below. `/` marks
a line break in a description.

| Weapon | Description |
|---|---|
| Stealth Probe | Immediate reconnaissance. Does not raise detection. |
| Quantum Spy | Deploy entangled particles for intelligence and tech suppression. / Ineffective against hive-mind targets. / Does not raise detection. |
| Relativistic Strike | Cost-efficient kill vehicle. Successful strikes on confirmed civilizations yield bonus resources. |
| Dimensional Collapse | Ultimate erasure — high cost and universe stability damage. / Successful strikes on confirmed civilizations yield large resource bonuses. |

The descriptions of the two strikes differ from `reference/`: they promise
resources only, since a kill pays nothing else (`hub/decisions.md`, "One
resource"). The Stealth Probe's differs too: the prototype's promises a detection
risk, and there is none (R6). The Quantum Spy's keeps the prototype's two lines and
adds a third, for the same reason.

- `Cost: {cost} res`, followed by ` ({reduction as a whole %}% logistics discount)` if the reduction is above 0. The cost is the one of R4, the world multiplier included, so a Relativistic Strike on a developing world at distance 50 reads `Cost: 100 res`, and with Logistics `Cost: 82 res (18% logistics discount)`. `{cost}` is the cost with one decimal and without a trailing `.0`, the `{number}` of `main_screen.md` R3: 102 is `102` and 65.6 is `65.6`. Only the text is rounded (R4). The line does not say why it is higher (Open question 15).
- `Effectiveness: {effectiveness}%`, followed by ` (includes +{bonus}% from upgrades)` if the bonus is not 0. The full bonus is named even when the 100 limit cut some of it.
- `Detection on use: ×{detection multiplier, 2 decimals}`, only if it is below 1.0. Improved Cloaking is not included in it. It is never shown for the Stealth Probe or the Quantum Spy, whose multipliers are always 1.0 (R3). It keeps its two decimals, because one would hide part of an upgrade's effect, and the play screen does not show it (Open question 16).

**The play screen shows the cost and the effectiveness only, without the notes in
brackets** (`main_screen.md` R5, R6 and its "Differences", item 2). The words above and
those of the choice below are the full texts, kept here for the values they name.

These lines are the same whether or not the signal is suppressed (Open question
12). The spy's block in the readout tells it (`reconnaissance.md` R10). They do not name
live traces either: `Detection on use` is the multiplier of R6 only, and the sector line of
the readout says what traces would add (`main_screen.md`).

A weapon's button is available when resources ≥ cost and the game is not over. It
stays available at 0% effectiveness; using it then gives refusal 4.

While the choice is pending, its two buttons replace the weapons. The panel title
is `Signal Unresolved — Command Decision Required`, or
`HUNTER — OPERATION FAILED — CHOOSE` when a Hunter is active. The texts:

```
Last resort after {weapon that failed} failed.
Cost: {cost} res · Effectiveness: {emergency effectiveness}% (includes +35% emergency bonus)
Heavy universe stability damage if used.
```

```
Do nothing further this turn. The signal stays unresolved.
+12 detection · latent threats may increase.
```

The emergency button is available when resources ≥ its cost.

Punctuation in all messages is exact: "—" is an em dash (U+2014), "·" a middle dot
(U+00B7), "×" a multiplication sign (U+00D7).

### R15. The prototype's look (interface only)

The row "The strike was seen" is not from the prototype. It has the colour of the other
lines that report a new risk. The prototype's row for the loss of internal stability is gone
with its line.

| Message begins | Colour | Bold part |
|---|---|---|
| Not enough resources / ... is ineffective | red | |
| Universe stability decreased | orange | |
| Salvage from confirmed | gold | |
| Strike confirmed ... neutralized | lime | |
| Strike confirmed ... limited strategic value | yellow | |
| The strike was seen | orange | |
| Action completed | gray | |
| Failure! | red | `Failure!` |
| Command demands | orange | |
| Insufficient resources | red | |
| EMERGENCY AUTHORIZATION | red | `EMERGENCY AUTHORIZATION` |
| Emergency collapse failed. | red | `Emergency collapse failed.` |
| You hold fire | gray | |
| The threat matrix | red | |
| An uncatalogued technosignature gains | orange | |

(Source: `use_weapon`, `handle_failure_choice`, `_grant_strike_civ_bonuses`.)

### R16. What a strike records for the galactic map

(`hub/decisions.md`, "The galactic map": "Worlds struck on first contact are on the map".
Not in the prototype.)

A strike that hits a civilization which is not a known world adds one entry to
`struck_worlds` (`known_worlds.md` R16). This holds for the Relativistic Strike, the
Dimensional Collapse and the emergency collapse, whether or not the civilization was a
threat. The distance in it is the distance as read, `KnownWorlds.read_distance(state)`
(`known_worlds.md` R15): the true distance if a Stealth Probe has succeeded on the signal or
the analyzer has verified it, otherwise `distance + range_error`, at least 1. A strike
verifies nothing itself.

**What is recorded for the galactic map, and when.** The same table is in
`known_worlds.md` R15 and `turn_and_endings.md` R5:

| Moment | Step | What is recorded |
|---|---|---|
| New Game | `turn_and_endings.md` R3, step 1 | `struck_worlds` is emptied, and so is the list of known worlds |
| A civilization becomes a known world | taking no action: `archive.md` R6, step 5a. Wait It Out: `weapons.md` R11, step 4a. An emergency collapse that misses: `weapons.md` R12, step 3a. | the new record's `read_distance` is set to the distance as read |
| A known world returns | `turn_and_endings.md` R4, step 3, once its signal is on the scope and before the line is logged | its `read_distance` is set to the distance as read |
| A returning world is left alone | the same three steps as for a civilization that becomes a known world | its `read_distance` is set to the distance as read |
| A strike hits a returning world | `weapons.md` R9, case 2, item 5 | its `read_distance` is set to the distance as read, together with `destroyed_turn` |
| A strike hits a civilization that is not a known world | `weapons.md` R9, case 2, item 6 | one entry is added at the end of `struck_worlds`: the bearing, the distance as read and the turn |

Nothing is recorded in `read_distance` or `struck_worlds` at any other moment.
None of this makes a roll or logs a line, and no rule reads `read_distance` or `struck_worlds`: they are for the galactic map only. The
traces of R17 are kept apart from them, in `sector_traces`, and a rule does read those.

No entry is added for:

- a returning world: its record is marked destroyed instead (R9, item 5)
- a natural source
- a Hunter, even one that is a civilization
- a miss of any strike, whatever the choice after it
- a refused strike or a refused choice

The entry is made in R8, step 8, after the hit roll and after the salvage and the messages
of R9, and before detection rises by the increase of R6. So it is there before the next
turn starts, whatever ending that turn brings. No draw of the R8 table is added or moved.

### R17. The trace a hit leaves in its sector

(`hub/decisions.md`, "Rules for sectors"; `hub/roadmap.md`, Stage 7b. Not in the
prototype.)

A strike that hits leaves a **trace** in the sector of its target. While the trace is
live, the next hit in that sector costs more detection.

**What is kept.** `GameState.sector_traces`, an `Array[Dictionary]`. Each entry is
`{"sector": <id from Ids.SECTORS>, "turn": <int>}`: the sector of the target,
`SignalData.sector()` (`signals.md` R14), and the number of the turn on which it was hit.
The entries are in the order they were made. The array is empty at New Game. No entry is
removed or changed during a run; whether one is live is worked out when it is asked.

**When a trace is live.** While the current turn minus the entry's turn is less than
`SECTOR_TRACE_TURNS` (5). Its **turns left** are 5 − (current turn − its turn). For a
trace made on turn T:

| Current turn | T | T+1 | T+2 | T+3 | T+4 | T+5 and later |
|---|---|---|---|---|---|---|
| Live | yes | yes | yes | yes | yes | **no** |
| Turns left | 5 | 4 | 3 | 2 | 1 | none |

**The functions.** Class `SectorTraces` in `scripts/sim/sector_traces.gd`, new, a
`RefCounted` with static functions only. None of them changes the state, logs a line or
draws from a generator.

| Function | Returns |
|---|---|
| `live_count(state, sector) -> int` | how many live traces the sector has; 0 if none |
| `detection_on_hit(state) -> int` | what a hit on the signal now on the scope would add for traces: `SECTOR_TRACE_DETECTION` (10) × the live count of its sector. 0 for no signal, a Hunter, an anomaly or a suppressed target. |
| `warm_sectors(state) -> Array[Dictionary]` | one `{"sector", "count", "turns_left"}` for each sector with a live trace, in the order of `Ids.SECTORS`. `count` is its live count, and `turns_left` that of the trace that fades next, so the lowest, from 1 to 5. Empty if no sector is warm. |

`detection_on_hit` does not look at the resources, the chance to hit or whether a choice is
pending. It leaves out what the strike adds by R6.

**In the order of a strike.** This is step 8 of R8, on a hit. "Pays" below means: the
target is not a Hunter and is not suppressed. Harmless civilizations and natural sources
pay like threats do.

1. If the target pays, count the live traces in its sector. The amount is 10 for each, the value of `detection_on_hit` at this moment.
2. The case of R9 that applies, with all it does and logs.
3. Detection rises by the increase of R6.
4. If the amount is above 0: detection rises by the amount, and the message is `Strike traced: sector {sector} was still warm. Detection +{amount}.` `{sector}` is the id, such as `NE`. `TurnFacts.trace_detection` is set to the amount and `TurnFacts.trace_sector` to the id of the sector (`turn_report.md` owns `TurnFacts`). If the amount is 0 nothing is logged, and the two fields stay 0 and `&""`.
5. If the target pays, an entry with its sector and the current turn is added at the end of `sector_traces`, also when the amount was 0.
6. The next turn starts (R13).

So the first strike into a cold sector costs nothing extra, and a strike never pays for its
own trace.

**Every strike counts alike:** the Relativistic Strike, the Dimensional Collapse and the
emergency collapse. Upgrades and Improved Cloaking do not change the 10, and neither does
"powerful".

| What happens | Pays for live traces | Leaves a trace |
|---|---|---|
| A hit on a civilization, hostile or harmless, a returning world included | yes | yes |
| A hit on a natural source | yes | yes |
| A hit on any of these while it is suppressed | no | no |
| A hit on a Hunter, even one that is a civilization | no | no |
| A first miss, an emergency collapse that misses, Wait It Out | no | no |
| A refused strike or a refused choice | no | no |

A hive mind is never suppressed (`reconnaissance.md` R13), so a hit on one always pays and
always leaves a trace. A suppressed strike does not touch the traces that are there: they
stay live for as long as they would have been.

**Detection is held at 100** (R6). The message and `trace_detection` give the full amount
of the rule even if less was added, or nothing. Reaching 100 by traces ends nothing by
itself: the endings are checked where R13 says, in the order of `turn_and_endings.md` R6.
That is so too for the strike that removes the last threat.

**There is no random draw** in any of this. The table of rolls in R8 is the same with and
without traces.

**Being traced and being seen are two things.** The trace costs detection for every target
that pays. Being seen (R9) adds a latent threat, and only for a harmless civilization. One
strike can do both, and the traces do not change the chance of being seen.

### Worked runs

**A. A hit.** Hostile civilization, powerful, no traits, distance 50.
Precision and Improved Cloaking owned. Resources 850, detection 10, threats 10.
Relativistic Strike, hit roll 72, salvage roll 28.

- Cost 80: resources 770. Detection increase 30 × 0.85 × 0.9 = 22.95, so 22; no roll.
- Effectiveness 60 + 12 = 72. The roll of 72 hits.
- Confirmed strikes 1, resources 770 + 28 = 798, threats 9, detection 32. The next turn starts.

**B. Two misses.** Hostile civilization, powerful and technologically advanced,
distance 100, no upgrades. Resources 850, detection 20, threats 10, universe
stability 100.

- Relativistic Strike, hit roll 41 against 40: resources 730, detection 40, choice pending. The increase of 30 is not applied.
- Emergency collapse, damage roll 10, hit roll 86 against 85: resources 130, universe stability 90, detection 65, threats 11. The game is not over, so the next turn starts.

**C. One miss, then waiting.** As B up to the choice, then Wait It Out with rolls
of 0.55 or more, then below 0.35: detection 52, threats 11, with the "strategic
momentum" message.

**D. A quiet strike.** Hostile civilization, powerful, no traits, distance 50, no
upgrades. Resources 850, detection 10, threats 10. Quantum Spy, hit roll 10; then
Relativistic Strike, hit roll 60, salvage roll 28.

- Quantum Spy: cost 102, resources 748. Effectiveness 80 − 30 = 50; the roll of 10 succeeds. Detection still 10. The target is suppressed.
- Relativistic Strike: cost 80, resources 668. The increase is 0 and no detection roll is made. Effectiveness 60; the roll of 60 hits.
- Confirmed strikes 1, resources 668 + 28 = 696, threats 9, detection still 10. The next turn starts. Without the spy, detection would be 40 and resources 798.

**E. An advanced world.** A returning world, stage `ADVANCED`, not powerful when it
was first met, no traits, distance 50, no upgrades. Turn 12, resources 850,
detection 10, threats 10, universe stability 100. Relativistic Strike, hit roll 61;
then the emergency collapse, damage roll 10, any hit roll, salvage roll 45.

- Relativistic Strike: cost 80 × 1.25 = 100, resources 750. It is powerful now, so the effectiveness is 60 and the roll of 61 misses. Detection 30, choice pending. The world is not destroyed.
- Emergency collapse: cost 400 × 1.25 = 500, resources 250, universe stability 90. Effectiveness 70 + 35, held at 100. It hits.
- Confirmed strikes 1, resources 250 + 45 = 295, threats 9, detection 30 + 30 = 60. The record's `destroyed_turn` is 12. The next turn starts. Had the world been emerging, the two would have cost 80 and 400.

**F. Warm sectors.** In runs A to E no trace is live at the start. Here seven Relativistic
Strikes hit on seven turns in a row, without a miss. The signals are those of "Signals for
the traces" below, at distance 50. Detection 10 and threats 10 at the start, no traces, no
upgrades. Where the R8 table has the detection roll it is 0.3 or more, so R6 adds 0 but on
turn 13. `S12` is the trace `{"sector": S, "turn": 12}`. Nothing else in the run changes
detection.

| Turn | Target | Live traces in its sector | R6 adds | Traces add | Detection after | `sector_traces` after |
|---|---|---|---|---|---|---|
| 12 | S-a | 0 | 0 | 0 | 10 | S12 |
| 13 | S-b, powerful | 1: S12 | 30 | 10 | 50 | S12, S13 |
| 14 | NE-a | 0 | 0 | 0 | 50 | S12, S13, NE14 |
| 15 | S-c, suppressed | 2: S12, S13 | 0 | 0, suppressed | 50 | S12, S13, NE14 |
| 16 | S-d | 2: S12, S13 | 0 | 20 | 70 | S12, S13, NE14, S16 |
| 17 | S-e | 2: S13, S16 | 0 | 20 | 90 | S12, S13, NE14, S16, S17 |
| 18 | NE-g, a natural source | 1: NE14 | 0 | 10 | 100 | S12, S13, NE14, S16, S17, NE18 |

- Turn 16 is T+4 for S12, which is live for the last time. On turn 17 it has faded, but it stays in the array.
- The log line of turn 16 is `Strike traced: sector S was still warm. Detection +20.`, that of turn 18 `Strike traced: sector NE was still warm. Detection +10.` Turns 12, 14 and 15 have none.
- After the strike of turn 18, before the next turn starts, `warm_sectors` gives `[{"sector": NE, "count": 2, "turns_left": 1}, {"sector": S, "count": 2, "turns_left": 3}]`.
- Six threats were destroyed, so four remain, and the check of the next turn ends the run as "Detected".

**G. A harmless civilization in a warm sector.** S-a of "Signals for the traces" below, but
harmless. Turn 12, resources 850, detection 10, threats 10, internal stability 80, no
upgrades, traces S10 and S11. Relativistic Strike, detection roll below 0.3, hit roll 40,
salvage roll 30.

- Cost 80: resources 770. The increase is 10. The effectiveness is 90, so the roll of 40 hits.
- Confirmed strikes 1, resources 770 + 30 = 800.
- **The last roll is below 0.5: the strike was seen.** Threats 11.
- Detection 10 + 10 + 20 = 40. The trace S12 is added. Internal stability is still 80. The next turn starts.
- The log, in this order: the salvage line with 30; the line on limited strategic value; the seen line; `Strike traced: sector S was still warm. Detection +20.`

**With a last roll of 0.5 or more** everything is the same except that threats stay at 10 and
the seen line is missing.

**Suppressed by a spy first,** with the same hit and salvage rolls: the spy costs 102, so
resources are 748, then 668 after the strike and 698 with the salvage. No detection roll and no
last roll are made. Detection stays 10, threats 10, internal stability 80, traces S10 and S11.
The strike logs the salvage line and the line on limited strategic value only.

## Numbers

All belong in `scripts/sim/balance.gd`. These keep the prototype's names:

| Name | Value | Prototype source |
|---|---|---|
| `MAX_DETECTION_LEVEL` | 100 | `GameConstants` |
| `RELATIVISTIC_CIV_RESOURCE_BONUS` | 28 to 50 | `GameConstants` |
| `DIMENSIONAL_CIV_RESOURCE_BONUS` | 45 to 75 | `GameConstants` |
| `DESPERATION_COLLAPSE_BONUS` | 35 | `GameConstants` |
| `FAILURE_WAIT_DETECTION_BONUS` | 12 | `GameConstants` |

These are inline numbers in the prototype; the names are proposed:

| Proposed name | Value | Prototype source |
|---|---|---|
| `STEALTH_PROBE_BASE_COST` | 30 | none: `hub/decisions.md`, "Reconnaissance and the intel readout". Half the value in `Civilization.get_weapon_cost`. |
| `QUANTUM_SPY_BASE_COST` | 51 | none: the same decision. Half the value in `Civilization.get_weapon_cost`. |
| `RELATIVISTIC_STRIKE_BASE_COST` | 40 | `Civilization.get_weapon_cost` |
| `DIMENSIONAL_COLLAPSE_BASE_COST` | 200 | `Civilization.get_weapon_cost` |
| `WEAPON_COST_DISTANCE_DIVISOR` | 50.0 | `Civilization.get_weapon_cost` |
| `STEALTH_PROBE_BASE_EFFECTIVENESS` | 60 | `Civilization.get_weapon_cost` |
| `QUANTUM_SPY_BASE_EFFECTIVENESS` | 80 | `Civilization.get_weapon_cost` |
| `RELATIVISTIC_STRIKE_BASE_EFFECTIVENESS` | 90 | `Civilization.get_weapon_cost` |
| `DIMENSIONAL_COLLAPSE_BASE_EFFECTIVENESS` | 100 | `Civilization.get_weapon_cost` |
| `EFFECTIVENESS_POWERFUL` | −30 | `Civilization.get_weapon_cost` |
| `EFFECTIVENESS_ADVANCED` | −20 | `Civilization.get_weapon_cost` |
| `EFFECTIVENESS_FRAGILE` | 25 | `Civilization.get_weapon_cost` |
| `EFFECTIVENESS_SPY_HIVE_MIND` | 0 | `Civilization.get_weapon_cost` |
| `EFFECTIVENESS_MIN`, `EFFECTIVENESS_MAX` | 0, 100 | `Civilization.get_weapon_cost`, `_compute_weapon_cost`, `use_weapon` |
| `ANOMALY_WEAPON_COST` | 99999 | `SpecialEvent.get_weapon_cost` |
| `ANOMALY_WEAPON_EFFECTIVENESS` | 0 | `SpecialEvent.get_weapon_cost` |
| `WEAPON_COST_REDUCTION_MAX` | 0.55 | `Technology.weapon_cost_reduction` |
| `COLLAPSE_STABILITY_DAMAGE_MIN`, `COLLAPSE_STABILITY_DAMAGE_MAX` | 5, 15 | `use_weapon` |
| `COLLAPSE_STABILITY_DAMAGE_FLOOR` | 1 | `use_weapon` |
| `WEAPON_DETECTION_POWERFUL` | 30 | `use_weapon` |
| `WEAPON_DETECTION_CHANCE` | 0.3 | `use_weapon` |
| `WEAPON_DETECTION_NORMAL` | 10 | `use_weapon` |
| `IMPROVED_CLOAKING_DETECTION_MULTIPLIER` | 0.9 | `use_weapon` |
| `HIT_ROLL_MIN`, `HIT_ROLL_MAX` | 1, 100 | `use_weapon` |
| `STRIKE_HARMLESS_THREAT_CHANCE` | 0.5 | none: `hub/decisions.md`, "A strike that is seen" (R9) |
| `FAILURE_THREAT_DETECTION` | 20 | `use_weapon` |
| `DESPERATION_FAILURE_DETECTION` | 25 | `use_weapon` |
| `FAILURE_WAIT_THREAT_CHANCE` | 0.55 | `handle_failure_choice` |
| `FAILURE_WAIT_CIV_CHANCE` | 0.35 | `handle_failure_choice` |
| `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` | 1.25 | none: `hub/decisions.md`, "Worlds that remember" |
| `SECTOR_TRACE_TURNS` | 5 | none: `hub/decisions.md`, "Rules for sectors" (R17) |
| `SECTOR_TRACE_DETECTION` | 10 | none: the same decision (R17) |

`STEALTH_PROBE_DETECTION_CHANCE` and `STEALTH_PROBE_DETECTION` have been removed:
they only served the probe's own detection roll, which no longer exists (R6). The
three `WEAPON_DETECTION_...` constants serve the two strikes only.

`STRIKE_HARMLESS_STABILITY_LOSS`, which was 5, has been removed with its log line (Stage 8b).
A strike on a harmless civilization no longer changes internal stability (R9).

Every change to the count of threats or of confirmed strikes in this spec is by 1.
The upgrade values in R3 are data owned by `research_and_upgrades.md`.

## Edge cases

1. **Resources exactly equal to the cost.** Allowed; resources become 0, which is not an ending.
2. **Floating-point costs.** Dimensional Collapse at distance 100 with Logistics works out as 492.00000000000006, so exactly 492 resources are refused though the screen says 492. It is the prototype's behaviour; do not round to fix it. The world multiplier inherits this: 615.0000000000001 for the same on a developing world, so exactly 615 are refused.
3. **A hit roll equal to the effectiveness** hits. One more misses.
4. **A normal Dimensional Collapse on a plain signal** cannot miss (100%). It misses only against powerful or advanced signals.
5. **Detection reaches 100 on the first miss.** The game is not over yet: the choice is offered first. Wait It Out, or a second miss, then ends it as "Detected". An emergency collapse that destroys the last threat wins, because the ending check looks at threats before detection (`turn_and_endings.md`).
6. **Universe stability at 0 or below after a collapse** also ends nothing until the next check, whether the collapse hit or missed. The same exception for the last threat applies.
7. **The last threat is destroyed.** Threats reach 0 at once; the win comes at the check that ends the next turn's start.
8. **A second miss with one threat left** makes it two.
9. **Emergency collapse after a missed Dimensional Collapse** is allowed. Both are paid for, both damage the universe, and each makes its own damage roll.
10. **The emergency collapse is unaffordable.** Trying it any number of times only repeats the message. A retrieval team (`internal_security.md`) can raise resources while the choice is pending, after which it works. Queueing Logistics does not cut the cost in time (R11). Wait It Out is always available, so the player is never stuck.
11. **An upgrade that becomes owned while the choice is pending** counts for the emergency collapse: its cost, its effectiveness, its stability damage and its detection. In play this happens in one way only: the emergency teleport starts a turn, and the research step of that turn finishes a project. A right answer on the analyzer cannot do it, because the analyzer is closed while the choice is pending (R11), also after the teleport. The choice then applies to the new signal (edge case 16).
12. **Missing a natural source.** The choice is still offered. The first miss adds no detection, waiting adds 12 and no threat, and a second miss, which needs a powerful and advanced source, adds 25 and no threat.
13. **Powerful natural sources** cost 30 detection when hit, and what R17 adds for traces, unless they are suppressed.
14. **Internal stability near 0** is untouched by a harmless hit: 3 stays 3 and 0 stays 0, whether the strike was seen or not.
15. **A Hunter missed** follows R10 to R12 like any threat. Its Hunter turns go on counting only as turns start (`hunters.md`).
16. **The emergency teleport used while a missed Hunter's choice is pending.** The teleport starts a new turn and nothing clears the choice, so it stays pending and applies to the new signal: its cost, its effectiveness and the Wait It Out rolls come from that signal, and so does the roll of R9 if the emergency collapse hits it and it is harmless. The new signal is not suppressed, whatever was spied on before. If the new signal is a new civilization, waiting or a second miss adds it to the known worlds, although the player never struck it. If it is a returning world, the emergency collapse costs × 1.25 from developing on and a hit marks that world destroyed; otherwise its record stays as it is. If the new signal is an anomaly, the emergency collapse is unaffordable (R7) and waiting adds 12 detection and no threat. (Source: `emergency_teleport`, `next_turn`, `_update_ui`.)
17. **A repeat signature.** Cataloguing it again changes nothing. "An uncatalogued technosignature gains strategic momentum." is shown even though the strike has just catalogued it: the roll does not look at the archive.
18. **Queueing research while the choice is pending can make the emergency collapse unaffordable.** The price is taken at once and is not refunded. At distance 50 the collapse costs 400: with 450 resources it can be paid for, but after queueing Precision for the Relativistic Strike (80) only 370 are left and it is refused, with the choice still pending. Nothing warns the player. Wait It Out is still available.
19. **A miss on a suppressed target.** Detection rises by 20 if it is a threat. It stays suppressed for the emergency collapse: a hit then adds nothing to the 20. A second miss adds the 25.
20. **A suppressed target with detection near the limit.** A hit at 95 on a powerful target leaves 95, where it would be 100 without the spy.
21. **Hunters and hive minds are never suppressed.** A strike on a Hunter after a Quantum Spy adds detection as always. So does a strike on a hive mind that an upgraded spy succeeded against (`reconnaissance.md` R12, R13), which also pays for traces, leaves one and, if the hive mind is harmless, can be seen. A hit on a Hunter does none of the three (R9, R17).
22. **A new signal alike in every field to a developing world on the list** costs the usual amount. The multiplier goes by the `known_world` of the signal on the scope, never by its signature or by what is on the list.
23. **A returning world that is emerging** costs and does what a new signal with the same fields would. Only the hit marks its record.
24. **A suppressed advanced world.** A hit adds no detection. The cost stays × 1.25 and the effectiveness 30 lower.
25. **A game that ends on Wait It Out or on a missed emergency collapse.** The civilization was added before the check and is on the list after the ending.
26. **The last threat is a returning world.** With one threat remaining, destroying it is a win at the next check, as in edge case 7. The known worlds play no part in that check.
27. **The choice after a miss, on another civilization than the one missed** (edge case 16). An emergency collapse that hits a new civilization adds an entry to `struck_worlds`, with the turn on which it hit. The one that was missed has none.
28. **A signal struck after a failed probe, or after a Quantum Spy.** The entry has the distance with its error. After a probe that succeeded, or a right answer on the analyzer, it has the true distance.
29. **North has two ranges of bearing,** 338 to 359 and 0 to 22 (`signals.md` R14). They are one sector: a hit at 342 makes a hit at 22 dearer, and neither changes the cost of one at 337 (NW) or 23 (NE). The rule compares sectors, never bearings.
30. **A returning world** comes from the same sector at every visit (`signals.md` R14). It pays and leaves a trace like any civilization. Its own earlier visits left none, since a world that returns has never been hit; the traces it pays for are from other targets.
31. **A strike on turn T+4 and on turn T+5.** The first still pays for the trace of turn T, the second does not. A trace is not made to last longer by another hit in its sector: each fades by its own turn.
32. **The emergency teleport between a miss and the emergency collapse** (edge case 16). The miss left no trace. The collapse is counted on the new turn and in the sector of the new signal, so a trace that was live at the miss may have faded, and the new trace has the new turn. The sector of the Hunter that was missed plays no part.
33. **Detection is at 100 before the traces are added,** for example at 85 on a powerful target. The traces add nothing more, but the message is logged with the full amount and the trace is left (R17).
34. **The traces of a finished run** stay in the state until New Game, like the rest of it.
35. **One latent threat left, and a hit on a harmless civilization.** If the strike was seen there are two, otherwise still one. The run is not won either way: the threat that is left must be destroyed.
36. **A harmless hit into a warm sector.** The log lines come in this order, each only if it applies: `EMERGENCY AUTHORIZATION — dimensional collapse initiated.`; `Universe stability decreased by {damage}`; the salvage line; the line on limited strategic value; the seen line; the line of R17 on the warm sector (worked run G).
37. **A harmless hive mind** cannot be suppressed (`reconnaissance.md` R13). A hit on it always makes the roll of R9, also after an upgraded spy that succeeded.
38. **A harmless hit with detection at 100, or universe stability at 0 or below.** The roll is made as always. The added threat changes nothing about the ending that the next check brings.

## How to test

Requirements this puts on the build: signals, resources, detection, stability,
threats, the owned upgrades and the reconnaissance states can be set directly; cost, effectiveness and the
detection increase can each be called alone; a strike and a choice can be resolved
without a scene and without the next turn starting (R13).

For T79 to T96 a test can also set and read the known worlds and their records
(`known_worlds.md`, "How to test"). "**Returning**" means: a hostile signal at
distance 50 without traits, `known_world` 1; its record is number 1, first logged on
turn 5, last seen on turn 12, not destroyed, with the stage named and with the
`read_distance` of the signal on the scope, not verified. The signal is
powerful if the stage is `ADVANCED`, otherwise not, unless the test says more. The
turn is 12, resources 850, detection 10, threats 10, universe stability 100, no
upgrades. In all other tests `known_world` is 0 and the list is empty at the start.

`sector_traces` is empty at the start of every test that does not say otherwise, and a test
that strikes again and again on one state for a statistic empties it before each strike.

**Fixing the rolls.** The rules make known calls in a known order, so a test can
choose their results by choosing the seed. Use a helper: for seed 0, 1, 2 and so
on, make a `RandomNumberGenerator` with that seed, make the same calls in the same
order as the rule will (the table in R8, the steps in R6 and R11), and stop at the
first seed whose results are the ones wanted. Then hand the rule a fresh generator
with that seed. Fail the test if none is found below 100,000, which is ample for
every case here. Example, for a normal Relativistic Strike that must raise
detection and must miss at 90%: find a seed where `randf() < 0.3`, then
`randi_range(1, 100) > 90`.

"No roll" is checked by comparing `rng.state` before and after.

"Statistical" means a seed fixed in the test, 20,000 samples, and each share
within ±0.015 of the target.

Where a worked run or a test starts with threats 10, the test sets that number. A new game
starts with 8 (`turn_and_endings.md`).

Signals are not powerful, have no traits, and there are no upgrades unless stated.
"Hostile" is a civilization and a threat; "harmless" a civilization and not a
threat; "natural" neither.

No signal is suppressed unless a test says so. "**Suppressed by a spy**" means: use
the Quantum Spy on the signal first, with a seed for a hit roll of 1 to 10, its
only draw. That is a success on every target of these tests that is not a hive
mind without upgrades or a Hunter, and at distance 50 it leaves 748 of 850
resources. "**After a failed spy**" is the same with a hit roll of 86 to 100, on a
target the spy has at most 85% against. Then set the seed for the strike.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2 | None needed | Labels and message names as in the tables |
| T2 | R3 | Set the owned upgrades: none, then each upgrade in turn; then one in progress and one in the queue, none owned | Sums and products of R3; an upgrade of one weapon leaves the other three unchanged; the detection multiplier of the Stealth Probe and of the Quantum Spy is 1.0 in every case; the last case gives the values of "With no upgrade" |
| T3 | R3, R4 | Pass upgrade data (test data, not the game's) with reductions 0.3 and 0.4 on one weapon | Reduction 0.55, not 0.7 |
| T4 | R4 | Set distance and Logistics; no rolls | All 24 costs in the table and the three at distance 75 below it, ±0.001. The Quantum Spy's are 52.02, 102, 127.5 and 153 at distance 1, 50, 75 and 100, and with Logistics 42.6564, 83.64, 104.55 and 125.46 |
| T5 | R4 | Distance 50; set powerful, each trait, and `is_hunter` in turn | Cost unchanged |
| T6 | R5 | Set powerful and traits; no rolls | All 44 values of the no-upgrade table |
| T7 | R5 | As T6, with the second, then second and third upgrades | The upgraded table and the values below it |
| T8 | R5 | Set aggressive, then stealthy | Effectiveness unchanged for all four |
| T9 | R5, R7 | Quantum Spy, hive mind, resources 850: no upgrade; Logistics only; Advanced; Advanced and Singularity | 0 and refused; 0 and refused; 10 and accepted; 30 and accepted. Resources 850 after a refusal and 748 after an accepted use at distance 50, whatever its result |
| T10 | R6 | Powerful signal; each row with base 30. The Stealth Probe and the Quantum Spy have no row; they are in T66 and T68 | The increases in the table; no roll |
| T11 | R6 | Seed: `randf() < 0.3`; each row with base 10. (The rows with base 8 were the Stealth Probe's and are gone, and so are the Quantum Spy's; see T66 and T68.) | The increases in the table; also 5 for the Precision and Silent case without cloaking |
| T12 | R6 | Relativistic Strike and Dimensional Collapse, not powerful, not suppressed; seeds: `randf() >= 0.3`, then `randf() < 0.3` | 0, then 10; exactly one roll each time. (The Stealth Probe and the Quantum Spy make none; see T66 and T68.) |
| T13 | R6 | Statistical, no upgrades: Relativistic Strike and Dimensional Collapse; the same number of samples of the Stealth Probe and of the Quantum Spy | The two strikes: 0, 10 in 0.70, 0.30. Stealth Probe and Quantum Spy: 0 every time |
| T14 | R7 | Set in turn: game over; choice pending; resources just below the cost (cost − 0.01) | Refused with no message, no message, message 3. All state and `rng.state` unchanged. |
| T15 | R7 | Quantum Spy, hive mind, resources 0; then 850 | Message 3; then message 4. Nothing else changes, archive included. |
| T16 | R7 | Set resources to the value the cost function returns | Accepted; resources 0 before any salvage (use a natural source) |
| T17 | R7 | An anomaly on the scope, resources 1,000,000, every upgrade owned, each weapon | Refused with message 3; nothing changes |
| T18 | R8 | Dimensional Collapse; seeds for damage rolls 5, 10 and 15, at each of the three upgrade levels | Damage 5, 10, 15; 4, 8, 12; 2, 5, 8, and the message names it |
| T19 | R8 | Pass upgrade data (test data) with stability multiplier 0.1; seed for damage roll 5 | Damage 1 |
| T20 | R8 | Dimensional Collapse on a powerful signal, distance 50; seed for damage 10, hit roll 71 | A miss, yet resources down 400 and universe stability down 10 |
| T21 | R8 | Relativistic Strike on a powerful signal: seeds for hit rolls 60 and 61 | Hit; miss |
| T22 | R8 | As T21, uncatalogued signature | Catalogued in both |
| T23 | R8 | Relativistic Strike | Universe stability unchanged; no stability message |
| T24 | R8 | For each strike: a hit on a hostile civilization, a hit on a natural source, and a miss. (A hit on a harmless civilization, with the last roll of the table, is in T118 and T119.) Replay the calls of the R8 table on a second generator with the same seed | Both generators end with the same `rng.state`. The hit on the civilization has exactly one salvage roll, the others none. |
| T25 | R9 | Worked run A; seed: hit roll 72, salvage 28 | Every value in the run |
| T26 | R9, edge case 14 | **Internal stability is unchanged.** Harmless, a Relativistic Strike, seed: `randf()` 0.3 or more, hit roll 1–90, salvage 30, then the last roll. Internal stability 80 with the last roll below 0.5; 80 with 0.5 or more; 3 with below 0.5; 0 with 0.5 or more | Internal stability 80, 80, 3, 0. Threats 11, 10, 11, 10. Confirmed strikes up 1 and salvage given each time. After the salvage message the line on limited strategic value, then the seen line in the first and the third case only. No other field changes but resources, the catalogue and the records of R16 and R17 |
| T27 | R9 | Natural, seed for a hit with `randf() < 0.3` | Only the cost, detection +10, the catalogue, one trace (R17) and one message change |
| T28 | R9 | 20,000 strikes of each kind on a hostile, fragile civilization (100%, so every one hits), from one fixed seed, resources reset and `sector_traces` emptied each time | Salvage always within 28 to 50 for a Relativistic Strike and 45 to 75 for a Dimensional Collapse, both ends of each range seen |
| T29 | R9 | A Hunter that is a civilization, seed for a hit | No salvage, no confirmed strike, threats unchanged; detection up 30. The rest is in `hunters.md`. |
| T30 | R6, R10 | Hostile and powerful, detection 10; seed: hit roll above 60 | Detection 30, not 40 or 60. Both messages in order; choice pending; signal unchanged; next step `CHOICE_PENDING` |
| T31 | R6, R10 | Harmless, then natural; seed: `randf() < 0.3`, hit roll above 90 | Detection unchanged; choice pending |
| T32 | R10 | Hostile, Precision, Silent and Improved Cloaking owned, powerful; seed for a miss | Detection +20 exactly |
| T33 | R11 | Choice pending: try each weapon and Do Nothing | Nothing changes; no message; no roll |
| T34 | R11 | No choice pending; then game over with one pending: try both choices | Nothing changes |
| T35 | R11 | Choice pending, resources 0: emergency collapse twice; then set resources 850 and choose it again with a seed for a hit | Message twice, still pending, nothing else changed, no roll; then carried out |
| T36 | R11 | Choice pending; set signals plain, powerful, advanced, powerful and advanced; last one with Void, then both upgrades | Emergency effectiveness 100, 100, 100, 85, 97, 100 |
| T37 | R11 | Choice pending on a hostile, powerful, advanced signal at distance 50; seed: damage 10, hit roll 85, any salvage | Hit: resources −400 and salvage in 45 to 75, stability −10, threats −1, detection +30, choice no longer pending |
| T38 | R11 | Choice pending on a powerful, advanced signal at distance 100, resources 500, no upgrades: choose the emergency collapse. Then put Logistics and Void for Dimensional Collapse directly into the owned set and choose it again, any seed | Cost 600, effectiveness 85%, refused, still pending; then 492 and 97%, accepted |
| T39 | R11 | Wait It Out, hostile. Seeds: first `randf() < 0.55`; first `>= 0.55` and second `< 0.35`; first `>= 0.55` and second `>= 0.35` | Threats +1 with the "threat matrix" message and one roll; +1 with the "strategic momentum" message; +0. Detection +12 each time. |
| T40 | R11 | Wait It Out, harmless: seeds `randf() < 0.35`, then `>= 0.35`. Natural: any seed. Hunter that is not a civilization: `randf() >= 0.55` | +1, +0; +0 with no roll; +0 with one roll. Detection +12 each time. |
| T41 | R11 | Statistical, Wait It Out: hostile, harmless | Threat added in 0.7075, 0.35 |
| T42 | R12 | Worked run B; seeds for the rolls named there | Every value in the run; choice not pending; next step `NEXT_TURN` |
| T43 | R12 | Natural, powerful, advanced; choice pending; seed: hit roll above 85 | Detection +25; threats unchanged |
| T44 | R13 | Detection 85, hostile, powerful, threats 5; seed for a miss; then Wait It Out | Detection 100 and the game not over; then over ("Detected") and no next turn |
| T45 | R13 | Detection 80, hostile, powerful, advanced, threats 5, choice pending; seed for a second miss | Over at once ("Detected"); next step `GAME_OVER` |
| T46 | R13 | As T44 with threats 1; after the miss, emergency collapse with a seed for a hit; then start the next turn | Threats 0, detection 100, not over; then victory |
| T47 | R13 | Universe stability 5, Dimensional Collapse, natural, seed for a hit; then start the next turn | Stability 0 or less and not over; then over ("Universe Collapse") |
| T48 | R13 | Hit from T25 | The next step is `NEXT_TURN` in the same call; no timer or scene is used |
| T49 | R6 | Detection 95; a hit on a powerful signal | Exactly 100 |
| T50 | R14 | Relativistic Strike, distance 50, all three upgrades, powerful and advanced. Read it 100 times. | `Cost: 65.6 res (18% logistics discount)`, `Effectiveness: 57% (includes +17% from upgrades)`, `Detection on use: ×0.51`. `rng.state` unchanged. |
| T51 | R14 | As T50 with no upgrades; then add Improved Cloaking | `Cost: 80 res`, `Effectiveness: 40%`, no detection line; the same after |
| T52 | R14 | Missed Relativistic Strike on a powerful, advanced signal at distance 100 | The emergency text with `Relativistic strike`, `Cost: 600 res` and `85%`; the waiting text; the title, and the Hunter title for a Hunter |
| T53 | R1 | Collect the messages of every test above | Word for word as given; none contains `<` or `[` |
| T54 | Edge case 16 | Choice pending on a Hunter; put a harmless signal on the scope as the teleport does; Wait It Out | One roll, against 0.35: the new signal is the one judged |
| T55 | Numbers | None needed | A test reads each constant and compares it with the tables. `STRIKE_HARMLESS_THREAT_CHANCE` is among them (see also T126). The two salvage ranges are the only salvage constants. The three constants that "Numbers" says were removed are not defined. |
| T56 | R14 | None needed | The four descriptions, word for word, with their line breaks. The Stealth Probe's is `Immediate reconnaissance. Does not raise detection.` The Quantum Spy's has three lines, the last `Does not raise detection.` |
| T57 | R14 | Relativistic Strike, distance 50: resources 80, then 79.99, then 80 with the game over. Quantum Spy, hive mind, resources 850. Choice pending, distance 100: resources 600, then 599.99. | Available, not, not. Available, at 0%. Emergency button available, then not; Wait It Out available both times. |
| T58 | R9 | A new game, after one with confirmed strikes | Confirmed strikes 0 |
| T59 | R9 | One upgrade owned, one in progress with progress 1, one in the queue. A hit on a hostile civilization with each strike, seed for a hit, without the next turn starting | **A kill changes no currency other than resources.** They change by −cost and + the amount in the salvage line: 28 to 50 for a Relativistic Strike, 45 to 75 for a Dimensional Collapse. The line is `Salvage from confirmed civilization: +{resources} resources.` The owned set, the item in progress, its progress and the queue are unchanged. |
| T60 | R11, edge case 10 | Choice pending on a natural signal at distance 50, resources 380: emergency collapse. Then a retrieval team, seed: `randf() < 0.6`, `randi_range(20, 80)` = 80. Then the emergency collapse again, any seed (it is at 100%) | Refused, still pending; resources 380 − 50 + 80 = 410; then accepted, resources 10 |
| T61 | R11, edge case 18 | Choice pending on a natural signal at distance 50, resources 450: queue Precision for the Relativistic Strike, then emergency collapse; then Wait It Out | Queued, resources 370; refused with the insufficient-resources message, still pending, resources still 370, `rng.state` unchanged; then accepted |
| T62 | R11 | Choice pending on a powerful, advanced signal at distance 50, resources 1,000, no upgrades: read the emergency cost and effectiveness, queue Void for Dimensional Collapse, read them again | 400 and 85% both times; resources 800; Void is in progress, not owned |
| T63 | Edge cases 11, 16 | Choice pending on a Hunter, Emergency Teleport owned, Logistics for Dimensional Collapse in progress with progress 2, detection 10, internal stability 80, resources 850. Use the teleport. Try seeds 1, 2, 3 and so on, each from the same state, until the new signal is ordinary; fail after 5,000. Then the emergency collapse. | After the teleport: Logistics owned, choice still pending, resources 850 − 250 + 7 = 607, emergency cost 200 × (1 + distance / 50) × 0.82 with the new signal's distance (±0.001). Then accepted at that cost. |
| T64 | R3, R4, R5 | A hostile, powerful signal at distance 50, resources 850, an upgrade for the Relativistic Strike in progress with progress 2 (set directly): Precision, and in a fresh game Logistics. Read the strike's cost, effectiveness and detection multiplier, submit the signal's own type to the analyzer, read them again | Precision: 80, 60%, 1.0; then 80, 72%, 0.85. Logistics: 80, 60%, 1.0; then 65.6 (±0.001), 60%, 1.0. The upgrade is owned; the same turn and the same signal; `rng.state` unchanged |
| T65 | R11 | Choice pending on a hostile, powerful, advanced signal at distance 50, no upgrades owned, Void for Dimensional Collapse in progress with progress 2, `analyzer_attempts_left` 2: submit the signal's own type to the analyzer, then another of its answers. The same with a Hunter of the same fields | Refused with `CHOICE_PENDING` and `PLAYER_ACTS` every time; nothing logged; all state, both analyzer fields included, and `rng.state` unchanged; the choice still pending; Void still in progress with progress 2; the emergency collapse still costs 400 at 85% |
| T66 | R6 | Work out the Stealth Probe's increase alone, any seed, on a signal that is not powerful and on a powerful one, with each upgrade set: none; Cloaked and Phantom; Improved Cloaking; all three | 0 in all eight cases; `rng.state` unchanged, so no roll. Whole uses of the probe, with success and failure, are in `reconnaissance.md` T34 to T37. |
| T67 | R3, R14 | Stealth Probe, plain signal at distance 50: no upgrades; then Logistics, Cloaked and Phantom; then Improved Cloaking as well | `Cost: 60 res`, `Effectiveness: 60%`; then `Cost: 49.2 res (18% logistics discount)`, `Effectiveness: 83% (includes +23% from upgrades)`; the same after. No `Detection on use` line in any of the three. |
| T68 | R6 | Work out the Quantum Spy's increase alone, any seed, on a signal that is not powerful and on a powerful one, with each upgrade set: none; Advanced and Singularity; Improved Cloaking; all three | 0 in all eight cases; `rng.state` unchanged, so no roll. Whole uses of the spy are in `reconnaissance.md` T38 to T41. |
| T69 | R3, R14 | Quantum Spy, plain signal at distance 50: no upgrades; then Logistics, Advanced and Singularity; then Improved Cloaking as well | `Cost: 102 res`, `Effectiveness: 80%`; then `Cost: 83.6 res (18% logistics discount)`, `Effectiveness: 100% (includes +30% from upgrades)`; the same after. No `Detection on use` line in any of the three. |
| T70 | R6 | Suppressed (set the spy's state directly to `SUCCEEDED`): work out the increase of each strike alone, any seed, on a hostile signal that is not powerful and on a powerful one, with no upgrades; with Precision and Silent; with Improved Cloaking; with all three. Then detection 95 and a whole Relativistic Strike that hits the powerful one | 0 every time; `rng.state` unchanged, so no roll. Then detection exactly 95. |
| T71 | R6, R8, R11, worked run D | **A strike on a suppressed target is silent.** Hostile, distance 50, resources 850, detection 10, threats 10, universe stability 100; not powerful, then in fresh games powerful; suppressed by a spy each time. (a) Relativistic Strike, seed: hit roll 1–60, salvage 28. (b) Dimensional Collapse, seed: damage 10, hit roll 1–70, salvage 45. (c) Relativistic Strike with a seed for a hit roll 91–100, a miss; then the emergency collapse with the seed of (b). (d) As (a) on a natural signal, without salvage. On a second generator with the seed of the last strike make the calls of the R8 table without the `randf()` | For both kinds of target: (a) detection 10, resources 696, threats 9. (b) detection 10, resources 393, threats 9, universe stability 90. (c) detection 30 after the miss and still 30 after the hit, resources 313, threats 9, universe stability 90. (d) detection 10, resources 668, threats 10. `rng.state` equal on both generators every time: one draw and the salvage for (a), two and the salvage for (b) and the collapse of (c), one for (d) and for the miss of (c). |
| T72 | R6, R8, R11 | **Without a spy a strike adds detection as before.** (a), (b) and (c) of T71 with no spy. First on a hostile, powerful signal, with the seeds of T71. Then on a hostile one that is not powerful, with seeds that include the `randf()` where the R8 table has it: once below 0.3 and once at 0.3 or above, in (a), in (b) and in the collapse of (c). In the miss of (c) it may be anything. | Powerful: (a) 40; (b) 40; (c) 30 after the miss, 60 after the hit. Not powerful, below 0.3 and then not: (a) 20, 10; (b) 20, 10; (c) 30 after the miss, then 40, 30. `rng.state` equals that of a second generator that made the calls of the R8 table, the `randf()` included when the signal is not powerful. Resources (a) 798, (b) 495, (c) 415. |
| T73 | R6, R8 | **A failed spy suppresses nothing.** T72 again, each strike after a failed spy | The same detection and the same draws as in T72. Resources 696, 393 and 313, as in T71. |
| T74 | R10, R11, R12 | **What a miss costs is the same on a suppressed target.** Distance 50, resources 850, detection 10, threats 10, universe stability 100, suppressed by a spy. (a) Hostile, Relativistic Strike, seed: hit roll 91–100; then Wait It Out, seed: `randf() >= 0.55`, then `>= 0.35`. (b) Hostile and powerful, Dimensional Collapse, seed: damage 10, hit roll 71–100. (c) Hostile, powerful and advanced, Relativistic Strike, seed: hit roll 41–100; then the emergency collapse, seed: damage 10, hit roll 86–100. (d) Harmless, as (a), with a seed for Wait It Out of `randf() >= 0.35` | (a) 30 after the miss, choice pending, both messages of R10; 42 after waiting; threats 10. (b) 30, resources 348, universe stability 90, choice pending. (c) 30, then 55; threats 11; resources 268; universe stability 90; choice not pending; next step `NEXT_TURN`. (d) 10, then 22; threats 10. |
| T75 | R4, R5, R8, R14 | **Suppression changes nothing else,** the traces of R17 and being seen (R9; T121) apart. Distance 50, no upgrades; a signal that is plain, powerful, and powerful and advanced. Read each strike's cost, effectiveness and texts and the emergency effectiveness, with the spy's state `UNUSED` and then set directly to `SUCCEEDED`. Then a Dimensional Collapse on the plain signal with each state, seeds for damage rolls 5, 10 and 15, with no upgrades and with Void and Oblivion. Then each strike on the powerful hostile signal with each state, from the same seed for a hit | Equal with both states: costs 80 and 400; effectiveness 90, 60, 40 and 100, 70, 50; emergency 100, 100, 85; every text of R14. Damage 5, 10, 15 and 2, 5, 8 with both. On the powerful signal everything the strike changes, salvage and `rng.state` included, is equal with both states, except detection, 40 without and 10 with, and `sector_traces`, one entry without and none with (R17). |
| T76 | R6, R11, edge case 16 | **Suppression ends with the signal.** Hostile, suppressed by a spy; then the next turn starts, by taking no action; in a second game New Game instead. In a third set an active Hunter and Emergency Teleport as owned, a failed-strike choice as pending and the spy's state directly to `SUCCEEDED`, and use the teleport. Afterwards put a hostile, powerful signal at distance 50 on the scope directly, with no Hunter and no anomaly active, resources 850 and detection 10, and touch no reconnaissance state. In the first two games a Relativistic Strike with a seed for hit roll 1–60; in the third the emergency collapse with a seed for hit roll 1–70 | Detection 40 in all three games |
| T77 | R6, `reconnaissance.md` R12, R13 | **A hive mind is not suppressed.** Hostile, hive mind, distance 50, resources 850, detection 10, the Quantum Spy's Advanced owned; the spy with a hit roll of 1–10 (its effectiveness is 10). Then a Relativistic Strike, seed: `randf() < 0.3`, hit roll 1–90, salvage 28. In a fresh game the same on a powerful one, seed: hit roll 1–60, salvage 28 | The spy succeeds both times; resources 748, detection 10. After the strike detection 20, with the detection roll made; on the powerful one 40. Resources 696 both times. |
| T78 | R6, `reconnaissance.md` R8, R13 | **A Hunter is not suppressed.** A Hunter (powerful, advanced, aggressive) at distance 50, resources 850, detection 10; the Quantum Spy, any seed; then a Relativistic Strike, seed: hit roll 1–40. In a fresh game set the spy's state directly to `SUCCEEDED` instead of using it | Detection 10 after the spy and 40 after the strike; 40 in the second game as well |
| T79 | R4 | **The cost for each stage and weapon.** No rolls. Returning, each of the three stages, distance 1, 50 and 100, with and without the weapon's Logistics, all four weapons: 72 costs | `EMERGING`: the 24 of the first table of R4. `DEVELOPING` and `ADVANCED`: the 12 of the second table for the two strikes, and the 12 of the first for the Stealth Probe and the Quantum Spy. ±0.001 |
| T80 | R4, R7, R8, R14 | **One number to compare, to pay and to show.** Returning, developing. Resources set to what the cost function returns, then 0.01 less; a Relativistic Strike, seed: `randf()` any, hit roll 91–100. The same on an advanced one with a Dimensional Collapse, seed: damage any, hit roll 71–100. Read the text and the button first | The texts say `Cost: 100 res` and `Cost: 500 res`, and the button is available, then not. Accepted, resources exactly 0; then refused with message 3 of R7 and nothing changed. With Logistics the first text is `Cost: 82 res (18% logistics discount)`. |
| T81 | R4, edge case 22 | No rolls. The list holds a developing world made from a hostile signal; on the scope a signal equal to it in every field with `known_world` 0. Then a Hunter and an anomaly | The usual cost for all four weapons; the Hunter's the usual one; the anomaly's 99999 |
| T82 | R5, R11 | No rolls. Returning, each stage, first not powerful when first met, then powerful; then `ADVANCED` with the trait `TECHNOLOGICALLY_ADVANCED` | The three rows of the last table of R5, the emergency column included; then 10, 30, 40, 50 and 85 |
| T83 | R6 | Each strike's increase alone: advanced, any seed; developing, seeds `randf() < 0.3` and `>= 0.3`; advanced and suppressed, any seed. Then an advanced one suppressed by a spy, seed for the strike: hit roll 60, salvage 28 | 30 with `rng.state` unchanged; 10 and 0, one roll each; 0 with `rng.state` unchanged. The whole strike costs 100, hits, leaves detection at 10, resources 850 − 102 − 100 + 28 = 676, and destroys the world. |
| T84 | R9 | **A hit marks the world, whatever the strike.** Returning, each stage; a Relativistic Strike, a Dimensional Collapse, and with a choice pending the emergency collapse; seeds for a hit. Beside each, from the same seed, the same signal with `known_world` 0 and an empty list | `destroyed_turn` 12; the record otherwise unchanged; still one record. Everything else equals the second game, `rng.state` and log included, except that the resources are lower by a quarter of the usual cost for developing and advanced, and that only the second game has an entry in `struck_worlds`. The second game's list stays empty. |
| T85 | R10 | **A miss marks nothing.** Returning, advanced; a Relativistic Strike, seed: hit roll 61–100; in a fresh game a Dimensional Collapse, seed: damage any, hit roll 71–100. Then the same with `known_world` 0 and an empty list | Choice pending, detection 30. The record is unchanged in every field, `destroyed_turn` 0. In the second pair the list is empty while the choice is pending. |
| T86 | R11, step 4a | **Wait It Out records a civilization.** Choice pending, a fresh game for each: hostile and harmless, with each seed of T39 and T40; natural; a Hunter that is a civilization; one that is not; an anomaly | One record each time for hostile and harmless: number 1, `first_turn` and `last_seen_turn` 12, `EMERGING`, not destroyed, its signal equal to the one on the scope, whose `known_world` is still 0. None for the others. Threats, detection, messages and number of rolls as in T39 and T40. |
| T87 | R12, step 3a | **A missed emergency collapse records a civilization.** Choice pending, powerful and with the trait `TECHNOLOGICALLY_ADVANCED`; seed: damage any, hit roll 86–100: hostile, harmless, natural, a Hunter that is a civilization, one that is not. Then hostile with a hit roll of 1–85 | 1, 1, 0, 0, 0 records, with the values of T86; then none. Messages, detection and threats as in T42 and T43. |
| T88 | R11, R12, R13, edge case 25 | Hostile, threats 5, choice pending: detection 90, Wait It Out, any seed; then powerful with `TECHNOLOGICALLY_ADVANCED`, detection 80, emergency collapse, seed: hit roll 86–100 | Over ("Detected") on turn 12 both times, next step `GAME_OVER`, one record with `first_turn` 12 |
| T89 | R11, R12 | **A listed world is not added again.** Returning, developing, choice pending; Wait It Out, seed: `randf() >= 0.55`, then `< 0.35`. In a fresh game returning, advanced, with `TECHNOLOGICALLY_ADVANCED`; the emergency collapse, seed: damage 10, hit roll 86–100 | Both rolls made, detection 22, threats 11, the "strategic momentum" message. Then resources 350, universe stability 90, detection 35, threats 11. Each time one record, unchanged in every field. |
| T90 | R4, R11, R14 | **The emergency collapse at the higher cost.** Returning, developing, choice pending: resources 500, then 499.99; read the text, then choose it, any seed. The same with `EMERGING` and 400 | Text: `Cost: 500 res · Effectiveness: 100% (includes +35% emergency bonus)`. Accepted, resources 0 before the salvage; then the insufficient-resources message, still pending, `rng.state` and the record unchanged. `EMERGING`: `Cost: 400 res`, accepted. |
| T91 | R4 to R11 | Worked run E; seeds: hit roll 61; then damage 10, any hit roll, salvage 45 | Every value in the run |
| T92 | R7, R9, R11 | An empty list, hostile, a fresh game for each: a Relativistic Strike that hits; one refused for want of resources; the emergency collapse refused for want of resources; a choice made when none is pending | The list is empty each time |
| T93 | Edge case 16 | A missed Hunter's choice pending; then put on the scope as the teleport does, on turn 13, a fresh game for each: a harmless signal, Wait It Out; a natural one, Wait It Out; a returning world, developing, Wait It Out; the same, the emergency collapse with a seed for a hit | One record with `first_turn` 13; none; one, unchanged; one, `destroyed_turn` 13, paid 500 |

**The record for the galactic map.** T and H are the signals of `known_worlds.md`, "How to
test": civilizations, T a threat at distance 50, H harmless at distance 80, both with
`range_error` 3 and without traits, not powerful. The turn is 12. Actions are resolved
without the next turn.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T94 | R9, R16 | **A hit on first contact is recorded.** A fresh game for each strike, a Relativistic Strike, a Dimensional Collapse and with a choice pending the emergency collapse; for each of T and H; and for each of: nothing used; the probe's state set to `FAILED`; the spy's to `SUCCEEDED`; the probe's to `SUCCEEDED`; `analyzer_verified` true. Seed: damage any (not for the Relativistic Strike), `randf()` 0.3 or more (not after the spy, which suppresses), hit roll 1–90 | `struck_worlds` is exactly `[{"bearing": b, "distance": d, "turn": 12}]`, all three int, b the `bearing()` of the signal; d is 53 for T and 83 for H in the first three, 50 and 80 in the last two. The list of known worlds is empty. |
| T95 | R9, R10, R16 | **Nothing else is recorded.** `struck_worlds` empty at the start, a fresh game for each. Each of the three strikes, seed for a hit: on a natural source; on a Hunter that has the fields of T; on a returning world, developing. On T: a Relativistic Strike that misses, seed: hit roll 91–100, and then Wait It Out, any seed; a strike refused for want of resources; an emergency collapse refused for want of resources; taking no action; a Stealth Probe and a Quantum Spy, any seed. On T, powerful and with `TECHNOLOGICALLY_ADVANCED`, a choice pending: the emergency collapse, seed: damage any, hit roll 86–100. The emergency teleport. Every choice of every anomaly, any seed | `struck_worlds` empty after each |
| T96 | R16, edge case 27, `known_worlds.md` edge case 28 | **The order.** Resources 5,000. T on turn 12, H on turn 13, a second signal equal to T in every field on turn 14, each put on the scope directly and hit by a Relativistic Strike, seed: `randf()` 0.3 or more, hit roll 1–90. In a fresh game a choice carried over to turn 13 as in T93, with T on the scope: the emergency collapse, any seed | Three entries in this order: distances 53, 83 and 53, turns 12, 13 and 14, the first and the third with the same bearing. Then one entry, distance 53, turn 13. |

**Signals for the traces.** For T97 to T115 and T118 to T129. Each is at distance 50 with `range_error` 0, without
traits, not powerful unless the test says so, and with `known_world` 0. The bearing and the
sector follow from the fields (`signals.md` R14).

| Name | `phase` | `source` | `threat_level` | Bearing | Sector |
|---|---|---|---|---|---|
| S-a | `BLUE_SHIFT` | `HABITABLE_PLANET` | 50 | 164 | S |
| S-b | `BLUE_SHIFT` | `HABITABLE_PLANET` | 30 | 193 | S |
| S-c | `BLUE_SHIFT` | `HABITABLE_PLANET` | 35 | 173 | S |
| S-d | `BLUE_SHIFT` | `HABITABLE_PLANET` | 38 | 185 | S |
| S-e | `BLUE_SHIFT` | `HABITABLE_PLANET` | 42 | 194 | S |
| S-g | `BLUE_SHIFT` | `GAS_GIANT` | 6 | 177 | S |
| NE-a | `BLUE_SHIFT` | `HABITABLE_PLANET` | 23 | 42 | NE |
| NE-b | `BLUE_SHIFT` | `HABITABLE_PLANET` | 60 | 23 | NE |
| NE-g | `BLUE_SHIFT` | `GAS_GIANT` | 16 | 40 | NE |
| N-a | `BLUE_SHIFT` | `HABITABLE_PLANET` | 44 | 342 | N |
| N-b | `BLUE_SHIFT` | `HABITABLE_PLANET` | 43 | 22 | N |
| NW-a | `RED_SHIFT` | `HABITABLE_PLANET` | 4 | 337 | NW |

Those from a habitable planet have the type `COMPLEX` and are hostile civilizations, or
harmless if a test says so. S-g and NE-g are natural sources with the type `NATURAL`.

The start is turn 12, resources 5,000, detection 10, threats 10, universe stability 100, no
upgrades, both reconnaissance states `UNUSED`, no traces. `S10` means the entry
`{"sector": &"S", "turn": 10}`, set by hand. "**The mixed traces**" are S7, S8, NE11, S10 in
that order: on turn 12 S has two live ones, S8 and S10. "**Suppressed**" is the spy's state set
to `SUCCEEDED`. "The three strikes" are the Relativistic Strike, the Dimensional Collapse
and, with a choice pending, the emergency collapse. The seed is for a hit: damage any (not for the
Relativistic Strike), the detection roll where the R8 table has it, hit roll 1–40. That roll is "quiet",
0.3 or more, unless a test says "raises", below 0.3. Actions are resolved without the
next turn unless a test says otherwise, and with a fresh `TurnFacts`, "the facts".

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T97 | R17 | **When a trace is live.** No rolls. Traces S12, S14, NE14; `live_count` of S and of NE on turns 14, 16, 17, 18 and 19; the other six sectors on turn 14; every sector with no traces | S: 2, 2, 1, 1, 0. NE: 1, 1, 1, 1, 0. The others 0. The whole state unchanged after each |
| T98 | R17 | **The warm sectors.** No rolls. Traces S12, NE14, S16 on turns 16, 17, 19 and 21. S12 alone on turn 12. One trace of turn 12 for each sector, added in the reverse order of `Ids.SECTORS`, on turn 12. No traces | Turn 16: `[{NE, 1, 3}, {S, 2, 1}]`, as sector, `count`, `turns_left`. Turn 17: `[{NE, 1, 2}, {S, 1, 4}]`. Turn 19: `[{S, 1, 2}]`. Turn 21: `[]`. S12 alone: `[{S, 1, 5}]`. Then all eight in the order of `Ids.SECTORS`. Then `[]`. Each entry has exactly the three keys. State unchanged |
| T99 | R17 | **What a hit would add.** No rolls. The mixed traces and N11. On the scope in turn: nothing; a Hunter with the fields of S-a; an anomaly, whose `sector()` is N; S-a suppressed. Then S-a: hostile, harmless, powerful; with the spy's state `FAILED`; with the probe's `SUCCEEDED`; with `HIVE_MIND` and the spy's state `SUCCEEDED`; with Precision, Silent and Improved Cloaking owned; with a choice pending; with resources 0. Then S-g; NE-a; NW-a | 0, 0, 0, 0. 20 for every S-a after that. 20; 10; 0. State unchanged |
| T100 | R17 | **A first hit pays nothing and leaves a trace.** No traces. Each of the three strikes on S-a, on S-a as harmless, and on S-g | Detection 10; `sector_traces` is exactly `[{"sector": &"S", "turn": 12}]`, the turn an int; no line begins with `Strike traced`; the facts have `trace_detection` 0 and `trace_sector` `&""` |
| T101 | R17 | **A hit pays for each live trace.** The mixed traces. Each of the three strikes on S-a, on S-a as harmless and on S-g: quiet; raises; and powerful. On the harmless one the seed goes on: any salvage, last roll 0.5 or more, so not seen | Detection 30, 40, 60. The last line is `Strike traced: sector S was still warm. Detection +20.`, after those of R9. `sector_traces` is S7, S8, NE11, S10, S12. The facts have 20 and `&"S"` |
| T102 | R17, R6 | **Upgrades do not change the 10.** The mixed traces, S-a powerful: a Relativistic Strike with Precision, Silent and Improved Cloaking owned; a Dimensional Collapse with Improved Cloaking owned | Detection 10 + 13 + 20 = 43; 10 + 27 + 20 = 57. The line says `+20` both times |
| T103 | R17, `reconnaissance.md` R13 | **A suppressed strike is silent here too.** The mixed traces. Each of the three strikes on S-a, on S-a powerful and on S-g, suppressed. After each: turn 13, the spy's state `UNUSED`, S-b on the scope, a Relativistic Strike | Detection 10, `sector_traces` still S7, S8, NE11, S10, no `Strike traced` line, facts 0 and `&""`. Then detection 20, for S10 alone, and S13 is added |
| T104 | R17 | **A hive mind pays.** The mixed traces, S-a with `HIVE_MIND` and the spy's state `SUCCEEDED`; a Relativistic Strike | Detection 30; S12 added |
| T105 | R17 | **A Hunter does neither.** The mixed traces. Each of the three strikes on an active Hunter with the fields of S-a, powerful, a civilization; and on one that is not a civilization | Detection 40, from R6 alone; traces unchanged; no `Strike traced` line; facts 0 and `&""` |
| T106 | R17, R10 to R12 | **What does not hit does neither.** Traces S10, S11. On S-a: a Relativistic Strike, hit roll 91–100; then Wait It Out, any seed. Powerful with `TECHNOLOGICALLY_ADVANCED`, a choice pending: the emergency collapse, hit roll 86–100. A strike and an emergency collapse refused for want of resources. Taking no action. A Stealth Probe and a Quantum Spy, any seed | Detection 30 after the miss, then 42; 35; unchanged for the refusals and the two reconnaissance weapons. Traces S10, S11 after each; no `Strike traced` line; wherever facts are filled in, 0 and `&""` |
| T107 | R17, R11 | **The emergency collapse after a miss.** Traces S10, S11. S-a, a Relativistic Strike, hit roll 91–100; then the emergency collapse, a hit. The same suppressed | 30 after the miss, 50 after the hit; traces S10, S11, S12, so one new one. Suppressed: 30 and 30; traces S10, S11 |
| T108 | R17 | **The last turn of a trace.** Trace S12. S-b on turn 16, and in a fresh game on turn 17; a Relativistic Strike | Turn 16: detection 20, traces S12, S16. Turn 17: detection 10, no `Strike traced` line, traces S12, S17 |
| T109 | R17, R8 | **No random draw.** Each of the three strikes on S-a, on S-a powerful, on S-a suppressed and on S-g, from the same seed twice: with the mixed traces and with none | `rng.state` equal after both, and equal to that of a second generator that made the calls of the R8 table. Everything else is equal except: `sector_traces`; and, if not suppressed, detection (20 higher), the `Strike traced` line and the two facts |
| T110 | R17, R13 | **Held at 100, with the endings where they were.** S-a, a Relativistic Strike, threats 5, then in fresh games threats 1: detection 85, powerful, trace S11; detection 95, traces S10, S11; detection 80, traces S10, S11. Then start the next turn, any seed | Detection exactly 100 after each strike and the game not over. The lines say `+10`, `+20`, `+20`, and so do the facts. After the next turn starts: "Detected" with 5 threats before the strike, `MISSION_COMPLETE` with 1 |
| T111 | R17, edge case 32 | **A teleport between the miss and the collapse.** An active Hunter, traces S8, S10; a Relativistic Strike that misses, hit roll 91–100, on turn 12. Then as the teleport leaves it: no Hunter, turn 13, the choice still pending, detection set to 10, S-a on the scope; the emergency collapse. In a second game NE-a | Traces S8, S10 after the miss. S-a: detection 20, for S10 alone, traces S8, S10, S13. NE-a: detection 10, traces S8, S10, NE13 |
| T112 | R17, edge case 29 | **North is one sector.** N-a on turn 12, then on turn 13, a fresh game for each: N-b; NE-b; NW-a. Relativistic Strikes | After turn 13 detection 20, 10, 10; the second entry N13, NE13, NW13; only the first logs `Strike traced: sector N was still warm. Detection +10.` |
| T113 | R17, edge case 30 | **A returning world.** "Returning", developing, with the fields of S-a, resources 5,000, trace S11: each of the three strikes | Detection 20; traces S11, S12; the record's `destroyed_turn` 12 |
| T114 | R17, worked run F | The seven strikes of the run on one state, turn, signal and the spy's state set by hand before each | Every value in the table, the log lines and `warm_sectors` as given; then start the next turn, any seed: "Detected" |
| T115 | R17 | **Traces are kept, and a new game has none.** Traces S12, NE12: start turns 13 to 18 without an action, any seed under which the game goes on. Then New Game | `sector_traces` still S12, NE12 on turn 18, and `warm_sectors` `[]`. After New Game `[]` |
| T116 | Numbers | None needed | `SECTOR_TRACE_TURNS` is 5 |
| T117 | Numbers | None needed | `SECTOR_TRACE_DETECTION` is 10 |

**Being seen.** T118 to T129 use the start, the signals and the words of the tests above.
Internal stability is 80. "**H-a**" is S-a as harmless. The seed of a hit on H-a is that of the
tests above, then the salvage named or any, and then the last roll of R8: "**seen**" is below
0.5, "**not seen**" 0.5 or more. "**The draws agree**" means: a second generator with the same
seed makes exactly the calls of the R8 table that the test names, and ends with the same
`rng.state`.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T118 | R8, R9 | **Seen: one latent threat more.** Each of the three strikes on H-a and on H-a powerful; quiet, salvage 30 for the Relativistic Strike and 45 for the others, seen | Threats 11. The last two lines are the line on limited strategic value and the seen line, word for word as in R9. Confirmed strikes 1; internal stability 80; detection 10, and 40 if powerful; resources 4,950, and 4,645 for the two collapses; one trace and one entry in `struck_worlds`; `result` of the facts `HIT_HARMLESS`; next step `NEXT_TURN`. The draws agree, all the way to the last roll |
| T119 | R8, R9 | **Not seen: none more.** T118 with not seen | Everything as in T118, the draws included, except: threats 10, and the last two lines are the salvage line and the line on limited strategic value. The seen line is not in the log |
| T120 | R8, R9 | **No roll for anything else that is hit.** Each of the three strikes, quiet where the table has that roll, on: S-a; "Returning", developing, with the fields of S-a; S-g; an active Hunter with the fields of S-a; the same Hunter, not a civilization | Threats 9, 9, 10, 10, 10. The draws agree, without a last roll: the salvage is the last for the first two, the hit roll for the others. No seen line |
| T121 | R9, R6, `reconnaissance.md` R13 | **A suppressed strike is not seen.** Each of the three strikes on H-a and on H-a powerful, suppressed | Threats 10, detection 10, internal stability 80, no trace. The last line is the one on limited strategic value. The draws agree, without a detection roll and without a last roll |
| T122 | R9, edge case 37 | **What is not suppressed can be seen.** Each of the three strikes, seen: on H-a with the spy's state `FAILED`; on H-a with `HIVE_MIND` and the spy's state `SUCCEEDED` | Threats 11 and the seen line, both times. The draws agree, the last roll included |
| T123 | R9 to R12 | **A miss is not seen.** H-a powerful and with `TECHNOLOGICALLY_ADVANCED`: a Relativistic Strike and a Dimensional Collapse, seed: damage any, hit roll 51–100; with a choice pending the emergency collapse, hit roll 86–100. Then H-a, resources 10: each of the three, refused | Threats 10, internal stability 80, no seen line. The draws agree and end with the hit roll; `rng.state` unchanged after a refusal. (Waiting after the miss is T40, unchanged.) |
| T124 | R9, R17, edge case 36 | **The order of the lines.** Traces S10, S11. Each of the three strikes on H-a, quiet, seen; then not seen | The new lines are exactly those of edge case 36 that apply, in that order: four for the Relativistic Strike, five for the Dimensional Collapse, six for the emergency collapse. The last says `+20`. Not seen: the same without the seen line |
| T125 | R9 | **The share.** Statistical: 20,000 hits of each of the three strikes on H-a with `FRAGILE`, which none can miss. Before each strike set the resources, threats 10 and detection 0, and empty the log, `sector_traces` and `struck_worlds` | A threat added in 0.5 of the strikes of each kind |
| T126 | Numbers | None needed | `STRIKE_HARMLESS_THREAT_CHANCE` is 0.5. `STRIKE_HARMLESS_STABILITY_LOSS` is not defined |
| T127 | R13, edge case 35 | **Counted before the endings are checked.** H-a, a Relativistic Strike, then start the next turn, any seed. Threats 1: seen; not seen. Then threats 0, which play cannot bring about and which is set directly: seen; not seen | Right after the strike threats 2, 1, 1, 0 and the game not over. After the next turn starts no ending in the first three, and `MISSION_COMPLETE` in the fourth |
| T128 | Edge case 16 | **A choice carried over by a teleport.** As T111, but without traces and with H-a on the scope on turn 13; the emergency collapse, seen; then not seen | Threats 11, then 10; the seen line only the first time; the draws agree, the last roll included |
| T129 | Worked run G | The three cases of the run; for the third the spy with a hit roll of 1–10 | Every value and the lines of the run |

**The acceptance lines of Stage 8b** in `hub/roadmap.md` that this spec covers:

| Line | Rules | Tests |
|---|---|---|
| A confirmed strike on a harmless civilization may add a latent threat: one roll, 0.5, every weapon and the emergency collapse, after the salvage is paid | R8, R9 | T118, T119, T125, T128 |
| It no longer costs stability; the constant and its line are removed | R9, R1, "Numbers" | T26, T118, T119; T126; T53 for the line |
| A suppressed strike is not seen | R9, R6 | T121; T122 for what is not suppressed |
| The log says which happened | R9, R15 | T118, T119, T124, T53 |
| Nothing else about a strike changes: cost, chance to hit, detection, trace, salvage, a threat, a Hunter | R4 to R6, R8, R9, R17 | T118, T119, T120; T4, T6, T24, T25, T28, T72, T101, T105 as before |
| Waiting it out is unchanged, also for a harmless civilization | R11 | T39, T40, T41 as before |
| The constant, with a test of its value; no roll for a threat, a Hunter, a suppressed target or a miss | "Numbers"; R9 | T126, T55; T120, T121, T123 |

The lines on the turn report, the balance check, the replay test and the field manual belong
to other specs, and so does the order of draws over a whole turn (`turn_and_endings.md`).

**Existing tests that change for Stage 8b.** Found by running all tests on a trial copy with
the rule built, and once more with the outcome of the new roll turned round, so that a test
that passes only by its seed shows too. These are the ones of this spec. A copy with the
changes of this table passes in all three files.

| File and test | Why it fails | What it becomes |
|---|---|---|
| `test_strikes.gd`: `test_hitting_a_harmless_civilization_costs_stability` (T26) | it expects the loss and its line | the four cases of T26, with the last roll among the draws. A name that is still true, such as `test_hitting_a_harmless_civilization_costs_no_stability` |
| `test_strikes.gd`: `test_confirmed_strikes_after_a_miss_and_an_emergency_collapse` (T27 of `archive.md`, whose own words do not change) | the emergency collapse hits a harmless civilization, and it expects internal stability 75 and the old line | the last roll, 0.5 or more, after the salvage among the draws; no change of internal stability; the line on limited strategic value is the last |
| `test_strikes.gd`: `test_every_message_is_plain_and_word_for_word` (T53) | it runs T26 and expects the old line to be logged | it calls T26 by its new name; the seen line takes the place of the old one in its texts, and so in the constants of the file |
| `test_sector_traces.gd`: `test_t101_a_hit_pays_for_each_live_trace` (T101) | the line before the last, on the harmless target, was the old one | T101 above: the seed includes the salvage and a last roll of 0.5 or more, and the line before the last is the one on limited strategic value. The constant for the old line goes |
| `test_balance.gd`: `test_every_number_has_the_value_in_the_specs` (T55) | it reads the removed constant | its row goes, and `STRIKE_HARMLESS_THREAT_CHANCE` with 0.5 comes in |
| `test_balance.gd`: `test_no_constant_is_unchecked` (T55) | the new constant has no row | nothing of its own: the row above mends it |

`test_the_probe_costs_30_and_has_no_detection_numbers` in `test_balance.gd` (T55) passes as it
is. The third removed constant is checked by T126.

These tests of this spec, or in these files, hit a harmless civilization and do **not** change,
as they do not look at threats, internal stability or later draws: `test_t100_a_first_hit_pays_nothing_and_leaves_a_trace`
(T100), `test_confirmed_strikes_count_civilizations_but_no_hunter`, and in `test_struck_worlds.gd`
`test_a_hit_on_first_contact_is_recorded` (T94) and `test_the_entries_are_in_the_order_struck`
(T96). None of them starts the next turn. No other test of this spec hits one.

The tables for earlier stages below name the tests as they were called then.

**The acceptance lines of Stage 7b** in `hub/roadmap.md` that this spec covers:

| Line | Rules | Tests |
|---|---|---|
| A trace: left by a hit on anything but a Hunter, kept with its turn, live for 5 turns; none in a new game or from a miss | R17 | T97, T98, T100, T105, T106, T108, T115 |
| The cost: 10 for each trace already live, on top of the rest, before the new one is added | R17, R9 | T99, T100, T101, T102, T108, T110, T112, T113, T114 |
| Every strike weapon counts alike, the emergency collapse after a miss included | R17, R11 | T100, T101, T107, T111, T113 |
| A suppressed strike pays nothing and leaves nothing | R17; `reconnaissance.md` R13 | T99, T103, T107, T114 |
| No random draw | R17, R8 | T109 |
| The two numbers are constants, with a test each | "Numbers" | T116, T117; T55 |

The lines on the readout, the map, the turn report, the replay test, the balance check and
the field manual belong to other specs.

**Existing tests that change for Stage 8.** Found by running all 1,416 tests on a trial
copy with the threat limit 85, the 8 starting threats and the second roll of taking no
action for threats only. No rule or number of this spec changes. The tests
below fail only because their set-up leaves the threats of a new `GameState`, which are now
8, while what they expect starts from 10. So two helpers change and no expected value does.

| File and helper | What it becomes | Tests it mends |
|---|---|---|
| `test_strikes.gd`: `_state` | it sets `threats_remaining` to 10 before it applies the test's own fields | `test_worked_run_a_a_hit` (T25, T48), `test_worked_run_b_two_misses` (T42), `test_worked_run_c_a_miss_then_waiting` (worked run C), `test_rolls_of_a_hit_and_a_miss_of_each_strike` (T24), `test_a_kill_changes_no_currency_other_than_resources` (T59), `test_an_unaffordable_emergency_collapse_can_be_tried_again` (T35), `test_an_emergency_collapse_hits_at_85` (T37), `test_wait_it_out_for_each_kind_of_signal` (T39, T40), `test_a_carried_over_choice_is_about_the_new_signal` (T54), `test_a_hit_on_a_suppressed_target_leaves_detection_95` (T70), `test_a_strike_on_a_suppressed_target_is_silent` (T71), `test_a_strike_without_a_spy_adds_detection` (T72), `test_a_failed_spy_suppresses_nothing` (T73), `test_a_miss_costs_the_same_on_a_suppressed_target` (T74), `test_a_strike_on_a_hive_mind_adds_detection_after_a_spy` (T77), `test_every_message_is_plain_and_word_for_word` (T53, which runs others). Of `hunters.md`: `test_missing_a_hunter_then_waiting_keeps_the_decoy` (T26, T27), `test_an_emergency_collapse_on_a_hunter` (T28, T29), `test_after_missing_a_hunter_every_way_leads_to_detection` (T37) |
| `test_known_worlds_support.gd`: `_state`, the same change as in `known_worlds.md`, "Existing tests that change for Stage 8" | it sets `threats_remaining` to 10 | `test_weapons_known_worlds.gd`: `test_wait_it_out_records_a_civilization` (T86), `test_a_missed_emergency_collapse_records_a_civilization` (T87), `test_a_listed_world_is_not_added_again` (T89), `test_worked_run_e` (T91). `test_sector_traces.gd`: `test_t114_worked_run_f` (T114) |

Stage 8 left `STRIKE_HARMLESS_STABILITY_LOSS` at 5. Stage 8b has removed it (above).

**Existing tests that change for the traces** (Stage 7b). Found by searching `tests/` for
every strike that hits, and checked by running all tests against a trial build of R17. No
detection given for a test above changes: T1 to T96 have no live trace when they strike,
except in T28 and at the third strike of T96, and neither looks at detection.

| Test | What changes |
|---|---|
| In `tests/test_strikes.gd`: `test_worked_run_a_a_hit` (T25), `test_resources_equal_to_the_cost_are_enough` (T16), `test_universe_damage_at_each_upgrade_level` (T18), `test_a_roll_equal_to_the_effectiveness_hits_and_both_catalogue` (T21, T22), `test_rolls_of_a_hit_and_a_miss_of_each_strike` (T24), `test_hitting_a_harmless_civilization_costs_stability` (T26), `test_hitting_a_natural_source_brings_nothing` (T27), `test_a_kill_changes_no_currency_other_than_resources` (T59), `test_detection_stops_at_100` (T49), `test_confirmed_strikes_after_a_miss_and_an_emergency_collapse`, `test_an_unaffordable_emergency_collapse_can_be_tried_again` (T35), `test_an_emergency_collapse_hits_at_85` (T37), `test_logistics_owned_while_pending_lowers_the_price` (T38), `test_an_emergency_collapse_after_a_missed_collapse`, `test_destroying_the_last_threat_wins_even_at_detection_100` (T46), `test_a_hit_that_collapses_the_universe_ends_nothing_yet` (T47), `test_a_strike_without_a_spy_adds_detection` (T72), `test_a_failed_spy_suppresses_nothing` (T73), `test_a_strike_on_a_hive_mind_adds_detection_after_a_spy` (T77) | They compare the whole state. For each hit, one entry of `sector_traces` with the sector of the target and turn 12 is added to what they expect, on natural sources too. |
| `test_suppression_changes_nothing_else_about_a_strike` (T75) | The same entry for a hit without suppression. With it there is none, so detection is no longer the only difference. |
| `test_every_message_is_plain_and_word_for_word` (T53) | Runs the ones above. The new line is added to its texts. |
| `test_salvage_stays_in_its_ranges_and_reaches_both_ends` (T28) | Strikes 20,000 times on one state on one turn. The expected values stay, but every trace stays live, so the count goes through a growing array each time and the test does not finish in reasonable time. It empties `sector_traces` before each strike, as it resets the resources. |
| In `tests/test_rules_together.gd`: `test_strike_after_a_probe`, `test_a_strike_on_the_next_signal_adds_detection_again` (T76), `test_a_hit_at_detection_100_ends_the_game_on_the_next_turn` | One entry for the hit, with the turn of the strike. |
| `tests/test_game_state.gd`: `test_snapshot_holds_every_field_and_no_other`, `test_changes_do_not_reach_another_object_or_an_earlier_snapshot`, `test_changing_a_snapshot_does_not_change_the_state`; `tests/test_turn.gd`: `test_new_game_resets_everything` | The new field `sector_traces`, empty at the start. |
| `tests/test_turn_facts.gd`: `test_the_fields_and_what_is_empty` | The two new fields of `TurnFacts`. |
| `tests/test_balance.gd`: `test_no_constant_is_unchecked` (T55) | The two new constants. |
| `tests/test_known_worlds_runs.gd`: `test_a_game_that_spares_nothing_plays_as_in_stage_5` | Strikes in one sector in whole games. Of its six games one ends differently, "fixed" with seed 27. Its expected values are those of `known_worlds.md` K34, whose table is measured again by a later spec order. |
| `tests/test_stage_5_replay.gd`: `test_t73_a_game_without_sparing_plays_as_in_stage_5` | Strikes in one sector in whole games. The roadmap replaces the recording and the name (`turn_and_endings.md`). |

These have strikes that share a sector within five turns and do **not** change:
`test_confirmed_strikes_count_civilizations_but_no_hunter` in `test_strikes.gd` and
`test_the_entries_are_in_the_order_struck` (T96) in `test_struck_worlds.gd` do not look at
detection; the whole games in `test_full_run.gd`, `test_game.gd`, `test_play_screen.gd` and
`test_known_worlds_distance.gd` compare a game with itself, or look only at how it ends.
The balance check in `test_full_run.gd` prints other numbers.

**Existing tests that change for the record** (Stage 7). Each compares the whole state
after an action. The values given above for them stay. What is added to what they expect:

| Test in `tests/test_strikes.gd` | Added |
|---|---|
| `test_worked_run_a_a_hit` (T25), `test_rolls_of_a_hit_and_a_miss_of_each_strike` (T24), `test_hitting_a_harmless_civilization_costs_stability` (T26), `test_a_kill_changes_no_currency_other_than_resources` (T59), `test_confirmed_strikes_after_a_miss_and_an_emergency_collapse`, `test_an_unaffordable_emergency_collapse_can_be_tried_again`, `test_an_emergency_collapse_hits_at_85` (T37), `test_destroying_the_last_threat_wins_even_at_detection_100` (T46), `test_a_hit_on_a_suppressed_target_leaves_detection_95` (T70), `test_a_strike_on_a_suppressed_target_is_silent` (T71), `test_a_strike_without_a_spy_adds_detection` (T72), `test_a_failed_spy_suppresses_nothing` (T73), `test_a_strike_on_a_hive_mind_adds_detection_after_a_spy` (T77) | the entry of `struck_worlds` for each hit on a civilization |
| `test_worked_run_b_two_misses` (T42), `test_worked_run_c_a_miss_then_waiting`, `test_wait_it_out_for_each_kind_of_signal` (T39, T40), `test_a_carried_over_choice_is_about_the_new_signal` (T54), `test_detection_100_on_a_first_miss_ends_nothing_until_the_choice` (T44), `test_a_missed_emergency_collapse_can_end_the_game` (T45), `test_a_miss_costs_the_same_on_a_suppressed_target` (T74) | `read_distance` in the record, best in the helper `_added` |
| `test_every_message_is_plain_and_word_for_word` (T53) | nothing of its own: it runs the ones above |

In `tests/test_weapons_known_worlds.gd`: T84, whose second game now has an entry in
`struck_worlds`, and T84, T89 and T93 for the `read_distance` of the returning world, by the
helper `_returned` (`known_worlds.md`, "Existing tests that change").

**Existing tests that changed for known worlds** (Stage 6; done, and kept for the record). Each compares the whole state after a civilization
was left alone by the choice, and the list of known worlds is part of the state. The
values given above for them stay; one record is added to what is expected.

| Test | In `tests/test_strikes.gd` |
|---|---|
| T39, T40 (hostile and harmless; the Hunters and the natural source add none) | `test_wait_it_out_for_each_kind_of_signal` |
| T42, worked run B | `test_worked_run_b_two_misses` |
| worked run C | `test_worked_run_c_a_miss_then_waiting` |
| T44 | `test_detection_100_on_a_first_miss_ends_nothing_until_the_choice` |
| T45 | `test_a_missed_emergency_collapse_can_end_the_game` |
| T54 | `test_a_carried_over_choice_is_about_the_new_signal` |
| T74 (a), (c), (d) | `test_a_miss_costs_the_same_on_a_suppressed_target` |
| T53 | `test_every_message_is_plain_and_word_for_word`, only because it runs the ones above |

T55 also reads the new constant. T4, T5 and every other cost test stay as they are:
their signals have `known_world` 0.

**What changes for the new wording** (Stage 6b). Nothing in `scripts/sim/`: the rules
return the cost as a number (`cost` in `weapon_math.gd`), and no log line of this spec
changes. The words `Cost: ...` are made by the interface, in
`scripts/ui/action_view.gd`. In `tests/`, two tests of this spec read them, both in
`test_weapons_known_worlds.gd`, and only the text they expect changes:
`test_one_cost_is_shown_compared_and_paid` (T80) and
`test_the_emergency_collapse_at_the_higher_cost` (T90). They read the play screen, so
they expect its form, without the notes in brackets: `Cost: 100 res`. Tests of the
interface are named in `main_screen.md`.

R15 is appearance only and is checked by looking at the interface.

`reconnaissance.md` ("How the decision maps to this spec") names the tests of both
files for each acceptance line of Stage 4b in `hub/roadmap.md`.

## Differences from the prototype

1. **The Stealth Probe and Quantum Spy are not strikes.** In the prototype they go through the same steps as a strike: a success counts as a kill, and a failure offers the emergency choice. `hub/decisions.md` ("Reconnaissance and the intel readout") replaces that; see `reconnaissance.md`. Both keep the prototype's effectiveness. Their costs and detection are changed (items 9 to 12).
2. **No one-second pause** after a hit (`hub/decisions.md`, "No timers in the rules").
3. **Plain values and plain text instead of HTML**, with the prototype's words except where item 7 says otherwise (`hub/decisions.md`, "Rules never return markup").
4. **Ids instead of display texts.** The prototype identifies a choice by its button text (`hub/decisions.md`, "Display names and internal ids are distinct").
5. **Anomalies are refused outright.** In the prototype they are protected only by the price of 99999 and the hidden buttons, so with enough resources and an effectiveness upgrade the rule would let one be struck. Ordinary play cannot get there (`hub/decisions.md`, "Anomalies cannot be targeted").
6. **Random sequences need not match Python's** (`hub/decisions.md`, "Randomness is injected").
7. **Resources are the only salvage** (R8, R9, R14). This replaces the part the prototype's research economy had in a kill: a hit on a civilization makes one salvage roll instead of two, and the salvage line and the descriptions of the two strikes name resources only. The resource ranges are the prototype's. (`hub/decisions.md`, "One resource".)
8. **An upgrade cannot become owned while a choice is pending**, except in a turn started by the emergency teleport (R11, edge case 11). The other way to finish a project, a right answer on the analyzer, is closed until the choice is made. In the prototype's research economy the player could get one at that moment and use it for the emergency collapse. (The same decision.)
9. **The Stealth Probe's base cost is 30**, half the prototype's (R4). The formula and the effect of Logistics are the prototype's. (`hub/decisions.md`, "Reconnaissance and the intel readout".)
10. **The Stealth Probe never raises detection** (R3, R6, R14). In the prototype it rolls for an increase like the other weapons, with a second chance of 8 when the first gives nothing. Here it makes no such roll, Cloaked and Phantom have no detection reduction, and its description says that it does not raise detection. (The same decision.)
11. **The Quantum Spy's base cost is 51**, half the prototype's 102 (R4). The formula and the effect of Logistics are the prototype's. (The same decision, as changed for Stage 4b.)
12. **The Quantum Spy never raises detection** (R3, R6, R14). In the prototype it rolls for an increase as the strikes do and adds 20 when it fails against a threat. Here it does neither, Advanced and Singularity have no detection reduction, and its description has a third line that says so. (The same decision.)
13. **A strike on a suppressed target adds no detection and makes no detection roll** (R6, R8). The prototype's description of the Quantum Spy promises "tech suppression", but none of its rules looks at it. (The same decision.)
14. **A strike on a known world that has developed costs a quarter more** (R4, R11), **and one that is advanced is powerful** (R5, R6). The prototype has no known worlds: every signal is new. (`hub/decisions.md`, "Worlds that remember".)
15. **A civilization that survives the choice after a miss is remembered** (R11, R12), and a hit on a returning world marks its record destroyed (R9). In the prototype a signal is gone once the player has decided. (The same decision.)
16. **A cost is shown in `res` and without a trailing `.0`** (R14). The prototype writes the word resources and always one decimal. (`hub/roadmap.md`, Stage 6b.)
17. **A civilization struck on first contact is recorded for the galactic map** (R9, R16). The prototype only counts it. (`hub/decisions.md`, "The galactic map".)
18. **A hit leaves a trace in its sector for 5 turns, and each live trace adds 10 detection to a hit there** (R17). The prototype has no sectors. (`hub/decisions.md`, "Rules for sectors".)
19. **A hit on a harmless civilization may be seen and add a latent threat, and costs no internal stability** (R8, R9). In the prototype it costs 5 internal stability, with a line that says so, and never adds a threat. (`hub/decisions.md`, "A strike that is seen".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should a hive mind's immunity to the Quantum Spy be absolute?** Default: no, as in the prototype: Advanced makes the spy 10%, and Singularity 30%. Making it absolute means applying the override after the upgrade bonus. Even when an upgraded spy succeeds, the hive mind is not suppressed (`hub/roadmap.md`, Stage 4b; `reconnaissance.md`, Open question 12).
2. **Should a strike's own detection increase be dropped on a miss?** This concerns the two strikes only; the Stealth Probe and the Quantum Spy add nothing either way. Default: yes, as in the prototype. So missing a powerful threat costs 20 where hitting it costs 30 and more in a warm sector (R17), and missing anything that is not a threat costs nothing. Seeing detection rise by 20 also tells the player that the target is a threat. On a suppressed target a hit costs nothing and a miss on a threat still 20, as the decision says that suppression changes nothing else.
3. **Should the game end at once when a first miss takes detection to 100, or a collapse takes universe stability to 0?** Default: no, as in the prototype; the check comes after the choice or at the next turn (edge cases 5 and 6).
4. **Should the emergency teleport cancel a pending choice?** Default: no, as in the prototype, although carrying the choice over to an unrelated signal looks unintended (edge case 16).
5. **Should the second Wait It Out roll apply only to uncatalogued civilizations, as its message says?** Default: no, as in the prototype. The strike has always just catalogued the signature, so that condition would mean the roll never happened.
6. **"The signal remains on scope — unresolved." is untrue** for anything but a Hunter, since the next signal replaces it. (It is untrue for a Hunter too when its time runs out as the next turn starts and it takes a decoy: `hunters.md` R7.) Default: keep the words.
7. **Should costs be rounded to what the screen shows?** Default: no, as in the prototype (edge case 2).
8. **Should the player be warned when queueing research would make the emergency collapse unaffordable?** Default: no; the research is simply paid for (edge case 18).
9. **Are the new words of the two strike descriptions right?** The decision gives none. Default: the prototype's sentences with only the removed bonus taken out (R14).
10. **Should two lines of Wait It Out stop telling what the missed signal is?** Neither names the modulation or the origin, but both can tell that the signal is a civilization. `An uncatalogued technosignature gains strategic momentum.` is logged only for a civilization. `The threat matrix worsens while you hesitate.` is logged only for a threat, and every threat except some Hunters is a civilization. An ordinary signal leaves the scope directly afterwards, so the player cannot use it. A Hunter stays, unless its time runs out and it takes a decoy (`hunters.md` R7), so the first line then tells that this Hunter is a civilization while it is still on the scope. The other lines after a miss (R10, R12) tell nothing of the kind; the detection rise is question 2. Default: keep both lines, as in the prototype.
11. **Are the new words of the Stealth Probe's description right?** The decision gives none. Default: `Immediate reconnaissance. Does not raise detection.` (R14).
12. **Should a strike's texts say that the target is suppressed?** Default: no. The spy's block in the readout says it, and suppression changes neither the cost nor the effectiveness. `Detection on use` goes on giving the multiplier of the upgrades, although on a suppressed target there is nothing to multiply.
13. **Are the new words of the Quantum Spy's description right?** The decision gives none for the third line. Default: `Does not raise detection.`, the Stealth Probe's words (R14).
14. **Should a civilization that survives an emergency collapse become a known world?** The examples in `hub/roadmap.md` name only taking no action and waiting after a failed strike. Default: yes (R12, step 3a). The roadmap's general sentence, "a civilization that is still there when its turn ends", covers it, and the message says that the target endures.
15. **Should the cost line say why a returning world costs more?** Default: no; it shows the higher number, and the readout shows the stage. The discount of Logistics is named because the player paid for it.
16. **Should `Detection on use` have one decimal like other numbers?** With one, ×0.85 would read ×0.8 or ×0.9. Default: no, two decimals as in the prototype. Nothing shows the line at present (R14).
17. **Should a trace affect more than the four turns after the strike?** It is live for five turns, the turn of the strike included. But a hit ends its turn, so no second hit can come on that turn, and a trace of turn T can only be paid for on turns T+1 to T+4. Default: as it is, since the roadmap defines "live" as the current turn minus the trace's turn being less than 5.
18. **Should a hit on a natural source count?** The player may have struck an empty gas giant by mistake, and it then makes the sector warm and is itself paid for. Default: yes, both. The roadmap says "anything but a Hunter", and it is the shot that is traced, not the target.
19. **Should the message of a missed emergency collapse change?** It says that "the sector will not forget this energy signature", but a miss leaves no trace. Default: keep the prototype's words; the 25 detection of R12 is what they stand for.
20. **Should the message give the amount actually added when detection is held at 100?** Default: no, the full amount of the rule, so that the line always agrees with the readout before the strike.
21. **Should a strike on a harmless civilization always be seen?** Default: no, a chance of 0.5, as `hub/decisions.md` decides. The owner may still choose certainty after playing. The roll would then be left out, or the constant set to 1.0.
22. **Are the words of the seen line right?** The roadmap gives only what it must say. Default: the words in R9. They do not say who saw the strike.
23. **Should the log say that a strike on a harmless civilization was not seen?** Default: no, nothing is logged. The turn report shows whether the latent threats changed.
24. **Should the texts of the two strikes warn that a wrong strike may be seen?** Default: no, the texts of R14 stay. The field manual explains it (`field_manual.md`).
