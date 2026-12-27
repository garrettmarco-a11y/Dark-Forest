# Order 112: The analyzer's buttons ask whether they are visible, and the play screen's workaround goes

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R2 point 3, R15, R18). No rule changes.

## Goal
`AnalyzerView` itself ignores a `pressed` signal from a button that is not visible in the tree, as R18 asks of each handler. `_block_analyzer_buttons` in `play_screen.gd` is then not needed and is removed. The player sees no difference. This is a fault found in the review of order 109.

Read first: `hub/specs/main_screen.md` R2, R15 and R18 with T65, `scripts/ui/analyzer_view.gd`, `scripts/ui/play_screen.gd`, `tests/test_play_screen_manual.gd` and `tests/test_analyzer_on_screen.gd`.

## Scope
Only these files:
- `scripts/ui/analyzer_view.gd`
- `scripts/ui/play_screen.gd`
- `tests/test_play_screen_manual.gd`, `tests/test_analyzer_on_screen.gd`: only if a test has to be added or changed

Change nothing else, and nothing under `audio/` or `hub/`. If the import changes a file under `audio/`, put it back.

**Built beside this order:** one order changes `scripts/audio/music_player.gd` and its tests, and another changes `hub/specs/music.md`. Do not touch either.

## What to build
- `AnalyzerView._press` calls its action only if the button is not disabled and `is_visible_in_tree()`, as `PlayScreen._press` already does. Its comment says so.
- `_block_analyzer_buttons` and both calls to it are removed from `play_screen.gd`, with the comment above it. No `set_block_signals` is left in `scripts/`.
- The check in `_act` stays: `ActionView` and `ResearchView` still ask only for `disabled`, and `_act` is what stops them behind the manual. Correct its comment if it no longer fits, since it speaks of all the views.
- Do not change `ActionView` or `ResearchView`.

## Tests
- T65 (`test_t65_no_button_works_behind_the_manual`) already covers this and passes unchanged. It sends `pressed` from `OpenAnalyzer` and `CloseAnalyzer` behind the open manual, and presses them again after closing.
- All present tests of the analyzer pass. If one sends `pressed` from a hidden button and relied on it working, change only that and give the reason in the report.

## Done when
- `_block_analyzer_buttons` and `set_block_signals` appear nowhere in `scripts/` or `tests/`.
- T65 fails when the new visibility check is taken out of `AnalyzerView._press`. Try it once, say so in the report with the failure message, and undo it.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
