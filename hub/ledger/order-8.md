# Order 8: Spec: Hunters

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/hunters.md

## Goal
A builder can implement the Hunter from its arrival to its end from this spec alone, matching reference/darkforest.py.

Read first: hub/decisions.md, then in reference/darkforest.py: `GameConstants`, `Civilization.__init__` with `is_hunter=True`, `assess_technosignature`, `next_turn`, `_process_turn_events`, the Hunter branches of `use_weapon`, `handle_failure_choice`, `emergency_teleport`, and the Hunter titles in `_update_ui` and `_update_failure_buttons`.

Cover:
- Arrival: the detection threshold (at or above), the chance, when in the turn it is rolled, that only one Hunter can be active, and that it replaces the signal that had just arrived.
- The technosignature estimate is made before the Hunter replaces the signal, so on the arrival turn the prototype shows the replaced signal's estimate and shows the Hunter's own text from the next turn. Keep that and list it under Open questions.
- A Hunter can arrive on a turn when an anomaly was drawn. In the prototype the scope then shows the Hunter while the anomaly's choices are the ones offered. Keep that as the default, describe it precisely, and list it under Open questions.
- The countdown: when it is set, when it falls, and a turn-by-turn table from arrival to the loss showing exactly how many turns the player can act in.
- Running out of time: detection goes to 100, the message, and the ending that follows in the same turn. Say what happens if threats remaining is 0 at that moment, given the order of the ending checks.
- The Hunter stays on the scope as the same target each turn, with the same traits and distance.
- A strike that hits without a decoy: the Hunter is destroyed; there is no salvage, and neither threats remaining nor the confirmed-strike count changes.
- A strike that hits with a decoy: one decoy is used and the Hunter stays. hub/decisions.md keeps this oddity.
- A strike that misses, and each failed-strike choice, against a Hunter. A Hunter always counts as a threat.
- Taking no action: the extra message, and that the threat roll still applies.
- The emergency teleport ends the Hunter.
- Reconnaissance against a Hunter does nothing beyond its cost (hub/decisions.md); reconnaissance.md owns the details.
- After a Hunter ends, another can arrive while detection stays high. State the earliest turn.

Owned elsewhere, refer to it by file name only: strike cost, effectiveness, detection and the failed-strike choice (weapons.md), decoy and teleport costs and conditions (internal_security.md), taking no action (archive.md), the full order of a turn and the endings (turn_and_endings.md).

Conventions: rules return plain values, never markup, with the prototype's words. All chance goes through one injected RandomNumberGenerator. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for inline numbers.

## Scope
hub/specs/hunters.md only.

## Done when
- hub/specs/hunters.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- Every number and every player-facing string in it matches reference/darkforest.py, and each rule cites the function it came from.
- The countdown table agrees with a trace of `next_turn` and `_process_turn_events`.
- Every rule has at least one test described, with how the test fixes the outcome, including: a decoy absorbs a Hunter, and a Hunter not dealt with in time ends the game.
- The checks in the top-level README still pass.
