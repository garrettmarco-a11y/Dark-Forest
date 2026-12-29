# Order 169: Build the new return rule of known worlds, the order of their entries and the three reworded log lines

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/known_worlds.md (R2, R7, R13, R14, Numbers, "How to test") and hub/specs/turn_and_endings.md (R1, R4, R8, R9, R10, "How to test"), with archive.md (R6), internal_security.md (R5) and research_and_upgrades.md (R3) for the wordings

## Goal
A known world returns only when it has something new to show, or when it is advanced and nothing else is due. The entries for the panel come with the most recent change first. The log says `No action taken.`, `Income: +7 res.` and `Low internal stability increased detection level by 1!`. A game in which nothing is spared still plays exactly as in Stage 5.

The rule and the wordings are one order because they change the same test files.

Read first: the sections named above, above all "Existing tests that change" in `known_worlds.md`, "Existing tests that must change for Stage 6b" and "Changed wordings" in `turn_and_endings.md`, and the paragraphs "What changes for the new wording" or "for the shorter line" in `archive.md`, `internal_security.md` and `research_and_upgrades.md`; `scripts/sim/known_worlds.gd` and `turn.gd`; `tests/test_known_worlds_support.gd` and `tests/test_stage_5_replay.gd`.

## Scope
- `scripts/sim/known_worlds.gd`, `known_world.gd`, `balance.gd`, `turn.gd`, `archive.gd`, `internal_security.gd`
- `scripts/ui/status_view.gd`: only `show_known_worlds`, and only its scrolling (below)
- Tests of the rules: `tests/test_known_worlds.gd`, `test_known_worlds_support.gd`, `test_known_worlds_turn.gd`, `test_known_worlds_acting.gd`, `test_known_worlds_interface.gd`, `test_known_worlds_runs.gd`, `test_turn_known_worlds.gd`, `test_turn.gd`, `test_balance.gd`, `test_stage_5_replay.gd`, `test_archive.gd`, `test_archive_known_worlds.gd`, `test_rules_together.gd`, `test_hunters.gd`, `test_game.gd`, `test_full_run.gd`, `test_internal_security.gd`, `test_endings_in_play.gd`
- Tests of the screen, only where they read something this order changes: `tests/test_main_known_worlds_panel.gd`, `test_main_known_worlds_signal.gd`, `test_status_view.gd`, `test_play_screen.gd`, `test_field_manual.gd`
- New test files whose names begin with `tests/test_known_worlds` or `tests/test_turn_`, with their `.uid`, if a file grows too long

Other orders of this plan run at the same time. Do not touch `scripts/ui/scope_trace.gd`, `scope_view.gd`, `analyzer_view.gd`, `tests/test_scope_trace.gd`, `test_scope_view.gd`, `test_analyzer_on_screen.gd`, any file whose name begins with `tests/test_scope_click`, or `hub/`. Do not change `scenes/`, `scripts/ui/field_manual.gd`, `tests/stage_5_replay.gd`, `tests/record_stage_5_replay.gd` or `tests/fixtures/`.

## What to build
**The return roll** (`known_worlds.md` R7, `turn_and_endings.md` R4 step 3), in the place where the old one stands:
- A living threat is due when its `stage` differs from its `seen_stage`.
- If any world is due: one `randf()` against `KNOWN_WORLD_RETURN_CHANCE`, now 0.50. On success `randi_range(0, n - 1)` over the due worlds in list order.
- If none is due but a living threat is advanced: one `randf()` against `KNOWN_WORLD_ADVANCED_RETURN_CHANCE`, new, 0.20. On success `randi_range(0, n - 1)` over the living advanced worlds in list order.
- Otherwise no draw. There is never a second return roll in a turn.
- Everything else about a return is unchanged.

**The entries** (R13): `panel_entries` returns them by `status_turn` from high to low, and for equal turns the higher number first. The keys and values stay.

**The wordings:** the line of taking no action, the income line, `penalty_text` (its rounding stays, then a trailing `.0` is dropped), and the tooltip of Emergency Teleport in `UPGRADE_TREE`. No other message, price or number changes.

**The panel in the meantime.** Its one-line form and its new size come with a later order. Keep the present two lines for each world, but show them in the new order. As the newest change now stands at the top, the list goes to its top whenever its text changes and keeps its position when it does not (`main_screen.md` R19, "Scrolling"). Change the panel's tests to that, still with the two-line texts and the present heights.

**The field manual in the meantime.** Its texts are rewritten by a later order. Here only the expected number of `KNOWN_WORLD_RETURN_CHANCE` changes in `test_field_manual.gd`, to 50%.

## Tests
- `known_worlds.md`: K22 to K32, K45, K47, K49, K55 to K57 as revised, and the new K58 to K69.
- `turn_and_endings.md`: T73, T75, T78, T79 and T87 as revised, and the new T89 to T94.
- T94 of `main_screen.md`: the world must be due, as the spec says, with the texts in the present two-line form and the present form of the log.
- The replay (T73): the three changed wordings are one list in one constant in `test_stage_5_replay.gd`, applied in memory to whole messages of the recording only. The recording is not changed and not made again.
- The other existing tests the specs name, only as they say. No check is loosened or removed.
- The policies, seeds and limits in `test_full_run.gd` stay. Only its text of taking no action changes.
- If two specs contradict each other, `known_worlds.md` wins for the return rule. Put a comment that begins `SPEC GAP:` with the test number at the place, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- Every test number listed above is found in the test files, and checks each value of its "Expect" column, apart from the present forms allowed above.
- The Stage 5 replay passes with exactly the three changed wordings, and `tests/fixtures/stage_5_replay.jsonl` is unchanged.
- A search of `scripts/` finds no `Signal logged to archive`.
- In `balance.gd`, the only numbers that differ are `KNOWN_WORLD_RETURN_CHANCE` (0.50) and the new `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` (0.20).
- The report gives both printed blocks of the balance check in full, equal in two runs. They are compared with no row, and no number is tuned. The `PENDING` rows of the spec are left alone; a later spec order fills them in from this report.
- The report names four small temporary changes that each make a test fail, and which test: a second roll for the advanced worlds after the first failed, the pick made among all living threats, an emerging world counted as due, and the entries in list order. None is committed.
- `godot --headless --quit-after 30` starts the game with no script error.
- No file outside the scope is changed.
