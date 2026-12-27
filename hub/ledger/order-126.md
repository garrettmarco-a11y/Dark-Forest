# Order 126: Revise reconnaissance.md and weapons.md: the Quantum Spy costs 51, is silent and suppresses

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/reconnaissance.md, hub/specs/weapons.md

## Goal
Both specs describe the Quantum Spy of Stage 4b: base cost 51, one random draw (its hit), no change to detection in any case, and suppression of the target after a success. The Stealth Probe stays exactly as it is.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout"), Stage 4b in `hub/roadmap.md`, and both specs in full.

## Scope
Only `hub/specs/reconnaissance.md` and `hub/specs/weapons.md`. Two other orders of this plan revise `research_and_upgrades.md`, `turn_and_endings.md`, `main_screen.md`, `field_manual.md`, `analyzer.md`, `internal_security.md`, `archive.md` and `hunters.md`. Do not touch those.

## Settled for all three orders
- **Cost.** `QUANTUM_SPY_BASE_COST` is 51. The formula and Spy Logistics (-18%) are unchanged. Without Logistics the cost is 52.02, 102, 127.5 and 153 at distance 1, 50, 75 and 100. With Logistics it is 42.6564, 83.64, 104.55 and 125.46.
- **Draws.** On an ordinary signal a Quantum Spy makes exactly one draw, `rng.randi_range(1, 100)`, whether or not the target is powerful. Against a Hunter it makes none, as now.
- **Detection.** A Quantum Spy never changes it: not on a success, not on a failure against a threat, not against a powerful target, with or without upgrades.
- **Suppression.** After a successful Quantum Spy the signal is suppressed until the next signal arrives. It is worked out from the spy's state (`SUCCEEDED`) and the signal; no new field is kept. It ends wherever the reconnaissance states are cleared (R11).
- **A strike on a suppressed target** makes no detection draw and, if it succeeds, adds no detection. This holds for the Relativistic Strike, the Dimensional Collapse and the emergency collapse, powerful target or not. The draw is skipped on a miss too, because it comes before the hit roll and is thrown away on a miss.
- **Suppression changes nothing else:** not a strike's cost or chance to hit, not salvage, not the 20 for a first miss against a threat, not the 12 of Wait It Out, not the 25 of a failed emergency collapse, not the choice, not the damage to the universe.
- **A failed spy suppresses nothing. A Hunter is never suppressed.**
- **Hive mind.** Without effectiveness upgrades the spy is refused, as now. With Advanced or Singularity its effectiveness stays 10 or 30, as now. If it then succeeds, its intel is shown, but a hive mind is **never suppressed** and the suppression line is not shown. List this under Open questions.
- **Upgrades.** Advanced and Singularity keep +10 and +20 effectiveness and have no `detection_multiplier`. The spy's multiplier is therefore always 1.0, and no `Detection on use` line is ever shown for it.
- **The new line of the spy's block,** last in the block, exactly: `Tech suppression: target suppressed — strikes on this signal add no detection`. The label is `Tech suppression`. The spy's plain values gain the key `suppression`, which holds the text after the label, or `""` when the target is not suppressed; then no line is shown. The probe's values do not get this key. List the wording under Open questions.
- **No new log line.**

## What to revise
- **`reconnaissance.md`:** the introduction; R2 if it needs it; R5 (steps, draws, detection tables); R7 (reconnaissance can no longer take detection to 100); R8; R10 (keys, lines, all exact texts, the case with the analyzer); R11; R12; a rule for suppression; the decision map; Numbers; the edge cases, at least 4, 6, 7 and 17; the seed recipes; the tests; the differences from the prototype; open questions 4, 7 and 9.
- **Its tests:** go through every row. WIN-10, WIN-0 and LOSE-10 no longer fit; the spy uses HIT and MISS like the probe. At least T1 to T5, T8 to T16, T18, T20, T22, T24, T26, T29 to T33, T38 and T39 use a spy's recipe, cost or detection. T24 and T33 can no longer reach detection 100 with a spy: set detection to 100 directly and say so, or say what replaces them.
- **`weapons.md`:** the overview table; the upgrade values in R3; the costs in R4; R6 (now for the two strikes only, and with suppression); the draw table in R8; R9 and R11 where they name the increase; R14; Numbers; T9, T12, T13 and every other test that rolls a spy's increase or states its cost; the differences; open questions 1 and 2.
- **The spy's description** keeps its two lines, since the first is now true. Add a third line: `Does not raise detection.`
- **New tests, each with a way to fix its outcome and an exact expected result:**
  - the spy leaves detection unchanged on a success, on a failure against a threat and against a powerful target, each with no upgrades, with Advanced and Singularity, and with Improved Cloaking;
  - the spy makes exactly one draw, shown by `rng.state` against a second generator;
  - each strike, and the emergency collapse, that hits a suppressed target adds 0 and makes no detection draw, for a powerful and an ordinary target;
  - the same strikes after a failed spy, and with no spy, add detection as before;
  - a miss on a suppressed threat still adds 20, Wait It Out 12, a failed emergency collapse 25;
  - the cost, effectiveness and universe damage of a strike are the same with and without suppression;
  - suppression is gone on the next signal, after the emergency teleport and after New Game;
  - a hive mind that an upgraded spy succeeds against is not suppressed.
- Keep existing test numbers. Give new tests new numbers at the end. If a test has lost its meaning, keep its number and say what replaced it.
- Cite `hub/decisions.md` for the change and list it under the differences from the prototype.

## Done when
- Neither file gives the spy a base cost of 102 or a cost worked out from it, except where it describes the prototype or the change. (102 as the new cost at distance 50 is right.) The base effectiveness of 80 stays.
- Neither file says that a Quantum Spy rolls for, raises or reduces detection, except where it describes the prototype or the change.
- R5 of `reconnaissance.md` states one draw for each weapon, and its recipes match.
- R8 of `weapons.md` says that the draw against 0.3 is made only if the signal is neither powerful nor suppressed.
- Every resource total in the tests that includes a spy has been worked out again. For example, from 850 at distance 50 the spy leaves 748, and the probe and the spy together leave 688.
- The exact text of the spy's block has the new line for every target that is not a hive mind, and the text says that nothing of the kind is shown before a successful spy.
- Every acceptance line of Stage 4b that concerns the rules or the spy's block is named beside the tests that cover it.
- Every number for the Stealth Probe is the same as before, and so is every number for the two strikes on a target that is not suppressed.
- The two files do not contradict each other or `hub/decisions.md`.
- The report lists every test number changed or added, and any spec outside this plan's files that still states the spy's old cost or detection.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
