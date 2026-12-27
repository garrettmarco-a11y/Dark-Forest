# Music

Which track plays when, how loud it is, where the volume is kept, and what
happens when a file is missing.

Written from `hub/decisions.md` ("The title screen, the field manual and
music"), Stage 4 in `hub/roadmap.md`, and `reference/audio_manager.py`
(`GameAudio`). The decisions and the roadmap override the prototype.

Owned by other specs, and only referred to here:

- `title_screen.md`: the launch scene `scenes/app.tscn`, the volume slider, the credit on the screen, and the calls to `play_title()` and `play_gameplay()`.
- `field_manual.md`, `main_screen.md`: the manual, and the buttons of the game-over message.

Nothing under `audio/` is changed: not the tracks, their `.import` files,
`tracks.json` or `CREDITS.md`.

## What the player hears

| Moment | Music |
|---|---|
| The game is launched | The title track, from its beginning, at the volume of the last session (55 the first time) |
| The title track ends | The title track again |
| Begin Monitoring | The title track stops and the first gameplay track starts |
| A gameplay track ends | The next one in the list; after the last, the first |
| The field manual is opened or closed, on the title screen or in a run | No change |
| A run ends, by victory or defeat | No change: the gameplay tracks go on under the game-over message |
| New Game on the game-over message | No change: the present track goes on where it was |
| Main Menu on the game-over message | The gameplay track stops and the title track starts from its beginning |
| Begin Monitoring again | The first gameplay track from its beginning, not the one that was playing last |
| The volume slider is moved | The present track gets louder or softer at once and does not restart |
| The game is quit | The music stops. The game takes up to 0.1 seconds longer to close (R5) |

With the files in the repository a run plays:

1. `track_1_desolate_world.mp3`
2. `track_2_deep_space_barrier.mp3`
3. `track_3_crossed_stars.mp3`
4. `track_1_desolate_world.mp3` again, and so on.

There is no fade and no gap added between tracks. If a file is missing the game
is silent and otherwise the same; the player sees no message.

## Rules

### R1. The parts

All in `scripts/audio/`:

| File | Class | Holds |
|---|---|---|
| `track_list.gd` | `TrackList`, a `RefCounted` | Reading the track list (R2), and which track is next (R3) |
| `music_settings.gd` | `MusicSettings`, a `RefCounted` | Reading and writing the volume (R8, R9) |
| `music_player.gd` | `MusicPlayer`, a `Node` | Everything else |

The functions of the first two are static. They keep nothing between calls and
play nothing.

| Function | Returns |
|---|---|
| `TrackList.read(path: String) -> Dictionary` | `{"title": String, "gameplay": Array}`, or an empty dictionary if the list is unreadable (R2) |
| `TrackList.next_position(tracks: Array, position: int) -> int` | R3 |
| `MusicSettings.read_volume(path: String) -> int` | R8 |
| `MusicSettings.write_volume(path: String, percent: int) -> bool` | true if it was written (R9) |

`MusicPlayer` is not an autoload, and no scene file contains one. `App`, the root
of `scenes/app.tscn`, adds one to itself in its `_ready`: the one it was given in
`App.music`, or else one it makes (`title_screen.md` R1). It stays while the
screens change. `scenes/play.tscn` has none, so loaded by itself it is silent.

What the game uses:

| Method | Does |
|---|---|
| `play_title()`, `play_gameplay()` | R4 |
| `set_volume(percent: int)`, `volume() -> int` | R7 |
| `current_track() -> String` | The file name as it stands in the list, or `""` when silent. At volume 0 it still gives the name |

What is there for tests (R10): `track_list_path`, `settings_path`,
`output_step`, `start_number()`, `track_ended(number)`.

`MusicPlayer` makes one `AudioStreamPlayer` as its child, named `Output`, on the
`Master` bus. `play_title()` and `play_gameplay()` are called only after the
`MusicPlayer` is in the scene tree and ready. App may call them, and `volume()`,
in its `_ready` as soon as it has added the player: `add_child` runs the player's
`_ready` before it returns. This does not hold in `_enter_tree`, where the
player's `_ready` comes only later. Both were seen in a trial in Godot 4.8.
One test, T34, calls `play_gameplay()` on purpose while the player is outside the
tree, to make a start fail. The game never does.

### R2. The track list

`tracks.json` is an object with two keys:

```
{
  "title": "title_robotic_dreams.mp3",
  "gameplay": [
    "track_1_desolate_world.mp3",
    "track_2_deep_space_barrier.mp3",
    "track_3_crossed_stars.mp3"
  ]
}
```

- `title` is one file name; `gameplay` is a list of one or more, in playing order. The files are in the same folder as the list. Other keys are ignored.
- The list is **unreadable** if any of these is so:
  1. there is no such file, or it cannot be opened;
  2. it is not valid JSON (an empty file is not);
  3. the JSON is not an object;
  4. `title` or `gameplay` is missing;
  5. `title` is not a string, or is an empty string;
  6. `gameplay` is not a list, or is an empty list;
  7. an entry of `gameplay` is not a string, or is an empty string.
- It is good or unreadable as a whole. With a good `title` and a bad `gameplay`, the title track does not play either.
- Whether the named files exist is not checked here, but when each is to start (R5).
- It is read at each call of `play_title()` and `play_gameplay()`, and not when a track ends.

Read it with `FileAccess` and parse it with `JSON.new().parse(text)`.
`JSON.parse_string` writes an engine error of its own for bad JSON.

### R3. The next track

`next_position(tracks, position)` works on the place in the list, counted from
0, and not on the file name:

| Case | Result |
|---|---|
| The list is empty | -1 |
| `position` is from 0 to the last but one | `position + 1` |
| `position` is the last | 0 |
| `position` is -1 (nothing played yet) | 0 |
| `position` is below -1 or past the last | 0 |

- It uses no chance: no random function, no generator, none of the game's draws. It does not change the list it is given.
- A list of one track gives 0 each time, so that track repeats.
- A file may be in the list more than once. `[a, b, a, c]` plays a, b, a, c, a, b, … Looking the present track up by name would find the first `a` each time and never reach `c`; that is why the place is kept.

### R4. `play_title()` and `play_gameplay()`

Each does this, in this order, whatever is playing:

1. Read the track list (R2). If it is unreadable: log it (R6), fall silent (R5), stop here.
2. Take the playlist: for `play_title()` the title track alone, for `play_gameplay()` the `gameplay` list.
3. Start the track at position 0 (R5).

So each call starts from the beginning of the first track. Calling
`play_gameplay()` during the third track goes back to the first, and calling
`play_title()` during the title track restarts it. The caller sees to it that
New Game and the field manual make no call (`title_screen.md`).

### R5. Starting a track, its end, silence, and leaving the tree

**Starting** the track at a position:

1. The path is the list's folder joined with the file name.
2. The track is **unreadable** if any of these is so: `ResourceLoader.exists(path)` is false; `load(path)` gives null; what it gives is not an `AudioStream`; its `get_length()` is 0 or less. The last would otherwise end and restart without pause.
3. If it is unreadable: log it (R6) and fall silent. No other file is tried.
4. Otherwise keep the position, add 1 to the start number, make this the current track, and call `output_step` with the stream.

Do not look for the track with `FileAccess`: in an exported game only the
imported form of an mp3 is there.

**The end of a track.** At `Output`'s `finished` signal the player first notes
that `Output` holds no track any more ("Leaving the tree", below), and then calls
`track_ended(start_number())`. `track_ended(number)`:

1. does nothing if the music is silent;
2. does nothing if `number` is not the present start number: the report is about a track that has since been replaced;
3. otherwise starts the track at `next_position(playlist, position)`. For the title's playlist of one, that is the title track again.

The files are imported with `loop=false`, which may not be changed, and the code
does not set `loop` on the stream either: a looping stream never reports its
end. Stopping `Output`, or giving it another track, does not emit `finished`.

**Falling silent:** the current track becomes `""`, and `output_step` is called
with `null`, which stops what was playing. It stays so until the next
`play_title()` or `play_gameplay()`, which tries again from step 1 of R4. A file
that has been put right by then plays.

**`output_step`** is a `Callable` that takes one value, an `AudioStream` or
`null`. The default gives the stream to `Output` and plays it from the
beginning, or stops `Output` for `null`. Both times it notes whether `Output` now
holds a track ("Leaving the tree", below). The function behind the default is the
only place that calls `play()` or `stop()`, also when the player leaves the tree
(below). The current track and the start number are set before `output_step` is
called.

**Leaving the tree.** `Output` leaves the scene tree with its player, as on
quitting, or alone, when `Output` itself is freed by `free()` or `queue_free()`.
Each time the first line that fits applies:

| | `Output` | What happens |
|---|---|---|
| 1 | Is playing, or holds a paused track; or did so until it was itself freed | It is stopped, if Godot has not done that already, and leaving waits `RELEASE_WAIT_MSEC` (100 ms) |
| 2 | Was playing or held a paused track when the default `output_step` stopped it, less than `RELEASE_WAIT_MSEC` ago | Leaving waits only for what is left of that time |
| 3 | Anything else | No wait |

- Line 3 includes a player that never started a track, one that was only told to stop while nothing played, one whose `Output.stream_paused` was set with no track started, one stopped `RELEASE_WAIT_MSEC` ago or longer, one whose track ended by itself with nothing started after it, one whose last start failed because `Output` was outside the tree, and one with a replaced `output_step`, which plays nothing on `Output`. It is the same whether `Output` leaves with its player or is freed alone.
- The time in line 2 counts from the stop that ended the track. A further `null` while nothing plays does not start it again.
- **Paused:** `Output.playing` is false while a track is paused, so asking for `playing` is not enough. `Output.has_stream_playback()` is true for a playing and for a paused track, and false after a stop. Pausing the scene tree pauses `Output` too. Nothing in the game pauses the music today, and this adds no pause.
- **`Output` itself freed:** here `has_stream_playback()` no longer helps either. Godot then stops the track before it sends `tree_exiting`, so at that signal `playing` and `has_stream_playback()` are both already false. When the player or the whole tree goes, `Output` leaves the tree first, and `has_stream_playback()` is still true at the signal.
- **So the player keeps for itself whether `Output` holds a track,** and lines 1 and 2 go by that:
  - It is false at first.
  - It becomes true when the default `output_step` has started a track and `Output` really holds it: `has_stream_playback()` is true right after `play()`. It is not when `Output` is outside the tree, where `play()` fails.
  - It stays true while the track is paused.
  - It becomes false when the default `output_step` stops the track, and when `Output` reports `finished`, before the next track is started.
- The stop in line 1 calls the default's function directly, not `output_step`. Leaving calls no replaced `output_step`, does not change `current_track()` or `start_number()`, writes no log line and starts no track.
- Do this on `Output`'s signal `tree_exiting`, not in the `_exit_tree` of `MusicPlayer`: `Output` leaves before its parent, and has let go of its track by then. When `Output` alone is freed, the player does not leave the tree at all.
- Nothing in the game frees `Output` alone. A player whose `Output` was freed need not play again, and no new `Output` is made. Only `current_track()` and `start_number()` must still answer.
- The wait holds up the main thread (`OS.delay_msec`). No frame passes in it.

**Why:** the audio thread lets go of a stopped track only when it mixes next. If
the engine shuts down before that, Godot reports leaked objects and resources
still in use. With the Dummy audio driver a mix was measured every 92 to 94 ms.
With `Output` itself freed in the frame of the quit, 6 of 8 runs in Godot 4.8
reported a leak without the wait, and none of 8 with it.

### R6. What is logged

With `push_warning`, whose text begins exactly:

| When | Text |
|---|---|
| The track list is unreadable | `Music: cannot read <path>` |
| A track is unreadable | `Music: cannot play <path>` |
| The volume cannot be written | `Music: cannot save the volume to <path>` |

`<path>` is the full path, such as `res://audio/music/tracks.json`. A reason may
follow it.

Each path is logged once in the life of a `MusicPlayer`, however often it fails,
also if it worked in between. Godot may add error lines of its own when it loads
a damaged file; those are not counted. Nothing goes into the game's own log on
the screen.

### R7. The volume

- A whole number from 0 to 100. `set_volume` clamps: 130 becomes 100 and -1 becomes 0.
- The loudness is `Output.volume_db = linear_to_db(percent / 100.0)`. Mind the `100.0`: with `100` it is an integer division. This is the prototype's linear volume in decibels: 20 × log10(percent / 100).

| Percent | dB |
|---|---|
| 100 | 0 |
| 75 | -2.4988 |
| 55 | -5.1927 |
| 50 | -6.0206 |
| 25 | -12.0412 |
| 10 | -20 |
| 1 | -40 |
| 0 | `-INF` |

- **0 needs no special case.** `linear_to_db(0.0)` is `-INF`, Godot accepts it, and it is exactly silent. Do not put -80 in its place, which is only very soft.
- At 0 the track runs on, unheard. Turned up again, it is heard from where it has got to.

`set_volume(percent)`, in this order: clamp; if the result is the present volume,
stop here; keep it; set `Output.volume_db`; write it to the settings file (R9).
It never starts, stops or restarts a track, and works when the music is silent.

### R8. Reading the volume

The file is `user://settings.cfg`, a `ConfigFile`:

```
[music]

volume=55
```

It is read once, in `MusicPlayer._ready`, which then sets `Output.volume_db`.
`volume()` gives the value from then on.

| In the file | Volume |
|---|---|
| No file, or one that `ConfigFile.load` cannot read | `DEFAULT_MUSIC_VOLUME` |
| No section `music`, or no key `volume` in it | `DEFAULT_MUSIC_VOLUME` |
| A value that is not an int or a float: a string (also `"40"`), `true`, a list | `DEFAULT_MUSIC_VOLUME` |
| `nan` | `DEFAULT_MUSIC_VOLUME` |
| An int | Clamped to 0…100 |
| A float | Clamped to 0…100, then rounded with `roundi`: 40.6 is 41, `inf` is 100 |

Reading writes nothing, also when the value was clamped or replaced by the
default. `MusicPlayer` logs nothing about it. A file that cannot be read makes Godot print an
error of its own.

### R9. Writing the volume

At every change of the volume (R7), at once:

1. Load the file into a `ConfigFile`. If that fails, go on with a new, empty one; do not use what a failed load left behind.
2. Set `volume` in section `music` to the number, as an int.
3. Save.

So every other section and key is kept. Comments are not: `ConfigFile` drops
them. If the file was unreadable, it is replaced by one that holds the volume
only.

If saving fails, it is logged (R6) and nothing else changes: the new volume
stays in force for this session, and the next change tries again.

### R10. For tests

- `track_list_path`, by default `res://audio/music/tracks.json`. Its folder is where the tracks are looked for.
- `settings_path`, by default `user://settings.cfg`.
- `output_step`, see R5. Everything before it still happens when it is replaced, loading the stream included.
- `start_number() -> int`: how many times a readable track has been handed to `output_step`, replaced or not, 0 at first. It goes up by 1 each time, just before the call (R5), also if `Output` then cannot play the track (T34). It stays when the track or the track list is unreadable (T13 for a track).
- `track_ended(number)`, see R5.

The first three can be set on a `MusicPlayer` before it enters the tree. An
instantiated `scenes/app.tscn` has no player yet, so a test that uses it makes a
`MusicPlayer`, sets `track_list_path`, `settings_path` and `output_step` on it, and
gives it to `App.music` before App enters the tree (`title_screen.md` R1).

**Every test that puts a `MusicPlayer` or `scenes/app.tscn` in the tree sets
`settings_path` first**, so that none reads or writes the player's settings, and
replaces `output_step`. Only T21 and the tests of leaving the tree that need a
sounding player, T25 to T28 and T30 to T34, keep the player's own `output_step`.
They use volume 0, a silent track and a settings file of their own.

## Numbers

| Name | Value | Where |
|---|---|---|
| `DEFAULT_MUSIC_VOLUME` | 55 | `scripts/sim/balance.gd`, under "for the interface" |
| `MUSIC_VOLUME_MIN` | 0 | the same |
| `MUSIC_VOLUME_MAX` | 100 | the same |
| `TRACK_LIST_PATH` | `res://audio/music/tracks.json` | `music_player.gd` |
| `SETTINGS_PATH` | `user://settings.cfg` | `music_player.gd` |
| `RELEASE_WAIT_MSEC` | 100 | `music_player.gd` |
| `SECTION`, `KEY` | `music`, `volume` | `music_settings.gd` |

`tests/test_balance.gd` lists every number of `balance.gd`, so the three go there
too. T22 checks all of these except `RELEASE_WAIT_MSEC`, which T29 checks.

## Edge cases

1. **`play_gameplay()` twice in a row:** the first track starts twice, and the second start is from its beginning. An end report from the first start is ignored although the file is the same, because the start numbers differ.
2. **A call while the other kind plays:** the other track is replaced at once. The place in the gameplay list is not remembered.
3. **Volume 0 at launch:** the title track runs silently, `current_track()` names it, and tracks follow each other as usual.
4. **A late end report** from a track that has been replaced: ignored (R5).
5. **An end report while silent:** ignored.
6. **A track in the list twice, also twice in a row:** played at each of its places (R3).
7. **The second gameplay track is missing:** the first plays to its end, then silence for the rest of the run. New Game does not end the silence, since it makes no call. Main Menu brings the title track.
8. **The title track is missing:** a silent title screen. Begin Monitoring starts the gameplay tracks as usual.
9. **The list is unreadable when a track is playing:** the call that finds this stops the track. A list that breaks without a call is not noticed; the present playlist goes on.
10. **The first start with the slider set to 55:** no change, so no file is written. The next launch gives 55 all the same.
11. **Dragging the slider** writes the small file at each step.
12. **The settings file is deleted during play:** the next change makes a new one.
13. **Quitting while a track plays:** the track is stopped and the game closes 100 ms later (R5).
14. **Quitting while a track is paused,** by `Output.stream_paused` or because the scene tree is paused: the same, although `Output.playing` is false.
15. **Quitting just after the track was stopped,** as when a call finds the list unreadable: only the rest of the 100 ms is waited. After 60 ms that is 40.
16. **`Output` freed alone,** by `free()` or `queue_free()`, while it plays or holds a paused track: its leaving waits the full 100 ms, although `Output.playing` and `Output.has_stream_playback()` are already false when it leaves (R5). With no track, or one stopped before, it is as in the table in R5. The player stays in the tree, silent from then on. Nothing in the game does this.

## How to test

### Setup

All files are made in `user://music_test/`, which each test empties before and
after. Below, "a player" is a new `MusicPlayer` with `track_list_path` =
`user://music_test/tracks.json`, `settings_path` =
`user://music_test/settings.cfg`, and an `output_step` that only **records**: the
stream's `resource_path.get_file()`, or `-` for `null`. It is then added to the
tree's root, and freed at the end. "End" means
`track_ended(start_number())`.

- **Good tracks** `t.tres`, `a.tres`, `b.tres`, `c.tres`: an `AudioStreamWAV` with `format` `FORMAT_8_BITS`, `mix_rate` 8000 and `data` of 800 zero bytes (0.1 seconds of silence), saved with `ResourceSaver.save`.
- **The usual list:** `{"title":"t.tres","gameplay":["a.tres","b.tres","c.tres"]}`, written with `FileAccess`.
- **Broken tracks:**

| Name | How it is made | Why it is unreadable |
|---|---|---|
| `none.tres` | Not made. Use a name no test ever makes: Godot counts a file it still has in memory as existing | No file |
| `bad.tres` | The text `not a resource` | Does not load |
| `junk.mp3` | The text `junk` | Never imported |
| `gradient.tres` | A saved `Gradient` | Not an `AudioStream` |
| `zero.tres` | As a good track, with empty `data` | Length 0 |

- **Broken lists,** each the whole text of `tracks.json`:

| | Text | Rule |
|---|---|---|
| L1 | (no file) | R2.1 |
| L2 | (an empty file) | R2.2 |
| L3 | `{not json` | R2.2 |
| L4 | `["t.tres"]` | R2.3 |
| L5 | `{"gameplay":["a.tres"]}` | R2.4 |
| L6 | `{"title":"t.tres"}` | R2.4 |
| L7 | `{"title":5,"gameplay":["a.tres"]}` | R2.5 |
| L8 | `{"title":"","gameplay":["a.tres"]}` | R2.5 |
| L9 | `{"title":"t.tres","gameplay":"a.tres"}` | R2.6 |
| L10 | `{"title":"t.tres","gameplay":[]}` | R2.6 |
| L11 | `{"title":"t.tres","gameplay":["a.tres",5]}` | R2.7 |
| L12 | `{"title":"t.tres","gameplay":["a.tres",""]}` | R2.7 |

- **Counting warnings:** a `Logger` added with `OS.add_logger` for the length of the test, which keeps each `code` that begins with `Music: ` and has `error_type` `ERROR_TYPE_WARNING`. `tests/run_tests.gd` shows a `Logger`. Godot's own errors for `bad.tres` and a broken `settings.cfg` appear in the output and fail no test. Nor does its error `Playback can only happen when a node is inside the scene tree`, which T34 brings about once for each of its three players.

- **A sounding player** (T21, T25 to T28, T30 to T34): as "a player", but it keeps its own `output_step`, and `settings.cfg` holds `volume=0` in `[music]` before it is made. With the good tracks nothing is heard.
- **Leaving the tree** (T24 to T28, T34): `remove_child(player)` on the tree's root. The player is freed afterwards as usual. Only T34 first puts it back, with `add_child(player)` on the root.
- **Freeing `Output` alone** (T30 to T34): `free()` on the child `Output`, while its player stays in the tree. The player is freed afterwards as usual. `queue_free()` does the same at the end of the frame, too late to be timed within a test, so a person checks it (below). After the free a test touches `Output` no more, and asks the player only for `current_track()` and `start_number()`.
- **Timing** (T25 to T28, T30 to T34): `Time.get_ticks_msec()` before and after. A wait has a lower limit of 99 ms: `RELEASE_WAIT_MSEC`, less 1 for rounding. It has no upper limit, since a busy computer may take longer. "Fastest of three" means: do the whole case three times, each with a new player, and take the shortest time.
- These tests let no frame pass between starting the track and leaving the tree or freeing `Output`. The good tracks are only 0.1 seconds long and would end. A pause between two steps is `OS.delay_msec`.

Nothing here is up to chance, so no test needs a seed.

### Tests

| | Rule | Do | Expect |
|---|---|---|---|
| T1 | R2 | `TrackList.read("res://audio/music/tracks.json")` | Title `title_robotic_dreams.mp3`; gameplay `track_1_desolate_world.mp3`, `track_2_deep_space_barrier.mp3`, `track_3_crossed_stars.mp3`, in that order |
| T2 | R2 | `TrackList.read` on L1 to L12; then on the usual list with a key `"x": 1` added | An empty dictionary for all twelve; the last gives `t.tres` and a, b, c |
| T3 | R3 | `next_position` with a list of 3 at -1, 0, 1, 2, 3, -2; a list of 1 at 0; an empty list at 0 and -1 | 0, 1, 2, 0, 0, 0; 0; -1 and -1. The lists are unchanged |
| T4 | R3 | Read the code in `scripts/audio/`, without comments and strings | No random function, no `RandomNumberGenerator`, no `pick_random` or `shuffle` |
| T5 | R4, R5 | A player with the real track list: `play_title()`, end; `play_gameplay()`, end four times; `play_title()` | Recorded: title, title, track 1, track 2, track 3, track 1, track 2, title, by their full names. `start_number()` is 8. After each step `current_track()` is the name last recorded. No warning |
| T6 | R4 | The usual list: `play_gameplay()`, end, `play_gameplay()`, `play_gameplay()` | a, b, a, a |
| T7 | R4 | `play_gameplay()`, end, `play_title()`, end, `play_gameplay()` | a, b, t, t, a |
| T8 | R5 | `play_gameplay()`; note the start number; `play_title()`; `track_ended` with the noted number; then end | After the late report: a, t, and `current_track()` is `t.tres`. After the end: a, t, t |
| T9 | R5 | `play_gameplay()`; note the start number; `play_gameplay()`; `track_ended` with the noted number | a, a: the late report is ignored although the file is the same |
| T10 | R3, R5 | Gameplay `["a.tres","b.tres","a.tres","c.tres"]`: `play_gameplay()`, end 5 times. Then `["a.tres","a.tres","b.tres"]`: the same with 3 | a, b, a, c, a, b. Then a, a, b, a |
| T11 | R3, R5 | Gameplay `["a.tres"]`: `play_gameplay()`, end twice | a, a, a |
| T12 | R5 | `play_gameplay()`, then emit `finished` on the child `Output` by hand | a, b |
| T13 | R5, R6 | For each broken track X, a new player with the list `{"title":X,"gameplay":["a.tres",X,"b.tres"]}`: `play_title()`, `play_gameplay()`, end, end, `play_gameplay()`, `play_title()` | `-`, a, `-`, a, `-`: the second end is ignored and `b.tres` is never played. `current_track()` is `""` after each `-`. `start_number()` is 2. One warning, beginning `Music: cannot play user://music_test/X` |
| T14 | R2, R4, R6 | For each of L1 to L12, a new player with the usual list: `play_title()`; put the broken list in its place; `play_gameplay()`, `play_title()`, end; put the usual list back; `play_gameplay()` | t, `-`, `-`, a. `current_track()` is `""` while the list is broken. One warning, beginning `Music: cannot read user://music_test/tracks.json` |
| T15 | R7 | No settings file. `set_volume` with 100, 75, 50, 25, 10, 1, 0, 130, -1 | `volume()` is 100, 75, 50, 25, 10, 1, 0, 100, 0. `Output.volume_db` is as in R7, give or take 0.001, and `-INF` at 0. A new player with the same `settings_path`, made after each call, starts with the same volume and loudness |
| T16 | R7 | `play_gameplay()`, `set_volume(0)`, `set_volume(80)`; then on a player that is silent because of `none.tres`, `set_volume(30)` | Only a is recorded, and `current_track()` stays `a.tres`. The silent player's volume is 30 and it stays silent |
| T17 | R8 | A new player for each settings file: no file; an empty file; `[music]` with no `volume`; `[music]`, a new line and `volume=` followed by 30, 0, 100, 150, -5, 40.6, `inf`, `nan`, `"40"`, `true`, `abc` | `volume()` is 55, 55, 55; 30, 0, 100, 100, 0, 41, 100, 55, 55, 55, 55. `Output.volume_db` fits it. The file is the same as before, and still missing in the first case. No warning beginning `Music: ` |
| T18 | R9 | A settings file with `other=2` in `[music]` and `x=1` in `[video]`: a player, `set_volume(33)`. Then a file with the text `[music]`, new line, `volume=abc`: a new player, `set_volume(20)` | Read with a `ConfigFile`: volume 33, other 2, x 1. Then: volume 20, and it loads without error |
| T19 | R7, R9 | No settings file: `set_volume(55)`; then `set_volume(56)` | No file after the first; a file with 56 after the second |
| T20 | R6, R9 | `settings_path` = `user://music_test/no_such_folder/settings.cfg`: a player, `play_gameplay()`, `set_volume(10)`, `set_volume(11)` | `volume()` is 11, `Output.volume_db` is -19.1721 give or take 0.001, `current_track()` is `a.tres`. One warning, beginning `Music: cannot save the volume to ` and the path |
| T21 | R5, R7 | Settings file with `volume=0`; a player that keeps its own `output_step`; `play_title()`; then `output_step.call(null)` | `volume()` is 0. After `play_title()`: `Output.playing` is true, its stream's path ends in `t.tres`, `volume_db` is `-INF`, `current_track()` is `t.tres`. After the last: `Output.playing` is false. No sound: the volume is 0 and the track holds silence |
| T22 | Numbers, R10 | Read the constants, and the two paths of a `MusicPlayer` that is not put in the tree | As in "Numbers" |
| T23 | R4 | A game with a set seed; note `state.snapshot()` and `rng.state`; a player: `play_gameplay()`, end 3 times | Both unchanged |
| T24 | R5 | A player that records: `play_gameplay()`, leave the tree. Another that records and is never told to play: leave the tree | The first has recorded a and nothing more, `current_track()` is `a.tres` and `start_number()` is 1. The second has recorded nothing, `current_track()` is `""` and `start_number()` is 0. No warning |
| T25 | R5 | A sounding player: `play_gameplay()`; check that `Output.playing` is true; connect a function to `Output.tree_exiting` that notes `Output.playing` and `Output.has_stream_playback()`; leave the tree, timed | Noted: false and false, once. Connected last, the function runs after the player's own, so this shows the stop came before `Output` had left. Leaving took at least 99 ms. `Output.playing` is false, `current_track()` is `a.tres`, `start_number()` is 1. No warning |
| T26 | R5 | As T25, but after `play_gameplay()` pause the track and check that `Output.playing` is false and `Output.stream_paused` is true. Once with `Output.stream_paused = true`, once with `paused = true` on the `SceneTree`, which is set back to false right after leaving, also if the test fails | As T25, both times |
| T27 | R5 | Sounding players, each `play_gameplay()` and then: (a) `output_step.call(null)`; (b) `output_step.call(null)`, 60 ms pause; (c) as b, then `output_step.call(null)` again; (d) `Output.stream_paused = true`, `output_step.call(null)`. Then leave the tree. Take the time just before the first `output_step.call(null)`, just before leaving and just after it. b and c: three times each | From the first `output_step.call(null)` to the end of leaving: at least 99 ms, each time. In b and c leaving itself takes less than 100 ms in the fastest of three. `current_track()` is `a.tres` and `start_number()` is 1: `output_step` was called directly, and leaving changes neither. No warning |
| T28 | R5 | Leave the tree, timed, fastest of three, with: (a) a sounding player that never started a track; (b) one with only `output_step.call(null)`; (c) one with only `Output.stream_paused = true`; (d) one with `play_gameplay()`, `output_step.call(null)`, 150 ms pause; (e) a player that records, with `play_gameplay()` | Less than 100 ms for each of the five. `start_number()` is 0, 0, 0, 1, 1, and `current_track()` is `""` for the first three and `a.tres` for the last two. No warning |
| T29 | R5, Numbers | Read `MusicPlayer.RELEASE_WAIT_MSEC`. Read the code of `music_player.gd`, without comments and strings | 100. `play()` and `stop()` are called on `Output` in one function only, the one that is the default of `output_step` |
| T30 | R5 | A sounding player: `play_gameplay()`; (a) check that `Output.playing` is true; (b) `Output.stream_paused = true`, and check that `Output.playing` is false and `Output.has_stream_playback()` is true. Then free `Output` alone, timed. A new player for each | Freeing took at least 99 ms, both times. `current_track()` is `a.tres`, `start_number()` is 1. No warning |
| T31 | R5 | Free `Output` alone, timed, fastest of three, with: (a) a sounding player that never started a track; (b) one with `play_gameplay()`, `output_step.call(null)`, 150 ms pause; (c) a player that records, with `play_gameplay()` | Less than 100 ms for each of the three. `start_number()` is 0, 1, 1, and `current_track()` is `""`, `a.tres`, `a.tres`. The player in c has recorded a and nothing more. No warning |
| T32 | R5 | A track that ended by itself, with nothing after it. Gameplay `["a.tres","none.tres"]`, a sounding player: `play_gameplay()`; call `Output.stop()` and then emit `finished` on `Output`, both by hand, in place of the track's own end; free `Output` alone, timed. Fastest of three | Less than 100 ms. `current_track()` is `""`, `start_number()` is 1. One warning for each player, beginning `Music: cannot play user://music_test/none.tres` |
| T33 | R5 | A sounding player: `play_gameplay()`; take the time; `output_step.call(null)`, 60 ms pause; free `Output` alone, timed. Three times | From the time taken to the end of freeing: at least 99 ms, each time. Freeing itself takes less than 100 ms in the fastest of three. `current_track()` is `a.tres`, `start_number()` is 1. No warning |
| T34 | R5 | A start that failed. A sounding player: `play_gameplay()`, and check that `Output.playing` is true; leave the tree; `play_gameplay()` again while the player is outside, which R1 rules out for the game and is done here on purpose, and check that `Output.has_stream_playback()` is false; put the player back in the tree, and check that `Output.playing` and `Output.has_stream_playback()` are both false; free `Output` alone, timed. Only the freeing is timed: leaving the tree has its own wait of 100 ms. Fastest of three | Less than 100 ms. `current_track()` is `a.tres` and `start_number()` is 2, because both are set before `output_step` is called. No warning beginning `Music: `. Godot prints its own error `Playback can only happen when a node is inside the scene tree` once for each of the three players, which is expected and fails no test |

### Stage 4 acceptance

| Line in `hub/roadmap.md`, Stage 4 | Rules | Tests |
|---|---|---|
| The title track plays on the title screen and repeats | R4, R5 | T5, T7. That showing the screen makes the call: `title_screen.md` |
| Begin Monitoring starts the gameplay tracks in the order of `tracks.json`, each following the last and the list repeating | R3 to R5 | T1, T3, T5, T10, T11, T12. The call: `title_screen.md` |
| Returning to the title screen brings the title track back | R4 | T5, T7. The call: `title_screen.md` |
| New Game does not restart the music | R4: only a call restarts it | The absence of a call: `title_screen.md` |
| The slider sets the loudness at once | R7 | T15, T16. That the slider calls `set_volume`: `title_screen.md` |
| 0 is silent | R7 | T15, T21 |
| The value is kept in `user://settings.cfg` and read back at the next launch | R8, R9 | T15, T17, T18, T19, T22 |
| With no file it is `DEFAULT_MUSIC_VOLUME` (55) | R8 | T17, T22 |
| A missing or unreadable track or track list never stops the game: logged once, and silent | R2, R5, R6 | T2, T13, T14 |
| No test plays sound or waits for a track to end | R10 | All. Only T21, T25 to T28 and T30 to T34 start playback. They are silent, at volume 0 with a silent track, and wait for no track to end |
| The choice of the next track is a plain function that tests call | R3 | T3, T4 |
| Nothing under `audio/` is changed | - | The pull request's list of files |

### For a person to check: the leak message

The message that R5 prevents cannot be tested in the test runner: Godot writes it
only after the engine has shut down, when no test runs any more. T24 to T34 test
the stop and the wait instead. A person checks the message itself with a script
outside the repository:

1. The script extends `SceneTree`. In `_initialize` it makes a `MusicPlayer`, sets `settings_path` to a file of its own, never `user://settings.cfg`, and adds the player to the root.
2. It waits a frame (`await process_frame`) **before** it starts the track. The root is not in the tree until then, so nothing would play, and the run would be clean without proving anything.
3. It calls `play_title()` and waits some frames, a different number from run to run, between 10 and 60.
4. For the paused case it sets `Output.stream_paused = true`; for the just stopped case it calls `output_step.call(null)`; for the playing case and the case of `Output` freed alone it does neither.
5. It prints `Output.playing` and `Output.stream_paused`, and calls `quit()` in the same frame. For the case of `Output` freed alone it calls `Output.queue_free()` between the two: the state is printed before the free, since afterwards it shows nothing.

`remove_child(Output)` without freeing it is no substitute for `queue_free()`. It
leaks the node itself, with or without the wait, and proves nothing.

Run it several times for each case, since the message comes and goes and one clean
run proves nothing:

```
godot --headless --audio-driver Dummy --path <project> -s <path of the script>
```

A run counts only if it printed what its case needs: `true` and `false` when
playing, `false` and `true` when paused, `false` and `false` when just stopped, and
`true` and `false`, a playing track, before `Output` is freed alone.
No run may print "ObjectDB instances were leaked at exit" or "resources still in
use at exit".

### For a person to listen to

1. Does the title track start again by itself, and is the gap bearable?
2. Does each gameplay track follow the last? This takes a run longer than one track.
3. Is 55 a good loudness to start with? Is the lower half of the slider useful?
4. Is the change of track on Begin Monitoring too abrupt?
5. Is 0 fully silent, and does the slider work while dragged, without clicks?

## Differences from the prototype

From `GameAudio` in `reference/audio_manager.py`, unless another place is named.

1. **Gameplay tracks play in the order of the list.** The prototype picks each at random, the first included, but never the same one twice in a row (`_play_next_gameplay`). (`hub/decisions.md`: "the gameplay tracks in turn during a run"; `hub/roadmap.md`: "in the order of `audio/music/tracks.json`".)
2. **No other file is picked for a missing one.** The prototype looks for a file with `title`, `menu` or `start` in its name, uses every other audio file as gameplay music, leaves missing files out of the list (`_load_track_list`), and plays the title track in a run with no gameplay tracks (`play_gameplay`). (`hub/roadmap.md`: "it is logged once and the game is silent".)
3. **A list of the wrong shape is caught.** In the prototype JSON that is not an object, or a `gameplay` that is a number, raises an error nothing catches.
4. **The track list is read at each call,** not once at the start, so that a call after a failure can succeed.
5. **New Game does not restart the music.** The prototype's `start_new_game` in `reference/darkforest.py` calls `play_gameplay()` each time. (`hub/roadmap.md`, Stage 4.)
6. **The volume is remembered.** The prototype starts at 0.55 each time. (`hub/decisions.md`: "The volume is remembered".)
7. **The volume is a whole number from 0 to 100,** not a fraction from 0 to 1. The loudness is the same.
8. **An end report belongs to one start.** The prototype hears of the end in two ways and guards with a flag (`_advancing`).
9. **No `stop()`.** The prototype has one and never calls it.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **Should a missing gameplay track be skipped, and the next one played?** Default: no; silence until the next call, because the roadmap says so.
2. **Should a list with only one bad key still give the other kind of music?** Default: no; the list is good or unreadable as a whole. The owner's file is in the repository, so this can only come from a damaged copy.
3. **Should Begin Monitoring go on where the last run's music stopped?** Default: no; it starts with the first track. In short runs the first track is therefore heard most.
4. **Should the slider follow the ear, not the plain percentage?** Half the slider is only 6 dB softer. Default: no; the prototype's linear volume.
5. **Should the volume be written only when the slider is let go?** Default: no; at every change, so nothing is lost if the game is closed. The file is a few lines.
6. **Should an unreadable settings file be logged by the game?** Default: no; the volume is the default and Godot prints its own error.
7. **Should the change between the title and the run fade?** Default: no; the owner judges by playing.
