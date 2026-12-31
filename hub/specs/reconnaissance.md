# Reconnaissance and the intel readout

The Stealth Probe and the Quantum Spy: actions that gather intelligence and
nothing else, and the intel blocks they add below the base readout.

The authority is `hub/decisions.md`, section "Reconnaissance and the intel
readout" ("the decision" below). It replaces the prototype's behaviour, in which
a successful probe or spy counts as a kill. `reference/darkforest.py` is used
only for the cost formula, the effectiveness of both weapons, and wording.

The Stealth Probe's cost and silence follow the owner's change of 2026-12-26 for
Stage 2b: its base cost is 30, half the prototype's, and it never raises
detection (the decision, bullet 8).

The Quantum Spy's cost, silence and suppression follow the owner's change of
2026-12-26 for Stage 4b: its base cost is 51, half the prototype's 102; it never
raises detection; and a target it has succeeded against is suppressed, so that a
strike on it adds no detection (the decision, bullets 3 to 5). Since Stage 7b such a
strike also pays nothing for the traces of earlier strikes and leaves none
(`hub/decisions.md`, "Rules for sectors"). Since Stage 8b it is also not seen when it hits a
harmless civilization, and so adds no latent threat (`hub/decisions.md`, "A strike that is seen").

What each weapon reveals follows the owner's change of 2026-12-26: the probe
tells the threat profile, the spy the threat profile and the traits. The
modulation and the technosignature are for the frequency analyzer to tell
(`hub/decisions.md`, "The scope and the frequency analyzer").

Owned by other specs, and only referred to here:

- `weapons.md`: the formulas for cost and effectiveness, with the effect of upgrades; strikes, what a strike adds to detection, the traces it leaves in its sector (its R17), when a hit on a harmless civilization is seen and adds a latent threat (its R9), how suppression stops all three, and the failed-strike choice.
- `signals.md`: a signal's fields, display names, and the base readout.
- `analyzer.md`: the frequency analyzer, its state, its answers, and its verified block in the readout.
- `archive.md`: signatures, the archive, and taking no action after reconnaissance.
- `hunters.md`: when a Hunter appears, how long it stays, how it ends.
- `anomalies.md`: ghost signal, spy probe, tomb world. (The "spy probe" there is an anomaly and has nothing to do with the two weapons here.)
- `turn_and_endings.md`: what the next turn does, and the ending checks.

## What the player sees and does

Two of the action buttons are **Stealth Probe** and **Quantum Spy**. Each costs
resources, may fail, and can be used once on a signal. Neither ends the turn:
the same signal stays on the scope, and the player can use the other one,
strike, or do nothing. Both are silent: neither ever raises detection, whether it
succeeds or fails. The Stealth Probe is the cheaper one. The Quantum Spy costs
more, tells more, and suppresses the target: until the next signal arrives, a
strike that hits it adds no detection and leaves no trace in its sector, and if the
target is a harmless civilization, the strike is not seen and adds no latent threat.

A success adds a block below the base readout. After a Stealth Probe:

```
── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators
Observed traits: unknown — Quantum Spy recommended
```

After a Quantum Spy on the same signal as well:

```
── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators

── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection
```

Neither weapon names the signal's origin, its modulation or whether there is a
technosignature. The base readout shows the origin already; the other two are
what the frequency analyzer is for.

A failure adds a line to the log and nothing to the readout, and that weapon
cannot be used on this signal again. The blocks, and the suppression, disappear
when the next signal arrives.

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below).
- Rules return plain values, never markup.
- "The signal" is the one on the scope (`current_civ` in the prototype).
- "The weapon" is the Stealth Probe or the Quantum Spy, whichever is being used. In log lines `{weapon}` is its log name: `Stealth probe` or `Quantum spy device` (source: enum `WeaponType`).
- "Threat" and "civilization" are the signal's true `is_threat` and `is_civilization` (`signals.md`).

### R2. Intelligence and nothing else

(Source: the decision, bullets 1 and 5.)

Reconnaissance never changes any of these, whatever the target and the result:

- detection
- threats remaining
- the count of confirmed strikes
- internal stability and universe stability
- the traces of earlier strikes, `sector_traces` (`weapons.md` R17)
- the research in progress and its progress, the research queue and the owned upgrades
- decoys, the active Hunter and its countdown
- the signal itself, or which signal is on the scope
- the analyzer's state: `analyzer_attempts_left` and `analyzer_verified` (`analyzer.md`)

It grants no salvage. The only things a use can change are: resources (the cost),
the archive, the use and intel records of R3, and the log. What a successful
Quantum Spy does to a later strike (R13) follows from those records.

### R3. What is kept for each signal

(Source: the decision, bullets 2 and 10.)

For each of the two weapons, the game in progress keeps one of three states:

| Suggested id | Meaning |
|---|---|
| `UNUSED` | not used on this signal |
| `FAILED` | used, nothing learned |
| `SUCCEEDED` | used, its intel is in the readout |

Both start as `UNUSED`. The two are independent: using one does not limit the
other, and they may be used in either order. Both are independent of the
analyzer too: an answer on it, right or wrong, changes neither state.

Nothing else is kept. Whether the signal is suppressed is worked out from the
spy's state and the signal (R13).

### R4. Refusals

(Source: the decision, bullets 2 and 14; `use_weapon` for the game-over, pending,
resources and effectiveness checks and their words; `_update_ui`, which hides the
weapon buttons during an anomaly.)

Check in this order. The first that holds refuses the use.

| # | Refused when | Log line |
|---|---|---|
| 1 | the game is over, or there is no signal | none |
| 2 | a failed-strike choice is pending | none |
| 3 | an anomaly is on the scope, or an anomaly's choice is waiting to be made | none |
| 4 | the weapon's state is not `UNUSED` | `{weapon} has already been used on this signal.` (new wording) |
| 5 | resources are less than the cost | `Not enough resources for {weapon}.` |
| 6 | effectiveness is 0 | `{weapon} is ineffective against this target's traits.` |

A refused use costs nothing, makes no roll, catalogues nothing, changes no
detection, and leaves the weapon's state as it was, so it is not the one use.
Apart from the log line in the table, nothing happens at all.

Resources exactly equal to the cost are enough.

The rules also let a caller ask whether a use would be refused, and why, without
attempting it and without logging. The interface uses this for its buttons.

### R5. One use, in order

(Source: the decision, bullets 2, 3, 5, 8, 11 and 13; `use_weapon` for the order.)

For a signal that is not a Hunter. A Hunter follows R8 instead.

1. **Refusals** (R4). If refused, stop.
2. **Pay.** Subtract the cost (`weapons.md`) from resources.
3. **Mark the use.** The weapon is no longer `UNUSED`, whatever follows.
4. **Catalogue** the signal's signature (`archive.md`).
5. **Hit roll:** `rng.randi_range(1, 100)`. It is a success if the result is less than or equal to the effectiveness.
6. **On success:** set the state to `SUCCEEDED` and write the log lines of R9. After a Quantum Spy the signal is now suppressed, unless it is a hive mind (R13).
7. **On failure:** set the state to `FAILED` and write the failure line of R9.
8. **Stop.** Do not start the next turn (R6) and do not check for an ending (R7).

There is no failed-strike choice after a failure. Nothing becomes pending, and
every other action stays available at once.

**The draws of one use, complete:**

| Weapon | Powerful signal | Any other signal |
|---|---|---|
| Stealth Probe | `randi_range(1, 100)` | `randi_range(1, 100)` |
| Quantum Spy | `randi_range(1, 100)` | `randi_range(1, 100)` |

So each weapon always makes exactly one draw, its hit roll.

**Detection after either weapon** never changes:

| Result | Signal is a threat | Signal is not a threat |
|---|---|---|
| Success | 0 | 0 |
| Failure | 0 | 0 |

This holds for a powerful target too, and whatever upgrades are owned. It
differs from `reference/`, where both weapons raise detection as any weapon does:
by a rolled increase on success, and by 20 on a failure against a threat (the
decision, bullets 3, 5 and 8).

### R6. The turn does not advance

(Source: the decision, bullet 2.)

After a use, successful or not, the same signal is on the scope and the turn
number is the same. Nothing that belongs to a new turn happens: no income, no
research progress, no Hunter countdown, no Hunter arrival, no stability decay,
no detection from low stability, no new technosignature estimate.

The player may then use the other weapon, strike, take no action, answer on the
analyzer, queue research or use internal security, each by its own spec's rules. What taking no
action costs after reconnaissance is in `archive.md` (R9): for a threat, a probe or a spy still
takes away the second roll, since it catalogues the signature. For a harmless civilization or
a natural source there is no roll to take away, with or without reconnaissance.

### R7. No ending check

(Source: the decision, bullet 5; `use_weapon`, whose success branch calls no
ending check.)

Reconnaissance never ends the game. It makes no ending check, and it changes
nothing that an ending depends on. In particular neither weapon can take
detection to 100, as the Quantum Spy could before Stage 4b.

If detection is already at 100 when a weapon is used, the use goes on as at any
other level. In play this does not come up: the start of a turn ends the game at
100, and the only action that can bring detection to 100 and leave the same
signal waiting is a missed strike, after which both weapons are refused (R4,
check 2). A test sets it directly.

### R8. Against a Hunter

(Source: the decision, bullet 14; `archive.md` R4 for the archive.)

When the signal is a Hunter:

1. **Refusals** (R4), unchanged.
2. **Pay** the cost.
3. **Set the state to `FAILED`.** No intel is ever recorded for a Hunter.
4. **Catalogue** the Hunter's signature.
5. **Log** `{weapon} returned nothing from the Hunter.` (new wording)
6. **Stop.** The turn does not advance.

No roll is made by either weapon. Detection does not change. No decoy is used up,
and the Hunter and its countdown are untouched. The Hunter is not suppressed, so
a strike on it raises detection as always (R13).

The limit of one use per signal is reset on the Hunter's next turn, because R11
resets it at the start of every turn. The player can then pay again, for nothing
again.

### R9. Log lines

(Source: the decision, bullet 10, for what is told; `_log_weapon_intel` for the
words `Intel confirm:`, `Threat profile:` and `Observed traits:`.)

On success, in this order:

| # | Line | Stealth Probe | Quantum Spy |
|---|---|---|---|
| 1 | `Intel confirm: Threat profile: {threat profile}` | yes | yes |
| 2 | `Observed traits: {traits}` | no | yes, always |

`{traits}` and `{threat profile}` are worded as in R10, so a target without
traits gives `Observed traits: none observed`.

The lines are the same for a civilization and for a natural source. Neither
their number nor their wording depends on the origin, the modulation or the
technosignature. For the examples of R10:

| Target | Stealth Probe | Quantum Spy |
|---|---|---|
| Hostile | `Intel confirm: Threat profile: HOSTILE indicators` | the same line, then `Observed traits: Naturally Stealthy, Aggressive` |
| Harmless | `Intel confirm: Threat profile: no hostile indicators` | the same line, then `Observed traits: none observed` |
| Natural | `Intel confirm: Threat profile: no hostile indicators` | the same line, then `Observed traits: Aggressive` |

On failure, for either weapon and any target except a Hunter:

`Failure! {weapon} returned no usable intelligence.` (new wording)

The line is the same whether or not the target is a threat. Suppression has no
line in the log; the spy's block tells it (R10). Every line belongs to the
current turn. The log is a history: these lines stay in it after the intel is
cleared.

The prototype's strike lines ("Strike confirmed technosignature. …", "Action
completed. …", "… did not neutralize the signal.", "Command demands a decision:
…") are never logged for reconnaissance. Nor are its two intel lines about the
technosignature ("Intel confirm: Technosignature verified — artificial origin."
and "Intel sweep: No technosignature — likely natural source.").

The prototype's look, for the interface only: success lines cyan, with "Intel
confirm:" bold; the refusals red. For the new lines: failure red with "Failure!"
bold; the already-used and Hunter lines red and gray.

### R10. The intel blocks

(Source: the decision, bullets 4 and 10; labels and values from `_format_signal_readout`
and `_build_decipher_intel` unless marked new.)

The blocks come below the base readout, which is unchanged except that its
archive status is looked up again and now says the signature is catalogued
(`signals.md` R12). If the analyzer has verified the signal, its verified block
(`analyzer.md`) comes after the base readout and before the blocks of this spec.
Its presence changes nothing in them, and they change nothing in it.

Working the blocks out uses no chance and changes nothing.

**When each part is shown**

- The Stealth Probe block is shown when the probe's state is `SUCCEEDED`.
- The Quantum Spy block is shown when the spy's state is `SUCCEEDED`.
- The probe block ends with the suggestion line only when the spy's state is `UNUSED`.
- The Quantum Spy block ends with the suppression line only when the signal is suppressed (R13). As the block needs a successful spy, that is always, except for a hive mind.
- With both blocks, the probe's is first, whichever was used first.

Before a successful Quantum Spy the readout says nothing about suppression: not
while the spy is unused, not after it has failed, and not in the probe's block.

| Probe | Spy `UNUSED` | Spy `FAILED` | Spy `SUCCEEDED` |
|---|---|---|---|
| `UNUSED` | nothing | nothing | spy block |
| `FAILED` | nothing | nothing | spy block |
| `SUCCEEDED` | probe block with suggestion | probe block without suggestion | probe block without suggestion, then spy block |

**Plain values**

The rules return two sets of values, each empty when its block is not shown.
A block has exactly these keys and no others:

| Key | Value | In probe block | In spy block |
|---|---|---|---|
| `heading` | text, below | yes | yes |
| `is_threat` | bool, for the interface's colour | yes | yes |
| `threat_profile` | text, below | yes | yes |
| `suggestion` | text, below, or `""` | yes | **no** |
| `traits` | text, below | **no** | yes |
| `suppression` | text, below, or `""` | **no** | yes |

The probe's values must not contain the traits in any form, so that the
interface cannot show them by mistake. Neither block's values contain the origin,
the modulation, whether the target is a civilization, or the technosignature, in
any form.

**Lines, in order**

| # | Line | Block | Wording from |
|---|---|---|---|
| 1 | `── STEALTH PROBE INTEL ──` or `── QUANTUM SPY INTEL ──` | both | new, on the pattern of `── DECIPHERED INTELLIGENCE ──` |
| 2 | `Threat profile: {threat_profile}` | both | prototype |
| 3 | `Observed traits: {suggestion}` | probe, only while the spy is `UNUSED` | new; the label is the prototype's |
| 4 | `Observed traits: {traits}` | spy | prototype |
| 5 | `Tech suppression: {suppression}` | spy, only while `suppression` is not `""` | new |

| Value | When | Text |
|---|---|---|
| `threat_profile` | a threat | HOSTILE indicators |
| `threat_profile` | not a threat | no hostile indicators |
| `traits` | has traits | their display names in the order the signal holds them, joined by `, ` |
| `traits` | has none | none observed |
| `suggestion` | the spy is `UNUSED`; otherwise `""` | unknown — Quantum Spy recommended |
| `suppression` | the signal is suppressed (R13); otherwise `""` | target suppressed — strikes on this signal add no detection |

The probe block always has line 2, and the spy block always has lines 2 and 4,
also when the target is not a civilization (Open question 1). Line 5 is the last
of the spy block, and is there for every target that is not a hive mind.

There is one empty line between the base readout and the first block, and one
between two blocks. "—" is an em dash (U+2014); the headings have two box
drawing lines "─" (U+2500) at each end.

The prototype's look, for the interface only: heading bold `#88ffcc`; labels
bold; threat profile red when hostile and `#8c8` when not.

**Exact text for three targets, and a hive mind**

| Example | Phase | Origin | Modulation | Distance | Powerful | Traits | Is |
|---|---|---|---|---|---|---|---|
| Hostile | blue shift | habitable planet | complex | 50 | no | Naturally Stealthy, Aggressive | a civilization and a threat |
| Harmless | red shift | habitable planet | mathematical | 75 | no | none | a civilization, not a threat (score 40 + 12.5 = 52.5, not above the limit of 85, `signals.md` R7) |
| Natural | neutral | gas giant | simple | 50 | no | Aggressive | neither |
| Hive | blue shift | habitable planet | complex | 50 | no | Hive Mind | a civilization and a threat (`is_threat` set directly) |

The nine combinations of states give five different results. "Not `SUCCEEDED`"
means `UNUSED` or `FAILED`. The texts below are the whole of what this spec adds.
Hive is shown only where it differs, which is in the spy's block.

*Neither `SUCCEEDED`* (four combinations): no block and no extra line, for all
three.

*Probe `SUCCEEDED`, spy `UNUSED`.* Hostile:

```
── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators
Observed traits: unknown — Quantum Spy recommended
```

Harmless:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators
Observed traits: unknown — Quantum Spy recommended
```

Natural:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators
Observed traits: unknown — Quantum Spy recommended
```

*Probe `SUCCEEDED`, spy `FAILED`.* Hostile:

```
── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators
```

Harmless:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators
```

Natural:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators
```

*Spy `SUCCEEDED`, probe not `SUCCEEDED`* (two combinations). Hostile:

```
── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection
```

Harmless:

```
── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: none observed
Tech suppression: target suppressed — strikes on this signal add no detection
```

Natural:

```
── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection
```

*Both `SUCCEEDED`.* Hostile:

```
── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators

── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection
```

Harmless:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators

── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: none observed
Tech suppression: target suppressed — strikes on this signal add no detection
```

Natural:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators

── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection
```

The probe's block for Harmless and for Natural is the same, as it should be: the
probe does not tell a harmless civilization from a natural source.

*A hive mind.* Hive, spy `SUCCEEDED`, which needs an effectiveness upgrade (R12),
and probe not `SUCCEEDED`. The suppression line is missing, and nothing takes its
place:

```
── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Hive Mind
```

*With the analyzer.* Hostile, verified by a right answer, both `SUCCEEDED`. The
first block is `analyzer.md`'s and is shown here only for its place:

```
── DECIPHERED INTELLIGENCE ──
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin

── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators

── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
Tech suppression: target suppressed — strikes on this signal add no detection
```

### R11. When intel and uses are cleared

(Source: the decision, bullets 2, 4, 10 and 12. `next_turn` clears the prototype's
analyzer intel at the same point.)

Both states go back to `UNUSED`, which also removes both blocks and ends
suppression (R13):

- at the start of every turn, whatever brought it: a strike, taking no action, a failed-strike choice, an anomaly's choice, or the emergency teleport; and whatever is then on the scope, including a Hunter that was already there
- on New Game

Nothing else clears them. They stay through the other weapon's use, a refused
action, queueing research, internal security, an answer on the analyzer, right or
wrong, and a failed strike while its choice is pending. So does suppression.

Once the game is over no turn starts, so the last signal's intel stays until New
Game.

### R12. The Quantum Spy and a hive mind

(Source: `Civilization.get_weapon_cost`, `_compute_weapon_cost`; the decision,
bullet 3; `hub/roadmap.md`, Stage 4b, for suppression.)

A `HIVE_MIND` signal gives the Quantum Spy a base effectiveness of 0, so without
upgrades the spy is refused by R4, check 6, at no cost. This spec adds no special
case: it refuses when the effectiveness from `weapons.md` is 0 and not
otherwise. `weapons.md` says what an effectiveness upgrade does to that 0: with
Advanced the spy has 10, with Singularity as well 30, and it is accepted.

A spy accepted in this way follows R5. If it succeeds its intel is logged and
shown as for any target, but **the hive mind is not suppressed**: a strike on it
adds detection, pays for traces and leaves one, and can be seen if the hive mind is harmless,
all as if there had been no spy, and its block has no suppression line
(R10, R13; Open question 12).

The Stealth Probe is not affected by `HIVE_MIND`. Its effectiveness is never 0:
the lowest, against a powerful and technologically advanced target, is
60 − 30 − 20 = 10.

### R13. Suppression

(Source: the decision, bullets 3 and 4; `hub/roadmap.md`, Stage 4b. The prototype
has no such rule: it only promises "tech suppression" in the spy's description.)

The signal on the scope is **suppressed** when all of these hold:

1. the Quantum Spy's state is `SUCCEEDED`
2. the signal is not a Hunter
3. the signal does not have `HIVE_MIND`

It does not matter whether the signal is a threat, a civilization or powerful,
nor which upgrades are owned. A failed spy suppresses nothing, and the Stealth
Probe never does. An anomaly is never suppressed, as it cannot be spied on.

Suppression is worked out from the spy's state and the signal whenever it is
needed. No field is kept for it. Working it out makes no draw, logs nothing and
changes nothing. The rules let a caller ask for it, and the strike rules and the
spy's block use that one answer.

**When it starts and ends.** It starts as soon as the spy has succeeded (R5, step
6), so a strike on the same turn has the benefit. It ends where the states are
cleared (R11): at the start of the next turn, however that comes, and on New
Game. It lasts through everything that R11 says leaves the states alone. So after
a missed strike the emergency collapse still meets a suppressed target.

**What it does.** A strike on a suppressed signal makes no detection draw, and if
it hits it adds no detection. That holds for the Relativistic Strike, the
Dimensional Collapse and the emergency collapse, against a powerful target or
any other. The rule is in `weapons.md` R6 and R8.

A strike that hits a suppressed signal also pays no trace detection and leaves no trace in
its sector. Live traces from earlier strikes stay as they are: they fade when they would
have, and the next hit there on a signal that is not suppressed pays for them. The rule
is in `weapons.md` R17. (`hub/decisions.md`, "Rules for sectors"; not in the prototype.)

**A strike that hits a suppressed harmless civilization is not seen.** Without suppression such a
hit makes one roll that may add a latent threat. On a suppressed target the roll is not made,
so nothing is added and nothing is drawn in its place. That holds for all three strikes. For a threat,
a natural source or a Hunter there is no such roll in any case. The rule is in `weapons.md` R9.
(`hub/decisions.md`, "A strike that is seen"; new in Stage 8b, not in the prototype.)

**What it does not do.** It changes none of these:

- a strike's cost or its chance to hit
- salvage
- the 20 for a first miss against a threat
- the choice after a miss, or the 12 of Wait It Out and its chances of a new threat
- the 25 of an emergency collapse that misses
- a Dimensional Collapse's damage to the universe

### How the decision maps to this spec

| Decision bullet | Rules | Tests |
|---|---|---|
| 1. Gather intelligence and nothing else | R2 | T1, T2, T3, T30 |
| 2. Does not end the turn; each once on a signal | R3, R4, R6 | T1, T4, T5, T6, T32 |
| 3. The Quantum Spy: base cost 51, silent, suppresses; its roll unchanged; a hive mind immune | R5, R12, R13 | T2, T5, T8, T10, T17, T22, T26, T38 to T42 |
| 4. Suppression: a strike that hits adds no detection, until the next signal, and nothing else changes. Since Stage 7b it also pays for no trace and leaves none ("Rules for sectors"), and since Stage 8b it is not seen ("A strike that is seen") | R10, R11, R13 | T42 to T45; `weapons.md` T70 to T78, T99, T103 and T107 for the traces, and T121 for not being seen |
| 5. Neither weapon ever raises detection | R2, R5, R7 | T3, T9, T15, T24, T26, T34 to T36, T38 to T40 |
| 6. Why the spy (the reasons for bullets 3 and 4) | none | none |
| 7. Each source answers one question | R9, R10 | T12, T29. See Open question 13. |
| 8. The Stealth Probe is cheap and silent: base cost 30, no detection, effectiveness unchanged | R5, R7 | T2, T5, T7, T8, T9, T10, T15, T24, T34, T35, T36, T37 |
| 9. Why (the reasons for bullet 8) | none | none |
| 10. Success adds intel to the readout: the probe the threat profile, the spy the threat profile and the traits, neither the origin, the modulation or the technosignature; the probe alone suggests the spy | R9, R10 | T11, T12, T13, T14, T27, T29, T31 |
| 11. Failure: nothing learned, use gone, no detection, no choice | R5, R9 | T15, T16, T35, T39 |
| 12. Cleared when the next signal arrives | R11 | T18, T19, T43 |
| 13. Signatures are catalogued | R5, R8 | T20, T22 |
| 14. Anomalies cannot be targeted; a Hunter only costs | R4, R8 | T21, T22, T23, T45 |

(Bullets are counted in the order they stand in `hub/decisions.md`.)

The acceptance line of Stage 2 in `hub/roadmap.md` on the two weapons:

| Part | Tests |
|---|---|
| A successful probe adds the threat profile | T11, T12, T14 |
| A successful spy adds the threat profile and the traits | T11, T14 |
| Neither adds the origin, the modulation or the technosignature | T29 |
| Costs, odds, detection and the once-per-signal rule are unchanged | T4, T8, T26 for the odds and the once-per-signal rule, which still hold. Stage 2b has since changed the probe's cost and detection, and Stage 4b the spy's. |

The acceptance lines of Stage 2b that concern these rules:

| Part | Tests |
|---|---|
| The probe's base cost is 30; its cost grows with distance and falls with Logistics | T2, T5, T7; `weapons.md` T4 and T55 |
| A probe never changes detection, with or without upgrades: on a success, on a failure against a threat, against a powerful target | T34; T35; T36 |
| A probe makes one random draw, for its hit | T37 |
| The Quantum Spy's cost, odds and detection are unchanged, on success and on failure | Replaced by Stage 4b for the cost and the detection. The odds still hold: T8, T26. |
| Cloaked and Phantom keep their effectiveness bonuses | `weapons.md` T7 |

The acceptance lines of Stage 4b that concern the rules or the spy's block:

| Line | Tests |
|---|---|
| The spy's base cost is 51; its cost grows with distance and falls with Logistics as before | T2, T5, T32; `weapons.md` T4 and T55 |
| A spy never changes detection, with or without upgrades: on a success; on a failure against a threat; against a powerful target | T38; T39; T40 |
| A spy makes one random draw, for its hit | T41; `weapons.md` T68 |
| After a successful spy the signal is suppressed until the next signal arrives | T42, T43, T44; `weapons.md` T76 |
| A strike that succeeds against a suppressed target adds no detection and makes no detection draw, whichever strike it is, powerful target or not | `weapons.md` T70, T71 |
| Suppression changes nothing else: cost, chance to hit, a failed strike, the choice, damage to the universe | `weapons.md` T74, T75. Stage 7b adds the traces and Stage 8b being seen, both below. |
| A failed spy suppresses nothing | T42; `weapons.md` T73 |
| A hive mind is immune to the spy and cannot be suppressed | T17, T42; `weapons.md` T9, T15, T77 |
| The spy's block has the suppression line; nothing of the kind before a successful spy | T11, T12, T42 |
| Advanced and Singularity keep their effectiveness bonuses | `weapons.md` T7, T9. Their tooltips are in `research_and_upgrades.md`. |
| Both blocks of the balance check are unchanged | Not a test of this spec: compare the output of the balance check before and after. Neither policy spies. |
| The Stealth Probe is unchanged | T34 to T37 and every other test of the probe, with the same numbers as before |

The acceptance line of Stage 7b that concerns suppression:

| Line | Tests |
|---|---|
| A strike that succeeds against a suppressed target pays no trace detection and leaves no trace | `weapons.md` T99, T103, T107 and T114; that a use of either weapon touches no trace: T3 and `weapons.md` T106 |

The acceptance line of Stage 8b that concerns suppression:

| Line | Tests |
|---|---|
| A strike on a suppressed target is not seen: no roll and no threat | `weapons.md` T121; T122 for a failed spy and for a hive mind |

## Numbers

All of these belong in `scripts/sim/balance.gd`.

| Proposed name | Value | Source |
|---|---|---|
| `RECON_USES_PER_SIGNAL` | 1, for each weapon. May instead be built into the three states of R3. | the decision |
| `HIT_ROLL_MIN`, `HIT_ROLL_MAX` | 1, 100. Shared with strikes. | `use_weapon` |

No number for detection is left in this spec. The 20 for a failure against a
threat (`FAILURE_THREAT_DETECTION` in `weapons.md`) and the maximum of 100 now
serve other rules only.

Owned by `weapons.md`, repeated here only so the tests can be followed. Do not
define them twice.

| What | Stealth Probe | Quantum Spy | Source |
|---|---|---|---|
| Base cost | 30 | 51 | the decision, bullet 8 for the probe and bullet 3 for the spy |
| Cost without upgrades | 30 × (1 + distance / 50) | 51 × (1 + distance / 50) | `Civilization.get_weapon_cost` |
| Base effectiveness | 60 | 80 | `Civilization.get_weapon_cost` |
| Powerful / Technologically Advanced / Fragile | −30 / −20 / +25 | −30 / −20 / +25 | `Civilization.get_weapon_cost` |
| Hive Mind | no effect | effectiveness 0 | `Civilization.get_weapon_cost` |

At distance 50 the costs are 60 and 102; at 75, 75 and 127.5. At distance 1 and 100
the probe costs 30.6 and 90, and the spy 52.02 and 153. With its Logistics the
probe costs 25.092, 49.2 and 73.8 at distance 1, 50 and 100. With its own the spy
costs 42.6564, 83.64, 104.55 and 125.46 at distance 1, 50, 75 and 100.

Names and descriptions. The Quantum Spy's description is the prototype's two lines
(`Technology.WEAPON_DESCRIPTIONS`), the first of which is now true, and a third
that is new. The Stealth Probe's is new, because the prototype's promises a
detection risk that no longer exists. A "/" marks a line break.

| | Stealth Probe | Quantum Spy |
|---|---|---|
| Button (`create_operations_panel`) | Stealth Probe | Quantum Spy |
| Log name (`WeaponType`) | Stealth probe | Quantum spy device |
| Description | Immediate reconnaissance. Does not raise detection. | Deploy entangled particles for intelligence and tech suppression. / Ineffective against hive-mind targets. / Does not raise detection. |

New wording, all of it:

| Where | Text |
|---|---|
| Refusal | {weapon} has already been used on this signal. |
| Failure | Failure! {weapon} returned no usable intelligence. |
| Hunter | {weapon} returned nothing from the Hunter. |
| Headings | ── STEALTH PROBE INTEL ── and ── QUANTUM SPY INTEL ── |
| Suggestion | unknown — Quantum Spy recommended |
| Success, first line (the prototype's words in a new order) | Intel confirm: Threat profile: {threat profile} |
| The Stealth Probe's description | Immediate reconnaissance. Does not raise detection. |
| The third line of the Quantum Spy's description | Does not raise detection. |
| The last line of the Quantum Spy's block | Tech suppression: target suppressed — strikes on this signal add no detection |

## Edge cases

1. **Resources exactly equal to the cost.** Allowed; resources become 0, which is not an ending (`turn_and_endings.md`).
2. **Several refusals at once.** Only the first in R4's order is logged. A used spy that is also unaffordable says it has been used; an unaffordable spy against a hive mind says there are not enough resources.
3. **A hit roll equal to the effectiveness** is a success. One more is a failure.
4. **Detection near the limit.** Both weapons leave 95 at 95, whatever the result and the target, and 100 at 100.
5. **Detection at 100 and the last threat.** Reconnaissance no longer brings this about (R7). A missed strike still can, and the ending checks look at threats before detection (`_check_game_over`), so an emergency collapse that destroys the last threat wins the game (`weapons.md`, edge case 5). A Quantum Spy before the strike does not prevent it: the 20 for the miss is added to a suppressed target too.
6. **A failure tells the player nothing at all.** The detection meter stands still for every target and every result, and the log line is always the same. Before Stage 4b a failed Quantum Spy gave a threat away by a rise of 20, and a successful one a powerful target by a rise of 30. Neither happens now (Open questions 7 and 13).
7. **Upgrades that change between two uses on one signal.** This can happen in play: a right answer on the analyzer takes a turn off the project in progress, and if that was its last turn the upgrade is owned at once, in the middle of the turn (`research_and_upgrades.md`). Each use reads the upgrades owned at that moment, for its cost and its effectiveness. So a spy used after the answer can cost less than it would have before it, and one that was refused as ineffective against a hive mind can be accepted. A use already made is not worked out again and nothing is paid back (T5, T32).
8. **Upgrade tooltips that promise "sharper intel", "improved survey intel", "deep recon intel" or "elite suppression"** change nothing beyond effectiveness. No upgrade of either weapon has an effect on detection, as there is none to reduce, and none makes suppression stronger or longer. The blocks are the same whatever is owned.
9. **A natural source with traits.** Traits are given to every signal, so a gas giant can be Aggressive. The spy shows the trait and "no hostile indicators". Both are true (`signals.md` R7). An Aggressive civilization is always a threat, so a player who knows that rule can conclude that this source is natural. Kept (Open question 10).
10. **The suggestion does not look at whether the spy would work.** It is shown even if the spy is unaffordable, or ineffective because the target is a hive mind.
11. **After a failed strike** both weapons are refused until the choice is made, even if unused. Intel gained earlier stays in the readout.
12. **A Hunter that arrives on the same turn as an anomaly.** The Hunter is on the scope but the anomaly's choice is waiting, so both weapons are refused by check 3, as taking no action is (`archive.md`, edge case 9).
13. **A Hunter that is a hive mind.** The Quantum Spy is refused by check 6 and costs nothing. The Stealth Probe is accepted and does nothing.
14. **A Hunter that replaces a signal** does so at the start of a turn, after R11, so no intel from another signal can appear on it.
15. **A signature already in the archive** can still be probed and spied on; catalogued or not makes no difference to these rules.
16. **"HOSTILE indicators" implies a civilization**, since only a civilization can be a threat (`signals.md` R7). The player may conclude it; no value, block or log line says it. "No hostile indicators" alone, which is all the probe gives, leaves it open (Open question 10).
17. **A wrong answer on the analyzer after a Quantum Spy.** The spy leaves detection where it was, so the answer ends the game only if its own rise takes detection to 100 (`turn_and_endings.md` R6). The intel gained stays on the screen (R11). Before Stage 4b the spy itself could take detection to 100 first.
18. **A strike that misses a suppressed target.** The choice follows and detection rises by 20 if the target is a threat, as without a spy. The target stays suppressed while the choice is pending, so an emergency collapse that hits adds no detection, also not for traces, leaves none, and is not seen.
19. **A suppressed natural source or harmless civilization.** Suppression works on them as on a threat, and the line is shown. A powerful gas giant that is struck after a successful spy adds nothing instead of 30, pays for no trace and leaves none. A harmless civilization that is struck after one cannot add a latent threat either (R13). The block says nothing of this, since its words are the same for every target.
20. **A Hunter on the scope when a spy had succeeded on the signal before.** A Hunter arrives at the start of a turn, after R11, so the state is `UNUSED` again. Even if a test sets it to `SUCCEEDED`, a Hunter is not suppressed (R13).
21. **An upgrade that lets the spy succeed against a hive mind** gives its intel and no suppression (R12). The player sees this from the missing line.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
put a signal on the scope with every field set directly; set resources,
detection, threats remaining and the pending failed-strike choice; set the owned
upgrades, the research in progress and its progress; set the analyzer's state and
submit an answer on it (`analyzer.md`); set a Hunter active; and read all state,
the log lines with their turn numbers, and the readout's values. No scene is
needed.

**Fixing the rolls.** Search for a seed, as in `archive.md`. The helper here also
handles the hit roll. Each entry is `[kind, lowest, highest]`, both ends included.
The two weapons only need the kind `hit`; the other, a `randf()`, is for tests
that go on to a strike:

```gdscript
func seed_for(draws: Array) -> int:
	var probe := RandomNumberGenerator.new()
	for candidate in range(1, 1000000):
		probe.seed = candidate
		var fits := true
		for d in draws:
			var value := 0.0
			if d[0] == "hit":
				value = probe.randi_range(1, 100)
			else:
				value = probe.randf()
			if value < d[1] or value > d[2]:
				fits = false
				break
		if fits:
			return candidate
	return -1
```

Set up the state first, then set `rng.seed` just before the use. A test fails if
the helper returns -1.

The recipes, for either weapon and any signal, powerful or not:

| Name | Draws | Result |
|---|---|---|
| HIT | hit 1–10 | success |
| MISS | hit 86–100 | failure |

The hit ranges are right for any target without `FRAGILE` and with no upgrades
owned. For the Stealth Probe they are also right with Cloaked and Phantom, which
bring it to 83 at most on such a target. For the Quantum Spy, HIT is right with
any upgrades. MISS is not: with Advanced and Singularity the spy is at 100 on
Hostile and cannot fail, so a test that needs a failure with upgrades names a
target and a hit range of its own.

(WIN-8, WIN-10, WIN-0 and LOSE-10, earlier recipes that fixed a detection roll as
well, no longer exist: neither weapon makes one.)

"Hostile", "Harmless", "Natural" and "Hive" are the examples in R10. Unless stated, a
test starts from: turn 6, resources 850, detection 10, threats remaining 10 (a new game has 8, so the test sets it),
internal stability 80, no upgrades owned, an empty archive, both weapons `UNUSED`. "Suppressed" is the answer of R13.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R6 | Hostile; Stealth Probe with HIT; in a fresh game Quantum Spy with HIT | Threats remaining still 10; the same signal object on the scope; turn still 6; confirmed strikes still 0. **This fails on the prototype's behaviour**, which removes a threat and brings a new signal. |
| T2 | R2 | Harmless; probe with HIT; in a fresh game spy with HIT | Internal stability still 80 (the prototype takes 5); confirmed strikes 0; threats 10; resources lower by exactly the cost, so no salvage: 850 − 75 = 775 after the probe, 850 − 127.5 = 722.5 after the spy |
| T3 | R2 | Hostile, Harmless and Natural, each with one live trace in its sector, set by hand; probe with HIT and MISS, spy with HIT and MISS, each in a fresh game | Everything listed in R2 as unchanged, detection included, is equal before and after |
| T4 | R3, R4 | Hostile; probe with HIT, then the probe again; the same with MISS; then in fresh games the spy twice, with HIT and with MISS | The second use is refused with the already-used line; resources, detection and `rng.state` unchanged by it |
| T5 | R3, R6, edge case 7 | Hostile; probe with HIT, then spy with HIT; in a fresh game the spy then the probe; in a third, the probe, then put the Quantum Spy's Logistics in the owned set directly, then the spy | All accepted; total cost 60 + 102 = 162, leaving 688; turn still 6. In the third game the spy costs 102 × (1 − 0.18) = 83.64 instead, leaving 706.36. |
| T6 | R6 | Hostile, a research in progress, resources 850, probe with HIT | Resources 790, so no income; the research in progress, its progress, the research queue, the owned upgrades and the technosignature estimate unchanged. Then a strike with its result fixed as in `weapons.md` is accepted. In a fresh game, taking no action after the probe is accepted and the turn becomes 7. |
| T7 | R4, R5 | Hostile; resources 60, then in a fresh game 59.9; probe with HIT | 60: accepted, resources 0. 59.9: refused with "Not enough resources for Stealth probe."; state still `UNUSED`; archive empty; after setting resources to 850 the probe is accepted. |
| T8 | R5 | Hostile; probe with a seed for hit exactly 60, then in a fresh game exactly 61; spy with a seed for hit exactly 80, then exactly 81 | 60 and 80 succeed; 61 and 81 fail |
| T9 | R5 | Natural, detection 10; probe with HIT; spy with HIT; both on a powerful Natural with HIT; each in a fresh game | Detection 10 every time |
| T10 | R5 | Two generators with the same seed, one used by the game. On the other call `randi_range(1, 100)` once | `rng.state` equal after a probe with HIT and MISS, a spy with HIT and MISS, and either weapon on a powerful signal |
| T11 | R10 | Hostile, Harmless, Natural; the nine combinations of states for each. Success: HIT. Failure: MISS | The exact text in R10 for all 27 cases. "Tech suppression" is in the text of the nine cases where the spy is `SUCCEEDED` and in none of the other 18 |
| T12 | R10 | Hostile; probe with HIT. Read the probe block's values | The keys are exactly `heading`, `is_threat`, `threat_profile` and `suggestion`. `is_threat` is true, the threat profile is "HOSTILE indicators" and the suggestion is present. No value holds the id or the display name of a trait. The spy's values are empty. After the spy with HIT, the suggestion is `""`, the probe's keys are the same four, and the spy's keys are exactly `heading`, `is_threat`, `threat_profile`, `traits` and `suppression`. `suppression` is "target suppressed — strikes on this signal add no detection". |
| T13 | R10 | Hostile; the nine combinations of states, reached as in T11; "both succeeded" in each order of use | What is shown matches the table of nine; the same result for both orders |
| T14 | R9 | Hostile, Harmless, Natural; probe with HIT, spy with HIT | Exactly the lines in R9's table of examples, in that order and no others, stamped turn 6: one for the probe, two for the spy, for every target. The probe never logs traits. The spy on Harmless logs `Observed traits: none observed`. No line contains "suppress", `<` or `[`. |
| T15 | R5 | Detection 10; probe with MISS and spy with MISS, in fresh games: Hostile, then Harmless, then Natural | Both weapons: detection 10 for all three; state `FAILED`; no block; the failure line, identical for all three targets. |
| T16 | R5 | Hostile, detection 10; probe with MISS, then the spy with HIT; in a fresh game the spy with MISS, then the probe with HIT | No failed-strike choice pending after the failure; the other weapon is accepted at once; turn still 6. Fails on the prototype's behaviour. Also: with the Quantum Spy's "Advanced" and Improved Cloaking owned (set directly; effectiveness 90), the spy with a seed for hit 91–100: it fails and detection is still 10. |
| T17 | R12 | Set a signal with `HIVE_MIND`; spy; then set resources to 0 and try the spy again; then with resources 850 the probe with HIT | First: "Quantum spy device is ineffective against this target's traits.", nothing spent, archive empty, state `UNUSED`, `rng.state` unchanged. Second: the resources line. Third: accepted. |
| T18 | R11 | Hostile; probe with HIT and spy with HIT, then take no action, with any seed | Both states `UNUSED`, no block on the new signal. Repeat with the turn ended by a strike, by "Wait It Out", and by the emergency teleport; and with New Game instead. (For the teleport set the active Hunter and the two states directly: in play a spy never succeeds while one is active.) |
| T19 | R11 | Hostile; probe with HIT; then deploy a retrieval team, queue a research, try the probe again, and make a strike that fails (fixed as in `weapons.md`) | The probe block is still shown after each |
| T20 | R5 | Natural; probe with HIT and MISS, spy with HIT and MISS, in fresh games | The signature is in the archive every time; the readout's archive status is now the catalogued text |
| T21 | R4 | None needed. Try each weapon when: the game is over; there is no signal; a failed-strike choice is pending; each of the three anomalies is on the scope with resources 1,000,000; a Hunter is on the scope with an anomaly's choice waiting | Refused each time; log, resources, detection, archive, states and `rng.state` unchanged |
| T22 | R8, R11 | Active Hunter with 5 turns left, distance 50, traits Aggressive and Technologically Advanced, one decoy, detection 60; each weapon | Resources lower by 60 and 102; detection 60; decoys 1; the Hunter active with 5 turns left; `rng.state` unchanged; no block; the Hunter line; its signature in the archive; turn still 6. A second probe is refused. After taking no action, if the same Hunter is on the scope, both states are `UNUSED`. |
| T23 | R8 | The same Hunter with `HIVE_MIND` added; the spy | Refused, nothing spent |
| T24 | R7, edge case 4 | Hostile, detection **set directly to 100**, since neither weapon can take it there any more; probe with HIT and MISS, spy with HIT and MISS, each in a fresh game; then take no action, with any seed. The same four uses with detection 95, without taking no action | At 100: every use is accepted, detection is still 100 and the game is not over; after taking no action it is over, "Detected". At 95: 95 after every use, not over. |
| T25 | R4 | Ask whether a use would be refused, in the states of T7, T17 and T21 | The same reason as an attempt gives; no log line and no change |
| T26 | R5 | Statistical: 20,000 fresh uses of each weapon on Hostile, one `rng` with a fixed seed, detection set to 10 before each | Successes 0.60 ± 0.015 for the probe and 0.80 ± 0.015 for the spy. Detection is 10 after every use of either. |
| T27 | R10 | Hostile, both succeeded; read the readout 100 times | All the same; `rng.state` unchanged |
| T28 | R1, Numbers | None needed; collect all texts returned in the tests above | Constants equal the tables; no text contains `<` or `[` |
| T29 | R9, R10 | The probe with HIT and the spy with HIT, in fresh games, on a set signal, not powerful, distance 50, with every combination of: each of the six signal types of `signals.md` R3 (the anomaly-only one set directly); each of the five ordinary sources; `is_civilization` true and false; `is_threat` true and false; no traits, then all traits but `HIVE_MIND`. Read the values, the block's text and the log lines the use added, not the base readout | No key is `origin`, `modulation`, `is_civilization` or `technosignature`. No value, block text or new log line contains, in any letter case, "origin", "modulation", "technosignature" or "artificial", or the display name of any signal type or source. (Do not search for the ids or for "natural": "Naturally Stealthy" contains the id `NATURAL`.) For the same weapon, `is_threat` and traits, the values, the text and the new lines are equal for every signal type, source and `is_civilization`. |
| T30 | R2 | Hostile; `analyzer_attempts_left` and `analyzer_verified` set to 2 and false, 1 and false, 0 and false, 2 and true; the probe with HIT and MISS and the spy with HIT and MISS, in fresh games. The same on the Hunter of T22 with 2 and false | Both fields as set, after every use |
| T31 | R3, R10, R11 | Hostile. First game: probe with HIT and spy with HIT, then the right answer (`COMPLEX`). Second: the right answer, then both weapons as before. Third: probe with HIT, then a wrong answer (`SIMPLE`), then the spy with HIT | First and second: after the base readout, exactly the text of R10 "With the analyzer", in both games. Third: after the wrong answer the probe is still `SUCCEEDED` with its block and suggestion shown, and the spy still `UNUSED`; the spy is then accepted, and the blocks are those of "Both `SUCCEEDED`" with no verified block. |
| T32 | R6, edge case 7 | Hostile, resources 850, the Quantum Spy's Logistics in progress with progress 2 and an empty queue; probe with HIT, the right answer, then spy with HIT. In a fresh game the same without the answer | Resources 790 after the probe and after the answer. The upgrade is then owned and the turn is still 6. The spy costs 83.64, leaving 706.36. Without the answer it costs 102, leaving 688. The probe's `is_threat` and `threat_profile` are the same throughout. |
| T33 | R7, R11, edge case 17 | Hostile; the spy with HIT; then **set detection directly to 100**, since the spy can no longer take it there; then a wrong answer (`SIMPLE`) | After the spy: detection still 10, not over. After the answer: the game is over, "Detected"; the spy's block is still shown, with its suppression line; the probe is refused without a log line. |
| T34 | R5 | **A successful probe is silent.** Hostile, detection 10; probe with HIT, in a fresh game for each upgrade set (owned upgrades set directly): none; Cloaked and Phantom; Improved Cloaking; all three | Each time: state `SUCCEEDED`, detection exactly 10, resources 790 |
| T35 | R5 | **A failed probe against a threat is silent.** As T34 with MISS | Each time: state `FAILED`, detection exactly 10, resources 790 |
| T36 | R5 | **A probe against a powerful target is silent.** As T34 on a powerful Hostile, with HIT and with MISS for each upgrade set | `SUCCEEDED` with HIT and `FAILED` with MISS; detection exactly 10 every time; resources 790 |
| T37 | R5 | **A probe makes one draw.** Two generators with the same seed, one used by the game. Every case of T34, T35 and T36. On the other generator call `randi_range(1, 100)` once | `rng.state` is equal on the two every time, and the number drawn by hand is the hit roll: the probe succeeded exactly when it is less than or equal to the effectiveness (60 or, with Cloaked and Phantom, 83; on the powerful target 30 or 53) |
| T38 | R5 | **A successful spy is silent.** Hostile, detection 10; spy with HIT, in a fresh game for each upgrade set (owned upgrades set directly): none; Advanced and Singularity; Improved Cloaking; all three | Each time: state `SUCCEEDED`, detection exactly 10, resources 748 (cost 102) |
| T39 | R5 | **A failed spy is silent, against a threat too.** Detection 10, each case in a fresh game. With none, then Improved Cloaking: Hostile, Harmless placed at distance 50, and Natural, with MISS. With Advanced and Singularity, then all three: Hostile with Technologically Advanced added (effectiveness 60 + 30 = 90), with a seed for hit 91–100, because Hostile itself is at 100 and cannot be missed | Each time: state `FAILED`, detection exactly 10, resources 748 |
| T40 | R5 | **A spy against a powerful target is silent.** As T38 on a powerful Hostile, with HIT and with MISS for each upgrade set (effectiveness 50, or 80 with Advanced and Singularity, so MISS fits) | `SUCCEEDED` with HIT and `FAILED` with MISS; detection exactly 10 every time; resources 748 |
| T41 | R5 | **A spy makes one draw.** Two generators with the same seed, one used by the game. Every case of T38, T39 and T40. On the other generator call `randi_range(1, 100)` once | `rng.state` is equal on the two every time, and the number drawn by hand is the hit roll: the spy succeeded exactly when it is less than or equal to the effectiveness (80, or 100 with Advanced and Singularity; 90 for the Technologically Advanced target of T39; 50 or 80 on the powerful one) |
| T42 | R10, R12, R13 | Hostile, powerful Hostile, Harmless and Natural, each in fresh games: no spy; the spy with MISS; the spy with HIT; the probe with HIT and no spy. Then Hive with the Quantum Spy's Advanced owned (effectiveness 10; HIT fits): the spy with HIT. Each time ask whether the signal is suppressed and read the blocks | Suppressed only after the spy with HIT, on all four targets; then the block ends with exactly `Tech suppression: target suppressed — strikes on this signal add no detection`. In every other case not suppressed, and no text shown contains "suppress". Hive: accepted, `SUCCEEDED`, resources 748, **not** suppressed; `suppression` is `""`; the block is exactly the text of R10 "A hive mind". Asking changes no state and leaves `rng.state` as it was. |
| T43 | R11, R13 | Hostile; the spy with HIT; then take no action, any seed. The same with New Game instead. Then an active Hunter with Emergency Teleport owned and the spy's state set directly to `SUCCEEDED`: use the teleport, any seed | Suppressed after the spy on Hostile. Afterwards, all three times: spy `UNUSED`, not suppressed, no block, whatever is on the scope |
| T44 | R11, R13 | Hostile, resources 850; the spy with HIT. Then one after another: the probe with HIT; the spy again (refused); a retrieval team; queue a research; a wrong answer (`SIMPLE`); a Relativistic Strike that misses (fixed as in `weapons.md`); set resources to 0 and choose the emergency collapse (refused) | Suppressed, with the spy's block and its suppression line unchanged, after every step |
| T45 | R8, R13 | The Hunter of T22; the spy, any seed. In a fresh game set the spy's state directly to `SUCCEEDED`, which play cannot do | Not suppressed, both times |

### Existing tests that change for Stage 8b

None. No test of this spec hits a harmless civilization with a strike, and all pass on a trial copy with
the rule built. The new tests are in `weapons.md`.

### Existing tests that change for Stage 8

Found by running all 1,416 tests on a trial
copy with the threat limit 85, the 8 starting threats and the second roll of taking no
action for threats only.

| File and test | Why | What it becomes |
|---|---|---|
| `test_rules_together.gd`: the helper `_recon_state`, for `test_strike_after_a_probe` and `test_no_action_after_a_probe` (T6) | it leaves the threats of a new `GameState`, and the tests start from 10 | the helper sets `threats_remaining` to 10 before it applies the test's own fields; the tests stay as they are |

`test_no_action_after_reconnaissance` in `test_reconnaissance.gd` tests T23 to T25 of
`archive.md` and is in the table there. The other tests of that file set the 10 threats
themselves and pass as they are.

## Differences from the prototype

All from the decision unless another source is given. `use_weapon` is the
prototype's function for each.

1. **A success is not a kill.** The prototype lowers threats remaining, raises confirmed strikes, and lowers internal stability by 5 after a harmless civilization. Here none of these change.
2. **A success does not destroy a Hunter or use up a decoy.** In the prototype it does.
3. **The turn does not advance.** The prototype starts the next turn after a success.
4. **One use of each weapon per signal.** The prototype has no such limit, since the signal leaves after one success.
5. **A failure offers no choice.** The prototype sets the failed-strike choice pending after any weapon.
6. **Intel is in the readout.** The prototype only logs it, as the next signal arrives at once.
7. **The Stealth Probe does not reveal the traits.** In the prototype both weapons log the same lines.
8. **The threat profile and the traits are told for a natural source too**, in the blocks and in the log. In the prototype `_log_weapon_intel` and `_format_signal_readout` leave them out unless the target is a civilization.
9. **Against a Hunter no rolls are made and detection does not change.** In the prototype the detection increase of 30 applies on success and 20 on failure.
10. **An anomaly refuses the weapons by rule, silently.** In the prototype the buttons are hidden, and `use_weapon` itself would refuse on the impossible cost of 99999 with the resources line. No player can tell the difference.
11. **Plain values instead of HTML** (`hub/decisions.md`, "Rules never return markup").
12. **Random sequences need not match Python's** (`hub/decisions.md`, "Randomness is injected").
13. **Neither weapon reveals the origin, the modulation or the technosignature** (the decision, bullet 10, as changed on 2026-12-26). The prototype logs whether there is a technosignature after either weapon. Until that change this spec put `Origin verified`, `Verified modulation` and `Technosignature` in both blocks.
14. **The success lines are the same for every kind of target, and the threat profile comes first.** The prototype logs one line for a natural source and two or three for a civilization, with the traits before the threat profile and no traits line when there are none.
15. **The Stealth Probe costs half as much** (the decision, bullet 8, changed on 2026-12-26 for Stage 2b). Its base cost is 30; the distance formula and Logistics are the prototype's.
16. **The Stealth Probe never raises detection and makes one draw** (the same bullet). In the prototype it rolls for an increase as every weapon does, with a second chance of 8 that only the probe has; the increase applies on success, and a failure against a threat adds 20.
17. **The Stealth Probe's description says that it does not raise detection.** The prototype's says the opposite. This follows from item 16.
18. **The Quantum Spy costs half as much** (`hub/decisions.md`, "Reconnaissance and the intel readout", bullet 3, changed on 2026-12-26 for Stage 4b). Its base cost is 51 where the prototype's is 102; the distance formula and Logistics are the prototype's.
19. **The Quantum Spy never raises detection and makes one draw** (bullets 3 and 5). In the prototype it adds 30 on a success against a powerful target, 10 with chance 0.3 on any other success, and 20 on a failure against a threat. Its upgrades Advanced and Singularity keep their effectiveness and lose their detection reductions, which no longer do anything.
20. **A successful Quantum Spy suppresses the target** (bullet 4; R13). The prototype's description promises it and no rule of the prototype does it. The spy's block has a new last line that says so. Since Stage 7b a strike on such a target also pays for no trace and leaves none (R13; `hub/decisions.md`, "Rules for sectors"), and since Stage 8b it is not seen (R13; "A strike that is seen" there).
21. **The Quantum Spy's description has a third line,** which says that it does not raise detection. This follows from item 19.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **What do the blocks and log lines tell for a target that is not a civilization?** Default: the same as for any target: the threat profile ("no hostile indicators"), and from the spy the traits. The decision lists them without exception, and leaving them out would reveal that there is no technosignature. The prototype leaves them out.
2. **Does reconnaissance do anything at all to a Hunter?** Default: no. Resources are spent and its signature is catalogued; there is no intel, no detection change, no roll, and the turn does not advance. The alternative is to refuse it and save the player the cost.
3. **Does the once-per-signal limit reset on the Hunter's next turn?** Default: yes. States are cleared at the start of every turn, with no special case, and each turn is treated as one signal (`hub/gdd.md`, "One turn is one signal"). It makes no practical difference, as nothing is gained.
4. **Should detection reaching 100 through the Quantum Spy end the game at once?** No longer a question: since Stage 4b neither weapon changes detection, so it cannot happen (R7).
5. **Should a failed probe also suggest the Quantum Spy?** Default: no. The decision puts the suggestion under success, and a failure adds nothing to the readout.
6. **Should the suggestion be hidden when the target is a hive mind?** Default: no; it is always the same line, so it gives nothing away and needs no extra rule.
7. **Is it intended that the rise of 20 after a failed Quantum Spy reveals a threat?** No longer a question: since Stage 4b there is no rise, and a failure of either weapon reveals nothing.
8. **Are the new words right?** Default: the lines in "New wording" under "Numbers".
9. **Are the words of the descriptions right?** The probe's had to change, since it promised a detection risk, and the decision gives no words. Default: `Immediate reconnaissance. Does not raise detection.` This also drops "reveals more detail over time", which described nothing in the rules. The spy's "tech suppression" is now true (R13), so its two lines stay as in the prototype. Default for its new third line: `Does not raise detection.`, the probe's words.
10. **May the player conclude from the intel what the analyzer is there to tell?** "HOSTILE indicators" can only be a civilization, and `Aggressive` with "no hostile indicators" can only be a natural source (edge cases 9 and 16). Default: keep both. Each line is true and is what the decision says the weapon reveals; hiding the trait or changing the threat profile's words would make the intel wrong.
11. **Are the words of the suppression line right?** The decision gives none. Default: `Tech suppression: target suppressed — strikes on this signal add no detection`, with the label taken from the spy's description.
12. **Should a hive mind be suppressed when an upgraded spy succeeds against it?** The roadmap says that a hive mind cannot be suppressed, and also that Advanced and Singularity keep their bonuses, with which the spy can succeed. Default: its intel is shown and it is not suppressed, and the suppression line is left out. The block does not say why.
13. **Should the spy's block say that the target is powerful?** The decision calls the spy "the only way to see 'powerful' before striking". Until Stage 4b a success showed it by a rise of 30 in detection. Now nothing about the spy does: "powerful" is not a trait and no line names it. It can only be inferred from the effectiveness on the weapons' buttons, which is there without a spy as well. Default: the block stays as the roadmap describes it, with the suppression line as its only addition.
14. **Should the suppression line also say that a strike is not seen?** It names detection only, and since Stage 7b it has not named the traces either. Default: no. What it says is true, and the field manual tells the rest (`field_manual.md` R7d).
