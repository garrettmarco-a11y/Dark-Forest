# Order 251: Add the text on destroying a harmless civilization to the field manual

- Type: code
- Maker: builder-1

# Order: Add the text on destroying a harmless civilization to the field manual

- Type: code
- Spec: hub/specs/field_manual.md (R3, R7d, R8, "How to test", "Tests that exist already")

## Goal
The field manual tells the player that destroying a harmless civilization can add a latent threat because the strike may be seen, that a strike on a suppressed target is not seen, and that it costs no Internal Stability.

The rule it tells of is merged (order 248, commit `5a0cd16`).

## What to build
- The text `ThreatsStrike` of R7d, letter for letter. It is the last text of the section on what marks a threat: after `ThreatsNoAction` and before `WorldsHeading`, both in `templates()` and among the children of `Page`. Node, look and spacing are those of R8.
- It has no number and no placeholder. `numbers()` keeps its eleven entries.
- No other text of the manual changes.
- The manual still knows nothing of the run or the rule. It does not name `STRIKE_HARMLESS_THREAT_CHANCE` (T18).

## Tests
- T43, T44 and T45 of `field_manual.md`, which are new.
- The existing tests listed under "Existing tests that change for Stage 8b" in `field_manual.md`, in both of its tables, changed only as those tables say: T4, T5, T7, T15, T18, T22 and T35 of the manual, the list `THREATS_KEYS`, and `test_t18_variations_and_sizes_of_the_manual` in `tests/test_console_title_and_manual.gd`. T36 and T42 follow through `THREATS_KEYS`.
- No other test is changed, weakened or removed.

## Scope
- `scripts/ui/field_manual.gd`
- `scenes/field_manual.tscn`, only if the text cannot be built without it
- `tests/test_field_manual.gd`, `tests/test_field_manual_threats.gd`, `tests/test_field_manual_window.gd`, `tests/test_console_title_and_manual.gd`, and new test files whose names begin with `tests/test_field_manual`, with their `.uid` files

No other file. If a test outside this list fails because of the change, name it in the report and do not change it. A tool order works on the replay files in `tests/` at the same time; leave those alone.

## Done when
- The tests above exist and pass, and the checks in the top-level README pass. Their output is in the report.
- `templates()` has 51 entries, `numbers()` has eleven keys, and the open manual has 64 labels.
- The report gives the height of `Page`, how far it scrolls and the height of the section on threats at 1280x720, 1920x1080 and 2560x1440, beside the figures of R8. If one differs, report it and do not change a text to make it fit.
- At 1280x720 the six trace shapes are whole in view when the manual opens, and each of the six nodes of the section on threats is whole in view at one stop at least on the way down with Page Down.
- Nothing under `scripts/sim/` is changed.
- All three blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
