# Order 9: Spec: anomalies

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/anomalies.md

## Goal
A builder can implement the ghost signal, the spy probe and the tomb world from this spec alone, matching reference/darkforest.py with the corrections in hub/decisions.md.

Read first: hub/decisions.md, then in reference/darkforest.py: `GameConstants`, `EventType`, `SpecialEvent`, `next_turn`, `handle_event_choice`, `_advance_after_action`, `_end_game`, `_update_event_buttons` and `_event_choice_tooltip`.

Cover:
- When an anomaly appears: the chance, that none is drawn while a Hunter is active, and the weights. The weights do not add up to 1, so state the true chance of each type, both given an anomaly and per ordinary turn.
- Each type's fields, distance range, readout text and arrival message.
- Which actions are offered. Weapons and reconnaissance cannot target an anomaly. Research, buying upgrades and internal security stay available. The failed-strike choice cannot arise from one.
- Ghost signal: Investigate (resource range, both messages, reveals Decode Ghost Signal for this game only) and Ignore. After Investigate the prototype moves straight on, so the second-stage text is never left on screen. Keep the text in the spec, say this, and list it under Open questions.
- Spy probe: Attack (detection), Ignore (the chance of a crisis, detection to 100 and the ending check), and Contact. For Contact state both conditions for the First Contact ending: the roll, and universe stability at its full 100.
- Tomb world: Destroy (the chance of disaster and its stability loss), Ignore, and Investigate (the A New Path ending).
- For each choice: exact order of effects, every message, and that the game moves to the next signal unless it has ended.
- The corrections that differ from the prototype, each citing hub/decisions.md: destroying a tomb world always moves the game on; an ending stops the game, so nothing advances after First Contact, A New Path, or the spy probe crisis; the revealed project belongs to the game in progress and is reset by New Game.
- That anomaly choices do not catalogue a signature.
- What happens if a choice is made that the current anomaly does not offer, when no anomaly is on the scope, or after the game has ended: refused, with no change.

Owned elsewhere, refer to it by file name only: the cost and effect of Decode Ghost Signal (research_and_upgrades.md), the full order of a turn and the list of endings (turn_and_endings.md), a Hunter arriving on an anomaly's turn (hunters.md).

Conventions: rules return plain values, never markup, with the prototype's words. All chance goes through one injected RandomNumberGenerator. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for inline numbers.

## Scope
hub/specs/anomalies.md only.

## Done when
- hub/specs/anomalies.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- Every number and every player-facing string in it matches reference/darkforest.py, and each rule cites the function it came from.
- All eight choices are covered, each with at least one test described and how the test fixes the outcome of each roll.
- Each of the three corrections has a described test that would fail on the prototype's behaviour, including both the disaster and the no-disaster outcome of destroying a tomb world.
- The checks in the top-level README still pass.
