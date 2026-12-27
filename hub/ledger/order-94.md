# Order 94: Write music.md: which track plays when, the volume and where it is kept

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/music.md

## Goal
`hub/specs/music.md` exists and says exactly which track plays when, how the volume works and is remembered, and what happens when a file is missing, so that a builder can write it and test it without sound.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, `audio/music/tracks.json`, `audio/music/CREDITS.md`, one of the `.import` files beside the tracks, `reference/audio_manager.py`, and `scripts/sim/balance.gd` for how constants are kept.

## Scope
Only `hub/specs/music.md` (new). Other orders of this plan write `title_screen.md` and `field_manual.md` and revise `scope.md` and `main_screen.md` at the same time. Rely on the settled list below, not on those files.

## Settled for this order
- **Where the code goes:** `scripts/audio/`. The choice of tracks and the settings file are plain `RefCounted` code. One node, `class_name MusicPlayer`, does the playing. It is not an autoload: the launch scene `scenes/app.tscn` (owned by `title_screen.md`) holds one, and it stays while the screens change.
- **What `MusicPlayer` offers:** `play_title()`, `play_gameplay()`, `set_volume(percent: int)`, `volume() -> int`, `current_track() -> String` (the file name, or empty when silent).
- **`play_title()`** starts the title track from its beginning. When it ends it is started again. The import files have `loop=false` and may not be changed, so repeating is done in code.
- **`play_gameplay()`** starts the first track of `gameplay` in `audio/music/tracks.json`. Each following track is the next in the list, and after the last comes the first. This differs from the prototype, which picks at random. A list of one track repeats it.
- **The next track is a plain function** of the list and the present track. It uses no chance and none of the game's random draws.
- **Who calls them:** the title screen being shown calls `play_title()`; Begin Monitoring calls `play_gameplay()`; New Game from the game-over message calls neither, so the music goes on; opening or closing the field manual calls neither. The calls themselves are in `title_screen.md`.
- **Volume:** a whole number from 0 to 100, clamped. It takes effect at once. 0 is silent. Between them loudness follows the prototype's linear volume (percent divided by 100, turned into decibels for Godot). State the exact conversion and how 0 is handled.
- **`DEFAULT_MUSIC_VOLUME`** is 55 and lives in `scripts/sim/balance.gd` with the other interface numbers.
- **Kept in `user://settings.cfg`,** a `ConfigFile`, section `music`, key `volume`. It is read once at launch and written at every change. Writing keeps any other section or key in the file. With no file, an unreadable file, or a value that is not a number, the volume is the default. A number outside 0 to 100 is clamped. A failed write is logged once and changes nothing else.
- **A missing or unreadable track, or track list, never stops the game.** It is logged once per file and the music is silent until the next `play_title()` or `play_gameplay()`. No other file is picked in its place, unlike in the prototype. Whether to skip to the next track instead is an open question, with silence as the default because the roadmap says so.
- **For tests:** the folder or path of the track list and the path of the settings file can be set, so no test touches the player's real settings. The step that starts playback can be replaced, and the end of a track can be reported by a call. No test plays sound or waits for a track to end.
- Nothing under `audio/` is changed.

## What the spec covers
- What the player hears, from launch through a run, an ending, New Game, and the return to the title.
- The rules above in full, with the shape of `tracks.json` and what counts as unreadable: no file, not JSON, not an object, a missing key, a wrong type, an empty list.
- Edge cases, at least: `play_gameplay()` twice in a row; a call while the other kind of track plays; volume 0 at launch (the track still runs, silently); a late end-of-track report from a track that has since been replaced; a track in the list twice, which must not trap the order in a loop.
- Numbers, with the name of each constant.
- Numbered tests, each with exact expected results. Say how to produce each broken file in a temporary place under `user://`.
- Differences from the prototype, citing `reference/audio_manager.py` and `hub/decisions.md`.
- Open questions, each with its default.

## Done when
- Every music and volume line of the Stage 4 acceptance list is covered by a rule and a numbered test. A table maps each line to its tests. Lines about which screen makes the call may point to `title_screen.md`.
- The order of the gameplay tracks is given by example with the three real file names, wrap-around included.
- Every failure named above has a stated result and a test.
- No test needs sound, a real wait, or the player's own `user://settings.cfg`.
- The spec does not contradict `hub/decisions.md`, `hub/roadmap.md` or the settled list.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
