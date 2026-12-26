# Order 80: Revise hunters.md and research_and_upgrades.md: a decoy saves the player when a Hunter's time runs out

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/hunters.md, hub/specs/research_and_upgrades.md

## Goal
`hunters.md` describes the decoy of Stage 3: it is spent when a Hunter's countdown runs out, and a successful strike destroys the Hunter and spends none. `research_and_upgrades.md` agrees with all three rules of Stage 3.

Read first: `hub/decisions.md` ("The oddities, settled"), Stage 3 in `hub/roadmap.md`, `hunters.md` in full, and the passages of `research_and_upgrades.md` that mention decoys, Hunters, the secret police, stability or resources below 0.

## Scope
Only `hub/specs/hunters.md` and `hub/specs/research_and_upgrades.md`. Other orders of this plan revise `internal_security.md`, `turn_and_endings.md` and `main_screen.md`. Until they are merged those files still describe the old rules; follow the list below and not their old text.

## Settled for all orders of this plan
- **When a decoy is spent.** At the start of a turn an active Hunter's countdown falls by 1, as now. If it is then 0 or less and the player has at least one decoy, in the step that chooses the signal and before anything is drawn:
  1. one decoy is spent;
  2. the Hunter is gone (`hunter_active` false, no Hunter object);
  3. the log says `A decoy was destroyed, saving you from the Hunter's attack!`, the existing words, on the new turn's number;
  4. the turn goes on as one with no Hunter active: the anomaly roll, then an anomaly or an ordinary signal, its estimate, and every later step.
- Spending the decoy makes no draw and does not change detection. The later steps can still change detection by their own rules, such as the penalty for low stability.
- The usual arrival roll still applies later in that turn, so a new Hunter can come if detection is 55 or more, as after a teleport. List this and the point in the turn as open questions, with these defaults.
- With no decoy: `FAILURE! The Hunter tracked you down!`, detection 100 and Detected, as before.
- **A strike that hits a Hunter**, an emergency collapse included, destroys it whether or not there are decoys, and spends none. The message, the detection rise, no salvage and unchanged threats are as now without a decoy.
- `DECOY_COST` (100) and the need for Advanced Decoys do not change.
- `HUNTER_DECOYS_PER_HIT` is replaced by `HUNTER_DECOYS_PER_ARRIVAL`, value 1.
- **Secret police.** With them active, stability falls each turn from turn 2 by `rng.randi_range(0, 1)` (`SECRET_POLICE_DECAY_MIN`, `SECRET_POLICE_DECAY_MAX`), one draw in the place of the old 1 to 3 roll. They no longer stop the decay or its draw.
- There are five endings. Resources below 0 are no ending.

## What to revise
- **`hunters.md`:** the introduction, R2, R5 (what uses up a turn, and the countdown table), R7, R8, R9, R11 where it mentions decoys, the messages, Numbers, edge cases 2, 5 and 8, the differences from the prototype, and the open questions. Edge case 2 changes in substance: after a miss a decoy can now save the player too, by waiting the Hunter out. Remove the text that calls the old decoy unintended and kept.
- **Its tests:** the general starting state has the secret police active "so stability does not decay". Keep that state, and say that stability now falls by 0 or 1 a turn with one draw and stays high enough for no penalty in a single turn. Go through every test that starts a turn, compares `rng.state` or states stability. At least T19, T23 to T28, T31 and T39 change for the decoy.
- **New tests**, each with a way to fix its outcome and an exact result:
  - time runs out with 1 decoy, and with 3: one fewer, no Hunter unless a new one arrives, detection unchanged, not over, the decoy line and no FAILURE line, a new signal or anomaly on the scope;
  - time runs out with no decoy: Detected;
  - a countdown that has not run out spends none;
  - each kind of strike that hits, with 0 and with 2 decoys: destroyed, decoys unchanged;
  - spending a decoy makes no draw of its own: `rng.state` equals that of a game with the same seed and no Hunter, taken through the same turn;
  - a new Hunter arriving on the turn a decoy was spent has the full countdown of 10.
- **`research_and_upgrades.md`:** the description of `hunters.md` near the top, edge case 3 (resources of exactly 0), T38 and any other test that relies on the secret police stopping the decay. The tooltip of Advanced Decoys stays word for word.
- Keep existing test numbers. Give new tests new numbers at the end. If a test has lost its meaning, keep its number and say what replaced it.

## Done when
- No passage of `hunters.md` says that a decoy absorbs a hit or is spent by a strike, except where it describes the prototype.
- R7 gives both cases, with and without a decoy, in the order above, and says what is on the scope afterwards.
- The new tests above exist.
- `git grep -n HUNTER_DECOYS_PER_HIT -- hub/specs/hunters.md` finds nothing, except a line that says it was replaced.
- No passage or test in either file relies on stability standing still under the secret police, and no passage says that resources below 0 end the game.
- Every number not named above is the same as before.
- Neither file contradicts `hub/decisions.md` or the settled list.
- The report lists every test number changed or added.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
