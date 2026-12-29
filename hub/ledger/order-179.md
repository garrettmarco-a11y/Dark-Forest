# Order 179: Write costs in res, show a research state only when there is one, and head each turn once in the log

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R3, R5, R6, R9, R10, "How to test")

## Goal
The play screen says each thing once. The costs of the actions and of the emergency collapse read `Cost: 102 res`. An upgrade that is available or too dear has one line and no state. The event log shows `Turn {n}` once, as a heading over the messages of that turn.

This is what is left of part 3 of "The work in parts" in `main_screen.md`. The meters, the income and the security details are already built. The three changes are one order because they change the same test files.

Read first: the sections named above, above all the tables under "These change in Stage 6b"; `scripts/ui/action_view.gd`, `research_view.gd`, `status_view.gd` and `number_format.gd`; the comments that begin `LATER ORDER:` in `tests/`.

## Scope
- `scripts/ui/action_view.gd`
- `scripts/ui/research_view.gd`
- `scripts/ui/status_view.gd`: only `show_log`, and a helper it needs
- Existing tests, only where they read something this order changes: `tests/test_action_view.gd`, `test_research_view.gd`, `test_status_view.gd`, `test_play_screen.gd`, `test_play_screen_manual.gd`, `test_analyzer_on_screen.gd`, `test_app.gd`, `test_main_known_worlds_signal.gd`, `test_main_known_worlds_support.gd`, `test_main_known_worlds_panel.gd`, `test_weapons_known_worlds.gd`, `test_number_format.gd`, `test_main_scope_size.gd`
- New test files whose names begin with `tests/test_main_labels`, with their `.uid`

Another order of this plan builds the panel of the turn report at the same time. Do not touch `scenes/`, `scripts/ui/main_screen.gd`, `scripts/ui/play_screen.gd`, any file whose name begins with `scripts/ui/turn_report`, `tests/test_main_screen_layout.gd`, `tests/test_game_over_overlay.gd`, `tests/test_console_play_screen.gd`, any file whose name begins with `tests/test_turn_`, `scripts/sim/` or `hub/`. `test_console_play_screen.gd` calls `_widest_upgrade_labels`, `_modes`, `_enter_mode` and other helpers of `test_play_screen.gd`: keep their names and parameters.

## What to build
- **Costs (R5, R6):** `Cost: {number} res` and `Effectiveness: {n}%` on two lines, for the four weapons and for the emergency collapse. The number comes from `NumberFormat.text`. `action_view.gd` no longer contains `%.1f`.
- **Research (R9):** the first line stays `{name} · {price} res`. `Owned`, `In progress: ...`, `Queued` and `Needs ...` stay as a second line. `CANNOT_AFFORD` and `AVAILABLE` have no second line and no line break. Which buttons are enabled does not change, and every button keeps its height of 42.
- **The log (R10):** a heading `Turn {n}` before the first entry and before each entry whose turn differs from that of the entry before it. Then the messages, each on its own line. No empty line, no indent, no heading for a turn without entries. The scrolling stays as it is: to the end when the text has changed, otherwise left alone.
- The entries in `GameState.log_entries` do not change, and neither does any message.

## Tests
- Under their numbers: T12, T13, T17, T27 to T31, T42, T46, T93, T105 and T106. Tests that exist are changed as the spec says; the others are new.
- T103: the search for `%.1f` no longer leaves out `action_view.gd`.
- T94, T95 and T98 get the final form of the log and of the upgrade labels.
- T95 also leaves out the node `ReportChanges` when it looks for the word `broadcast` outside the log, as `turn_report.md` says under "Tests that exist already". The node may not exist yet on this branch; compare by name.
- Where a test looks for a line of a certain turn, it checks that the message stands under the heading of that turn, as "The log" in "How to test" defines it. Do not weaken such a test to a search for the message alone.
- The `LATER ORDER:` comments in the files of this scope are resolved and removed.
- No check is loosened or removed, except those of texts that the spec removes.
- If the spec contradicts itself, take the safest reading, put a comment that begins `SPEC GAP:` with the test number, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Each test number above is found in the test files and checks every value of its "Expect" column.
- In `scripts/ui/`, only `number_format.gd` contains `%.1f`. `research_view.gd` contains neither `Cannot afford` nor the text `Available`.
- The tests of the scope's size (T96 to T98) pass: the scope has one rectangle at each window size and every upgrade button is 42 high.
- The report shows, as the player reads them: the details of the five actions on a plain signal, the label of one upgrade in each of its six visible states, and the log after three turns.
- The report names four small temporary changes that each make a test fail, and which test: `%.1f` back in the cost, a line break left behind an available upgrade, a heading before every entry, and a heading for a turn without entries. None is committed.
- Both printed blocks of the balance check are the same as on the commit the order started from.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
