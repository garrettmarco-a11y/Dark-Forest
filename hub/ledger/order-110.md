# Order 110: No leak reported when the game quits while music plays

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/music.md (R1, R5, R10). No rule of the music changes.

## Goal
Quitting while a track plays no longer makes Godot report "ObjectDB instances were leaked at exit" and "resources still in use at exit". This is a fault found in the review of order 105. It comes from `MusicPlayer` and was there before that order.

Read first: `hub/specs/music.md`, `scripts/audio/music_player.gd`, `tests/test_music_player.gd`, `tests/test_music_support.gd`.

## Scope
Only these files:
- `scripts/audio/music_player.gd`
- `tests/test_music_player.gd`, `tests/test_music_support.gd`

Change nothing else, and nothing under `audio/`. If the import changes a file there, put it back.

**Built beside this order:** two orders connect the field manual to the title screen and to the play screen. Do not touch `app.gd` or any screen.

## What is known
The planner tried this in a copy of the project, with Godot 4.8 on Windows, `--headless --audio-driver Dummy`. The test was a script that adds a bare `MusicPlayer`, calls `play_title()`, waits some frames and calls `quit()`.
- **The leak comes and goes.** With the code as it is, 3 of 8 runs reported it. `godot --headless --audio-driver Dummy --quit-after 200` on the whole game did not show it in several runs, though the verifier of order 105 saw it that way. One clean run proves nothing.
- **Stopping the output in `_exit_tree` alone is not enough:** 1 of 8 runs still reported it.
- **Stopping it in `_exit_tree` and then waiting with `OS.delay_msec(100)`:** 0 of 8.
- **Stopping it ten frames before `quit()`:** 0 of 8. This needs a change in `App` and does not cover `--quit-after`, so it is not the way to go here.

The likely cause, not confirmed, is that the audio thread still holds the playback when the engine shuts down.

## What to build
- When the `MusicPlayer` leaves the tree while its output is playing, the output is stopped and given a short moment to let go of the track. The third way above is the default. Use a better one if you find it and can show the same evidence.
- Keep the wait as short as is reliable, at most 100 ms, in a named constant with a comment that says why it is there.
- **No wait when nothing is playing**, so tests with a replaced `output_step` are not slowed down.
- `_play_on_output` stays the only place that calls `play()` or `stop()` (R5). Leaving the tree must not call a replaced `output_step`, change `current_track()` or start another track.

## Tests
- A player that leaves the tree while it is silent, or with a replaced `output_step`, records nothing new.
- A player with its own `output_step`, set up as in T21 (volume 0, a silent track), is not playing after it has left the tree, and the next track has not started.
- All present tests of the music pass unchanged.

## Done when
- A script outside the repository, as described above, is run at least 20 times before the change and 20 times after it, with different numbers of frames between 10 and 60. Runs may go side by side, about four at a time. The report gives the number of runs with a leak message in each group: at least one before, none after. If none shows before, run more until one does.
- `godot --headless --audio-driver Dummy --quit-after 200` is run 5 times after the change without a leak message.
- Every run that starts a `MusicPlayer` outside the test runner uses a settings file or a user folder of its own, never the player's `user://settings.cfg`.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
