# Order 28: New Game, the turn in order, and the Hunter's arrival and countdown

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R1, R3, R4, R7 to R9, Edge cases, How to test), hub/specs/hunters.md (R1 to R7, R13), hub/specs/anomalies.md (R2, R11)

## Goal
The rules can start a run and take it from one turn to the next in the exact order of the spec, with anomalies, Hunters, income, research, the stability step and the ending check in their places. The Hunter's steps are in this order because the turn cannot be tested without them.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/hunters.gd`
- `scripts/sim/turn.gd`
- `tests/test_hunters.gd`
- `tests/test_turn.gd`

Use the merged classes in `scripts/sim/` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create `scripts/sim/strikes.gd`, `scripts/sim/reconnaissance.gd` and files in `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in classes that extend `RefCounted`. The `GameState` and the generator are passed in as arguments. No rule seeds the generator, calls `randomize()`, makes a generator of its own or uses a global random function.
- Ids come from `Ids` and numbers from `Balance`. Each step calls the class that owns its rule: `Anomalies`, `Signals`, `Research`, `InternalSecurity`, `Endings`. No rule is written a second time.
- Log lines go through `state.add_log`, plain and word for word. Detection rises go through `state.raise_detection`.
- No timers, no scene, no waiting: everything has happened when the call returns.

## What to build
`hunters.gd` (`class_name Hunters`), each step callable alone:
- `continue_tracking(state)`: puts the active Hunter on the scope and lowers its countdown by `Balance.HUNTER_COUNTDOWN_STEP` (step 3 of the turn).
- `run_out_of_time(state)`: hunters.md R7. The message, detection 100, `hunter_active` false. The Hunter stays on the scope.
- `maybe_arrive(state, rng)`: hunters.md R3. No roll if a Hunter is active or detection is below `Balance.HUNTER_SPAWN_THRESHOLD`. The estimate is not made again, and a waiting anomaly stays waiting (R4).

`turn.gd` (`class_name Turn`):
- `start(state, rng)`: the twelve steps of turn_and_endings.md R4, in order, with exactly the rolls of its table. It does nothing at all if the game is over.
  - Step 2 sets `state.active_event` to null and both `recon_states` to `UNUSED`.
  - Step 4 stores the result of `Signals.estimate` in `state.current_estimate`.
  - A pending failed-strike choice is not cleared by a turn.
- `new_game(state, rng)`: R3. `state.reset()`, then `start`. It does not touch the generator's seed.
- `after_action(state, outcome, rng)`: starts the next turn if the outcome of an action is `Ids.NEXT_TURN`, and does nothing for any other outcome. A later order uses it for every action.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_turn.gd` covers turn_and_endings.md T1 to T12, T19 (**Resources Exhausted**, with a comment that the state is set directly because ordinary play cannot reach it), T22, T23, T29, T31 and T34. T3's "actions are accepted again" uses actions that are already merged.
- A test starts a turn after each of the six endings, set with `Endings.finish`, and finds `state.snapshot()` and `rng.state` unchanged.
- A test replays by hand on a second generator every roll in the table of R4 for: an ordinary signal, each anomaly, a Hunter arriving on an ordinary turn, and a Hunter already active, and finds the same final `rng.state`.
- Two states with generators seeded alike give equal snapshots over 20 turns of taking no action; seeds 1 to 10 do not all give the same log.
- `tests/test_hunters.gd` covers hunters.md T1 to T10 and T13 to T20, T12 as far as the turn, countdown, anomaly and estimate, and T30 to T32 and T38. **A Hunter not dealt with in time ends the game** (T15) has its own test, and T14 checks the whole countdown from 10 to the end. Parts that need a strike or reconnaissance are left out and named in the report.
- The turn tests also cover: anomalies.md T1 to T4, T6, T20, T21, T30, T39 and T42, and T28 in play (**destroying a tomb world always moves the game on**, with a comment that it fails on the prototype); internal_security.md T24, T28, T29, T36 and T37; research_and_upgrades.md T5, T6 and T14; signals.md T20; archive.md T18.
- No text collected in these tests contains `<` or `[`.
- The report names the tests of these specs that are left for later orders.
- No file outside the scope is changed.
