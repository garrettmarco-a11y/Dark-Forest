# Order 177: Fill in the Stage 6b balance rows of turn_and_endings.md

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/turn_and_endings.md

## Goal
The two `Stage 6b` rows of the table in R10 hold the results that the balance check prints with the new return rule, so the owner can see the balance and later builds have something to be compared with. The rule was built by order 169.

Read first: R10 of `turn_and_endings.md`; `hub/ledger/order-169.md`; `test_t36_t60_balance_check` in `tests/test_full_run.gd`.

## Scope
- `hub/specs/turn_and_endings.md` only.

## What to write
- Run the tests twice on the commit this order starts from. Copy the figures of both printed blocks into the two `Stage 6b` rows, digit for digit, in the form of the rows above them.
- Say under the table when, from which commit and by which order the rows were filled in, as is done for the Stage 6 rows.
- Correct only the sentences of R10, and of the tests and the acceptance table that refer to it, that say the rows are still `PENDING`. That includes the table of what a build is compared with: from now on it is the Stage 6b rows.
- In one or two sentences, say how the rows differ from those of Stage 6. Give no judgement and propose no number: the counts are a result and not a target.
- Change no rule, number, seed or policy, and keep the rows of the earlier stages.

## Done when
- A search of `hub/specs/turn_and_endings.md` finds `PENDING` only as part of `CHOICE_PENDING`.
- Both printed blocks are in the report in full, equal in two runs, and equal the two rows digit for digit.
- In each row the five endings and "Not ended" add up to 200, and "Not ended" is 0.
- The report lists every sentence that was changed, old and new.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/turn_and_endings.md` is changed.
