# Order 128: Revise field_manual.md for the new Quantum Spy, and the mentions of it in analyzer.md, internal_security.md, archive.md and hunters.md

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/field_manual.md, with short corrections in hub/specs/analyzer.md, hub/specs/internal_security.md, hub/specs/archive.md and hub/specs/hunters.md

## Goal
The field manual's spec says what the Quantum Spy of Stage 4b reveals and does, with its number read from `scripts/sim/balance.gd`. The four other specs no longer say or imply that reconnaissance can raise detection.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout", "The title screen, the field manual and music"), Stage 4b in `hub/roadmap.md`, `field_manual.md` in full, and in the other four files every passage that mentions the spy, reconnaissance, a strike's detection or detection at 100.

## Scope
Only the five files named above. Two other orders of this plan revise `reconnaissance.md`, `weapons.md`, `research_and_upgrades.md`, `turn_and_endings.md` and `main_screen.md`. Do not touch those. Until they are merged they still describe the old spy; follow the list below and not their old text.

## Settled for all three orders
- `QUANTUM_SPY_BASE_COST` is 51, and the cost rises with distance as before.
- A Quantum Spy makes one draw, its hit, and never changes detection, whatever the result, the target or the upgrades. The Stealth Probe is unchanged and never does either.
- After a successful spy the signal is suppressed until the next signal arrives. A strike on it makes no detection draw and adds no detection when it succeeds. A miss costs what it did.
- A failed spy suppresses nothing. A Hunter and a hive mind are never suppressed.

## What to revise
- **`field_manual.md`, R7.** The new texts, exactly:
  - `SourceSpy`: `The threat profile and the traits. It also suppresses the target until the next signal: a strike that succeeds adds no detection. It cannot suppress a hive mind.`
  - `SourcesNote`: `The Stealth Probe and the Quantum Spy cost resources and can fail, but they never raise detection. A failure adds nothing to the readout. Neither learns anything from a Hunter. The base cost of the Quantum Spy is {QUANTUM_SPY_BASE_COST} resources, and it rises with distance.` Shown today with 51.
  - List the wording under Open questions.
- **`field_manual.md`, the rest:** R3 has a fourth number, `QUANTUM_SPY_BASE_COST`, read from `Balance`. Remove the note that nothing is said about suppression. Correct "Numbers", "What each statement rests on" (a row for each new statement), the tests that count or list the numbers or compare the texts (at least T4, T5, T6 and T7), and the acceptance table. The count of 28 templates does not change. The measured heights in R8 are orientation; say that the page is now a little longer, and do not invent new figures.
- **The build order.** `QUANTUM_SPY_BASE_COST` is still 102 in the code. The text must be tested against the constant, so that it is right whichever is merged first.
- **`analyzer.md`, edge case 8:** detection can no longer reach 100 by reconnaissance. Say what is true now. If ordinary play cannot bring about the state, say so and keep the rule for a state set directly. Check T19 and T35, and that the spy's block may now end with a suppression line.
- **`internal_security.md`, edge case 11:** the teleport with detection already 100 is no longer possible after reconnaissance. Name a way that still exists, such as a first miss against a threat, after checking it against the spec's own rules, and correct the reference to `reconnaissance.md` R7. Say that a teleport brings a new signal, so any suppression is gone.
- **`archive.md` and `hunters.md`:** check them. Change only what is wrong or misleading now, such as a seed recipe that includes a detection draw of the spy. If nothing is, leave the file as it is and say so in the report.
- Keep existing test numbers and give new tests new numbers at the end.

## Done when
- `field_manual.md` has the two texts above word for word, and no number in a template is typed.
- The tests of `field_manual.md` name four numbers wherever they named three, and one test fills `SourcesNote` with a number other than 51 and gives the exact result.
- Each new statement of the manual has a row that names the rule it rests on. A rule that another order is writing is named by its file and subject.
- `git grep -n "Oddities kept for now" -- hub/specs/field_manual.md` finds nothing.
- No passage in the five files says or implies that a Quantum Spy or a Stealth Probe can raise detection, except where it describes the prototype or the change.
- The six shapes are still said to be in view when the manual opens at 1280×720.
- No rule of the analyzer, internal security, the archive or Hunters has changed.
- The report lists every test number changed or added, by file.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
