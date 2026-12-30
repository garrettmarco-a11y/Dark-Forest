# Order 230: Revise field_manual.md: what marks a threat, and when leaving a world alone is safe

- Type: spec
- Maker: analyst-1

# Order: Revise field_manual.md: what marks a threat, and when leaving a world alone is safe

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
The field manual has an entry that tells the player, in words and without the formula, what makes a civilization likely to be a threat, and that leaving a harmless one alone is safe while leaving a threat alone is not.

Read first: `hub/roadmap.md` Stage 8; `hub/decisions.md`, "Who is a threat"; all of `field_manual.md`, with R3, R7 to R8, the tables of what each statement rests on, the tests, and open question 2; `signals.md` R7 and R12; `archive.md` R6; `weapons.md` R11; `scripts/ui/field_manual.gd`; `tests/test_field_manual*.gd`.

## Scope
- `hub/specs/field_manual.md` only. Four other orders revise other specs at the same time, so `signals.md` and `archive.md` may still read as before Stage 8. The shared contract below is what holds.

## Shared contract (the same in all five spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `THREAT_SCORE_LIMIT` 85 (was 60), `INITIAL_THREATS` 8 (was 10). `STRIKE_HARMLESS_STABILITY_LOSS` stays 5. `SPARE_CIV_THREAT_CHANCE` stays 0.45, `INACTION_THREAT_CHANCE` 0.35, `FAILURE_WAIT_THREAT_CHANCE` 0.55, `FAILURE_WAIT_CIV_CHANCE` 0.35. No other number of the rules changes.
- **Taking no action:** the second roll (`SPARE_CIV_THREAT_CHANCE`) is made only for a threat that is a civilization, was uncatalogued, is not a returning world, and whose first roll failed. A harmless civilization gets no roll at all. `archive.md` owns this rule.
- **Wait It Out** after a missed strike keeps its rolls, also for a harmless civilization.
- `signals.md` owns the limit, `archive.md` the roll, `turn_and_endings.md` the starting threats, the replay and the balance check.

## What the spec must say
- **A new section** (R7d or a better place), with its heading, labels and exact texts, and where it stands in the manual. A short one, a few sentences:
  - a source that is closing, a broadcast, and a short range each make a civilization more likely to be a threat;
  - a far, receding, quiet one is likely harmless;
  - no reading is certain, and a Stealth Probe or a Quantum Spy that succeeds can settle it;
  - taking no action on a harmless civilization is safe; taking no action on a threat is not, as it can add a latent threat, and the world can grow and come back.
- **The words must fit what the player sees.** Use the terms of the readout, the scope and the answer buttons for a closing source and a broadcast. Say how a player recognises each. "Quiet" here means not a broadcast; the manual already calls a world on the list quiet, so avoid a word with two meanings.
- **The texts must be true.** "Leaving alone" also covers waiting after a missed strike elsewhere in the manual (`WorldsListed`), and that can still add a latent threat for a harmless civilization. So the safe case is worded for taking no action. The aggressive trait makes any civilization a threat, which is one reason why no reading is certain.
- **No formula, no score and no limit** in the text. The spec's default is that the section needs no number. Any number it does give is a placeholder filled from `scripts/sim/balance.gd`, by the rules of R3.
- **Check the present texts** against the new rule, above all those on the three sources and on known worlds, and change what became untrue or now says the same thing twice. List each change with the old and new words.
- **What each statement rests on:** a row for each new statement.
- Layout, scrolling and the scene tree brought up to date for the new labels.
- Open question 2, whether the manual should say what makes a civilization dangerous, is settled by the owner: yes, in words. Say so there.
- **The order of building:** the section is built after the rule is merged, or the manual would say what is not yet true.
- **Tests:** numbered tests for the new texts, their place, that no digit or number word is in them, and that no text names the score or the limit; a table of existing tests that change, with test names; a Stage 8 acceptance table; and lines for a person to look at.
- Choices left open go under "Open questions" with a default.

## Done when
- Every clause of the acceptance line "The field manual says what marks a threat" in `hub/roadmap.md` Stage 8 is covered by an exact text and a numbered test.
- Each new statement has a row that names the rule it rests on, and is true under the shared contract.
- No text of the manual says or suggests that waiting after a missed strike is safe.
- The names and numbers of the shared contract appear unchanged where they are used.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/field_manual.md` is changed, and the checks in the top-level README pass.
