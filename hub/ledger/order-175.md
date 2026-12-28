# Order 175: Give the rules the plain facts of each finished turn, for the turn report

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_report.md (R1, R2 for the result ids, R3, the constants of R6, "How to test")

## Goal
After every action that ends a turn, `Game.turn_facts` holds plain values that say what the action did and what the figures were before and after. After every other call it is `null`. The run itself plays exactly as before. This is the rules' half of the turn report; the panel and its texts come in a later order.

Read first: all of `turn_report.md`; R3 to R5 of `turn_and_endings.md`; `scripts/sim/game.gd`, `turn.gd`, `archive.gd`, `strikes.gd`, `anomalies.gd`, `internal_security.gd`, `known_worlds.gd`, `ids.gd`.

## Scope
- `scripts/sim/turn_facts.gd` (new), with its `.uid`
- `scripts/sim/game.gd`, `archive.gd`, `strikes.gd`, `anomalies.gd`, `internal_security.gd`, `known_worlds.gd`, `ids.gd`, `balance.gd`
- `tests/test_turn_facts.gd` (new), with its `.uid`
- `tests/test_balance.gd` and `tests/test_ids.gd`: only the new constants and ids

Other orders of this plan run at the same time. Do not touch `scripts/ui/`, `scenes/`, any other existing test, or `hub/`.

## What to build
- **`TurnFacts`** with exactly the fields of R3. It holds nothing else, so it does not say what a spared signal was.
- **The result ids** of R2 in `Ids`. The texts of R2 are not part of this order.
- **The five rule functions** of R3 get the last parameter `facts := TurnFacts.new()` and set `result`, `weapon` and `designation` where they know them. Return values and existing calls stay as they are.
- **`Game`:** `turn_facts`, `mark_turn_start()`, the figures before and after, `missed_weapon` as it was before the action, and `broadcasting`. `turn_facts` is `null` after New Game, a refused action, an action that leaves the turn open, and an ending.
- **`KnownWorlds.broadcasting_count(state)`.** Use it for the log line of broadcasting worlds too if that makes one count of two, without changing the line.
- **`TURN_REPORT_SECONDS`** (4) and **`TURN_REPORT_FADE_SECONDS`** (0.5) in `balance.gd`, under "Not used by the rules".
- Nothing is added to `GameState` or its `snapshot()`. No random draw and no log line is added or moved.
- No file in `scripts/sim/` contains the word `TurnReport`, comments included (T19).

## Tests
In `tests/test_turn_facts.gd`, with `Game` and no scene, on the plain signal of the spec's "How to test". Name each after the test of the spec whose rules' half it covers:
- T1 to T4: `result`, `weapon`, `missed_weapon` and the exact figures before and after.
- T5: every row of R2 once, with its result id, and `missed_weapon` after a miss.
- T6: every field is equal for a spared threat and a spared harmless world, in both pairs.
- T7 and T8: `null` after the probe, and its cost in the facts of the turn that follows.
- T9: `broadcasting` is 2 and equals the count in the log line.
- T12: `null` in each situation that needs no screen, an ending brought by the action and one brought by the new turn included.
- Edge cases 1 and 3 of the spec.
- T18, without the screen: one seed played to its end by a fixed policy, once through `Game` and once by calling the rules and `Turn.after_action` directly. The snapshot, the log and `rng.state` are equal after every action.
- T19: `scripts/sim/` has no `TurnReport`.

If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- The report lists every place in `scripts/sim/` that returns `NEXT_TURN`, with the result id it sets. Each id of R2 is set somewhere and is tested.
- `tests/test_stage_5_replay.gd` and its recording are unchanged and pass.
- Both printed blocks of the balance check are the same as on the commit the order started from.
- The report names three small temporary changes that each make a test fail, and which test: `turn_facts` kept after a probe, `missed_weapon` read after the action, and the figures before taken at the press instead of at the start of the turn. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
