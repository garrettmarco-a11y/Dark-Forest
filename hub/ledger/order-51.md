# Order 51: The layout scene by itself shows no sample values

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R13, T39, T40; also R12 for what is hidden, and Sizes)

## Goal
`scenes/main_screen.tscn`, run or opened by itself, no longer looks like a game in progress. Every label that a redraw sets holds the neutral stand-in of R13, and no text in the scene has a digit in it. The connected screen, `scenes/play.tscn`, looks and plays exactly as before.

## Scope
Only `scenes/main_screen.tscn`, `scripts/ui/main_screen.gd` (comments only), `tests/test_main_screen_layout.gd`, `tests/test_play_screen.gd`, and `tests/test_status_view.gd` (only the comment in `test_t4_header_and_meters_on_turn_1` that says the stand-ins are those of turn 1). Other orders of this round change `tests/test_full_run.gd` and `tests/test_sources.gd`; do not touch them.

## What to build
- Give the 24 labels in the table of R13 exactly the stand-ins written there. "—" is U+2014 and "…" is U+2026. `QueueLabel` is `Queue: …`, because `Queue: —` is the real text of an empty queue.
- Write the line break in the four weapon details as `\n` in the scene file, as now; `test_scene_has_no_raw_line_breaks_in_texts` must still pass.
- The three bars stand at 0. `Readout`, `LogText`, `GameOverTitle` and `GameOverText` are empty.
- Headings, group titles, button labels, node names, sizes and what is hidden at the start stay as they are.

## Tests
- In `tests/test_main_screen_layout.gd`, change the expected stand-ins, the form of the weapon details and the bar values to R13. Every other check in the file stays.
- T39: load the layout scene without a game, add it to the tree, wait two frames, and walk every `Label`, `Button` and `RichTextLabel`, hidden ones included. Check each expectation in the row. Correct the note at the top of the file if it no longer holds.
- T40, in `tests/test_play_screen.gd`: load `scenes/play.tscn` with seed 1, press nothing, and check that each of the 24 labels, hidden ones included, has a text other than its stand-in.
- If a redraw leaves a stand-in in place, do not change the view. Put a comment that begins `SPEC GAP:` in place of the failing check, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- `git grep -nE '^text = .*[0-9]' -- scenes/main_screen.tscn` finds nothing.
- T39 and T40 exist under those numbers and pass. The report confirms that T39 fails if one label of the scene is set back to its old sample text.
- `godot --headless --quit-after 30` starts the game with no script error or warning, and so does `godot --headless --quit-after 30 res://scenes/main_screen.tscn`.
- The existing size tests of the connected screen (T3) pass unchanged.
- The diff of `scenes/main_screen.tscn` changes only `text` and bar `value` lines.
- No file outside the scope is changed.
