# Order 252: Fill in the Stage 8b balance rows and the six measured games from the merged rule

- Type: spec
- Maker: analyst-1

# Order: Fill in the Stage 8b balance rows and the six measured games from the merged rule

- Type: spec
- Spec: hub/specs/turn_and_endings.md (R10), hub/specs/known_worlds.md (K34)

## Goal
No cell that waits for the code order of the Stage 8b rule is left `PENDING`. The owner can read in the specs how the rule changed the balance, and how the careful policy fares.

The rule was built by order 248 (commit `5a0cd16`) and is merged. Its ledger entry holds only the order's text and not the printed blocks, so measure the figures on the merged build. Do not take them from a draft.

## What to do
**`turn_and_endings.md` R10:**
- Run the tests twice on the merged build. Put the three printed blocks of the balance check into the three Stage 8b rows: fixed, sensible and careful.
- Replace the paragraph that says a later spec order fills the rows in by what was measured: the date, the commit, that two runs were equal, and in a few sentences the difference of the fixed and the sensible policy from their Stage 8 rows. The careful policy has no earlier row; compare it with the other two policies of this stage. Keep the statement that no number is tuned to the counts.
- Bring into line the table of which build is compared with which rows, the two lists of how a reviewer checks the Stage 8b rule and rows, and the acceptance table, wherever they still speak of these rows as open.
- The table of draft figures for seeds 1 to 20,000 is about the turn limits. It stays, and stays marked as a draft.

**`known_worlds.md` K34:**
- Fill in all six rows: fixed seeds 1, 11 and 27, sensible seeds 1, 5 and 27. The values are in `GAMES_THAT_SPARE_NOTHING` in `tests/test_known_worlds_runs.gd`. Confirm them by playing the six games in a temporary script, and check that each ends with an empty list of known worlds.
- Replace the text on the later order, and the sentences under "The seeds stay" that rest on a trial copy, by what was measured. The rule for replacing a seed stays.

**Leave as they are** all cells and lines in `turn_and_endings.md` R9 marked `PENDING: after the tool order for the Stage 8b recording`. Another order makes that recording at the same time, and a later spec order fills them in.

No rule, number, policy, seed or test description is changed. No number is tuned, and none is proposed.

## Scope
- `hub/specs/turn_and_endings.md`
- `hub/specs/known_worlds.md`

No other file.

## Done when
- A search of `hub/specs/` for `PENDING: after the code order for the Stage 8b rule` finds nothing, and no cell of the K34 table is `PENDING`. The cells for the replay recording are unchanged.
- The three Stage 8b rows equal the blocks printed on the merged build, digit for digit. In each row the endings and "not ended" add up to 200. The report gives all three blocks in full, from two runs.
- The six K34 rows equal the values in `tests/test_known_worlds_runs.gd`, digit for digit, `rng.state` included. The report gives the result of playing the six games, the length of the list of known worlds at the end included.
- The rows of earlier stages are unchanged.
- No sentence in the two files still says that these figures are to come, and no figure from a draft stands as a result beside them.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the two files in scope are changed, nothing of a temporary script is committed, and the checks in the top-level README pass. Their output is in the report.
