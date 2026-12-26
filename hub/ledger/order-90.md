# Order 90: Revise research_and_upgrades.md: the Advanced Decoys tooltip says what a decoy does now

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/research_and_upgrades.md

## Goal
The tooltip of Advanced Decoys in `research_and_upgrades.md` describes the decoy of Stage 3. This is a fault found in the review of order 87: the present words, `Unlocks construction of high-energy decoys that can absorb Hunter strikes.`, describe the old rule.

Read first: `hub/decisions.md` ("The oddities, settled"), `hub/specs/hunters.md` R7 and R8, and in `research_and_upgrades.md` R3, R11, R12, the tests that read tooltips (T1 among them), "Differences from the prototype" and "Open questions".

## Scope
Only `hub/specs/research_and_upgrades.md`. The code and its test (`scripts/sim/balance.gd`, `tests/test_balance.gd`) still have the old words. A later order changes them to match this spec; do not touch them here.

## Settled for this order
- A decoy is spent when a Hunter's countdown runs out: the Hunter takes it and leaves, and the game goes on. A strike on a Hunter spends none.
- The new tooltip, word for word: `Unlocks construction of high-energy decoys. A decoy saves you when a Hunter's time runs out.`
- The apostrophe is the ordinary one (U+0027), as in the log line about the decoy. "high-energy" keeps its ordinary hyphen.
- The upgrade's price (250), prerequisite (Improved Cloaking) and effect do not change. Neither does any other tooltip.
- The Build Decoy tooltip in `internal_security.md` stays as it is. Order 81 checked it against the new rule and kept it.

## What to revise
- **R3:** the row of `ADVANCED_DECOYS` in the table of tooltips, and the note on punctuation below that table, so that it covers the apostrophe. Add a sentence that this tooltip differs from the prototype's, and why, beside the one about Cloaked and Phantom.
- **Tests:** T1 compares every tooltip with R3 and needs no new number for this. Add one new test at the end of the list that reads this tooltip from the data and gives its exact words as the expected result. Keep the present test numbers.
- **Differences from the prototype:** a new entry at the end of the list, citing `hub/decisions.md`. It may quote the old words.
- **Open questions:** one new entry at the end: are these the right words? Default: the words above. The decision gives none.
- Any other passage of the file that says or implies that a decoy absorbs a strike. Say in the report if there is none.

## Done when
- R3 has the new words exactly as settled above.
- `git grep -n "absorb Hunter strikes" -- hub/specs` finds nothing, except in the entry under "Differences from the prototype" if it quotes the old words.
- The new test, the new difference and the new open question exist, and no present number in those lists has changed.
- The other 15 tooltips, every price, every prerequisite and every effect value are the same as before; `git diff` shows it.
- The file does not contradict `hub/decisions.md` or `hunters.md`.
- The report quotes the old and the new tooltip and names the two files that a later code order must change: `scripts/sim/balance.gd` and `tests/test_balance.gd`.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
