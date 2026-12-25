# Order 4: Spec: weapons, strikes and the failed-strike choice

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/weapons.md

## Goal
A builder can implement weapon cost, effectiveness and detection for all four weapons, and the whole course of a strike, from this spec alone, matching reference/darkforest.py.

Read first: hub/decisions.md, then in reference/darkforest.py: `GameConstants`, `Civilization.get_weapon_cost`, the weapon methods of `Technology`, `WEAPON_DESCRIPTIONS`, `use_weapon`, `handle_failure_choice`, `_compute_weapon_cost`, `_grant_strike_civ_bonuses` and `_update_failure_buttons`.

Cover:
- For all four weapons, including the Stealth Probe and Quantum Spy: base cost, distance modifier, cost reduction and its cap, base effectiveness, each modifier, the hive-mind override, the clamps, and where the upgrade bonus is added.
- The upgrade bonus is added after the hive-mind override, so in the prototype an upgraded Quantum Spy is above 0% against a hive mind. Keep that, state that an un-upgraded spy is immune-blocked, and list under Open questions whether immunity should be absolute.
- The detection increase for a weapon: the powerful case, the 30% case, the Stealth Probe's extra roll, the weapon multiplier, Improved Cloaking, truncation to an integer, and the order of all of these. In the prototype this increase is applied only when the action succeeds; a failure uses the fixed amounts instead. State that clearly.
- A strike (Relativistic Strike, Dimensional Collapse) in exact order: refusals (game over, choice pending, resources, zero effectiveness) and that a refusal costs nothing; paying; universe stability damage for a collapse, which is paid even if it then misses; the detection roll; cataloguing; the hit roll; the results.
- Results of a hit on: a hostile civilization, a harmless civilization (internal stability loss), and a natural source. Salvage ranges for each strike, and the confirmed-strike count.
- Results of a miss: messages, extra detection for a threat, and the pending choice.
- The choice. Emergency Dimensional Collapse: cost, bonus, refusal when unaffordable with the choice still pending, and what a second failure does. Wait It Out: detection, the threat roll and the civilization roll, including that a threat that escapes the first roll can still face the second.
- No timers: the prototype's one-second pause is not a rule.

Owned elsewhere, refer to it by file name only: what a probe or spy does on success or failure (reconnaissance.md), upgrade data and buying (research_and_upgrades.md), the result of hitting a Hunter (hunters.md), when endings are checked (turn_and_endings.md). Do state which points inside the failed-strike flow call the ending check.

Conventions: rules return plain values, never markup, with the prototype's words. All chance goes through one injected RandomNumberGenerator. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for inline numbers.

## Scope
hub/specs/weapons.md only.

## Done when
- hub/specs/weapons.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- Every number and every player-facing string in it matches reference/darkforest.py, and each rule cites the function it came from.
- It includes worked examples a test can copy: cost at distances 1, 50 and 100 with and without the logistics upgrade; effectiveness for powerful, advanced, fragile and hive-mind targets; detection with stacked multipliers showing the truncation.
- Every rule has at least one test described, with how the test fixes the outcome of each roll.
- The checks in the top-level README still pass.
