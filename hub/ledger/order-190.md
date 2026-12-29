# Order 190: Revise field_manual.md: an entry that explains the galactic map

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
The field manual has a short entry on the galactic map: how to open it, what the chart is, what each mark means and what the map does not tell.

Read first: Stage 7 in `hub/roadmap.md`; "The galactic map" in `hub/decisions.md`; `field_manual.md`, above all R1, R3, R7a, R8 and "What each statement rests on"; `scripts/ui/field_manual.gd`; the tests in `tests/` whose names begin with `test_field_manual`.

## Scope
Only `hub/specs/field_manual.md`. Four other orders of this plan run at the same time and write `galactic_map.md` with `console_theme.md`, and revise `signals.md`; `known_worlds.md` with `weapons.md` and `turn_and_endings.md`; and `main_screen.md`. Do not touch those files.

## Settled for all five orders
- The map is opened during a run by the button `Map` beside `Field Manual` and by the key M, and closed by its Close button, M or Escape. Opening it does not end the turn or change anything.
- The listening post is at the centre. Rings mark the distance. The sectors are named like a compass, with N at the top, and the readout names the sector of a signal.
- The marks: a quiet known world; a world that has returned, colored by the stage it last showed; a destroyed known world; a world struck on first contact, small and dim; the signal now on the scope; a Hunter with its turns left, which comes closer to the centre each turn.
- The signal's mark is stretched along its bearing over the estimated range until a successful Stealth Probe or a right answer on the analyzer verifies the range. Then it is a sharp mark. The Quantum Spy does not verify it.
- A world stands at the distance at which it was last read, which may be a little off.
- A quiet world looks the same whether or not it is a threat. Natural signals that were left are not on the map. Nothing can be done to a world from the map.

## What to write
- A new rule beside R7a: a heading and a few short paragraphs, with the exact text and a key for each, placed after "Known worlds".
- The texts follow R3: no typed digit and no number word. The entry needs no number: say that the rings mark equal steps of distance and that the sectors are named like a compass. Do not add a placeholder for the rings.
- Describe the marks by meaning and not by shape or color name, since `galactic_map.md` is being written at the same time and the map has a legend. Tell the player that the legend shows each mark and that pointing at a mark shows a line about it.
- Check whether any present text of the manual becomes untrue or incomplete, above all those on the probe, the analyzer and known worlds, and revise it if so. The sentence on what the probe and the analyzer reveal stays about the readout.
- R1, R8, the numbers, "What each statement rests on" and the edge cases. Measure the height of the new entry in a temporary copy at 1280x720, not committed.
- Tests, numbered: the new keys are there once, in order and letter for letter; the search for digits and number words covers them; the entry can be reached by scrolling at 1280x720. List the existing tests that must change. Add "Stage 7 acceptance" to the mappings.

## Done when
- The entry has at most five paragraphs under its heading, each with its exact text and key.
- Each sentence has a row in "What each statement rests on" that names the roadmap line, the decision or the spec behind it.
- No text holds a digit or a number word.
- Open questions list each choice made, with its default.
- The checks of the top-level README pass, with their output in the report.
- Only `hub/specs/field_manual.md` is changed.
