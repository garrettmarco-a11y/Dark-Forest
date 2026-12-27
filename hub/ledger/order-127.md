# Order 127: Revise research_and_upgrades.md, turn_and_endings.md and main_screen.md for the quiet spy that suppresses

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/research_and_upgrades.md, hub/specs/turn_and_endings.md, hub/specs/main_screen.md

## Goal
The three specs agree with the Quantum Spy of Stage 4b: base cost 51, no effect on detection, two upgrades that give effectiveness only, and a suppression line in its intel block.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout"), Stage 4b in `hub/roadmap.md`, and the passages of the three specs that mention the spy, reconnaissance, weapon costs, the detection multiplier or detection at 100.

## Scope
Only `hub/specs/research_and_upgrades.md`, `hub/specs/turn_and_endings.md` and `hub/specs/main_screen.md`. Another order of this plan revises `reconnaissance.md` and `weapons.md`, and a third revises `field_manual.md`, `analyzer.md`, `internal_security.md`, `archive.md` and `hunters.md`. Do not touch those. Until they are merged they still describe the old spy; follow the list below and not their old text.

## Settled for all three orders
- `QUANTUM_SPY_BASE_COST` is 51. The formula and Spy Logistics (-18%) are unchanged. At distance 50 the spy costs 102, or 83.64 with Logistics.
- On an ordinary signal a Quantum Spy makes exactly one draw, its hit roll. It never changes detection: not on a success, not on a failure, not against a powerful target, with or without upgrades.
- After a successful spy the signal is suppressed until the next signal arrives. It is worked out from the spy's state and the signal; no new field is kept. A strike on a suppressed target, the emergency collapse included, makes no detection draw and adds no detection when it succeeds. Nothing else about a strike changes, and a miss costs what it did.
- A failed spy suppresses nothing. A Hunter and a hive mind are never suppressed. With Advanced or Singularity the spy can still succeed against a hive mind at 10% or 30%, as now; its intel is then shown without the suppression line.
- Advanced and Singularity keep their prices, prerequisites and effectiveness (+10 and +20) and have no `detection_multiplier`. The spy's detection multiplier is always 1.0.
- The new tooltips, exactly:
  - Advanced: `Enhanced quantum arrays: +10% effectiveness, sharper intel.`
  - Singularity: `Singularity emitters: +20% effectiveness (stacks), elite suppression.`
- The last line of the spy's block when the target is suppressed, exactly: `Tech suppression: target suppressed — strikes on this signal add no detection`. The label is `Tech suppression`. The spy's plain values have the key `suppression`: the text after the label, or `""` when there is no such line.
- The Stealth Probe is unchanged. There is no new log line.

## What to revise
- **`research_and_upgrades.md`:** the upgrade table; the two tooltips; the tables of combined values in R10 (each combination, every upgrade owned, and the rolled increase, which loses the spy's row); R12 and edge case 17 (Improved Cloaking now matters for the two strikes only, not for the spy); any example of rounding that uses the spy, replaced by a strike with its numbers worked out; edge case 16 and open question 5, since "suppression" is now a rule of the spy itself, though Singularity adds nothing to it. In T24 drop the spy's part and keep a case that catches dropping the fraction too early. T28 needs failed strikes only. Check every other test that reads the upgrade data, the multipliers or the tooltips.
- **`turn_and_endings.md`:** no reconnaissance weapon can take detection to 100 any more. Correct R5, the paragraph "Detection at 100 without an ending", R6, edge cases 2 and 14, difference 4 and open question 10, and name only ways that still exist. T53 can no longer reach 100 with a spy: keep its number, set detection to 100 directly before the wrong answer, and say so. Add a test in which the spy leaves detection at 95, on a success and on a failure, as T61 does for the probe. Correct the spy's price in the purchases of T19. Where the text lists the rolls of a turn or an action, a strike on a suppressed target makes no detection roll. Step 2 of the turn clears the suppression with the intel; say so and test it.
- **`main_screen.md`:** R4 and its table of colors and labels gain the suppression line: a bold label like the others and no color of its own. Edge case 7 (a spy takes detection to 100) can no longer happen: keep its number and say what is true now. T7 has the new line in the spy's block; T12 shows `Cost: 102.0 resources`. Check T11, T15, T16, T42, T51, T64 and every other test that presses the spy or states an amount of resources, detection or a seed recipe after it. Check that the blocks still fit where the spec says that they are visible at 1280×720; if the extra line changes that, say what the player sees. The owner's look list says that the spy, too, leaves the detection meter where it was.
- Keep existing test numbers and give new tests new numbers at the end.
- Record the change under the differences from the prototype in each file that has such a list.
- The screen gets no new node or button.

## Done when
- The rows for Advanced and Singularity have no detection multiplier, and their tooltips are the two texts above, word for word, without the word "detection".
- No table or test in the three files gives the Quantum Spy a rolled detection increase or a multiplier other than 1.0, except where the text describes the prototype or the change.
- No passage in the three files says or implies that a Quantum Spy can raise detection or take it to 100.
- `git grep -nE "\b(204|167\.28)\b" -- hub/specs/research_and_upgrades.md hub/specs/turn_and_endings.md hub/specs/main_screen.md` finds no cost of the spy.
- `main_screen.md` has a test that the suppression line is in the readout after a successful spy, and that it is absent before it, after a failed spy and on the next signal.
- The balance table in `turn_and_endings.md` R10 is unchanged, and the text still says that neither policy uses reconnaissance.
- Every price of an upgrade, and every number for the Stealth Probe, the strikes and Improved Cloaking on a target that is not suppressed, is the same as before.
- The report lists every test number changed or added.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
