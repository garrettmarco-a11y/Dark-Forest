# Order 32: The game object: every action of a run, with the next turn

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R3, R5, R7, R9, How to test), hub/specs/main_screen.md (R1, "What the screen calls")

## Goal
One plain object holds a run and its generator, and offers every action the player has. Each action is carried out by the merged rules, and the next turn is started when the outcome asks for it. The main screen will call this object in a later order.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/game.gd`
- `tests/test_game.gd`

Use the merged classes in `scripts/sim/` and `tests/helpers.gd` without changing them. Other orders are being built side by side: they create files in `scripts/ui/` and other files in `tests/`, and one of them may correct a defect in the merged rule files. Do not create, change or refer to their new files.

## What to build
`game.gd` (`class_name Game`, `extends RefCounted`):
- It is made with a `RandomNumberGenerator`, as in `Game.new(rng)`, and holds it as `rng`. It holds a `GameState` as `state`. Making it starts no run: the turn is 0.
- It never seeds or randomizes the generator, makes one of its own, or touches the scene tree.
- `new_game()` calls `Turn.new_game` on the same state object and generator.
- One method for each action:
  - `take_no_action()`
  - `use_weapon(weapon)`: the two weapons of `Reconnaissance.WEAPONS` go to `Reconnaissance.use`, every other id to `Strikes.strike`
  - `choose_after_failure(choice)`
  - `choose_anomaly(choice)`
  - `queue_research(upgrade)` and `buy_upgrade(upgrade)`
  - `upgrade_scramblers()`, `establish_secret_police()`, `deploy_retrieval_team()`, `build_decoy()` and `emergency_teleport()`
- Each action calls the merged rule once, hands the outcome to `Turn.after_action`, and returns that outcome, an id from `Ids.OUTCOMES`.
- It holds no rule, condition, number or text of its own. Refusals are decided and logged by the merged rules. The merged refusal queries stay where they are and are not wrapped.

## If a merged rule contradicts its spec
Do not change it here. Leave the failing check out of the run, put a comment that begins `SPEC GAP:` in its place with the spec and test number, and name it in the report.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_game.gd` covers these tests of turn_and_endings.md, all through `Game`:
  - T13: every row of the R5 table except New Game. The outcome is checked, and the turn number rises by 1 or not at all, as the table says. A strike is tested as a hit and as a miss, and the emergency collapse as unaffordable, as a hit and as a miss.
  - T15: detection 100 and the actions that do not end the turn.
  - T27: nothing changes after an ending, for each of the six endings and every action. The endings may be set with `Endings.finish`. A comment says that this fails on the prototype's behaviour.
  - T28: an anomaly's choice after an ending.
  - T30: before the first New Game.
- T1 is checked through `Game` for seeds 1 to 50: turn 1, resources 857.0, RP 5.5, UP 38.0 and a signal on the scope.
- A test calls `new_game()` twice on one `Game` and finds that the generator was not seeded again and that `state` is still the same object.
- A test plays the same list of at least 15 mixed actions on a `Game`, and on a second state by calling the merged static functions and `Turn.after_action` directly, both seeded 42. It finds equal snapshots and equal `rng.state` after every action.
- An unknown weapon, choice or upgrade id is refused without an error and changes nothing.
- No file outside the scope is changed.
