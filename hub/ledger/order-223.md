# Order 223: Add the section on traces to the field manual

- Type: code
- Maker: builder-1

# Order: Add the section on traces to the field manual

- Type: code
- Spec: hub/specs/field_manual.md (R3, R7 `SourceSpy`, R7c, R8, "How to test")

## Goal
The field manual explains the traces that strikes leave, in the last section of its page, with both numbers read from `scripts/sim/balance.gd`. This is the last acceptance line of Stage 7b that needs code.

Everything the text tells of is merged: the trace rule and its constants (order 214), the map's shading and hover line (order 218), and the readout's sector line (order 219).

## What to build
- The five texts of R7c, letter for letter, in this order after `MapLimits`: `TracesHeading`, `TracesLeft`, `TracesCost`, `TracesNone`, `TracesSeen`. Nodes, looks and spacing are those of R8.
- The new words of `SourceSpy` in R7: `... adds no detection and leaves no trace in the sector. It cannot suppress a hive mind.`
- `SECTOR_TRACE_TURNS` and `SECTOR_TRACE_DETECTION` in `numbers()`, read from `Balance`. No number is typed in a text.
- The manual still knows nothing of the run. It does not name `SectorTraces`, `sector_traces` or `warm_sectors` (T18).

## Tests
- T30 to T34 of `field_manual.md`, which are new.
- T4, T5, T6, T7, T15, T16, T18, T22 and T26 as they read now.
- The existing tests listed under "With Stage 7b" in "Tests that exist already" of `field_manual.md`, in both of its tables, changed only as those tables say. T27, T28 and T29 stay as they are.
- The values of the two constants are already tested in `tests/test_balance.gd`. Do not change that file.

## Scope
- `scripts/ui/field_manual.gd`
- `scenes/field_manual.tscn`, only if the section cannot be built without it
- `tests/test_field_manual.gd`, `tests/test_field_manual_window.gd`, `tests/test_console_title_and_manual.gd`, and new test files whose names begin with `tests/test_field_manual`, with their `.uid` files

No other file. If a test outside this list fails because of the change, name it in the report and do not change it.

## Done when
- The tests above exist and pass, and the checks in the top-level README pass. Their output is in the report.
- `templates()` has 45 entries, `numbers()` has eleven keys, and the open manual has 58 labels.
- The report gives the height of `Page`, how far it scrolls and the height of the section on traces at 1280x720, 1920x1080 and 2560x1440, beside the figures of R8. If one differs, report it and do not change a text to make it fit.
- At 1280x720 the six trace shapes are whole in view when the manual opens, and the whole section on traces is in view after End.
- Nothing under `scripts/sim/` is changed, and `tests/test_play_replay.gd` passes unchanged.
- Both blocks of the balance check are printed and equal those printed at the commit this branch started from, digit for digit.
- Only files in scope are changed.
