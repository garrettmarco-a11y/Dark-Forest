# Signals and civilizations

What an ordinary signal is, how one is generated, which signals are
civilizations and threats, the automated technosignature estimate, and the base
readout the player reads.

Written from `reference/darkforest.py`. Names in backticks followed by "(proto)"
or listed under "Prototype source" are found there.
`hub/decisions.md` overrides the prototype. Known worlds are not in the prototype:
what concerns them comes from `hub/decisions.md`, "Worlds that remember". Nor are
bearings and sectors, which come from "The galactic map" there. The limit of the threat
rule is no longer the prototype's: it comes from "Who is a threat" there (Stage 8).

Owned by other specs, and only referred to here:

- `weapons.md`: weapon cost and effectiveness, including what traits and "powerful" do to them.
- `archive.md`: when a signature is catalogued and what that changes; what taking no action costs, and its second roll.
- `turn_and_endings.md`: the order of a turn, the latent threats a game starts with, the replay test and the balance check.
- `scope.md`: the trace and the colours the player reads the modulation and the Doppler phase from.
- `analyzer.md`: how the modulation is verified, `analyzer_verified`, and the block "DECIPHERED INTELLIGENCE" that comes after the base readout.
- `reconnaissance.md`: the probe and spy blocks, which come after that one.
- `anomalies.md`: ghost signal, spy probe, tomb world: their fields and their texts.
- `hunters.md`: when a Hunter appears, how long it stays, what it does.
- `known_worlds.md`: which civilizations are remembered, when one returns to the scope, its stages, and the values the readout gets for it.
- `main_screen.md`: where the lines about a returning world are shown, and their words.
- `galactic_map.md`: how a bearing and a distance become a point on the map, and what is marked there.

## What the player sees and does

A signal arrives and the player reads it. For an ordinary signal the readout is
eight lines, in this order:

```
Archive status: Uncatalogued — not in mission archive
Radial readout: spectral energy biased toward the observer (closing geometry suspected)
Origin class: Habitable planet (confidence: moderate)
Modulation family: unresolved
Range estimate: 40–50 ly (nominal 42 ly)
Sector: S
Technosignature index (automated): elevated
Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only.
```

A Hunter has the same eight lines with a banner line above them:

```
TRACK CLASS: HOSTILE INTERCEPT — respond immediately
```

The modulation line reads `unresolved` for every new signal, whatever its
modulation. The player finds the modulation: the shape of the trace on the scope
suggests it (`scope.md`), and a right answer on the frequency analyzer verifies
it (`analyzer.md`). From then until the next signal the line names it, for
example `Modulation family: Mathematical sequences`. A Hunter's stays
`unresolved`, because the analyzer is closed on a Hunter.

The sector is the eighth of the sky that the signal comes from, named like a compass
point: N, NE, E, SE, S, SW, W or NW. It says where the signal is on the map and
nothing about what it is (R14). An anomaly has a readout of its own, without this line.

The base readout never shows whether the signal is a civilization, whether it is
a threat, whether it is powerful, or its traits. The technosignature index is an
automated estimate and can be wrong. Reading has no cost and takes no action.
What the player can do about the signal is in the other specs.

Now and then the signal is not new: a civilization the player left alone is back
(`known_worlds.md`). The eight lines are made in the same way. The origin, the
radial readout, the nominal distance and the sector are as they were. The archive status is
looked up as always, and is now almost always "Catalogued" (`archive.md`, edge case
11). The range, the confidence and the index have been read anew and may differ from
last time, and the modulation is `unresolved` again. Beside these lines the screen
says that it is a known world, which one, when it was first logged and its stage.
Those are not part of the base readout (R12).

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below). Godot's global random functions, `Array.pick_random()` and `Array.shuffle()` do not use it and must not be used here.
- "Uniform integer a to b" includes both ends: `rng.randi_range(a, b)`.
- "Weighted choice" picks an entry with probability weight / sum of weights: `rng.rand_weighted(weights)` returns its index.
- Rules return plain values, never markup.
- Code compares internal ids, never display names.
- `Signal` is a built-in Godot type, so the class for a signal needs another name. This spec calls the object "the signal".
- "**A returning world**" is the signal on the scope when it is a known world that has come back. It is an ordinary signal: neither a Hunter nor an anomaly. It is made by R13 and not by R4. The shares in R4 to R8 are those of generated signals and do not count it.

### R2. Fields of a signal

| Field | Type | Set by |
|---|---|---|
| `is_hunter` | bool | the caller |
| `is_event` | bool | always false here; true for the anomalies in `anomalies.md` |
| `threat_level` | int, 1 to 100 | R4 |
| `phase` | phase id | R4 |
| `source` | source id | R4 |
| `signal_type` | signal type id | R4 |
| `distance` | int, 1 to 100, light years | R4 |
| `traits` | trait ids, no repeats | R5 |
| `is_civilization` | bool | R6 |
| `is_threat` | bool | R7 |
| `is_powerful` | bool | R8 |
| `range_error` | int, -8 to 8 | R4 |
| `confidence` | `HIGH` or `MODERATE` | R4 |
| `known_world` | int, 0 or above | R13 for a returning world: the number of its record. Always 0 for a generated signal, a Hunter and an anomaly. |

`range_error` and `confidence` are not fields in the prototype; see "Differences
from the prototype". `threat_level` is generated and never read by any prototype
rule; it plays no part in `is_threat`. Here the analyzer's seed (`analyzer.md` R5) and
the bearing (R14) are made from it, and no rule of the game reads it.

The bearing and the sector are **not fields**. They are worked out from the fields by two
methods, `bearing()` and `sector()` (R14), and `to_dict()` does not hold them.

`known_world` is new and has no counterpart in the prototype
(`known_worlds.md` R4). It is 0 unless R13 sets it, so R4 and R9 have no step for
it and make no roll for it. It is a link and not something the player reads. The
rules of this spec never look at it: the threat rule, the signature, the estimate
and the base readout are the same for any value. The function that gives every
field by name (`to_dict()`) includes it. It has nothing to do with `stage`, which
belongs to anomalies.

(Source: `Civilization.__init__`.)

### R3. Ids and display names

(Source: enums `SignalPhase`, `SignalSource`, `SignalType`, `CivTrait`; lists
`_CIV_PHASES`, `_CIV_SOURCES`, `_CIV_SIGNAL_TYPES`.)

| Phase id | Display name |
|---|---|
| `BLUE_SHIFT` | Blue shift (moving toward us) |
| `RED_SHIFT` | Red shift (moving away) |
| `NEUTRAL` | No significant shift |

The base readout shows a phase by its hint text (R12), not its display name.

| Source id | Display name | Weight |
|---|---|---|
| `HABITABLE_PLANET` | Habitable planet | 4 |
| `GAS_GIANT` | Gas giant | 1 |
| `NEUTRON_STAR` | Neutron star | 1 |
| `ROGUE_PLANET` | Rogue planet | 1 |
| `BINARY_SYSTEM` | Binary star system | 1 |

| Signal type id | Display name |
|---|---|
| `NATURAL` | Natural phenomena |
| `SIMPLE` | Simple repeating pattern |
| `COMPLEX` | Complex modulation |
| `MATHEMATICAL` | Mathematical sequences |
| `BROADCAST` | Directed broadcast |

The readout shows a signal type's display name only after the analyzer has
verified the signal (R12). Before that, no text about the signal on the scope
names it. (`hub/decisions.md`, "The scope and the frequency analyzer".)

| Trait id | Display name |
|---|---|
| `TECHNOLOGICALLY_ADVANCED` | Technologically Advanced |
| `HIVE_MIND` | Hive Mind |
| `NATURALLY_STEALTHY` | Naturally Stealthy |
| `AGGRESSIVE` | Aggressive |
| `FRAGILE` | Fragile |

The sectors have no counterpart in the prototype. `Ids.SECTORS` holds them in this
order, clockwise from the top of the map:

| Position | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| Sector id, and the name shown | `N` | `NE` | `E` | `SE` | `S` | `SW` | `W` | `NW` |

The name shown is the id itself, so there is no table of names.

The prototype's enums also hold `ANOMALOUS` (phase), `EMPTY_SPACE`,
`NEAR_SYSTEM`, `SUBSPACE_ANOMALY` (sources) and `REPEATING_ECHO` (signal type).
Those are for anomalies only (`anomalies.md`) and are never generated here.

### R4. Generation order

Fields are set in this order. (Source: `Civilization.__init__`; steps 10 and 11
from `Civilization.get_signal_description`, moved here.)

1. `threat_level`: uniform integer 1 to 100.
2. `phase`: each of the three ids equally likely.
3. `source`: weighted choice, weights 4, 1, 1, 1, 1. Habitable planet is 1/2, each other source 1/8.
4. `signal_type`: each of the five ids equally likely.
5. `distance`: uniform integer 1 to 100.
6. `traits`: R5.
7. `is_civilization`: R6. No chance.
8. `is_threat`: R7. No chance.
9. `is_powerful`: R8.
10. `range_error`: uniform integer -8 to 8.
11. `confidence`: `HIGH` if `rng.randf() > 0.25`, otherwise `MODERATE`. So 75% high; a roll of exactly 0.25 is moderate. It means nothing: it has no link to any other field.

For a Hunter, the changes in R9 come between steps 9 and 10.

The bearing and the sector have no step and make no roll (R14).

### R5. Traits

(Source: `Civilization._assign_traits`.)

1. Roll the number of traits: 0, 1 or 2, with weights 0.6, 0.3, 0.1.
2. Start with a list of all five traits. For each trait to assign, pick one from the list with equal chance, add it to the signal, and remove it from the list.

So a signal never has the same trait twice, and one that rolled two always has
two different ones. Any two different traits can occur together. Traits are
assigned to every signal, including those that are not civilizations. Overall
each trait is present on 10% of ordinary signals.

Keep traits in the order they were added.

### R6. What is a civilization

(Source: `Civilization._determine_if_civilization`.)

A signal is a civilization exactly when both hold:

- `source` is `HABITABLE_PLANET`, and
- `signal_type` is `COMPLEX`, `MATHEMATICAL` or `BROADCAST`.

Nothing else matters. Overall 30% of signals are civilizations (1/2 × 3/5).

### R7. What is a threat

(Source: `Civilization._determine_if_threat`; the limit from `hub/decisions.md`, "Who is
a threat".)

Evaluate in this order and stop at the first answer:

1. Not a civilization: not a threat, whatever its traits.
2. Has `AGGRESSIVE`: a threat, whatever its score.
3. Otherwise work out the score as a floating-point number:
   - +30 if `phase` is `BLUE_SHIFT` (red shift and neutral both add nothing)
   - +40 if `source` is `HABITABLE_PLANET` (always so for a civilization; keep the term)
   - +30 if `signal_type` is `BROADCAST`
   - +(100 − `distance`) / 2, keeping the half. In GDScript dividing two ints drops it, so divide by `2.0`.
   - Then, if it has `NATURALLY_STEALTHY`, multiply the whole total by 0.7.
4. A threat if score `> 85` (`THREAT_SCORE_LIMIT`). Exactly 85 is not a threat.

This differs from `reference/`, whose limit is 60. Only the limit is changed: the score,
the aggressive trait and the rule for Hunters (R9) are the prototype's.

No other trait affects this, and neither do `threat_level` and `is_powerful`.

Worked examples. The source is a habitable planet unless stated.

| # | Phase | Signal type | Distance | Traits | Score | Threat |
|---|---|---|---|---|---|---|
| 1 | neutral | mathematical | 10 | none | 40 + 45 = **85** | **no** (exactly at the limit) |
| 2 | neutral | mathematical | 9 | none | 40 + 45.5 = 85.5 | yes |
| 3 | neutral | mathematical | 11 | none | 40 + 44.5 = 84.5 | no |
| 4 | red | complex | 10 | none | 40 + 45 = **85** | **no** (exactly at the limit) |
| 5 | blue | complex | 70 | none | 30 + 40 + 15 = **85** | **no** (exactly at the limit) |
| 6 | blue | complex | 69 | none | 30 + 40 + 15.5 = 85.5 | yes |
| 7 | blue | complex | 71 | none | 30 + 40 + 14.5 = 84.5 | no |
| 8 | neutral | broadcast | 70 | none | 40 + 30 + 15 = **85** | **no** (exactly at the limit) |
| 9 | red | broadcast | 69 | none | 40 + 30 + 15.5 = 85.5 | yes |
| 10 | neutral | broadcast | 71 | none | 40 + 30 + 14.5 = 84.5 | no |
| 11 | blue | broadcast | 100 | none | 30 + 40 + 30 + 0 = 100 | yes (the lowest score with both) |
| 12 | blue | broadcast | 57 | stealthy | (30 + 40 + 30 + 21.5) × 0.7 = 85.05 | yes |
| 13 | blue | broadcast | 58 | stealthy | (30 + 40 + 30 + 21) × 0.7 = 84.7 | no |
| 14 | neutral | complex | 1 | stealthy | (40 + 49.5) × 0.7 = 62.65 | no (the highest score with neither) |
| 15 | blue | mathematical | 1 | stealthy | (30 + 40 + 49.5) × 0.7 = 83.65 | no (the highest score with exactly one) |
| 16 | neutral | broadcast | 1 | stealthy | (40 + 30 + 49.5) × 0.7 = 83.65 | no (the same) |
| 17 | red | complex | 100 | aggressive | not used (would be 40) | yes |
| 18 | red | complex | 100 | aggressive, stealthy | not used (would be 28) | yes |
| 19 | blue | broadcast, from a gas giant | 1 | aggressive | not used | no (not a civilization) |

Some cases do not exist. With both blue shift and broadcast and without stealthy, no
score is at or below 85. With stealthy, no score is exactly 85: 85 ÷ 0.7 is about 121.43,
and the total before the multiplication is always a whole or a half number. And a stealthy
civilization with neither, or with exactly one, never gets above 85.

The half point matters in examples 2, 6, 9 and 12: if the division dropped it, their scores
would be 85, 85, 85 and 84.7, and none would be a threat.

In short, for a civilization without the aggressive trait:

| | Not stealthy | Stealthy |
|---|---|---|
| neither blue shift nor broadcast | threat at distance 9 or less | never a threat |
| exactly one of the two | threat at distance 69 or less | never a threat |
| both | always a threat | threat at distance 57 or less |

**The shares.** Over all generated signals, exactly **47.65%** of civilizations are threats
(953/2000), which is **14.295%** of all signals (2859/20000).

Method: go through every phase, every signal type of a civilization, every distance from 1
to 100 and every outcome of R5, apply R7 to each, and add up the probabilities of R4 and
R5 as fractions. By hand it goes like this. 10% of civilizations are aggressive, 9% are
stealthy and not aggressive, and 81% are neither. Each distance is 1%, so the limits in the
short table are also percentages:

| | Share of civilizations | Threats among them |
|---|---|---|
| neither blue shift nor broadcast | 2/3 × 2/3 = 4/9 | 0.10 + 0.81 × 0.09 + 0.09 × 0 = 0.1729 |
| exactly one of the two | 2 × 1/3 × 2/3 = 4/9 | 0.10 + 0.81 × 0.69 + 0.09 × 0 = 0.6589 |
| both | 1/3 × 1/3 = 1/9 | 0.10 + 0.81 × 1 + 0.09 × 0.57 = 0.9613 |

(4 × 0.1729 + 4 × 0.6589 + 0.9613) ÷ 9 = 0.4765, and 0.4765 × 0.3 = 0.14295. The same
method gives 80.28% for the prototype's limit. `hub/decisions.md` names 48%, which was
measured in played games.

**No draw is added, removed or moved.** R7 uses no chance, so generating a signal makes the
same rolls in the same order as with the earlier limit. From the same generator state an
ordinary signal is the same in every field but `is_threat`, and the generator is left in the
same state. A Hunter is the same in every field. Whole games do differ from earlier ones,
because later rules look at `is_threat` before they roll.

**The rest of Stage 8** is not in this spec. For reference, all constants in
`scripts/sim/balance.gd`:

- `archive.md` owns taking no action. Its second roll (`SPARE_CIV_THREAT_CHANCE`, still 0.45) is made only for a threat that is a civilization, was uncatalogued, is not a returning world, and whose first roll (`INACTION_THREAT_CHANCE`, still 0.35) failed. A harmless civilization gets no roll at all.
- Wait It Out after a missed strike keeps its rolls (`FAILURE_WAIT_THREAT_CHANCE` 0.55, `FAILURE_WAIT_CIV_CHANCE` 0.35), also for a harmless civilization.
- `turn_and_endings.md` owns the starting threats: `INITIAL_THREATS` is 8 (was 10).
- `weapons.md` owns what a hit on a harmless civilization brings. Stage 8 did not change it. Stage 8b does: `STRIKE_HARMLESS_THREAT_CHANCE` (0.5) is new, and `STRIKE_HARMLESS_STABILITY_LOSS` is removed. Who is a threat stays as it is here.
- No other number of the rules changes in either stage.

### R8. What is powerful

(Source: `Civilization.__init__`.)

`is_powerful` is true if `rng.randf() < 0.1`: 10% of ordinary signals. It does
not depend on any other field, so a signal that is not a civilization can be
powerful too. What it does is in `weapons.md`.

### R9. How a Hunter's fields differ

(Source: `Civilization.__init__` with `is_hunter=True`.)

Generate as in R4 steps 1 to 9, then:

- `is_powerful` is true, whatever was rolled.
- `is_threat` is true, whatever R7 said, even if the Hunter is not a civilization.
- `threat_level` is rolled again: uniform integer 70 to 100.
- `AGGRESSIVE` is added to its traits, then `TECHNOLOGICALLY_ADVANCED`, each only if not already there.

Phase, source, signal type and distance are rolled as for any signal.
`is_civilization` is not overridden, so 30% of Hunters are civilizations and 70%
are not. A Hunter has 2, 3 or 4 traits, with probabilities 73%, 24% and 3%.

Then steps 10 and 11. The Hunter is one object for as long as it stays, so all
its fields, including `range_error` and `confidence`, are the same every turn.

### R10. The signature

(Source: `signal_fingerprint`.)

A signal's signature is its `phase`, `source` and `signal_type`, in that order.
Two signals with the same three have the same signature; distance, traits and
everything else are left out. There are 75 ordinary signatures. A Hunter's is
made the same way and is not marked as a Hunter's. Uses are in `archive.md`.

### R11. The technosignature estimate

(Source: `assess_technosignature`; called from `DarkForestGame.next_turn`.)

The estimate is one of five values. Check in this order:

1. A Hunter: always the first fixed text below. No chance used.
2. An anomaly (`is_event`): always the second fixed text. No chance used. The anomaly descriptions do not show it.
3. Otherwise pick from the table for the signal, then apply the error step.

| Suggested id | Text |
|---|---|
| `LOW` | low |
| `MODERATE` | moderate |
| `ELEVATED` | elevated |
| `HUNTER` | anomalous — priority track |
| `EVENT` | non-standard — manual review advised |

First pick, as the prototype writes the tables, repeats included:

| Civilization | Weight | | Not a civilization | Weight |
|---|---|---|---|---|
| elevated | 0.45 | | low | 0.5 |
| moderate | 0.35 | | low | 0.25 |
| elevated | 0.2 | | moderate | 0.15 |
| | | | low | 0.1 |

Adding repeats together gives the same rule and is allowed: civilization
elevated 0.65, moderate 0.35; not a civilization low 0.85, moderate 0.15.

Error step: if `rng.randf() < 0.18` (`ASSESSMENT_ERROR_CHANCE`), change the pick
once:

- low becomes moderate
- elevated becomes low
- moderate becomes low or elevated, equally likely

Resulting overall probabilities:

| | low | moderate | elevated |
|---|---|---|---|
| Civilization | 0.65 × 0.18 + 0.35 × 0.09 = **0.1485** | 0.35 × 0.82 = **0.2870** | 0.65 × 0.82 + 0.35 × 0.09 = **0.5645** |
| Not a civilization | 0.85 × 0.82 + 0.15 × 0.09 = **0.7105** | 0.15 × 0.82 + 0.85 × 0.18 = **0.2760** | 0.15 × 0.09 = **0.0135** |

When it is made: once per turn, for the signal chosen at the start of the turn,
before the turn's other events. It is kept as the current turn's estimate, not
on the signal, and is not rolled again when the screen is redrawn or the player
acts without ending the turn.

A consequence to keep: when a Hunter first appears it replaces a signal whose
estimate has already been made, and the prototype does not make a new one. For
the rest of that turn the Hunter's readout shows the replaced signal's estimate:
low, moderate or elevated, or the anomaly text if it replaced an anomaly. From
the next turn it shows "anomalous — priority track". (Source: `next_turn`, which
calls `assess_technosignature` before `_process_turn_events`.)

**A returning world gets its estimate in the same way as any civilization,** at the
same point of the turn and with the same rolls: low 0.1485, moderate 0.2870,
elevated 0.5645. The estimate of an earlier visit is not kept and has no influence.
It can be wrong again, and can read "low" beside a line that calls the signal a
known world. If a Hunter replaces a returning world on arrival, the Hunter's first
turn shows the estimate made for that world.

### R12. The base readout

(Source: `Civilization.get_signal_description`, called from
`DarkForestGame._format_signal_readout`.)

The readout is worked out from four things: the signal, whether its signature is
in the archive now, the current turn's estimate, and whether the analyzer has
verified the signal (`analyzer_verified`, `analyzer.md`). It uses no chance and
changes nothing. It applies to ordinary signals and Hunters; anomalies have their
own texts (`anomalies.md`).

It returns plain values. Suggested names:

| Key | Value |
|---|---|
| `hunter_banner` | the banner text for a Hunter, otherwise `""` |
| `catalogued` | bool |
| `archive_status` | text, below |
| `radial_readout` | text, below |
| `origin_class` | the source's display name (R3). Always the true source. |
| `origin_confidence` | "high" or "moderate", from `confidence` |
| `modulation_family` | `unresolved`, or the signal type's display name (R3), below |
| `range_low`, `range_high`, `range_nominal` | ints, below |
| `sector` | text: the name of the signal's sector, `N` to `NW` (R3, R14) |
| `technosignature` | the text of the current turn's estimate (R11) |
| `operator_note` | text, below |

Modulation family. Check in this order:

1. A Hunter: `unresolved`, whatever `analyzer_verified` is.
2. `analyzer_verified` is false: `unresolved`.
3. Otherwise the display name of the signal's true type.

This differs from the prototype, which always names the type (`hub/decisions.md`,
"The scope and the frequency analyzer").

**No other value holds the modulation in any form**, before or after
verification: not as a name, an id, a number or a flag, and not under a further
key. So the interface cannot show it by mistake. While unverified, two signals
that differ only in `signal_type` give equal readouts if they are given the same
archive answer and the same estimate. This holds for the sector too, because the
bearing is not made from the signal type (R14).

The bearing in degrees is not among the values. Only the map uses it
(`galactic_map.md`).

`analyzer_verified` changes `modulation_family` and nothing else here. In
particular `technosignature` stays the turn's estimate, right or wrong. The
verified technosignature is in the analyzer's own block (`analyzer.md`), which is
not part of these values.

**A returning world changes nothing here.** The keys, their values and the nine
lines below are the same for any value of `known_world`, and no key is added. What
the player is told beyond them, the designation, the turn the world was first
logged and the name of its stage, comes from a function of its own,
`KnownWorlds.readout_values(state)` (`known_worlds.md` R13). It is empty for every
other signal. `main_screen.md` says where and in what words it is shown.

Texts:

| Which | Text |
|---|---|
| Hunter banner | TRACK CLASS: HOSTILE INTERCEPT — respond immediately |
| Archive status, signature in the archive | Catalogued — prior encounter on record |
| Archive status, not in the archive | Uncatalogued — not in mission archive |
| Radial readout, `BLUE_SHIFT` | spectral energy biased toward the observer (closing geometry suspected) |
| Radial readout, `RED_SHIFT` | spectral energy biased away from the observer (receding geometry suspected) |
| Radial readout, `NEUTRAL` | no decisive radial component in this integration window |
| Operator note | Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only. |

The prototype's hint table also has "radial component does not match standard
models" for `ANOMALOUS` and "radial component unclear" for an unknown phase. No
ordinary signal or Hunter can reach either.

Range estimate:

- `range_low` = max(1, `distance` + `range_error` − 5)
- `range_high` = min(120, `distance` + `range_error` + 5)
- `range_nominal` = `distance`, exact

Only the low end is held at 1 and only the high end at 120. No other clamp is
applied; see "Edge cases".

The interface shows the lines in this order, `{}` marking a value:

1. `{hunter_banner}` (line left out when empty)
2. `Archive status: {archive_status}`
3. `Radial readout: {radial_readout}`
4. `Origin class: {origin_class} (confidence: {origin_confidence})`
5. `Modulation family: {modulation_family}`
6. `Range estimate: {range_low}–{range_high} ly (nominal {range_nominal} ly)`
7. `Sector: {sector}`
8. `Technosignature index (automated): {technosignature}`
9. `{operator_note}`

The sector line is there for an ordinary signal, a returning world and a Hunter. It is
never empty and never left out. When the sector has live traces, the play screen adds to
this line how many, and what a hit would add to detection (`main_screen.md` R4); the keys
and values here do not change for it.

Punctuation is exact: "—" is an em dash (U+2014), and between the two ranges "–"
is an en dash (U+2013).

The prototype's look, for the interface only: banner bold `#FF4444`; labels up to
and including the colon bold; archive status `#88AAFF` when catalogued and
`#FFAA44` when not; technosignature `#CCCCFF`; operator note italic.

### R13. A returning world

(Source: `hub/decisions.md`, "Worlds that remember"; `hub/roadmap.md`, Stage 6. Not
in the prototype.)

When a world returns, and which one, is in `known_worlds.md` R7. This rule says how
its signal is made from the record. It replaces R4 for that turn. The result is a
**new object**: the record and the signal it holds are not put on the scope and are
not changed by anything that later happens to the one that is.

| Field | Value | Kept or new |
|---|---|---|
| `threat_level`, `phase`, `source`, `signal_type`, `distance` | the record's | kept |
| `traits` | the record's, in the same order, as a list of its own | kept |
| `is_civilization`, `is_threat` | the record's. Both are always true, as only a threat returns. R6 and R7 are not worked out again. | kept |
| `is_powerful` | true if the record's is true **or** the world's stage is `ADVANCED`, otherwise false | kept, or raised by the stage |
| `range_error` | uniform integer -8 to 8 | **new, first roll** |
| `confidence` | `HIGH` if `rng.randf() > 0.25`, otherwise `MODERATE` | **new, second roll** |
| `known_world` | the number of the record, 1 or above | new |
| the bearing and the sector (R14; not fields) | those of the first visit, as every field they are made from is kept | kept |
| `is_hunter`, `is_event` and the fields of an anomaly | as for any ordinary signal | |

- **Exactly two rolls, in this order.** They are steps 10 and 11 of R4, with the same ranges and chances, and should be the same code. None of steps 1 to 9 is made, so there is no roll for "powerful".
- The new values do not depend on the old ones and may happen to be equal to them.
- Then, in step 4 of the turn (`turn_and_endings.md`), the estimate is rolled by R11, as for any civilization: the pick, the error roll, and a third call only when a "moderate" is changed.
- **What is powerful:**

  | The record's `is_powerful` | `EMERGING` | `DEVELOPING` | `ADVANCED` |
  |---|---|---|---|
  | false | false | false | **true** |
  | true | true | true | true |

  The stage is the one the world has on the turn it returns. It does not change while the world is on the scope. The trait `TECHNOLOGICALLY_ADVANCED` has nothing to do with the stage `ADVANCED`: neither gives the other.
- The signature (R10) is the same as before, since its three values are kept.
- **A known world has one bearing and one sector for the whole run,** however often it returns, whatever its stage, and while it is away: the record's signal gives the same two answers.
- What the player learned on an earlier visit is not on the signal: `analyzer_verified` is false again and the modulation is `unresolved` (R12, edge case 12).

### R14. The bearing and the sector

(Source: `hub/decisions.md`, "The galactic map"; `hub/roadmap.md`, Stage 7. Not in the
prototype.)

Two methods of the signal, `SignalData.bearing()` and `SignalData.sector()`. Both work
their answer out each time they are called. They store nothing, change nothing, draw
nothing from any generator, and use no hash, object id, clock or turn number.

**`bearing()`** returns a whole number of degrees from 0 to 359. 0 is the top of the
map, and it grows clockwise, so 90 is to the right.

1. For an anomaly (`is_event`) return 0 and stop. See "Anomalies" below.
2. Turn four fields into indices that start at 0, as `analyzer.md` R5 does:

   | Field | Index | Values |
   |---|---|---|
   | `phase` | `BLUE_SHIFT` 0, `RED_SHIFT` 1, `NEUTRAL` 2 (position in `Ids.PHASES`) | 3 |
   | `source` | `HABITABLE_PLANET` 0, `GAS_GIANT` 1, `NEUTRON_STAR` 2, `ROGUE_PLANET` 3, `BINARY_SYSTEM` 4 (position in `Ids.SOURCES`) | 5 |
   | `distance` | `distance` − 1 | 100 |
   | `threat_level` | `threat_level` − 1 | 100 |

   An id that is not in its list counts as 0.
3. Put them together into one whole number:

   ```
   n = phase index
   n = n * 5   + source index
   n = n * 100 + distance index
   n = n * 100 + threat_level index
   ```

   The same as phase × 50,000 + source × 10,000 + distance × 100 + threat level, all as
   indices. For a generated signal or a Hunter `n` is from 0 to 149,999, and each
   combination of the four has its own.
4. **bearing = ((n × n × n) mod 999983) mod 360.** 999983 is a prime (`BEARING_PRIME`). In GDScript: `posmod(n * n * n % Balance.BEARING_PRIME, Balance.BEARING_DEGREES)`.

The largest cube is below 3.4 × 10^15 and fits in a GDScript `int` without loss. No
floating-point number is used. `posmod` matters only for a signal set by hand with a
`distance` or `threat_level` below 1, whose `n` can be negative (edge case 22).

**`sector()`** returns the id from `Ids.SECTORS` at position
`((bearing + 22) mod 360) ÷ 45`, the division rounded down. Each sector has 45 whole
degrees, both ends included:

| Sector | N | NE | E | SE | S | SW | W | NW |
|---|---|---|---|---|---|---|---|---|
| Degrees | 338 to 359 and 0 to 22 | 23 to 67 | 68 to 112 | 113 to 157 | 158 to 202 | 203 to 247 | 248 to 292 | 293 to 337 |

**Worked example,** the signal at the top of this spec: blue shift, habitable planet,
distance 42, `threat_level` 57. n = 0 + 0 + 41 × 100 + 56 = 4156. 4156 × 4156 =
17,272,336, which leaves 272625 when divided by 999983. 272625 × 4156 = 1,133,029,500,
which leaves 48761. 48761 − 135 × 360 = **161**. (161 + 22) ÷ 45 is 4, so the sector is
**S**. Taking the remainder after each multiplication gives the same result as taking it
once from the cube.

**What is not in it, and why:**

- `range_error` and `confidence` are rolled anew at each return, `is_powerful` can be gained by an advanced world, and `known_world` is 0 on the first visit. With any of them a world would move between visits.
- **`signal_type` is left out on purpose,** although a return keeps it. With it, two unverified signals that differ only in modulation would show different sectors, against R12 and T27. The scope's seed leaves it out for the same reason (`scope.md` R5).
- `traits`, `is_civilization`, `is_threat`, `is_hunter` and the turn are not in it either.

**What the sector gives away: nothing about the modulation or the threat.**

- The bearing is made from `phase`, `source`, `distance` and `threat_level` only. The readout already shows the first three.
- The fourth, `threat_level`, is a roll of its own that decides nothing (R2, R7). Despite its name, neither the modulation, nor whether the signal is a civilization, nor whether it is a threat, nor its traits depend on it, and it does not depend on them.
- So for a player who has read the phase, the origin and the distance, each modulation is exactly as likely after seeing the sector as before, and so is a threat. This holds for someone who knows the formula, and for the exact bearing that the map uses.
- At most, the bearing narrows down `threat_level`. That is of no use in play, and the number itself is still never shown or logged.
- Without the origin and the distance in view, the shares below show that no sector has noticeably more civilizations than another.

**The spread.** Neighbouring signals do not lie on a line. When only the distance grows
by 1, or only the `threat_level`, no single change of bearing occurs in more than 0.33%
of all cases, and 12.5% of signals one light year apart are in the same sector, which is
what chance would give.

Measured in Godot 4.8 with `Signals.generate` and a generator with seed 41. Shares in
percent. "Natural signals" are all that are not civilizations; those of the type
`NATURAL` alone are given as well.

| Signals | Count | N | NE | E | SE | S | SW | W | NW |
|---|---|---|---|---|---|---|---|---|---|
| **20,000 generated:** all | 20,000 | 12.29 | 12.47 | 12.87 | 12.32 | 12.42 | 12.64 | 12.39 | 12.61 |
| civilizations | 6,008 | 12.57 | 12.45 | 13.02 | 12.37 | 11.70 | 12.18 | 12.73 | 12.98 |
| natural signals | 13,992 | 12.16 | 12.48 | 12.81 | 12.30 | 12.73 | 12.84 | 12.24 | 12.45 |
| type `NATURAL` only | 4,020 | 11.79 | 12.44 | 13.23 | 12.39 | 13.33 | 12.11 | 11.97 | 12.74 |
| **200,000 generated:** all | 200,000 | 12.41 | 12.51 | 12.66 | 12.36 | 12.61 | 12.45 | 12.70 | 12.29 |
| civilizations | 60,131 | 12.28 | 12.66 | 12.77 | 12.18 | 12.66 | 12.39 | 12.73 | 12.32 |
| natural signals | 139,869 | 12.47 | 12.44 | 12.62 | 12.44 | 12.59 | 12.48 | 12.68 | 12.28 |
| **20,000 Hunters** (`generate_hunter`, seed 41 again) | 20,000 | 12.37 | 12.82 | 12.22 | 12.46 | 12.69 | 12.19 | 12.42 | 12.84 |

Counted without chance, over all 150,000 combinations of the four fields with the weights
of R4, every sector has 12.32 to 12.65% of all signals and 12.21 to 12.79% of those from
a habitable planet. The latter is also the exact share among civilizations, since a
civilization's phase, distance and `threat_level` are spread like any other signal's.

None of these figures depends on the limit of R7: they count civilizations, not threats,
and the same seeds still give the same signals.

**A Hunter** has a bearing and a sector by the same rule, from its own fields and its
second `threat_level`, the one of R9. It is one object for as long as it stays, so it
keeps them while it closes in. They are not those of the signal it replaced.

**Anomalies.** The game calls neither method for one: its readout has no sector line, and
it is not on the map. If one is asked all the same, `bearing()` returns 0 and `sector()`
so returns `N`. That is not a place and must not be shown.

**What uses them:** the readout (R12) and the map. No rule of the game reads a bearing or
a sector.

## Numbers

Names in the first table are the prototype's. All others are proposed names for
numbers written inline. Where the source is `hub/decisions.md`, the value is not the
prototype's. All of them belong in `scripts/sim/balance.gd`.

| Name | Value | Prototype source |
|---|---|---|
| `ASSESSMENT_ERROR_CHANCE` | 0.18 | `GameConstants` |

| Proposed name | Value | Prototype source |
|---|---|---|
| `SOURCE_WEIGHTS` | 4, 1, 1, 1, 1, in the order of R3 | `_SOURCE_WEIGHTS` |
| `SIGNAL_THREAT_LEVEL_MIN`, `SIGNAL_THREAT_LEVEL_MAX` | 1, 100 | `Civilization.__init__` |
| `SIGNAL_DISTANCE_MIN`, `SIGNAL_DISTANCE_MAX` | 1, 100 | `Civilization.__init__` |
| `POWERFUL_CHANCE` | 0.1 | `Civilization.__init__` |
| `HUNTER_THREAT_LEVEL_MIN`, `HUNTER_THREAT_LEVEL_MAX` | 70, 100 | `Civilization.__init__` |
| `TRAIT_COUNT_WEIGHTS` | 0.6, 0.3, 0.1 for 0, 1, 2 traits | `Civilization._assign_traits` |
| `THREAT_SCORE_BLUE_SHIFT` | 30 | `Civilization._determine_if_threat` |
| `THREAT_SCORE_HABITABLE` | 40 | `Civilization._determine_if_threat` |
| `THREAT_SCORE_BROADCAST` | 30 | `Civilization._determine_if_threat` |
| `THREAT_DISTANCE_BASE` | 100 | `Civilization._determine_if_threat` |
| `THREAT_DISTANCE_DIVISOR` | 2.0 | `Civilization._determine_if_threat` |
| `THREAT_STEALTHY_MULTIPLIER` | 0.7 | `Civilization._determine_if_threat` |
| `THREAT_SCORE_LIMIT` | 85 | `hub/decisions.md`, "Who is a threat". The prototype has 60 in `Civilization._determine_if_threat`. |
| `ASSESSMENT_CIV_WEIGHTS` | elevated 0.45, moderate 0.35, elevated 0.2 | `assess_technosignature` |
| `ASSESSMENT_NON_CIV_WEIGHTS` | low 0.5, low 0.25, moderate 0.15, low 0.1 | `assess_technosignature` |
| `RANGE_ERROR_MAX` | 8 (rolled from −8 to 8) | `Civilization.get_signal_description` |
| `RANGE_HALF_WIDTH` | 5 | `Civilization.get_signal_description` |
| `RANGE_ESTIMATE_MIN` | 1 | `Civilization.get_signal_description` |
| `RANGE_ESTIMATE_MAX` | 120 | `Civilization.get_signal_description` |
| `CONFIDENCE_MODERATE_CHANCE` | 0.25 (high if the roll is above it) | `Civilization.get_signal_description` |
| `BEARING_PRIME` | 999983 | none (R14) |
| `BEARING_DEGREES` | 360 | none (R14) |
| `SECTOR_DEGREES` | 45 | none (R14) |

The 22 of R14 is `SECTOR_DEGREES` ÷ 2, rounded down. The factors 5, 100 and 100 are the
size of `Ids.SOURCES` and the number of distances and of threat levels, as in
`Analyzer.spectrum_seed`.

If the repeated estimate weights are added together, the constants hold the
merged values from R11.

R13 has no numbers of its own: it uses `RANGE_ERROR_MAX` and
`CONFIDENCE_MODERATE_CHANCE`. The constants of known worlds are in
`known_worlds.md`.

## Edge cases

1. **Score of exactly 85.** Not a threat (examples 1, 4, 5 and 8), unless it is aggressive. Only two kinds of civilization get there, both without stealthy: at distance 10 with neither blue shift nor broadcast, and at distance 70 with exactly one of them.
2. **Odd distances.** The half point counts: examples 2, 6, 9 and 12 are threats only if the division keeps it.
3. **Aggressive but not a civilization.** Not a threat, except a Hunter.
4. **A Hunter that is not a civilization.** Still a threat. Do not work out `is_threat` again after R9.
5. **A Hunter that rolled Aggressive or Technologically Advanced itself.** The trait is held once.
6. **Range near zero.** The high end has no lower clamp, so at distances 1 to 3 it can fall below the low end: distance 1 with error −8 reads "Range estimate: 1–-2 ly (nominal 1 ly)". It happens for distance 1 with errors −6 to −8, distance 2 with −7 and −8, and distance 3 with −8: 6 in 1700 signals. Keep it.
7. **The upper clamp at 120 cannot be reached** by a generated signal: the most is 100 + 8 + 5 = 113. Implement it anyway; test it by setting `distance`.
8. **The nominal distance can lie outside the estimated range**, whenever the error is 6 or more either way (6 in 17). Keep it.
9. **Archive status can change while the signal is on the scope**, because acting on it can catalogue it (`archive.md`, `reconnaissance.md`). It is looked up at each reading, never stored on the signal.
10. **No signal yet.** There is no readout. The prototype's placeholder estimates "awaiting" and "unknown" are never shown.
11. **Two wrong answers.** The analyzer is closed for this signal, so its modulation stays `unresolved` until it leaves.
12. **A new signal with a modulation, or a whole signature, verified earlier.** It is `unresolved` again. `analyzer_verified` is about the signal on the scope only and is false at the start of each turn; the archive does not record what was verified.
13. **Other actions after a right answer.** The modulation stays named while the same signal is on the scope, for example after a Stealth Probe or a failed strike.
14. **The estimate and the verified technosignature disagree.** Both are shown: the index can read "low" above a block that confirms an artificial origin. Keep it; the index is only an estimate.
15. **The spectrum of a returning world is usually not the same as before.** The analyzer makes its seed from the phase, the source, the signal type, the distance, the threat level, the range error, the confidence and the attempt number (`Analyzer.spectrum_seed`; `analyzer.md` R5). R13 keeps the first five and rolls the range error and the confidence anew. So:
    - The bands lie around the same profile with the same amount of noise, since the signal type and the distance are kept. The right answer is the same.
    - The noise itself is drawn anew, unless both rolls repeat those of the earlier visit. That has a chance of 1/17 × (0.75² + 0.25²) = 0.0368, about 1 in 27. Then the spectrum of each attempt is exactly the one of that visit.
    - The traits, `is_powerful`, `known_world` and the turn are not in the seed, so a stage gained changes nothing in the spectrum.
    - The details of the trace on the scope follow in the same way from the range error alone (`scope.md` R5), and repeat with a chance of 1/17.
16. **A world that became advanced while it was away.** Its signal is powerful although it was not before. Nothing in the base readout says so.
17. **A returning world can look less clear than before.** The confidence can go from high to moderate and the range can move by up to 16 light years. The world has not moved: the nominal distance is the same.
18. **Two signals alike in every field but `known_world`,** one new and one returning, have equal base readouts. Only the values of `known_worlds.md` tell them apart.
19. **Two signals with equal data have equal bearings,** and so the same sector and the same place on the map. It is enough that `phase`, `source`, `distance` and `threat_level` are equal: a civilization and a natural signal from a habitable planet can share a place. For two generated signals the chance is 1 in 96,000 (1/3 × 5/16 × 1/100 × 1/100). Keep it; nothing tells them apart by bearing.
20. **Different signals can have the same bearing,** as there are 150,000 combinations and 360 degrees. A bearing does not identify a world.
21. **North has two ranges.** 338 to 359 and 0 to 22 are both N. Compare sectors, or use the formula with the 22; do not test for "from 338 to 22".
22. **A signal set by hand with values that are never generated,** such as `threat_level` 0 or distance 118, still has a bearing from 0 to 359 by the same formula. Blue shift, habitable planet, distance 1, `threat_level` 0 has n = −1 and the bearing 359.
23. **The order of `Ids.PHASES` and `Ids.SOURCES` is part of the rule.** Reordering either would move every signal, as it would change every spectrum.

24. **A near civilization that is stealthy.** Even at distance 1 it is not a threat, unless it is aggressive or has both blue shift and broadcast (examples 14 to 16). The base readout does not show the trait, so such a signal can look dangerous and be harmless.
25. **A far, quiet civilization that is aggressive.** A threat at any distance (example 17). Nothing in the base readout says so.
26. **A record whose `is_threat` does not agree with R7.** Play makes none, but a test can set one, such as the record W below. A return keeps the record's value (R13); R7 is not applied to it.

## How to test

Requirements this puts on the build: a signal's fields can be set directly;
`is_civilization`, the threat rule, the signature and the readout can each be
called on such a signal without a random generator or a scene.

For T30 to T37 a test can also set the fields of a record and make the returning
signal from it with a given generator, without a whole turn (`known_worlds.md`,
"How to test"). "**The record W**" is number 1: blue shift, habitable planet,
complex, distance 50, `threat_level` 50, traits `FRAGILE` and
`NATURALLY_STEALTHY` in this order, a civilization, a threat, not powerful,
`range_error` 3, confidence high, `known_world` 0, stage `EMERGING`, first logged on
turn 5. That it is a threat is set by hand: by R7 it would score (30 + 40 + 25) × 0.7 =
66.5 and not be one. With the earlier limit it was one by the rule too. It stays as it is,
since the tables below are made from it, and it now also shows that a return does not work
out R7 again (edge case 26).

"Statistical" means: a `RandomNumberGenerator` with a seed fixed in the test,
20,000 samples, and each measured share within ±0.015 of the target unless
another tolerance is given. The fixed seed makes the test give the same result on
every run. Tolerances are at least about four standard errors.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R1 | Two generators with the same seed; generate 100 signals and an estimate for each | Both runs identical in every field and estimate |
| T2 | R1, R12 | Read the readout of a set signal | No text contains `<` or `[` |
| T3 | R3 | None needed | Every id has the display name in R3 |
| T4 | R4 | Statistical | Phases 1/3 each; habitable planet 0.5 and other sources 0.125 each; signal types 0.2 each |
| T5 | R2, R4 | Same samples | `distance` and `threat_level` always 1 to 100, with 1 and 100 both seen; mean of each 50.5 ± 1.1. `is_hunter` and `is_event` false. No anomaly-only id ever appears. |
| T6 | R4 | Same samples | `confidence` high 0.75; `range_error` always −8 to 8, all 17 values seen, each 1/17 ± 0.01 |
| T7 | R5 | Same samples | Trait counts: 0 in 0.6, 1 in 0.3, 2 in 0.1 ± 0.01; never more than 2; no repeats in any signal. (If repeats were drawn and discarded, 2 would be 0.08.) |
| T8 | R5 | Same samples | Each trait on 0.1 ± 0.01 of signals; every one of the 10 pairs seen; some signals that are not civilizations have traits |
| T9 | R6 | Set each of the 25 pairs of source and signal type | Civilization for exactly 3: habitable planet with complex, mathematical, broadcast |
| T10 | R7 | Set the fields of each of the 19 worked examples | The table's answer for each, and its score where the rule uses one; examples 1, 4, 5 and 8 score exactly 85 and are not threats |
| T11 | R7 | Set fields: every distance 1 to 100, for each cell of the short table | The limits in that table: not stealthy 9, 69 and always; stealthy never, never and 57. "Neither" is tried with red and with neutral, each with complex and mathematical; "exactly one" with blue and each of these two types, and with red and neutral broadcasts. |
| T12 | R7 | Take examples 1 and 2; set `threat_level` to 1 and 100, `is_powerful` to both, and add each of technologically advanced, hive mind, fragile | The answer does not change |
| T13 | R6, R7 | Statistical, over generated signals | Civilizations 0.3 of all; threats 0.4765 ± 0.025 of civilizations; no threat that is not a civilization |
| T14 | R8 | Same samples | Powerful 0.1 ± 0.01; some powerful signals are not civilizations |
| T15 | R9 | Statistical, 20,000 Hunters | Always threat, powerful, aggressive and advanced; `threat_level` 70 to 100 with both ends seen; civilizations 0.3; trait counts 2, 3, 4 in 0.73, 0.24, 0.03 ± 0.008 (last one only); no repeats |
| T16 | R10 | Set fields: two signals equal in phase, source and type but with different distance and traits; then change each of the three in turn | Same signature; then a different one each time |
| T17 | R11 | Statistical, 20,000 estimates of one set civilization | low 0.1485, moderate 0.2870, elevated 0.5645 |
| T18 | R11 | Statistical, 20,000 estimates of one set signal that is not a civilization | low 0.7105, moderate 0.2760, elevated 0.0135 ± 0.004 |
| T19 | R11 | Set `is_hunter`; set `is_event`; compare `rng.state` before and after | The two fixed texts exactly; `rng.state` unchanged |
| T20 | R11 | Set the turn's estimate to low, then put a Hunter on the scope as `hunters.md` describes for its first turn; then start the next turn | First "low", then "anomalous — priority track" |
| T21 | R12 | Set: blue shift, habitable planet, mathematical, distance 42, `range_error` 3, `confidence` moderate, not catalogued, not verified, estimate elevated | The values that make the eight lines of the example at the top of this spec, word for word, with `sector` `S` (set `threat_level` to 57), with `modulation_family` `unresolved`; `hunter_banner` empty |
| T22 | R12 | As T21, with each other phase, source and signal type, catalogued, confidence high, and `is_hunter` true; still not verified | The texts in R12, and the source names in R3; `modulation_family` is `unresolved` every time; the banner for the Hunter |
| T23 | R12 | Set `distance` and `range_error`: (50, 0), (3, 0), (1, −8), (100, 8), (118, 0) | 45–55; 1–8; 1–-2; 103–113; 113–120. The last distance is never generated and is set only to reach the clamp. |
| T24 | R4, R12 | Generate a signal and make its estimate, note `rng.state`, read the readout 100 times not verified, then 100 times verified | Within each hundred all the same; `rng.state` unchanged. This fails on the prototype's behaviour. |
| T25 | R12 | Read an uncatalogued, unverified signal, add its signature to the archive, read again | `catalogued` and `archive_status` change to the catalogued values; nothing else changes, and `modulation_family` is `unresolved` both times |
| T26 | Numbers | None needed | A test reads each constant and compares it with the table. In particular `THREAT_SCORE_LIMIT` is 85. |
| T27 | R3, R12 | Not verified. Set a signal of each of the six types: the five of R3, and `REPEATING_ECHO`, which is never generated here and is set only to cover every type. Read each one catalogued and not, with each of the estimates low, moderate and elevated | `modulation_family` is exactly `unresolved`. Every value of the readout, turned into text and compared without regard to case, contains none of the six display names ("Repeating Echo" is the sixth) and none of the six ids. For the same archive answer and estimate, the six readouts are equal. |
| T28 | R3, R12 | Set a signal of each of the five types of R3; read it with `analyzer_verified` false, then true | Verified, `modulation_family` is that type's display name in R3; every other value is the same as before, and none contains a display name or id of a type |
| T29 | R12 | Set a Hunter of each of the five types; read it with `analyzer_verified` false, then true (set by hand; play cannot reach it), with the estimates low and `HUNTER` | `modulation_family` is `unresolved` every time, and no value contains a display name or id of a type |
| T30 | R2 | A generator with a fixed seed: 1,000 generated signals, 1,000 Hunters, each anomaly; then set the field to 3 on one signal | `known_world` 0 every time; `to_dict()` has the key, with 0 and then 3 |
| T31 | R13 | **What is kept.** W, any seed; then W with each other phase, each of the three modulations of a civilization, distance 1 and 100, `threat_level` 1 and 100, no traits | `threat_level`, `phase`, `source`, `signal_type`, `distance`, `traits` with their order, `is_civilization`, `is_threat` equal the record's; `known_world` 1; `is_hunter` and `is_event` false. The signature is the record's. |
| T32 | R13 | W, any seed; then change the new signal: distance 1, a trait added | It is another object than the record's signal, and so is its list of traits. The record is unchanged in every field. |
| T33 | R13 | **What is powerful.** W with `is_powerful` false and true, at each of the three stages, with and without the trait `TECHNOLOGICALLY_ADVANCED`; any seed | The table of R13, the same with and without the trait. The record's own `is_powerful` is unchanged. |
| T34 | R13 | **What is new, and in which order.** W, seeds 1 to 200. On a second generator with the same seed: `randi_range(-8, 8)`, then `randf()` | `range_error` is the first result; `confidence` is `HIGH` exactly when the second is above 0.25; `rng.state` equal on both. Both confidences, and at least 10 values of the range error, occur among the seeds. |
| T35 | R11, R13 | Statistical, 20,000 times W made anew with its estimate, from one generator | `range_error` each value 1/17 ± 0.01; confidence high 0.75; estimate low 0.1485, moderate 0.2870, elevated 0.5645 |
| T36 | R12, edge case 18 | A returning signal, and a new one equal to it but for `known_world` 0; catalogued and not, verified and not, with each of the estimates low, moderate and elevated; the world at each stage | The two readouts are equal every time. They have exactly the thirteen keys of R12's table (`range_low`, `range_high` and `range_nominal` counted singly). No value contains `KW-`, `emerging`, `developing` or `advanced`. |
| T37 | Edge case 15 | No chance: a signal like W without traits, with (`range_error`, confidence) set to (3, high), (3, moderate) and (4, high); its spectrum for both attempts. Then the first again with `known_world` 1, powerful, and with a trait | The seeds for attempt 1 are 1696576, 1696578 and 1696580, one more for attempt 2; six different spectra. The last three changes leave the seed and the spectrum of (3, high) as they are. |
| T38 | R14 | **By hand.** Set the four fields of each of the ten rows of the first table below | The bearing and the sector of the row |
| T39 | R14 | **The borders.** Set the 18 signals of the second table below | The bearing and the sector of each |
| T40 | R3, R14 | None needed; then 20,000 generated signals from seed 41 | `Ids.SECTORS` is N, NE, E, SE, S, SW, W, NW in this order. `bearing()` is an int from 0 to 359 every time, and `sector()` is always the one that the table of degrees in R14, written out in the test, gives for that bearing. |
| T41 | R14 | **What does not matter.** The first row of the first table; then change one thing at a time: every `range_error` from −8 to 8, both confidences, `is_powerful`, `known_world` 0 and 3, each of the six signal types, `is_civilization`, `is_threat`, `is_hunter`, each trait, stage 1 | Bearing 164 and sector S every time |
| T42 | R14 | **What does matter.** Rows 1 to 3 of the first table, and row 4 against row 5 | Different bearings: 164, 10, 233; and 161, 317 |
| T43 | R13, R14 | **One bearing for the whole run.** `copy()` of each signal of the first table; then the record W made to return with seeds 1 to 50 at each of the three stages | The copy has the same bearing and sector. Every return has bearing 164 and sector S, and so has the record's signal, before and after. |
| T44 | R4, R14 | **No chance and no change.** A generated signal, a Hunter, a returning world: note `rng.state` and `to_dict()`, call both methods 100 times. Then generate 100 signals twice from one seed, calling both methods after each signal in one of the two runs | The same answers each time; `rng.state` and `to_dict()` unchanged; `to_dict()` has neither the key `bearing` nor `sector`; the two runs are identical in every field |
| T45 | R14 | **The spread.** 20,000 generated signals from seed 41, and 20,000 Hunters from seed 41 | Each sector has from 11% to 14% of all signals, of the civilizations, of the signals that are not civilizations, and of the Hunters. The first three match the table of R14. |
| T46 | R12, R14 | **The readout.** The readouts of: the ordinary signal of row 5; W made to return; a Hunter with the fields of row 7. Then the text of each on the signal panel | `sector` is `NW`, `S` and `S`, each a `String`. The text has `Sector: NW` or `Sector: S` once, on the line directly after `Range estimate`. The Hunter's still begins with the banner, and `modulation_family` is `unresolved`. |
| T47 | R12, R14 | Each anomaly, at each stage: its text on the signal panel; then call both methods on it | No `Sector:` in the text; 0 and `N` |
| T48 | Edge case 22 | Set blue shift, habitable planet, distance 1, `threat_level` 0; then a new `SignalData` with no field set | 359 and N for the first; for the second an int from 0 to 359, without a script error |
| T49 | R7 | **The share of threats.** One generator with seed 85; 100,000 signals from `Signals.generate`. Count the civilizations, and those of them with `is_threat` | Threats ÷ civilizations is at least 0.43 and at most 0.53. (A trial in Godot 4.8 gave 14,182 of 29,911, which is 0.4741, in under a second. The test checks only the bounds.) |
| T50 | R4, R7, R9 | **The limit moves no draw.** Seeds 0 to 399, for a signal and for a Hunter. On a second generator with the same seed, make the calls of R4, R5 and R9 by hand | Every rolled field is as by hand, and `rng.state` is equal on both. For the ordinary signal `is_threat` is what R7 gives; for the Hunter it is true. |

**The hand-written table of T38.** Rows 1 to 3 differ by one step in one field. The two
columns before the bearing are only there so that a row can be followed: `n²` and `n³`
are remainders by 999983, and the second is the first × n.

| # | Phase | Source | Distance | `threat_level` | n | n² | n³ | Bearing | Sector |
|---|---|---|---|---|---|---|---|---|---|
| 1 | blue | habitable planet | 50 | 50 | 4949 | 493009 | 943004 | **164** | S |
| 2 | blue | habitable planet | 51 | 50 | 5049 | 492826 | 320770 | **10** | N |
| 3 | blue | habitable planet | 50 | 51 | 4950 | 502908 | 436913 | **233** | SW |
| 4 | blue | habitable planet | 42 | 57 | 4156 | 272625 | 48761 | **161** | S |
| 5 | red | gas giant | 42 | 57 | 64156 | 62308 | 499997 | **317** | NW |
| 6 | neutral | neutron star | 10 | 7 | 120906 | 509342 | 550763 | **323** | NW |
| 7 | red | rogue planet | 75 | 30 | 87429 | 959972 | 818798 | **158** | S |
| 8 | neutral | binary system | 100 | 100 | 149999 | 82501 | 277874 | **314** | NW |
| 9 | neutral | habitable planet | 25 | 85 | 102484 | 148807 | 595838 | **38** | NE |
| 10 | blue | habitable planet | 1 | 1 | 0 | 0 | 0 | **0** | N |

Row 1 is the record W, and row 8 the largest n.

**The borders of T39.** All are blue shift from a habitable planet:

| Distance, `threat_level` | Bearing | Sector | | Distance, `threat_level` | Bearing | Sector |
|---|---|---|---|---|---|---|
| 54, 52 | 337 | NW | | 51, 91 | 338 | N |
| 51, 15 | 359 | N | | 57, 23 | 0 | N |
| 50, 43 | 22 | N | | 50, 60 | 23 | NE |
| 50, 1 | 67 | NE | | 54, 50 | 68 | E |
| 53, 48 | 112 | E | | 52, 7 | 113 | SE |
| 68, 82 | 157 | SE | | 50, 100 | 158 | S |
| 52, 29 | 202 | S | | 59, 9 | 203 | SW |
| 50, 92 | 247 | SW | | 55, 29 | 248 | W |
| 52, 95 | 292 | W | | 52, 68 | 293 | NW |

T27 is the test asked for by the first acceptance line of Stage 2 in
`hub/roadmap.md`: the readout names no modulation before it is verified, checked
for every modulation.

**The acceptance line "The limit" of Stage 8** in `hub/roadmap.md`:

| What it asks | Rule | Tests |
|---|---|---|
| `THREAT_SCORE_LIMIT` is 85, a constant in `scripts/sim/balance.gd` with a test of its value | R7, Numbers | T26 |
| A score above 85 is a threat, 85 is not | R7 step 4 | T10, T11 |
| An aggressive civilization is a threat whatever its score | R7 step 2 | T10 (examples 17 and 18) |
| A Hunter is always a threat | R9 | T15, T50 |
| The score is computed as before | R7 step 3 | T10, T11, T12 |
| Between 43% and 53% of civilizations are threats, over a large fixed number of seeded signals | R7, "The shares" | T49; T13 checks the exact share more closely |
| Nothing else in the rule changes | R7 | T12, T13, T50 |

**Existing tests that change for Stage 8,** as far as they rest on the limit. In a trial
build with only the limit changed these seven failed and no others. The changes that come
from the other rules of the stage are in `archive.md` and `turn_and_endings.md`.

| Test | Why | What it becomes |
|---|---|---|
| `test_t10_worked_examples` in `tests/test_signals.gd` | `WORKED_EXAMPLES` holds the 14 examples of the earlier limit | the 19 examples of R7, and the count 19; examples 1, 4, 5 and 8 score exactly 85 |
| `test_t11_threat_limits` in the same file | its cells hold the earlier distances 59, 8 and 68 | the cells of T11: 9, 69 and 100 without stealthy; 0, 0 and 57 with it, where 0 stands for never and 100 for always |
| `test_t12_what_does_not_matter_for_a_threat` in the same file | it reads the first two worked examples | no change of its own: examples 1 and 2 are again one at the limit and one just above |
| `test_t13_shares_of_civilizations_and_threats` in the same file | it expects the earlier share 0.8028 | 0.4765, with the same seed, samples and tolerance (the trial gave 2,935 of 6,140, which is 0.4780) |
| `test_every_number_has_the_value_in_the_specs` in `tests/test_balance.gd` | it expects 60 | 85 |
| `test_t73_play_has_not_changed_since_the_recording` in `tests/test_play_replay.gd` | the recorded signals hold `is_threat`, and games go differently after it | the code order for the rule deletes `tests/test_play_replay.gd` together with the recording; a later tool order brings the test back with a new recording (`turn_and_endings.md` R9, "The order of building") |
| `test_a_game_that_spares_nothing_plays_as_measured` in `tests/test_known_worlds_runs.gd` | its six whole games meet signals whose threat comes from the rule | the test stays; its rows are measured again, once all rules of Stage 8 are built. The same figures in the table of K34 in `known_worlds.md` are added by a later spec order. |

New in `tests/test_signals.gd`: T49. T50 is already there as
`test_signal_makes_the_rolls_of_the_spec` and `test_hunter_makes_the_rolls_of_the_spec`,
which passed unchanged in the trial; that `is_threat` follows R7 is checked in T13.

Tests whose `is_threat` comes from the rule and that need no change, because they expect no
share and no fixed result:

| Test | What it takes from the rule |
|---|---|
| `test_t122_every_line_fits` in `tests/test_main_sector_line.gd` | `_put_generated` generates signals until one is a threat. It now takes about 1.7 times as many on average. |
| `test_a_player_who_spares_everything` in `tests/test_known_worlds_runs.gd` | whole games; it reads each world's own `is_threat` |
| the whole games in `tests/test_full_run.gd` | they compare runs with each other. The counts that the balance check prints do change (`turn_and_endings.md`). |
| `test_t88_same_seed_same_run_with_sparing` in `tests/test_turn_known_worlds.gd`, `test_t37_run_to_an_ending_and_again` in `tests/test_play_screen.gd` | whole games, without a fixed result |

The other tests that need a threat or a harmless civilization set `is_threat` by hand, and
the limit does not touch them.

**Existing tests that change for the sector (Stage 7),** because the readout has one more
key and one more line. The list is from a trial build of R14 and the readout line: these
and no others failed.

| Test | Why |
|---|---|
| `test_t21_the_example_of_the_spec` in `tests/test_signals.gd` | It compares the whole readout, which now has `sector`. Its signal needs `threat_level` 57 to give `S`; with the 0 it has now the sector is `N`. |
| `test_the_base_readout_does_not_tell_a_returning_world` in `tests/test_signals_known_worlds.gd` | It compares the keys with `READOUT_KEYS`, which needs `sector`: thirteen instead of twelve. |
| `tests/test_readout_format.gd`: every test that calls `signal_bbcode`, 15 in all | The values made by `_readout()` need the key `sector`, or the view has nothing to show. The four base texts and the text in `test_whole_raw_text` need the line `Sector: …`, and `test_no_banner_leaves_no_empty_line` counts 8 lines instead of 7. |
| `test_t6_plain_signal`, `test_t7_intel_blocks` and `test_t9_titles` in `tests/test_signal_view.gd` | The texts in `BASE` need the sector line, and `test_t6_plain_signal` counts and cuts off 7 lines, now 8. Its signals have `threat_level` 0, which gives `N` for "plain" and "hostile", `NW` for "harmless" and `N` for "natural". |
| `tests/test_balance.gd` | It allows no constant that it does not list: add the three of R14. This one fails only once they are in `balance.gd`. |

`tests/test_ids.gd` should list `SECTORS` among its ordered sets, although it does not
fail without it. The tests of `to_dict()` do not change, since
no field is added.

**Existing tests that changed for `known_world` (Stage 6),** all because of the new field:

| Test | Why |
|---|---|
| `test_to_dict_holds_every_field` in `tests/test_signal_data.gd` | It counts the fields: 16 instead of 15. |
| `test_to_dict_is_a_copy` and `test_reading_changes_nothing` in the same file | They compare the whole signal with a written list of fields, which needs `known_world`. Its filled signal should have a value other than 0. |
| `test_t24_example_signal_fields` in `tests/test_scope_trace.gd` (`scope.md` T24) | It compares every field of the example signals. Theirs is 0. |

T1 compares every field too, and passes as it is. No other test above changes, and
no expected value of a generated signal does.

## Differences from the prototype

1. **Range error and confidence are rolled once**, at the end of generation, and stored on the signal. In the prototype `Civilization.get_signal_description` rolls both on every screen refresh, so the numbers move whenever anything is redrawn. The ranges and probabilities are the same. Default set by order #2; see Open question 1.
2. **Plain values instead of HTML.** The words are the prototype's; the formatting moves to the interface (`hub/decisions.md`, "Rules never return markup").
3. **Signals carry ids**, and display names are looked up from them (`hub/decisions.md`, "Display names and internal ids are distinct"). The prototype uses the enum's value as the display name.
4. **Random sequences need not match Python's**, only the rules and probabilities (`hub/decisions.md`, "Randomness is injected").
5. **The analyzer's "DECIPHERED INTELLIGENCE" block**, which `_format_signal_readout` adds to the same text, is not part of the base readout. It is in `analyzer.md`; the probe and spy blocks are in `reconnaissance.md`.
6. **The modulation is not named until the analyzer has verified it**, and never for a Hunter. `Civilization.get_signal_description` always prints it. (`hub/decisions.md`, "The scope and the frequency analyzer": "The modulation is read, not told.")
7. **A signal can be a known world that has returned** (R2, R13). In the prototype every signal is generated anew. (`hub/decisions.md`, "Worlds that remember".)
8. **A signal has a bearing and a sector,** and the readout has a line for the sector (R12, R14). The prototype knows only the distance. (`hub/decisions.md`, "The galactic map".)
9. **The threat limit is 85 instead of 60** (R7). About half of all civilizations are threats, where the prototype has four in five. (`hub/decisions.md`, "Who is a threat".)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should the range error and confidence be rolled once per signal?** Default: yes. Re-rolling lets the player see the errors average out by causing redraws, and would make redrawing the screen use the rules' random numbers.
2. **Should a Hunter's first turn show the replaced signal's estimate (R11)?** Default: yes, as in the prototype, although it looks unintended. The banner still marks the Hunter.
3. **Should the range at distances 1 to 3 be allowed to read backwards, such as "1–-2 ly"?** Default: yes, as in the prototype. Holding the high end at 1 or more would fix it.
4. **Should the readout give the exact distance as "nominal"?** Default: yes, as in the prototype, although it makes the estimated range beside it pointless.
5. **`threat_level` is generated but no rule of the game reads it.** Default: keep the field, so the generated signal matches the prototype's. The analyzer's seed and the bearing are made from it (R2).
6. **Should the archive status be allowed to hint at the modulation?** A signature includes the modulation (R10), so "Catalogued" tells a player who kept notes that it is one met before with this phase and origin. Default: yes, unchanged; it names nothing, and the interface has no list of signatures.
7. **Should the automated index be more certain for a returning world?** The screen says that it is a known world, so the player knows that it is a civilization, and an index of "low" is plainly wrong. Default: no. The roadmap says that the estimate is rolled anew, and the index is advisory.
8. **Should a returning world show the same spectrum and trace as before?** Default: no; both follow from the new reading (edge case 15). A player who noted the modulation knows the answer anyway.
9. **Should the bearing be made from the signal type as well?** Default: no. It may be, since a return keeps it, but then the sector of an unverified signal would depend on its modulation, against R12 and T27. The price is that two signals alike in phase, source, distance and `threat_level` share a place even if their modulations differ (edge case 19).
10. **Is a cube and a prime the right formula?** Default: yes. It is short, can be followed by hand and spreads evenly. A plain multiplication was tried and left out: neighbouring signals then lie on lines, and about three quarters of those one light year apart share a sector.
11. **What should `bearing()` return for an anomaly?** Default: 0, and the game never asks. An error or −1 would break the rule that it is a whole number from 0 to 359.
12. **Should the readout show the bearing in degrees too?** Default: no. The roadmap asks for the sector on one line, and the map shows the rest.
13. **Should a Hunter come from the direction of the signal it replaced?** Default: no. It has a bearing from its own data, like any signal.
14. **Should a stealthy civilization with at most one of blue shift and broadcast never be a threat by its score?** Default: yes. It follows from the limit, as the multiplier 0.7 keeps such a score at 83.65 or less, and the decision changes no number of the score.
15. **Should the exact share be tested as well as the owner's bounds?** Default: yes, in two tests. T49 has the bounds 43% and 53% of the roadmap. T13 has the exact share with a narrower tolerance, and so also notices a small mistake in the score.
16. **Should the record W be changed so that it is a threat by R7 as well?** Default: no. Its bearing, sector and spectrum seeds are used in many tests, and a record's `is_threat` is never worked out again.
