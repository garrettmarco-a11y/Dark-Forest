# Order 42: Revise research_and_upgrades.md to one resource

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/research_and_upgrades.md` describes the research economy of `hub/decisions.md`, "One resource", completely and exactly, so that a builder can change the rules from it. Nothing of the old two-currency economy is left in it.

## Scope
Only `hub/specs/research_and_upgrades.md`. Other orders revise the other specs at the same time; do not touch them.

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
- The introduction, "What the player sees and does" and the sample log: one payment, one wait, then the upgrade works.
- R3: the upgrade tree with one Price column. Every other value and every tooltip text stays. The prices add up to 3,400.
- R4 and R5: no separate income; resources belong to `turn_and_endings.md`. The state holds the item in progress, its progress, the queue, the owned set and the revealed set.
- R6: queueing with the refusals above. The price is taken from resources at once, also when the project has to wait. Resources exactly equal to the price are enough. No refund, cancelling or reordering. A prerequisite must be owned; queued or in progress is not enough.
- R7 and R8: three turns each, one at a time, in the order queued. On completion the upgrade is owned and its effects apply from that moment, for the signal already on the scope too. Give the exact order of the completion step: progress, owned, next item starts at progress 0, completion line, then the ghost project's effect. Rework the worked example with resources, from a new game with 857.0 on turn 1, no salvage, and income of 7.0 a turn.
- R9 (buying) goes. Keep the numbers of the other rules (R10 to R13), because other specs cite them; say in one line that R9 is no longer used.
- R10 and R12: the same effects, with "owned".
- R11: the states above, with what the rules return for each: price, prerequisite name and turns left (`RESEARCH_COMPLETION_TURNS` minus progress: 3, 2 or 1). Move labels out and refer to `main_screen.md`. Revise the tooltip lines that named the two old costs.
- R13: Decode Ghost Signal costs 50 resources, takes three turns, and adds 1 threat with its Nemesis line when the project finishes, once per game.
- Edge cases. Rewrite those that relied on buying in the middle of a turn. Add: the ghost project finishes in the turn that follows the destruction of the last threat. The research step comes before the ending check, so threats go from 0 to 1 and the run is not won on that turn. State this as the default and file it under Open questions for the owner.
- Tests for every rule. Mark which can set the owned set directly. Remove open questions that the decision has settled.
- Say at the top that `hub/decisions.md` and this spec are the authority, and that `reference/` is not followed where they differ.

## Done when
- `grep -niE "research[ _-]?points?|upgrade[ _-]?points?|available_points" hub/specs/research_and_upgrades.md` finds nothing.
- `grep -nE "\bRP\b|\bUP\b|_RP\b|_UP\b|_UP_" hub/specs/research_and_upgrades.md` finds nothing.
- No rule, table or test describes buying an upgrade, or an upgrade that is finished but not yet owned.
- All 16 prices equal the former upgrade costs, and the effect values and tooltips in R3 are unchanged in the diff.
- Every id and log line of the shared contract that concerns research appears exactly as given.
- The worked example's resources can be recomputed row by row from the rules.
- Each acceptance line of Stage 1b in `hub/roadmap.md` about price, queueing, completion, prerequisites and the ghost project has a test in "How to test". The report lists which.
- No file outside the scope is changed, and the README checks pass.
