# Order 89: Five endings: remove the ending for resources below 0 from the rules, the ids and the tests

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R6, R7, R10, Numbers, T19, T24, T25, T27, T66 and the table of the purchases of T19), hub/specs/main_screen.md (T32)

## Goal
A run can end in exactly five ways: Mission Complete, Detected, Universe Collapse, First Contact, A New Path. "Resources Exhausted" is gone from the rules, the ids, the numbers and the tests, and a test keeps its name out of the scripts and scenes. Nothing else in the rules changes.

Read first: `hub/decisions.md` ("The oddities, settled"), Stage 3 in `hub/roadmap.md`, and the spec parts named above. The specs are already revised. The code still has the sixth ending.

## Scope
Only these files:
- `scripts/sim/endings.gd`, `scripts/sim/ids.gd`, `scripts/sim/balance.gd`
- files directly in `tests/` named `test_*.gd`, only where the removed ending makes a change necessary, or to add the tests below

Change nothing in `scripts/ui/`, `scenes/`, `hub/`, `reference/`, `tests/helpers.gd` or `tests/run_tests.gd`. The screen needs no special code.

**Not in this order:** the tooltip of Advanced Decoys in `balance.gd` and `test_balance.gd`. Its spec is being revised beside this order and a later order brings the code into line. Leave its words as they are.

## What to build
- **`endings.gd`:** the check has three conditions, in this order: threats remaining, detection, universe stability. It does not look at resources. Correct the comment that says there are six endings.
- **`ids.gd`:** the id `RESOURCES_EXHAUSTED` goes, with its place in `ENDINGS` and its entry in `ENDING_DETAILS`. The other five keep their ids, words and order.
- **`balance.gd`:** the constant `EXHAUSTED_RESOURCES` goes. No other number changes.
- The analyzer's constant `EXHAUSTED_MESSAGE` and its line `Analyzer exhausted on this signature.` have nothing to do with this and stay.

## Tests
Expected values are literals copied from the specs. Test numbers belong to `turn_and_endings.md` unless another spec is named.

**Present tests that name the ending.** Bring each into line; do not weaken a check on the other five:
- `test_endings.gd`: the table of endings; T24 becomes the 7 non-empty combinations of three conditions, each also with resources set to -1 and the same result; in T25 resources of 0.0 and of -0.01 end nothing
- `test_ids.gd`, `test_balance.gd`, `test_game.gd`, `test_status_view.gd`: their tables and lists
- `test_analyzer.gd`: `_ended_games` loses the game with resources below 0
- `test_endings_in_play.gd` and `test_turn.gd`: their tables; `test_resources_exhausted` in each is replaced by parts of T19
- `test_full_run.gd`: its table, so that each printed balance block loses one line
- `test_play_screen.gd`: its table and the case in `test_t32_each_ending` (`main_screen.md` T32, five endings)

Correct test names and comments that speak of six endings or four conditions.

**Spec rows to cover**, by changing a present test or adding one:
- **T19, all four parts.** (a) Each of the nine purchases in the table below T19, with resources at its price - 0.01, is refused: resources and `rng.state` unchanged, still turn 12, not over, nothing bought. (b) The emergency collapse with 399.99 is refused with `CHOICE_PENDING` and the choice stays pending. (c) Resources set directly to -0.01 and to -8.0 end nothing at the check; a comment says play cannot reach this. (d) Resources -8.0 and one new turn: turn 13, resources -1.0, not over. Keep every present test that shows a purchase is refused when it cannot be afforded.
- **T24, T25, T27** as the spec has them now.
- **T66:** the ids are exactly `MISSION_COMPLETE`, `DETECTED`, `UNIVERSE_COLLAPSE`, `FIRST_CONTACT` and `NEW_PATH`, each with its title, body, victory and log line, and no other id has any.
- **`main_screen.md` T32.**

**New check in `test_sources.gd`**, built like the present ones for the removed currencies. It reads every `.gd` file under `scripts/` and every `.tscn` file under `scenes/`, comments and strings included, and finds the removed ending under any of its names, in any case: `Resources Exhausted`, `RESOURCES_EXHAUSTED`, `EXHAUSTED_RESOURCES`, `exhausted your resources`, and forms run together such as `ResourcesExhausted`. A test of the check itself shows that it finds each of these and leaves alone `EXHAUSTED_MESSAGE`, `Analyzer exhausted on this signature.` and ordinary mentions of resources. These samples are the only place in `tests/` that may still name the ending.

## The balance check
The policies and their limits do not change. No game ended this way before, so only the line `Resources Exhausted: 0` leaves each block. The numbers must be:

| Policy | Mission Complete | Detected | Other three endings | Not ended | Average turns | Lowest | Highest |
|---|---|---|---|---|---|---|---|
| fixed | 5 | 195 | 0 each | 0 | 22.5 | 1 | 41 |
| sensible | 77 | 123 | 0 each | 0 | 35.6 | 1 | 79 |

A different result is a fault in the change.

## Done when
- `git grep -niE "resources?[ _-]?exhausted|exhausted[ _-]?(your[ _-])?resources?" -- scripts scenes` finds nothing, and the same search in `tests` finds lines only in `test_sources.gd`.
- `git grep -niE "fund the watch" -- scripts scenes tests` finds nothing.
- The ending check with resources of -0.01 or -8.0 and no other condition met returns false, sets no ending and logs nothing.
- `Ids.ENDINGS` and the keys of `Ids.ENDING_DETAILS` are the same five ids.
- Each spec row listed above has a test, and the report names the test for each row and for each of the nine purchases of T19 (a).
- The new check in `test_sources.gd` fails when the constant `EXHAUSTED_RESOURCES` is put back in `balance.gd`, and the tests of T19 (c) fail when the old condition is put back in the ending check. Try each once, say so in the report, and undo it.
- No test name or comment still says there are six endings or that resources below 0 end the game, except where it describes the prototype.
- Each printed balance block has five ending lines, the numbers match the table above, and the report quotes both blocks.
- Tests that the removed ending does not touch are unchanged and pass.
- The checks in the top-level README pass, with their output in the report, and `git diff --stat` shows only files within the scope.
