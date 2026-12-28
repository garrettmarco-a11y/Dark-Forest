# Order 174: Keep the scope's size, show one line for each known world, and move the defense facts to their buttons

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (Layout, Sizes, R3, R8, R11 for the summary, R13, R19, "How to test")

## Goal
The scope has one rectangle at each window size, whatever is on it. The known-worlds panel shows one line for each world and eight worlds at a time. The Defense Status block is gone and its facts stand beside their buttons. The header shows the income, and the three meters show only a percentage.

This is part 1 of "The work in parts" in `main_screen.md`, what is left of part 2 (the click is built), and the meters from part 3. They are one order because they change the same scene, script and tests.

Read first: the sections named above, above all "Sizes" and the table "These change in Stage 6b"; `scenes/main_screen.tscn`; `scripts/ui/status_view.gd`, `main_screen.gd`, `research_view.gd`; the fixture in `tests/test_play_screen.gd`.

## Scope
- `scenes/main_screen.tscn`
- `scripts/ui/status_view.gd`, `scripts/ui/main_screen.gd`, `scripts/ui/research_view.gd` (only the sizes of buttons and containers)
- `scripts/ui/number_format.gd` (new), with its `.uid`
- Existing tests, only where they read something this order changes: `tests/test_play_screen.gd`, `test_play_screen_manual.gd`, `test_main_screen_layout.gd`, `test_console_play_screen.gd`, `test_status_view.gd`, `test_main_known_worlds_panel.gd`, `test_main_known_worlds_signal.gd`, `test_main_known_worlds_support.gd`, `test_analyzer_on_screen.gd`, `test_game_over_overlay.gd`, `test_research_view.gd`, `test_app.gd`
- New test files whose names begin with `tests/test_main_scope_size` or `tests/test_number_format`, with their `.uid`

Other orders of this plan run at the same time. Do not touch `scripts/sim/`, `scripts/ui/field_manual.gd`, `scripts/ui/play_screen.gd`, `tests/test_field_manual.gd`, `tests/test_balance.gd`, any file whose name begins with `tests/test_turn_`, or `hub/`.

## What to build
- **The scope's size:** the four measures under "The scope keeps its size" in Sizes, with the gaps given there. `SpecialProjects` stands to the right of `Defensive`.
- **The right column:** at least 390 wide, with the least width on `LogPanel`. `KnownWorldsText` is 142 high at size 12.
- **The panel (R19):** one line for each entry, in the order `KnownWorlds.panel_entries` gives. The list goes to its top when its text changes and otherwise keeps its position.
- **Internal security (R8):** the heading `Defense Status`, `ScramblerStatus`, `PoliceStatus` and `RetrievalStatus` go. The details have the new texts. `DecoyRow` with `DecoyStatus` is shown exactly while `BuildDecoy` is.
- **`NumberFormat.text`** as in R3. `ResourcesLabel` is `Resources: {number} (+{income})`, with the income read from `Balance.RESOURCES_PER_TURN`. The run summary has the number without the income.
- **The meters:** only `{n}%`. The summary's lines for detection and internal stability keep their names.
- **The stand-ins (R13):** all 22, those of the meters included, so that a later order need not change the scene for them.

**Not in this order:** the texts of the action and choice costs, the second line of the research buttons, the form of the log and the node `TurnReport`. They come in later orders. Leave their present texts and the tests of those texts as they are.

## Tests
- Under their numbers: T2 (without `TurnReport`), T3, T4, T5, T23, T25, T39, T40, T58, T73, T75, T76, T83, T85 to T92, T94, T96, T97, T98, T103, T104, T107. Tests that exist are changed as the spec says; the others are new.
- Where one of these also states a text of a later order (a cost on an action, a one-line upgrade, a log heading), test the present form of that text and mark the place with a comment that begins `LATER ORDER:`.
- T98: set one-line and two-line labels by code, since the one-line form is not built yet. T96 and T97 go through every situation in the spec.
- T103: the search for `%.1f` leaves out `scripts/ui/action_view.gd` by name, with a `LATER ORDER:` comment.
- The tests of the click on the scope (`tests/test_scope_click.gd`) pass unchanged.
- No check is loosened or removed, except those of the nodes and texts that the spec removes.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column, apart from the later forms allowed above.
- The report gives the scope's rectangle at 1280x720 and at 1920x1080 for each situation of T96: one rectangle for each window size. It also gives the least size of the whole screen, at most 1280x720.
- A search of `scripts/` and `scenes/` finds no `Loyalty`, `Defense Status`, `ScramblerStatus`, `PoliceStatus` or `RetrievalStatus`.
- Both printed blocks of the balance check are the same as on the commit the order started from.
- The report names four small temporary changes that each make a test fail, and which test: the least height of `ActionsPanel` removed, the least height of the upgrade buttons removed, the worlds sorted by the screen, and `DecoyRow` always shown. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
