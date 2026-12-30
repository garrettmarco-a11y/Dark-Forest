# Research and upgrades

The upgrade tree as data, paying for research with resources, the research queue,
and what each upgrade changes once it is owned.

**`hub/decisions.md` and this spec are the authority. `reference/` is not
followed where they differ.** The largest difference is that the prototype's
research economy is replaced by one payment in resources (`hub/decisions.md`,
"One resource"). A "Source" line names the function in `reference/darkforest.py`
that a rule was first read from.

Owned by other specs, and only referred to here:

- `turn_and_endings.md`: resources, their income, everything else a new turn does, and the endings.
- `weapons.md`: the formulas for cost, effectiveness, detection and universe stability damage, and salvage. This spec supplies the upgrade values that go into them.
- `reconnaissance.md`: the Stealth Probe and the Quantum Spy, and when a target is suppressed.
- `internal_security.md`: building decoys and the emergency teleport.
- `hunters.md`: what a decoy does when a Hunter's time runs out.
- `anomalies.md`: how the ghost signal reveals "Decode Ghost Signal".
- `analyzer.md`: the frequency analyzer, what a right answer is, when an answer is refused, and the lines it logs. What a right answer does to research is here (R7).
- `main_screen.md`: button labels, the words of the status row, layout and styling.

## What the player sees and does

The "Research & Development" panel shows what is being researched, how far it is,
and what is waiting. Below that is one button for each upgrade, in three
categories: Weapons (four groups, one per weapon), Defensive and Special
Projects. Each button shows the upgrade's name and price, and its state when there is
something to say (`main_screen.md` R9).

One payment, one wait, then the upgrade works:

1. **Pay.** Press the button of an available upgrade. Its price is taken from resources at once and the project joins the queue.
2. **Wait.** Projects are researched one at a time, three turns each, in the order they were queued. A right answer on the frequency analyzer takes one turn off the project in progress.
3. **Own it.** When its project finishes, the upgrade is owned and works from that moment. The player does nothing more.

Resources also pay for weapons and internal security, so every project is money
not spent there. A payment cannot be taken back. Some upgrades need another in
the same group to be owned first. One, "Decode Ghost Signal", is not shown until
an anomaly reveals it.

The log of the example in R7 contains these lines:

```
Turn 1
Queued research: Logistics
Queued research: Precision
Turn 4
Research complete: Logistics.
Turn 7
Research complete: Precision.
```

Queueing research does not end the turn.

## Rules

### R1. Conventions

- Nothing in this spec uses chance. No action here draws from the injected `rng`.
- Rules return plain values, never markup. Log lines are plain text. (`hub/decisions.md`)
- Each log line carries the number of the turn on which it is logged.
- **"Owned"** is the one word for an upgrade the player has. An upgrade is owned from the moment its project finishes, and not before.
- A **project** is an upgrade that has been paid for and is not yet owned: it is in progress or waiting in the queue.
- "The research step" is step 7 of a new turn (`turn_and_endings.md` R4), and nothing else.
- **"An advance"** is one pass through the steps of R7. The research step makes one, and so does a right answer on the frequency analyzer (`analyzer.md` R8). "A right answer" always means that.
- Resources are a float and may have a fraction, as weapon costs do. They are compared with a price as they are, without rounding or tolerance. An amount such as 857.0 in an example or a test here is that value, not a text: shown to the player it is `857` (`main_screen.md` R3).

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
follows from the group. Upgrade ids are in R3. Wherever the queue, the owned set,
the revealed set or a rule names an upgrade, it uses the pair, never a display
name.

Compare pairs by value. In GDScript an array of the two ids works as a dictionary
key; two equal `RefCounted` objects would count as different.

`BASIC` (display name "Basic") is a marker that every group counts as owned from
the start (`Technology.__init__`). It is not an upgrade: it is not in the tree,
has no button, and cannot be researched. A prerequisite of `BASIC` is therefore
always met.

### R3. The upgrade tree

(Source: `Technology.UPGRADE_TREES`; `hub/decisions.md`, "One resource", for the
price.)

Sixteen upgrades, in the prototype's display order. The tree is constant data and
no rule ever changes it. A prerequisite is always in the same group. A dash means
that the entry does not have that field.

**Price** is in resources, and is the only thing an upgrade costs. Its data field
is `price`.

| Category | Group | Upgrade id | Display name | Price | Prerequisite | `cost_reduction` | `effectiveness_bonus` | `detection_multiplier` | `stability_multiplier` | `hidden` |
|---|---|---|---|---|---|---|---|---|---|---|
| `WEAPONS` | `QUANTUM_SPY` | `LOGISTICS` | Logistics | 95 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `QUANTUM_SPY` | `ADVANCED` | Advanced | 150 | `BASIC` | — | 10 | — | — | — |
| `WEAPONS` | `QUANTUM_SPY` | `SINGULARITY` | Singularity | 400 | `ADVANCED` | — | 20 | — | — | — |
| `WEAPONS` | `STEALTH_PROBE` | `LOGISTICS` | Logistics | 85 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `STEALTH_PROBE` | `CLOAKED` | Cloaked | 100 | `BASIC` | — | 8 | — | — | — |
| `WEAPONS` | `STEALTH_PROBE` | `PHANTOM` | Phantom | 300 | `CLOAKED` | — | 15 | — | — | — |
| `WEAPONS` | `RELATIVISTIC_STRIKE` | `LOGISTICS` | Logistics | 70 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `RELATIVISTIC_STRIKE` | `PRECISION` | Precision | 80 | `BASIC` | — | 12 | 0.85 | — | — |
| `WEAPONS` | `RELATIVISTIC_STRIKE` | `SILENT` | Silent | 200 | `PRECISION` | — | 5 | 0.6 | — | — |
| `WEAPONS` | `DIMENSIONAL_COLLAPSE` | `LOGISTICS` | Logistics | 120 | `BASIC` | 0.18 | — | — | — | — |
| `WEAPONS` | `DIMENSIONAL_COLLAPSE` | `VOID` | Void | 200 | `BASIC` | — | 12 | — | 0.85 | — |
| `WEAPONS` | `DIMENSIONAL_COLLAPSE` | `OBLIVION` | Oblivion | 500 | `VOID` | — | 18 | — | 0.7 | — |
| `DEFENSIVE` | `CORE_SYSTEMS` | `IMPROVED_CLOAKING` | Improved Cloaking | 200 | `BASIC` | — | — | — | — | — |
| `DEFENSIVE` | `CORE_SYSTEMS` | `ADVANCED_DECOYS` | Advanced Decoys | 250 | `IMPROVED_CLOAKING` | — | — | — | — | — |
| `DEFENSIVE` | `CORE_SYSTEMS` | `EMERGENCY_TELEPORT` | Emergency Teleport | 600 | `ADVANCED_DECOYS` | — | — | — | — | — |
| `SPECIAL` | `UNIQUE_SIGNALS` | `DECODE_GHOST_SIGNAL` | Decode Ghost Signal | 50 | `BASIC` | — | — | — | — | true |

The prices add up to 3,400.

A missing `cost_reduction` or `effectiveness_bonus` counts as 0, a missing
multiplier as 1.0, and a missing `hidden` as false. The three Core Systems
upgrades have no effect values in the tree; what they do is in R12.

**Cloaked, Phantom, Advanced and Singularity give effectiveness only.** In the
prototype they also have a `detection_multiplier`: 0.75 and 0.5 for the Stealth
Probe's two, 0.9 and 0.8 for the Quantum Spy's two. Here none of the four has that
field, because neither weapon ever raises detection (`hub/decisions.md`,
"Reconnaissance and the intel readout"). Their tooltips below are changed to match.
Their prices, prerequisites and bonuses are the prototype's.

**The tooltip of Advanced Decoys differs from the prototype's too.** The
prototype's describes a decoy that is spent by a strike on a Hunter. Here a decoy
is spent when a Hunter's countdown runs out: the Hunter takes it and leaves, and a
strike on a Hunter spends none (`hub/decisions.md`, "The oddities, settled";
`hunters.md` R7 and R8). Its price, prerequisite and effect are the prototype's.

**The tooltip of Emergency Teleport names the meter as the screen does.** It ends
`at a cost in internal stability.`; the prototype's last words use another name for
it. (`hub/roadmap.md`, Stage 6b.)

The tooltip text of each, word for word:

| Group | Upgrade id | `tooltip` |
|---|---|---|
| `QUANTUM_SPY` | `LOGISTICS` | Streamlines entangled particle deployment. Reduces Quantum Spy resource cost by 18%. |
| `QUANTUM_SPY` | `ADVANCED` | Enhanced quantum arrays: +10% effectiveness, sharper intel. |
| `QUANTUM_SPY` | `SINGULARITY` | Singularity emitters: +20% effectiveness (stacks), elite suppression. |
| `STEALTH_PROBE` | `LOGISTICS` | Pre-positioned probe caches. Reduces Stealth Probe resource cost by 18%. |
| `STEALTH_PROBE` | `CLOAKED` | Masked probes: +8% effectiveness, improved survey intel. |
| `STEALTH_PROBE` | `PHANTOM` | Phantom profile: +15% effectiveness (stacks), deep recon intel. |
| `RELATIVISTIC_STRIKE` | `LOGISTICS` | Mass-driver prefetch lanes. Reduces Relativistic Strike resource cost by 18%. |
| `RELATIVISTIC_STRIKE` | `PRECISION` | Precision fire control: +12% strike effectiveness, −15% detection spike. |
| `RELATIVISTIC_STRIKE` | `SILENT` | Silent launch: +5% effectiveness (stacks), −40% detection on strikes. |
| `DIMENSIONAL_COLLAPSE` | `LOGISTICS` | Stabilized void projectors with reclaimed exotic matter. Reduces Dimensional Collapse cost by 18%. |
| `DIMENSIONAL_COLLAPSE` | `VOID` | Void tuning: +12% effectiveness, −15% universe stability damage. |
| `DIMENSIONAL_COLLAPSE` | `OBLIVION` | Oblivion yield: +18% effectiveness (stacks), −30% stability damage. |
| `CORE_SYSTEMS` | `IMPROVED_CLOAKING` | Reduces detection gained from offensive actions by 10%. |
| `CORE_SYSTEMS` | `ADVANCED_DECOYS` | Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out. |
| `CORE_SYSTEMS` | `EMERGENCY_TELEPORT` | One-time emergency displacement — breaks Hunter lock at a cost in internal stability. |
| `UNIQUE_SIGNALS` | `DECODE_GHOST_SIGNAL` | Decode the repeating echo from the destroyed system. |

The minus sign is "−" (U+2212), not a hyphen, and the dash is "—" (U+2014).
"Pre-positioned", "Mass-driver", "high-energy" and "One-time" have ordinary
hyphens. The apostrophe in "Hunter's" is the ordinary "'" (U+0027), not a curly
one.

### R4. What research costs and earns

(`hub/decisions.md`, "One resource".)

- Research is paid for in resources. There is no other currency, and research has no income of its own.
- The starting resources, the income of each turn and the income line belong to `turn_and_endings.md`; salvage belongs to `weapons.md`. Neither is changed by any upgrade.
- Research takes resources at one moment only, when an upgrade is queued (R6). The research step neither takes nor gives any.

### R5. What a game holds

(Source: `ResearchSystem.__init__`, `Technology.__init__`, `_init_game_state`.)

| State | Field | At New Game |
|---|---|---|
| Item in progress (one upgrade or none) | `current_research` | none |
| Progress of that item, in turns | `research_progress` | 0 |
| Queue: upgrades waiting, in order, without the item in progress | `research_queue` | empty |
| Owned: the set of owned upgrades | `owned_upgrades` | empty (each group's `BASIC` counts as owned) |
| Revealed: the set of hidden upgrades revealed | `revealed_upgrades` | empty |

All of it belongs to the game in progress, and New Game resets all of it. An
upgrade is **hidden** when its data says `hidden: true` and it is not in this
game's revealed set.

In play an upgrade is in at most one of these three places: in progress, in the
queue, in the owned set. Nothing ever leaves the owned or revealed set during a
game. Progress is 0 whenever nothing is in progress.

### R6. Queueing research

(Source: `queue_research_action`, `ResearchSystem.queue_research`,
`_start_next_research`; the conditions from `_update_research_ui`, see R11.
Changed by `hub/decisions.md`, "One resource".)

The action takes one upgrade. The checks are made in this order and the first
that applies refuses it:

| # | Refused when | Reason id | Log line |
|---|---|---|---|
| 1 | the game is over, or no game has been started (`turn_and_endings.md` R3) | `GAME_OVER` | none |
| 2 | there is no such upgrade in the tree (this includes `BASIC`) | `UNKNOWN_UPGRADE` | none |
| 3 | it is hidden | `HIDDEN` | none |
| 4 | it is owned | `ALREADY_OWNED` | none |
| 5 | it is in progress or in the queue | `ALREADY_QUEUED` | none |
| 6 | its prerequisite is not owned | `PREREQUISITE_NOT_OWNED` | none |
| 7 | resources are less than its price | `NOT_ENOUGH_RESOURCES` | `Not enough resources to research this.` |

A refused action changes nothing except for the log line in check 7. **Resources
exactly equal to the price are enough.**

If none applies, in this order:

1. Add the upgrade to the end of the queue.
2. Take its price from resources. The whole price is paid now, also when the project has to wait.
3. If nothing is in progress, take the first item from the queue, make it the item in progress, and set its progress to 0.
4. Log `Queued research: {name}`, with the display name. This is logged even when research started at once.

The queue has no length limit. **There is no refund, no cancelling and no
reordering**, for any reason, a Hunter or the end of the game included.

**The prerequisite must be owned.** Being in progress or in the queue is not
enough. So an upgrade and its prerequisite are never projects at the same time.

**When the player may queue.** At any moment of a game that is not over,
including while an anomaly's choice or a failed-strike choice is waiting, and
with a Hunter on the scope. Queueing starts no turn and makes no ending check.

### R7. Progress and completion

(Source: `_process_turn_events`, `ResearchSystem.update_research`. Changed by
`hub/decisions.md`, "One resource".)

Two things advance research, and nothing else does:

- **The research step**, once in every new turn, after that turn's income and income line, and before the step in which a Hunter whose time has run out finds the post, a Hunter's arrival, the stability penalty and decay, and the ending check. (A decoy is spent earlier in the turn, when the signal is chosen: `hunters.md` R7.)
- **A right answer on the frequency analyzer**, at once, in the middle of the turn, after the answer's own log lines (`analyzer.md` R8). This is what "takes one turn off the project in progress" means. It can happen once on a signal, and starts no turn and makes no ending check. (`hub/decisions.md`, "One resource", last point.)

**Each call makes exactly one advance**, and the steps are the same for both
callers, so the code has one function for them (`advance` in
`scripts/sim/research.gd`). In this order:

1. If nothing is in progress, stop.
2. Add 1 to the progress.
3. If the progress is less than `RESEARCH_COMPLETION_TURNS` (3), stop.
4. Put the item in the owned set. Nothing is in progress now, and progress is 0.
5. If the queue is not empty, take its first item, make it the item in progress, and **set its progress to 0**. It gains nothing from this advance: the turn a right answer takes off is not passed on to it.
6. Log `Research complete: {name}.`, with the display name of the upgrade that is now owned.
7. If that upgrade is `DECODE_GHOST_SIGNAL`, do what R13 says.

At most one project finishes on a turn, since a turn has at most two advances. If
the turn also logs its income line, that comes before the completion line.

**With nothing in progress a right answer has no effect on research**: no log
line, and nothing is kept for a project queued later, on the same turn or
afterwards.

**An advance that does not finish the project logs nothing**, whichever caller
made it. The turns left on the upgrade's button and the status row show it (R11).

Every new turn counts, however it came about: after a strike, no action, an
anomaly's choice, a failed-strike choice or an emergency teleport, and with a
Hunter on the scope.

**When it finishes, without right answers.** For a project queued on turn `T`:

- With nothing in progress, it finishes at the start of turn **`T` + 3**.
- With an item in progress, it waits. Each waiting item finishes exactly 3 turns after the one before it. So of several items queued together on turn `T` with nothing in progress, the `n`th finishes at the start of turn `T` + 3`n`.
- Queued on the very turn another project finished, with nothing else waiting, it starts on that turn. No time is lost compared with having queued it earlier, unless a right answer was given in between (edge case 19).

**When it finishes, with right answers.** A project finishes on the third advance
after it became the item in progress, whichever callers made the three. For a
project queued on turn `T` with nothing in progress, and right answers given
after it was queued:

| Right answers on | It finishes |
|---|---|
| no turn | at the start of turn `T` + 3 |
| `T` only, or `T` + 1 only | at the start of turn `T` + 2 |
| `T` + 2 only | on turn `T` + 2, at the answer |
| `T` and `T` + 1 | on turn **`T` + 1**, at the answer |
| `T` and `T` + 2, or `T` + 1 and `T` + 2 | at the start of turn `T` + 2. The answer on `T` + 2 comes after that, and counts for the project then in progress, if there is one. |

- **The shortest possible time** is therefore the fourth row: a project queued on turn `T`, before that turn's answer, is owned during turn `T` + 1. Its progress is 1 after the answer on `T`, 2 at the start of `T` + 1, and 3 at the answer on `T` + 1.
- Of several items queued together on turn `T` with nothing in progress, the `n`th finishes on the 3`n`th advance from then on. If every signal from turn `T` on is answered right, the first four finish on turn `T` + 1 at the answer, at the start of `T` + 3, on `T` + 4 at the answer, and at the start of `T` + 6.
- A turn with an anomaly or a Hunter has no right answer, because the analyzer is closed (`analyzer.md` R7).

**Example without right answers.** A new game, with 857.0 resources on turn 1. The player queues the
Relativistic Strike's Logistics (70) and then Precision (80) on turn 1, and
Silent (200) as soon as Precision is owned. Nothing else is spent, there is no
salvage, and income is 7.0 a turn. "Turn 1, after" is the same turn after the
player has queued both, and so on.

| Moment | Resources | In progress | Progress | Queue | Owned | What happened |
|---|---|---|---|---|---|---|
| Turn 1, start | 857.0 | none | 0 | empty | none | |
| Turn 1, after | 707.0 | Logistics | 0 | Precision | none | both queued, 70 + 80 paid; Logistics started at once |
| Turn 2, start | 714.0 | Logistics | 1 | Precision | none | income |
| Turn 3, start | 721.0 | Logistics | 2 | Precision | none | income |
| Turn 4, start | 728.0 | Precision | 0 | empty | Logistics | income; **Logistics finishes** (`T` + 3) and works from now on; Precision starts |
| Turn 5, start | 735.0 | Precision | 1 | empty | Logistics | income; Silent is refused, `PREREQUISITE_NOT_OWNED`, as Precision is only in progress |
| Turn 6, start | 742.0 | Precision | 2 | empty | Logistics | income |
| Turn 7, start | 749.0 | none | 0 | empty | Logistics, Precision | income; **Precision finishes** (`T` + 6) |
| Turn 7, after | 549.0 | Silent | 0 | empty | Logistics, Precision | Silent queued, 200 paid; it started at once |
| Turn 8, start | 556.0 | Silent | 1 | empty | Logistics, Precision | income |
| Turn 9, start | 563.0 | Silent | 2 | empty | Logistics, Precision | income |
| Turn 10, start | 570.0 | none | 0 | empty | Logistics, Precision, Silent | income and its line; then **Silent finishes** |

**The same with every signal answered right.** All five signals are ordinary ones.
On turn 4 the player queues Silent before answering.

| Moment | Resources | In progress | Progress | Queue | Owned | What happened |
|---|---|---|---|---|---|---|
| Turn 1, start | 857.0 | none | 0 | empty | none | |
| Turn 1, both queued | 707.0 | Logistics | 0 | Precision | none | 70 + 80 paid; Logistics started at once |
| Turn 1, answer | 707.0 | Logistics | 1 | Precision | none | one turn off; no research line |
| Turn 2, start | 714.0 | Logistics | 2 | Precision | none | income |
| Turn 2, answer | 714.0 | Precision | 0 | empty | Logistics | **Logistics finishes** (`T` + 1, the shortest possible); Precision starts and gains nothing from this answer |
| Turn 3, start | 721.0 | Precision | 1 | empty | Logistics | income |
| Turn 3, answer | 721.0 | Precision | 2 | empty | Logistics | one turn off; no research line |
| Turn 4, start | 728.0 | none | 0 | empty | Logistics, Precision | income; **Precision finishes** (`T` + 3) |
| Turn 4, Silent queued | 528.0 | Silent | 0 | empty | Logistics, Precision | 200 paid; it started at once |
| Turn 4, answer | 528.0 | Silent | 1 | empty | Logistics, Precision | one turn off, on the turn it was queued |
| Turn 5, start | 535.0 | Silent | 2 | empty | Logistics, Precision | income |
| Turn 5, answer | 535.0 | none | 0 | empty | Logistics, Precision, Silent | **Silent finishes**, on turn 5 instead of turn 10 |

### R8. Effects begin on completion

(`hub/decisions.md`, "One resource".)

From step 4 of R7 on, the upgrade's effects apply: the next cost, effectiveness
or multiplier worked out uses it, **for the signal already on the scope too**. No
action by the player is needed.

A project that is in progress or waiting changes nothing but its own state: no
combined value in R10, nothing in R12, no threat in R13, and it does not count as
the prerequisite of another upgrade.

**An upgrade can become owned in the middle of a turn, by a right answer and in no
other way.** It works at once, for the signal still on the scope: costs,
effectiveness and multipliers change while the player is deciding what to do with
that signal, and an upgrade that needed this one can be queued.

**While a failed-strike choice is pending this cannot happen**, because the
analyzer is closed then (`analyzer.md` R7). The values the choice depends on stay
as they are, unless the emergency teleport starts a new turn (edge case 6).

### R9

No longer used. The number is kept because other specs cite the rules after it.

### R10. How effects combine

(Source: `Technology.weapon_cost_reduction`, `weapon_effectiveness_bonus`,
`weapon_detection_multiplier`, `dimensional_stability_multiplier`.)

For each weapon, over the **owned** upgrades in that weapon's own group:

| Combined value | How | With none owned |
|---|---|---|
| Cost reduction | sum of `cost_reduction`, then at most 0.55 | 0.0 |
| Effectiveness bonus | sum of `effectiveness_bonus`, with no cap of its own | 0 |
| Detection multiplier | product of `detection_multiplier` | 1.0 |
| Stability multiplier (Dimensional Collapse only) | product of `stability_multiplier` | 1.0 |

No upgrade of the Stealth Probe or the Quantum Spy has a `detection_multiplier`, so
for both weapons it is always 1.0. An upgrade never affects another weapon. The four functions return these values
unrounded. "No action" is not a weapon with a group; its values are those of
"none owned".

Every combination that the prerequisites allow, leaving out Logistics, which
changes only the cost reduction (0.18 with it, 0 without it):

| Weapon | Owned | Effectiveness bonus | Detection multiplier | Stability multiplier |
|---|---|---|---|---|
| Quantum Spy | Advanced | 10 | 1.0 | — |
| Quantum Spy | Advanced, Singularity | 30 | 1.0 | — |
| Stealth Probe | Cloaked | 8 | 1.0 | — |
| Stealth Probe | Cloaked, Phantom | 23 | 1.0 | — |
| Relativistic Strike | Precision | 12 | 0.85 | — |
| Relativistic Strike | Precision, Silent | 17 | 0.51 | — |
| Dimensional Collapse | Void | 12 | 1.0 | 0.85 |
| Dimensional Collapse | Void, Oblivion | 30 | 1.0 | 0.595 |

**With every upgrade owned:**

| Weapon | Cost reduction | Effectiveness bonus | Detection multiplier (R10) | The same with Improved Cloaking (R12) | Stability multiplier |
|---|---|---|---|---|---|
| Quantum Spy | 0.18 | 30 | 1.0 | does not apply | — |
| Stealth Probe | 0.18 | 23 | 1.0 | does not apply | — |
| Relativistic Strike | 0.18 | 17 | 0.51 | 0.459 | — |
| Dimensional Collapse | 0.18 | 30 | 1.0 | 0.9 | 0.595 |

"Does not apply": a Stealth Probe or a Quantum Spy has no detection increase to
multiply, so Improved Cloaking is never used for either.

The cap of 0.55 is never reached with this tree, since each weapon has one cost
reduction of 0.18. It is there for a later change of the data.

Where the values go (`weapons.md` has the full formulas):

- **Cost** = the target's cost × (1 − cost reduction), not rounded. (`_compute_weapon_cost`)
- **Effectiveness** = the target's effectiveness, already kept within 0 to 100, plus the bonus, then at most 100. (`_compute_weapon_cost`)
- **Rolled detection increase**, for the two strikes only = the rolled base × the detection multiplier × 0.9 if Improved Cloaking is owned, then the fraction is dropped **once, at the end**. (`use_weapon`) On a target that a Quantum Spy has suppressed there is no increase and nothing is rolled, whatever is owned (`reconnaissance.md`, `weapons.md`).
- **Universe stability damage** = the rolled base × the stability multiplier, the fraction dropped, then at least 1. (`use_weapon`)

The rolled detection increase, for each base above 0 that the two strikes can have
on a target that is not suppressed (`weapons.md`):

| Weapon, with every upgrade in its group | Base 30 | Base 10 | 30, with Cloaking | 10, with Cloaking |
|---|---|---|---|---|
| Relativistic Strike | 15 | 5 | 13 | 4 |
| Dimensional Collapse | 30 | 10 | 27 | 9 |

The Stealth Probe and the Quantum Spy have no row. Neither rolls a detection
increase, and no use of either changes detection, with or without upgrades
(`reconnaissance.md`).

### R11. States, and what the rules return

(Source: `_update_research_ui`, `Technology.upgrade_tooltip`. Changed by
`hub/decisions.md`, "One resource".)

For the interface, the rules return one state for each upgrade. The states are
tested in this order and the first that fits is the answer:

| # | State id | When | Tooltip status |
|---|---|---|---|
| 1 | `HIDDEN` | it is hidden | not shown |
| 2 | `OWNED` | it is owned | Status: Owned |
| 3 | `IN_PROGRESS` | it is the item in progress | Status: Research in progress |
| 4 | `QUEUED` | it is in the queue | Status: Queued |
| 5 | `NEEDS_PREREQUISITE` | its prerequisite is not owned | Status: Prerequisite not met |
| 6 | `CANNOT_AFFORD` | resources are less than its price | Status: Insufficient resources |
| 7 | `AVAILABLE` | none of the above | Status: Available to research |

Beside the state, the rules return for each upgrade:

| Value | What it is |
|---|---|
| Name | the display name |
| Price | `price` from R3, in every state |
| Prerequisite name | the display name of its prerequisite, in every state; `Basic` for `BASIC` |
| Turns left | in state `IN_PROGRESS`: `RESEARCH_COMPLETION_TURNS` minus the progress, so 3, 2 or 1. In every other state 0, which means "does not apply" |

- With 1 turn left, the project finishes on the next advance: in the next turn that starts, or before that by a right answer. The value counts advances still needed, so a right answer lowers it at once.
- Prices are whole numbers.
- `AVAILABLE` means exactly that queueing would be accepted, as long as the game is not over. When the game is over the states stay as they are, and queueing is refused all the same.
- The rules also return the item in progress, its progress (0, 1 or 2) and the queue in order without the item in progress, for the status row.

**The labels of the buttons and the words of the status row are in
`main_screen.md` R9.** The ids, conditions and values are here. A button shows no text
for `CANNOT_AFFORD` and `AVAILABLE`, only the name and the price. Both states stay, with
their conditions: they decide whether the button can be pressed. The "Tooltip status"
in the table is not a button's text.

**Rules, not buttons.** The prototype's `queue_research` checks only the payment.
Everything else is enforced by which buttons are visible and enabled. Here each
condition is a rule that refuses the action (`hub/decisions.md`: the interface
"does not implement rules"):

| Condition | Where the prototype held it | Now |
|---|---|---|
| Game not over | nowhere; the overlay covers the screen | R6 check 1 |
| Not hidden | `btn.setVisible(False)` in `_update_research_ui` | R6 check 3 |
| Not already owned | disabled "✓" button | R6 check 4 |
| Not in progress or waiting | disabled "…" button | R6 check 5 |
| Prerequisite owned | `setEnabled(... and prereq_met)` | R6 check 6 |
| Enough to pay | `queue_research`, and `setEnabled` | R6 check 7 |

The interface may still disable buttons, but it decides from the state and the
refusal the rules return.

**The tooltip** is these lines, each only if the upgrade has the value, then a
blank line and the status from the table:

1. The `tooltip` text
2. `Price: {price} res`
3. `Requires: {prerequisite name}`, which is `Requires: Basic` for `BASIC`
4. `Cost reduction: {percent}%`, a whole number: 18
5. `Effectiveness: +{bonus}% (when owned)`
6. `Detection on use: ×{multiplier}`, two decimals: 0.85. No upgrade of the Stealth Probe or the Quantum Spy has this value, so the line is never shown for one.
7. `Stability damage: ×{multiplier}`, two decimals: 0.85

The roadmap left most tooltips out of Stage 1, and Stage 1b does not add them.
The tooltip texts of R3 stay in the data.

### R12. The three defensive technologies

(Source: `use_weapon`, `_update_internal_security_ui`, `build_decoy`,
`emergency_teleport`.)

| Owned | What changes |
|---|---|
| Improved Cloaking | The rolled detection increase of the Relativistic Strike and the Dimensional Collapse, the emergency collapse included, is multiplied by 0.9 as well (R10). It does nothing for the Stealth Probe and the Quantum Spy, which never raise detection, and nothing for a strike on a suppressed target, which adds none. |
| Advanced Decoys | The player may build decoys. It gives none by itself. Without it, building a decoy is refused. |
| Emergency Teleport | The player may use the emergency teleport, once per game. Owning it does not use it. Without it, the teleport is refused. |

Improved Cloaking does not touch any flat rise in detection: the 20 for a failed
strike against a threat, the rises in the failed-strike choice, those from
anomalies, and the drift from low internal stability. The same is true of each
strike's own detection multiplier.

The costs, effects and other conditions of decoys and the teleport are in
`internal_security.md`; those costs are paid on each use, on top of the upgrade's
price. In the prototype `build_decoy` and `emergency_teleport` do not check the
upgrade; only the presence of their buttons does. The refusal is a rule here too,
and `internal_security.md` gives its place among the other checks.

### R13. Decode Ghost Signal

(Source: `_init_game_state`, `handle_event_choice` for the reveal,
`purchase_upgrade_action` for the Nemesis line and the threat;
`hub/decisions.md`, "Special projects are per game" and "One resource".)

- It is hidden at the start of every game. While hidden it cannot be queued and has no button.
- One operation reveals it, by adding it to the game's revealed set (R5). `anomalies.md` says when that is called and what is logged. Revealing costs nothing, queues nothing, and does nothing if it is already revealed, whatever its state is.
- Once revealed it stays revealed until New Game, and it is researched like any other upgrade: 50 resources, three turns, fewer with right answers (R7).
- **The revealed set belongs to the game, never to the tree data.** New Game hides it again.
- When the project finishes, **by the research step or by a right answer**, straight after the completion line (R7 step 7):
  1. Log `The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked.`
  2. Add 1 to the threats remaining.
- By a right answer both come at once, in the middle of the turn. No ending check is made then.

Queueing it adds no threat. It has no other effect: nothing is gained and no
Hunter appears. The added threat is only a higher number of latent threats. It
happens once per game, since an owned upgrade cannot be queued again.

## Numbers

Constants belong in `scripts/sim/balance.gd`. The upgrade tree of R3 is data; all
of its values and tooltips are in R3 and are not repeated here.

| Name | Value | Source |
|---|---|---|
| `RESEARCH_COMPLETION_TURNS` | 3 | `GameConstants` |
| `MAX_COST_REDUCTION` | 0.55 | `Technology.weapon_cost_reduction` |
| `IMPROVED_CLOAKING_DETECTION_MULTIPLIER` | 0.9 | `use_weapon` |
| `GHOST_PROJECT_THREATS_ADDED` | 1 | `purchase_upgrade_action` |

An advance always adds 1 to the progress; that needs no constant. The starting
resources and the income per turn are named in `turn_and_endings.md`. The lines of
a right answer itself are in `analyzer.md`.

Log lines:

| When | Text | Source | Colour, for the interface |
|---|---|---|---|
| Queued | `Queued research: {name}` | `queue_research_action` | blue |
| Too few resources | `Not enough resources to research this.` | new (`hub/decisions.md`, "One resource") | red |
| Finished | `Research complete: {name}.` | `_process_turn_events`, shortened (the same decision) | green |
| Ghost project finished, after the line above | `The signal is a plea from a dead world, revealing the location of their destroyer. A Nemesis has been marked.` | `purchase_upgrade_action` | red, bold |

"×" in the tooltip lines is U+00D7.

## Edge cases

1. **Same name, different upgrade.** All four Logistics can be projects at once. Owning one leaves the other three as they were.
2. **Queued twice.** The second attempt is refused by R6 check 5 and costs nothing. In the prototype only the disabled button prevents a second payment.
3. **Exact amounts.** Resources of exactly the price are enough and leave 0.0. That is not an ending: no ending depends on resources (`hub/decisions.md`, "The oddities, settled"). Resources a fraction below the price are not enough, even if a rounded display shows the full price.
4. **Queueing can never bring resources below zero**, since the price is checked first.
5. **A prerequisite in progress**, even with 1 turn left, still blocks the next upgrade. The three upgrades of one line therefore take 9 advances: 9 turns without right answers, and at the least 4, when every signal is answered right (the second example of R7). The player must queue the next one on the turn the last one finishes, and before that turn's answer if it is still to come, to lose no time.
6. **A failed-strike choice is pending.**
   - The player may queue research. That gives no upgrade in time for this choice, and it can leave too little for the emergency collapse. Wait It Out is always possible (`weapons.md`).
   - A right answer cannot finish a project now, since the analyzer is closed (`CHOICE_PENDING`). One given before the strike can have done so, and the choice then uses that upgrade.
   - The one way an upgrade becomes owned with the choice still pending is the emergency teleport: it starts a new turn, whose research step may finish a project. The choice then applies to the new signal, and the emergency collapse uses the new upgrade.
7. **Effectiveness above 100.** The sum is cut to 100, so a bonus is partly or wholly wasted on an easy target. The Dimensional Collapse starts at 100, so its bonus matters only against powerful or advanced targets.
8. **A hive mind and the Quantum Spy.** The target's effectiveness is 0 and the bonus is added after that, so in the prototype Advanced makes it 10 and Singularity 30, and the spy is no longer refused. What to do about it is for `weapons.md`.
9. **Small detection rolls can round away part of an upgrade.** The fraction is dropped after all multipliers, so for a Relativistic Strike a base of 10 with Precision gives 8 (10 × 0.85 = 8.5), and with Precision plus Improved Cloaking 7 (10 × 0.85 × 0.9 = 7.65).
10. **A project finishes on the turn the game ends.** The research step comes before the ending check, so the upgrade is owned and its completion line is logged just before the ending. It can no longer be used. A project finished by a right answer is different: no ending check is made, so the game goes on and the upgrade can be used on that same turn. That would hold with detection already at 100 too, which only a test can set (`turn_and_endings.md`, edge case 14).
11. **Emergency Teleport finishes on the turn the Hunter runs out of time.** With no decoy, the research step comes before the Hunter's success, but the player gets no chance to act in between. The game ends as "Detected". The same is true of Advanced Decoys: it comes too late to build a decoy against that Hunter. With a decoy, the Hunter has taken it and gone before the research step (`hunters.md` R7), so the game goes on and the upgrade is owned. A right answer cannot bring the project forward while the Hunter is active, since the Hunter is then on the scope and the analyzer is closed. Only answers given before it arrived can.
12. **Projects still unfinished when the game ends** are lost, with what was paid for them.
13. **The ghost signal appears again** after its project is revealed, queued, in progress or owned. Its state does not change.
14. **The ghost project finishes in the turn that follows the destruction of the last threat.** The strike brings threats remaining to 0, and the ending is judged only at the end of the next turn's processing. The research step of that turn comes first, so threats go from 0 to 1 and **the run is not won on that turn**. It goes on until another threat is destroyed, and any other ending that applies on that turn takes effect. This is the default; see Open questions, 2. A right answer on the last threat's own signal, before the strike, counts too:
    - with 2 turns left it leaves 1, so the project finishes in the turn after the strike, as above;
    - with 1 turn left the project finishes at once and threats go from 1 to 2, so the strike leaves 1 and the run goes on.
15. **The ghost project cannot be used to undo a victory on purpose after the fact.** The strike that destroys the last threat leads straight into the next turn, with no moment to queue anything or to answer on the analyzer. Only a project already at 1 turn left when the strike is made has the effect of edge case 14.
16. **Tooltips that promise more than the upgrade does.** "Sharper intel", "improved survey intel" and "deep recon intel" match no rule. "Elite suppression" names a rule that is there, but it belongs to the Quantum Spy itself: every successful spy suppresses its target, a hive mind excepted, with or without upgrades (`reconnaissance.md`). Singularity adds nothing to it: a target is suppressed or it is not. Keep the words; add no effect.
17. **Improved Cloaking says "offensive actions"**, and those are the two strikes: it matters for them only. For the Stealth Probe and the Quantum Spy it changes nothing, since neither ever raises detection.
18. **An empty Special Projects category.** While the ghost project is hidden the category has nothing to show. `main_screen.md` decides what the screen does.
19. **A project queued and moved on in the same turn.** Queued with nothing in progress and followed by a right answer, it has progress 1 before the turn ends. The other way round, the answer is worth nothing to it: nothing was in progress, and nothing is kept. This holds as well on a turn that began with another project finishing. If something else is in progress, the answer counts for that, and the new project waits at the end of the queue.
20. **A prerequisite becomes owned in the middle of a turn.** After a right answer finishes Precision, Silent can be queued at once, on the same turn and the same signal. It starts with progress 0 if nothing was waiting. The answer has been used, so its first advance is the next turn's.
21. **Two advances on one turn.** The research step can finish one project at the start of a turn and a right answer can then move the next one from 0 to 1. A project that starts with progress 0 at the start of a turn cannot finish on that turn.
22. **A wrong or a refused answer** does nothing to research, whatever the progress. A second right answer on one signal is refused (`ALREADY_VERIFIED`), so a signal is never worth more than one advance.

## How to test

Requirements this puts on the build: a test can start a game with its own `rng`;
set resources, turn number, detection and threats remaining; set the item in
progress, its progress and the queue; put an upgrade directly into the owned or
revealed set; put a signal on the scope with every field set; make the research
step alone; submit an answer on the analyzer; start the next turn directly; and read all the state in R5, the state
and values of R11, the combined values of R10, the reason for a refusal and the
log lines with their turn numbers. No scene is needed.

**How an upgrade comes to be owned in a test.** Tests marked **D** may put
upgrades directly into the owned set. In all others an upgrade becomes owned only
through an advance: the research step, or in T43 to T55 a right answer where the
test says so. Any test but T11, T12, T13, T49 and T50 may set the item in progress
and its progress directly, for example to 2 so that the next advance finishes it.

**Right answers.** T43 to T55 submit the answer through the game's own action. The
signal is **M** of `analyzer.md`, "How to test": an ordinary signal, civilization,
`MATHEMATICAL`, so `MATHEMATICAL` is right and `SIMPLE` is wrong. Unless stated
otherwise the state is turn 6, detection 20, resources 500, threats remaining 10 (set by the test, a new game has 8),
2 attempts left, not verified, nothing owned. "The answer's lines" are its two log
lines, `Decipher success. ...` and `Verified technosignature ...`. Where a test
answers on several turns, it starts each turn directly with detection 0 and then
puts M on the scope with no anomaly waiting, so that no seed matters.

**Chance.** Nothing here uses it, so no seed has to be searched for unless a test
says so. Where a test starts turns, use a fixed seed, start each turn directly,
and keep detection at 0 so that no Hunter arrives, unless the test sets one. An
anomaly may arrive; it changes nothing that is checked. Tests of the action also
check that `rng.state` is the same after as before.

"Strike Logistics" means `RELATIVISTIC_STRIKE` with `LOGISTICS`, and so on.
"Unchanged" means resources, item in progress, progress, queue, owned set,
revealed set and threats remaining.

| Test | Rule | Set up and do | Expect |
|---|---|---|---|
| T1 | R2, R3 | Read the tree | 16 entries, 12 + 3 + 1 by category; every `price`, prerequisite, effect value, `hidden` flag, display name and tooltip equal to R3, so that of Emergency Teleport is exactly `One-time emergency displacement — breaks Hunter lock at a cost in internal stability.`; no other fields, so one price each; every prerequisite is `BASIC` or in the same group; prices from 70 to 600 except Decode Ghost Signal at 50, adding up to 3,400 |
| T2 | R2, R6 | Resources 370; queue the four Logistics: spy, probe, strike, collapse. Then three research steps. | All accepted, resources 0.0. Then only the Quantum Spy's cost reduction is 0.18 and only its Logistics is owned; the others are `IN_PROGRESS`, `QUEUED`, `QUEUED`. |
| T3 | R2 | Queue `BASIC` in a group, and a pair that does not exist | Both refused, `UNKNOWN_UPGRADE`; no log line; unchanged |
| T4 | R4 | New game; start turns 2 to 10 with nothing queued. In a second game, the same with Strike Logistics queued on turn 1. | Resources 857.0 on turn 1 and 920.0 on turn 10; in the second game exactly 70.0 less from the moment of queueing, on every turn, the one it finishes on included |
| T5 | R7 | Turn 9, a project with progress 2; start turn 10 | The lines of turn 10 include `Income: +7 res.` and then the completion line |
| T6 | R5 (D) | One upgrade owned, one in progress with progress 1, two in the queue, the ghost project revealed; New Game | On turn 1: resources 857.0, nothing in progress, progress 0, queue and both sets empty; every combined value is that of "none owned" |
| T7 | R6 | Resources 150; queue Strike Logistics, then Precision | Resources 80.0, then 0.0, so the waiting one is paid for too; Logistics in progress at 0; the queue is Precision only; two `Queued research: {name}` lines; turn number unchanged; nothing owned |
| T8 | R6 | Queue Strike Logistics with resources 69.9, then with 70.0 | First refused, `NOT_ENOUGH_RESOURCES`, with the line `Not enough resources to research this.`, otherwise unchanged; then accepted, resources 0.0, game not over |
| T9 | R6 (D) | Resources 10,000. Try to queue: (a) the item in progress; (b) an item in the queue; (c) an owned one; (d) Strike Silent with nothing owned; (e) the hidden ghost project; (f) Strike Logistics when the game is over; (g) Strike Logistics before the first New Game | Refused with `ALREADY_QUEUED` twice, `ALREADY_OWNED`, `PREREQUISITE_NOT_OWNED`, `HIDDEN`, `GAME_OVER` twice; no log line; unchanged |
| T10 | R6, R8 | Resources 10,000. Try to queue Strike Silent with Precision (a) in the queue, (b) in progress at 0, (c) in progress at 2, (d) finished by one more research step | Refused with `PREREQUISITE_NOT_OWNED` three times, unchanged; then accepted |
| T11 | R7 | The example in R7, from a new game to turn 10 | Every row of the table: resources, item in progress, progress, queue, owned set. Completion lines on turns 4, 7 and 10, word for word. The attempt on turn 5 is refused and changes nothing. |
| T12 | R7 | Resources 850; queue Strike Logistics, Strike Precision and Spy Logistics on turn 5; start turns 6 to 14 | Resources 605.0 at once. They are owned from turns 8, 11 and 14, in the order queued; never two on one turn; the game needs no other call for them to be owned |
| T13 | R7 | Queue A on turn 5; queue B on turn 7; in a second game queue B on turn 8 instead, after A finishes | B finishes on turn 11 in both |
| T14 | R7 | Queue on turn 5, then put an active Hunter with 9 turns left on the scope and start three turns | Finishes on turn 8 all the same |
| T15 | R7 | Queue on turn 5, then make an accepted reconnaissance, as in `reconnaissance.md` | Progress still 0; nothing owned |
| T16 | R8 | In fresh games, each of the 16 as the item in progress at progress 2, and each in the queue behind another | Every combined value as with none owned; building a decoy and the teleport refused; threats remaining unchanged |
| T17 | R7, R8 | Each of the 16 in progress at progress 2, with one other in the queue; make the research step alone | The first is `OWNED` at once; the other is `IN_PROGRESS` at progress 0; resources unchanged; the line `Research complete: {name}.`, and no other line except for the ghost project |
| T18 | R6 | Two refusals at once: (a) hidden, resources 0; (b) in the queue, resources 0; (c) prerequisite not owned, resources 0; (d) unknown upgrade, game over; (e) owned (D), resources 0 | `HIDDEN`, `ALREADY_QUEUED`, `PREREQUISITE_NOT_OWNED`, `GAME_OVER`, `ALREADY_OWNED`; no log line in any |
| T19 | R8 | Strike Logistics at progress 2, a signal at distance 50 on the scope; read the strike's cost, make the research step alone, read it again. Then the same with a Hunter at distance 50 active with 5 turns left, by starting a whole turn. | 80.0, then 65.6 (tolerance 0.0001), both times for the same signal |
| T20 | R6 | With a failed-strike choice pending, then with an anomaly's choice waiting: queue one upgrade | Accepted, price taken; the choice is still waiting; the upgrade is not owned |
| T21 | R10 (D) | Each weapon with each row of the combinations table, with and without Logistics | The values in the table, multipliers to a tolerance of 0.0001; the other weapons at "none owned" |
| T22 | R10 (D) | Every upgrade owned | The values in "With every upgrade owned" |
| T23 | R10 | Run the cost-reduction sum on test data with four reductions of 0.18 | 0.55, not 0.72 |
| T24 | R10, R12 (D) | Work out the detection increase of the two strikes, on a target that is not suppressed, from bases 30 and 10 as in the last table of R10; then the Relativistic Strike's from base 10 with Precision only, without and with Cloaking | The whole numbers in the table; then 8 and 7. One of the table's catches dropping the fraction too early: the Relativistic Strike's 5, for base 10 without Cloaking. Done right it is 10 × 0.85 × 0.6 = 5.1, so 5. If the fraction is dropped between the two upgrades it is 8 (from 8.5), then 8 × 0.6 = 4.8, so 4. (Dropping it just before Cloaking is applied gives the same whole numbers as the table with today's values, so no case can catch that.) |
| T25 | R10, R12 (D) | Any seed. Turn 6, detection 0, internal stability 80, resources 850. A signal that is not a civilization, powerful, trait Fragile only, distance 0. Collapse with Void owned; then in a fresh game with Improved Cloaking owned too | Effectiveness is 100 − 30 + 25 = 95, then 100 with Void, so it always succeeds, and a powerful target always gives a base of 30. Detection 30, then 27. Universe stability falls by 4 to 12. |
| T26 | R11 (D) | Put an upgrade into each of the seven states by setting the state directly | The state id of each. Then the order: hidden and owned gives `HIDDEN`; owned and in the queue gives `OWNED`; in progress with resources 0 gives `IN_PROGRESS`; in the queue with its prerequisite not owned gives `QUEUED`; prerequisite not owned and resources 0 gives `NEEDS_PREREQUISITE`. For Strike Logistics, resources 69.9 give `CANNOT_AFFORD` and 70.0 give `AVAILABLE`. |
| T27 | R11 | Queue Strike Precision, Strike Logistics and Spy Advanced; read all values at once and after each of three research steps. Read Strike Silent's values too. | Item in progress Precision with progress 0, 1, 2 and turns left 3, 2, 1, then Logistics with progress 0 and turns left 3; the queue without the item in progress, in order; turns left 0 for every other upgrade. Silent: price 200, prerequisite name `Precision`. Logistics: price 70, prerequisite name `Basic`. With nothing queued: no item, 0, empty. |
| T28 | R12 (D) | Improved Cloaking owned, detection 0. A Relativistic Strike that misses the Hostile target of `reconnaissance.md`; in a fresh game a Dimensional Collapse that misses a hostile, powerful civilization without traits at distance 50. Both misses fixed as in `weapons.md` | Detection rises by the full 20 each time. (A failed Quantum Spy, which was part of this test, no longer raises detection: T59.) |
| T29 | R12 (D for the prerequisites only) | Hunter active, resources 850: build a decoy and use the teleport without the upgrades. Then finish Advanced Decoys with a research step alone and build; then the same for Emergency Teleport. | Refused, then accepted. Finishing Advanced Decoys leaves the decoys at 0; finishing Emergency Teleport leaves the Hunter active and the teleport unused. |
| T30 | R12, R5 (D) | Advanced Decoys owned, build one, New Game, then try to build | Refused. Fails on the prototype, whose button stays. |
| T31 | R13 | New game: read the state, try to queue; reveal; queue; start three turns | `HIDDEN`, refused; then `AVAILABLE`; accepted, resources down by 50 at once and threats still 8, the number a new game starts with; owned on turn 4, threats 9 |
| T32 | R13 | **Second game.** Reveal the ghost project and, in a second run of the test, also research it until it is owned; New Game | State `HIDDEN`; queueing refused; not owned; threats 8. The tree data still says `hidden: true`. |
| T33 | R13 | Two game objects at once: create A, reveal in A, then create B | Revealed in A, `HIDDEN` in B. Fails on the prototype's class-level table. |
| T34 | R7, R13 | Ghost project revealed, in progress at progress 1, Strike Logistics in the queue, threats remaining 10; two research steps; then try to queue it again with resources 10,000; then three more research steps | After the first step threats 10. After the second: threats 11, Strike Logistics in progress at 0, the line `Research complete: Decode Ghost Signal.` and straight after it the Nemesis line; no Hunter. The attempt is refused, `ALREADY_OWNED`. At the end threats are still 11 and there is one Nemesis line. |
| T35 | R13 | Reveal twice; reveal while in the queue, in progress, and after it is owned | State unchanged each time: `AVAILABLE`, `QUEUED`, `IN_PROGRESS`, `OWNED` |
| T36 | R1 | Collect the log lines from T8, T11 and T34; compare `rng.state` before and after each queue action and each research step made alone | No line contains `<` or `[`; the texts match "Numbers" exactly; `rng.state` unchanged |
| T37 | Numbers | None needed | Each constant equals the table |
| T38 | R13, edge case 14 | Turn 12, threats remaining 1, detection 0, internal stability 100 with the secret police active, resources 850, ghost project revealed and in progress at progress 2. A hostile civilization, fragile, not powerful, distance 50, so that a Relativistic Strike hits at 100%. Any seed: stability falls by 0 or 1 when the turn starts, which is too little for a penalty and changes nothing that is checked. Strike, and let the turn start. In a second game the same with progress 1. | Turn 13, not over, threats 1; the completion line and the Nemesis line on turn 13, no ending line. In the second game: over on turn 13, Mission Complete, the project not owned. |
| T39 | R13, edge case 14 | As the first game of T38, but resolve the strike without the next turn, set detection to 100, then start the turn | Threats 1; over, "Detected", not Mission Complete |
| T40 | Edge cases 10, 11 (D for the prerequisites only) | Turn 12, a Hunter active with 1 turn left, no decoy, Emergency Teleport at progress 2, resources 850; start a turn; then try the teleport. In a second game the same with 1 decoy, detection 0 and internal stability 80. | On turn 13: Emergency Teleport owned; its completion line, then the Hunter's success line, then the ending "Detected", in this order, though other lines may come between. The teleport is refused. In the second game: Emergency Teleport owned; the decoy's line (`hunters.md`), then the completion line, no line of the Hunter's success; decoys 0, no Hunter active, not over. The teleport is refused, as no Hunter is active, and is still unused. |
| T41 | R8, edge case 6 (D for Emergency Teleport and its prerequisites) | A failed-strike choice pending, a Hunter active, resources 850, Dimensional Void at progress 2; use the teleport, with a seed found by result (`turn_and_endings.md`, "How to test") so that an ordinary signal comes | The choice is still pending; Void is owned; the Dimensional Collapse has an effectiveness bonus of 12 and a stability multiplier of 0.85 |
| T42 | R6 | One item in progress and two in the queue; end the game by setting threats remaining to 0 and making the ending check alone | Resources unchanged: nothing is refunded |
| T43 | R7, R11 | Strike Precision in progress with progress 0, then in a fresh game with 1; each with an empty queue and with Strike Logistics and Spy Logistics waiting; right answer | Progress 1, then 2; turns left 2, then 1; Precision not owned; the queue as before. The log gains the answer's lines and nothing else. Resources, turn number, threats and `rng.state` unchanged. |
| T44 | R7, R8 | **The project's last turn.** Strike Precision in progress with progress 2; right answer. Once with an empty queue, once with Strike Logistics and Spy Logistics waiting. | Precision `OWNED` at once. Empty queue: nothing in progress, progress 0. Otherwise: Strike Logistics in progress with progress 0 and 3 turns left, the queue is Spy Logistics only. The log gains the answer's lines, then `Research complete: Precision.`, all of turn 6, and nothing else. Resources, turn number, threats and `rng.state` unchanged. |
| T45 | R7 | **No project in progress.** Right answer; then queue Strike Logistics on the same turn; then start turns 7, 8 and 9 | After the answer: nothing in progress, progress 0, queue and owned set empty, resources 500, threats 10, only the answer's lines. After queueing: progress 0. Then 1, 2, and owned on turn 9: nothing was kept. |
| T46 | R13 | Ghost project revealed, in progress with progress 1, Strike Logistics waiting; right answer. In a fresh game the same with progress 2. | From 1: progress 2, threats 10, no research line. From 2: threats 11 at once, turn still 6, the ghost project owned, Strike Logistics in progress with progress 0; the answer's lines, `Research complete: Decode Ghost Signal.`, the Nemesis line, in that order; no Hunter; game not over. |
| T47 | R8 | M with distance 50, Strike Logistics in progress with progress 2; read the strike's cost, give the right answer, read it again. In a fresh game the same with progress 1. | 80.0, then 65.6 (tolerance 0.0001), with the same signal on the scope and the turn still 6. From progress 1: 80.0 both times. |
| T48 | R7, edge case 19 | (a) Queue Strike Logistics, then right answer. (b) Strike Precision at progress 2; start turn 7, which finishes it; queue Strike Logistics, then right answer. (c) As (b), but the answer before the queueing. (d) Strike Precision at progress 1; queue Strike Logistics, then right answer. | Logistics has progress (a) 1, (b) 1, (c) 0. (d) Precision has progress 2, Logistics waits. |
| T49 | R7 | Fresh games: queue Strike Logistics on turn 5 and start turns up to 8, with right answers on (a) no turn, (b) 5, (c) 6, (d) 7, (e) 5 and 6, (f) 5 and 7, (g) 6 and 7, (h) 5, before queueing. Then (i): queue the four Logistics on turn 5 with resources 850 and answer right on every turn from 5 to 11. | Owned (a) at the start of turn 8, (b) and (c) at the start of 7, (d) on 7 at the answer, not before, (e) on 6 at the answer, not before, (f) and (g) at the start of 7, (h) at the start of 8. (i) The first on turn 6 at the answer, the second at the start of 8, the third on 9 at the answer, the fourth at the start of 11. |
| T50 | R7 | The second example in R7, from a new game to turn 5, M put on the scope on every turn | Every row of the table: resources, item in progress, progress, queue, owned set. Completion lines on turns 2, 4 and 5, word for word, and no other research line but the three `Queued research: ...`. |
| T51 | R6, R8, edge case 20 | Strike Precision in progress with progress 2; try to queue Strike Silent; right answer; try again | Refused, `PREREQUISITE_NOT_OWNED`. After the answer Silent is `AVAILABLE`; it is accepted, resources 300, in progress with progress 0, the turn still 6. |
| T52 | R7, edge case 22 | Strike Precision in progress with progress 0: a wrong answer, a right one, and the right one again. In a fresh game, progress 2 and two wrong answers. | Progress 0, 1, 1, the last answer refused with `ALREADY_VERIFIED`. In the second game progress 2, not owned. |
| T53 | R7 | For each of the 16 upgrades in progress (the ghost project revealed), with progress 0, 1 and 2, and one other in the queue: in one game make the research step alone, in another give a right answer | The same item in progress, progress, queue, owned set, revealed set, threats remaining and resources in both; the same log lines, apart from the answer's lines, which come first |
| T54 | R8, edge case 6 | A failed-strike choice pending, Dimensional Void in progress with progress 2; submit the right answer; then choose Wait It Out and let the turn start | Refused, `CHOICE_PENDING`: progress 2, Void not owned, the choice still pending, no log line. Then Void is owned on turn 7, by the research step. |
| T55 | Edge case 14 | As the first game of T38, the signal `MATHEMATICAL`, threats remaining 1, the ghost project's progress (a) 1, (b) 2, (c) 0; right answer, then strike, and let the turn start | (a) After the answer threats 1; turn 13, not over, threats 1, the Nemesis line on turn 13. (b) After the answer threats 2, the Nemesis line on turn 12; turn 13, not over, threats 1. (c) Over on turn 13, Mission Complete, the project not owned. |
| T56 | R10, R12 (D) | **No upgrade gives the probe a detection increase.** Turn 6, detection 20, internal stability 80, resources 850, a hostile and powerful civilization without traits at distance 50. Use the Stealth Probe once with a seed that hits and once with one that fails, in fresh games, each with (a) nothing owned, (b) Improved Cloaking, (c) Cloaked and Phantom, (d) every upgrade except Decode Ghost Signal | Detection exactly 20 after each of the eight uses |
| T57 | R3, R10, R11 | Read the data of the three Stealth Probe upgrades, and the probe's detection multiplier (D) with each set of them that the prerequisites allow | None has a `detection_multiplier`. No tooltip contains the word "detection", in any case. Cloaked's and Phantom's are the texts of R3. The multiplier is 1.0 every time. |
| T58 | R3 | Read the tooltip of `CORE_SYSTEMS` with `ADVANCED_DECOYS` from the data | Exactly `Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out.`, with U+0027 as the apostrophe and an ordinary hyphen in "high-energy" |
| T59 | R10, R12 (D) | **No upgrade gives the spy a detection increase.** The start of T56. Use the Quantum Spy once with a seed whose first draw is a hit roll of 1 to 50, a success, and once with one of 81 to 100, a failure, in fresh games, each with (a) nothing owned, (b) Improved Cloaking, (c) Advanced and Singularity, (d) every upgrade except Decode Ghost Signal | Detection exactly 20 after each of the eight uses. Its effectiveness is 50 in (a) and (b), 80 in (c) and (d). |
| T60 | R3, R10, R11 | Read the data of the three Quantum Spy upgrades, and the spy's detection multiplier (D) with each set of them that the prerequisites allow | None has a `detection_multiplier`. No tooltip contains the word "detection", in any case. Advanced's is exactly `Enhanced quantum arrays: +10% effectiveness, sharper intel.` and Singularity's `Singularity emitters: +20% effectiveness (stacks), elite suppression.` The prices are 95, 150 and 400. The multiplier is 1.0 every time. |
| T61 | R10, R12, edge case 16 (D) | **No upgrade changes suppression.** The start of T56, each time with (a) nothing owned, (b) Advanced and Singularity, (c) Improved Cloaking, in fresh games. First a successful Quantum Spy (hit roll 1 to 50), then a Relativistic Strike, resolved without the next turn, with a seed for a hit roll of 1 to 60, a hit; the same with 61 to 100, a miss; then the hit without a spy before it | After the spy and a hit: 20 in all three. After the spy and a miss: 40 in all three. Without a spy: 50, 50 and 47. |

The Stage 2 acceptance line of `hub/roadmap.md` on a right answer, as far as it
concerns research:

| Acceptance | Tests |
|---|---|
| One turn comes off the project in progress | T43, T48, T49, T50, T53 |
| It finishes at once if that was its last turn | T44, T46, T47, T51 |
| With no project in progress there is no research effect | T45 |
| Nothing else changes | T43, T44, T45 |

That of Stage 4b on the two upgrades of the Quantum Spy:

| Acceptance | Tests |
|---|---|
| They keep their effectiveness bonuses | T1, T21, T22, T60 |
| Their tooltips no longer mention detection | T1, T60 |
| A Quantum Spy never changes detection, with or without upgrades | T59 |

**What changes for the new wording** (Stage 6b). In `scripts/sim/`: the `tooltip` of
Emergency Teleport in `UPGRADE_TREE` in `balance.gd`. The income line of T5 is in
`turn.gd` and belongs to `turn_and_endings.md`. The other tooltip lines of R11 are not
in the code. In `tests/`, only in the text they expect:

| File | Where |
|---|---|
| `test_balance.gd` | the `tooltip` of Emergency Teleport in `EXPECTED_TREE`, read by `test_every_field_of_every_upgrade` (T1) |
| `test_turn.gd` | the constant `INCOME`, which T5 uses |

The recording of the replay is made in Stage 7b and has the income line in the present
wording (`turn_and_endings.md` R9). Tests of the interface are
named in `main_screen.md`.

### Existing tests that change for Stage 8

Found by running all 1,416 tests on a trial
copy with the threat limit 85, the 8 starting threats and the second roll of taking no
action for threats only. No rule of this spec changes, only the number of
threats a new game starts with. All are in `test_research.gd`.

| Test or helper | Why | What it becomes |
|---|---|---|
| the helper `_game`, for `test_a_project_has_no_effect_before_it_is_finished` (T16), `test_a_finished_project_is_owned_at_once` (T17) and `test_the_ghost_project_adds_one_threat_once` (T34) | it leaves the threats of a new `GameState`, and the tests start from 10 | it sets `threats_remaining` to 10; the tests stay as they are |
| the helper `_analyzer_game`, for `test_a_right_answer_without_a_project_is_not_kept` (T45) and `test_a_right_answer_moves_the_ghost_project` (T46) | the same | the same |
| `test_the_ghost_project_adds_its_threat_on_finishing` (T31) | it plays from New Game and expects 10, 10 and 11 | 8 when queued, 8 on turn 3, 9 on turn 4 |
| `test_new_game_hides_the_ghost_project_again` (T32) | it expects 10 after New Game | 8 |

## Differences from the prototype

1. **Research is paid for in resources, once, and a finished project is owned** (R3 to R8, R11, R13). This replaces the prototype's research economy: its payments, its income, the step between finishing a project and having the upgrade, and the log lines and tooltip lines that went with them. (`hub/decisions.md`, "One resource".)
2. **The ghost project adds its threat when the project finishes**, in the research step of a turn or by a right answer (R13). (The same decision; `hub/roadmap.md`, Stage 1b.)
3. **What is revealed belongs to the game** (R5, R13). (`hub/decisions.md`, "Special projects are per game".) The prototype keeps the flag in the class-level tree. The copy in `reference/` does set the flag back in `_init_game_state`, so a plain New Game there already hides the project again; the shared table is still wrong, since one game changes another's (T33).
4. **Every condition is a rule that refuses the action**, not the state of a button (R6, R11). (`hub/decisions.md`, "Rules and interface are separate".)
5. **Nothing can be queued once the game is over.** The prototype's functions do not check. (`hub/decisions.md`, "An ending stops the game".)
6. **Building a decoy needs Advanced Decoys in the current game.** In the prototype the "Build Decoy" button, once made, is never removed, so it carries over to the next game without the upgrade (`_update_internal_security_ui`). New Game empties the owned set, so the upgrade is needed again.
7. **Upgrades are identified by ids**, a group and an upgrade together. The prototype uses display names, and recognises the ghost project by its name alone. (`hub/decisions.md`, "Display names and internal ids are distinct".)
8. **Plain values instead of HTML.** (`hub/decisions.md`, "Rules never return markup".)
9. **An item in progress and a waiting one have different states** (R11). The prototype shows both alike. (`hub/roadmap.md`, Stage 1b.)
10. **Progress is 0 when nothing is in progress.** The prototype leaves it at 3 after the last item, where nothing reads it.
11. **A right answer on the analyzer takes one turn off the project in progress** (R7), and an upgrade can become owned in the middle of a turn that way. The prototype's reward for a right answer belongs to the research economy that is gone, and moves no project on (`_on_decipher_guess`). (`hub/decisions.md`, "One resource" and "The scope and the frequency analyzer".)
12. **The Stealth Probe's upgrades no longer reduce detection, and Improved Cloaking does not concern the probe** (R3, R10, R12). A probe never raises detection. In the prototype it can add 30, 10 or 8 on a success and 20 on a failure, Cloaked multiplies the rolled part by 0.75 and Phantom by 0.5, and their tooltips say so. Both keep their price, prerequisite and effectiveness, and their tooltips lose the words about detection. (`hub/decisions.md`, "Reconnaissance and the intel readout", changed by the owner on 2026-12-26.)
13. **The tooltip of Advanced Decoys says what a decoy does now** (R3). The prototype's is `Unlocks construction of high-energy decoys that can absorb Hunter strikes.`, which describes its own rule: there a strike that hits a Hunter uses up a decoy. Here a decoy is spent when a Hunter's time runs out, and a strike spends none. The upgrade's price, prerequisite and effect are unchanged. (`hub/decisions.md`, "The oddities, settled".)

14. **The Quantum Spy's upgrades no longer reduce detection, and Improved Cloaking does not concern the spy** (R3, R10, R12). A spy never raises detection. In the prototype it can add 30 or 10 on a success and 20 on a failure, Advanced multiplies the rolled part by 0.9 and Singularity by 0.8, and their tooltips say so. Both keep their price, prerequisite and effectiveness, and their tooltips lose the words about detection. "Elite suppression" stays: in the prototype it names nothing, and here every successful spy suppresses its target, with or without Singularity. (`hub/decisions.md`, "Reconnaissance and the intel readout", changed by the owner on 2026-12-26 for Stage 4b.)
15. **The tooltip of Emergency Teleport says "at a cost in internal stability"** (R3), **and the price line of a tooltip uses `res`** (R11). The cost itself, 20 stability, is unchanged. (`hub/roadmap.md`, Stage 6b.)

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **`Research complete: Logistics.` does not say which weapon**, and neither do the other lines or the queue. Default: keep the words. The rules return the group too, so the interface could add it later.
2. **Should the ghost project be able to take back a victory?** When it finishes in the turn that follows the destruction of the last threat, threats go from 0 to 1 before the ending check, and the run is not won on that turn (edge case 14). Default: yes, as the order of the turn gives it. The alternative is to judge the victory before the research step, or to add no threat when none remain.
3. **Should refusals other than too few resources say anything?** Default: no log line, only a reason returned.
4. **Is the ghost project meant to be worth its price?** It costs 50 resources and only adds a threat. Default: keep it, as in the prototype.
5. **Should the tooltips stop promising better intel and "elite" suppression?** Suppression is now a rule of the Quantum Spy itself (`reconnaissance.md`), but Singularity adds nothing to it, and no upgrade makes intel better (edge case 16). Default: keep the words.
6. **Are the new tooltip words right?** The decision gives none. Default: `Price: {price} res`, `(when owned)`, and the statuses "Owned", "Queued" and "Insufficient resources" (R11). Nothing shows them yet.
7. **`hub/decisions.md` says the ghost project stays revealed in the prototype's next game**, while the copy in `reference/` resets it (Differences, 3). Default: build what the decision asks for. The result is the same either way.
8. **Should a turn taken off a project be logged?** Default: no. The answer's own lines say it was right, and the turns left on the button and the status row show the rest. A project that finishes has its completion line as always.
9. **Are Cloaked and Phantom still worth 100 and 300 resources** now that they give effectiveness only? Default: keep the prices, as Stage 2b changes no other number.
10. **Are the new words of the Advanced Decoys tooltip right?** The decision gives none. Default: `Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out.` (R3).
11. **Are Advanced and Singularity still worth 150 and 400 resources** now that they give effectiveness only? Default: keep the prices, as Stage 4b changes no other number.
