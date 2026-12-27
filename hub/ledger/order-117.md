# Order 117: No leak reported when only the music's Output is freed just before the game quits

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/music.md (R1, R5, R10). What the player hears does not change. Another order of this plan writes the behaviour below into the spec; until it is merged, this order is the authority for it.

## Goal
Freeing the `Output` child of a `MusicPlayer` while it holds a track, just before `quit()`, no longer makes Godot report leaked objects or resources still in use. Orders 110 and 113 did this for a player that leaves the tree as a whole. This case was found in the review of order 113. Nothing in the game frees `Output` alone today.

Read first: `hub/specs/music.md` R5, R10, T21, T24 to T29 and "For a person to check: the leak message", `hub/ledger/order-113.md`, `scripts/audio/music_player.gd`, `tests/test_music_player.gd` and `tests/test_music_support.gd`.

## Scope
Only these files:
- `scripts/audio/music_player.gd`
- `tests/test_music_player.gd`, `tests/test_music_support.gd`

Change nothing else, and nothing under `audio/` or `hub/`. If the import changes a file under `audio/`, put it back.

**Built beside this order:** one order changes `action_view.gd`, `research_view.gd` and `play_screen.gd`, and another changes `hub/specs/music.md`. Do not touch any of them.

## What is known
The planner tried this in a copy of the project with Godot 4.8 on Windows, `--headless --audio-driver Dummy`, 8 runs for each case, with 15 to 50 frames before the end.

| Case, while the title track plays | Leaks now | Leaks with the trial fix |
|---|---|---|
| `Output.queue_free()`, then `quit()` in the same frame | 6 of 8 | 0 of 8 |
| `Output.queue_free()`, one frame, then `quit()` | 6 of 8 | 0 of 8 |
| `Output.free()`, then `quit()` | 8 of 8 | 0 of 8 |
| `Output.stream_paused = true`, `Output.queue_free()`, then `quit()` | not tried | 0 of 8 |
| `Output.queue_free()`, 40 frames, then `quit()` | 0 of 8 | not tried |
| the whole player `queue_free()`, then `quit()` | 0 of 8 | not tried |
| only `quit()` | 0 of 8 | 0 of 8 |

- **The cause:** when `Output` itself is freed, Godot stops its track before `tree_exiting` is sent. `_release_output` is called, but `has_stream_playback()` and `playing` are already false in it, so it does not wait. When the player or the whole tree goes, `Output` leaves the tree first and both are still true.
- **The trial fix:** the player notes for itself that `Output` holds a track. The note is set in `_play_on_output` after `play()`, to `Output.has_stream_playback()`, so that a start that failed is not noted. It is cleared when `_play_on_output` stops the track, and on `finished` before `track_ended` is called. If `_release_output` finds no playback but the note is set, the track was stopped just now: it sets `_stopped_at_msec` to the present time, clears the note, and the existing wait does the rest. All 877 present tests passed with it.
- **A trap for the script:** `remove_child(Output)` without freeing it leaks the node itself. That is the script's fault and not this one.

## What to build
If `Output` is freed by itself while it is playing or holds a paused track, by `free()` or `queue_free()`, its leaving waits `RELEASE_WAIT_MSEC` (100), as when it is stopped on leaving. The trial fix is the default. Use a better one if you can show the same evidence.

The other cases of R5 stay as they are: the rest of the time after a stop shortly before, and no wait for anything else. That includes a track that ended by itself with nothing started after it. As before, `_play_on_output` is the only place that calls `play()` or `stop()`; leaving calls no replaced `output_step`, does not change `current_track()` or `start_number()`, writes no log line and starts no track.

A player whose `Output` has been freed need not play again. Do not make a new `Output`.

## Tests
Sounding players are set up as in T21: volume 0, a silent track, their own settings file.
- **Freed while playing, and freed while paused:** `play_gameplay()`, then `free()` on `Output`, timed with `Time.get_ticks_msec()`: at least 99 ms. `current_track()` is `a.tres` and `start_number()` is 1. No warning. The player can be taken out of the tree and freed afterwards without an error.
- **No wait when `Output` is freed,** fastest of three below 100 ms: a player that never started a track; one that was stopped more than 100 ms ago; one with a replaced `output_step` that was told to play.
- **The end of a track clears the note:** find a way that does not wait for a track to end, such as sending `finished` by hand with the player set so that nothing follows, and say in the report what it shows. If it cannot be shown without waiting, say so.
- **Two cases of the spec that have no test yet:** T26 with `paused = true` on the `SceneTree`, set back to false right after leaving, also if the test fails; and T27 d, a track that is paused and then stopped by `output_step.call(null)`.
- All present tests of the music pass unchanged.

## Done when
- A script outside the repository, made as `music.md` describes, is run for the first four cases of the table at least 10 times before the change and 10 times after it, with different numbers of frames between 10 and 60. Runs may go side by side, about four at a time. The report gives the number of runs with a leak message for each case: at least one before in each, none after. A run counts only if it printed that the track was playing, or paused, before the free.
- The same script is run 5 times each after the change for: only `quit()`; paused, then `quit()`; `output_step.call(null)`, then `quit()`. No leak message.
- `godot --headless --audio-driver Dummy --quit-after 200` is run 5 times after the change without a leak message.
- Every run that starts a `MusicPlayer` outside the test runner uses a settings file or a user folder of its own, never the player's `user://settings.cfg`. Test runs that go side by side need a user folder each, because the tests of the music share `user://music_test`.
- The new test of a freed playing `Output` fails without the change. Try it once and give the message in the report.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
