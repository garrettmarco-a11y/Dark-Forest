# Order 116: The action and research buttons ask whether they are visible, and the check in _act goes

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R2 point 3, R18). No rule changes.

## Goal
`ActionView` and `ResearchView` themselves ignore a `pressed` signal from a button that is not visible in the tree, as R18 asks of each handler. The check of `content.visible` in `PlayScreen._act` is then not needed and is removed. The player sees no difference. This is a fault found in the review of order 112.

Read first: `hub/specs/main_screen.md` R2 and R18 with T65, `hub/ledger/order-112.md`, `scripts/ui/action_view.gd`, `scripts/ui/research_view.gd`, `scripts/ui/analyzer_view.gd` (it already does this), `scripts/ui/play_screen.gd`, `tests/test_play_screen_manual.gd`, `tests/test_action_view.gd` and `tests/test_research_view.gd`.

## Scope
Only these files:
- `scripts/ui/action_view.gd`, `scripts/ui/research_view.gd`, `scripts/ui/play_screen.gd`
- `tests/test_action_view.gd`, `tests/test_research_view.gd`
- `tests/test_play_screen_manual.gd`: only if a test has to be added or changed

Change nothing else, and nothing under `audio/` or `hub/`. If the import changes a file under `audio/`, put it back.

**Built beside this order:** one order changes `scripts/audio/music_player.gd` and its tests, and another changes `hub/specs/music.md`. Do not touch either.

## What is known
The planner tried this change in a copy of the project: all 877 present tests passed without a change, and the first game still started. With the new check taken out of one view, T65 failed: after `DoNothing` for `ActionView`, after `QUANTUM_SPY_LOGISTICS` for `ResearchView`.

## What to build
- `ActionView._press` calls its action only if the button is not disabled and `is_visible_in_tree()`. This covers the five actions and the choice buttons, which all go through it.
- `ResearchView._press` does the same for the button of its upgrade.
- The comments in both say that the signal can also be sent by code on a button that is disabled or hidden.
- In `play_screen.gd` the check of `content.visible` in `_act` goes, with its comment. `_act` then calls the action and redraws, nothing more. `_ready` goes on starting the first game through `_act`.
- `PlayScreen._press` and `AnalyzerView._press` stay as they are.

## Tests
- T65 (`test_t65_no_button_works_behind_the_manual`) covers the open manual and passes unchanged.
- In `test_action_view.gd` and `test_research_view.gd` add a test each: with enabled buttons, hide a parent of the panel, send `pressed` by code from every button, and expect no call. Show it again, press one, and expect exactly one call. For the actions do this in the ordinary mode, after a failed strike and with an anomaly, so that the choice buttons are covered.
- All present tests pass. If one sends `pressed` from a hidden button and relied on it working, change only that and give the reason in the report.

## Done when
- `_act` in `play_screen.gd` no longer asks for `content.visible`.
- Every handler of a button in `Content` asks for both `disabled` and `is_visible_in_tree()`. The report lists the handlers.
- T65 fails when the new check is taken out of `ActionView._press`, and again when it is taken out of `ResearchView._press`. The new test of that view fails too. Try each once, say so in the report with the failure messages, and undo it.
- `scenes/play.tscn` loaded by itself still starts a run.
- Both balance blocks are printed and unchanged. Fixed: 5 Mission Complete, 195 Detected, average 22.5 turns, lowest 1, highest 41. Sensible: 77 Mission Complete, 123 Detected, average 35.6 turns, lowest 1, highest 79.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
