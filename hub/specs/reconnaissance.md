# Reconnaissance and the intel readout

The Stealth Probe and the Quantum Spy: actions that gather intelligence and
nothing else, and the intel blocks they add below the base readout.

The authority is `hub/decisions.md`, section "Reconnaissance and the intel
readout" ("the decision" below). It replaces the prototype's behaviour, in which
a successful probe or spy counts as a kill. `reference/darkforest.py` is used
only for the cost formula, the effectiveness of both weapons, the Quantum Spy's
cost and detection, and wording.

The Stealth Probe's cost and silence follow the owner's change of 2026-12-26 for
Stage 2b: its base cost is 30, half the prototype's, and it never raises
detection (the decision, bullet 4). The Quantum Spy keeps both as in the
prototype.

What each weapon reveals follows the owner's change of 2026-12-26: the probe
tells the threat profile, the spy the threat profile and the traits. The
modulation and the technosignature are for the frequency analyzer to tell
(`hub/decisions.md`, "The scope and the frequency analyzer").

Owned by other specs, and only referred to here:

- `weapons.md`: the formulas for cost, effectiveness and the Quantum Spy's rolled detection increase, with the effect of upgrades; strikes and the failed-strike choice.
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
strike, or do nothing. The Stealth Probe is cheap and silent: it never raises
detection, whether it succeeds or fails. The Quantum Spy costs more and can
raise it.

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
```

Neither weapon names the signal's origin, its modulation or whether there is a
technosignature. The base readout shows the origin already; the other two are
what the frequency analyzer is for.

A failure adds a line to the log and nothing to the readout, and that weapon
cannot be used on this signal again. The blocks disappear when the next signal
arrives.

## Rules

### R1. Conventions

- All chance goes through one injected `RandomNumberGenerator` (`rng` below).
- Rules return plain values, never markup.
- "The signal" is the one on the scope (`current_civ` in the prototype).
- "The weapon" is the Stealth Probe or the Quantum Spy, whichever is being used. In log lines `{weapon}` is its log name: `Stealth probe` or `Quantum spy device` (source: enum `WeaponType`).
- "Threat" and "civilization" are the signal's true `is_threat` and `is_civilization` (`signals.md`).

### R2. Intelligence and nothing else

(Source: the decision, bullet 1.)

Reconnaissance never changes any of these, whatever the target and the result:

- threats remaining
- the count of confirmed strikes
- internal stability and universe stability
- the research in progress and its progress, the research queue and the owned upgrades
- decoys, the active Hunter and its countdown
- the signal itself, or which signal is on the scope
- the analyzer's state: `analyzer_attempts_left` and `analyzer_verified` (`analyzer.md`)

It grants no salvage. The only things a use can change are: resources (the cost),
the archive, the use and intel records of R3, the log, and, for the Quantum Spy
only, detection. A Stealth Probe never changes detection.

### R3. What is kept for each signal

(Source: the decision, bullets 2 and 6.)

For each of the two weapons, the game in progress keeps one of three states:

| Suggested id | Meaning |
|---|---|
| `UNUSED` | not used on this signal |
| `FAILED` | used, nothing learned |
| `SUCCEEDED` | used, its intel is in the readout |

Both start as `UNUSED`. The two are independent: using one does not limit the
other, and they may be used in either order. Both are independent of the
analyzer too: an answer on it, right or wrong, changes neither state.

### R4. Refusals

(Source: the decision, bullets 2 and 10; `use_weapon` for the game-over, pending,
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

(Source: the decision, bullets 2, 3, 4, 7 and 9; `use_weapon` for the order and
for the Quantum Spy's detection.)

For a signal that is not a Hunter. A Hunter follows R8 instead.

1. **Refusals** (R4). If refused, stop.
2. **Pay.** Subtract the cost (`weapons.md`) from resources.
3. **Mark the use.** The weapon is no longer `UNUSED`, whatever follows.
4. **Quantum Spy only: roll the detection increase** by the prototype's rules, and hold the result without applying it. The formula, with upgrades, is in `weapons.md`. It makes one `rng.randf()`, or no draw if the signal is powerful. The Stealth Probe skips this step and draws nothing here.
5. **Catalogue** the signal's signature (`archive.md`).
6. **Hit roll:** `rng.randi_range(1, 100)`. It is a success if the result is less than or equal to the effectiveness.
7. **On success:** set the state to `SUCCEEDED`; write the log lines of R9; then, for the Quantum Spy only, add the increase held from step 4 to detection, to at most 100.
8. **On failure:** set the state to `FAILED`; write the failure line of R9; then, for the Quantum Spy only, if the signal is a threat, add 20 to detection, to at most 100. The increase held from step 4 is discarded. The 20 is flat: no upgrade reduces it.
9. **Stop.** Do not start the next turn (R6) and do not check for an ending (R7).

There is no failed-strike choice after a failure. Nothing becomes pending, and
every other action stays available at once.

**The draws of one use, complete and in order:**

| Weapon | Powerful signal | Any other signal |
|---|---|---|
| Stealth Probe | `randi_range(1, 100)` | `randi_range(1, 100)` |
| Quantum Spy | `randi_range(1, 100)` | `randf()`, then `randi_range(1, 100)` |

So a Stealth Probe always makes exactly one draw, its hit roll.

**Detection after a Stealth Probe** never changes:

| Result | Signal is a threat | Signal is not a threat |
|---|---|---|
| Success | 0 | 0 |
| Failure | 0 | 0 |

This holds for a powerful target too, and whatever upgrades are owned. It
differs from `reference/`, where the probe raises detection as any weapon does,
and has one more chance to do so (the decision, bullet 4).

**Detection after a Quantum Spy** rises by:

| Result | Signal is a threat | Signal is not a threat |
|---|---|---|
| Success | the rolled increase | the rolled increase |
| Failure | 20 | 0 |

The rolled increase applying only on success is the prototype's behaviour: in
`use_weapon` it is added inside the success branch only. With no upgrades owned
it is (from `use_weapon`; `weapons.md` is the authority):

| | Powerful | Not powerful |
|---|---|---|
| Quantum Spy | 30 | 10 (chance 0.3) or 0 (chance 0.7) |

### R6. The turn does not advance

(Source: the decision, bullet 2.)

After a use, successful or not, the same signal is on the scope and the turn
number is the same. Nothing that belongs to a new turn happens: no income, no
research progress, no Hunter countdown, no Hunter arrival, no stability decay,
no detection from low stability, no new technosignature estimate.

The player may then use the other weapon, strike, take no action, answer on the
analyzer, queue research or use internal security, each by its own spec's rules. What taking no
action costs after reconnaissance is in `archive.md` (R9).

### R7. Detection reaching 100

(Source: `use_weapon`, whose success branch calls no ending check. See Open
question 4.)

Reconnaissance never ends the game itself. Only the Quantum Spy can take
detection to 100, since a Stealth Probe does not change it. If it does, play goes
on with the same signal until the next ending check that the game makes
anyway (`turn_and_endings.md`), normally at the start of the next turn. Until
then every action is still allowed.

### R8. Against a Hunter

(Source: the decision, bullet 10; `archive.md` R4 for the archive.)

When the signal is a Hunter:

1. **Refusals** (R4), unchanged.
2. **Pay** the cost.
3. **Set the state to `FAILED`.** No intel is ever recorded for a Hunter.
4. **Catalogue** the Hunter's signature.
5. **Log** `{weapon} returned nothing from the Hunter.` (new wording)
6. **Stop.** The turn does not advance.

No roll is made by either weapon. Detection does not change, neither by the
Quantum Spy's rolled increase nor by its 20 for a failure. No decoy is used up, and the Hunter and its countdown are
untouched.

The limit of one use per signal is reset on the Hunter's next turn, because R11
resets it at the start of every turn. The player can then pay again, for nothing
again.

### R9. Log lines

(Source: the decision, bullet 6, for what is told; `_log_weapon_intel` for the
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

The line is the same whether or not the target is a threat, and the rise in
detection after a failed Quantum Spy is not logged. Every line belongs to the current turn. The log is a
history: these lines stay in it after the intel is cleared.

The prototype's strike lines ("Strike confirmed technosignature. …", "Action
completed. …", "… did not neutralize the signal.", "Command demands a decision:
…") are never logged for reconnaissance. Nor are its two intel lines about the
technosignature ("Intel confirm: Technosignature verified — artificial origin."
and "Intel sweep: No technosignature — likely natural source.").

The prototype's look, for the interface only: success lines cyan, with "Intel
confirm:" bold; the refusals red. For the new lines: failure red with "Failure!"
bold; the already-used and Hunter lines red and gray.

### R10. The intel blocks

(Source: the decision, bullet 6; labels and values from `_format_signal_readout`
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
- With both blocks, the probe's is first, whichever was used first.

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

| Value | When | Text |
|---|---|---|
| `threat_profile` | a threat | HOSTILE indicators |
| `threat_profile` | not a threat | no hostile indicators |
| `traits` | has traits | their display names in the order the signal holds them, joined by `, ` |
| `traits` | has none | none observed |
| `suggestion` | the spy is `UNUSED`; otherwise `""` | unknown — Quantum Spy recommended |

The probe block always has line 2, and the spy block always has lines 2 and 4,
also when the target is not a civilization (Open question 1).

There is one empty line between the base readout and the first block, and one
between two blocks. "—" is an em dash (U+2014); the headings have two box
drawing lines "─" (U+2500) at each end.

The prototype's look, for the interface only: heading bold `#88ffcc`; labels
bold; threat profile red when hostile and `#8c8` when not.

**Exact text for three targets**

| Example | Phase | Origin | Modulation | Distance | Powerful | Traits | Is |
|---|---|---|---|---|---|---|---|
| Hostile | blue shift | habitable planet | complex | 50 | no | Naturally Stealthy, Aggressive | a civilization and a threat |
| Harmless | red shift | habitable planet | mathematical | 75 | no | none | a civilization, not a threat (score 40 + 12.5 = 52.5) |
| Natural | neutral | gas giant | simple | 50 | no | Aggressive | neither |

The nine combinations of states give five different results. "Not `SUCCEEDED`"
means `UNUSED` or `FAILED`. The texts below are the whole of what this spec adds.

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
```

Harmless:

```
── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: none observed
```

Natural:

```
── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: Aggressive
```

*Both `SUCCEEDED`.* Hostile:

```
── STEALTH PROBE INTEL ──
Threat profile: HOSTILE indicators

── QUANTUM SPY INTEL ──
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
```

Harmless:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators

── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: none observed
```

Natural:

```
── STEALTH PROBE INTEL ──
Threat profile: no hostile indicators

── QUANTUM SPY INTEL ──
Threat profile: no hostile indicators
Observed traits: Aggressive
```

The probe's block for Harmless and for Natural is the same, as it should be: the
probe does not tell a harmless civilization from a natural source.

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
```

### R11. When intel and uses are cleared

(Source: the decision, bullets 2, 6 and 8. `next_turn` clears the prototype's
analyzer intel at the same point.)

Both states go back to `UNUSED`, which also removes both blocks:

- at the start of every turn, whatever brought it: a strike, taking no action, a failed-strike choice, an anomaly's choice, or the emergency teleport; and whatever is then on the scope, including a Hunter that was already there
- on New Game

Nothing else clears them. They stay through the other weapon's use, a refused
action, queueing research, internal security, an answer on the analyzer, right or
wrong, and a failed strike while its choice is pending.

Once the game is over no turn starts, so the last signal's intel stays until New
Game.

### R12. The Quantum Spy and a hive mind

(Source: `Civilization.get_weapon_cost`, `_compute_weapon_cost`.)

A `HIVE_MIND` signal gives the Quantum Spy a base effectiveness of 0, so without
upgrades the spy is refused by R4, check 6, at no cost. This spec adds no special
case: it refuses when the effectiveness from `weapons.md` is 0 and not
otherwise. `weapons.md` says what an effectiveness upgrade does to that 0.

The Stealth Probe is not affected by `HIVE_MIND`. Its effectiveness is never 0:
the lowest, against a powerful and technologically advanced target, is
60 − 30 − 20 = 10.

### How the decision maps to this spec

| Decision bullet | Rules | Tests |
|---|---|---|
| 1. Gather intelligence and nothing else | R2 | T1, T2, T3, T30 |
| 2. Does not end the turn; each once on a signal | R3, R4, R6 | T1, T4, T5, T6, T32 |
| 3. The Quantum Spy's cost, effectiveness and detection as in the prototype | R5, R12 | T8, T9, T10, T15, T16, T17, T38, T39 |
| 4. The Stealth Probe is cheap and silent: base cost 30, no detection, effectiveness unchanged | R5, R7 | T2, T5, T7, T8, T9, T10, T15, T24, T34, T35, T36, T37 |
| 5. Why (the reasons for bullet 4) | none | none |
| 6. Success adds intel to the readout: the probe the threat profile, the spy the threat profile and the traits, neither the origin, the modulation or the technosignature; the probe alone suggests the spy | R9, R10 | T11, T12, T13, T14, T27, T29, T31 |
| 7. Failure: nothing learned, use gone, +20 for a failed spy against a threat, nothing for a failed probe, no choice | R5, R9 | T15, T16, T35, T39 |
| 8. Cleared when the next signal arrives | R11 | T18, T19 |
| 9. Signatures are catalogued | R5, R8 | T20, T22 |
| 10. Anomalies cannot be targeted; a Hunter only costs | R4, R8 | T21, T22, T23 |

(Bullets are counted in the order they stand in `hub/decisions.md`.)

The acceptance line of Stage 2 in `hub/roadmap.md` on the two weapons:

| Part | Tests |
|---|---|
| A successful probe adds the threat profile | T11, T12, T14 |
| A successful spy adds the threat profile and the traits | T11, T14 |
| Neither adds the origin, the modulation or the technosignature | T29 |
| Costs, odds, detection and the once-per-signal rule are unchanged | T4, T5, T8, T9, T10, T15, T26. Stage 2b has since changed the probe's cost and detection; the rest still holds. |

The acceptance lines of Stage 2b that concern these rules:

| Part | Tests |
|---|---|
| The probe's base cost is 30; its cost grows with distance and falls with Logistics | T2, T5, T7; `weapons.md` T4 and T55 |
| A probe never changes detection, with or without upgrades: on a success, on a failure against a threat, against a powerful target | T34; T35; T36 |
| A probe makes one random draw, for its hit | T37 |
| The Quantum Spy's cost, odds and detection are unchanged, on success and on failure | T5, T8, T9, T15, T26, T38, T39 |
| Cloaked and Phantom keep their effectiveness bonuses | `weapons.md` T7 |

## Numbers

All of these belong in `scripts/sim/balance.gd`.

| Name | Value | Source |
|---|---|---|
| `MAX_DETECTION_LEVEL` | 100 | `GameConstants` |

Proposed names for numbers written inline:

| Proposed name | Value | Source |
|---|---|---|
| `FAILED_ACTION_THREAT_DETECTION` | 20, for a failed Quantum Spy, never for a Stealth Probe. One constant, shared with a failed strike (`FAILURE_THREAT_DETECTION` in `weapons.md`). | the decision; `use_weapon` |
| `RECON_USES_PER_SIGNAL` | 1, for each weapon. May instead be built into the three states of R3. | the decision |
| `HIT_ROLL_MIN`, `HIT_ROLL_MAX` | 1, 100. Shared with strikes. | `use_weapon` |

Owned by `weapons.md`, repeated here only so the tests can be followed. Do not
define them twice.

| What | Stealth Probe | Quantum Spy | Source |
|---|---|---|---|
| Base cost | 30 | 102 | the decision, bullet 4, for the probe; `Civilization.get_weapon_cost` for the spy |
| Cost without upgrades | 30 × (1 + distance / 50) | 102 × (1 + distance / 50) | `Civilization.get_weapon_cost` |
| Base effectiveness | 60 | 80 | `Civilization.get_weapon_cost` |
| Powerful / Technologically Advanced / Fragile | −30 / −20 / +25 | −30 / −20 / +25 | `Civilization.get_weapon_cost` |
| Hive Mind | no effect | effectiveness 0 | `Civilization.get_weapon_cost` |

At distance 50 the costs are 60 and 204; at 75, 75 and 255. At distance 1 and 100
the probe costs 30.6 and 90. With its Logistics it costs 25.092, 49.2 and 73.8 at
distance 1, 50 and 100.

Names and descriptions. The Quantum Spy's description is the prototype's
(`Technology.WEAPON_DESCRIPTIONS`). The Stealth Probe's is new, because the
prototype's promises a detection risk that no longer exists. A "/" marks a line
break.

| | Stealth Probe | Quantum Spy |
|---|---|---|
| Button (`create_operations_panel`) | Stealth Probe | Quantum Spy |
| Log name (`WeaponType`) | Stealth probe | Quantum spy device |
| Description | Immediate reconnaissance. Does not raise detection. | Deploy entangled particles for intelligence and tech suppression. / Ineffective against hive-mind targets. |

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

## Edge cases

1. **Resources exactly equal to the cost.** Allowed; resources become 0, which is not an ending (`turn_and_endings.md`).
2. **Several refusals at once.** Only the first in R4's order is logged. A used spy that is also unaffordable says it has been used; an unaffordable spy against a hive mind says there are not enough resources.
3. **A hit roll equal to the effectiveness** is a success. One more is a failure.
4. **Detection near the limit.** It stops at 100: a failed Quantum Spy on a threat at 95 gives 100. A Stealth Probe leaves 95 at 95, whatever its result, and 100 at 100.
5. **Detection at 100 and the last threat.** Since R7 makes no check, the player can still strike. The ending checks look at threats before detection (`_check_game_over`), so destroying the last threat then wins the game. This is what the prototype's order gives too.
6. **A failed Quantum Spy tells the player something after all.** Nothing is learned from the weapon, but the detection meter rises by 20 only if the target is a threat. This follows from the decision. In the same way a rise of 30 on success shows that the target is powerful. The rules do not log or return either as intel. A Stealth Probe gives nothing away like this: the meter stands still for every target and every result, so a failed probe tells the player nothing at all.
7. **Upgrades that change between two uses on one signal.** This can happen in play: a right answer on the analyzer takes a turn off the project in progress, and if that was its last turn the upgrade is owned at once, in the middle of the turn (`research_and_upgrades.md`). Each use reads the upgrades owned at that moment, for its cost, its effectiveness and, for the Quantum Spy, its detection. So a spy used after the answer can cost less than it would have before it, and one that was refused as ineffective against a hive mind can be accepted. A use already made is not worked out again and nothing is paid back (T5, T32).
8. **Upgrade tooltips that promise "sharper intel", "improved survey intel" or "deep recon intel"** change nothing beyond effectiveness and, for the Quantum Spy's upgrades, detection. The Stealth Probe's upgrades have no effect on detection, as there is none to reduce. The blocks are the same whatever is owned.
9. **A natural source with traits.** Traits are given to every signal, so a gas giant can be Aggressive. The spy shows the trait and "no hostile indicators". Both are true (`signals.md` R7). An Aggressive civilization is always a threat, so a player who knows that rule can conclude that this source is natural. Kept (Open question 10).
10. **The suggestion does not look at whether the spy would work.** It is shown even if the spy is unaffordable, or ineffective because the target is a hive mind.
11. **After a failed strike** both weapons are refused until the choice is made, even if unused. Intel gained earlier stays in the readout.
12. **A Hunter that arrives on the same turn as an anomaly.** The Hunter is on the scope but the anomaly's choice is waiting, so both weapons are refused by check 3, as taking no action is (`archive.md`, edge case 9).
13. **A Hunter that is a hive mind.** The Quantum Spy is refused by check 6 and costs nothing. The Stealth Probe is accepted and does nothing.
14. **A Hunter that replaces a signal** does so at the start of a turn, after R11, so no intel from another signal can appear on it.
15. **A signature already in the archive** can still be probed and spied on; catalogued or not makes no difference to these rules.
16. **"HOSTILE indicators" implies a civilization**, since only a civilization can be a threat (`signals.md` R7). The player may conclude it; no value, block or log line says it. "No hostile indicators" alone, which is all the probe gives, leaves it open (Open question 10).
17. **A wrong answer on the analyzer after the Quantum Spy has taken detection to 100** ends the game, because that answer makes the ending check that reconnaissance does not (R7; `turn_and_endings.md` R6). The intel gained stays on the screen (R11).

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
put a signal on the scope with every field set directly; set resources,
detection, threats remaining and the pending failed-strike choice; set the owned
upgrades, the research in progress and its progress; set the analyzer's state and
submit an answer on it (`analyzer.md`); set a Hunter active; and read all state,
the log lines with their turn numbers, and the readout's values. No scene is
needed.

**Fixing the rolls.** Search for a seed, as in `archive.md`. The helper here also
handles the hit roll. Each entry is `[kind, lowest, highest]`, both ends included:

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

The Stealth Probe's recipes, for any signal, powerful or not:

| Name | Draws | Result |
|---|---|---|
| HIT | hit 1–10 | success |
| MISS | hit 86–100 | failure |

The Quantum Spy's recipes, for a signal that is **not powerful**:

| Name | Draws | Rolled increase | Result |
|---|---|---|---|
| WIN-10 | randf 0–0.29, hit 1–10 | 10 | success |
| WIN-0 | randf 0.31–1, hit 1–10 | 0 | success |
| LOSE-10 | randf 0–0.29, hit 86–100 | 10, discarded | failure |

For a **powerful** signal the spy's only draw is the hit, so there it uses HIT and
MISS as well. Its rolled increase is then 30, discarded on a failure.

The hit ranges are right for any target without `FRAGILE` and with no upgrades
owned. For the Stealth Probe they are also right with Cloaked and Phantom, which
bring it to 83 at most on such a target. Where a test gives the Quantum Spy
effectiveness upgrades it states its own hit range if it needs one. (WIN-8, an
earlier recipe for the probe alone, no longer exists.)

"Hostile", "Harmless" and "Natural" are the examples in R10. Unless stated, a
test starts from: turn 6, resources 850, detection 10, threats remaining 10,
internal stability 80, no upgrades owned, an empty archive, both weapons `UNUSED`.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R6 | Hostile; Stealth Probe with HIT; in a fresh game Quantum Spy with WIN-0 | Threats remaining still 10; the same signal object on the scope; turn still 6; confirmed strikes still 0. **This fails on the prototype's behaviour**, which removes a threat and brings a new signal. |
| T2 | R2 | Harmless; probe with HIT; in a fresh game spy with WIN-0 | Internal stability still 80 (the prototype takes 5); confirmed strikes 0; threats 10; resources lower by exactly the cost, so no salvage: 850 − 75 = 775 after the probe, 850 − 255 = 595 after the spy |
| T3 | R2 | Hostile, Harmless and Natural; probe with HIT and MISS, spy with WIN-10 and LOSE-10, each in a fresh game | Everything listed in R2 as unchanged is equal before and after |
| T4 | R3, R4 | Hostile; probe with HIT, then the probe again; the same with MISS; then in fresh games the spy twice, with WIN-0 and with LOSE-10 | The second use is refused with the already-used line; resources, detection and `rng.state` unchanged by it |
| T5 | R3, R6, edge case 7 | Hostile; probe with HIT, then spy with WIN-0; in a fresh game the spy then the probe; in a third, the probe, then put the Quantum Spy's Logistics in the owned set directly, then the spy | All accepted; total cost 60 + 204 = 264, leaving 586; turn still 6. In the third game the spy costs 204 × (1 − 0.18) = 167.28 instead, leaving 622.72. |
| T6 | R6 | Hostile, a research in progress, resources 850, probe with HIT | Resources 790, so no income; the research in progress, its progress, the research queue, the owned upgrades and the technosignature estimate unchanged. Then a strike with its result fixed as in `weapons.md` is accepted. In a fresh game, taking no action after the probe is accepted and the turn becomes 7. |
| T7 | R4, R5 | Hostile; resources 60, then in a fresh game 59.9; probe with HIT | 60: accepted, resources 0. 59.9: refused with "Not enough resources for Stealth probe."; state still `UNUSED`; archive empty; after setting resources to 850 the probe is accepted. |
| T8 | R5 | Hostile; probe with a seed for hit exactly 60, then in a fresh game exactly 61; spy with a seed for randf 0–0.29 then hit exactly 80, then exactly 81 | 60 and 80 succeed; 61 and 81 fail |
| T9 | R5 | Natural, detection 10; probe with HIT; spy with WIN-10, WIN-0; both on a powerful Natural with HIT | Probe 10; spy 20, 10; on the powerful one, probe 10 and spy 40 |
| T10 | R5 | Two generators with the same seed, one used by the game. On the other make the draws R5 lists by hand | `rng.state` equal after a probe with HIT and MISS, a spy with WIN-10, WIN-0 and LOSE-10, and either weapon on a powerful signal |
| T11 | R10 | Hostile, Harmless, Natural; the nine combinations of states for each. Success: probe HIT, spy WIN-0. Failure: probe MISS, spy LOSE-10 | The exact text in R10 for all 27 cases |
| T12 | R10 | Hostile; probe with HIT. Read the probe block's values | The keys are exactly `heading`, `is_threat`, `threat_profile` and `suggestion`. `is_threat` is true, the threat profile is "HOSTILE indicators" and the suggestion is present. No value holds the id or the display name of a trait. The spy's values are empty. After the spy with WIN-0, the suggestion is `""` and the spy's keys are exactly `heading`, `is_threat`, `threat_profile` and `traits`. |
| T13 | R10 | Hostile; the nine combinations of states, reached as in T11; "both succeeded" in each order of use | What is shown matches the table of nine; the same result for both orders |
| T14 | R9 | Hostile, Harmless, Natural; probe with HIT, spy with WIN-0 | Exactly the lines in R9's table of examples, in that order and no others, stamped turn 6: one for the probe, two for the spy, for every target. The probe never logs traits. The spy on Harmless logs `Observed traits: none observed`. No line contains `<` or `[`. |
| T15 | R5 | Detection 10; probe with MISS and spy with LOSE-10, in fresh games: Hostile, then Harmless, then Natural | Probe: 10 for all three. Spy: Hostile 30 (not 40: the rolled 10 is discarded); Harmless and Natural 10. For both: state `FAILED`; no block; the failure line, identical for all three targets. |
| T16 | R5 | Hostile, detection 10; probe with MISS, then the spy with WIN-0; in a fresh game the spy with LOSE-10, then the probe with HIT | No failed-strike choice pending after the failure; the other weapon is accepted at once; turn still 6. Fails on the prototype's behaviour. Also: with the Quantum Spy's "Advanced" and Improved Cloaking owned (set directly; effectiveness 90), the spy with a seed for randf 0–0.29 then hit 91–100: detection still rises by 20, to 30. (This part used the probe's "Cloaked" before; what upgrades do for a probe is now in T34 to T36.) |
| T17 | R12 | Set a signal with `HIVE_MIND`; spy; then set resources to 0 and try the spy again; then with resources 850 the probe with HIT | First: "Quantum spy device is ineffective against this target's traits.", nothing spent, archive empty, state `UNUSED`, `rng.state` unchanged. Second: the resources line. Third: accepted. |
| T18 | R11 | Hostile; probe with HIT and spy with WIN-0, then take no action, with any seed | Both states `UNUSED`, no block on the new signal. Repeat with the turn ended by a strike, by "Wait It Out", and by the emergency teleport; and with New Game instead. |
| T19 | R11 | Hostile; probe with HIT; then deploy a retrieval team, queue a research, try the probe again, and make a strike that fails (fixed as in `weapons.md`) | The probe block is still shown after each |
| T20 | R5 | Natural; probe with HIT and MISS, spy with WIN-0 and LOSE-10, in fresh games | The signature is in the archive every time; the readout's archive status is now the catalogued text |
| T21 | R4 | None needed. Try each weapon when: the game is over; there is no signal; a failed-strike choice is pending; each of the three anomalies is on the scope with resources 1,000,000; a Hunter is on the scope with an anomaly's choice waiting | Refused each time; log, resources, detection, archive, states and `rng.state` unchanged |
| T22 | R8, R11 | Active Hunter with 5 turns left, distance 50, traits Aggressive and Technologically Advanced, one decoy, detection 60; each weapon | Resources lower by 60 and 204; detection 60; decoys 1; the Hunter active with 5 turns left; `rng.state` unchanged; no block; the Hunter line; its signature in the archive; turn still 6. A second probe is refused. After taking no action, if the same Hunter is on the scope, both states are `UNUSED`. |
| T23 | R8 | The same Hunter with `HIVE_MIND` added; the spy | Refused, nothing spent |
| T24 | R7, edge case 4 | Hostile, detection 95; the spy with LOSE-10, then the probe with HIT; then take no action, with any seed. In a second game the spy with WIN-10. In a third the probe with MISS, and in a fourth with HIT | First: detection 100 after the spy and still 100 after the probe; the game is not over and the probe is accepted. After taking no action the game is over, "Detected". Second: 100, not over. Third and fourth: 95, not over. |
| T25 | R4 | Ask whether a use would be refused, in the states of T7, T17 and T21 | The same reason as an attempt gives; no log line and no change |
| T26 | R5 | Statistical: 20,000 fresh uses of each weapon on Hostile, one `rng` with a fixed seed, detection set to 10 before each | Successes 0.60 ± 0.015 for the probe and 0.80 ± 0.015 for the spy. Detection is 10 after every probe. |
| T27 | R10 | Hostile, both succeeded; read the readout 100 times | All the same; `rng.state` unchanged |
| T28 | R1, Numbers | None needed; collect all texts returned in the tests above | Constants equal the tables; no text contains `<` or `[` |
| T29 | R9, R10 | The probe with HIT and the spy with WIN-0, in fresh games, on a set signal, not powerful, distance 50, with every combination of: each of the six signal types of `signals.md` R3 (the anomaly-only one set directly); each of the five ordinary sources; `is_civilization` true and false; `is_threat` true and false; no traits, then all traits but `HIVE_MIND`. Read the values, the block's text and the log lines the use added, not the base readout | No key is `origin`, `modulation`, `is_civilization` or `technosignature`. No value, block text or new log line contains, in any letter case, "origin", "modulation", "technosignature" or "artificial", or the display name of any signal type or source. (Do not search for the ids or for "natural": "Naturally Stealthy" contains the id `NATURAL`.) For the same weapon, `is_threat` and traits, the values, the text and the new lines are equal for every signal type, source and `is_civilization`. |
| T30 | R2 | Hostile; `analyzer_attempts_left` and `analyzer_verified` set to 2 and false, 1 and false, 0 and false, 2 and true; the probe with HIT and MISS and the spy with WIN-0 and LOSE-10, in fresh games. The same on the Hunter of T22 with 2 and false | Both fields as set, after every use |
| T31 | R3, R10, R11 | Hostile. First game: probe with HIT and spy with WIN-0, then the right answer (`COMPLEX`). Second: the right answer, then both weapons as before. Third: probe with HIT, then a wrong answer (`SIMPLE`), then the spy with WIN-0 | First and second: after the base readout, exactly the text of R10 "With the analyzer", in both games. Third: after the wrong answer the probe is still `SUCCEEDED` with its block and suggestion shown, and the spy still `UNUSED`; the spy is then accepted, and the blocks are those of "Both `SUCCEEDED`" with no verified block. |
| T32 | R6, edge case 7 | Hostile, resources 850, the Quantum Spy's Logistics in progress with progress 2 and an empty queue; probe with HIT, the right answer, then spy with WIN-0. In a fresh game the same without the answer | Resources 790 after the probe and after the answer. The upgrade is then owned and the turn is still 6. The spy costs 167.28, leaving 622.72. Without the answer it costs 204, leaving 586. The probe's `is_threat` and `threat_profile` are the same throughout. |
| T33 | R7, R11, edge case 17 | Hostile, detection 95; the spy with WIN-10; then a wrong answer (`SIMPLE`) | After the spy: detection 100 and the game is not over. After the answer: the game is over, "Detected"; the spy's block is still shown; the probe is refused without a log line. |
| T34 | R5 | **A successful probe is silent.** Hostile, detection 10; probe with HIT, in a fresh game for each upgrade set (owned upgrades set directly): none; Cloaked and Phantom; Improved Cloaking; all three | Each time: state `SUCCEEDED`, detection exactly 10, resources 790 |
| T35 | R5 | **A failed probe against a threat is silent.** As T34 with MISS | Each time: state `FAILED`, detection exactly 10, resources 790 |
| T36 | R5 | **A probe against a powerful target is silent.** As T34 on a powerful Hostile, with HIT and with MISS for each upgrade set | `SUCCEEDED` with HIT and `FAILED` with MISS; detection exactly 10 every time; resources 790 |
| T37 | R5 | **A probe makes one draw.** Two generators with the same seed, one used by the game. Every case of T34, T35 and T36. On the other generator call `randi_range(1, 100)` once | `rng.state` is equal on the two every time, and the number drawn by hand is the hit roll: the probe succeeded exactly when it is less than or equal to the effectiveness (60 or, with Cloaked and Phantom, 83; on the powerful target 30 or 53) |
| T38 | R5 | **The spy's detection on success.** Hostile with WIN-10, and a powerful Hostile with HIT; detection 10; in a fresh game for each upgrade set: none; Improved Cloaking; Advanced and Singularity; all three. Then Hostile with WIN-0 and no upgrades | Detection with WIN-10: 20, 19, 17, 16. Powerful: 40, 37, 31, 29. WIN-0: 10. Resources 646 every time (cost 204). |
| T39 | R5 | **The spy's detection on failure.** Detection 10. Hostile, Harmless placed at distance 50, and Natural, each with LOSE-10, no upgrades and then Improved Cloaking. Then with MISS: a powerful Hostile with no upgrades and with Advanced, Singularity and Improved Cloaking (effectiveness 80), and a powerful Natural with no upgrades | Hostile 30 with either set; Harmless and Natural 10; powerful Hostile 30 with either set; powerful Natural 10. Resources 646 every time. |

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
13. **Neither weapon reveals the origin, the modulation or the technosignature** (the decision, bullet 6, as changed on 2026-12-26). The prototype logs whether there is a technosignature after either weapon. Until that change this spec put `Origin verified`, `Verified modulation` and `Technosignature` in both blocks.
14. **The success lines are the same for every kind of target, and the threat profile comes first.** The prototype logs one line for a natural source and two or three for a civilization, with the traits before the threat profile and no traits line when there are none.
15. **The Stealth Probe costs half as much** (the decision, bullet 4, changed on 2026-12-26 for Stage 2b). Its base cost is 30; the distance formula and Logistics are the prototype's.
16. **The Stealth Probe never raises detection and makes one draw** (the same bullet). In the prototype it rolls for an increase as every weapon does, with a second chance of 8 that only the probe has; the increase applies on success, and a failure against a threat adds 20. The Quantum Spy keeps the prototype's rules.
17. **The Stealth Probe's description says that it does not raise detection.** The prototype's says the opposite. This follows from item 16.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **What do the blocks and log lines tell for a target that is not a civilization?** Default: the same as for any target: the threat profile ("no hostile indicators"), and from the spy the traits. The decision lists them without exception, and leaving them out would reveal that there is no technosignature. The prototype leaves them out.
2. **Does reconnaissance do anything at all to a Hunter?** Default: no. Resources are spent and its signature is catalogued; there is no intel, no detection change, no roll, and the turn does not advance. The alternative is to refuse it and save the player the cost.
3. **Does the once-per-signal limit reset on the Hunter's next turn?** Default: yes. States are cleared at the start of every turn, with no special case, and each turn is treated as one signal (`hub/gdd.md`, "One turn is one signal"). It makes no practical difference, as nothing is gained.
4. **Should detection reaching 100 through the Quantum Spy end the game at once?** (The Stealth Probe cannot take it there.) Default: no; the ending is found at the next normal check, as after a successful action in the prototype. The player can therefore go on acting on that signal at 100.
5. **Should a failed probe also suggest the Quantum Spy?** Default: no. The decision puts the suggestion under success, and a failure adds nothing to the readout.
6. **Should the suggestion be hidden when the target is a hive mind?** Default: no; it is always the same line, so it gives nothing away and needs no extra rule.
7. **Is it intended that the rise of 20 after a failed Quantum Spy reveals a threat?** Default: yes, since the decision gives both the rise and "nothing is learned". A failed Stealth Probe reveals nothing in this way. It is visible on the detection meter only, and not logged.
8. **Are the new words right?** Default: the lines in "New wording" under "Numbers".
9. **Are the words of the descriptions right?** The probe's had to change, since it promised a detection risk, and the decision gives no words. Default: `Immediate reconnaissance. Does not raise detection.` This also drops "reveals more detail over time", which described nothing in the rules. The spy's "tech suppression" describes nothing either; default: keep the prototype's words for the spy.
10. **May the player conclude from the intel what the analyzer is there to tell?** "HOSTILE indicators" can only be a civilization, and `Aggressive` with "no hostile indicators" can only be a natural source (edge cases 9 and 16). Default: keep both. Each line is true and is what the decision says the weapon reveals; hiding the trait or changing the threat profile's words would make the intel wrong.
