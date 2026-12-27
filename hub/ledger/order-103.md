# Order 103: Bring music.md, title_screen.md and field_manual.md into line with one another

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/music.md, hub/specs/title_screen.md, hub/specs/field_manual.md

## Goal
Three small faults found in the reviews of orders 95 and 98 are corrected, so that the coming code orders for the title screen and the field manual find no contradiction.

Read first: `hub/decisions.md` ("The title screen, the field manual and music"), Stage 4 in `hub/roadmap.md`, `music.md` R1 and R10, `title_screen.md` in full, `field_manual.md` R2 and edge case 9, and `main_screen.md` R18 and edge case 31.

## Scope
Only `hub/specs/music.md`, `hub/specs/title_screen.md` and `hub/specs/field_manual.md`. `main_screen.md` is right as it is and does not change. Other orders of this plan build the music and change the main screen's code at the same time, so no rule may change here, only the passages below.

## What to correct
1. **`music.md` R10: how a test hands over the music player.** It says that the paths can be set on the `MusicPlayer` "inside an instantiated `scenes/app.tscn`" before it enters the tree. By `title_screen.md` R1 there is none inside at that point: App makes it on entering the tree, unless it was given one.
   - Settled: a test makes a `MusicPlayer`, sets `track_list_path`, `settings_path` and `output_step` on it, and gives it to `App.music` before App enters the tree.
   - Reword R10 so. It must still say that no test reads or writes the player's settings.
   - Bring R1 into line where it says that `scenes/app.tscn` holds one, and that App may call `play_title()` from its `_ready` because a child's `_ready` runs first. App adds the player in its own `_ready`, and `add_child` runs the player's `_ready` before it returns. Try this once in Godot 4.8 and say so in the report. Do not commit the trial.
2. **`title_screen.md`, open question 7: what waits for the manual.** It lets the title screen be built before `scenes/field_manual.tscn` exists and lists the tests that then wait. The list is not complete.
   - Until the manual exists, the name `FieldManual` in T6 waits too, and the rule in R5 that all three buttons are always enabled does not hold for `FieldManualButton`, which is shown and disabled.
   - Go through T1 to T25 once more and add every other test, or part of one, that needs the manual or the enabled button. Look at T15 (does Tab stop at a disabled button in Godot 4.8?), T16, T20 and T25. For each, say what is expected in the meantime.
   - Add a short pointer to open question 7 in R5. The final rules stay as they are.
3. **`field_manual.md`, edge case 9: a double click on `Close`.** It says that the second click could open the manual again over the play screen and that this is harmless. `main_screen.md` R18 now drops that second click, so the manual stays closed.
   - Say so and point to R18. Keep one sentence on what would happen without that rule, because `main_screen.md`, edge case 31, refers to it.
   - What it says about the title screen stays, if it is still true.

Keep all numbers of rules, tests, edge cases and questions.

## Done when
- `git grep -n "inside an instantiated" -- hub/specs/music.md` finds nothing, and R10 names `App.music`.
- `music.md` R1 and R10 and `title_screen.md` R1 describe the same way of making and handing over the player.
- Open question 7 of `title_screen.md` names T6 and the rule of R5, and gives the interim result for every test that waits. The report has one line for each of T1 to T25: waits, waits in part, or does not wait.
- `field_manual.md`, edge case 9, agrees with `main_screen.md` R18 and edge case 31.
- No rule, text shown to the player, number or expected final result of a test has changed; `git diff` shows it.
- The files do not contradict `hub/decisions.md` or `hub/roadmap.md`.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
