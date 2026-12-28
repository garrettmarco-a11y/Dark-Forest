# Order 161: Revise known_worlds.md: a world returns when it has something new to show

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/known_worlds.md

## Goal
`known_worlds.md` describes the return rule of Stage 6b and the new order of the panel's entries, so that a builder can change the rules and their tests from it.

Read first: `hub/roadmap.md`, Stage 6b; `hub/decisions.md`, "After the Stage 6 playtest"; `known_worlds.md` in full; `scripts/sim/known_worlds.gd` and `known_world.gd`.

## Scope
- `hub/specs/known_worlds.md` only.

Other orders of this plan revise `turn_and_endings.md`, `main_screen.md`, `field_manual.md`, `archive.md` and others at the same time. Do not touch them. If one of them needs a change that is not named here, say so in the report.

## What to write
**The return rule (R7, R14, Numbers).** `turn_and_endings.md` gets the same rule in the same words of substance:
- A living threat is *due* when its `stage` differs from its `seen_stage`. A world just added has both at emerging, so it is not due until it develops. No new field is needed.
- At the point of the turn where an ordinary signal would come (no Hunter on the scope, no anomaly):
  1. If at least one world is due: one `randf()` against `KNOWN_WORLD_RETURN_CHANCE` (now 0.50). On success one `randi_range(0, n - 1)` picks among the n due worlds, in list order.
  2. Otherwise, if at least one living threat is advanced: one `randf()` against `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` (new, 0.20). On success one `randi_range(0, n - 1)` picks among the n living advanced worlds, in list order.
  3. Otherwise no draw is made.
- There is at most one return roll in a turn. If the roll for due worlds fails, an ordinary signal comes, and the advanced worlds get no roll of their own.
- The pick is made also when n is 1. The range error and the confidence are then rolled as in Stage 6.
- A return sets `seen_stage` to `stage`, also when a Hunter replaces the signal later in the turn. So the world is no longer due.
- Growth still comes before the return, so a world can return on the turn it develops.
- Everything else about a return is unchanged: the signal, the cost, the strike, taking no action, the log line.

**The panel's entries (R13).** `panel_entries(state)` returns the world that changed most recently first: by `status_turn` from high to low, and for equal turns the higher number first. The changes that count are being added, returning and being destroyed. Growth is not one, and nothing in the order may show it. The keys and values of an entry stay as they are. The words around them belong to `main_screen.md`.

**The rest of the file**
- Correct every sentence, example, worked figure, edge case and open question that the new rule makes untrue, such as the chance of 0.176 a turn, "every living threat is equally likely" and Open question 9.
- The log line `No action taken. Signal logged to archive.` becomes `No action taken.` everywhere in this file.
- Revise the tests in "How to test", with their seeds, the three generators described there and their draw lists. Add tests for: a world just added never returns; a due world returns at 0.50; a world seen at its stage does not return until it develops again; an advanced world already seen returns at 0.20; a due world and a seen advanced world together give one roll against 0.50 and a pick among the due ones only; no draw when all living threats are undeveloped and seen; the order of the entries, ties included; and that growth of a quiet world changes no entry and no position.
- Say which existing tests in `tests/` change and how, in the way the file or its neighbours do it now.
- Map the Stage 6b acceptance lines that concern this file to rules and tests.

## Done when
- R7, R14 and Numbers state the rule above, with both constants, their values and the order of the draws.
- A search of the file finds no statement that the return chance is 0.20 for every living threat, and no `Signal logged to archive`.
- Each case listed under tests has a numbered test with a setup, an action and an expected value.
- Every seed or measured figure that is new was found by running a throwaway script in Godot. The report says how. No script is committed.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/known_worlds.md` is changed.
