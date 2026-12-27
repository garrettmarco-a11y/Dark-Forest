# Signals and civilizations

What an ordinary signal is, how one is generated, which signals are
civilizations and threats, the automated technosignature estimate, and the base
readout the player reads.

Written from `reference/darkforest.py`. Names in backticks followed by "(proto)"
or listed under "Prototype source" are found there.
`hub/decisions.md` overrides the prototype. Known worlds are not in the prototype:
what concerns them comes from `hub/decisions.md`, "Worlds that remember".

Owned by other specs, and only referred to here:

- `weapons.md`: weapon cost and effectiveness, including what traits and "powerful" do to them.
- `archive.md`: when a signature is catalogued and what that changes.
- `scope.md`: the trace and the colours the player reads the modulation and the Doppler phase from.
- `analyzer.md`: how the modulation is verified, `analyzer_verified`, and the block "DECIPHERED INTELLIGENCE" that comes after the base readout.
- `reconnaissance.md`: the probe and spy blocks, which come after that one.
- `anomalies.md`: ghost signal, spy probe, tomb world: their fields and their texts.
- `hunters.md`: when a Hunter appears, how long it stays, what it does.
- `known_worlds.md`: which civilizations are remembered, when one returns to the scope, its stages, and the values the readout gets for it.
- `main_screen.md`: where the lines about a returning world are shown, and their words.

## What the player sees and does

A signal arrives and the player reads it. For an ordinary signal the readout is
seven lines, in this order:

```
Archive status: Uncatalogued — not in mission archive
Radial readout: spectral energy biased toward the observer (closing geometry suspected)
Origin class: Habitable planet (confidence: moderate)
Modulation family: unresolved
Range estimate: 40–50 ly (nominal 42 ly)
Technosignature index (automated): elevated
Operator note: classify from waveform + Doppler in the scope above. Automated indices are advisory only.
```

A Hunter has the same seven lines with a banner line above them:

```
TRACK CLASS: HOSTILE INTERCEPT — respond immediately
```

The modulation line reads `unresolved` for every new signal, whatever its
modulation. The player finds the modulation: the shape of the trace on the scope
suggests it (`scope.md`), and a right answer on the frequency analyzer verifies
it (`analyzer.md`). From then until the next signal the line names it, for
example `Modulation family: Mathematical sequences`. A Hunter's stays
`unresolved`, because the analyzer is closed on a Hunter.

The base readout never shows whether the signal is a civilization, whether it is
a threat, whether it is powerful, or its traits. The technosignature index is an
automated estimate and can be wrong. Reading has no cost and takes no action.
What the player can do about the signal is in the other specs.

Now and then the signal is not new: a civilization the player left alone is back
(`known_worlds.md`). The seven lines are made in the same way. The origin, the
radial readout and the nominal distance are as they were. The archive status is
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
rule; it plays no part in `is_threat`.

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

(Source: `Civilization._determine_if_threat`.)

Evaluate in this order and stop at the first answer:

1. Not a civilization: not a threat, whatever its traits.
2. Has `AGGRESSIVE`: a threat, whatever its score.
3. Otherwise work out the score as a floating-point number:
   - +30 if `phase` is `BLUE_SHIFT` (red shift and neutral both add nothing)
   - +40 if `source` is `HABITABLE_PLANET` (always so for a civilization; keep the term)
   - +30 if `signal_type` is `BROADCAST`
   - +(100 − `distance`) / 2, keeping the half. In GDScript dividing two ints drops it, so divide by `2.0`.
   - Then, if it has `NATURALLY_STEALTHY`, multiply the whole total by 0.7.
4. A threat if score `> 60`. Exactly 60 is not a threat.

No other trait affects this, and neither do `threat_level` and `is_powerful`.

Worked examples. The source is a habitable planet unless stated.

| # | Phase | Signal type | Distance | Traits | Score | Threat |
|---|---|---|---|---|---|---|
| 1 | neutral | mathematical | 60 | none | 40 + 20 = **60** | **no** (exactly at the limit) |
| 2 | neutral | mathematical | 59 | none | 40 + 20.5 = 60.5 | yes |
| 3 | neutral | mathematical | 61 | none | 40 + 19.5 = 59.5 | no |
| 4 | red | complex | 60 | none | 40 + 20 = 60 | no |
| 5 | blue | complex | 100 | none | 30 + 40 + 0 = 70 | yes |
| 6 | neutral | broadcast | 100 | none | 40 + 30 + 0 = 70 | yes |
| 7 | neutral | complex | 8 | stealthy | (40 + 46) × 0.7 = 60.2 | yes |
| 8 | neutral | complex | 9 | stealthy | (40 + 45.5) × 0.7 = 59.85 | no |
| 9 | blue | mathematical | 68 | stealthy | (30 + 40 + 16) × 0.7 = 60.2 | yes |
| 10 | blue | mathematical | 69 | stealthy | (30 + 40 + 15.5) × 0.7 = 59.85 | no |
| 11 | blue | broadcast | 100 | stealthy | (30 + 40 + 30 + 0) × 0.7 = 70 | yes |
| 12 | red | complex | 100 | aggressive | not used (would be 40) | yes |
| 13 | red | complex | 100 | aggressive, stealthy | not used (would be 28) | yes |
| 14 | blue | broadcast, from a gas giant | 1 | aggressive | not used | no (not a civilization) |

In short, for a civilization without the aggressive trait:

| | Not stealthy | Stealthy |
|---|---|---|
| neither blue shift nor broadcast | threat at distance 59 or less | threat at distance 8 or less |
| exactly one of the two | always a threat | threat at distance 68 or less |
| both | always a threat | always a threat |

Over all generated signals, 80.28% of civilizations are threats, which is
24.084% of all signals.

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
archive answer and the same estimate.

`analyzer_verified` changes `modulation_family` and nothing else here. In
particular `technosignature` stays the turn's estimate, right or wrong. The
verified technosignature is in the analyzer's own block (`analyzer.md`), which is
not part of these values.

**A returning world changes nothing here.** The keys, their values and the eight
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
7. `Technosignature index (automated): {technosignature}`
8. `{operator_note}`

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
- What the player learned on an earlier visit is not on the signal: `analyzer_verified` is false again and the modulation is `unresolved` (R12, edge case 12).

## Numbers

Names in the first table are the prototype's. All others are proposed names for
numbers written inline. All of them belong in `scripts/sim/balance.gd`.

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
| `THREAT_SCORE_LIMIT` | 60 | `Civilization._determine_if_threat` |
| `ASSESSMENT_CIV_WEIGHTS` | elevated 0.45, moderate 0.35, elevated 0.2 | `assess_technosignature` |
| `ASSESSMENT_NON_CIV_WEIGHTS` | low 0.5, low 0.25, moderate 0.15, low 0.1 | `assess_technosignature` |
| `RANGE_ERROR_MAX` | 8 (rolled from −8 to 8) | `Civilization.get_signal_description` |
| `RANGE_HALF_WIDTH` | 5 | `Civilization.get_signal_description` |
| `RANGE_ESTIMATE_MIN` | 1 | `Civilization.get_signal_description` |
| `RANGE_ESTIMATE_MAX` | 120 | `Civilization.get_signal_description` |
| `CONFIDENCE_MODERATE_CHANCE` | 0.25 (high if the roll is above it) | `Civilization.get_signal_description` |

If the repeated estimate weights are added together, the constants hold the
merged values from R11.

R13 has no numbers of its own: it uses `RANGE_ERROR_MAX` and
`CONFIDENCE_MODERATE_CHANCE`. The constants of known worlds are in
`known_worlds.md`.

## Edge cases

1. **Score of exactly 60.** Not a threat (examples 1 and 4). Only a civilization at distance 60, without stealthy, blue shift or broadcast, gets there.
2. **Odd distances.** The half point counts: example 2 is a threat only if the division keeps it.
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
turn 5.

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
| T10 | R7 | Set the fields of each of the 14 worked examples | The table's answer for each; example 1 is exactly 60 and not a threat |
| T11 | R7 | Set fields: every distance 1 to 100, for each cell of the short table | The limits in that table (59, 8, 68, or always) |
| T12 | R7 | Take examples 1 and 2; set `threat_level` to 1 and 100, `is_powerful` to both, and add each of technologically advanced, hive mind, fragile | The answer does not change |
| T13 | R6, R7 | Statistical, over generated signals | Civilizations 0.3 of all; threats 0.8028 ± 0.025 of civilizations; no threat that is not a civilization |
| T14 | R8 | Same samples | Powerful 0.1 ± 0.01; some powerful signals are not civilizations |
| T15 | R9 | Statistical, 20,000 Hunters | Always threat, powerful, aggressive and advanced; `threat_level` 70 to 100 with both ends seen; civilizations 0.3; trait counts 2, 3, 4 in 0.73, 0.24, 0.03 ± 0.008 (last one only); no repeats |
| T16 | R10 | Set fields: two signals equal in phase, source and type but with different distance and traits; then change each of the three in turn | Same signature; then a different one each time |
| T17 | R11 | Statistical, 20,000 estimates of one set civilization | low 0.1485, moderate 0.2870, elevated 0.5645 |
| T18 | R11 | Statistical, 20,000 estimates of one set signal that is not a civilization | low 0.7105, moderate 0.2760, elevated 0.0135 ± 0.004 |
| T19 | R11 | Set `is_hunter`; set `is_event`; compare `rng.state` before and after | The two fixed texts exactly; `rng.state` unchanged |
| T20 | R11 | Set the turn's estimate to low, then put a Hunter on the scope as `hunters.md` describes for its first turn; then start the next turn | First "low", then "anomalous — priority track" |
| T21 | R12 | Set: blue shift, habitable planet, mathematical, distance 42, `range_error` 3, `confidence` moderate, not catalogued, not verified, estimate elevated | The seven values that make the example at the top of this spec, word for word, with `modulation_family` `unresolved`; `hunter_banner` empty |
| T22 | R12 | As T21, with each other phase, source and signal type, catalogued, confidence high, and `is_hunter` true; still not verified | The texts in R12, and the source names in R3; `modulation_family` is `unresolved` every time; the banner for the Hunter |
| T23 | R12 | Set `distance` and `range_error`: (50, 0), (3, 0), (1, −8), (100, 8), (118, 0) | 45–55; 1–8; 1–-2; 103–113; 113–120. The last distance is never generated and is set only to reach the clamp. |
| T24 | R4, R12 | Generate a signal and make its estimate, note `rng.state`, read the readout 100 times not verified, then 100 times verified | Within each hundred all the same; `rng.state` unchanged. This fails on the prototype's behaviour. |
| T25 | R12 | Read an uncatalogued, unverified signal, add its signature to the archive, read again | `catalogued` and `archive_status` change to the catalogued values; nothing else changes, and `modulation_family` is `unresolved` both times |
| T26 | Numbers | None needed | A test reads each constant and compares it with the table |
| T27 | R3, R12 | Not verified. Set a signal of each of the six types: the five of R3, and `REPEATING_ECHO`, which is never generated here and is set only to cover every type. Read each one catalogued and not, with each of the estimates low, moderate and elevated | `modulation_family` is exactly `unresolved`. Every value of the readout, turned into text and compared without regard to case, contains none of the six display names ("Repeating Echo" is the sixth) and none of the six ids. For the same archive answer and estimate, the six readouts are equal. |
| T28 | R3, R12 | Set a signal of each of the five types of R3; read it with `analyzer_verified` false, then true | Verified, `modulation_family` is that type's display name in R3; every other value is the same as before, and none contains a display name or id of a type |
| T29 | R12 | Set a Hunter of each of the five types; read it with `analyzer_verified` false, then true (set by hand; play cannot reach it), with the estimates low and `HUNTER` | `modulation_family` is `unresolved` every time, and no value contains a display name or id of a type |
| T30 | R2 | A generator with a fixed seed: 1,000 generated signals, 1,000 Hunters, each anomaly; then set the field to 3 on one signal | `known_world` 0 every time; `to_dict()` has the key, with 0 and then 3 |
| T31 | R13 | **What is kept.** W, any seed; then W with each other phase, each of the three modulations of a civilization, distance 1 and 100, `threat_level` 1 and 100, no traits | `threat_level`, `phase`, `source`, `signal_type`, `distance`, `traits` with their order, `is_civilization`, `is_threat` equal the record's; `known_world` 1; `is_hunter` and `is_event` false. The signature is the record's. |
| T32 | R13 | W, any seed; then change the new signal: distance 1, a trait added | It is another object than the record's signal, and so is its list of traits. The record is unchanged in every field. |
| T33 | R13 | **What is powerful.** W with `is_powerful` false and true, at each of the three stages, with and without the trait `TECHNOLOGICALLY_ADVANCED`; any seed | The table of R13, the same with and without the trait. The record's own `is_powerful` is unchanged. |
| T34 | R13 | **What is new, and in which order.** W, seeds 1 to 200. On a second generator with the same seed: `randi_range(-8, 8)`, then `randf()` | `range_error` is the first result; `confidence` is `HIGH` exactly when the second is above 0.25; `rng.state` equal on both. Both confidences, and at least 10 values of the range error, occur among the seeds. |
| T35 | R11, R13 | Statistical, 20,000 times W made anew with its estimate, from one generator | `range_error` each value 1/17 ± 0.01; confidence high 0.75; estimate low 0.1485, moderate 0.2870, elevated 0.5645 |
| T36 | R12, edge case 18 | A returning signal, and a new one equal to it but for `known_world` 0; catalogued and not, verified and not, with each of the estimates low, moderate and elevated; the world at each stage | The two readouts are equal every time. They have exactly the twelve keys of R12's table (`range_low`, `range_high` and `range_nominal` counted singly). No value contains `KW-`, `emerging`, `developing` or `advanced`. |
| T37 | Edge case 15 | No chance: a signal like W without traits, with (`range_error`, confidence) set to (3, high), (3, moderate) and (4, high); its spectrum for both attempts. Then the first again with `known_world` 1, powerful, and with a trait | The seeds for attempt 1 are 1696576, 1696578 and 1696580, one more for attempt 2; six different spectra. The last three changes leave the seed and the spectrum of (3, high) as they are. |

T27 is the test asked for by the first acceptance line of Stage 2 in
`hub/roadmap.md`: the readout names no modulation before it is verified, checked
for every modulation.

**Existing tests that change,** all because of the new field:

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

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should the range error and confidence be rolled once per signal?** Default: yes. Re-rolling lets the player see the errors average out by causing redraws, and would make redrawing the screen use the rules' random numbers.
2. **Should a Hunter's first turn show the replaced signal's estimate (R11)?** Default: yes, as in the prototype, although it looks unintended. The banner still marks the Hunter.
3. **Should the range at distances 1 to 3 be allowed to read backwards, such as "1–-2 ly"?** Default: yes, as in the prototype. Holding the high end at 1 or more would fix it.
4. **Should the readout give the exact distance as "nominal"?** Default: yes, as in the prototype, although it makes the estimated range beside it pointless.
5. **`threat_level` is generated but nothing reads it.** Default: keep the field, so the generated signal matches the prototype's.
6. **Should the archive status be allowed to hint at the modulation?** A signature includes the modulation (R10), so "Catalogued" tells a player who kept notes that it is one met before with this phase and origin. Default: yes, unchanged; it names nothing, and the interface has no list of signatures.
7. **Should the automated index be more certain for a returning world?** The screen says that it is a known world, so the player knows that it is a civilization, and an index of "low" is plainly wrong. Default: no. The roadmap says that the estimate is rolled anew, and the index is advisory.
8. **Should a returning world show the same spectrum and trace as before?** Default: no; both follow from the new reading (edge case 15). A player who noted the modulation knows the answer anyway.
