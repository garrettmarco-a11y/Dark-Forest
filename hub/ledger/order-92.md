# Order 92: The Advanced Decoys tooltip in the game says what a decoy does now

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/research_and_upgrades.md (R3, T1, T58)

## Goal
The tooltip of Advanced Decoys in the game's data has the words of R3. The game still has the prototype's words, which describe the old rule. This is a fault found in the review of order 90, which corrected the spec and left the code for this order.

Read first: `hub/decisions.md` ("The oddities, settled"), and R3, T1 and T58 in `hub/specs/research_and_upgrades.md`.

## Scope
Only these files:
- `scripts/sim/balance.gd`: the `tooltip` of the `ADVANCED_DECOYS` entry
- `tests/test_balance.gd`: the expected `tooltip` of the same entry
- `tests/test_research.gd`: the new test for T58. It may go in `tests/test_balance.gd` instead if it fits better there.

Change nothing in `scripts/ui/`, `scenes/`, `hub/` or `reference/`.

## What to build
- **Old words:** `Unlocks construction of high-energy decoys that can absorb Hunter strikes.`
- **New words, exactly:** `Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out.`
- The apostrophe is the ordinary one (U+0027), and "high-energy" has an ordinary hyphen.
- Change the data and the expected value in `test_balance.gd` together, because the present test compares every tooltip and expects the old words.
- Add a test for T58. It reads the tooltip of `CORE_SYSTEMS` / `ADVANCED_DECOYS` from the data and compares it with the words above, written as a literal. `test_research.gd` already reads the Cloaked and Phantom tooltips in this way, through `Research.upgrade_data`.
- The upgrade's price (250), prerequisite (Improved Cloaking) and name do not change. Neither does any other upgrade.
- The research buttons show no tooltip, and that stays so.
- The Build Decoy tooltip in `internal_security.md` is a different text and is not part of this order.

## Done when
- `git grep -n "absorb Hunter strikes" -- scripts tests` finds nothing.
- The tooltip in `balance.gd`, the expected value in `test_balance.gd` and the literal in the T58 test are each the same as the text in R3, character for character.
- The T58 test fails when the old words are put back in `balance.gd`. Try this once, say so in the report, and undo it.
- `git diff` shows no other change to the upgrade data: the other 15 tooltips, and every price, prerequisite and effect value, are as before.
- Every other test is unchanged and passes.
- Both balance blocks are still printed with the same numbers. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
