# Order 237: Add the section on what marks a threat to the field manual

- Type: code
- Maker: builder-1

# Order: Add the section on what marks a threat to the field manual

- Type: code
- Spec: hub/specs/field_manual.md (R3, R7d, R8, "How to test", "Tests that exist already")

## Goal
The field manual tells in words which signs make a civilization more likely to be a threat, that no reading is certain by itself, that a probe or a spy can settle it, and when taking no action is safe.

The rule it tells of is merged (order 233, commit `5dbd87c`): the threat limit is 85, and taking no action on a harmless civilization makes no roll.

## What to build
- The five texts of R7d, letter for letter, in this order: `ThreatsHeading`, `ThreatsSigns`, `ThreatsHarmless`, `ThreatsCertain`, `ThreatsNoAction`. They stand after `SourcesNote` and before `WorldsHeading`, both in `templates()` and among the children of `Page`. Nodes, looks and spacing are those of R8.
- The section has no number and no placeholder. `numbers()` keeps its eleven entries.
- No other text of the manual changes.
- The manual still knows nothing of the run or the rule. It does not name `Signals`, `Archive`, `THREAT_SCORE_LIMIT` or `is_threat` (T18).

## Tests
- T35 to T42 of `field_manual.md`, which are new.
- The existing tests listed under "With Stage 8" in "Tests that exist already" of `field_manual.md`, in both of its tables, changed only as those tables say: T4, T5, T7, T15, T18 and T22 of the manual, and `test_t18_variations_and_sizes_of_the_manual` in `tests/test_console_title_and_manual.gd`.
- T26, T28, T30 and T32 stay as they are.

## Scope
- `scripts/ui/field_manual.gd`
- `scenes/field_manual.tscn`, only if the section cannot be built without it
- `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`, `tests/test_console_title_and_manual.gd`, and new test files whose names begin with `tests/test_field_manual`, with their `.uid` files

No other file. If a test outside this list fails because of the change, name it in the report and do not change it. A tool order works on the replay files in `tests/` at the same time; leave those alone.

## Done when
- The tests above exist and pass, and the checks in the top-level README pass. Their output is in the report.
- `templates()` has 50 entries, `numbers()` has eleven keys, and the open manual has 63 labels.
- The report gives the height of `Page`, how far it scrolls and the height of the section on threats at 1280x720, 1920x1080 and 2560x1440, beside the figures of R8. If one differs, report it and do not change a text to make it fit.
- At 1280x720 the six trace shapes are whole in view when the manual opens, and each of the five new nodes is whole in view at one stop at least on the way down with Page Down.
- Nothing under `scripts/sim/` is changed.
- Both blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
