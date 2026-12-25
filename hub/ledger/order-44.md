# Order 44: Revise weapons.md to one resource

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/weapons.md` describes salvage in resources only, and upgrades as owned, with every rule, example, number and test consistent with that.

## Scope
Only `hub/specs/weapons.md`. Other orders revise the other specs at the same time; do not touch them.

## Shared contract (the same in all five spec orders of this round; use it word for word)
- The state of an upgrade the player has is **owned**. There is no "bought", "unlocked" or "purchased" upgrade and no buying action. State field: `owned_upgrades`.
- Each upgrade has one **price** in resources (data field `price`), equal to the old upgrade cost: 70 to 600, and 50 for Decode Ghost Signal.
- State ids, tested in this order: `HIDDEN`, `OWNED`, `IN_PROGRESS`, `QUEUED`, `NEEDS_PREREQUISITE`, `CANNOT_AFFORD`, `AVAILABLE`.
- Refusal ids for queueing, tested in this order: `GAME_OVER`, `UNKNOWN_UPGRADE`, `HIDDEN`, `ALREADY_OWNED`, `ALREADY_QUEUED` (in progress or waiting), `PREREQUISITE_NOT_OWNED`, `NOT_ENOUGH_RESOURCES`. Only the last one logs a line.
- Log lines: `Queued research: {name}`; `Not enough resources to research this.`; `Research complete: {name}.`; the Nemesis line is unchanged and follows the completion line; income `Income: +7.0 res.`; salvage `Salvage from confirmed civilization: +{resources} resources.`
- Research advances only in the research step of a new turn (`turn_and_endings.md` R4, step 7). So an upgrade can never become owned in the middle of a turn, for example while a failed-strike choice is pending, unless the emergency teleport starts a turn.
- Button labels belong to `main_screen.md`; ids, conditions and values belong to `research_and_upgrades.md`.
- These constants no longer exist: `RESEARCH_POINTS_PER_TURN`, `UPGRADE_POINTS_PER_TURN`, `INITIAL_RESEARCH_POINTS`, `INITIAL_UPGRADE_POINTS`, `RELATIVISTIC_CIV_UP_BONUS`, `DIMENSIONAL_CIV_UP_BONUS`, `DECIPHER_SUCCESS_RP`.
- A spec may not name the removed currencies, not even to say that they are gone or as a prototype source. Where a difference must be recorded, write "the prototype's research economy" and cite `hub/decisions.md`, "One resource".

## What to write
- **Salvage (R8's table of rolls, R9):** one roll, for resources: 28 to 50 for a Relativistic Strike and 45 to 75 for a Dimensional Collapse, as now. The second salvage roll is gone and is not made at all, so a hit on a civilization makes one roll fewer. Use the salvage line of the contract.
- **Worked runs, numbers and tests:** recompute every example and expected value that included the second bonus. Remove its two constants from "Numbers". Revise every test that fixes salvage by its draws.
- **Weapon descriptions:** the two strike tooltips promise bonuses in the removed currency. Reword them with the smallest change, to promise resources only, and say that this differs from the prototype.
- **The pending choice (R11, edge cases 10 and 11, test T38 and any other):** today they let the player buy an upgrade while the choice is pending and use it for the emergency collapse. Queueing research is still allowed then, and spends resources, but the upgrade cannot be owned before a later turn. The only way for one to become owned with the choice still pending is a turn started by the emergency teleport. Rewrite these places. Keep the rule that cost and effectiveness are worked out when the collapse is chosen, and test it with a retrieval team or by setting the owned set directly. Add the case that queueing research while the choice is pending can make the emergency collapse unaffordable.
- "Bought" upgrades become "owned" upgrades throughout.
- Costs, effectiveness, detection, stability damage and every other number stay as they are. Keep all rule numbers, because other specs cite them.
- Add the change to "Differences from the prototype" in the form the contract allows.

## Done when
- `grep -niE "research[ _-]?points?|upgrade[ _-]?points?" hub/specs/weapons.md` finds nothing.
- `grep -nE "\bRP\b|\bUP\b|_RP\b|_UP\b|_UP_" hub/specs/weapons.md` finds nothing.
- `grep -niE "bought|buying|purchas" hub/specs/weapons.md` finds no line about an upgrade.
- The table of a strike's rolls, R9 and the tests agree that a hit on a civilization makes exactly one salvage roll.
- Every worked run can be recomputed from the rules.
- The salvage line is the contract's, word for word.
- A test states that a kill changes no currency other than resources, and gives the range for each strike.
- The report lists every number that changed and why. Nothing but salvage and what follows from it has changed.
- No file outside the scope is changed, and the README checks pass.
