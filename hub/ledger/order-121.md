# Order 121: Revise music.md: a test for Output freed after a start that failed

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/music.md

## Goal
The tests of `hub/specs/music.md` cover a start that failed. R5 already says that the player notes a track only when `Output` really holds it, and not when `Output` is outside the tree, where `play()` fails. No test row shows it. The gap was found in the review of order 117.

Read first: `hub/specs/music.md` in full, `hub/ledger/order-117.md`, `hub/ledger/order-118.md`, `scripts/audio/music_player.gd` and `tests/test_music_player.gd`.

## Scope
Only `hub/specs/music.md`. No rule changes: the game already behaves as R5 says.

**Built beside this order:** a code order adds this test, and the missing test for T33, to `tests/test_music_player.gd`. Do not touch code or tests.

## Settled: the new row T34, rule R5
- **Do:** a sounding player: `play_gameplay()`, and check that `Output.playing` is true; take the player out of the tree; `play_gameplay()` again while it is outside, and check that `Output.has_stream_playback()` is false; put the player back in the tree, and check that `Output.playing` and `Output.has_stream_playback()` are both false; free `Output` alone, timed. Fastest of three, each with a new player.
- **Expect:** less than 100 ms. `current_track()` is `a.tres` and `start_number()` is 2, because both are set before `output_step` is called (R5). No warning beginning `Music: `.
- **Godot's own error:** `Playback can only happen when a node is inside the scene tree` is printed once for each of the three. It is expected and fails no test.
- The planner tried this in Godot 4.8: freeing took 0 ms, and 101 ms when the player noted the track without asking `has_stream_playback()`.

## What to change
- **Tests:** add T34 after T33.
- **R1** says that `play_title()` and `play_gameplay()` are called only when the player is in the tree. That stays true of the game. Say, there or in the row, that T34 breaks this on purpose to make a start fail.
- **R5, line 3 of the table** ("Anything else", no wait): its list of cases gains a player whose last start failed because `Output` was outside the tree.
- **Every list or range of test numbers that T34 belongs to:** in R10, in "How to test" (a sounding player, leaving the tree, freeing `Output` alone, timing), in the Stage 4 table, and in "For a person to check" ("T24 to T33"). Search the file for `T33` and check each place.
- **"How to test", where it names Godot's own errors** that appear in the output and fail no test: add this one.

## Done when
- T34 is in the file, and a builder can carry it out without asking.
- T1 to T33 keep their numbers and what they expect, and so do all rule numbers and edge case numbers.
- The list of tests that start playback is the same in R10, "How to test" and the Stage 4 table, and includes T34.
- No rule about which track plays, the volume, the settings file, the log or the wait has changed.
- The report lists every passage changed or added.
- The file does not contradict `hub/decisions.md` or `hub/roadmap.md`.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
