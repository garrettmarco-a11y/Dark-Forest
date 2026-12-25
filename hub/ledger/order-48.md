# Order 48: One resource: pay for research in resources, own it on finishing, and remove both old currencies from the rules and the screen

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/research_and_upgrades.md (all), hub/specs/weapons.md (R8, R9, R14, Numbers), hub/specs/turn_and_endings.md (R2, R4, R5, R8, Numbers), hub/specs/main_screen.md (the tree of regions, Sizes, R1, R3, R9, R12), hub/specs/internal_security.md (R1, decoys, teleport)

## Goal
Resources are the only currency in the game. Queueing an upgrade takes its price from resources at once, and the upgrade is owned and works when its project finishes, with no second step. Research points, upgrade points and the Buy action are gone from `scripts/` and `scenes/`, and the game can be played on the connected screen from start to end.

This is one order because the rules, the state and the views share the same fields and functions, and no part passes the checks without the others. Much of it is renaming and deleting. Do the rules first, then the screen, then the remaining tests.

## Scope
Only `scripts/`, `scenes/main_screen.tscn` and `tests/`. No other order runs beside this one.

## What to build
**Data and state**
- `balance.gd`: each entry of `UPGRADE_TREE` has one `price`, equal to its present `upgrade_cost`; `research_cost` and `upgrade_cost` go. Remove the seven constants of the two currencies: the two incomes, the two starting amounts, the two salvage ranges that are not resources, and `DECIPHER_SUCCESS_RP`. Correct the comment that counts the prototype's constants (25 of its 30 stay). Every other number keeps its value.
- `game_state.gd`: remove both currency fields and `unlocked_upgrades`. Rename `bought_upgrades` to `owned_upgrades`, here and everywhere it is used.

**Rules**
- `research.gd`: R5 to R8, R11 and R13 of the research spec, with exactly its refusal ids, state ids, check order and log lines. There is no buying function. Return the values of R11, turns left and prerequisite name included. The ghost project's Nemesis line and its added threat come when the project finishes, straight after the completion line.
- `game.gd`: remove `buy_upgrade`.
- `turn.gd`: income is resources only, and the line is `Income: +7.0 res.`
- `strikes.gd`: a hit on a civilization makes exactly one salvage roll, and the line is `Salvage from confirmed civilization: +{resources} resources.`
- `internal_security.gd` and `weapon_math.gd`: read the owned set. The refusal id `NOT_BOUGHT` becomes `NOT_OWNED`. No other behaviour changes.
- Correct comments and names that still speak of bought, unlocked or purchased upgrades. The secret police and the scramblers may still be called purchases.

**Screen**
- `scenes/main_screen.tscn` and `main_screen.gd`: remove the nodes `ResearchPointsLabel`, `UpgradePointsLabel` and `RpLabel`, and their variables.
- `status_view.gd`: the header shows the four labels of main_screen.md R3.
- `research_view.gd`: the two-line labels and six visible states of R9. Only an `AVAILABLE` upgrade can be pressed, and never after the game is over. `setup` loses its callable for buying, and so does the call in `play_screen.gd`.
- The view compares no price with resources itself; it uses the state and the refusal the rules return.

## Leave for later orders
- The sensible policy and its second balance block (turn_and_endings.md T43 to T50). In `tests/test_full_run.gd` change only what no longer compiles, such as the call to `buy_refusal`.
- The neutral stand-ins of the layout scene (main_screen.md R13, T39, T40). Leave the sample texts of the labels that stay as they are.
- The source check as a test (main_screen.md R14, T41). Do not change `tests/test_sources.gd`.

## Tests
- Rewrite `tests/test_research.gd` to the research spec's T1 to T42, and `tests/test_research_view.gd` to R9. A numbered test that another merged test file already covers need not be repeated; the report names where it is.
- In the other test files, change only what the two currencies, the Buy step, the renames, the single salvage roll and the new texts make necessary. Where one roll fewer changes which seed gives a wanted result, search for the seed as the test does now. **Do not delete or loosen a check that does not concern the removed economy.** A test about buying becomes the matching test about queueing or finishing, or is removed if nothing matches.
- If a merged rule outside this order contradicts its spec, do not change it. Put a comment that begins `SPEC GAP:` with the spec and test number in place of the failing check, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- `godot --headless --quit-after 30` starts the game and exits with no script error or warning.
- `git grep -niE "research[ _-]?points?|upgrade[ _-]?points?" -- scripts scenes` finds nothing.
- `git grep -nE "(^|[^A-Za-z0-9])(RP|UP)([^A-Za-z0-9]|$)|(^|[^A-Za-z0-9])rp([^A-Za-z0-9]|$)|RpLabel" -- scripts scenes` finds nothing.
- `git grep -nE "buy_upgrade|buy_refusal|bought_upgrades|unlocked_upgrades|research_cost|upgrade_cost|NOT_BOUGHT|READY_TO_BUY" -- scripts scenes tests` finds nothing.
- A test reads all 16 prices from the one table: 70 to 600, 50 for Decode Ghost Signal, 3,400 in total, with every effect value, prerequisite and tooltip as in R3.
- Tests show that queueing takes the price at once, that exactly the price is enough, that a fraction less is refused with `Not enough resources to research this.`, and that nothing is ever refunded (research T7, T8, T42).
- A test plays the worked example of R7 from turn 1 to turn 10 and checks every row (T11).
- Tests show that a prerequisite which is queued or in progress is not enough (T10), that effects apply from the moment the project finishes and not before (T16, T17, T19), and that the ghost project adds its threat on finishing and not on queueing (T31, T34).
- Tests show the ghost project finishing on the turn after the last threat falls (T38, T39).
- Tests show that a kill makes one salvage roll and changes no currency other than resources (weapons.md T24, T28, T59), and that starting resources and income are still 850 and 7.0.
- Each research state is tested, with its label and whether it can be pressed (main_screen.md T27, T28). T29, T30, T33 and T42 of main_screen.md pass on the connected screen with real presses.
- main_screen.md T3 passes with the longest label on every upgrade button: at most 1280x720, nothing outside the window and no overlap. The report gives the measured minimum size.
- The balance check still prints the block of the fixed policy, with 200 games and `not ended: 0`. The report gives the block before and after this order. A small change is expected, because a kill makes one roll fewer.
- The report lists every test that was removed or whose expected value changed, with the reason in a few words each.
- No file outside the scope is changed.
