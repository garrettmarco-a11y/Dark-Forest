# Order 11: Spec: the main screen

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/main_screen.md

## Goal
A builder can build the single Stage 1 screen from this spec: plain Godot `Control` nodes, text and buttons, on which the owner can play a run to an ending and start again.

Read first: hub/decisions.md, Stage 1 in hub/roadmap.md, then in reference/darkforest.py: `create_header`, `create_status_bars`, `create_operations_panel`, `create_internal_security_panel`, `create_research_panel`, `create_log`, `_update_ui` and the `_update_*` methods it calls, `_show_game_over_overlay` and `_event_choice_tooltip`.

Cover:
- The layout as a named tree of regions, at 1280x720 and larger: header, signal readout, actions, internal security, research, event log, game-over message.
- Header: turn, resources, research points, upgrade points, detection, threats remaining, universe stability, internal stability, with labels and number formats.
- Signal readout: the base readout and any intel blocks, as BBCode in a `RichTextLabel` made by the interface from plain values. The title for an ordinary signal, a Hunter (with turns remaining) and an unresolved failure.
- Actions: the five action buttons, with cost and effectiveness visible on or beside them, when each is disabled, and that a probe or spy already used on this signal is disabled while the turn stays open.
- The failed-strike choice and the anomaly choices, which replace the action buttons. Labels, and when the emergency collapse is disabled.
- Internal security: each button, its cost, when it is shown and when it is disabled, and the status lines.
- Research: every visible upgrade with its state and cost, the current research with progress, and the queue. Hidden projects are not shown.
- Event log: newest entry visible, each with its turn number.
- Game over: title, text, a New Game button, and every other control disabled.
- One table of which controls are shown and enabled in each mode: ordinary signal, Hunter, anomaly, failed-strike choice, game over.
- The boundary: code in scripts/ui/ only calls the rules in scripts/sim/ and shows the result. It works out no rule itself. List what the screen needs to read and which actions it needs to call, in words. Exact class and method names are for the code orders.
- Redrawing the screen never uses the rules' random numbers and never changes the game.
- The prototype's one-second pause after an action: leave it out, and list it under Open questions.
- The game launches straight to this screen with a run already started.
- How to test headless: load the scene, press buttons by code, and check text and enabled state. Also a short list of steps for a person to play through.

Out of scope for Stage 1, do not specify: the animated scope, the frequency analyzer, the title screen, music, console styling, tooltips beyond cost and effectiveness.

Other specs being written at the same time own the rules and the words of messages: signals.md, archive.md, weapons.md, reconnaissance.md, research_and_upgrades.md, internal_security.md, hunters.md, anomalies.md, turn_and_endings.md. Refer to them by file name and do not restate their rules.

## Scope
hub/specs/main_screen.md only.

## Done when
- hub/specs/main_screen.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Layout; Rules for each region; Edge cases; How to test; Differences from the prototype; Open questions.
- Everything the roadmap lists under 'The interface' for Stage 1 is covered, and nothing from its out-of-scope list is specified.
- The table of modes covers all five modes and every control on the screen.
- Labels taken from the prototype match reference/darkforest.py, and new or changed labels are marked as such.
- Each region has at least one headless test described.
- The checks in the top-level README still pass.
