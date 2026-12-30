# Order 229: Revise turn_and_endings.md: 8 starting threats, the new replay recording and pending balance rows

- Type: spec
- Maker: analyst-1

# Order: Revise turn_and_endings.md: 8 starting threats, the new replay recording and pending balance rows

- Type: spec
- Spec: hub/specs/turn_and_endings.md

## Goal
`turn_and_endings.md` covers Stage 8: a game starts with 8 latent threats, the order of draws when no action is taken is the new one, the replay test gets a new recording, and the result rows of the balance check for this stage are marked `PENDING`.

Read first: `hub/roadmap.md` Stage 8; `hub/decisions.md`, "Who is a threat"; `turn_and_endings.md` R2 to R6, R9, R10, "Numbers" and "How to test"; `tests/play_replay.gd`, `tests/record_play_replay.gd`, `tests/test_play_replay.gd`, `tests/test_full_run.gd`; `scripts/sim/archive.gd`, `game_state.gd` and `balance.gd`; `hub/ledger/order-214.md`, `order-220.md` and `order-224.md` for how Stage 7b did it.

## Scope
- `hub/specs/turn_and_endings.md` only. Four other orders revise other specs at the same time.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `THREAT_SCORE_LIMIT` 85 (was 60), `INITIAL_THREATS` 8 (was 10). `STRIKE_HARMLESS_STABILITY_LOSS` stays 5. `SPARE_CIV_THREAT_CHANCE` stays 0.45, `INACTION_THREAT_CHANCE` 0.35, `FAILURE_WAIT_THREAT_CHANCE` 0.55, `FAILURE_WAIT_CIV_CHANCE` 0.35. No other number of the rules changes.
- **Taking no action:** the second roll (`SPARE_CIV_THREAT_CHANCE`) is made only for a threat that is a civilization, was uncatalogued, is not a returning world, and whose first roll failed. A harmless civilization gets no roll at all. `archive.md` owns this rule.
- **Wait It Out** after a missed strike keeps its rolls, also for a harmless civilization.
- `signals.md` owns the limit, `archive.md` the roll, `turn_and_endings.md` the starting threats, the replay and the balance check.

## What the spec must say
- **State and New Game.** Threats remaining start at 8, in R2, R3, the index of constants and the tests. The index also gets the new limit. Tests that set threats to 10 by hand may keep it; say which tests relied on the start value.
- **The order of draws** when no action is taken, for each kind of signal: first roll, second roll, then those of the next turn. Refer to `archive.md` for the rule.
- **The replay (R9).** Name the rules that change play, which is what allows a new recording. The order of building:
  1. The code order for the rule deletes `tests/fixtures/play_replay.jsonl` and `tests/test_play_replay.gd` with its `.uid` file, because the comparison can no longer hold. It leaves `tests/play_replay.gd` and `tests/record_play_replay.gd` in place and makes no recording. Name what stands in for the replay in the meantime.
  2. A tool order, once the rule is merged, brings the test file back from the git history, makes the recording with the recorder, and reports the first difference from the old recording.
  - The recorder must refuse if the build does not have the Stage 8 rules; say how it checks that, in place of or beside the field `sector_traces`.
  - Check whether the policy, the six seeds and `TURN_LIMIT` (100) still do. Games are longer now. Try them in a temporary copy with a draft of the rules against the list "What the recording must hold", and replace as few seeds as possible. Add to that list: a harmless civilization left alone by taking no action, and an uncatalogued threat left alone whose first roll fails, so that the second is made. If the policy never does the first, say how it is changed so that it does.
  - Figures that only the merged rule can confirm are marked `PENDING: after the tool order for the Stage 8 recording`.
- **The balance check (R10).** Two Stage 8 rows, fixed and sensible, every figure marked `PENDING: after the code order for the Stage 8 rule`. The policies, the seeds and the limits of 100 and 300 turns stay unless the draft shows that a limit no longer holds. No number is tuned to restore the old counts.
  - Go through both arguments for why every game ends. Both policies strike every civilization, so more harmless ones are hit and each hit costs 5 stability, while fewer strikes bring victory closer. Correct the sentences this makes untrue. Play a draft over seeds 1 to 20,000 with both policies and give the longest games as figures of a draft, apart from the rows.
  - Extend the table of which build is compared with which rows, and say how a reviewer checks the code order and the later spec order that fills in the rows. One of the checks: in a copy of the build with the limit set to 60, the starting threats to 10 and the second roll made for every civilization again, the blocks equal the Stage 7b rows.
- **Tests.** New or changed numbered tests for all of this, a table "Existing tests that change for Stage 8" with test names, and a table that maps to tests the Stage 8 acceptance lines this spec owns: the starting threats, the three constants with a test each, the replay, the balance check and the earlier tests.
- Choices left open go under "Open questions" with a default.

Commit nothing of a draft build.

## Done when
- The acceptance lines named above are each covered by a rule and a numbered test.
- No sentence still says that a new game has 10 threats, that a harmless civilization left alone makes the second roll, or that the recording of Stage 7b is the present one, except where it is called earlier.
- The rows of Stage 7b and before are unchanged, and no draft figure stands in a Stage 8 row.
- The two steps of building the replay name every file that goes, stays or comes, and after step 1 no test fails for want of the recording.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/turn_and_endings.md` is changed, and the checks in the top-level README pass.
