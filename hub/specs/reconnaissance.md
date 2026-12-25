# Reconnaissance and the intel readout

The Stealth Probe and the Quantum Spy: actions that gather intelligence and
nothing else, and the intel blocks they add below the base readout.

The authority is `hub/decisions.md`, section "Reconnaissance and the intel
readout" ("the decision" below). It replaces the prototype's behaviour, in which
a successful probe or spy counts as a kill. `reference/darkforest.py` is used
only for cost, effectiveness, detection and wording.

Owned by other specs, and only referred to here:

- `weapons.md`: the formulas for cost, effectiveness and the rolled detection increase, with the effect of upgrades; strikes and the failed-strike choice.
- `signals.md`: a signal's fields, display names, and the base readout.
- `archive.md`: signatures, the archive, and taking no action after reconnaissance.
- `hunters.md`: when a Hunter appears, how long it stays, how it ends.
- `anomalies.md`: ghost signal, spy probe, tomb world. (The "spy probe" there is an anomaly and has nothing to do with the two weapons here.)
- `turn_and_endings.md`: what the next turn does, and the ending checks.

## What the player sees and does

Two of the action buttons are **Stealth Probe** and **Quantum Spy**. Each costs
resources, may fail, and can be used once on a signal. Neither ends the turn:
the same signal stays on the scope, and the player can use the other one,
strike, or do nothing.

A success adds a block below the base readout. After a Stealth Probe:

```
── STEALTH PROBE INTEL ──
Origin verified: Habitable planet
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin
Threat profile: unknown — Quantum Spy recommended
```

After a Quantum Spy on the same signal as well:

```
── STEALTH PROBE INTEL ──
Origin verified: Habitable planet
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin

── QUANTUM SPY INTEL ──
Origin verified: Habitable planet
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
```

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

It grants no salvage. The only things a use can change are: resources (the cost),
detection, the archive, the use and intel records of R3, and the log.

### R3. What is kept for each signal

(Source: the decision, bullets 2 and 4.)

For each of the two weapons, the game in progress keeps one of three states:

| Suggested id | Meaning |
|---|---|
| `UNUSED` | not used on this signal |
| `FAILED` | used, nothing learned |
| `SUCCEEDED` | used, its intel is in the readout |

Both start as `UNUSED`. The two are independent: using one does not limit the
other, and they may be used in either order.

### R4. Refusals

(Source: the decision, bullets 2 and 7; `use_weapon` for the game-over, pending,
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

(Source: the decision, bullets 2, 3, 5 and 6; `use_weapon` for the order.)

For a signal that is not a Hunter. A Hunter follows R8 instead.

1. **Refusals** (R4). If refused, stop.
2. **Pay.** Subtract the cost (`weapons.md`) from resources.
3. **Mark the use.** The weapon is no longer `UNUSED`, whatever follows.
4. **Roll the detection increase** by the prototype's rules for that weapon, and hold the result without applying it. The formula, with upgrades, is in `weapons.md`. The draws are:
   - a powerful signal: no draw
   - otherwise: one `rng.randf()`
   - for the Stealth Probe only, if that gave no increase: one more `rng.randf()`
5. **Catalogue** the signal's signature (`archive.md`).
6. **Hit roll:** `rng.randi_range(1, 100)`. It is a success if the result is less than or equal to the effectiveness.
7. **On success:** set the state to `SUCCEEDED`; write the log lines of R9; then add the increase held from step 4 to detection, to at most 100.
8. **On failure:** set the state to `FAILED`; write the failure line of R9; if the signal is a threat, add 20 to detection, to at most 100. The increase held from step 4 is discarded. The 20 is flat: no upgrade reduces it.
9. **Stop.** Do not start the next turn (R6) and do not check for an ending (R7).

There is no failed-strike choice after a failure. Nothing becomes pending, and
every other action stays available at once.

The rolled increase applying only on success is the prototype's behaviour: in
`use_weapon` it is added inside the success branch only. So:

| Result | Signal is a threat | Signal is not a threat |
|---|---|---|
| Success | the rolled increase | the rolled increase |
| Failure | 20 | 0 |

With no upgrades owned, the rolled increase is (from `use_weapon`; `weapons.md`
is the authority):

| | Powerful | Not powerful |
|---|---|---|
| Stealth Probe | 30 | 10 (chance 0.3), 8 (chance 0.7 × 0.4 = 0.28), or 0 (chance 0.42) |
| Quantum Spy | 30 | 10 (chance 0.3) or 0 (chance 0.7) |

### R6. The turn does not advance

(Source: the decision, bullet 2.)

After a use, successful or not, the same signal is on the scope and the turn
number is the same. Nothing that belongs to a new turn happens: no income, no
research progress, no Hunter countdown, no Hunter arrival, no stability decay,
no detection from low stability, no new technosignature estimate.

The player may then use the other weapon, strike, take no action, queue
research or use internal security, each by its own spec's rules. What taking no
action costs after reconnaissance is in `archive.md` (R9).

### R7. Detection reaching 100

(Source: `use_weapon`, whose success branch calls no ending check. See Open
question 4.)

Reconnaissance never ends the game itself. If it takes detection to 100, play
goes on with the same signal until the next ending check that the game makes
anyway (`turn_and_endings.md`), normally at the start of the next turn. Until
then every action is still allowed.

### R8. Against a Hunter

(Source: the decision, bullet 8; `archive.md` R4 for the archive.)

When the signal is a Hunter:

1. **Refusals** (R4), unchanged.
2. **Pay** the cost.
3. **Set the state to `FAILED`.** No intel is ever recorded for a Hunter.
4. **Catalogue** the Hunter's signature.
5. **Log** `{weapon} returned nothing from the Hunter.` (new wording)
6. **Stop.** The turn does not advance.

No roll is made. Detection does not change, neither by the rolled increase nor by
the 20 for a failure. No decoy is used up, and the Hunter and its countdown are
untouched.

The limit of one use per signal is reset on the Hunter's next turn, because R11
resets it at the start of every turn. The player can then pay again, for nothing
again.

### R9. Log lines

(Source: `_log_weapon_intel` for the wording on success.)

On success, in this order:

| Target | Stealth Probe | Quantum Spy |
|---|---|---|
| a civilization | `Intel confirm: Technosignature verified — artificial origin.` | the same line; then, if it has any traits, `Observed traits: {traits}`; then `Threat profile: {threat profile}` |
| not a civilization | `Intel sweep: No technosignature — likely natural source.` | the same line |

`{traits}` and `{threat profile}` are worded as in R10.

On failure, for either weapon and any target except a Hunter:

`Failure! {weapon} returned no usable intelligence.` (new wording)

The line is the same whether or not the target is a threat, and the rise in
detection is not logged. Every line belongs to the current turn. The log is a
history: these lines stay in it after the intel is cleared.

The prototype's strike lines ("Strike confirmed technosignature. …", "Action
completed. …", "… did not neutralize the signal.", "Command demands a decision:
…") are never logged for reconnaissance.

The prototype's look, for the interface only: success lines cyan, with "Intel
confirm:" bold; the "Intel sweep" line gray, with "Intel sweep:" bold; the
refusals red. For the new lines: failure red with "Failure!" bold; the
already-used and Hunter lines red and gray.

### R10. The intel blocks

(Source: the decision, bullet 4; labels and values from `_format_signal_readout`
and `_build_decipher_intel` unless marked new.)

The blocks come below the base readout, which is unchanged except that its
archive status is looked up again and now says the signature is catalogued
(`signals.md` R12). Working them out uses no chance and changes nothing.

**When each part is shown**

- The Stealth Probe block is shown when the probe's state is `SUCCEEDED`.
- The Quantum Spy block is shown when the spy's state is `SUCCEEDED`.
- The probe block ends with the suggestion line when the spy's state is `UNUSED`.
- With both blocks, the probe's is first, whichever was used first.

| Probe | Spy `UNUSED` | Spy `FAILED` | Spy `SUCCEEDED` |
|---|---|---|---|
| `UNUSED` | nothing | nothing | spy block |
| `FAILED` | nothing | nothing | spy block |
| `SUCCEEDED` | probe block with suggestion | probe block without suggestion | probe block without suggestion, then spy block |

**Plain values**

The rules return two sets of values, each empty when its block is not shown.
Suggested names:

| Key | Value | In probe block | In spy block |
|---|---|---|---|
| `heading` | text, below | yes | yes |
| `origin` | the source's display name, always the true source | yes | yes |
| `modulation` | the signal type's display name, always the true type | yes | yes |
| `is_civilization` | bool | yes | yes |
| `technosignature` | text, below | yes | yes |
| `suggestion` | text, below, or `""` | yes | no |
| `is_threat` | bool | **no** | yes |
| `threat_profile` | text, below | **no** | yes |
| `traits` | text, below | **no** | yes |

The probe's values must not contain the threat profile or the traits in any form,
so that the interface cannot show them by mistake.

**Lines, in order**

| # | Line | Block | Wording from |
|---|---|---|---|
| 1 | `── STEALTH PROBE INTEL ──` or `── QUANTUM SPY INTEL ──` | both | new, on the pattern of `── DECIPHERED INTELLIGENCE ──` |
| 2 | `Origin verified: {origin}` | both | prototype |
| 3 | `Verified modulation: {modulation}` | both | prototype |
| 4 | `Technosignature: {technosignature}` | both | prototype |
| 5 | `Threat profile: unknown — Quantum Spy recommended` | probe, only with the suggestion | new; the label is the prototype's |
| 6 | `Threat profile: {threat_profile}` | spy | prototype |
| 7 | `Observed traits: {traits}` | spy | prototype |

| Value | When | Text |
|---|---|---|
| `technosignature` | a civilization | CONFIRMED — artificial origin |
| `technosignature` | not a civilization | NOT DETECTED — natural |
| `threat_profile` | a threat | HOSTILE indicators |
| `threat_profile` | not a threat | no hostile indicators |
| `traits` | has traits | their display names in the order the signal holds them, joined by `, ` |
| `traits` | has none | none observed |
| `suggestion` | see above | unknown — Quantum Spy recommended |

The spy block always has lines 6 and 7, also when the target is not a
civilization (Open question 1).

There is one empty line between the base readout and the first block, and one
between the two blocks. "—" is an em dash (U+2014); the headings have two box
drawing lines "─" (U+2500) at each end.

The prototype's look, for the interface only: heading bold `#88ffcc`; labels
bold; technosignature lime when confirmed and `#888` when not; threat profile
red when hostile and `#8c8` when not.

**Exact text for three targets**

| Example | Phase | Origin | Modulation | Distance | Powerful | Traits | Is |
|---|---|---|---|---|---|---|---|
| Hostile | blue shift | habitable planet | complex | 50 | no | Naturally Stealthy, Aggressive | a civilization and a threat |
| Harmless | red shift | habitable planet | mathematical | 75 | no | none | a civilization, not a threat (score 40 + 12.5 = 52.5) |
| Natural | neutral | gas giant | simple | 50 | no | Aggressive | neither |

"Used" in the headings below means used with success. The other combinations are
in the table above.

*Neither used:* no block and no extra line, for all three. The readout ends with
the operator note.

*Probe only.* Hostile:

```
── STEALTH PROBE INTEL ──
Origin verified: Habitable planet
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin
Threat profile: unknown — Quantum Spy recommended
```

Harmless:

```
── STEALTH PROBE INTEL ──
Origin verified: Habitable planet
Verified modulation: Mathematical sequences
Technosignature: CONFIRMED — artificial origin
Threat profile: unknown — Quantum Spy recommended
```

Natural:

```
── STEALTH PROBE INTEL ──
Origin verified: Gas giant
Verified modulation: Simple repeating pattern
Technosignature: NOT DETECTED — natural
Threat profile: unknown — Quantum Spy recommended
```

*Spy only.* Hostile:

```
── QUANTUM SPY INTEL ──
Origin verified: Habitable planet
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
```

Harmless:

```
── QUANTUM SPY INTEL ──
Origin verified: Habitable planet
Verified modulation: Mathematical sequences
Technosignature: CONFIRMED — artificial origin
Threat profile: no hostile indicators
Observed traits: none observed
```

Natural:

```
── QUANTUM SPY INTEL ──
Origin verified: Gas giant
Verified modulation: Simple repeating pattern
Technosignature: NOT DETECTED — natural
Threat profile: no hostile indicators
Observed traits: Aggressive
```

*Both.* Hostile:

```
── STEALTH PROBE INTEL ──
Origin verified: Habitable planet
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin

── QUANTUM SPY INTEL ──
Origin verified: Habitable planet
Verified modulation: Complex modulation
Technosignature: CONFIRMED — artificial origin
Threat profile: HOSTILE indicators
Observed traits: Naturally Stealthy, Aggressive
```

Harmless:

```
── STEALTH PROBE INTEL ──
Origin verified: Habitable planet
Verified modulation: Mathematical sequences
Technosignature: CONFIRMED — artificial origin

── QUANTUM SPY INTEL ──
Origin verified: Habitable planet
Verified modulation: Mathematical sequences
Technosignature: CONFIRMED — artificial origin
Threat profile: no hostile indicators
Observed traits: none observed
```

Natural:

```
── STEALTH PROBE INTEL ──
Origin verified: Gas giant
Verified modulation: Simple repeating pattern
Technosignature: NOT DETECTED — natural

── QUANTUM SPY INTEL ──
Origin verified: Gas giant
Verified modulation: Simple repeating pattern
Technosignature: NOT DETECTED — natural
Threat profile: no hostile indicators
Observed traits: Aggressive
```

### R11. When intel and uses are cleared

(Source: the decision, bullets 2, 4 and 6. `next_turn` clears the prototype's
analyzer intel at the same point.)

Both states go back to `UNUSED`, which also removes both blocks:

- at the start of every turn, whatever brought it: a strike, taking no action, a failed-strike choice, an anomaly's choice, or the emergency teleport; and whatever is then on the scope, including a Hunter that was already there
- on New Game

Nothing else clears them. They stay through the other weapon's use, a refused
action, queueing research, internal security, and a failed strike
while its choice is pending.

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
| 1. Gather intelligence and nothing else | R2 | T1, T2, T3 |
| 2. Does not end the turn; each once on a signal | R3, R4, R6 | T1, T4, T5, T6 |
| 3. Cost, effectiveness and detection as in the prototype | R5, R12 | T7, T8, T9, T10, T17 |
| 4. Success adds intel to the readout | R9, R10 | T11, T12, T13, T14 |
| 5. Failure: nothing learned, use gone, +20 for a threat, no choice | R5, R9 | T15, T16 |
| 6. Cleared when the next signal arrives | R11 | T18, T19 |
| 7. Signatures are catalogued | R5, R8 | T20, T22 |
| 8. Anomalies cannot be targeted; a Hunter only costs | R4, R8 | T21, T22, T23 |

(Bullets are counted in the order they stand in `hub/decisions.md`.)

## Numbers

All of these belong in `scripts/sim/balance.gd`.

| Name | Value | Source |
|---|---|---|
| `MAX_DETECTION_LEVEL` | 100 | `GameConstants` |

Proposed names for numbers written inline:

| Proposed name | Value | Source |
|---|---|---|
| `FAILED_ACTION_THREAT_DETECTION` | 20. One constant, shared with a failed strike (`weapons.md`). | the decision; `use_weapon` |
| `RECON_USES_PER_SIGNAL` | 1, for each weapon. May instead be built into the three states of R3. | the decision |
| `HIT_ROLL_MIN`, `HIT_ROLL_MAX` | 1, 100. Shared with strikes. | `use_weapon` |

Owned by `weapons.md`, repeated here only so the tests can be followed. Do not
define them twice.

| What | Stealth Probe | Quantum Spy | Source |
|---|---|---|---|
| Base cost | 60 | 102 | `Civilization.get_weapon_cost` |
| Cost without upgrades | 60 × (1 + distance / 50) | 102 × (1 + distance / 50) | `Civilization.get_weapon_cost` |
| Base effectiveness | 60 | 80 | `Civilization.get_weapon_cost` |
| Powerful / Technologically Advanced / Fragile | −30 / −20 / +25 | −30 / −20 / +25 | `Civilization.get_weapon_cost` |
| Hive Mind | no effect | effectiveness 0 | `Civilization.get_weapon_cost` |

At distance 50 the costs are 120 and 204; at 75, 150 and 255.

Names and descriptions. The descriptions are the prototype's
(`Technology.WEAPON_DESCRIPTIONS`); a "/" marks a line break.

| | Stealth Probe | Quantum Spy |
|---|---|---|
| Button (`create_operations_panel`) | Stealth Probe | Quantum Spy |
| Log name (`WeaponType`) | Stealth probe | Quantum spy device |
| Description | Immediate reconnaissance. Raises detection risk but reveals more detail over time. | Deploy entangled particles for intelligence and tech suppression. / Ineffective against hive-mind targets. |

New wording, all of it:

| Where | Text |
|---|---|
| Refusal | {weapon} has already been used on this signal. |
| Failure | Failure! {weapon} returned no usable intelligence. |
| Hunter | {weapon} returned nothing from the Hunter. |
| Headings | ── STEALTH PROBE INTEL ── and ── QUANTUM SPY INTEL ── |
| Suggestion | unknown — Quantum Spy recommended |

## Edge cases

1. **Resources exactly equal to the cost.** Allowed; resources become 0, which is not an ending (`turn_and_endings.md`).
2. **Several refusals at once.** Only the first in R4's order is logged. A used spy that is also unaffordable says it has been used; an unaffordable spy against a hive mind says there are not enough resources.
3. **A hit roll equal to the effectiveness** is a success. One more is a failure.
4. **Detection near the limit.** It stops at 100: a failure on a threat at 95 gives 100.
5. **Detection at 100 and the last threat.** Since R7 makes no check, the player can still strike. The ending checks look at threats before detection (`_check_game_over`), so destroying the last threat then wins the game. This is what the prototype's order gives too.
6. **A failure tells the player something after all.** Nothing is learned from the weapon, but the detection meter rises by 20 only if the target is a threat. This follows from the decision. In the same way a rise of 30 on success shows that the target is powerful. The rules do not log or return either as intel.
7. **Upgrades that change between two uses on one signal.** This cannot happen in play: research advances only when a turn starts, and a new turn resets both uses (R11). The rule is still that each use reads the upgrades owned at that moment, tested by setting the owned set directly (T5).
8. **Upgrade tooltips that promise "sharper intel", "improved survey intel" or "deep recon intel"** change nothing in the prototype beyond effectiveness and detection. The blocks are the same whatever is owned.
9. **A natural source with traits.** Traits are given to every signal, so a gas giant can be Aggressive. The spy shows the trait and "no hostile indicators". Both are true (`signals.md` R7).
10. **The suggestion does not look at whether the spy would work.** It is shown even if the spy is unaffordable, or ineffective because the target is a hive mind.
11. **After a failed strike** both weapons are refused until the choice is made, even if unused. Intel gained earlier stays in the readout.
12. **A Hunter that arrives on the same turn as an anomaly.** The Hunter is on the scope but the anomaly's choice is waiting, so both weapons are refused by check 3, as taking no action is (`archive.md`, edge case 9).
13. **A Hunter that is a hive mind.** The Quantum Spy is refused by check 6 and costs nothing. The Stealth Probe is accepted and does nothing.
14. **A Hunter that replaces a signal** does so at the start of a turn, after R11, so no intel from another signal can appear on it.
15. **A signature already in the archive** can still be probed and spied on; catalogued or not makes no difference to these rules.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
put a signal on the scope with every field set directly; set resources,
detection, threats remaining and the pending failed-strike choice; set the owned
upgrades and the research in progress; set a Hunter active; and read all state,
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
the helper returns -1. The recipes, for a signal that is **not powerful**:

| Name | Stealth Probe draws | Quantum Spy draws | Rolled increase | Result |
|---|---|---|---|---|
| WIN-10 | randf 0–0.29, hit 1–10 | randf 0–0.29, hit 1–10 | 10 | success |
| WIN-8 | randf 0.31–1, randf 0–0.39, hit 1–10 | does not exist | 8 | success |
| WIN-0 | randf 0.31–1, randf 0.41–1, hit 1–10 | randf 0.31–1, hit 1–10 | 0 | success |
| LOSE-10 | randf 0–0.29, hit 86–100 | randf 0–0.29, hit 86–100 | 10, discarded | failure |

For a powerful signal the only draw is the hit: 1–10 to succeed, 86–100 to fail.
The hit ranges are right for any target without `FRAGILE` and with no upgrades
owned.

"Hostile", "Harmless" and "Natural" are the examples in R10. Unless stated, a
test starts from: turn 6, resources 850, detection 10, threats remaining 10,
internal stability 80, no upgrades owned, an empty archive, both weapons `UNUSED`.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R2, R6 | Hostile; Stealth Probe with WIN-0; in a fresh game Quantum Spy with WIN-0 | Threats remaining still 10; the same signal object on the scope; turn still 6; confirmed strikes still 0. **This fails on the prototype's behaviour**, which removes a threat and brings a new signal. |
| T2 | R2 | Harmless; each weapon with WIN-0 | Internal stability still 80 (the prototype takes 5); confirmed strikes 0; threats 10; resources lower by exactly the cost, so no salvage |
| T3 | R2 | Hostile, Harmless and Natural, each weapon, WIN-10 and LOSE-10 | Everything listed in R2 as unchanged is equal before and after |
| T4 | R3, R4 | Hostile; probe with WIN-0, then the probe again; the same with LOSE-10 | The second use is refused with the already-used line; resources, detection and `rng.state` unchanged by it |
| T5 | R3, R6, edge case 7 | Hostile; probe then spy, each with WIN-0; in a fresh game spy then probe; in a third, probe, then put the Quantum Spy's Logistics in the owned set directly, then spy | All accepted; total cost 120 + 204 = 324; turn still 6. In the third game the spy costs 204 × (1 − 0.18) = 167.28 instead. |
| T6 | R6 | Hostile, a research in progress, resources 850, WIN-0 | Resources 730, so no income; the research in progress, its progress, the research queue, the owned upgrades and the technosignature estimate unchanged. Then a strike with its result fixed as in `weapons.md` is accepted. In a fresh game, taking no action after the probe is accepted and the turn becomes 7. |
| T7 | R4, R5 | Hostile; resources 120, then in a fresh game 119.9; probe with WIN-0 | 120: accepted, resources 0. 119.9: refused with "Not enough resources for Stealth probe."; state still `UNUSED`; archive empty; after setting resources to 850 the probe is accepted. |
| T8 | R5 | Hostile; probe with a seed for randf 0–0.29 then hit exactly 60, then in a fresh game exactly 61; spy with exactly 80 and 81 | 60 and 80 succeed; 61 and 81 fail |
| T9 | R5 | Natural, detection 10; probe with WIN-10, WIN-8, WIN-0; spy with WIN-10, WIN-0; both on a powerful Natural with hit 1–10 | Detection 20, 18, 10; 20, 10; 40, 40 |
| T10 | R5 | Two generators with the same seed, one used by the game. On the other make the draws R5 lists by hand | `rng.state` equal after a probe with each of WIN-10, WIN-8, WIN-0, a spy with WIN-10, WIN-0, and either on a powerful signal |
| T11 | R10 | Hostile, Harmless, Natural; no use, probe only, spy only, both, each with WIN-0 | The exact text in R10 for all twelve cases |
| T12 | R10 | Hostile; probe with WIN-0. Read the probe block's values | No key or text holds the threat status or the traits; the suggestion is present. The spy's values are empty. |
| T13 | R10 | Hostile; the nine combinations of states, reached with WIN-0 and LOSE-10; "both succeeded" in each order of use | What is shown matches the table of nine; the same result for both orders |
| T14 | R9 | Hostile, Harmless, Natural; each weapon with WIN-0 | The lines in R9 in that order, stamped turn 6. The probe never logs traits or a threat profile. The spy on Harmless logs no traits line. No line contains `<` or `[`. |
| T15 | R5 | LOSE-10, detection 10, each weapon: Hostile, then Harmless, then Natural | Hostile 30 (not 40: the rolled 10 is discarded); Harmless and Natural 10. State `FAILED`; no block; the failure line, identical for all three targets. |
| T16 | R5 | Hostile; probe with LOSE-10 | No failed-strike choice pending; the spy, with WIN-0, is accepted at once; turn still 6. Fails on the prototype's behaviour. Also: with the Stealth Probe upgrade "Cloaked" owned (set directly), use a seed for randf 0–0.29 then hit 86–100: detection still rises by 20. |
| T17 | R12 | Set a signal with `HIVE_MIND`; spy; then set resources to 0 and try the spy again; then with resources 850 the probe with WIN-0 | First: "Quantum spy device is ineffective against this target's traits.", nothing spent, archive empty, state `UNUSED`, `rng.state` unchanged. Second: the resources line. Third: accepted. |
| T18 | R11 | Hostile; probe and spy with WIN-0, then take no action, with any seed | Both states `UNUSED`, no block on the new signal. Repeat with the turn ended by a strike, by "Wait It Out", and by the emergency teleport; and with New Game instead. |
| T19 | R11 | Hostile; probe with WIN-0; then deploy a retrieval team, queue a research, try the probe again, and make a strike that fails (fixed as in `weapons.md`) | The probe block is still shown after each |
| T20 | R5 | Natural; each weapon with WIN-0 and LOSE-10 in fresh games | The signature is in the archive every time; the readout's archive status is now the catalogued text |
| T21 | R4 | None needed. Try each weapon when: the game is over; there is no signal; a failed-strike choice is pending; each of the three anomalies is on the scope with resources 1,000,000; a Hunter is on the scope with an anomaly's choice waiting | Refused each time; log, resources, detection, archive, states and `rng.state` unchanged |
| T22 | R8, R11 | Active Hunter with 5 turns left, distance 50, traits Aggressive and Technologically Advanced, one decoy, detection 60; each weapon | Resources lower by 120 and 204; detection 60; decoys 1; the Hunter active with 5 turns left; `rng.state` unchanged; no block; the Hunter line; its signature in the archive; turn still 6. A second probe is refused. After taking no action, if the same Hunter is on the scope, both states are `UNUSED`. |
| T23 | R8 | The same Hunter with `HIVE_MIND` added; the spy | Refused, nothing spent |
| T24 | R7 | Hostile, detection 95; probe with LOSE-10; then the spy with WIN-10 | Detection 100 after the first and after the second; the game is not over and the spy is accepted. Then take no action, with any seed: the game is over, "Detected". |
| T25 | R4 | Ask whether a use would be refused, in the states of T7, T17 and T21 | The same reason as an attempt gives; no log line and no change |
| T26 | R5 | Statistical: 20,000 fresh uses of each weapon on Hostile, one `rng` with a fixed seed | Successes 0.60 ± 0.015 for the probe and 0.80 ± 0.015 for the spy |
| T27 | R10 | Hostile, both succeeded; read the readout 100 times | All the same; `rng.state` unchanged |
| T28 | R1, Numbers | None needed; collect all texts returned in the tests above | Constants equal the tables; no text contains `<` or `[` |

## Differences from the prototype

All from the decision unless another source is given. `use_weapon` is the
prototype's function for each.

1. **A success is not a kill.** The prototype lowers threats remaining, raises confirmed strikes, and lowers internal stability by 5 after a harmless civilization. Here none of these change.
2. **A success does not destroy a Hunter or use up a decoy.** In the prototype it does.
3. **The turn does not advance.** The prototype starts the next turn after a success.
4. **One use of each weapon per signal.** The prototype has no such limit, since the signal leaves after one success.
5. **A failure offers no choice.** The prototype sets the failed-strike choice pending after any weapon.
6. **Intel is in the readout.** The prototype only logs it, as the next signal arrives at once.
7. **The Stealth Probe does not reveal the threat profile or the traits.** In the prototype both weapons log the same lines.
8. **The spy's block shows the threat profile and traits for a natural source.** In the prototype `_log_weapon_intel` and `_format_signal_readout` leave them out unless the target is a civilization.
9. **Against a Hunter no rolls are made and detection does not change.** In the prototype the detection increase of 30 applies on success and 20 on failure.
10. **An anomaly refuses the weapons by rule, silently.** In the prototype the buttons are hidden, and `use_weapon` itself would refuse on the impossible cost of 99999 with the resources line. No player can tell the difference.
11. **Plain values instead of HTML** (`hub/decisions.md`, "Rules never return markup").
12. **Random sequences need not match Python's** (`hub/decisions.md`, "Randomness is injected").

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **What does the Quantum Spy's block show for a target that is not a civilization?** Default: the threat profile ("no hostile indicators") and the traits, as for any target. The decision lists them for the spy without exception. The prototype leaves them out.
2. **Does reconnaissance do anything at all to a Hunter?** Default: no. Resources are spent and its signature is catalogued; there is no intel, no detection change, no roll, and the turn does not advance. The alternative is to refuse it and save the player the cost.
3. **Does the once-per-signal limit reset on the Hunter's next turn?** Default: yes. States are cleared at the start of every turn, with no special case, and each turn is treated as one signal (`hub/gdd.md`, "One turn is one signal"). It makes no practical difference, as nothing is gained.
4. **Should detection reaching 100 through reconnaissance end the game at once?** Default: no; the ending is found at the next normal check, as after a successful action in the prototype. The player can therefore go on acting on that signal at 100.
5. **Should a failed probe also suggest the Quantum Spy?** Default: no. The decision puts the suggestion under success, and a failure adds nothing to the readout.
6. **Should the suggestion be hidden when the target is a hive mind?** Default: no; it is always the same line, so it gives nothing away and needs no extra rule.
7. **Is it intended that the rise of 20 after a failure reveals a threat?** Default: yes, since the decision gives both the rise and "nothing is learned". It is visible on the detection meter only, and not logged.
8. **Are the new words right?** Default: the lines in "New wording" under "Numbers".
9. **Should the descriptions change?** The probe's "reveals more detail over time" and the spy's "tech suppression" describe nothing in the rules. Default: keep the prototype's words.
