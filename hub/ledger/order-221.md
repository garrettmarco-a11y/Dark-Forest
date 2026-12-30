# Order 221: Fill in the Stage 7b balance rows and the four measured games from the merged trace rule

- Type: spec
- Maker: analyst-1

# Order: Fill in the Stage 7b balance rows and the four measured games from the merged trace rule

- Type: spec
- Spec: hub/specs/turn_and_endings.md, hub/specs/known_worlds.md

## Goal
No cell marked `PENDING: after order for the trace rule` is left in the specs. The owner can read there how the trace rule changed the balance.

The trace rule was built by order 214 (commit `62233cc`) and is merged. Its ledger entry holds only the order's text and not the printed blocks, so measure the figures on the merged build. Do not take them from a draft.

## What to do
**`turn_and_endings.md` R10:**
- Run the tests twice on the merged build. Put the two printed blocks of the balance check into the two Stage 7b rows, the fixed policy and the sensible one.
- Replace the text that says a later order will fill the rows in, and the figures from a draft build, by what was measured: the date, the commit, that two runs were equal, and in one or two sentences the difference from the Stage 6b rows.
- Bring into line the table of which build is compared with which rows, the list of how a reviewer checks the Stage 7b rows, and the acceptance table, wherever they still speak of these rows as open or send the reader to the ledger entry for the blocks.

**`known_worlds.md` K34:**
- Fill in the rows for fixed seed 27 and sensible seeds 1, 5 and 27. The values are in `GAMES_THAT_SPARE_NOTHING` in `tests/test_known_worlds_runs.gd`, and the test that uses them passes on the merged build. Confirm them by playing the four games in a temporary script, and check that each has at least one line `Strike traced: ...` and an empty list of known worlds at its end.
- The rows for fixed seeds 1 and 11 do not change.
- Replace the text on the later order and the figures from the draft build as above.

**Leave as they are** all cells and lines marked `PENDING: after order for the new replay recording` in R9. Another order makes that recording at the same time, and a later spec order fills them in.

No rule, number, policy, seed or test description is changed. No number is tuned, and none is proposed.

## Scope
- `hub/specs/turn_and_endings.md`
- `hub/specs/known_worlds.md`

No other file.

## Done when
- A search of `hub/specs/` for `PENDING: after order for the trace rule` finds nothing. The cells for the replay recording are unchanged.
- The two Stage 7b rows equal the blocks printed on the merged build, digit for digit. In each row the endings and "not ended" add up to 200. The report gives both blocks in full, from two runs.
- The four K34 rows equal the values in `tests/test_known_worlds_runs.gd`, digit for digit, `rng.state` included. The report gives the number of `Strike traced` lines in each of the four games.
- No sentence in the two files still says that these figures are to come, and no figure from a draft build stands beside them.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the two files in scope are changed, nothing of a temporary script is committed, and the checks in the top-level README pass.
