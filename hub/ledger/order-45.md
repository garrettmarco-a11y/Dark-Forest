# Order 45: Revise main_screen.md to one resource, six research states and a neutral layout scene

- Type: spec
- Maker: analyst-1

- Type: spec

## Goal
`hub/specs/main_screen.md` describes a screen with resources as the only currency, research buttons that show a price and one of six states, no buying step, and a layout scene that does not look like a game in progress when it is run by itself.

## Scope
Only `hub/specs/main_screen.md`. Other orders revise the other specs at the same time; do not touch them.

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
- **Header and tree of regions:** the two labels for the removed currencies go, and so does the first label of the research panel's status row. R3 has the remaining texts, and T4 and T5 follow.
- **What the screen reads and calls (R1):** one price for each upgrade, turns left for the item in progress; queue research, and no buying.
- **Research (R9):** a table with one row for each of the six visible states: label, example, enabled or not, and what a press does. Every label shows the price in resources and tells its state apart from the other five without a tooltip or colour. The in-progress label shows the turns left (3, 2 or 1). The needs-prerequisite label names the prerequisite. Only `AVAILABLE` is enabled, and a press queues. Keep the labels short: they have to fit at 1280x720 with the present font sizes. Check the longest of them in a throwaway copy of the scene in Godot 4.8, do not commit it, and give the measured size in "Sizes". If a label with both price and state cannot fit, use a second line on the button before shortening a name.
- The status row keeps `CurrentLabel` and `QueueLabel` with their present texts.
- **Edge cases and tests:** rewrite every one that bought an upgrade, such as T3, T13, T23, T28 to T30, T33, edge cases 13 and 14, and steps 5 and 6 of the check by a person. Queueing a project spends resources, so the same redraw must disable every action that can no longer be paid for.
- **The layout scene by itself:** a new rule. `scenes/main_screen.tscn`, run or opened without a game, shows no sample values. Any label or button detail whose text a redraw sets holds a neutral stand-in, such as `Resources: —`, with no digit in it. This covers at least the header, the meters, the weapon details, the internal security costs and status lines, and the research status row. Fixed headings and button names stay. The bars stand at 0. Name the texts. Add a test that loads this scene without a game and finds no digit in any label or button text, and one that finds every stand-in replaced after the connected screen (`scenes/play.tscn`) has started.
- **A source check:** extend T38, or add a test beside it, so that it reads every `.gd` file under `scripts/` and every `.tscn` file under `scenes/` and fails if one mentions a removed currency under any name: words, identifiers, node names, comments or the two-letter abbreviations as whole words or parts of a constant's name. In the spec, describe the pattern without spelling the banned names out, for example as "the word research or upgrade followed by point or points, with a space, an underscore or nothing between, in any case". Say that ordinary words such as "up" must not trigger it.
- Keep the rule numbers, because other specs cite them. Correct "Differences" and "Open questions". Where the text says "Stage 1" and now means the present screen, correct it.

## Done when
- `grep -niE "research[ _-]?points?|upgrade[ _-]?points?|RpLabel" hub/specs/main_screen.md` finds nothing.
- `grep -nE "\bRP\b|\bUP\b|_RP\b|_UP\b|_UP_" hub/specs/main_screen.md` finds nothing.
- No region, rule or test describes a second payment, or an upgrade that is finished but not owned.
- R9 has exactly six visible states with the contract's ids and six labels that differ for the same upgrade, each with the price in it.
- The rule for the layout scene and the source check each have a numbered test with a definite pass or fail.
- The report gives the measured minimum size of the trial with the longest labels, and it is at most 1280x720. If Godot could not be run, the report says so.
- Everything on the screen that does not concern the research economy or the stand-ins is unchanged in the diff.
- No file outside the scope is changed, and the README checks pass.
