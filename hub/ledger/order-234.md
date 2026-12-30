# Order 234: Make the Stage 8 test tables of turn_and_endings.md and signals.md agree with the specs that own the tests

- Type: spec
- Maker: analyst-1

# Order: Make the Stage 8 test tables of turn_and_endings.md and signals.md agree with the specs that own the tests

- Type: spec
- Spec: hub/specs/turn_and_endings.md, hub/specs/signals.md

## Goal
No two specs say different things about what an existing test becomes in Stage 8.

Read first: the tables "Existing tests that change for Stage 8" in every file of `hub/specs/` that has one; `turn_and_endings.md` R9, "The order of building"; the tests named below.

## What to change
**`turn_and_endings.md`, "Existing tests that change for Stage 8":**

| Test | It must say what the owning spec says |
|---|---|
| `test_analyzer_on_screen.gd`: `test_t61_a_strike_spends_no_decoy` | `main_screen.md`: the helper `_put_hunted_run` sets `threats_remaining` to 10, and the test still expects `Latent threats: 10` |
| `test_research.gd`: `test_a_right_answer_without_a_project_is_not_kept`, `test_a_right_answer_moves_the_ghost_project` | `research_and_upgrades.md` T45, T46: the helper `_analyzer_game` sets 10; they still expect 10, and 11 after the ghost project |
| `test_research.gd`: `test_the_ghost_project_adds_its_threat_on_finishing` | `research_and_upgrades.md` T31: it starts from New Game and expects 8 when queued, 8 on turn 3 and 9 on turn 4. Setting 10 in a helper does not mend it. |

Move each to the table it now belongs in, and bring the sentences around the tables into line, the one that says what the changed helpers mend included.

**`signals.md`, "Existing tests that change for Stage 8":** the row on `test_t73_play_has_not_changed_since_the_recording` says that the test stays. By `turn_and_endings.md` R9 the code order for the rule deletes `tests/test_play_replay.gd` with the recording, and a later tool order brings the test back with a new recording. Say that, and refer to R9.

**`test_app.gd`** (`test_t19_main_menu_and_another_run`, `test_t24_without_a_track_list`): `archive.md` allows an optional line of an anomaly, and `turn_and_endings.md` gives the exact log. The exact log holds. In the row of `turn_and_endings.md`, say that it was found with all three changes of the stage in and that it takes precedence over the row in `archive.md`, which came from a draft with only the second roll changed. Do not change `archive.md`.

**Then compare the rest:** go through every other row of these two tables against the tables of the other specs. Correct a contradiction in the two files in scope if the other spec owns the test. List in the report any contradiction that would need another file. A difference in wording or detail that does not contradict is left alone.

## Scope
- `hub/specs/turn_and_endings.md` and `hub/specs/signals.md` only.

A code order builds the rule at the same time. It has been told the same resolutions, so change none of them. Do not fill in any `PENDING` cell.

## Done when
- Each test named above is said to become the same thing in `turn_and_endings.md` or `signals.md` as in the spec that owns it, and stands in only one row of each table for one and the same reason.
- No rule, number, numbered test, result row or `PENDING` cell is changed.
- The report lists each row changed, with the old and the new words, and the result of comparing the rest.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only the two files in scope are changed, and the checks in the top-level README pass.
