# Order 50: The balance check plays the sensible policy too, and prints a second block

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R10, "Numbers of the balance check", T33, T35, T36, T43 to T50)

## Goal
The headless balance check plays 200 games with the fixed policy and 200 with the sensible policy, and prints one block for each, so the owner can see how a player who uses research and internal security fares. It still asserts only that every game ends within its policy's limit with no action refused.

## Scope
Only `tests/test_full_run.gd`. Other orders of this round change other test files and `scenes/`; do not touch them. No rule, number or script of the game changes.

## What to build
- The sensible policy exactly as in R10: once on each turn, before the first action on that turn's signal, the three steps in order (secret police, scramblers, research), each at most once and each reading resources and stability afresh. Then the existing fixed policy for every action of the turn. The steps are not repeated before the choice after a miss.
- Step 3 never skips an entry of the list. A step whose condition does not hold attempts nothing, so nothing is refused or logged. If a step that is attempted is refused, that counts as a refused action and fails the game.
- Make the three steps callable alone, because T43 to T48 test them without the fixed policy's action.
- Constants in the test file, with the names and values of the spec: `SENSIBLE_TURN_LIMIT` 300, `SENSIBLE_RESERVE` 200, `SENSIBLE_STABILITY` 80, `SENSIBLE_UPGRADES` (the list of seven). Read prices, the costs of internal security and the maximum scrambler level from the game's data.
- The fixed policy, its limit of 100 and its block stay as they are. The fixed block is printed first. The second block has the heading `balance, sensible policy: 200 games, seeds 1-200` and the same lines.
- A failure names the policy and the seed.

## Tests
- T43 to T50, each with every case in its row. T45 uses literal thresholds from the spec (280, 270, 400, 400, 320, 400, 450).
- T33 and T35 with both policies, and T36 with both blocks. Keep every present check of the fixed policy.
- If a merged rule contradicts the spec, do not change it. Put a comment that begins `SPEC GAP:` with the test number in place of the failing check, and name it in the report.

## Done when
- `godot --headless --import`, `godot --headless -s tests/run_tests.gd` and `python3 -m unittest discover -s factory -p "test_*.py"` pass, with the output in the report.
- The test output has two balance blocks, the fixed policy's first. In each, the six endings and `not ended` add up to 200, and `not ended` is 0.
- The fixed policy's block is the same before and after this order. The report quotes both blocks.
- No test asserts a count, a share or an average of the endings.
- T43 to T50 can each be found by number in `tests/test_full_run.gd`.
- The report compares the sensible policy's wins with the 45% given for orientation in `hub/decisions.md`. A large difference is reported, not tuned away.
- The report gives the added running time of the test file.
- `git diff --stat` shows only `tests/test_full_run.gd`.
