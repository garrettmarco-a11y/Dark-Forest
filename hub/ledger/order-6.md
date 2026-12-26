# Order 6: Spec: research and upgrades

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/research_and_upgrades.md

## Goal
A builder can implement research, the upgrade tree as data, and buying upgrades from this spec alone, matching reference/darkforest.py.

Read first: hub/decisions.md, then in reference/darkforest.py: `GameConstants`, `Technology` (all of it), `ResearchSystem`, `GameState.upgrade_points`, `queue_research_action`, `purchase_upgrade_action`, `_process_turn_events` and `_update_research_ui`.

Cover:
- The whole of `UPGRADE_TREES` as a table: category, group, upgrade, research cost, upgrade cost, prerequisite, every effect value, hidden flag and tooltip text. Omit nothing.
- Internal ids for categories, groups and upgrades, distinct from display names. 'Logistics' appears under four weapons, so an upgrade is identified by its group and name together.
- Starting research points and upgrade points, and income of both per turn.
- Queueing: cost is paid on queueing, research starts at once if nothing is in progress, the queue is first in first out, and progress resets for the next item. State exactly on which turn research queued on turn T completes, and when the next queued item completes.
- Completion unlocks an upgrade for purchase; it has no effect until bought.
- Conditions to queue and to buy. In the prototype several of these are enforced only by the state of the buttons in `_update_research_ui`: prerequisite bought, not hidden, not already queued, in progress, unlocked or bought. hub/decisions.md says the interface implements no rules, so write them as rules that refuse the action, and say where the prototype held them.
- The states an upgrade can be in, with their labels and the order in which the prototype tests them.
- How effects combine: cost reductions add up to a cap, effectiveness bonuses add, detection and stability multipliers multiply. Give the full set of combined values for each weapon with every upgrade bought.
- What Improved Cloaking, Advanced Decoys and Emergency Teleport unlock or change. Their use belongs to weapons.md and internal_security.md.
- Decode Ghost Signal: hidden until revealed, reset by New Game (the correction in hub/decisions.md), and buying it adds one threat with its message. How it is revealed belongs to anomalies.md.
- Research points arrive slowly against the costs. hub/decisions.md keeps that; do not change it.

Conventions: rules return plain values, never markup, with the prototype's words. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for inline numbers.

## Scope
hub/specs/research_and_upgrades.md only.

## Done when
- hub/specs/research_and_upgrades.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- The table holds all 16 upgrades in `UPGRADE_TREES`, and every value and tooltip matches the prototype.
- Every rule has at least one test described, including one that starts a second game after the ghost project was revealed and finds it hidden again.
- The research timing is given as a turn-by-turn example with two queued items.
- The checks in the top-level README still pass.
