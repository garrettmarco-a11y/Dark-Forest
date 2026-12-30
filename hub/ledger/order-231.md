# Order 231: Bring the other specs into line with Stage 8: starting threats and the roll no longer made

- Type: spec
- Maker: analyst-1

# Order: Bring the other specs into line with Stage 8: starting threats and the roll no longer made

- Type: spec
- Spec: hub/specs/main_screen.md, turn_report.md, weapons.md, reconnaissance.md, hunters.md, research_and_upgrades.md, internal_security.md, anomalies.md, analyzer.md

## Goal
No spec outside the four that own the change still rests on 10 starting threats, on the threat limit 60, or on the roll for a harmless civilization that is left alone. The code order that follows can then change tests by the specs alone.

Read first: `hub/roadmap.md` Stage 8; `hub/decisions.md`, "Who is a threat"; the files in scope where they speak of threats, harmless civilizations, taking no action or a new game; the tests in `tests/` that belong to them.

## Scope
- `hub/specs/main_screen.md`, `turn_report.md`, `weapons.md`, `reconnaissance.md`, `hunters.md`, `research_and_upgrades.md`, `internal_security.md`, `anomalies.md`, `analyzer.md`. Change a file only where something in it is untrue under Stage 8, or where it needs the table of tests named below.

Four other orders revise `signals.md`, `archive.md` with `known_worlds.md`, `turn_and_endings.md` and `field_manual.md` at the same time. Do not touch those files.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `THREAT_SCORE_LIMIT` 85 (was 60), `INITIAL_THREATS` 8 (was 10). `STRIKE_HARMLESS_STABILITY_LOSS` stays 5. `SPARE_CIV_THREAT_CHANCE` stays 0.45, `INACTION_THREAT_CHANCE` 0.35, `FAILURE_WAIT_THREAT_CHANCE` 0.55, `FAILURE_WAIT_CIV_CHANCE` 0.35. No other number of the rules changes.
- **Taking no action:** the second roll (`SPARE_CIV_THREAT_CHANCE`) is made only for a threat that is a civilization, was uncatalogued, is not a returning world, and whose first roll failed. A harmless civilization gets no roll at all. `archive.md` owns this rule.
- **Wait It Out** after a missed strike keeps its rolls, also for a harmless civilization.
- `signals.md` owns the limit, `archive.md` the roll, `turn_and_endings.md` the starting threats, the replay and the balance check.

## What to change
- **`main_screen.md`:** the text on turn 1 is `Latent threats: 8`. Check every test that starts from a new run.
- **`turn_report.md`:** T6 has taking no action on a harmless civilization add a threat, which can no longer happen. Correct it, and test instead that with the same low rolls a harmless one adds none. The remark that the report does not hint what the target was: the words `No action taken.` still do not, but a rise in latent threats after taking no action now means that the signal was a threat. After Wait It Out it can be either. Say so plainly and change no text of the report.
- **`weapons.md`:** Wait It Out is unchanged, 0.7075 and 0.35 included; add one sentence that says this is on purpose and differs from taking no action. `STRIKE_HARMLESS_STABILITY_LOSS` stays 5; make sure a numbered test covers its value.
- **`reconnaissance.md`:** check the example targets against the limit 85 (Hostile is aggressive; Harmless scores 52.5), and every sentence on what a probe or spy changes about leaving a signal alone.
- **All files in scope:** search for tests and examples that take their threat status from the rule of `signals.md` R7, that count on the threats a new game starts with, or that count draws when no action is taken on a harmless civilization. Where a test sets threats to 10 by hand, it stays as it is. Where it says "threats remaining 10" as part of a stated start, make clear that the test sets it.
- In each spec with tests that must change, a short table "Existing tests that change for Stage 8", with the file and name of each test and what it becomes. Find the tests by reading `tests/`: some build a new `GameState` and expect 10 without setting it. Tests that belong to a spec of another order are left to that order, and tests that belong to no spec are listed in the report.

A temporary copy with the three changes made shows which tests fail; use it to check the tables. Commit nothing of it.

## Done when
- A search of the files in scope finds no sentence, example or test that is untrue under the shared contract.
- Every test that fails in a copy with the three changes made is in a table of one of the files in scope, or is named in the report with the spec it belongs to.
- No rule, number or text of the game is changed other than the starting value on the screen.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- The report lists each file in scope and says what was changed in it, or that nothing had to be.
- Only files in scope are changed, and the checks in the top-level README pass.
