# Order 43: Revise turn_and_endings.md to one resource and add the sensible policy

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/turn_and_endings.md` describes the state, the turn, the income and the constants with resources as the only currency, and a balance check that plays two policies.

## Scope
Only `hub/specs/turn_and_endings.md`. Other orders revise the other specs at the same time; do not touch them.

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
**State, turn and actions**
- R1, R2, R4, R5, R7, R8 and every test that mentions a removed currency, an unlocked or bought upgrade, or a purchase of an upgrade. Starting resources (850.0, then 857.0 on turn 1) and income (7.0 a turn) do not change. The turns on which the income line is logged do not change.
- R4's list of the lines a turn can log: the Nemesis line can now follow "research complete" in step 7.
- R5 says today that the turn's processing cannot take back a strike's result, because threats remaining do not change in it. That is no longer true: Decode Ghost Signal may finish in step 7 and add a threat before the ending check in step 12, so a run whose last threat was just destroyed is then not won on that turn. Correct the text, add the edge case and a test, keep this as the default, and file it under Open questions for the owner.
- Keep the rule numbers R1 to R10, because other specs cite them.

**Constants**
- Take the removed constants out of the index and the "named elsewhere" lines, and correct the counts: 25 entries stay of 30, and seven are unused. Say, without naming them, that five entries of the prototype's list are dropped by `hub/decisions.md`, "One resource".

**The balance check (R10)**
- The fixed policy keeps its exact rules and its printed block. Correct any claim that depended on it not buying upgrades only if the claim has changed.
- Add the "sensible" policy of `hub/decisions.md`, "One resource", in the same pseudocode style. Once on each turn, before its first action on that turn's signal, it does these in order, each at most once: (1) establishes the secret police if they are not active and resources are at least 150 + 200; (2) raises the scramblers by one level if internal stability is below 80, the level is below the maximum, and resources are at least 75 + 200; (3) takes the first upgrade of the decision's list that is neither owned, in progress nor queued, and queues it if resources are at least its price + 200 and its prerequisite is owned; if not, it queues nothing and does not skip to a later entry. Then it follows the fixed policy. Resources are read afresh before each step. Give the list with group and upgrade ids.
- The present limit of 100 turns rests on the secret police never being established, so it does not hold for the sensible policy. Give that policy its own limit, explain why every game should end well before it, and support it with a throwaway simulation if you can (do not commit it). Say how the number was found.
- Two printed blocks, each of 200 games with seeds 1 to 200, the second with a heading that names the sensible policy. The test still asserts only that every game ends, within the limit and with no action refused.
- Add tests that check each line of the sensible policy at its boundary, for example resources of 350 and 349.99 for the police.
- Revise Open question 7, which the decision has answered.
- The orientation figures of the decision may be quoted as orientation, never as targets.

## Done when
- `grep -niE "research[ _-]?points?|upgrade[ _-]?points?|available_points" hub/specs/turn_and_endings.md` finds nothing.
- `grep -nE "\bRP\b|\bUP\b|_RP\b|_UP\b|_UP_" hub/specs/turn_and_endings.md` finds nothing.
- No rule, table or test describes buying an upgrade, or one that is finished but not owned.
- The constants that stay have the same values as before in the diff.
- The sensible policy's costs, reserve, threshold and list of seven upgrades equal `hub/decisions.md`.
- The income line is `Income: +7.0 res.` everywhere.
- The ghost project finishing after the last threat falls has a rule text, an edge case and a test that agree with each other.
- No file outside the scope is changed, and the README checks pass.
