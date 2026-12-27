# Order 113: No leak reported when the game quits just after the music was stopped or paused

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/music.md (R1, R5, R10). What the player hears does not change. Another order of this plan writes the behaviour below into the spec; until it is merged, this order is the authority for it.

## Goal
Quitting while the music is paused, or within 100 ms of its being stopped, no longer makes Godot report leaked objects or resources still in use. Order 110 did this for a track that is playing. This is the rest, found in its review.

Read first: `hub/specs/music.md` R5 and R10, `hub/ledger/order-110.md`, `scripts/audio/music_player.gd`, `tests/test_music_player.gd`, `tests/test_music_support.gd` and `tests/test_music_tracks.gd`.

## Scope
Only these files:
- `scripts/audio/music_player.gd`
- `tests/test_music_player.gd`, `tests/test_music_support.gd`

Change nothing else, and nothing under `audio/` or `hub/`. If the import changes a file under `audio/`, put it back.

**Built beside this order:** one order changes `analyzer_view.gd` and `play_screen.gd`, and another changes `hub/specs/music.md`. Do not touch either.

## What is known
The planner tried this in a copy of the project with Godot 4.8 on Windows, `--headless --audio-driver Dummy`, 8 runs for each case, with 10 to 60 frames before `quit()`. The script waited one frame, added a bare `MusicPlayer` and called `play_title()`.

| Case at the quit | Leaks now | Leaks with the trial fix |
|---|---|---|
| `output_step.call(null)` in the frame of `quit()` | 8 of 8 | 0 of 8 |
| `Output.stream_paused = true` in the frame of `quit()` | 8 of 8 | 0 of 8 |
| `Output.stream_paused = true` 40 frames before `quit()` | 8 of 8 | 0 of 8 |
| `SceneTree.paused = true` in the frame of `quit()` | 8 of 8 | 0 of 8 |
| still playing | 0 of 8 | 0 of 8 |

- `Output.playing` is false while it is paused, which is why `_release_output` returns too early now. Pausing the tree sets `Output.stream_paused` too.
- **The trial fix:** `_play_on_output(null)` noted `Time.get_ticks_msec()` before it stopped an output that was playing or paused. `_release_output` stopped an output that was playing or paused, then waited for what was left of the 100 ms since the noted time.
- **A trap:** a track started before the tree is ready does not play. `play_title()` called straight from `_initialize` gives the error "Playback can only happen when a node is inside the scene tree", and such a run shows no leak and proves nothing. Print `Output.playing` and `Output.stream_paused` before `quit()` in every run.

## What to build
When `Output` leaves the tree:
1. If it is playing, or holds a paused track, it is stopped, and leaving waits `RELEASE_WAIT_MSEC` (100).
2. If the default `output_step` stopped a playing or paused track less than `RELEASE_WAIT_MSEC` ago, leaving waits only for what is left of that time.
3. Otherwise there is no wait. That includes a player that never started a track, one that was only told to stop while nothing played, one whose `stream_paused` is set with no track started, one stopped longer ago, and one with a replaced `output_step`.

As before: `_play_on_output` stays the only place that calls `play()` or `stop()`. Leaving the tree calls no replaced `output_step`, does not change `current_track()` or `start_number()`, and starts no track. Add no pause to the game. The wait stays at 100 ms at most, and the comment on the constant says what it now covers.

## Tests
Sounding players are set up as in T21: volume 0, a silent track, their own settings file.
- A player whose output is paused is no longer paused with a track or playing when it has left the tree; `current_track()` and `start_number()` are unchanged.
- For a playing, a paused and a just stopped player, the time from the stop or the leaving to the end of the leaving is at least 100 ms, measured with `Time.get_ticks_msec()` (allow 1 ms for rounding).
- For each case of point 3, leaving takes less than 100 ms. Take the fastest of three tries, so that a busy machine does not fail it. For "stopped longer ago" one wait of a little over 100 ms in the test is allowed.
- All present tests of the music pass unchanged.

## Done when
- A script outside the repository, as described above, is run for each of the five cases of the table at least 10 times before the change and 10 times after it, with different numbers of frames between 10 and 60. Runs may go side by side, about four at a time. The report gives the number of runs with a leak message for each case, before and after: after the change none, and before it at least one in each of the first four.
- `godot --headless --audio-driver Dummy --quit-after 200` is run 5 times after the change without a leak message.
- Every run that starts a `MusicPlayer` outside the test runner uses a settings file or a user folder of its own, never the player's `user://settings.cfg`.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
