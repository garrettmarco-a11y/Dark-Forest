# Order 46: Remove the old research economy from the anomalies, archive, hunters, internal security and reconnaissance specs

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
The five specs that mention the old research economy only in passing agree with `hub/decisions.md`, "One resource". This is one small, consistent correction across five files, not a rewrite.

## Scope
Only these files:
- `hub/specs/anomalies.md`
- `hub/specs/archive.md`
- `hub/specs/hunters.md`
- `hub/specs/internal_security.md`
- `hub/specs/reconnaissance.md`

Other orders revise `research_and_upgrades.md`, `turn_and_endings.md`, `weapons.md` and `main_screen.md` at the same time; do not touch them. `signals.md` needs no change.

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
In all five files: remove the two currencies from lists of what does or does not change, turn "bought" upgrades into "owned" ones, and remove buying an upgrade from lists of actions. Read each file in full; the places below are the known ones, not a complete list.
- **anomalies.md:** R6 (what the player may do while a choice waits), R8 (revealing the project, and a second ghost signal when it is already in progress, queued or owned), the meaning of "nothing else changes", and tests T13, T17, T19 and T42. Decode Ghost Signal adds its threat when its project finishes, which `research_and_upgrades.md` R13 owns.
- **archive.md:** the row about research and upgrades in the table of what catalogues a signature, and test T5.
- **hunters.md:** what the player may do with a Hunter on the scope, the teleport's condition, and tests T21, T25, T31, T32 and T37. While a Hunter is on the scope turns pass, so a project can finish then and its effect applies against that same Hunter.
- **internal_security.md:** the meaning of "bought" in R1; the conditions for decoys and the teleport, which are met from the moment the project finishes; edge case 14, which becomes a project that is queued or in progress and does not unlock its action; tests T22, T23, T26, T30 and the HUNTER state. The secret police and scramblers are still bought with resources, so "purchase" stays right for them.
- **reconnaissance.md:** the lists of unchanged values, the actions allowed afterwards, edge cases 7 and 8, and tests T2, T6 and T16. Edge case 7 (an upgrade bought between two uses on one signal) can no longer happen in play, since research advances only when a turn starts and a new turn resets both uses. Say so; keep the rule that each use reads the upgrades owned at that moment, tested by setting the owned set directly.

Change no other rule and no number, and keep all rule and test numbers.

## Done when
- `grep -niE "research[ _-]?points?|upgrade[ _-]?points?"` over the five files finds nothing.
- `grep -nE "\bRP\b|\bUP\b|_RP\b|_UP\b|_UP_"` over the five files finds nothing.
- `grep -niE "bought|buys|buying|buy |purchas"` over the five files finds only lines about the secret police, the scramblers or other internal security actions. The report lists the lines that are left.
- The diff changes no number that is not part of a removed currency.
- Every test that sets up an upgrade says that it is owned, either by setting the owned set directly or by three turns of research.
- No file outside the scope is changed, and the README checks pass.
