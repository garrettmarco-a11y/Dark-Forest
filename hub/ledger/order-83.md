# Order 83: Revise main_screen.md for Stage 3, and check the remaining specs against it

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/main_screen.md, hub/specs/weapons.md, hub/specs/reconnaissance.md, hub/specs/analyzer.md, hub/specs/signals.md, hub/specs/scope.md

## Goal
`main_screen.md` agrees with the three rules of Stage 3, and nothing in `weapons.md`, `reconnaissance.md`, `analyzer.md`, `signals.md` or `scope.md` contradicts them.

Read first: `hub/decisions.md` ("The oddities, settled"), Stage 3 in `hub/roadmap.md`, `main_screen.md` in full, and the passages of the other five that mention decoys, Hunters, the secret police, stability, the ending check or resources of 0.

## Scope
Only the six files named above. The last five may need little or no change; name in the report each one left as it was. Other orders of this plan revise `hunters.md`, `internal_security.md`, `turn_and_endings.md`, `research_and_upgrades.md`, `anomalies.md` and `archive.md`. Until they are merged those files still describe the old rules; follow the list below and not their old text.

## Settled for all orders of this plan
- **Endings:** five: Mission Complete, Detected, Universe Collapse, First Contact, A New Path. The prototype's ending for resources below 0 is gone everywhere. The ending check has three conditions: threats, detection, universe stability. Resources still never go below 0.
- **The decoy** is spent at the start of the turn on which a Hunter's countdown runs out, before the new signal is chosen. The Hunter is gone, `A decoy was destroyed, saving you from the Hunter's attack!` is logged on the new turn's number, detection does not change by it, and a new ordinary signal or anomaly comes on the scope. The usual arrival roll later in that turn can bring a new Hunter. With no decoy the game ends as Detected.
- **A strike that hits a Hunter** destroys it, with or without decoys, and spends none.
- **Secret police:** stability goes on falling by 0 or 1 a turn from turn 2, one draw `rng.randi_range(0, 1)`. Without them it is 1 to 3 as before.
- The screen gets no new node, label, button or colour. The existing decoy line keeps its words and its cyan.

## What to revise
- **`main_screen.md`:** the number of endings and T32 (reach each of the five); any test that plays turns with the secret police active or fixes a seed across such a turn; the hand-played checks near the end of the file, if they mention any of the three rules.
- **New tests in `main_screen.md`**, each with a way to fix its outcome and an exact result:
  - a Hunter with 1 turn remaining, Advanced Decoys owned and 1 decoy; press Do Nothing, with a seed found by result so that no new Hunter and no anomaly comes. The panel title is that of an ordinary signal, `Decoys Available: 0`, the log has the decoy line and no FAILURE line, `GameOver` is hidden, and the scope no longer has the red alert theme;
  - the same with no decoy: the message `Detected`;
  - a Hunter struck and destroyed with 2 decoys owned: `Decoys Available: 2` afterwards.
  Set the state so that no other rule changes detection, and say how.
- **The other five files:** correct only what the settled list makes wrong. `Analyzer exhausted on this signature.` is an analyzer message and stays.
- Keep existing test numbers and give new tests new numbers at the end.

## Done when
- `git grep -niE "resources exhausted|RESOURCES_EXHAUSTED|EXHAUSTED_RESOURCES|exhausted your resources|six endings"` finds nothing in the six files.
- T32 of `main_screen.md` names five endings.
- The three new tests exist.
- No passage of the six files says that a strike on a Hunter spends a decoy, that a decoy keeps a Hunter on the scope, or that the secret police stop the decay, except where it describes the prototype.
- The node tree, the labels and every number of the six files are the same as before.
- The report has one line for each of the six files: what was searched for, and what changed or that nothing needed to.
- The report lists every test number changed or added.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
