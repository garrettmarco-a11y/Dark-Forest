# Order 82: Revise turn_and_endings.md: five endings, the decoy in the turn, and stability under the secret police

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/turn_and_endings.md

## Goal
`turn_and_endings.md` describes the turn and the endings of Stage 3: five endings, a decoy spent as the signal is chosen, and a decay roll on every turn from turn 2.

Read first: `hub/decisions.md` ("The oddities, settled" and "One resource"), Stage 3 in `hub/roadmap.md`, and `turn_and_endings.md` in full.

## Scope
Only `hub/specs/turn_and_endings.md`. Other orders of this plan revise `hunters.md`, `internal_security.md` and `main_screen.md`. Until they are merged those files still describe the old rules; follow the list below and not their old text. The measurement below needs a temporary change to a script; do not commit it.

## Settled for all orders of this plan
- **Endings:** Mission Complete, Detected, Universe Collapse, First Contact, A New Path. The prototype's ending for resources below 0 is gone: no id, no condition, no words, no constant, no line in the balance blocks. The ending check has three conditions, in this order: threats, detection, universe stability.
- Resources still never go below 0, because every purchase that cannot be afforded is refused.
- **The decoy.** In step 3 an active Hunter's countdown falls by 1. If it is then 0 or less and the player has a decoy, before anything is drawn: one decoy is spent, the Hunter is gone, and `A decoy was destroyed, saving you from the Hunter's attack!` is logged on the new turn's number. Step 3 then goes on as with no Hunter active: the anomaly roll, then an anomaly or an ordinary signal. The rest of the turn is as usual, the arrival roll of step 9 included. Spending the decoy makes no draw and does not change detection.
- With no decoy, step 8 is as before: detection 100, and the game ends as Detected.
- A strike that hits a Hunter destroys it, with or without decoys, and spends none.
- **The decay**, step 11, from turn 2: `rng.randi_range(1, 3)` without the secret police, as before; `rng.randi_range(0, 1)` with them (`SECRET_POLICE_DECAY_MIN`, `SECRET_POLICE_DECAY_MAX`, owned by `internal_security.md`). It is one draw in either case.

## What to revise
- **The turn:** the introduction and its list of endings, R4 (steps 3, 8 and 11, what follows from the order, the table of rolls, the table of log lines), and R5 (the row for a hit on a Hunter, `all four conditions`, and the case where income takes a result back).
- **The endings:** R6 (the check, the words, the log lines, the paragraph on the ending that cannot be reached), R7 if it counts them, Numbers (the resources constant goes), and open question 3, which no longer applies.
- **Edge cases:** at least 12. With the secret police stability now falls slowly, so say what that means for a very long run.
- **R10:** the list of what is recorded and the sample blocks lose one line. Bring the reasons for the sensible policy's limit of 300 turns into line with the new decay; the limit itself stays. The policy's own rules do not change.
- **The balance table:** head its columns for five endings. The fixed policy's row stays 5 won, 195 detected, average 22.5, lowest 1, highest 41. Measure the sensible policy's new row: change only the stability step in the working copy as settled above, run the balance check, record its block, then undo the change. Also play the sensible policy over at least 2,000 seeds with that change and give the longest game, to support the limit. Say that Stage 2 and 2b left the old row as it was (90 won, 110 detected, average 39.5, lowest 1, highest 98), and that a Stage 3 code order compares its blocks with the new table.
- **Tests:** the general starting state has the secret police active. Keep it, and go through every test that starts a turn, compares `rng.state` or states stability. At least T6, T12, T19, T20, T24, T25, T27, T35 and T54 change or need checking. T24 now has 7 non-empty combinations.
- **T19** keeps its number and becomes: every purchase tried with resources just below its price is refused and leaves resources as they were, and resources set directly below 0 end nothing at the check. The purchases are the two strikes, the two reconnaissance weapons, an upgrade, scramblers, secret police, retrieval team and decoy, with whatever each needs besides resources set directly. An emergency collapse that cannot be afforded is refused too, and the choice stays pending.
- **New tests**, each with a way to fix its outcome and an exact result: a whole turn in which time runs out with a decoy owned (decoys, Hunter, detection, log order, not over, an ordinary signal, and by another seed an anomaly); the same without a decoy; the draws of a turn with a Hunter still tracking and the police active, which is one `randi_range(0, 1)`; the list of ending ids has exactly the five.
- Keep existing test numbers and give new tests new numbers at the end. Record the changes under the differences from the prototype, citing `hub/decisions.md`. There, describe the dropped ending without using its name or id.

## Done when
- `git grep -niE "resources exhausted|RESOURCES_EXHAUSTED|EXHAUSTED_RESOURCES|exhausted your resources" -- hub/specs/turn_and_endings.md` finds nothing.
- No passage says there are six endings or four conditions in the check, or that resources below 0 end or save a game.
- R4's steps, its table of rolls and its table of log lines agree with one another on the decoy and the decay.
- The balance table has a measured row for the sensible policy. The report quotes both printed blocks and the temporary change that produced them, and `git diff` shows that no script or test was changed.
- The fixed policy's row is unchanged, and the measurement printed the same numbers for it.
- The new tests above exist, and T19 covers every purchase named.
- Every number not named above is the same as before.
- The file does not contradict `hub/decisions.md` or the settled list.
- The report lists every test number changed or added.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
