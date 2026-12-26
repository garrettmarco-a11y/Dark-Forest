# Order 15: Test runner: catch script errors, allow waiting tests, shared helpers

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md ("How to test", Headless); hub/specs/archive.md, weapons.md, internal_security.md and reconnaissance.md ("Fixing the rolls")

## Goal
The headless test runner can be trusted and can test a scene. At present a test method that stops on a script error is reported as `pass`: Godot returns the default `""` from a function typed `-> String` when it aborts. All rule tests of Stage 1 will rely on this runner, so it is fixed first.

## Scope
Change only files in `tests/`:
- change `tests/run_tests.gd`
- create `tests/helpers.gd`
- create `tests/test_helpers.gd`
- fixtures for checking the runner itself, if needed, in `tests/fixtures/`

Commit the `.uid` files Godot makes for new scripts. Other orders are being built side by side and add `tests/test_balance.gd`, `test_game_state.gd`, `test_ids.gd`, `test_signal_data.gd` and `test_main_screen_layout.gd`; do not create files with those names. Leave `tests/test_counter.gd` as it is. Do not touch `.github/`, `scripts/` or `scenes/`.

## What to build

**`run_tests.gd`**
1. A test method during which a script error happens fails, with a message that says so and gives the error's text, file and line. One way that was tried in Godot 4.8 and works: a `Logger` subclass added with `OS.add_logger`, counting errors whose type is `ERROR_TYPE_SCRIPT` in `_log_error`, compared before and after each method. The logger may be called from other threads, so guard its data with a `Mutex`.
2. Other kinds of error (`push_error`, engine errors, warnings) do not fail a test.
3. `await process_frame` comes first in `_initialize`, and each test method is awaited, so a test may add a scene to the root and wait for frames (main_screen.md, "What the runner needs").
4. A script that fails to load still counts as a failure, and the run goes on to the next file.
5. An optional user argument picks the folder to run, for example `godot --headless -s tests/run_tests.gd -- --dir=res://tests/fixtures`. Without it the runner uses `res://tests` and does not look into subfolders. This lets the runner be checked against tests that are meant to fail.
6. Everything else stays: the command in the README, the `pass`/`FAIL` lines, the final `{n} passed, {n} failed` line, and exit code 1 when anything fails or no test is found.

**`helpers.gd`** (`extends RefCounted`, static functions, no reference to anything in `scripts/`)
- `seed_for(draws: Array) -> int`: the first seed whose first draws, made in order, all fit. Each entry describes one draw: `{"randf": [low, high]}` fits when low <= draw < high; `{"randi": [from, to], "in": [low, high]}` calls `randi_range(from, to)` and fits when the result is from low to high, both included; `{"weighted": weights, "is": index}` calls `rand_weighted`. It returns -1 if no seed below 100,000 fits.
- `rng_for(draws: Array) -> RandomNumberGenerator`: a fresh generator with that seed, with none of the draws used up. If there is no such seed it returns null.
- `press(button: BaseButton) -> String`: returns a message, and does not emit, if the button is null, not `is_visible_in_tree()`, or disabled; otherwise emits `pressed` and returns `""`.
- `share_ok(count: int, total: int, target: float, tolerance := 0.015) -> bool`, for the statistical tests of the specs.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass on the repository, `test_counter.gd` included, with exit code 0. The output is in the report.
- Running the runner on the fixtures folder shows, with exit code 1: a method that calls a function on null is reported FAIL with the error's text; one that makes the same error after `await`ing a frame is reported FAIL; a method that returns a message is reported FAIL; a method that awaits a frame and returns `""` passes; a method that only calls `push_error` passes; a method that runs after a crashing one passes. The report includes this output.
- The fixtures are not run by the ordinary command, and `godot --headless --import` reports no error because of them.
- `tests/test_helpers.gd` checks: each kind of draw in `seed_for`, a mix of three draws made in order, the -1 for a window that cannot be met, that `rng_for` gives the wanted draws from its first call, and `press` on an enabled, a disabled, a hidden and a null button, using buttons in the scene tree.
- A test adds a `Control` with a child to the root, waits two frames, finds that `_ready` ran and that a container laid out its child, and frees it.
- No file outside `tests/` is changed.
