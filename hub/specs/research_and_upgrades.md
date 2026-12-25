# Research and upgrades

Research points and upgrade points, the research queue, the upgrade tree as
data, buying upgrades, and what each upgrade changes.

Written from `reference/darkforest.py`. `hub/decisions.md` overrides the
prototype.

Owned by other specs, and only referred to here:

- `weapons.md`: the formulas for cost, effectiveness, detection and universe stability damage, and salvage. This spec supplies the upgrade values that go into them.
- `reconnaissance.md`: the Stealth Probe and the Quantum Spy.
- `internal_security.md`: building decoys and the emergency teleport.
- `hunters.md`: what a decoy does when a Hunter is struck.
- `anomalies.md`: how the ghost signal reveals "Decode Ghost Signal".
- `turn_and_endings.md`: everything else a new turn does, and the endings.
- `main_screen.md`: layout and styling.

## What the player sees and does

The header shows upgrade points (UP). The "Research & Development" panel shows
research points (RP), what is being researched, and what is waiting:

```
Research Points (RP): 0.0    Researching: Logistics (0/3)    Queue: Precision
```

Below that is one button for each upgrade, in three categories: Weapons (four
groups, one per weapon), Defensive and Special Projects. An upgrade takes two
separate payments:

1. **Research it.** Press a button marked with an RP cost. The RP are spent at once and the upgrade joins the queue. Each item takes three turns.
2. **Buy it.** When research is complete the button shows a UP cost instead. Pressing it spends the UP and the upgrade works from that moment.

Finished research does nothing until the upgrade is bought. Some upgrades need
another in the same group to be bought first. One, "Decode Ghost Signal", is not
shown until an anomaly reveals it.

A run of the log might read:

```
Turn 8: Queued research: Logistics
Turn 8: Queued research: Precision
Turn 11: Research complete: Logistics. Ready to purchase.
Turn 11: Purchased upgrade: Logistics
```

Researching and buying do not end the turn.

## Rules

### R1. Conventions

- Nothing in this spec uses chance. No action here draws from the injected `rng`.
- Rules return plain values, never markup. Log lines are plain text with the prototype's words. (`hub/decisions.md`)
- Each log line carries the number of the turn on which it is logged.
- "Bought" is the prototype's "purchased" and "installed". "Unlocked" means researched and not necessarily bought.
- RP and UP are floats. Every amount the prototype adds or takes is a multiple of 0.5, so comparisons are exact and need no tolerance.

### R2. Ids

(Source: `Technology.UPGRADE_TREES`; `create_research_panel` for group titles;
`hub/decisions.md`, "Display names and internal ids are distinct".)

| Category id | Display name |
|---|---|
| `WEAPONS` | Weapons |
| `DEFENSIVE` | Defensive |
| `SPECIAL` | Special Projects |

| Group id | Category | Group title |
|---|---|---|
| `QUANTUM_SPY` | `WEAPONS` | Quantum |
| `STEALTH_PROBE` | `WEAPONS` | Stealth |
| `RELATIVISTIC_STRIKE` | `WEAPONS` | Relativistic |
| `DIMENSIONAL_COLLAPSE` | `WEAPONS` | Dimensional |
| `CORE_SYSTEMS` | `DEFENSIVE` | Core Systems |
| `UNIQUE_SIGNALS` | `SPECIAL` | Unique Signals |

A weapon's group id is the id of the weapon itself.

**An upgrade is identified by its group id and its upgrade id together.** The
upgrade id alone is not enough: `LOGISTICS` is in four groups. The category
follows from the group. Upgrade ids are in R3. Wherever the queue, the unlocked
set, the bought set or a rule names an upgrade, it uses the pair, never a display
name.

Compare pairs by value. In GDScript an array of the two ids works as a dictionary
key; two equal `RefCounted` objects would count as different.

`BASIC` (display name "Basic") is a marker that every group counts as bought from
the start (`Technology.__init__`). It is not an upgrade: it is not in the tree,
has no button, and cannot be researched or bought. A prerequisite of `BASIC` is
therefore always met.

### R3. The upgrade tree

(Source: `Technology.UPGRADE_TREES`.)

Sixteen upgrades, in the prototype's display order. The tree is constant data and
no rule ever changes it. A prerequisite is always in the same group. A dash means
the prototype's entry does not have that field.

| Category | Group | Upgrade id | Display name | Research cost (RP) | Upgrade cost (UP) | Prerequisite | `cost_reduction` | `effectiveness_bonus` | `detection_multiplier` | `stability_multiplier` | `hidden` |
|---|---|---|---|---|---|---|---|---|---|---|---|
| `WEAPONS` | `QUANTUM_SPY` | `LOGISTICS` | Logistics | 6 | 95 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `QUANTUM_SPY` | `ADVANCED` | Advanced | 10 | 150 | `BASIC` | — | 10 | 0.9 | — | — |
| `WEAPONS` | `QUANTUM_SPY` | `SINGULARITY` | Singularity | 25 | 400 | `ADVANCED` | — | 20 | 0.8 | — | — |
| `WEAPONS` | `STEALTH_PROBE` | `LOGISTICS` | Logistics | 5 | 85 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `STEALTH_PROBE` | `CLOAKED` | Cloaked | 8 | 100 | `BASIC` | — | 8 | 0.75 | — | — |
| `WEAPONS` | `STEALTH_PROBE` | `PHANTOM` | Phantom | 20 | 300 | `CLOAKED` | — | 15 | 0.5 | — | — |
| `WEAPONS` | `RELATIVISTIC_STRIKE` | `LOGISTICS` | Logistics | 4 | 70 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `RELATIVISTIC_STRIKE` | `PRECISION` | Precision | 5 | 80 | `BASIC` | — | 12 | 0.85 | — | — |
| `WEAPONS` | `RELATIVISTIC_STRIKE` | `SILENT` | Silent | 15 | 200 | `PRECISION` | — | 5 | 0.6 | — | — |
| `WEAPONS` | `DIMENSIONAL_COLLAPSE` | `LOGISTICS` | Logistics | 8 | 120 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `DIMENSIONAL_COLLAPSE` | `VOID` | Void | 15 | 200 | `BASIC` | — | 12 | — | 0.85 | — |
| `WEAPONS` | `DIMENSIONAL_COLLAPSE` | `OBLIVION` | Oblivion | 30 | 500 | `VOID` | — | 18 | — | 0.7 | — |
| `DEFENSIVE` | `CORE_SYSTEMS` | `IMPROVED_CLOAKING` | Improved Cloaking | 12 | 200 | `BASIC` | — | — | — | — | — |
| `DEFENSIVE` | `CORE_SYSTEMS` | `ADVANCED_DECOYS` | Advanced Decoys | 18 | 250 | `IMPROVED_CLOAKING` | — | — | — | — | — |
| `DEFENSIVE` | `CORE_SYSTEMS` | `EMERGENCY_TELEPORT` | Emergency Teleport | 35 | 600 | `ADVANCED_DECOYS` | — | — | — | — | — |
| `SPECIAL` | `UNIQUE_SIGNALS` | `DECODE_GHOST_SIGNAL` | Decode Ghost Signal | 1 | 50 | `BASIC` | — | — | — | — | true |

A missing `cost_reduction` or `effectiveness_bonus` counts as 0, a missing
multiplier as 1.0, and a missing `hidden` as false. The three Core Systems
upgrades have no effect values in the tree; what they do is in R12.

The tooltip text of each, word for word:

| Group | Upgrade id | `tooltip` |
|---|---|---|
| `QUANTUM_SPY` | `LOGISTICS` | Streamlines entangled particle deployment. Reduces Quantum Spy resource cost by 18%. |
| `QUANTUM_SPY` | `ADVANCED` | Enhanced quantum arrays: +10% effectiveness, −10% detection on use, sharper intel. |
| `QUANTUM_SPY` | `SINGULARITY` | Singularity emitters: +20% effectiveness (stacks), −20% detection, elite suppression. |
| `STEALTH_PROBE` | `LOGISTICS` | Pre-positioned probe caches. Reduces Stealth Probe resource cost by 18%. |
| `STEALTH_PROBE` | `CLOAKED` | Masked probes: +8% effectiveness, −25% detection, improved survey intel. |
| `STEALTH_PROBE` | `PHANTOM` | Phantom profile: +15% effectiveness (stacks), −50% detection, deep recon intel. |
| `RELATIVISTIC_STRIKE` | `LOGISTICS` | Mass-driver prefetch lanes. Reduces Relativistic Strike resource cost by 18%. |
| `RELATIVISTIC_STRIKE` | `PRECISION` | Precision fire control: +12% strike effectiveness, −15% detection spike. |
| `RELATIVISTIC_STRIKE` | `SILENT` | Silent launch: +5% effectiveness (stacks), −40% detection on strikes. |
| `DIMENSIONAL_COLLAPSE` | `LOGISTICS` | Stabilized void projectors with reclaimed exotic matter. Reduces Dimensional Collapse cost by 18%. |
| `DIMENSIONAL_COLLAPSE` | `VOID` | Void tuning: +12% effectiveness, −15% universe stability damage. |
| `DIMENSIONAL_COLLAPSE` | `OBLIVION` | Oblivion yield: +18% effectiveness (stacks), −30% stability damage. |
| `CORE_SYSTEMS` | `IMPROVED_CLOAKING` | Reduces detection gained from offensive actions by 10%. |
| `CORE_SYSTEMS` | `ADVANCED_DECOYS` | Unlocks construction of high-energy decoys that can absorb Hunter strikes. |
| `CORE_SYSTEMS` | `EMERGENCY_TELEPORT` | One-time emergency displacement — breaks Hunter lock at a loyalty cost. |
| `UNIQUE_SIGNALS` | `DECODE_GHOST_SIGNAL` | Decode the repeating echo from the destroyed system. |

The minus sign is "−" (U+2212), not a hyphen, and the dash is "—" (U+2014).
"Pre-positioned", "Mass-driver", "high-energy" and "One-time" have ordinary
hyphens.

### R4. Points and income

(Source: `ResearchSystem.__init__`, `GameState.__init__`, `_process_turn_events`,
`start_new_game`.)

- A new game has 5.0 RP and 30.0 UP.
- At the start of **every** turn, 0.5 RP and 8.0 UP are added. This includes turn 1, turns with a Hunter and turns with an anomaly.
- New Game starts turn 1 at once, so the first amounts the player sees are **5.5 RP and 38.0 UP**.
- With nothing spent and no other income, turn `t` shows 5 + 0.5·`t` RP and 30 + 8·`t` UP.
- There is no upper limit on either.
- An action that does not start a new turn (reconnaissance, a strike that fails and leaves its choice pending, research, buying) brings no income.

Other income belongs elsewhere: UP from salvage (`weapons.md`), and RP from the
frequency analyzer (`DECIPHER_SUCCESS_RP`, Stage 2).

The panel and header show both to one decimal place:
`Research Points (RP): {rp}` and `Upgrade Points: {up}`.

**The slow arrival of RP is intended for now.** The whole tree costs 217 RP and
3,400 UP. `hub/decisions.md` ("Oddities kept for now") keeps these numbers; do
not adjust them.

### R5. What a game holds

(Source: `ResearchSystem.__init__`, `Technology.__init__`, `_init_game_state`.)

| State | At New Game |
|---|---|
| Research points | 5.0, before turn 1's income |
| Upgrade points | 30.0, before turn 1's income |
| Item in progress (one upgrade or none) | none |
| Progress of that item, in turns | 0 |
| Queue: upgrades waiting, in order | empty |
| Unlocked: the set of researched upgrades | empty |
| Bought: the set of bought upgrades | empty (each group's `BASIC` counts as bought) |
| Revealed: the set of hidden upgrades revealed | empty |

All of it belongs to the game in progress, and New Game resets all of it. An
upgrade is **hidden** when its data says `hidden: true` and it is not in this
game's revealed set.

An upgrade stays in the unlocked set after it is bought, as in the prototype.
Nothing ever leaves the unlocked, bought or revealed sets during a game.

### R6. Queueing research

(Source: `queue_research_action`, `ResearchSystem.queue_research`,
`_start_next_research`; the conditions from `_update_research_ui`, see R11.)

The action takes one upgrade. The checks are made in this order and the first
that applies refuses it:

| # | Refused when | Suggested reason id | Log line |
|---|---|---|---|
| 1 | the game is over | `GAME_OVER` | none |
| 2 | there is no such upgrade in the tree (this includes `BASIC`) | `UNKNOWN_UPGRADE` | none |
| 3 | it is hidden | `HIDDEN` | none |
| 4 | it is bought | `ALREADY_BOUGHT` | none |
| 5 | it is unlocked | `ALREADY_RESEARCHED` | none |
| 6 | it is in progress or in the queue | `ALREADY_QUEUED` | none |
| 7 | its prerequisite is not bought | `PREREQUISITE_NOT_BOUGHT` | none |
| 8 | RP are less than its research cost | `NOT_ENOUGH_RESEARCH_POINTS` | `Not enough research points!` |

A refused action changes nothing except for the log line in check 8. RP exactly
equal to the cost are enough.

If none applies, in this order:

1. Add the upgrade to the end of the queue.
2. Take its research cost from the RP. The whole cost is paid now, whether or not research on it starts now.
3. If nothing is in progress, take the first item from the queue, make it the item in progress, and set its progress to 0.
4. Log `Queued research: {display name}`. This is logged even when research started at once.

The queue has no length limit. Nothing can be cancelled, reordered or refunded.
The upgrade cost plays no part in queueing.

Because check 7 needs the prerequisite **bought**, not merely researched, an
upgrade and its prerequisite can never be in the queue together.

### R7. Progress and completion

(Source: `_process_turn_events`, `ResearchSystem.update_research`.)

Once at the start of every turn, straight after that turn's income (R4) and
before anything to do with Hunters, detection or stability:

1. If nothing is in progress, stop.
2. Add 1 to the progress.
3. If the progress is less than `RESEARCH_COMPLETION_TURNS` (3), stop.
4. Put the item in the unlocked set. Nothing is in progress now.
5. If the queue is not empty, take its first item, make it the item in progress, and **set its progress to 0**. It gains no progress this turn.
6. Log `Research complete: {display name}. Ready to purchase.`

At most one item completes on a turn. If the turn also logs its income line
(`turn_and_endings.md`), that comes before the completion line.

Every new turn counts, however it came about: after a strike, no action, an
anomaly's choice, a failed-strike choice or an emergency teleport, and with a
Hunter on the scope.

**When it completes.** Research queued on turn `T`:

- With nothing in progress, it completes at the start of turn **`T` + 3** and can be bought on that turn.
- With an item in progress, it waits. Each waiting item completes exactly 3 turns after the one before it. So of several items queued together on turn `T` with nothing in progress, the `n`th completes at the start of turn `T` + 3`n`.
- Queued on the very turn another item completed, with nothing else waiting, it starts on that turn. No time is lost compared with having queued it earlier.

**Example.** A new game in which the player spends nothing before turn 8, queues
the Relativistic Strike's Logistics (4 RP, 70 UP) and then Precision (5 RP, 80
UP) on turn 8, buys each as soon as possible, and gets no salvage. "Turn 8,
after" is the same turn after the player has queued both, and so on.

| Moment | RP | UP | In progress | Progress | Queue | What happened |
|---|---|---|---|---|---|---|
| Turn 8, start | 9.0 | 94.0 | none | — | empty | income |
| Turn 8, after | 0.0 | 94.0 | Logistics | 0 | Precision | both queued, 9 RP paid; Logistics started at once |
| Turn 9, start | 0.5 | 102.0 | Logistics | 1 | Precision | |
| Turn 10, start | 1.0 | 110.0 | Logistics | 2 | Precision | |
| Turn 11, start | 1.5 | 118.0 | Precision | 0 | empty | **Logistics completes** (`T` + 3); Precision starts |
| Turn 11, after | 1.5 | 48.0 | Precision | 0 | empty | Logistics bought for 70 UP; its effect begins |
| Turn 12, start | 2.0 | 56.0 | Precision | 1 | empty | |
| Turn 13, start | 2.5 | 64.0 | Precision | 2 | empty | |
| Turn 14, start | 3.0 | 72.0 | none | — | empty | **Precision completes** (`T` + 6); 72 UP is less than 80, so it cannot be bought yet |
| Turn 15, start | 3.5 | 80.0 | none | — | empty | |
| Turn 15, after | 3.5 | 0.0 | none | — | empty | Precision bought with exactly 80 UP |

### R8. Completion has no effect by itself

(Source: `update_research` adds only to `unlocked_for_purchase`; every effect
reads `purchased_upgrades`.)

An unlocked upgrade that has not been bought changes nothing but its own state:
no combined value in R10, nothing in R12, and it does not count as the
prerequisite of another upgrade.

### R9. Buying an upgrade

(Source: `purchase_upgrade_action`, `Technology.apply_upgrade`; the conditions
from `_update_research_ui`, see R11.)

The action takes one upgrade. The checks, in order:

| # | Refused when | Suggested reason id | Log line |
|---|---|---|---|
| 1 | the game is over | `GAME_OVER` | none |
| 2 | there is no such upgrade in the tree (this includes `BASIC`) | `UNKNOWN_UPGRADE` | none |
| 3 | it is hidden | `HIDDEN` | none |
| 4 | it is bought | `ALREADY_BOUGHT` | none |
| 5 | it is not unlocked | `NOT_RESEARCHED` | none |
| 6 | its prerequisite is not bought | `PREREQUISITE_NOT_BOUGHT` | none |
| 7 | UP are less than its upgrade cost | `NOT_ENOUGH_UPGRADE_POINTS` | `Not enough Upgrade Points to purchase this.` |

A refused action changes nothing except for the log line in check 7. UP exactly
equal to the cost are enough.

If none applies, in this order:

1. Take the upgrade cost from the UP.
2. Put the upgrade in the bought set.
3. Log `Purchased upgrade: {display name}`.
4. If it is `DECODE_GHOST_SIGNAL`, do what R13 says.

The effect begins at once, on the current turn and for the signal already on the
scope: the next cost, effectiveness or multiplier worked out uses it. Buying
starts no turn and makes no ending check.

**When the player may research and buy.** At any moment of a game that is not
over, including while an anomaly's choice or a failed-strike choice is waiting,
and with a Hunter on the scope. (`_update_ui` hides the weapon buttons in the
first two cases and leaves the research buttons working.)

### R10. How effects combine

(Source: `Technology.weapon_cost_reduction`, `weapon_effectiveness_bonus`,
`weapon_detection_multiplier`, `dimensional_stability_multiplier`.)

For each weapon, over the **bought** upgrades in that weapon's own group:

| Combined value | How | With none bought |
|---|---|---|
| Cost reduction | sum of `cost_reduction`, then at most 0.55 | 0.0 |
| Effectiveness bonus | sum of `effectiveness_bonus`, with no cap of its own | 0 |
| Detection multiplier | product of `detection_multiplier` | 1.0 |
| Stability multiplier (Dimensional Collapse only) | product of `stability_multiplier` | 1.0 |

An upgrade never affects another weapon. The four functions return these values
unrounded. "No action" is not a weapon with a group; its values are those of
"none bought".

Every combination that the prerequisites allow, leaving out Logistics, which
changes only the cost reduction (0.18 with it, 0 without it):

| Weapon | Bought | Effectiveness bonus | Detection multiplier | Stability multiplier |
|---|---|---|---|---|
| Quantum Spy | Advanced | 10 | 0.9 | — |
| Quantum Spy | Advanced, Singularity | 30 | 0.72 | — |
| Stealth Probe | Cloaked | 8 | 0.75 | — |
| Stealth Probe | Cloaked, Phantom | 23 | 0.375 | — |
| Relativistic Strike | Precision | 12 | 0.85 | — |
| Relativistic Strike | Precision, Silent | 17 | 0.51 | — |
| Dimensional Collapse | Void | 12 | 1.0 | 0.85 |
| Dimensional Collapse | Void, Oblivion | 30 | 1.0 | 0.595 |

**With every upgrade bought:**

| Weapon | Cost reduction | Effectiveness bonus | Detection multiplier (R10) | The same with Improved Cloaking (R12) | Stability multiplier |
|---|---|---|---|---|---|
| Quantum Spy | 0.18 | 30 | 0.72 | 0.648 | — |
| Stealth Probe | 0.18 | 23 | 0.375 | 0.3375 | — |
| Relativistic Strike | 0.18 | 17 | 0.51 | 0.459 | — |
| Dimensional Collapse | 0.18 | 30 | 1.0 | 0.9 | 0.595 |

The cap of 0.55 is never reached with this tree, since each weapon has one cost
reduction of 0.18. It is there for a later change of the data.

Where the values go (`weapons.md` has the full formulas):

- **Cost** = the target's cost × (1 − cost reduction), not rounded. (`_compute_weapon_cost`)
- **Effectiveness** = the target's effectiveness, already kept within 0 to 100, plus the bonus, then at most 100. (`_compute_weapon_cost`)
- **Rolled detection increase** = the rolled base × the detection multiplier × 0.9 if Improved Cloaking is bought, then the fraction is dropped **once, at the end**. (`use_weapon`)
- **Universe stability damage** = the rolled base × the stability multiplier, the fraction dropped, then at least 1. (`use_weapon`)

The rolled detection increase, for each base the prototype can roll (8 is for the
Stealth Probe only):

| Weapon, with every upgrade in its group | Base 30 | Base 10 | Base 8 | 30, with Cloaking | 10, with Cloaking | 8, with Cloaking |
|---|---|---|---|---|---|---|
| Quantum Spy | 21 | 7 | — | 19 | 6 | — |
| Stealth Probe | 11 | 3 | 3 | 10 | 3 | 2 |
| Relativistic Strike | 15 | 5 | — | 13 | 4 | — |
| Dimensional Collapse | 30 | 10 | — | 27 | 9 | — |

### R11. States, labels, and where the prototype held the conditions

(Source: `_update_research_ui`.)

For the interface, the rules return one state for each upgrade. The states are
tested in this order and the first that fits is the answer:

| # | State id | When | Button label | Button works? | Tooltip status |
|---|---|---|---|---|---|
| 1 | `HIDDEN` | hidden | no button | — | — |
| 2 | `BOUGHT` | bought | `✓ {name}` | no | Status: Installed |
| 3 | `READY_TO_BUY` | unlocked, prerequisite bought | `{name} · {upgrade cost} UP` | buys, if UP ≥ upgrade cost | Status: Ready to purchase |
| 4 | `UNLOCKED_NEEDS_PREREQUISITE` | unlocked, prerequisite not bought | `{name} (←{prerequisite name})` | no | Status: Prerequisite not met |
| 5 | `IN_RESEARCH` | in progress or in the queue | `{name} …` | no | Status: Research in progress |
| 6 | `NEEDS_PREREQUISITE` | prerequisite not bought | `{name} · {research cost} RP` | no | Status: Prerequisite not met |
| 7 | `NOT_ENOUGH_RP` | RP < research cost | `{name} · {research cost} RP` | no | Status: Insufficient RP |
| 8 | `AVAILABLE` | none of the above | `{name} · {research cost} RP` | queues | Status: Available to research |

- The prototype has one label for states 6, 7 and 8; only the tooltip tells them apart. It makes the tests twice, once for the label and once for the tooltip, and the two agree with the single order above.
- State 5 does not tell the item in progress from one that is waiting. The status line does.
- State 3 does not say whether the player can afford it. The interface compares UP with the cost, or disables the button; the tooltip status is the same either way.
- State 4 cannot arise in play: queueing needs the prerequisite bought, and nothing is ever un-bought. Keep it, so that a test that sets the state directly, or later data, gets a sensible answer.
- Costs are shown as whole numbers.
- When the game is over, the states stay as they are and both actions are refused.

**Rules, not buttons.** In the prototype the functions `queue_research` and
`purchase_upgrade_action` check only the points. Everything else is enforced by
which buttons are visible, enabled and connected. Here each condition is a rule
that refuses the action (`hub/decisions.md`: the interface "does not implement
rules"):

| Condition | Where the prototype held it | Now |
|---|---|---|
| Not hidden | `btn.setVisible(False)` in `_update_research_ui` | R6 check 3, R9 check 3 |
| Not already bought | disabled "✓" button. `apply_upgrade` also returns `False`, but the caller ignores that after taking the UP. | R6 check 4, R9 check 4 |
| To queue: not already unlocked | the button buys instead of queueing | R6 check 5 |
| To queue: not in progress or waiting | disabled "…" button | R6 check 6 |
| To queue: prerequisite bought | `setEnabled(... and prereq_met)` | R6 check 7 |
| To queue: enough RP | `queue_research`, and `setEnabled` | R6 check 8 |
| To buy: unlocked | only an unlocked button is connected to buying | R9 check 5 |
| To buy: prerequisite bought | disabled "(←…)" button | R9 check 6 |
| To buy: enough UP | `purchase_upgrade_action`, and `setEnabled` | R9 check 7 |
| Game not over | nowhere; the overlay covers the screen | R6 and R9 check 1 |

The interface may still disable buttons, but it decides from the state and the
points the rules return.

**The status line** (rules return the item, the progress and the queue):

- In progress: `Researching: {name} ({progress}/3)`, the progress being 0, 1 or 2. With nothing in progress: `Idle`.
- Waiting items: `Queue: {name}, {name}`, in order, without the item in progress. With none: `Queue: —`.

**The tooltip** (`Technology.upgrade_tooltip`) is these lines, each only if the
upgrade has the value, then a blank line and the status from the table:

1. The `tooltip` text
2. `Research: {research cost} RP · Purchase: {upgrade cost} UP`
3. `Requires: {prerequisite name}`, which is `Requires: Basic` for `BASIC`
4. `Cost reduction: {percent}%`, a whole number: 18
5. `Effectiveness: +{bonus}% (when installed)`
6. `Detection on use: ×{multiplier}`, two decimals: 0.90
7. `Stability damage: ×{multiplier}`, two decimals: 0.85

The roadmap leaves most tooltips out of Stage 1. The tooltip texts still go into
the data now.

### R12. The three defensive technologies

(Source: `use_weapon`, `_update_internal_security_ui`, `build_decoy`,
`emergency_teleport`.)

| Bought | What changes |
|---|---|
| Improved Cloaking | The rolled detection increase of **all four** weapons, reconnaissance included, is multiplied by 0.9 as well (R10). |
| Advanced Decoys | The player may build decoys. It gives none by itself. Without it, building a decoy is refused. |
| Emergency Teleport | The player may use the emergency teleport, once per game. Buying it does not use it. Without it, the teleport is refused. |

Improved Cloaking does not touch any flat rise in detection: the 20 for a failed
action against a threat, the rises in the failed-strike choice, those from
anomalies, and the drift from low internal stability. The same is true of each
weapon's own detection multiplier.

The costs, effects and other conditions of decoys and the teleport are in
`internal_security.md`. In the prototype `build_decoy` and `emergency_teleport` do
not check the upgrade; only the presence of their buttons does. The refusal is a
rule here too, and `internal_security.md` gives its place among the other checks.

### R13. Decode Ghost Signal

(Source: `_init_game_state`, `handle_event_choice` for the reveal,
`purchase_upgrade_action`; `hub/decisions.md`, "Special projects are per game".)

- It is hidden at the start of every game. While hidden it cannot be queued or bought and has no button.
- One operation reveals it, by adding it to the game's revealed set (R5). `anomalies.md` says when that is called and what is logged. Revealing costs nothing, queues nothing, and does nothing if it is already revealed, at whatever stage its research is.
- Once revealed it stays revealed until New Game, and it is researched and bought like any other upgrade: 1 RP, three turns, 50 UP.
- **The revealed set belongs to the game, never to the tree data.** New Game hides it again.
- Buying it does the following after step 3 of R9:
  1. Log `The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked.`
  2. Add 1 to the threats remaining.

It has no other effect: nothing is gained and no Hunter appears. The added threat
is only a higher number of latent threats. It happens once per game, since an
upgrade cannot be bought twice.

## Numbers

Constants belong in `scripts/sim/balance.gd`. The upgrade tree of R3 is data; all
of its values and tooltips are in R3 and are not repeated here (source:
`Technology.UPGRADE_TREES`).

| Name | Value | Prototype source |
|---|---|---|
| `RESEARCH_COMPLETION_TURNS` | 3 | `GameConstants` |
| `RESEARCH_POINTS_PER_TURN` | 0.5 | `GameConstants` |
| `UPGRADE_POINTS_PER_TURN` | 8.0 | `GameConstants` |

Proposed names for numbers written inline:

| Proposed name | Value | Prototype source |
|---|---|---|
| `INITIAL_RESEARCH_POINTS` | 5.0 | `ResearchSystem.__init__`, `available_points` |
| `INITIAL_UPGRADE_POINTS` | 30.0 | `GameState.__init__`, `upgrade_points` |
| `MAX_COST_REDUCTION` | 0.55 | `Technology.weapon_cost_reduction` |
| `IMPROVED_CLOAKING_DETECTION_MULTIPLIER` | 0.9 | `use_weapon` |
| `GHOST_PROJECT_THREATS_ADDED` | 1 | `purchase_upgrade_action` |

Log lines:

| When | Text | Prototype source | Colour, for the interface |
|---|---|---|---|
| Queued | Queued research: {name} | `queue_research_action` | blue |
| Too few RP | Not enough research points! | `queue_research_action` | red |
| Completed | Research complete: {name}. Ready to purchase. | `_process_turn_events` | green |
| Bought | Purchased upgrade: {name} | `purchase_upgrade_action` | gold |
| Too few UP | Not enough Upgrade Points to purchase this. | `purchase_upgrade_action` | red |
| Ghost project bought | The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked. | `purchase_upgrade_action` | red, bold |

Characters in labels: "·" U+00B7, "✓" U+2713, "←" U+2190, "…" U+2026, "×"
U+00D7, "—" U+2014.

## Edge cases

1. **Same name, different upgrade.** All four Logistics can be in the queue at once. Buying one leaves the other three as they were.
2. **Queued twice.** The second attempt is refused by R6 check 6 and costs nothing. In the prototype only the disabled button prevents a second payment.
3. **Exact amounts.** Points of exactly the cost are enough and leave 0.0. The 5.5 RP of turn 1 pay for one weapon upgrade of cost 4 or 5 and no more.
4. **Points can never go below zero**, since every payment is checked first.
5. **A prerequisite researched but not bought** still blocks the next upgrade.
6. **A failed-strike choice is pending.** The player may buy a Dimensional Collapse upgrade at that moment, and the emergency collapse then uses it: `handle_failure_choice` and `use_weapon` work out cost and effectiveness afresh.
7. **Effectiveness above 100.** The sum is cut to 100, so a bonus is partly or wholly wasted on an easy target. The Dimensional Collapse starts at 100, so its bonus matters only against powerful or advanced targets.
8. **A hive mind and the Quantum Spy.** The target's effectiveness is 0 and the bonus is added after that, so in the prototype Advanced makes it 10 and Singularity 30, and the spy is no longer refused. What to do about it is for `weapons.md`.
9. **Small detection rolls can round away part of an upgrade.** The fraction is dropped after all multipliers, so a base of 10 with Cloaked and with Cloaked plus Cloaking gives 7 and 6.
10. **Research completes on the turn the game ends.** Research is processed before the ending checks (`next_turn`), so the completion line can appear just before an ending. Nothing can then be bought.
11. **The ghost signal appears again** after its project is revealed, in research, unlocked or bought. Its state does not change.
12. **Buying the ghost project with one threat left** makes it two. With the pause between signals gone from the rules (`hub/decisions.md`), a strike that destroys the last threat leads straight into the next turn and its ending check, so the project cannot be bought in between to undo a victory.
13. **Tooltips that promise more than the rules do.** "Sharper intel", "improved survey intel", "deep recon intel" and "elite suppression" match nothing in the prototype. Keep the words; add no effect.
14. **Improved Cloaking says "offensive actions"** but applies to reconnaissance too.
15. **An empty Special Projects category.** While the ghost project is hidden the category has nothing to show. The prototype draws the empty boxes; `main_screen.md` decides.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
set RP, UP, turn number, detection and threats remaining; put an upgrade directly
into the unlocked, bought or revealed set; put a signal on the scope with every
field set; start the next turn directly; and read all the state in R5, the state
of R11, the combined values of R10, the reason for a refusal and the log lines
with their turn numbers. No scene is needed.

**Chance.** Nothing here uses it, so no seed has to be searched for. Where a test
starts turns, use a fixed seed, start each turn directly, and keep detection at 0
so that no Hunter arrives, unless the test sets one. An anomaly may arrive; it
changes nothing that is checked. Tests of actions also check that `rng.state` is
the same after as before.

"Strike Logistics" means `RELATIVISTIC_STRIKE` with `LOGISTICS`, and so on.
"Unchanged" means RP, UP, item in progress, progress, queue, the three sets and
the threats remaining.

| Test | Rule | Set up and do | Expect |
|---|---|---|---|
| T1 | R2, R3 | Read the tree | 16 entries, 12 + 3 + 1 by category; every cost, prerequisite, effect value, `hidden` flag, display name and tooltip equal to R3; no other fields; every prerequisite is `BASIC` or in the same group; costs add up to 217 RP and 3,400 UP |
| T2 | R2 | 23 RP; queue all four Logistics | All accepted, RP 0.0. After the strike's is made bought: only the Relativistic Strike's cost reduction is 0.18 and the other three Logistics are not bought. |
| T3 | R2 | Queue and buy `BASIC` in a group | Both refused, `UNKNOWN_UPGRADE`; unchanged |
| T4 | R4 | New game; then start turns 2 to 10 | RP 5.5 and UP 38.0 on turn 1; RP 10.0 and UP 110.0 on turn 10 |
| T5 | R4 | Start one turn with an active Hunter with 5 turns left; another with an anomaly arriving, by a seed found as in `anomalies.md` | RP up by 0.5 and UP by 8.0 each time |
| T6 | R5 | Set RP and UP to 100; queue two, unlock one, buy one, reveal the ghost project; New Game | On turn 1: RP 5.5, UP 38.0, nothing in progress, progress 0, and the queue and all three sets empty; every combined value is that of "none bought" |
| T7 | R6 | 9.0 RP; queue Strike Logistics, then Precision | RP 5.0, then 0.0; Logistics in progress at 0; queue is Precision only; two "Queued research" lines; turn number unchanged |
| T8 | R6 | Queue Strike Logistics with RP 3.5, then with RP 4.0 | First refused, `NOT_ENOUGH_RESEARCH_POINTS`, with its log line, otherwise unchanged; then accepted, RP 0.0 |
| T9 | R6 | 100 RP. Try to queue: (a) the item in progress; (b) an item in the queue; (c) an unlocked one; (d) a bought one; (e) Strike Silent with nothing bought; (f) Silent with Precision unlocked but not bought; (g) the hidden ghost project; (h) Strike Logistics when the game is over | Refused with `ALREADY_QUEUED` twice, `ALREADY_RESEARCHED`, `ALREADY_BOUGHT`, `PREREQUISITE_NOT_BOUGHT` twice, `HIDDEN`, `GAME_OVER`; no log line; unchanged. All but the points checks are absent from the prototype's functions. |
| T10 | R6 | As (f), then buy Precision and queue Silent | Accepted |
| T11 | R7 | The example in R7, from a new game to turn 15 | Every row of the table: RP, UP, item in progress, progress, queue. Completion lines carry turns 11 and 14. Buying Precision on turn 14 is refused, `NOT_ENOUGH_UPGRADE_POINTS`; on turn 15 it is accepted. |
| T12 | R7 | 100 RP; queue three items on turn 5 | They complete on turns 8, 11 and 14, in the order queued; at most one a turn |
| T13 | R7 | Queue A on turn 5; queue B on turn 7; in a second game queue B on turn 8 instead, after A completes | B completes on turn 11 in both |
| T14 | R7 | Queue on turn 5, then put an active Hunter with 9 turns left on the scope and start three turns | Completes on turn 8 all the same |
| T15 | R7 | Queue on turn 5, then make an accepted reconnaissance, as in `reconnaissance.md` | Progress still 0; RP unchanged |
| T16 | R8 | Unlock all 16 without buying | Every combined value as with none bought; building a decoy and the teleport refused; threats remaining unchanged |
| T17 | R9 | Strike Logistics unlocked; buy with UP 69.0, then 70.0 | First refused, `NOT_ENOUGH_UPGRADE_POINTS`, with its log line, otherwise unchanged; then accepted, UP 0.0, line `Purchased upgrade: Logistics` |
| T18 | R9 | 10,000 UP. Try to buy: (a) one neither queued nor unlocked; (b) one in progress; (c) one already bought; (d) Silent unlocked, Precision not bought (state set directly); (e) the hidden ghost project, put in the unlocked set directly; (f) an unlocked one when the game is over | Refused with `NOT_RESEARCHED` twice, `ALREADY_BOUGHT`, `PREREQUISITE_NOT_BOUGHT`, `HIDDEN`, `GAME_OVER`; no log line; unchanged. In (c) the UP are not taken, as the prototype's function would. |
| T19 | R9 | Strike Logistics unlocked, signal at distance 50 on the scope; read the strike's cost, buy, read it again | 80.0, then 65.6 (tolerance 0.0001); same signal, same turn number |
| T20 | R9 | With a failed-strike choice pending, then with an anomaly's choice waiting: queue one upgrade and buy another | All accepted; the choice is still waiting |
| T21 | R10 | Each weapon with each row of the combinations table, with and without Logistics | The values in the table, multipliers to a tolerance of 0.0001; the other weapons at "none bought" |
| T22 | R10 | Every upgrade bought | The values in "With every upgrade bought" |
| T23 | R10 | Run the cost-reduction sum on test data with four reductions of 0.18 | 0.55, not 0.72 |
| T24 | R10, R12 | Work out the detection increase from bases 30, 10 and 8 as in the last table of R10 | The whole numbers in the table. The spy's 19 and the probe's 10, both for base 30 with Cloaking, catch dropping the fraction before Cloaking is applied, which would give 18 and 9. |
| T25 | R10, R12 | Any seed. Turn 6, detection 0, internal stability 80, resources 850. A signal that is not a civilization, powerful, trait Fragile only, distance 0. Collapse with Void bought; then in a fresh game with Improved Cloaking bought too | Effectiveness is 100 − 30 + 25 = 95, then 100 with Void, so it always succeeds, and a powerful target always gives a base of 30. Detection 30, then 27. Universe stability falls by 4 to 12. |
| T26 | R11 | Put Strike Silent, or another upgrade where needed, into each of the eight states by setting the state directly | The state id of each. Then the order: hidden and bought gives `HIDDEN`; bought and unlocked gives `BOUGHT`; prerequisite not bought and too few RP gives `NEEDS_PREREQUISITE`. |
| T27 | R11 | Read the in-progress item, progress and queue: idle; one item; three items after one turn | Nothing, 0, empty; the item, 0, empty; the first item, 1, the other two in order |
| T28 | R12 | Improved Cloaking bought; Hostile target and a failed action fixed as in `reconnaissance.md` | Detection rises by the full 20 |
| T29 | R12 | Hunter active, resources 850: build a decoy and use the teleport without the upgrades, then buy each and try again | Refused, then accepted. Buying Advanced Decoys leaves the decoys at 0; buying Emergency Teleport leaves the Hunter active. |
| T30 | R12, R5 | Buy Advanced Decoys, build one, New Game, then try to build | Refused. Fails on the prototype, whose button stays. |
| T31 | R13 | New game, 100 RP: read the state, try to queue; reveal; queue | `HIDDEN`, refused; then `AVAILABLE`; accepted, RP down by 1; unlocked three turns later |
| T32 | R13 | **Second game.** Reveal the ghost project and, in a second run of the test, also research and buy it; New Game | State `HIDDEN`; queueing refused; not unlocked, not bought. The tree data still says `hidden: true`. |
| T33 | R13 | Two game objects at once: create A, reveal in A, then create B | Revealed in A, `HIDDEN` in B. Fails on the prototype's class-level table. |
| T34 | R13 | Ghost project revealed and unlocked, UP 50.0, threats remaining 10; buy it, then try again | UP 0.0, threats 11; the "Purchased upgrade" line, then the Nemesis line; no Hunter. The second try is refused and the threats stay 11. |
| T35 | R13 | Reveal twice; reveal after buying | State unchanged by the second reveal, and still `BOUGHT` |
| T36 | R1 | Collect the log lines from T11, T8, T17 and T34; compare `rng.state` before and after each queue and buy action | No line contains `<` or `[`; the texts match "Numbers" exactly; `rng.state` unchanged |
| T37 | Numbers | None needed | Each constant equals the tables |

## Differences from the prototype

1. **What is revealed belongs to the game** (R5, R13). (`hub/decisions.md`, "Special projects are per game".) The prototype keeps the flag in the class-level tree. The copy in `reference/` does set the flag back in `_init_game_state`, so a plain New Game there already hides the project again; the shared table is still wrong, since one game changes another's (T33).
2. **Every condition is a rule that refuses the action**, not the state of a button (R6, R9, R11). (`hub/decisions.md`, "Rules and interface are separate".) A player of the prototype could not tell.
3. **Nothing can be researched or bought once the game is over.** The prototype's functions do not check. (`hub/decisions.md`, "An ending stops the game".)
4. **Building a decoy needs Advanced Decoys in the current game.** In the prototype the "Build Decoy" button, once made, is never removed, so it carries over to the next game without the upgrade (`_update_internal_security_ui`). New Game resets what is bought, so the upgrade is needed again.
5. **Upgrades are identified by ids**, a group and an upgrade together. The prototype uses display names, and recognises the ghost project by its name alone. (`hub/decisions.md`, "Display names and internal ids are distinct".)
6. **Plain values instead of HTML**; the words are the prototype's. (`hub/decisions.md`, "Rules never return markup".)
7. **Progress is 0 when nothing is in progress.** The prototype leaves it at 3 after the last item, where nothing reads it.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **`Purchased upgrade: Logistics` does not say which weapon**, and neither do the other lines or the queue. Default: keep the prototype's words. The rules return the group too, so the interface could add it later.
2. **Should refusals other than too few points say anything?** Default: no log line, only a reason returned, since the prototype has no words for them.
3. **Should the queue allow an upgrade whose prerequisite is itself only queued or researched?** Default: no, as in the prototype.
4. **Should queued research be cancellable, with a refund?** Default: no, as in the prototype.
5. **Is the ghost project meant to be worth buying?** It costs 1 RP and 50 UP and only adds a threat. Default: keep it, as in the prototype.
6. **Should the tooltips stop promising better intel and "suppression"** that the rules do not have? Default: keep the words.
7. **`hub/decisions.md` says the ghost project stays revealed in the prototype's next game**, while the copy in `reference/` resets it (Differences, 1). Default: build what the decision asks for. The result is the same either way.
