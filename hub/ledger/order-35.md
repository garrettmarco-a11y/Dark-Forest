# Order 35: Full runs with no scene, and the 200-game balance check

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R9, R10, "Numbers of the balance check", T33, T35, T36), hub/specs/main_screen.md (T38)

## Goal
Tests play complete runs from the first signal to an ending with no scene loaded, show that a seed fixes a run, and record how 200 games with the fixed policy end, so that the owner can see the balance.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `tests/test_full_run.gd`
- `tests/test_sources.gd`

Change no file in `scripts/`. Use the merged classes in `scripts/sim/` directly: the action functions and `Turn.after_action`. Other orders are being built side by side and create `scripts/sim/game.gd`, files in `scripts/ui/` and other files in `tests/`. Do not create, change or refer to those by name; this order must pass its checks without them and also after they are merged.

## What to build
**`test_full_run.gd`**
- The policy of R10, exactly as written, as one function that takes a state and a generator, makes one action and starts the next turn if the outcome asks for it. It rolls nothing itself and reads only what R10 names. Costs come from `WeaponMath`.
- `BALANCE_GAMES`, `BALANCE_FIRST_SEED` and `BALANCE_TURN_LIMIT` are constants of this test, not of `balance.gd`.
- T35: the full run with seed 1, with every expectation of its row, `current_scene` being null included.
- T33: two runs with seed 42, one of them read several times between actions, with equal snapshots and equal `rng.state` after every action to the end; and seeds 1 to 10 do not all give the same final log.
- T36: the balance check. It prints the block of R10 in that format. **It asserts only that every game ends**: a game past the turn limit, or one whose chosen action is refused, fails the test with its seed named. No count, share or average is asserted.

**`test_sources.gd`**, which reads the `.gd` files that are in the folders when it runs:
- No file in `scripts/ui/` calls any of the random functions listed in main_screen.md T38.
- No file in `scripts/sim/` mentions `scripts/ui`.
- No file in `scripts/sim/` calls a global random function, `randomize`, `pick_random` or `shuffle`, sets a generator's seed, or makes a `RandomNumberGenerator`. Calls on the injected generator, such as `rng.randf()`, are allowed. Comments are ignored.
- The checks are functions that take a text, and a test shows for each of them that it finds a violation in a made-up text.

## If a merged rule contradicts its spec
Do not change it here. Leave the failing check out of the run, put a comment that begins `SPEC GAP:` in its place with the spec and test number, and name it in the report.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- The report includes the printed balance block. Its seven counts add up to 200, `not ended` is 0, and running the tests again prints the same block.
- The report compares the block with the orientation figures at the end of R10 and says whether anything looks far off. This is a remark for the owner, not a check.
- The report says how long the balance check took.
- No file outside the scope is changed.
