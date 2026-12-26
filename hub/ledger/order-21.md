# Order 21: Weapon numbers: upgrade effects, cost, effectiveness, detection and stability damage

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/weapons.md (R3 to R6, step 4 of R8, the emergency effectiveness in R11), hub/specs/research_and_upgrades.md (R10, and Improved Cloaking in R12)

## Goal
Everything a weapon's use is worked out from can be asked for alone: the combined effects of bought upgrades, cost, effectiveness, the detection increase and the damage to the universe. A later order uses these to carry out strikes and reconnaissance.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/weapon_math.gd`
- `tests/test_weapon_math.gd`

Use the merged `Balance`, `Ids`, `SignalData`, `GameState` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create other files in `scripts/sim/`, `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. State and generator are passed in as arguments. Never seed the generator or use a global random function.
- Ids come from `Ids` and numbers from `Balance`. A bought upgrade is a key `[group_id, upgrade_id]` in `state.bought_upgrades`; a weapon's group has the weapon's id.
- Nothing in this file changes the state or writes to the log.

## What to build
`weapon_math.gd` (`class_name WeaponMath`). Names may be adjusted, but each of these can be called alone:
- The four combined values of a weapon: cost reduction (sum, at most `Balance.WEAPON_COST_REDUCTION_MAX`), effectiveness bonus (sum), detection multiplier (product) and stability multiplier (product). They take the bought set and the tree data as arguments, the tree defaulting to `Balance.UPGRADE_TREE`, so a test can pass its own data.
- `cost(state, weapon, signal) -> float`: weapons.md R4, not rounded.
- `effectiveness(state, weapon, signal) -> int`: weapons.md R5, in its order of steps. The bonus comes after the hive-mind override.
- `emergency_effectiveness(state, signal) -> int`: min(100, the Dimensional Collapse's effectiveness + `Balance.DESPERATION_COLLAPSE_BONUS`).
- For an anomaly (`is_event`), every weapon has cost `Balance.ANOMALY_WEAPON_COST` and effectiveness `Balance.ANOMALY_WEAPON_EFFECTIVENESS`; upgrades are not applied, and neither is the emergency bonus.
- `roll_detection_increase(state, weapon, signal, rng) -> int`: weapons.md R6. The fraction is dropped once, at the end. It returns the increase and does not apply it.
- `roll_stability_damage(state, rng) -> int`: weapons.md R8, step 4: roll, multiply, truncate, at least 1. The stability multiplier can be replaced in a test, as T19 needs.

Paying, hit rolls, refusals, messages, salvage and the failed-strike choice are not part of this order.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_weapon_math.gd` covers, from weapons.md: T2 to T8, T10 to T13 and T36; T9 as far as the effectiveness values 0, 0, 10 and 30; T18 as far as the damage values; T19. All 24 costs, all 44 no-upgrade effectiveness values, the upgraded table, and every row of the detection table are compared with literals written in the test.
- It covers, from research_and_upgrades.md: T21 to T24, including the spy's 19 and the probe's 10.
- A test checks the values for an anomaly with every upgrade bought.
- Tests compare `rng.state` with a second generator for the number of draws in R6 (none for a powerful signal; one, or two for the probe) and for the one draw of the stability damage, and check that cost and effectiveness make none.
- A test finds `state.snapshot()` unchanged after calling every function.
- No file outside the scope is changed.
