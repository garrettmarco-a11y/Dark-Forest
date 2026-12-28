# Order 162: Revise turn_and_endings.md: the new return draws, pending balance rows and the replay's changed log lines

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/turn_and_endings.md

## Goal
`turn_and_endings.md` describes the turn of Stage 6b: the new return rule and its draws, the two log wordings that change here, balance rows marked `PENDING`, and a Stage 5 replay that still proves what it proved although some log lines are worded differently.

Read first: `hub/roadmap.md`, Stage 6b; `hub/decisions.md`, "After the Stage 6 playtest"; R4, R8, R9, R10, Numbers and "How to test" of `turn_and_endings.md`; `tests/stage_5_replay.gd`, `tests/test_stage_5_replay.gd` and `scripts/sim/turn.gd`.

## Scope
- `hub/specs/turn_and_endings.md` only.

Other orders of this plan revise `known_worlds.md`, `archive.md`, `internal_security.md`, `main_screen.md` and others at the same time. Do not touch them.

## What to write
**The return rule (R4 step 3, the table of rolls, what follows from the order).** `known_worlds.md` gets the same rule:
- A living threat is *due* when its `stage` differs from its `seen_stage`.
- Where an ordinary signal would come: if any world is due, one `randf()` against `KNOWN_WORLD_RETURN_CHANCE` (now 0.50), then `randi_range(0, n - 1)` over the due worlds in list order. If none is due but a living threat is advanced, one `randf()` against `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` (new, 0.20), then `randi_range(0, n - 1)` over the living advanced worlds in list order. Otherwise no draw.
- At most one return roll is made in a turn. If the roll for due worlds fails, an ordinary signal comes.
- Correct the sentences that no longer hold, such as that a world added by the last action may return on the very next turn whatever its stage. It can now do so only if it develops in step 2a of that turn.

**Numbers shown without `.0`.** On the play screen and in the log a number is formatted with one decimal and a trailing `.0` is dropped. So the income line becomes `Income: +7 res.`. The rule of the income itself is unchanged.

**The event log (R8).** The entries stay as they are, each with its turn and message. How the screen groups them belongs to `main_screen.md`; replace the sentence that gives the form `Turn {turn}: {message}` by a reference to it, and update the example of a log near the top.

**The Stage 5 replay (R9, T73, T74).** The recording in `tests/fixtures/stage_5_replay.jsonl` is not changed and never made again. Its log lines hold wordings that Stage 6b changes:

| Recorded | Now |
|---|---|
| `No action taken. Signal logged to archive.` | `No action taken.` |
| `Income: +7.0 res.` | `Income: +7 res.` |
| `Low internal stability increased detection level by {n}.0!` | `Low internal stability increased detection level by {n}!` |

Describe how T73 puts exactly these recorded wordings into their new form before it compares, and nothing else: no other message, no state and no `rng_state`. The list of changes stands in one place in the test code. Check the recording for any further message that Stage 6b changes and add it to the table if there is one. Add a test that a message changed in any other way is still reported as a difference. Update the shortened example line in the spec only by saying that it shows the recording's own wording.

**The balance check (R10).** Add two rows, `Stage 6b` fixed and `Stage 6b` sensible, in which each figure is `PENDING`. Say that a later spec order fills them in from the blocks that T36 prints, that the code order does not, and that no number is tuned to restore old counts. Keep the rows of earlier stages. Say which rows a build is compared with while they are pending.

**The rest**
- The index of constants gets the new value and the new constant.
- Revise T75 to T88 and every other test that the new rule or wordings change, with their seeds by draws. Add tests for the draws of a turn in each of the three cases, for a due world beside a seen advanced one, and for no return draw while living threats are undeveloped.
- Say which existing tests in `tests/` change and how.
- Map the Stage 6b acceptance lines that concern this file to tests.

## Done when
- R4 and the table of rolls give the three cases with both constants and the order of draws.
- The spec states the exact list of translated wordings, forbids any other difference, and has a test for that.
- R10 has two Stage 6b rows with every count `PENDING`.
- A search finds no `+7.0 res.` and no `Signal logged to archive` except where the recording's own wording is meant.
- New seeds were found by running a throwaway script in Godot. The report says how. No script is committed.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/turn_and_endings.md` is changed.
