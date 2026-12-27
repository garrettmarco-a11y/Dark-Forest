# Order 81: Revise internal_security.md: the secret police slow the decay, and what a decoy is for

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/internal_security.md, hub/specs/anomalies.md, hub/specs/archive.md

## Goal
`internal_security.md` says that stability goes on falling by 0 or 1 a turn under the secret police, and its passages on decoys agree with Stage 3. `anomalies.md` and `archive.md` contain nothing that contradicts these rules.

Read first: `hub/decisions.md` ("The oddities, settled"), Stage 3 in `hub/roadmap.md`, `internal_security.md` in full, and the passages of the other two that mention the secret police, stability, decoys, Hunters or the endings.

## Scope
Only `hub/specs/internal_security.md`, `hub/specs/anomalies.md` and `hub/specs/archive.md`. The last two may need no change; say so in the report if that is the case. Other orders of this plan revise `hunters.md`, `turn_and_endings.md` and `main_screen.md`. Until they are merged those files still describe the old rules; follow the list below and not their old text.

## Settled for all orders of this plan
- **Decay with the secret police active:** from turn 2 on, after the penalty, stability falls by `rng.randi_range(SECRET_POLICE_DECAY_MIN, SECRET_POLICE_DECAY_MAX)`, a whole number that is 0 or 1 with equal chance, to not less than 0. It is one draw every such turn, also at stability 0, in the same place in the turn as the old roll.
- **Without them:** 1 to 3, as before, one draw.
- Turn 1 has no decay and no draw, in either case (`STABILITY_DECAY_FIRST_TURN`).
- New constants: `SECRET_POLICE_DECAY_MIN` 0 and `SECRET_POLICE_DECAY_MAX` 1. They are the owner's numbers, not the prototype's.
- Establishing them still costs 150, gives +20 once and is logged as before. The decay is still not logged.
- **A decoy** is spent when an active Hunter's countdown runs out: the Hunter leaves, detection does not change by it, and the game goes on. A strike that hits a Hunter destroys it and spends no decoy. `hunters.md` owns this rule. `DECOY_COST` (100) and the need for Advanced Decoys do not change.
- There are five endings. Resources below 0 are no ending.
- All tooltips and log lines stay word for word. `slower loyalty decay` is now true, and `Absorbs one Hunter strike before your homeworld is hit.` fits the new decoy.

## What to revise
- **`internal_security.md`:** the overview table (`no more decay`), the table of what changes stability, R4, R5 where it says the police stop the decay, R6, R9, R11, Numbers, edge cases 4 and 5 and any other that says stability then stays, the seed recipes, the tests, the paragraph after the differences that calls the old decay kept, the differences from the prototype, and open question 5, which is answered.
- **Its tests:** many use the secret police so that there is no draw. Go through every row that starts a turn or runs the stability step. A test of the penalty alone can keep the police active, since the penalty is worked out before the decay and only stability afterwards depends on the roll. Give a recipe for a police decay of exactly 0 and of exactly 1. At least T2, T4, T5, T9, T24, T33 and T44 need checking.
- **New tests**, each with a way to fix its outcome and an exact result:
  - police active, turn 2 or later: a roll of 0 leaves stability, a roll of 1 lowers it by 1, nothing logged;
  - `rng.state` afterwards equals a second generator that made one `randi_range(0, 1)`;
  - turn 1 with the police active: no decay and no draw;
  - stability 0 with the police active: stays 0, one draw;
  - over 2,000 steps from high stability the fall is always 0 or 1, both occur, and their shares are each within 0.05 of a half;
  - police established during a turn: the next turn's roll is 0 or 1, not 1 to 3;
  - the penalty of a turn uses the stability before that turn's police decay.
- **`anomalies.md` and `archive.md`:** correct only what the settled list makes wrong.
- Keep existing test numbers. Give new tests new numbers at the end. If a test has lost its meaning, keep its number and say what replaced it.

## Done when
- No passage of the three files says or implies that the secret police stop the decay or its draw, except where it describes the prototype.
- R6 gives both rolls, their constants, the first turn, the floor of 0 and the number of draws.
- Numbers lists both new constants with their values and says they come from `hub/decisions.md`.
- The new tests above exist, and no existing test expects unchanged stability or an unchanged `rng.state` after a stability step on turn 2 or later.
- No passage says that a strike on a Hunter spends a decoy.
- Every number not named above is the same as before, and every tooltip and log line is unchanged.
- The files do not contradict `hub/decisions.md` or the settled list.
- The report lists every test number changed or added.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
