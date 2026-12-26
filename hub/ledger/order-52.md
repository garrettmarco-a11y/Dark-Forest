# Order 52: A test that keeps the removed currencies out of the scripts and scenes

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/main_screen.md (R14, T41)

## Goal
A test reads every script and scene of the game and fails if one mentions a removed currency under any name, so that neither can come back unnoticed.

## Scope
Only `tests/test_sources.gd`. Other orders of this round change `tests/test_full_run.gd`, the layout tests and `scenes/main_screen.tscn`; do not touch them.

## What to build
- T41 beside the checks of T38: read every `.gd` file under `scripts/` and every `.tscn` file under `scenes/`, with all folders below them, as plain text, comments and strings included.
- The four patterns of R14, each with the conditions written there about letters, digits and underscores before and after a match.
- The message names the file, the line and the match. The test fails if it finds no `.gd` file, if it finds no `.tscn` file, or if a file is empty or cannot be read.
- Reuse the helpers in the file, extending them where they handle only `.gd` files. The checks of T38 and R9 keep their behaviour.

## Tests
- The check on short samples written in the test: at least two bad samples for each of the four patterns, which between them include a constant's name, a variable, a node name, a shown text and a comment. Each must be found, on the right line.
- All the ordinary words listed in R14 as good samples: none may be found.
- The samples live in `tests/`, which the check does not read, so they may spell the names out.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- T41 can be found by number in `tests/test_sources.gd` and passes on the present scripts and scenes.
- The report shows, from a trial that is not committed, that the test fails with file, line and match when a banned name is put in a comment of a script under `scripts/sim/` and when it is put in a node name in a scene.
- If a file in `scripts/` or `scenes/` does have a match, do not change that file or weaken the pattern. Report it.
- `git diff --stat` shows only `tests/test_sources.gd`.
