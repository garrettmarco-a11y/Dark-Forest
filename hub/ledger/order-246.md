# Order 246: Bring the other specs into line with Stage 8b: no stability loss, and a roll after a harmless hit

- Type: spec
- Maker: analyst-1

# Order: Bring the other specs into line with Stage 8b: no stability loss, and a roll after a harmless hit

- Type: spec
- Spec: hub/specs/internal_security.md, turn_report.md, known_worlds.md, signals.md and the others in scope

## Goal
No spec outside `weapons.md`, `turn_and_endings.md` and `field_manual.md` says anything that Stage 8b makes untrue, and the tests they own are ready for the code order.

Read first: `hub/roadmap.md` Stage 8b; `hub/decisions.md`, "A strike that is seen"; `scripts/sim/strikes.gd`; `hub/ledger/order-231.md` for how this was done in Stage 8.

## Scope
These files in `hub/specs/`, each changed only where it has to be:
- `internal_security.md`, `turn_report.md`, `known_worlds.md`, `signals.md`, `archive.md`, `reconnaissance.md`, `main_screen.md`, `hunters.md`, `anomalies.md`, `research_and_upgrades.md`, `analyzer.md`, `galactic_map.md`, `console_theme.md`, `scope.md`, `title_screen.md`, `music.md`

Three other orders revise `weapons.md`, `turn_and_endings.md` and `field_manual.md` at the same time. Do not touch those.

## Shared contract (the same in all four spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `STRIKE_HARMLESS_THREAT_CHANCE` is new, 0.5. `STRIKE_HARMLESS_STABILITY_LOSS` is removed, with its log line `Internal stability fell — possible false positive.` No other number of the rules changes.
- **The rule.** When a Relativistic Strike, a Dimensional Collapse or an emergency collapse hits a civilization that is not a threat and not a Hunter, and the target is not suppressed by a Quantum Spy, one roll `rng.randf() < STRIKE_HARMLESS_THREAT_CHANCE` is made. If it succeeds, the latent threats rise by 1 and a second log line follows. Internal stability does not change.
- **Its place:** after the salvage roll and its payment, and after the line on limited strategic value, before any roll of the next turn. It is the last roll of the strike.
- **No roll and no threat from this rule:** a hit on a threat, on a Hunter (also one that is a civilization), on a natural source or on a suppressed target, and any miss.
- **Unchanged:** the line `Strike confirmed technosignature, but post-action review suggests limited strategic value.`; cost, chance to hit, detection, traces and salvage; Wait It Out with its rolls, also for a harmless civilization; the texts of the turn report.
- **Owners:** `weapons.md` owns the rule and the words of the new log line. The other specs refer to that line and do not quote it. `turn_and_endings.md` owns the order of draws over a whole turn, the balance check and the replay. `field_manual.md` owns the manual's words.
- **Tests that change** are listed by the spec that owns the test, which is the one whose numbered test it carries out. A failing test owned by another spec is only named in the report.

## What to change
- **`internal_security.md`:** striking a harmless civilization is no longer a cause of lost stability. Correct the list of what `weapons.md` owns, the table of causes, and every sentence or test that counts it.
- **`turn_report.md`:** the sentence that explains `HIT_HARMLESS` by the words "possible false positive". The report needs no new line: after a harmless hit it already shows a rise of the latent threats. Say so, and add a numbered test for a harmless hit with a rise and one without. Its present tests that hit a harmless civilization (T2 and T22 among them) must fix the new roll.
- **`reconnaissance.md`:** what suppression does for a later strike now includes that a harmless hit is not seen. Correct the sentences and edge cases that list its effects. Do not change the text of any readout line.
- **`signals.md`:** the list of constants after R7 says that `STRIKE_HARMLESS_STABILITY_LOSS` stays 5. Bring it into line.
- **`known_worlds.md` K34:** the six measured games strike harmless civilizations, so their values move. Mark every value that the new build has to give `PENDING: after the code order for the Stage 8b rule`. State that the code order measures the same six games and puts the values into `GAMES_THAT_SPARE_NOTHING` in `tests/test_known_worlds_runs.gd`, and that a later spec order fills in the table. Keep the rule for replacing a seed. The games stay those of the fixed and the sensible policy.
- **All files in scope:** search for "harmless", "false positive", "stability", "strategic value", `STRIKE_HARMLESS` and every list of what raises the latent threats. Search also for tests that hit a harmless civilization and then count draws or go on to the next turn.
- In each spec that owns tests that must change, a short table "Existing tests that change for Stage 8b", with the file and name of each test and what it becomes.

A temporary copy with the rule built shows which tests fail; use it to check the tables. Commit nothing of it.

## Done when
- A search of the files in scope finds no sentence, example or test that is untrue under the shared contract, except where it is called earlier.
- Every test that fails in a copy with the rule built is in a table of one of the files in scope, or is named in the report with the spec that owns it.
- No draft figure stands in the K34 table.
- No rule, number or text of the game is changed beyond the shared contract.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- The report lists each file in scope and says what was changed in it, or that nothing had to be.
- Only files in scope are changed, and the checks in the top-level README pass.
