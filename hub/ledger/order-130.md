# Order 130: The Quantum Spy costs 51, never raises detection and suppresses its target, and the readout says so

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/reconnaissance.md (R2, R5, R7, R10 to R13, Numbers, How to test), hub/specs/weapons.md (R3, R4, R6, R8, R10 to R12, Numbers, How to test), hub/specs/research_and_upgrades.md (R3, R10, R12), hub/specs/turn_and_endings.md (R10, T10, T19, T53), hub/specs/main_screen.md (R4, T7, T12, T15, T42, and the list of tests that change in Stage 4b)

## Goal
The game plays by the Quantum Spy of Stage 4b: base cost 51, one random draw (its hit), no change to detection in any case, and suppression of the target after a success. The spy's block in the readout says that the target is suppressed. The Stealth Probe, and a strike on a target that is not suppressed, behave exactly as before.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout"), Stage 4b in `hub/roadmap.md`, and the spec parts named above. The specs are already revised; the code and the tests still have the old spy.

## Scope
Only these files:
- `scripts/sim/balance.gd`, `scripts/sim/weapon_math.gd`, `scripts/sim/reconnaissance.gd`, `scripts/sim/strikes.gd`
- `scripts/ui/readout_format.gd`
- files directly in `tests/` named `test_*.gd`, only where the spy's cost, draws, detection, upgrade data or block makes a change necessary, or to add the tests below

Another order of this plan changes `scripts/ui/field_manual.gd` and the files `tests/test_field_manual*.gd`. Do not touch those. Change nothing in `scenes/`, `hub/`, `tests/helpers.gd` or `tests/run_tests.gd`.

## What to build
- **`balance.gd`:** `QUANTUM_SPY_BASE_COST` is 51. The spy's Advanced and Singularity lose the field `detection_multiplier`; their prices (150, 400), prerequisites and bonuses (+10, +20) stay. Their tooltips are exactly:
  - Advanced: `Enhanced quantum arrays: +10% effectiveness, sharper intel.`
  - Singularity: `Singularity emitters: +20% effectiveness (stacks), elite suppression.`
- **Suppression, one answer in one place:** a static query in `reconnaissance.gd`, for example `is_suppressed(state, target) -> bool`. It is true when the spy's state is `SUCCEEDED` and the target is neither a Hunter nor has `HIVE_MIND`. It is false for no target. It makes no draw, logs nothing and changes nothing. No new field is kept in `GameState`. The strike rules and the spy's block both use this query.
- **`weapon_math.gd`:** `roll_detection_increase` returns 0 without a draw for the Stealth Probe, for the Quantum Spy, and for either strike on a suppressed target. In every other case its results and draws do not change. Correct its comment.
- **`reconnaissance.gd`:** follow the steps of R5. A use of either weapon never changes detection, a failed spy against a threat included. The spy's values gain the key `suppression`: `target suppressed — strikes on this signal add no detection` when the target is suppressed, otherwise `""`. The probe's values do not get this key. Refusals, payment, cataloguing, log lines and the rules for a Hunter do not change. There is no new log line.
- **`strikes.gd`:** suppression reaches all three kinds of strike (Relativistic Strike, Dimensional Collapse, emergency collapse) through `roll_detection_increase`, so this file may need no change. The 20 of a first miss against a threat, the 12 of Wait It Out and the 25 of a failed emergency collapse stay, suppressed or not.
- **`readout_format.gd`:** the spy's block ends with the line `Tech suppression: {suppression}` when that value is not `""`. The label is bold like the others, and the line has no color of its own. The formatter does not work out whether a target is suppressed.
- Nothing else on the screen changes: no new node, button or color. The build shows no weapon descriptions and no upgrade tooltips; do not add them.

## Tests
Expected values are literals copied from the specs. Each test can be found by its number and spec.
- **`reconnaissance.md`:** bring T1 to T33 into line with the present rows, using only the recipes HIT and MISS. WIN-10, WIN-0 and LOSE-10 go. Existing tests of the spy's old detection are replaced by T38 to T41. New T38 to T45.
- **`weapons.md`:** T2, T4, T7, T9 to T13 and T55 as they now read. New T68 to T78. The `Detection on use` line and the bracketed notes of T69 and the texts of T75 are not in the build: test the values behind them (cost, effectiveness, bonus, cost reduction, detection multiplier) and say so in a comment and in the report.
- **`research_and_upgrades.md`:** T21, T22, T24 and T28 as they now read. New T60.
- **`turn_and_endings.md`:** T10, T19 and T53 as they now read.
- **`main_screen.md`:** T7, T12, T15 and T42 as they now read, and the tests listed in that spec under "these change in Stage 4b".
- **Seeds:** several tests fix a spy's outcome with a detection draw before the hit roll. Remove that draw, so that the seed is chosen for the hit alone. Known places: `test_play_screen.gd`, `test_analyzer_on_screen.gd` (`SPY_HITS`), `test_rules_together.gd`, `test_research.gd`, `test_reconnaissance.gd`, `test_analyzer.gd`. Check `test_action_view.gd`, `test_balance.gd`, `test_game.gd`, `test_signal_view.gd`, `test_readout_format.gd`, `test_weapon_math.gd` and `test_turn.gd` too; this list may not be complete.
- `test_detection_100_by_a_spy_ends_the_game_on_the_next_turn` in `test_rules_together.gd` can no longer happen with a spy. Let a first miss of a strike against a threat bring detection to 100, or set it to 100 directly and say so in a comment, and rename the test.
- **Not in this order:** `research_and_upgrades.md` T59 and T61, `turn_and_endings.md` T69 to T72, and `main_screen.md` T70 to T73. The next plan adds them. Their absence is not a fault of this order.
- Do not delete or loosen a check that does not concern the spy. If a spec contradicts itself or `hub/decisions.md`, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- A test reads `QUANTUM_SPY_BASE_COST` as 51. The spy costs 52.02, 102, 127.5 and 153 at distance 1, 50, 75 and 100, and 42.6564, 83.64, 104.55 and 125.46 with Logistics.
- T38, T39 and T40 of `reconnaissance.md` find detection exactly 10 after a success, after a failure against a threat, and against a powerful target, each with the upgrade sets of the spec.
- T41 compares `rng.state` with a second generator that made one `randi_range(1, 100)`, in every case of T38 to T40.
- T71 of `weapons.md` finds that each strike and the emergency collapse add no detection and make no detection draw when they hit a suppressed target, powerful or not. T72 and T73 find the old amounts and draws with no spy and after a failed spy.
- T74 and T75 find that a miss, the choice, cost, chance to hit and damage to the universe are the same with and without suppression.
- T76 finds that suppression is gone on the next signal, after New Game and after the emergency teleport. T77 and T78 find that a hive mind and a Hunter are never suppressed.
- T42 finds the exact suppression line after a successful spy, and no text with "suppress" before it, after a failed spy or after the probe alone.
- T60 finds no `detection_multiplier` and no word "detection" in the data of the three Quantum Spy upgrades, and the two tooltips word for word.
- No expected cost, chance, detection value or draw of the Stealth Probe, or of a strike on a target that is not suppressed, has changed. The report lists every existing test whose expected value or seed recipe changed, with the reason in a few words.
- Both balance blocks are still printed and equal the table in `turn_and_endings.md` R10 (fixed: 5 won, 195 detected, average 22.5; sensible: 77 won, 123 detected, average 35.6). The report quotes both blocks.
- The report names, for at least three of the new tests, a small temporary change to a rule that made them fail. The change is not committed.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
