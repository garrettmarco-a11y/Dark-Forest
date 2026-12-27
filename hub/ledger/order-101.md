# Order 101: Music: the track list, the kept volume and the player, tested without sound

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/music.md (all of it)

## Goal
The code that decides which track plays, plays it, sets its loudness and remembers the volume exists under `scripts/audio/` and is tested without sound. No screen uses it yet: a later order adds the launch scene and the title screen that call it.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, `hub/specs/music.md` in full, `audio/music/tracks.json`, and `tests/run_tests.gd` for an example of a `Logger`.

## Scope
Only these files:
- `scripts/audio/track_list.gd`, `scripts/audio/music_settings.gd`, `scripts/audio/music_player.gd` (new)
- `scripts/sim/balance.gd`: three numbers added under "for the interface"
- `tests/test_balance.gd`: the same three numbers
- new test files whose names begin with `tests/test_music`
- the `.uid` files Godot makes for the new scripts

Change nothing under `audio/`, `scenes/`, `scripts/ui/` or `hub/`, and nothing in `project.godot`, `tests/helpers.gd` or `tests/run_tests.gd`. If the import changes a file under `audio/`, put it back. Do not make `scenes/app.tscn` or the title screen, and add no autoload.

## What to build
- **`TrackList`** (`RefCounted`, static functions): `read(path)` (R2) and `next_position(tracks, position)` (R3). The next track goes by the place in the list and never by the file name. No chance is used.
- **`MusicSettings`** (`RefCounted`, static functions): `read_volume(path)` (R8) and `write_volume(path, percent)` (R9). Writing keeps every other section and key.
- **`MusicPlayer`** (`Node`): `play_title()`, `play_gameplay()`, `set_volume(percent)`, `volume()`, `current_track()`, and for tests `track_list_path`, `settings_path`, `output_step`, `start_number()` and `track_ended(number)`. It makes one child `Output`, an `AudioStreamPlayer` on the `Master` bus. Follow the order of steps in R4, R5 and R7 exactly.
- **`balance.gd`:** `DEFAULT_MUSIC_VOLUME` 55, `MUSIC_VOLUME_MIN` 0, `MUSIC_VOLUME_MAX` 100. No other number changes. `TITLE_SCOPE_SECONDS` belongs to a later order.
- A missing or unreadable track or list is logged once per path with `push_warning`, in the words of R6, and the music is silent until the next call. No other file is tried.

**One passage of the spec is being corrected beside this order.** R10 speaks of the `MusicPlayer` inside `scenes/app.tscn`. That scene does not exist yet, so nothing here depends on it. It is enough that the paths and `output_step` can be set on a `MusicPlayer` before it enters the tree.

## Tests
Expected values are literals copied from the spec.
- Cover T1 to T23, with the setup, the broken lists L1 to L12 and the broken tracks described under "How to test".
- All files a test makes lie in `user://music_test/`, which is emptied before and after.
- Every test that puts a `MusicPlayer` in the tree sets `settings_path` first and replaces `output_step`, except T21, which plays a silent track at volume 0.
- T5 uses the real track list and the real tracks, with a replaced `output_step`.

## Done when
- Each of T1 to T23 has a test, and the report names it.
- No test plays sound that could be heard, waits for a track to end, or reads or writes `user://settings.cfg`. The report says how this was checked.
- `play()` and `stop()` are called in one place only, the default `output_step`.
- `git diff --stat` shows nothing under `audio/`.
- `test_balance.gd` lists the three new numbers, and every other number is as before.
- T8 and T9 fail when the check of the start number is taken out of `track_ended`, and T10 fails when the next track is looked up by name. Try each once, say so in the report, and undo it.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
