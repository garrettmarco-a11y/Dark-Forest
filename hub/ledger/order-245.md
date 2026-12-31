# Order 245: Revise field_manual.md: destroying a harmless civilization can be seen

- Type: spec
- Maker: analyst-1

# Order: Revise field_manual.md: destroying a harmless civilization can be seen

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
The field manual's spec tells the player why striking a harmless civilization is a mistake: the strike may be seen, and that can add a latent threat.

Read first: `hub/roadmap.md` Stage 8b; `hub/decisions.md`, "A strike that is seen"; `field_manual.md` R3, R7, R7c, R7d, R8, "What each statement rests on", its tests and open questions; `scripts/ui/field_manual.gd`; `scenes/field_manual.tscn`; `tests/test_field_manual*.gd`.

## Scope
- `hub/specs/field_manual.md` only. Three other orders revise other specs at the same time.

## Shared contract (the same in all four spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `STRIKE_HARMLESS_THREAT_CHANCE` is new, 0.5. `STRIKE_HARMLESS_STABILITY_LOSS` is removed, with its log line `Internal stability fell — possible false positive.` No other number of the rules changes.
- **The rule.** When a Relativistic Strike, a Dimensional Collapse or an emergency collapse hits a civilization that is not a threat and not a Hunter, and the target is not suppressed by a Quantum Spy, one roll `rng.randf() < STRIKE_HARMLESS_THREAT_CHANCE` is made. If it succeeds, the latent threats rise by 1 and a second log line follows. Internal stability does not change.
- **Its place:** after the salvage roll and its payment, and after the line on limited strategic value, before any roll of the next turn. It is the last roll of the strike.
- **No roll and no threat from this rule:** a hit on a threat, on a Hunter (also one that is a civilization), on a natural source or on a suppressed target, and any miss.
- **Unchanged:** the line `Strike confirmed technosignature, but post-action review suggests limited strategic value.`; cost, chance to hit, detection, traces and salvage; Wait It Out with its rolls, also for a harmless civilization; the texts of the turn report.
- **Owners:** `weapons.md` owns the rule and the words of the new log line. The other specs refer to that line and do not quote it. `turn_and_endings.md` owns the order of draws over a whole turn, the balance check and the replay. `field_manual.md` owns the manual's words.
- **Tests that change** are listed by the spec that owns the test, which is the one whose numbered test it carries out. A failing test owned by another spec is only named in the report.

## What the spec must say
- **A new text in R7d,** "What marks a threat", with its key, its place among the others and its exact words. It says three things: destroying a harmless civilization can add a latent threat, because the strike may be seen; a strike on a target that a Quantum Spy has suppressed is not seen and adds none; destroying a harmless civilization costs no internal stability.
- **No percentage by default,** since R7d gives no numbers. If you find that a number is needed, it is a placeholder read from `scripts/sim/balance.gd` as in R3, never typed.
- **The manual's present words.** Go through every other text and say whether it stays true: at least `SourceSpy`, `ThreatsNoAction`, `ThreatsCertain`, `WorldsListed` and those of R7c. Change one only if it became untrue or would contradict the new text. R7d and "All texts" now say that the manual does not speak of internal stability; bring that into line, and use the meter's name on the screen, Internal Stability.
- **What the words rest on:** a row for each statement in "What each statement rests on".
- **Counts and layout:** the number of entries of `templates()`, the table of where they go, the node tree of R8, and any height or scroll figure that follows from one more text.
- **Building:** the texts are built after the rule is merged. Say so where R3 says it for Stage 8.
- **Tests:** numbered tests for the exact text and its place; for the statement being true of the rule (over fixed seeds, a harmless hit adds a threat in some games and not in others, a suppressed one in none, and stability is unchanged in all); and for any number coming from `balance.gd`. A table "Existing tests that change for Stage 8b", and a Stage 8b acceptance table.
- An entry under "For a person to look at", and choices left open under "Open questions" with a default.

## Done when
- The Stage 8b acceptance line on the field manual is covered, statement by statement, by a text and a numbered test.
- Every text of the manual is true under the shared contract, and the new text contradicts none of them.
- The number of entries, the node tree and the table of where the texts go agree with each other.
- No formula, score or limit appears in a text of the manual.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/field_manual.md` is changed, and the checks in the top-level README pass.
