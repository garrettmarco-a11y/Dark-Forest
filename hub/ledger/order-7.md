# Order 7: Spec: internal security

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/internal_security.md

## Goal
A builder can implement internal stability and the five internal security actions from this spec alone, matching reference/darkforest.py.

Read first: hub/decisions.md, then in reference/darkforest.py: `GameConstants`, `DefenseSystems`, `upgrade_scramblers`, `establish_secret_police`, `deploy_retrieval_team`, `build_decoy`, `emergency_teleport`, the end of `_process_turn_events`, and `_update_internal_security_ui`.

Cover:
- Internal stability: starting value, limits, the decay roll, that decay is skipped on turn 1, and that it stops once the secret police are bought (an oddity hub/decisions.md keeps).
- The detection penalty for low stability: the formula, the effect of scramblers, the limit at 80, that it is fractional and makes detection a fractional number, the message and its rounding, and that it is worked out before the same turn's decay. Give a table for stability 80, 79, 60, 40, 20 and 0 at scrambler levels 0 to 3.
- Each action: cost, conditions, effect, limits, every message, and which message appears when more than one refusal applies.
- Scramblers (maximum level), secret police (once), retrieval team (chance and range, repeatable), decoy (needs Advanced Decoys, no stated maximum), emergency teleport (needs its upgrade, once per game).
- None of these ends the turn except the teleport, which moves to the next turn at once.
- In the prototype the upgrade needed for decoys and teleport, and the teleport needing an active Hunter, are enforced only by which buttons are shown. hub/decisions.md says the interface implements no rules, so write them as rules that refuse the action, and say where the prototype held them.
- The teleport is available while a failed-strike choice against the Hunter is pending. In the prototype the turn then advances with the choice still pending on the new signal. Keep that as the default, describe it precisely, and list it under Open questions.
- Which of these actions are allowed while a failed-strike choice is pending or an anomaly is on the scope, and that none is allowed after the game has ended.
- The retrieval team count shown to the player is always 1 in the prototype and nothing uses it. Say so.
- The status texts the player sees for each system.

Owned elsewhere, refer to it by file name only: how a decoy or teleport affects a Hunter in full (hunters.md), upgrade data (research_and_upgrades.md), order of events within a turn (turn_and_endings.md), stability lost by striking a harmless civilization (weapons.md) and by the tomb world (anomalies.md).

Conventions: rules return plain values, never markup, with the prototype's words. All chance goes through one injected RandomNumberGenerator. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for inline numbers.

## Scope
hub/specs/internal_security.md only.

## Done when
- hub/specs/internal_security.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- Every number and every player-facing string in it matches reference/darkforest.py, and each rule cites the function it came from.
- The penalty table is present and follows from the formula.
- Every rule has at least one test described, with how the test fixes the outcome of each roll, including that the emergency teleport works once and is refused the second time.
- The checks in the top-level README still pass.
