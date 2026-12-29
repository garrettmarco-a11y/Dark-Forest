# Order 166: Revise the wording in archive.md, internal_security.md, research_and_upgrades.md and weapons.md

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/archive.md, hub/specs/internal_security.md, hub/specs/research_and_upgrades.md, hub/specs/weapons.md

## Goal
The four specs of the rules use the texts of Stage 6b: one name for each thing, `res` for costs, and no `.0` after a whole number. No rule and no balance number changes.

Read first: `hub/roadmap.md`, Stage 6b, the acceptance line "One name for each thing, said once"; `hub/decisions.md`, "After the Stage 6 playtest"; the sections named below; `scripts/sim/archive.gd`, `internal_security.gd` and the texts in `balance.gd`.

## Scope
- `hub/specs/archive.md`, `hub/specs/internal_security.md`, `hub/specs/research_and_upgrades.md`, `hub/specs/weapons.md`

Other orders of this plan revise `main_screen.md`, `turn_and_endings.md`, `known_worlds.md`, `console_theme.md` and others at the same time. Do not touch them.

## What to change
**Everywhere:** a number shown to the player has one decimal at most, and a trailing `.0` is dropped: 102, 65.6.

**`archive.md`**
- The log line `No action taken. Signal logged to archive.` becomes `No action taken.`, in R6, the examples, the table of texts and the tests. The signature is still catalogued as before.
- Where an example shows the log as the screen gives it, use the new form: a heading `Turn 6` over that turn's lines.

**`internal_security.md`**
- The meter is Internal Stability everywhere and shows only `{n}%`. The word loyalty goes, in the tooltip of the Secret Police too: `slower stability decay`, with the note in the answered question about it corrected to match.
- R14 and the section on what the player sees: the Defense Status block and its lines are gone. The facts stand in the detail lines of the buttons: `75 res · level 0 / 3`, `150 res · inactive` or `150 res · active`, `50 res · 1 team`, `100 res`, `250 res`; and `Decoys: {n}` as one line of its own. `main_screen.md` owns these texts, so give them once and refer to it.
- R5, the penalty line: a whole number loses its `.0`, so `Low internal stability increased detection level by 1!`, while `by 1.9!` stays. Keep the exact rounding rule that is there now and drop the `.0` from its result. Say what happens to a penalty that is shown as `0.0` today. Correct the tests that compare the text with the prototype's, and say how they compare now.
- Prices in tooltips use `res`.

**`research_and_upgrades.md`**
- The description of Emergency Teleport in the tree ends `at a loyalty cost.` It becomes `at a cost in internal stability.`
- `Income: +7.0 res.` in a test becomes `Income: +7 res.`. `Price: {price} resources` becomes `Price: {price} res`.
- R11: the states and their conditions stay, `CANNOT_AFFORD` and `AVAILABLE` included. Where the file says what a button shows, refer to `main_screen.md`, which now shows no text for those two.

**`weapons.md`**
- R14 and its tests: `Cost: {cost} res`, with the discount in brackets as now, for the weapons and for the emergency collapse.
- Other sentences about resources, such as those that explain a rule or a refusal line like `Not enough resources for ...`, stay as they are. Resources is still the name of the currency; `res` is its unit after a number that is a cost.

**In each file:** name the existing tests in `tests/`, and the constants or texts in `scripts/sim/`, that change with it, so that a builder finds them. Tests of the interface are named in `main_screen.md` and need not be listed. The Stage 5 replay has recorded lines in the old wording; `turn_and_endings.md` says how its test handles them, so only refer to it.

## Done when
- A search of the four files finds no `Signal logged to archive`, no `loyalty` in any case, no `Defense Status`, no `+7.0 res` and no `Cost: ` followed by a value and `resources`, except where a file names the prototype's or the former wording as such.
- Every changed log line is given with its exact new text in the rule, in the table of texts if the file has one, and in its tests.
- The report lists each log line and text that changes, old and new, with the script that holds it, and says that no rule, chance or price changed.
- The checks of the top-level README pass, with their output in the report.
- Only the four files are changed.
