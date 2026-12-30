# Order 228: Revise archive.md and known_worlds.md: sparing a harmless civilization costs nothing

- Type: spec
- Maker: analyst-1

# Order: Revise archive.md and known_worlds.md: sparing a harmless civilization costs nothing

- Type: spec
- Spec: hub/specs/archive.md, hub/specs/known_worlds.md

## Goal
`archive.md` says that the second roll of taking no action is made only for a threat, and that leaving a harmless civilization alone makes no roll. `known_worlds.md` agrees with it, and its measured whole games are ready to be measured again.

Read first: `hub/roadmap.md` Stage 8; `hub/decisions.md`, "Who is a threat"; `archive.md` R6, R7, R9, its numbers, edge cases, tests and open questions; `known_worlds.md` R3, R14, K34, K56 and its tables of existing tests; `scripts/sim/archive.gd`; `tests/test_archive.gd`, `tests/test_archive_known_worlds.gd`, `tests/test_known_worlds_runs.gd`; `tests/test_full_run.gd` for the two policies.

## Scope
- `hub/specs/archive.md`
- `hub/specs/known_worlds.md`

Four other orders revise other specs at the same time. Do not touch their files.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `THREAT_SCORE_LIMIT` 85 (was 60), `INITIAL_THREATS` 8 (was 10). `STRIKE_HARMLESS_STABILITY_LOSS` stays 5. `SPARE_CIV_THREAT_CHANCE` stays 0.45, `INACTION_THREAT_CHANCE` 0.35, `FAILURE_WAIT_THREAT_CHANCE` 0.55, `FAILURE_WAIT_CIV_CHANCE` 0.35. No other number of the rules changes.
- **Taking no action:** the second roll (`SPARE_CIV_THREAT_CHANCE`) is made only for a threat that is a civilization, was uncatalogued, is not a returning world, and whose first roll failed. A harmless civilization gets no roll at all. `archive.md` owns this rule.
- **Wait It Out** after a missed strike keeps its rolls, also for a harmless civilization.
- `signals.md` owns the limit, `archive.md` the roll, `turn_and_endings.md` the starting threats, the replay and the balance check.

## What `archive.md` must say
- **R6, step 4** and the table of rolls: the condition above. The log line of the roll keeps its words. For an uncatalogued harmless civilization the table now says 0 rolls. An uncatalogued threat still makes 1 or 2, a catalogued one 1.
- **R7 and R9:** a harmless civilization has chance 0 of adding a threat, catalogued or not, with or without reconnaissance. A threat keeps 0.6425 uncatalogued and 0.35 catalogued.
- What the archive still does for the player after this, in one or two sentences, and what a rise in latent threats after taking no action now tells the player: that the signal was a threat. Say that this is accepted, since the log line and the figure existed before.
- The introduction, edge cases and open questions brought into line. The open question on whether a probe makes a harmless civilization safe to leave no longer applies.
- **Tests:** every test that rests on the old roll for a harmless civilization is changed (T11, T17, T18, T23, T25, T32 and T36 among them; look for others). Add one that shows, for uncatalogued harmless civilizations over many seeds, that taking no action leaves `rng.state` as it was until the next turn starts and adds no threat.
- A table "Existing tests that change for Stage 8" with the names of the tests in `tests/`, and a table that maps the acceptance line "Sparing a harmless civilization costs nothing" to rules and tests.

## What `known_worlds.md` must say
- No rule of it changes. A spared harmless civilization is still recorded and never develops. Add a numbered test that spares one by taking no action and plays 50 turns on: it is still `EMERGING`, quiet and never returns. Say how the test keeps the run from ending within those turns.
- **K34.** All six games change, since threats, starting threats and draws change. The present figures are kept only as earlier ones, if at all, and the new rows are marked `PENDING: after the code order for the Stage 8 rule`. The code order puts the values of its own build into the test; a later spec order copies them here. The point of the test is a game that spares nothing, so its list of known worlds must be empty at the end. Try the seeds in a temporary copy with a draft of the rule. Where one no longer gives an empty list, replace it by the lowest seed that does and say so.
- **K56,** a player who spares everything on seeds 1 to 50: check with the draft that every game still ends by turn 100 and that some games have a return and some a broadcast. If not, say what the test asks instead. Its figures from an old draft are replaced or called old.
- Look for other tests that rest on the starting threats, the old limit or the old second roll, and list them in a table "Existing tests that change for Stage 8".

Commit nothing of the draft.

## Done when
- No sentence, table or test in `archive.md` still gives a harmless civilization a chance of adding a threat when no action is taken, except where it is called the earlier or the prototype's rule.
- The tables of rolls and of chances agree with step 4 of R6 for every kind of signal.
- The new test of 50 turns and the test of `rng.state` are numbered and can be built as written.
- The new K34 rows are marked `PENDING`, and no figure of a draft stands in them as a result.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the two files in scope are changed, and the checks in the top-level README pass.
