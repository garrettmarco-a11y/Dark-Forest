# Order 150: Revise field_manual.md: an entry that explains known worlds

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
`field_manual.md` has a short section on known worlds that tells a player what happens to a civilization left alone, with its numbers read from `scripts/sim/balance.gd`.

Read first: Stage 6 in `hub/roadmap.md`; "Worlds that remember" in `hub/decisions.md`; `field_manual.md` in full; `scripts/ui/field_manual.gd`; `tests/test_field_manual.gd`.

## Scope
Only `hub/specs/field_manual.md`. Four other orders of this plan run at the same time: one writes the new `known_worlds.md`, the others revise `turn_and_endings.md` with `hunters.md`; `archive.md`, `weapons.md` and `signals.md`; and `main_screen.md` with `console_theme.md`. Do not touch those. Refer to `known_worlds.md` for the rules by its name, without rule numbers, since it is being written now.

## Settled for all five orders
- **Constants** in `scripts/sim/balance.gd`: `KNOWN_WORLD_GROWTH_CHANCE` (0.10), `KNOWN_WORLD_SHOUT_DETECTION` (1), `KNOWN_WORLD_RETURN_CHANCE` (0.20), `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` (1.25).
- A civilization that is left alone goes on the list of known worlds: after taking no action, after waiting out a failed strike, and after an emergency collapse that misses. Natural sources, Hunters and anomalies do not.
- **Only threats develop and return.** The stages are emerging, developing and advanced. Each turn a threat moves up one stage with chance 0.10. A harmless world stays quiet for the whole run. While a world is quiet, nothing tells the two apart.
- When a turn would bring an ordinary signal and there is a living threat on the list, one of them returns instead with chance 0.20.
- From developing on, a strike costs 1.25 times as much. An advanced world is powerful, and adds 1 detection every turn until it is destroyed.
- Taking no action on a returning world makes no new threat; the world stays on the list.
- The play screen has a panel with the heading `Known Worlds`. The readout of a returning world gives its designation, the turn it was first logged and its stage.

## What to revise
- **A new rule and section** after the three sources: the heading `Known worlds` and at most five short texts, each with a key that is also its node's name, all beginning with `Worlds`. They say: what goes on the list; that only threats develop and return, and that a quiet world gives no sign of which it is; how often a world develops and returns; what each stage changes for a strike and for detection; and that a return is a second chance at a higher price. Write the final words, in the plain style of the present texts.
- **R3:** the four new numbers. A chance is shown as a whole percentage and the multiplier as the percentage it adds, so today 10, 20 and 25, and the detection as 1. State the placeholder of each, how it is worked out from its constant (rounded, so that no error of a float shows), and that `numbers()` returns the shown values. The sentence that says all numbers are constants shown as they are must be corrected. No digit and no number written as a word stands in a typed text, and each sentence stays correct English for any value.
- **R7 and "All texts":** the count of entries in `templates()`, and which key goes to which node.
- **R8:** the new nodes in the tree, their font sizes and looks (a heading like the others, running text like the others, no variation), and the measured height of the page at the three window sizes, taken in a trial that is not committed. All six shapes stay in view when the manual opens at 1280x720.
- "What the player sees and does", "What each statement rests on" with a row for each new statement, edge cases, tests, a table "Stage 6 acceptance", and points for a person.
- **Order of building:** the constants exist only once the rules of Stage 6 are built, so the manual's entry is built after them. Say so.
- List the existing tests that must change, with the reason, such as the number of texts and of numbers.
- Open question 7 says that the manual describes only shapes, colors, the analyzer and the sources. Correct it.
- An open question with its default: should the manual say outright that only threats return? Default: yes, as `hub/decisions.md` calls a return honest information.

The manual still knows nothing of the run. It shows no list of the player's worlds.

If a settled point contradicts the roadmap or `hub/decisions.md`, those win: write it their way and say so in the report.

## Done when
- Every new text is given in full with its placeholders, and once more as it reads today.
- No new text holds a digit or a number written as a word.
- Every new statement has a row that names the spec it rests on, and none contradicts the settled points.
- The tests check each new number by changing the value passed to `fill` and by comparing `numbers()` with `Balance`.
- The number of entries of `templates()` in the spec equals the number of texts listed.
- The trial confirms that the six shapes are in view at 1280x720 when the manual opens, and the report gives the height of the page.
- The checks in the top-level README pass, with their output in the report.
- No other file is changed.
