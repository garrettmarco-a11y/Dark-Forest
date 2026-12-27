# Order 123: Revise music.md: when start_number() goes up

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/music.md

## Goal
R10 of `hub/specs/music.md` says the same about `start_number()` as R5, T13, T34 and the game. This fault was found in the review of order 121.

Read first: `hub/specs/music.md` R1, R5, R10, T13 and T34, `hub/ledger/order-121.md`, and `_start_track` in `scripts/audio/music_player.gd`.

## Scope
Only `hub/specs/music.md`. No behaviour changes: the game is right and the sentence is wrong. Do not touch code or tests.

## What is wrong
The bullet in R10 reads: "`start_number() -> int`: how many tracks have been started, 0 at first. It goes up at each successful start and stays when a start fails."

R5 adds 1 to the start number after the track was found readable and before `output_step` is called. So there are two kinds of failure:

| What fails | `start_number()` | Shown by |
|---|---|---|
| The track or the track list is unreadable | Stays | T13 for a track |
| The track is readable, but `Output` cannot play it, as when it is outside the tree | Goes up by 1 | T34: it is 2 |

## What to change
- **The bullet in R10,** both sentences. Default wording: "`start_number() -> int`: how many times a readable track has been handed to `output_step`, 0 at first. It goes up by 1 each time, also if `Output` then cannot play the track (T34), and stays when the track or the list is unreadable." It also holds for a replaced `output_step`.
- **The rest of the file:** search for `start_number`, `start number`, `successful` and `start fail`, and read each place against the table above. Correct only a sentence that contradicts it. The planner found no other in `music.md`, and no other spec names `start_number()`.

## Done when
- The bullet in R10 states both cases of the table and agrees with R5, T13 and T34.
- No sentence in the file says that the number stays whenever a start fails.
- T1 to T34 keep their numbers and what they expect, and so do all rule numbers and edge case numbers.
- No rule about which track plays, the volume, the settings file, the log or the wait on leaving has changed.
- The report lists every passage changed, and the places looked at that needed no change.
- The file does not contradict `hub/decisions.md` or `hub/roadmap.md`.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only `hub/specs/music.md`. If the import changes a file under `audio/`, put it back.
