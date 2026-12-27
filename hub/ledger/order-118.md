# Order 118: Revise music.md: what happens when only Output is freed

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/music.md

## Goal
`hub/specs/music.md` says what happens when the `Output` child of a `MusicPlayer` is freed by itself while it holds a track. R5 covers only an `Output` that leaves the tree with its track still there. The gap was found in the review of order 113.

Read first: `hub/specs/music.md` in full, `hub/ledger/order-113.md`, `hub/ledger/order-114.md`, `scripts/audio/music_player.gd` and `tests/test_music_player.gd`.

## Scope
Only `hub/specs/music.md`. Change no rule about which track plays, the volume, the settings file or the log.

**Built beside this order:** a code order builds this behaviour in `scripts/audio/music_player.gd`. Write it as settled here, although the code in your copy does not do it yet. Do not touch code or tests.

## Settled
1. If `Output` itself is freed, by `free()` or `queue_free()`, while it is playing or holds a paused track, its leaving waits `RELEASE_WAIT_MSEC` (100 ms), as in line 1 of the table in R5.
2. **Why it needs a rule of its own:** when `Output` itself is freed, Godot stops its track before `tree_exiting` is sent. `Output.playing` and `Output.has_stream_playback()` are then already false, so asking them at that moment is not enough. When the player or the whole tree goes, `Output` leaves the tree first and they are still true. The planner measured this in Godot 4.8: without the wait 6 of 8 runs reported a leak, with it none of 8.
3. The player therefore keeps for itself whether `Output` holds a track. That becomes true when the default `output_step` has started a track and `Output` really holds it. It becomes false when the default `output_step` stops it, and when `Output` reports `finished`, before the next track is started.
4. All other cases stay: the rest of the time after a stop less than 100 ms ago, and no wait for anything else. That includes a track that ended by itself with nothing started after it.
5. Leaving still calls no replaced `output_step`, does not change `current_track()` or `start_number()`, writes no log line and starts no track.
6. Nothing in the game frees `Output` alone. A player whose `Output` was freed need not play again, and no new `Output` is made.

## What to change
- **R5, "Leaving the tree":** the table and the points below it, with the above. The point on **Paused** says that `has_stream_playback()` is true for a playing and a paused track; it must also say when that no longer helps.
- **R10, "How to test" and the Stage 4 table,** where they list the tests that start playback or the ways of leaving the tree: add the new tests.
- **Edge cases:** one for `Output` freed alone, at the end of the list.
- **Tests:** new rows from T30 on, without renumbering the present ones: `Output` freed while playing and while paused (at least 99 ms, `current_track()` is `a.tres`, `start_number()` is 1, no warning); and `Output` freed with nothing to wait for (never started; stopped longer ago; a replaced `output_step`), the fastest of three below 100 ms.
- **For a person to check:** the script's case for `Output.queue_free()` followed by `quit()` in the same frame. Say that the state is printed before the free, that it must show a playing track, and that `remove_child(Output)` without freeing it leaks the node itself and proves nothing.
- Look through the rest of the file for sentences that no longer hold because of this, and correct them.

## Done when
- Each of the six settled points is in the file, and points 1, 4 and 5 have a test row that a builder can carry out without asking.
- T1 to T29 keep their numbers and what they expect, and so do all rule numbers and edge case numbers.
- No sentence in the file says or implies that `has_stream_playback()` alone is enough in every case.
- The list of tests that start playback is the same in R10, "How to test" and the Stage 4 table.
- The report lists every passage and test number changed or added.
- The file does not contradict `hub/decisions.md` or `hub/roadmap.md`.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
