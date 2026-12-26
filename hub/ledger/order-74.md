# Order 74: Revise reconnaissance.md and weapons.md: the Stealth Probe costs 30 and never raises detection

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/reconnaissance.md, hub/specs/weapons.md

## Goal
Both specs describe the Stealth Probe of Stage 2b: base cost 30, one random draw (its hit), and no change to detection in any case. The Quantum Spy and the two strikes stay exactly as they are.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout"), Stage 2b in `hub/roadmap.md`, and both specs in full.

## Scope
Only `hub/specs/reconnaissance.md` and `hub/specs/weapons.md`. Another order of this plan revises `research_and_upgrades.md`, `turn_and_endings.md` and `main_screen.md`; do not touch those.

## Settled for both orders
- `STEALTH_PROBE_BASE_COST` is 30. The formula, the distance divisor and Probe Logistics (-18%) are unchanged. Without Logistics the cost is 30.6, 60, 75 and 90 at distance 1, 50, 75 and 100. With Logistics it is 25.092, 49.2 and 73.8 at distance 1, 50 and 100.
- On an ordinary signal a Stealth Probe makes exactly one draw, `rng.randi_range(1, 100)`, also against a powerful target. Against a Hunter it makes none, as now.
- It never changes detection: not on a success, not on a failure against a threat, not against a powerful target, with or without upgrades.
- `STEALTH_PROBE_DETECTION_CHANCE` and `STEALTH_PROBE_DETECTION` no longer exist.
- Cloaked and Phantom keep +8 and +15 effectiveness and have no `detection_multiplier`. The probe's detection multiplier is therefore always 1.0, and no `Detection on use` line is ever shown for it.
- The Quantum Spy keeps its cost, odds, draws and detection: the rolled increase on success, 20 on a failure against a threat.
- The probe's description becomes `Immediate reconnaissance. Does not raise detection.` List the new wording under Open questions.

## What to revise
- **`reconnaissance.md`:** the introduction, R5 (steps, draws and both detection tables, separately for each weapon), R7, the decision map, the Stage 2 acceptance table where it says costs and detection are unchanged, Numbers (base cost, formula, example costs, description), edge cases 4, 6, 7, 8 and 17, the seed recipes, the tests, the differences from the prototype, and open questions 4, 7 and 9. Only the spy can now take detection to 100 or give away a threat or a powerful target by a rise.
- **Its tests:** go through every row. The recipes WIN-10, WIN-8, WIN-0 and LOSE-10 no longer fit the probe; give it its own for success and failure. At least T1 to T17, T19, T20, T22, T24, T26 and T29 to T33 use a probe's recipe, cost or detection. T24 and T33 need the spy to reach detection 100.
- **`weapons.md`:** the overview table, the upgrade values in R3, the costs in R4, all of R6 (it is no longer the same for all four weapons), the text that refers to R6, the description in R14, Numbers, T4, T10 to T13, T56 and any other test that rolls a probe's increase, and difference 1.
- **New tests:** the probe leaves detection unchanged on a success, on a failure against a threat and against a powerful target, each with no upgrades, with Cloaked and Phantom, and with Improved Cloaking; the probe makes exactly one draw, shown by `rng.state` against a second generator; the spy's detection is as before on success and on failure.
- Keep existing test numbers. Give new tests new numbers at the end. If a test has lost its meaning, keep its number and say what replaced it.
- Cite `hub/decisions.md` for the change and list it under the differences from the prototype.

## Done when
- Neither file gives the probe a base cost of 60 or a cost worked out from it, and every probe cost agrees with the formula at base 30. The base effectiveness of 60 stays.
- Neither file says that a Stealth Probe rolls for, raises or reduces detection, except where it describes the prototype or the change.
- The two removed constants appear only where the text says they were removed.
- R5 of `reconnaissance.md` states one draw for the probe and the unchanged draws of the spy, and its recipes match.
- Every resource total in the tests that includes a probe has been worked out again. For example, the probe and the spy at distance 50 cost 60 + 204 = 264, and 850 becomes 790 after the probe.
- The new tests above exist, each with a way to fix its outcome and an exact expected result.
- Every number for the Quantum Spy, the Relativistic Strike and the Dimensional Collapse is the same as before.
- The two files do not contradict each other or `hub/decisions.md`.
- The report lists every test number changed or added, and any other spec outside this plan's five files that still states the probe's old cost or detection.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
