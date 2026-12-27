# Order 120: Tests: Output freed after a start that failed, and Output freed 60 ms after a stop

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/music.md (R5, T33). No rule and no game code changes. Another order of this plan adds the first test below to the spec as T34; until it is merged, this order is the authority for it.

## Goal
Two behaviours of `MusicPlayer` that are right today each have a test that fails if they break. Both gaps were found in the review of order 117.

Read first: `hub/specs/music.md` R5, R10, "How to test" and T30 to T33, `hub/ledger/order-117.md`, `scripts/audio/music_player.gd`, `tests/test_music_player.gd` and `tests/test_music_support.gd`.

## Scope
Only `tests/test_music_player.gd`, and `tests/test_music_support.gd` if a shared helper is needed.

Do not change `scripts/`, and nothing under `audio/` or `hub/`. If the import changes a file under `audio/`, put it back.

**Built beside this order:** one order changes `hub/specs/music.md`. Do not touch it.

## Tests
Both use sounding players: volume 0, silent tracks, their own settings file, as the present tests of a freed `Output` do. Use the helpers `with_files`, `new_sounding_player`, `leave_tree`, `free_output` and `_check_first_gameplay_track` where they fit.

1. **T34, a start that failed is not waited for (R5).** Three times, each with a new player:
   - `play_gameplay()`, and check that `Output.playing` is true;
   - take the player out of the tree;
   - `play_gameplay()` again while it is outside, and check that `Output.has_stream_playback()` is false;
   - put the player back in the tree, and check that `Output.playing` and `Output.has_stream_playback()` are both false;
   - free `Output` alone, timed.

   Expect the fastest of the three below `NO_WAIT_MSEC`. `current_track()` is `a.tres` and `start_number()` is 2, because the number is counted before `output_step` is called. No warning beginning `Music: `. Godot prints its own error, `Playback can only happen when a node is inside the scene tree`, once for each of the three. It is expected and fails no test; say so in a comment.
2. **T33, the rest of the time after a stop (R5).** As the spec's row says. Three times, each with a new player: `play_gameplay()`, and check that `Output.playing` is true; take the time; `output_step.call(null)`; a pause of 60 ms with `OS.delay_msec`; free `Output` alone, timed. From the time taken to the end of freeing: at least `FULL_WAIT_MSEC`, each time. Freeing itself: below 100 ms in the fastest of three. `current_track()` is `a.tres`, `start_number()` is 1, no warning.

Name the T-number in the comment above each test, as the file does elsewhere.

## What is known
The planner tried both tests in a copy of the project (Godot 4.8 on Windows, `--headless --audio-driver Dummy`). They passed on the present code: freeing took 0 ms in T34 and 40 to 41 ms in T33. All 886 tests passed.

| Change made on purpose in `music_player.gd` | What failed |
|---|---|
| In `_play_on_output`, `_holds_track = _output.has_stream_playback()` becomes `= true` | Only T34: 101 ms |
| In `_play_on_output`, `_holds_track = false` is taken out of the branch for `null` | T33: freeing took 101 ms. Three present tests too |
| In `_play_on_output`, `_stopped_at_msec` is not set in the branch for `null` | T33: freed 60 ms after the stop. Four present tests too |

## Done when
- Both tests exist and pass, and the report names them.
- Each of the three changes in the table is made once and undone. The report gives the failure messages: T34 fails with the first, T33 with the second and again with the third.
- The music tests pass in three complete runs of the test runner, so that the timing is not a matter of luck. Runs that go side by side need a user folder each, because these tests share `user://music_test`.
- No test plays sound that could be heard, waits for a track to end, or reads or writes `user://settings.cfg`.
- All present tests pass unchanged.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
