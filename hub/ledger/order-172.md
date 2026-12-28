# Order 172: Make main_screen.md and turn_report.md agree on the turn report's timing and number format

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/main_screen.md, hub/specs/turn_report.md

## Goal
A builder can build the turn report to the letter of both specs without breaking either. Today two sentences of `main_screen.md` leave no room for a report that fades by itself and tells of the turn that has ended, and `turn_report.md` asks for a rounding that T103 of `main_screen.md` forbids in its file.

Read first: R2, R3, R17 and T103 of `main_screen.md`; R3 to R7 and "How to test" of `turn_report.md`.

## Scope
- `hub/specs/main_screen.md`
- `hub/specs/turn_report.md`

Three code orders are built from these and other specs at the same time. Change no rule, text, size, test number or expected value they use, above all R15, R17, R19, T94 and T99 to T102 of `main_screen.md`. This is a small correction and not a revision.

## What to change
1. **`main_screen.md` R2.3**, "nothing but the scope moves without a press": the exception is `TurnReport`, which fades by itself and asks for no redraw (`turn_report.md` R6).
2. **`main_screen.md` R2.5**, what the interface keeps between redraws, and "Nothing else on the screen comes from an earlier signal or run": the exception is `TurnReport`, which keeps its two texts and its time, and tells of the turn that has just ended (`turn_report.md` R1, R6, R7). It never outlives a New Game.
3. **`turn_report.md` R4**, the rounding of resources "by `"%.1f"`": the text of every number of the report comes from `NumberFormat.text` (`main_screen.md` R3), and `turn_report_format.gd` does not contain `%.1f`. Say exactly how the difference is worked out in whole tenths from the two numbers the player has seen, so that it always equals the difference of the two header texts, for values that end in a half tenth too. Say how the sign is added, given that `NumberFormat.text` writes a fall with an ordinary minus and the report uses U+2212. The figures in the examples and tests stay the same.
4. **Search both files** for any other sentence that contradicts these three, in the edge cases, tests and open questions too, and correct only those.
5. **Tests.** If a test of `turn_report.md` does not yet cover point 3, add a case to T8 or T10 with a setup and an expected text. T19 also searches `turn_report_format.gd` for `%.1f` and finds nothing.

## Done when
- R2.3 and R2.5 name `TurnReport` as the exception and refer to `turn_report.md`.
- `turn_report.md` no longer tells the builder to use `"%.1f"`, and names `NumberFormat.text` as the only source of a number's text.
- The way of working out the difference was tried in a throwaway script in Godot on at least 1,000 pairs of values, among them ones that end in a half tenth. Each result equalled the difference of the two header texts. The report says how it was done. No script is committed.
- The report lists every sentence that was changed, old and new, and says that no rule, size or expected value of another test changed.
- The checks of the top-level README pass, with their output in the report.
- Only the two files are changed.
