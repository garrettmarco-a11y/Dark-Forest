# Order 114: Revise music.md: what happens when the player leaves the tree, and which tests start playback

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/music.md

## Goal
`hub/specs/music.md` says what the `MusicPlayer` does when it leaves the scene tree, and no longer says that only T21 starts playback. Both were found in the review of order 110.

Read first: `hub/specs/music.md` in full, `hub/ledger/order-110.md`, `scripts/audio/music_player.gd`, `tests/test_music_player.gd` and `tests/test_music_support.gd`.

## Scope
Only `hub/specs/music.md`. Change no rule about which track plays, the volume, the settings file or the log.

**Built beside this order:** a code order extends the wait in `scripts/audio/music_player.gd` to a paused and to a just stopped track. Write the behaviour as settled here, also where the code in your copy does not do it yet. Do not touch code or tests.

## Settled
When `Output` leaves the tree, as on quitting:
1. If it is playing, or holds a paused track, it is stopped, and leaving waits `RELEASE_WAIT_MSEC` (100 ms).
2. If the default `output_step` stopped a playing or paused track less than `RELEASE_WAIT_MSEC` ago, leaving waits only for what is left of that time.
3. Otherwise there is no wait. That includes a player that never started a track, one that was only told to stop while nothing played, one whose `stream_paused` is set with no track started, one stopped longer ago, and one with a replaced `output_step`.
4. Leaving calls no replaced `output_step`, does not change `current_track()` or `start_number()`, writes no log line and starts no track. The default step's function stays the only place that calls `play()` or `stop()`.
5. **Why:** the audio thread lets go of a stopped track only when it mixes next. If the engine shuts down before that, Godot reports leaked objects and resources still in use. With the Dummy audio driver a mix was measured every 92 to 94 ms.
6. `Output.playing` is false while it is paused, so asking for `playing` alone is not enough. Pausing the scene tree pauses `Output` too. Nothing in the game pauses the music today, and this adds no pause.

## What to change
- **R5:** a part on leaving the tree, with the above. Its sentence on `output_step` as the only place that calls `play()` or `stop()` must fit with it.
- **R10:** the closing sentence says which tests keep their own `output_step`: T21 and the tests of leaving the tree that need a sounding player. They use volume 0, a silent track and a settings file of their own.
- **Numbers:** `RELEASE_WAIT_MSEC`, 100, in `music_player.gd`.
- **Edge cases:** quitting while a track plays, while it is paused, and just after it was stopped.
- **Tests:** new rows after T23, without renumbering the present ones, for: a recording player and a silent one that leave the tree; a playing one; a paused one; a just stopped one; and the cases without a wait. A lower limit on the time is exact (100 ms, less 1 for rounding). For "no wait", the fastest of three tries takes less than 100 ms.
- **Say that the leak message itself cannot be tested in the test runner,** since it appears only after the engine has shut down, and how a person checks it: a script outside the repository, run several times with `--headless --audio-driver Dummy`, that waits a frame before it starts the track and prints `Output.playing` and `Output.stream_paused` before `quit()`.
- **The Stage 4 table:** the line "No test plays sound or waits for a track to end" names all the tests that start playback, and says that they are silent and wait for no track to end.
- Look through the rest of the file for other sentences that no longer hold because of this, and correct them.

## Done when
- No sentence in `hub/specs/music.md` says that only T21 keeps its own `output_step` or starts playback.
- Each of the six settled points is in the file, and each of points 1 to 4 has a test row that a builder can carry out without asking.
- T1 to T23 keep their numbers and what they expect.
- Every rule number and test number that the file or `hub/specs/title_screen.md` refers to in `music.md` still exists.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only `hub/specs/music.md`.
