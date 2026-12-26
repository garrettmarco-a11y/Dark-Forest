# Order 75: Revise research_and_upgrades.md, turn_and_endings.md and main_screen.md for the quiet, cheap probe

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/research_and_upgrades.md, hub/specs/turn_and_endings.md, hub/specs/main_screen.md

## Goal
The three specs agree with the Stealth Probe of Stage 2b: base cost 30, no effect on detection, and two upgrades that give effectiveness only.

Read first: `hub/decisions.md` ("Reconnaissance and the intel readout"), Stage 2b in `hub/roadmap.md`, and the passages of the three specs that mention the probe, reconnaissance, weapon costs or the detection multiplier.

## Scope
Only `hub/specs/research_and_upgrades.md`, `hub/specs/turn_and_endings.md` and `hub/specs/main_screen.md`. Another order of this plan revises `reconnaissance.md` and `weapons.md`; do not touch those. Until it is merged they still describe the old probe; follow the list below and not their old text.

## Settled for both orders
- `STEALTH_PROBE_BASE_COST` is 30. The formula and Probe Logistics (-18%) are unchanged. At distance 50 the probe costs 60, or 49.2 with Logistics.
- On an ordinary signal a Stealth Probe makes exactly one draw, its hit roll. It never changes detection: not on a success, not on a failure, not against a powerful target, with or without upgrades.
- `STEALTH_PROBE_DETECTION_CHANCE` and `STEALTH_PROBE_DETECTION` no longer exist.
- Cloaked and Phantom keep their prices, prerequisites and effectiveness (+8 and +15) and have no `detection_multiplier`. The probe's detection multiplier is always 1.0, and no `Detection on use` line is ever shown for it.
- The new tooltips, exactly:
  - Cloaked: `Masked probes: +8% effectiveness, improved survey intel.`
  - Phantom: `Phantom profile: +15% effectiveness (stacks), deep recon intel.`
- The Quantum Spy's cost, odds and detection are unchanged.

## What to revise
- **`research_and_upgrades.md`:** the upgrade table, the two tooltips, the tables of combined values in R10 (each combination, every upgrade owned, and the rolled increase, which loses the probe's row and the base 8 columns), and R12 with edge case 17 (Improved Cloaking now matters for the spy and the strikes, not for the probe). Edge case 9 uses Cloaked as its example of rounding: replace it with an upgrade that still reduces detection, and work the numbers out. In T24 replace the parts for base 8 and for the probe, and keep a case that catches dropping the fraction too early. T28 needs a failed spy or strike, not a probe. Check every other test that reads the upgrade data, the multipliers or the tooltips. Record the change under the differences from the prototype.
- **`turn_and_endings.md`:** wherever reconnaissance can take detection to 100 (R5, R6, edge cases 2 and 14, open question 10), it is now the Quantum Spy only. T53 must use the Quantum Spy: from detection 95, against a hostile and powerful target, a success adds 30 and a failure 20. Add a case in which a probe from detection 95 leaves it at 95.
- **`main_screen.md`:** T12 shows the probe at `Cost: 60.0 resources`. In T42, at distance 50 with 70 resources left, the probe is still affordable, so after the first press both the Stealth Probe and the Retrieval Team stay enabled. Edge case 7 concerns the spy only. Check T11, T15, T51 and every other test that presses the probe or states an amount of resources after it.
- Keep existing test numbers and give new tests new numbers at the end.
- The screen itself does not change: no new node, label or line.

## Done when
- The rows for Cloaked and Phantom have no detection multiplier, and their tooltips are the two texts above, word for word, without the word "detection".
- No table or test in the three files gives the Stealth Probe a rolled detection increase or a detection multiplier other than 1.0, except where the text describes the prototype or the change.
- No passage in the three files says or implies that a Stealth Probe can raise detection.
- T53 of `turn_and_endings.md` reaches detection 100 with the Quantum Spy, and a test shows that the probe leaves 95 at 95.
- T12 and T42 of `main_screen.md` have the new cost and the new set of enabled buttons, with the arithmetic checked in the report.
- The balance table in `turn_and_endings.md` R10 is unchanged (fixed: 5 won, 195 detected; sensible: 90 won, 110 detected), and the text still says that neither policy probes.
- Every price, and every number for the Quantum Spy, the strikes and Improved Cloaking, is the same as before.
- The report lists every test number changed or added.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
