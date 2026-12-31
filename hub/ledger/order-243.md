# Order 243: Revise weapons.md: a strike on a harmless civilization may be seen, and costs no stability

- Type: spec
- Maker: analyst-1

# Order: Revise weapons.md: a strike on a harmless civilization may be seen, and costs no stability

- Type: spec
- Spec: hub/specs/weapons.md

## Goal
`weapons.md` describes the rule of Stage 8b: a confirmed strike on a harmless civilization may add a latent threat because it was seen, and it no longer costs stability.

Read first: `hub/roadmap.md` Stage 8b; `hub/decisions.md`, "A strike that is seen"; `weapons.md` R8 to R13, R15, R17, the worked runs, numbers, edge cases, tests and open questions; `scripts/sim/strikes.gd`, `scripts/sim/sector_traces.gd`, `scripts/sim/balance.gd`; `tests/test_strikes.gd`, `tests/test_sector_traces.gd`, `tests/test_balance.gd`.

## Scope
- `hub/specs/weapons.md` only. Three other orders revise other specs at the same time.

## Shared contract (the same in all four spec orders of this plan; do not change it)
- **Constants** in `scripts/sim/balance.gd`: `STRIKE_HARMLESS_THREAT_CHANCE` is new, 0.5. `STRIKE_HARMLESS_STABILITY_LOSS` is removed, with its log line `Internal stability fell — possible false positive.` No other number of the rules changes.
- **The rule.** When a Relativistic Strike, a Dimensional Collapse or an emergency collapse hits a civilization that is not a threat and not a Hunter, and the target is not suppressed by a Quantum Spy, one roll `rng.randf() < STRIKE_HARMLESS_THREAT_CHANCE` is made. If it succeeds, the latent threats rise by 1 and a second log line follows. Internal stability does not change.
- **Its place:** after the salvage roll and its payment, and after the line on limited strategic value, before any roll of the next turn. It is the last roll of the strike.
- **No roll and no threat from this rule:** a hit on a threat, on a Hunter (also one that is a civilization), on a natural source or on a suppressed target, and any miss.
- **Unchanged:** the line `Strike confirmed technosignature, but post-action review suggests limited strategic value.`; cost, chance to hit, detection, traces and salvage; Wait It Out with its rolls, also for a harmless civilization; the texts of the turn report.
- **Owners:** `weapons.md` owns the rule and the words of the new log line. The other specs refer to that line and do not quote it. `turn_and_endings.md` owns the order of draws over a whole turn, the balance check and the replay. `field_manual.md` owns the manual's words.
- **Tests that change** are listed by the spec that owns the test, which is the one whose numbered test it carries out. A failing test owned by another spec is only named in the report.

## What the spec must say
- **R8:** the table "The rolls of one strike, complete" gets the new roll as its last row, with its condition.
- **R9, case 2, item 4:** the rule above in place of the stability loss, with the exact words of the second log line. It says that the strike was seen and that strategic risk has increased, in the voice of the other log lines, and it must differ from every existing line. Say that nothing is logged when the roll fails or is not made.
- **Suppression:** say in R9 that a suppressed strike is not seen, and use the same test of suppression as the rest of the spec. Correct any sentence that says what suppression does and does not prevent.
- **R11:** Wait It Out is unchanged. Bring the paragraph on why it keeps its roll for a harmless civilization into line.
- **R13:** state that the added threat counts before the endings are checked.
- **R15 and "What the player sees and does":** the look of the new line, the loss of the old one, and a sentence for the player on what a wrong strike risks.
- **Numbers:** the new constant in, the old one listed as removed, as the spec did for earlier removed constants.
- **Edge cases:** internal stability near 0 is untouched; one latent threat left and a harmless hit; a harmless hit into a warm sector (the order of all log lines); a hive mind, which cannot be suppressed.
- **Worked runs and every example** that hits a harmless civilization redone.
- **Tests:** numbered tests for: the roll made and a threat added; the roll made and none added; no roll for a threat, a Hunter, a suppressed target, a natural source and a miss, checked by `rng.state`; all three kinds of strike; stability unchanged; the order of the log lines; the value of the new constant; the old constant not defined; a statistical test of the share.
- A table "Existing tests that change for Stage 8b" with the file and name of each test this spec owns and what it becomes. Look also at tests that hit a harmless civilization and then go on to the next turn, since later draws move. A temporary copy with the rule built shows which tests fail. Commit nothing of it.
- A table that maps the Stage 8b acceptance lines this spec owns to rules and tests.
- Choices left open go under "Open questions" with a default.

## Done when
- Each Stage 8b acceptance line about the strike, stability, suppression, the log, what stays unchanged, waiting it out and the new constant is covered by a rule and a numbered test.
- No sentence still says that striking a harmless civilization costs stability, except where it is called earlier.
- The exact words of the new log line stand in one place in R9, and every other mention agrees with them.
- Every test in `tests/test_strikes.gd`, `tests/test_sector_traces.gd` and `tests/test_balance.gd` that fails in a copy with the rule built is in the table or is named in the report with the spec that owns it.
- The names and numbers of the shared contract appear unchanged.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/weapons.md` is changed, and the checks in the top-level README pass.
