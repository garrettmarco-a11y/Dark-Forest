# Order 13: Balance numbers, the upgrade tree and the state of a run

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/turn_and_endings.md (R2, R3 step 1, R8, Numbers), hub/specs/research_and_upgrades.md (R2, R3, R5, Numbers), and the "Numbers" section of every other file in hub/specs/

## Goal
Every number of the Stage 1 rules exists once, in `scripts/sim/balance.gd`, with the value the specs give. The state of a run exists as one plain object that starts correctly, resets completely and can be compared. No game rules are written in this order.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/balance.gd`
- `scripts/sim/game_state.gd`
- `tests/test_balance.gd`
- `tests/test_game_state.gd`

Other orders are being built side by side and create `scripts/sim/ids.gd`, `scripts/sim/signal_data.gd`, `scripts/ui/`, and change `tests/run_tests.gd`. Do not create, change or refer to those files; this order must pass its checks without them.

## Shared convention for ids
An id is a `StringName` spelled exactly as in the specs, for example `&"STEALTH_PROBE"`. Here, write ids as `StringName` literals. No id is an enum integer or a plain `String`. "None" is `&""`. An upgrade is named by the array `[group_id, upgrade_id]`; no upgrade is `[]`.

## What to build

**`balance.gd`** (`class_name Balance`, constants only, no functions that hold rules):
- All 30 entries of the index of `GameConstants` in turn_and_endings.md, with the prototype's names, including the eight that Stage 1 does not use. A pair is a two-element array `[low, high]`.
- Every constant with a proposed name in the "Numbers" section of signals, archive, weapons, reconnaissance, research_and_upgrades, internal_security, hunters, anomalies and turn_and_endings, under that name. Define each once, even if several specs list it.
- Two numbers have two proposed names. Use `FAILURE_THREAT_DETECTION` (20), not `FAILED_ACTION_THREAT_DETECTION`; and `WEAPON_COST_REDUCTION_MAX` (0.55), not `MAX_COST_REDUCTION`. A comment beside each names the other.
- `RECON_USES_PER_SIGNAL` is not needed: the three reconnaissance states hold that rule.
- The numbers of the balance check (`BALANCE_GAMES` and so on) stay out; they belong to a later test.
- For the estimate weights use the merged values of signals.md R11, as arrays in the order low, moderate, elevated: `ASSESSMENT_CIV_WEIGHTS` = `[0.0, 0.35, 0.65]`, `ASSESSMENT_NON_CIV_WEIGHTS` = `[0.85, 0.15, 0.0]`.
- Values used in fractional arithmetic are floats where the spec writes them with a decimal point.
- `UPGRADE_TREE`: the sixteen upgrades of research_and_upgrades.md R3 as constant data, in the table's order, each a dictionary with `category`, `group`, `id`, `name`, `research_cost`, `upgrade_cost`, `prerequisite` and `tooltip`, plus `cost_reduction`, `effectiveness_bonus`, `detection_multiplier`, `stability_multiplier` and `hidden` only where the table has a value. Tooltips are word for word, with the exact minus signs and dashes.
- `UPGRADE_CATEGORY_NAMES` and `UPGRADE_GROUP_TITLES`: the display names of R2, by id, in the display order of R3.

**`game_state.gd`** (`class_name GameState`, `extends RefCounted`):
- One field for every row of the table in turn_and_endings.md R2, using these names: `turn`, `resources`, `upgrade_points`, `research_points`, `detection`, `threats_remaining`, `universe_stability`, `current_signal`, `current_estimate`, `active_event`, `archive`, `confirmed_strikes`, `failure_choice_pending`, `failed_weapon`, `recon_states`, `hunter_active`, `hunter_signal`, `hunter_turns_remaining`, `current_research`, `research_progress`, `research_queue`, `unlocked_upgrades`, `bought_upgrades`, `revealed_upgrades`, `internal_stability`, `scrambler_level`, `secret_police_active`, `retrieval_teams`, `decoys`, `teleport_used`, `game_over`, `ending`, `ending_title`, `ending_body`, `ending_victory`, `log_entries`.
- Number types as in R1 of that spec: resources, both kinds of points and detection are floats; the turn, threats and both stabilities are ints.
- `current_signal`, `active_event` and `hunter_signal` are typed `RefCounted` and may be null. `failed_weapon` holds a weapon id, not a label.
- `archive`, `unlocked_upgrades`, `bought_upgrades` and `revealed_upgrades` are dictionaries used as sets, keyed by arrays of ids, which compare by value.
- `recon_states` is a dictionary from `&"STEALTH_PROBE"` and `&"QUANTUM_SPY"` to `&"UNUSED"`, `&"FAILED"` or `&"SUCCEEDED"`.
- `reset()` puts every field back to its "Start" value, using `Balance` for every number. A new object is already in that state. It does not start turn 1.
- `add_log(message)` appends an entry with the current turn number and the plain text (R8). Entries are read as a turn number and a message.
- `raise_detection(amount)` adds to detection and holds it at `MAX_DETECTION_LEVEL`. It is here because six rule areas share it.
- `snapshot()` returns the whole state as a new dictionary of plain values that later changes to the state do not alter. An object held in a field is replaced by the result of its `to_dict()` if it has that method. It makes no roll.
- The object never makes or holds a random number generator and never touches the scene tree.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_balance.gd` compares every constant in `balance.gd` with a literal value written in the test, both ends of each pair included, and every field of all sixteen upgrades, tooltips included. Changing any one value in `balance.gd` makes a test fail.
- A test checks that the tree has exactly sixteen entries in the order of R3, that each `[group, id]` is unique, that every prerequisite is `&"BASIC"` or an earlier entry of the same group, and that the costs add up to 217 RP and 3,400 UP.
- `tests/test_game_state.gd` checks each field's start value against turn_and_endings.md R2; sets every field to something else, calls `reset()`, and finds the snapshot equal to that of a new object; and checks that changing the archive, the queue, the log or `recon_states` of one object changes neither another object nor an earlier snapshot.
- Tests cover the log's turn numbers and order, and `raise_detection` below, at and beyond 100.
- Every value in `GameConstants` and `Technology.UPGRADE_TREES` in reference/darkforest.py is found in `balance.gd` with the same value. The report says how this was compared.
- No file outside the scope is changed.
