# Order 227: Revise signals.md: the threat limit is 85, with its tables of shares

- Type: spec
- Maker: analyst-1

# Order: Revise signals.md: the threat limit is 85, with its tables of shares

- Type: spec
- Spec: hub/specs/signals.md

## Goal
`signals.md` describes the threat rule of Stage 8: `THREAT_SCORE_LIMIT` is 85 instead of 60, and about half of all civilizations are threats. Every example, table, share and test that follows from the limit is right for 85.

Read first: `hub/roadmap.md` Stage 8; `hub/decisions.md`, "Who is a threat"; `signals.md` R4 to R9, its numbers, edge cases, tests and open questions; `scripts/sim/signals.gd`; `tests/test_signals.gd`.

## Scope
- `hub/specs/signals.md` only. Four other orders revise other specs at the same time.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `THREAT_SCORE_LIMIT` 85 (was 60), `INITIAL_THREATS` 8 (was 10). `STRIKE_HARMLESS_STABILITY_LOSS` stays 5. `SPARE_CIV_THREAT_CHANCE` stays 0.45, `INACTION_THREAT_CHANCE` 0.35, `FAILURE_WAIT_THREAT_CHANCE` 0.55, `FAILURE_WAIT_CIV_CHANCE` 0.35. No other number of the rules changes.
- **Taking no action:** the second roll (`SPARE_CIV_THREAT_CHANCE`) is made only for a threat that is a civilization, was uncatalogued, is not a returning world, and whose first roll failed. A harmless civilization gets no roll at all. `archive.md` owns this rule.
- **Wait It Out** after a missed strike keeps its rolls, also for a harmless civilization.
- `signals.md` owns the limit, `archive.md` the roll, `turn_and_endings.md` the starting threats, the replay and the balance check.

## What the spec must say
- **R7.** A civilization that is not aggressive is a threat if its score is above 85; exactly 85 is not. The score, the aggressive trait and the rule for Hunters are unchanged.
- **The worked examples** redone, with cases at, just above and just below 85 for each of: neither blue shift nor broadcast, exactly one of them, both, and `NATURALLY_STEALTHY`. Keep a case that shows the half point matters.
- **The table of distances** redone. As a check, by hand: without the stealthy trait, neither gives a threat at distance 9 or less, exactly one at 69 or less, both always. With it, neither and exactly one are never threats, and both at 57 or less. Work these out again and do not just copy them.
- **The shares** over all generated signals, now 80.28% of civilizations and 24.084% of all signals, worked out exactly for 85 by enumeration, with the method said in a line. The decision measured about 48% of civilizations.
- **A numbered test for the share:** over a large fixed number of seeded signals, the share of civilizations that are threats lies between 43% and 53%. Give the seed and the number of signals.
- Say that no draw of generating a signal is added, removed or moved. With the same generator state a signal differs only in `is_threat`.
- The table of numbers: `THREAT_SCORE_LIMIT` 85, with its source now `hub/decisions.md`, and a test of its value.
- Go through the edge cases, R14's remarks and the other tests for anything that rested on 60 or on four in five, and correct it.
- A table "Existing tests that change for Stage 8", which names the tests in `tests/test_signals.gd` and in any other test file that rest on the old limit and says what each becomes. Search the test files for signals whose `is_threat` comes from the rule rather than being set by hand.
- A table that maps the Stage 8 acceptance line "The limit" to rules and tests.
- Choices left open go under "Open questions" with a default.

Try the figures in a temporary copy outside the repository if that helps. Commit nothing of it.

## Done when
- No sentence, example, table or test in `signals.md` still uses the limit 60 or the old shares, except where it is called the earlier or the prototype's value.
- Each worked example gives the score and the answer that R7 gives when followed by hand.
- The distance table and the exact shares can be reproduced from R4, R5 and R7.
- The share test has a seed, a count and the bounds 43% and 53%.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/signals.md` is changed, and the checks in the top-level README pass.
