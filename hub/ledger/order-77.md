# Order 77: The Stealth Probe costs 30, makes one draw and never raises detection

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/reconnaissance.md (R5, R7, Numbers, How to test), hub/specs/weapons.md (R3, R4, R6, Numbers), hub/specs/research_and_upgrades.md (R3, R10, R12), hub/specs/turn_and_endings.md (R5, R10, T53, T61), hub/specs/main_screen.md (T12, T14, T15, T42)

## Goal
The game plays by the Stealth Probe of Stage 2b: base cost 30, one random draw (its hit), and no change to detection in any case. The Quantum Spy and the two strikes behave exactly as before.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout"), Stage 2b in `hub/roadmap.md`, and the spec parts named above. The specs are already revised; the code and tests still have the old probe.

## Scope
Only these files:
- `scripts/sim/balance.gd`, `scripts/sim/weapon_math.gd`, `scripts/sim/reconnaissance.gd`
- files directly in `tests/` named `test_*.gd`, only where a probe's cost, draws, detection or upgrade data makes a change necessary, or to add the tests below

Change nothing in `scripts/ui/`, `scenes/`, `hub/specs/`, `tests/helpers.gd` or `tests/run_tests.gd`.

## What to build
- **`balance.gd`:** `STEALTH_PROBE_BASE_COST` is 30. Remove `STEALTH_PROBE_DETECTION_CHANCE` and `STEALTH_PROBE_DETECTION`. Cloaked and Phantom lose the field `detection_multiplier`; their prices, prerequisites and bonuses (+8, +15) stay. Their tooltips are exactly:
  - Cloaked: `Masked probes: +8% effectiveness, improved survey intel.`
  - Phantom: `Phantom profile: +15% effectiveness (stacks), deep recon intel.`
- **`weapon_math.gd`:** `roll_detection_increase` returns 0 for the Stealth Probe and makes no draw, also for a powerful signal and with any upgrades. For the other three weapons its results and draws do not change. Correct its comment.
- **`reconnaissance.gd`:** follow the steps of R5. A failed probe against a threat adds nothing; a failed Quantum Spy against a threat still adds 20. The Quantum Spy's order of draws, payment, log lines and detection stay as they are. Hunters, refusals, cataloguing and the intel blocks do not change.
- **The screen** needs no change: it shows the new cost by itself. Neither tooltip nor weapon description is shown on it; do not add one.

## Tests
Expected values are literals copied from the specs. Each test below can be found by its number and spec.
- **`reconnaissance.md`:** new T34 to T39. Bring the existing tests for T1 to T33 into line with the spec's present rows, including the recipes HIT and MISS for the probe and WIN-10, WIN-0 and LOSE-10 for the spy. T24 and T33 reach detection 100 with the Quantum Spy.
- **`weapons.md`:** T2, T4, T10 to T13 and T55 as they now read; new T66 and T67. The bracketed notes and the `Detection on use` line of T67 are not in the build, so test its values: cost 60 and 49.2, effectiveness 60 and 83, bonus 23, cost reduction 0.18, detection multiplier 1.0. Say so in a comment and in the report.
- **`research_and_upgrades.md`:** T21, T22, T24 and T28 as they now read; new T56 and T57.
- **`turn_and_endings.md`:** T53 with the Quantum Spy (now in `tests/test_analyzer.gd`, with the probe); new T61.
- **`main_screen.md`:** T12, T14, T15 and T42. After the first press of T42 the Stealth Probe (60) and the Retrieval Team (50) are still enabled.
- **Seeds:** several tests fix a probe's outcome with a detection draw before the hit. Remove that draw, so that the seed is chosen for the hit alone. Known places: `test_play_screen.gd`, `test_analyzer_on_screen.gd` (`PROBE_HITS`), `test_rules_together.gd`, `test_reconnaissance.gd`, `test_weapon_math.gd`. Check `test_action_view.gd`, `test_balance.gd`, `test_game.gd` and `test_research.gd` too; this list may not be complete.
- `test_detection_100_by_a_probe_ends_the_game_on_the_next_turn` in `test_rules_together.gd` can no longer happen with a probe. Let the Quantum Spy reach 100, by the present T24, and rename the test.
- Do not delete or loosen a check that does not concern the probe. If a spec contradicts itself or `hub/decisions.md`, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- A test reads `STEALTH_PROBE_BASE_COST` as 30, and the probe costs 30.6, 60 and 90 at distance 1, 50 and 100, and 25.092, 49.2 and 73.8 with Logistics.
- `git grep -nE "STEALTH_PROBE_DETECTION" -- scripts` finds nothing, and a test checks that neither constant is defined.
- T34, T35 and T36 of `reconnaissance.md` find detection exactly 10 after a success, after a failure against a threat and against a powerful target, each with the four upgrade sets of the spec.
- T37 compares `rng.state` with a second generator that made one `randi_range(1, 100)`, in every case of T34 to T36.
- T38 and T39 find the Quantum Spy's detection as the spec gives it: 20, 19, 17, 16 and 40, 37, 31, 29 on success; 30 on a failure against a threat; 10 on a failure against anything else.
- T57 finds no `detection_multiplier` and no word "detection" in the data of the three Stealth Probe upgrades, and the two tooltips word for word.
- No expected cost, chance, detection value or draw of the Quantum Spy, the Relativistic Strike or the Dimensional Collapse has changed, except where a spec row now uses the spy in place of the probe. The report lists every existing test whose expected value or seed recipe changed, with the reason in a few words.
- Both balance blocks are still printed and equal the table at the end of `turn_and_endings.md` R10 (fixed: 5 won, 195 detected; sensible: 90 won, 110 detected). The report quotes both blocks.
- The report names, for at least three of the new tests, a small temporary change to a rule that made them fail. The change is not committed.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
