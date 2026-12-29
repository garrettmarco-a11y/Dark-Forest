# Order 155: Show known worlds on the play screen: the panel and the readout line of a returning world

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (Layout, Look, Sizes, R1, R4, R5, R10, R13, R18, R19, edge cases 38 to 44, "How to test"), with hub/specs/console_theme.md (R4, R6) and hub/specs/known_worlds.md (R13)

## Goal
The play screen lists every known world in a panel under the event log, and the readout of a returning world begins with a line that says which world it is. The player can see what became of the civilizations they left alone, and nothing on the screen tells a quiet threat from a quiet harmless world.

Read first: R4 and R19 of `main_screen.md`, its Layout, Look and Sizes sections, and "These change in Stage 6" in its "How to test"; R13 of `known_worlds.md`; `scripts/sim/known_worlds.gd`; `scripts/ui/readout_format.gd`, `signal_view.gd`, `status_view.gd`, `main_screen.gd` and `play_screen.gd`.

## Scope
- `scenes/main_screen.tscn`; `scenes/play.tscn` only if the new nodes make it necessary
- `scripts/ui/main_screen.gd`, `play_screen.gd`, `readout_format.gd`, `signal_view.gd`, `status_view.gd`; one new view script in `scripts/ui/` if that is cleaner, with its `.uid`
- Existing tests listed in `main_screen.md` under "These change in Stage 6": `tests/test_console_play_screen.gd`, `test_main_screen_layout.gd`, `test_play_screen.gd`, `test_status_view.gd`, `test_readout_format.gd`. Another existing test of the play screen only if the new nodes make it wrong, with the reason in the report.
- New test files whose names begin with `tests/test_main_known_worlds`, with their `.uid`

Other orders of this plan run at the same time. One changes the field manual: do not touch `scenes/field_manual.tscn`, `scripts/ui/field_manual.gd`, any `tests/test_field_manual*.gd` or `tests/test_console_title_and_manual.gd`. Two write tests of the rules: change nothing in `scripts/sim/` and no `tests/test_known_worlds*.gd`. Do not change `scripts/ui/console_palette.gd`, `scripts/ui/console_theme.gd`, `hub/` or `project.godot`. If the rules or the theme seem wrong, say so in the report.

## What to build
- **The panel.** `KnownWorldsPanel` with the heading `Known Worlds` and `KnownWorldsText`, below `LogPanel` in the right column. `KnownWorldsText` is a `RichTextLabel` with BBCode off, the variation `ConsoleText`, font size 12, and always 108 high. The log takes the rest of the column. The least width of 300 stays on `LogPanel`.
- **Its text** (R19): two lines for each entry of `KnownWorlds.panel_entries(state)`, in the order given, with exactly the words of the spec. With no entry it is `No known worlds.`. The stage shown is the one in the entry, which is that of the last return.
- **Its scrolling** (R19): the four rules, in their order. The text is set only if it differs.
- **The readout's first line** (R4) for a returning world, from `KnownWorlds.readout_values(state)`: `Known world: {designation} · first logged turn {n} · stage: {stage}`, with only the first label bold. It is shown exactly when that dictionary is not empty. The title and the rest of the readout do not change.
- **The scene by itself** holds no sample text in `KnownWorldsText` (R13).

The interface reads known worlds through `readout_values` and `panel_entries` only. It never reads `GameState.known_worlds`, a record, or a signal's `known_world`, and works out neither a stage nor a status. The costs and effectiveness on the buttons and the two log lines already come from the rules and need no new code; T93 to T95 check them.

## Tests
- T85 to T95 of `main_screen.md` under their numbers.
- T3, T39 and T76 of `main_screen.md`, and T16, T18 and T20 of `console_theme.md`, extended to the new nodes as the specs describe.
- The other existing tests in the table "These change in Stage 6", as it says. No other check is loosened or removed.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- T85 to T95 are in the test files under their numbers and pass.
- The least size of the screen is at most 1280x720 in the four cases of T87 with a list of 12 worlds, and the report gives the measured sizes.
- T88 passes: all texts of the screen, tooltips and accessible names included, are equal when a quiet threat and a quiet harmless world change places, and when the quiet threat grows.
- K53 in `tests/test_known_worlds_interface.gd` passes unchanged.
- The report names three small temporary changes that each make a test fail, and which test: the panel showing a stage for a quiet world, the readout line shown for a new signal, and the list not scrolling to a new world. None is committed.
- The report lists every existing test that was changed, with the reason.
- `godot --headless --quit-after 30` starts the game with no script error or warning.
- No file outside the scope is changed.
