# Order 244: Revise turn_and_endings.md: the new draw, the careful policy, the next replay recording and pending rows

- Type: spec
- Maker: analyst-1

# Order: Revise turn_and_endings.md: the new draw, the careful policy, the next replay recording and pending rows

- Type: spec
- Spec: hub/specs/turn_and_endings.md

## Goal
`turn_and_endings.md` covers Stage 8b: the order of draws holds the roll of a strike that is seen, the balance check has a third player, the replay test gets a new recording, and the result rows for this stage are marked `PENDING`.

Read first: `hub/roadmap.md` Stage 8b; `hub/decisions.md`, "A strike that is seen"; `turn_and_endings.md` R4, R5, R9, R10, "Numbers", "How to test" and open question 19; `signals.md` R7; `known_worlds.md` R15; `tests/test_full_run.gd`, `tests/play_replay.gd`, `tests/record_play_replay.gd`, `tests/test_play_replay.gd`; `scripts/sim/strikes.gd` and `signals.gd`; `hub/ledger/order-229.md`, `order-233.md` and `order-236.md` for how Stage 8 did it.

## Scope
- `hub/specs/turn_and_endings.md` only. Three other orders revise other specs at the same time.

## Shared contract (the same in all four spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `STRIKE_HARMLESS_THREAT_CHANCE` is new, 0.5. `STRIKE_HARMLESS_STABILITY_LOSS` is removed, with its log line `Internal stability fell — possible false positive.` No other number of the rules changes.
- **The rule.** When a Relativistic Strike, a Dimensional Collapse or an emergency collapse hits a civilization that is not a threat and not a Hunter, and the target is not suppressed by a Quantum Spy, one roll `rng.randf() < STRIKE_HARMLESS_THREAT_CHANCE` is made. If it succeeds, the latent threats rise by 1 and a second log line follows. Internal stability does not change.
- **Its place:** after the salvage roll and its payment, and after the line on limited strategic value, before any roll of the next turn. It is the last roll of the strike.
- **No roll and no threat from this rule:** a hit on a threat, on a Hunter (also one that is a civilization), on a natural source or on a suppressed target, and any miss.
- **Unchanged:** the line `Strike confirmed technosignature, but post-action review suggests limited strategic value.`; cost, chance to hit, detection, traces and salvage; Wait It Out with its rolls, also for a harmless civilization; the texts of the turn report.
- **Owners:** `weapons.md` owns the rule and the words of the new log line. The other specs refer to that line and do not quote it. `turn_and_endings.md` owns the order of draws over a whole turn, the balance check and the replay. `field_manual.md` owns the manual's words.
- **Tests that change** are listed by the spec that owns the test, which is the one whose numbered test it carries out. A failing test owned by another spec is only named in the report.

## What the spec must say
- **The order of draws** after a hit on a harmless civilization, up to and into the next turn. Refer to `weapons.md` for the rule.
- **The balance check (R10), the careful policy:**
  - Each turn it first takes the sensible policy's three steps, exactly as that policy does.
  - It strikes a Hunter and a known world that has returned, with a Relativistic Strike, if it can pay.
  - It strikes any other signal that looks civilized, by the same test as the other policies, only if its threat score is above `THREAT_SCORE_LIMIT` and it can pay. Otherwise it takes no action.
  - The score is that of `signals.md` R7, from the source, the shift, the shape of the signal and the measured range, which is `distance + range_error`, at least 1. No trait is used, and neither is `is_threat`. The test takes the score's numbers from the game and does not copy them. Suggested: a fresh `SignalData` with only what is visible, given to `Signals.is_threat_for`.
  - After a miss and on an anomaly it does what the sensible policy does.
  - It plays seeds 1 to 200. Its block is printed third, in the form of the other two, under `balance, careful policy: 200 games, seeds 1-200`. As for the others, only that every game ends is asserted.
  - Give it a turn limit. Play a draft over seeds 1 to 20,000 to find one, and argue why its games end, as the spec does for the sensible policy. It spares many worlds, so its games are longer.
- **The fixed and the sensible policy are unchanged.** Go through both arguments for why their games end, since a harmless hit no longer lowers stability and may add a threat. Correct what this makes untrue, and check both limits with the same draft.
- **Result rows:** three Stage 8b rows, every figure marked `PENDING: after the code order for the Stage 8b rule`. Draft figures stand apart from the rows and are called draft. No number is tuned. Extend the table of which build is compared with which rows, and say how a reviewer checks the code order: among other things, in a copy with the old stability loss put back and the new roll taken out, the fixed and sensible blocks equal the Stage 8 rows.
- **The replay (R9).** Name the rule that changes play, which is what allows a new recording. Two steps, as in Stage 8:
  1. The code order for the rule deletes `tests/fixtures/play_replay.jsonl`, `tests/test_play_replay.gd` and its `.uid` file, leaves `tests/play_replay.gd` and `tests/record_play_replay.gd` as they are, and makes no recording. Name what stands in for the replay in the meantime.
  2. A tool order, once the rule is merged, brings the test back from the git history, makes the recording, and reports the first difference from the old one.
  - The recorder must refuse on a build without the Stage 8b rule. Say how it checks that beside its present checks, by trying a harmless hit as well as by the constant.
  - Add to "What the recording must hold": a harmless civilization hit whose roll adds a threat, and one whose roll adds none, with how each is seen in the file.
  - Try the policy, the six seeds and `TURN_LIMIT` against the whole list in a draft. Replace as few seeds as possible.
  - Figures and places that only the merged rule can confirm are marked `PENDING: after the tool order for the Stage 8b recording`.
- **Numbers and tests.** The new constant in the tables and the old one out. T106 is replaced. New numbered tests for the draws, for each branch of the careful policy, and for its use of visible values only: changing the traits or `is_threat` of a signal does not change its choice. A table "Existing tests that change for Stage 8b", and a table that maps the acceptance lines this spec owns to tests.
- Open question 19 is answered by the owner; say so. New choices go under "Open questions" with a default.

Commit nothing of a draft build.

## Done when
- The Stage 8b acceptance lines on the order of draws, the careful policy, the replay, the balance check and the earlier tests are each covered by a rule and a numbered test.
- The careful policy is written as pseudocode like the other two, with no case left open.
- No sentence still says that a harmless hit costs stability, that there are only two policies, or that the Stage 8 recording is the present one, except where it is called earlier.
- The rows of Stage 8 and before are unchanged, and no draft figure stands in a Stage 8b row.
- The two steps of the replay name every file that goes, stays or comes, and after step 1 no test fails for want of the recording.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/turn_and_endings.md` is changed, and the checks in the top-level README pass.
