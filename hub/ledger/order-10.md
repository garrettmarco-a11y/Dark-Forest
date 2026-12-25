# Order 10: Spec: the turn and the endings

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/turn_and_endings.md

## Goal
A builder can implement the state of a run, the order of a turn, New Game and all six endings from this spec alone, matching reference/darkforest.py with the corrections in hub/decisions.md.

Read first: hub/decisions.md and the Stage 1 acceptance list in hub/roadmap.md, then in reference/darkforest.py: `GameConstants`, `GameState`, `DefenseSystems.__init__`, `ResearchSystem.__init__`, `Technology.__init__`, `_init_game_state`, `start_new_game`, `next_turn`, `_process_turn_events`, `_advance_after_action`, `_end_game`, `_check_game_over`, `log_message`, and every place that calls `next_turn` or `_check_game_over`.

Cover:
- The full starting state of a run, and that New Game resets all of it, including the archive, revealed projects, any pending choice and any intel.
- The order of a turn as one numbered list, from the turn counter to the ending check: choosing the signal, the technosignature estimate, income, the income message and the turns it appears on, research progress, Hunter expiry, Hunter arrival, the stability penalty, stability decay, the ending check. Include that intel and per-signal reconnaissance uses are cleared when the next signal arrives (hub/decisions.md).
- Turn 1 starts by itself on New Game and receives income.
- A table of every player action: whether it ends the turn, and whether it checks for an ending directly or leaves that to the next turn. Reconnaissance does not end the turn.
- In the prototype a successful strike that removes the last threat, or raises detection to 100, is judged only at the end of the next turn's processing, after income, penalty and a new signal. State this exactly.
- The six endings: condition, title, body text, log line, and whether it is a victory. The order in which the four checked conditions are tested, and what wins when two hold at once. First Contact and A New Path come from choices in anomalies.md.
- Resources Exhausted needs resources below zero, which ordinary play appears unable to reach. hub/decisions.md keeps that. Its test sets the state directly and says so.
- After any ending nothing further happens until New Game (correction in hub/decisions.md): every action is refused with no change of state.
- No timers in the rules.
- The event log: each entry has a turn number and a message, returned as plain values.
- Randomness: one RandomNumberGenerator is passed in, and two runs with the same seed and the same actions are identical.
- An index of every entry in `GameConstants`: name, value, and which spec file uses it. Include the analyzer, tooltip and window entries, marked as unused by the Stage 1 rules, because the acceptance list wants every one of them in the Godot build. Spec files: signals.md, archive.md, weapons.md, reconnaissance.md, research_and_upgrades.md, internal_security.md, hunters.md, anomalies.md, turn_and_endings.md, main_screen.md.
- The balance check: a simple fixed policy, written exactly enough to code, for playing 200 seeded games with no scene, the seeds to use, and what to record (counts by ending, average turns). It asserts only that every game ends. Give a turn limit after which a game counts as not ended, and explain why the policy should end before it.

Other specs being written at the same time own the details of each system. Refer to them by file name and do not restate their rules beyond their place in the order.

Conventions: rules return plain values, never markup, with the prototype's words. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for inline numbers.

## Scope
hub/specs/turn_and_endings.md only.

## Done when
- hub/specs/turn_and_endings.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- The numbered turn order agrees with a trace of `next_turn` and `_process_turn_events`.
- The index lists every entry in `GameConstants` with the prototype's value.
- Each of the six endings has a described test, and any that sets the state directly says so. There is a described test that nothing changes after an ending, and one that a full run is played from the first signal to an ending with no scene loaded.
- The checks in the top-level README still pass.
