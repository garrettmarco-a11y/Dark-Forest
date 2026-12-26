# Order 27: Reconnaissance: the Stealth Probe, the Quantum Spy and their intel

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/reconnaissance.md (R1 to R12, Edge cases, How to test), and hub/decisions.md ("Reconnaissance and the intel readout")

## Goal
The rules can use the Stealth Probe and the Quantum Spy on the signal on the scope, keep what was learned, and return the two intel blocks as plain values. This is a correction to the prototype: reconnaissance never kills, and never ends the turn.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/reconnaissance.gd`
- `tests/test_reconnaissance.gd`

Use the merged `Balance`, `Ids`, `SignalData`, `GameState`, `WeaponMath`, `Archive`, `Signals`, `InternalSecurity`, `Research`, `ReadoutFormat` and `tests/helpers.gd` without changing them. Other orders are being built side by side and create `scripts/sim/strikes.gd`, `scripts/sim/turn.gd`, `scripts/sim/hunters.gd` and files in `scripts/ui/` and `tests/`. Do not create, change or refer to those; this order must pass its checks without them.

## Shared conventions
- Static functions only, in a class that extends `RefCounted`. The `GameState` and the generator are passed in as arguments. Never seed the generator or use a global random function.
- Ids come from `Ids` and numbers from `Balance`. Cost, effectiveness and the detection increase come from `WeaponMath`; do not work them out again. The 20 for a failure is `Balance.FAILURE_THREAT_DETECTION`.
- An action returns what comes next, as an id from `Ids.OUTCOMES`. Here that is always `Ids.PLAYER_ACTS`, accepted or refused.
- A separate query returns the reason a use would be refused now, as a `StringName`, or `&""` if it is allowed. It logs nothing, makes no roll and changes nothing. The action uses the same query, so the two cannot disagree. Reason ids are constants in this file.
- The first check of the query is: `state.game_over` or `state.turn < 1` gives `&"GAME_OVER"`.
- Log lines go through `state.add_log`, plain and word for word, with weapon names from `Ids.WEAPON_MESSAGE_NAMES`. Detection rises go through `state.raise_detection`.

## What to build
`reconnaissance.gd` (`class_name Reconnaissance`):
- `use_refusal(state, weapon) -> StringName`: R4 in its order. Suggested reasons: `GAME_OVER`, `NO_SIGNAL`, `CHOICE_PENDING`, `ANOMALY_WAITING` (an anomaly on the scope, or `state.active_event` not null), `ALREADY_USED`, `NOT_ENOUGH_RESOURCES`, `INEFFECTIVE`. Only the last three log a line when attempted. A weapon id that is neither of the two is refused with a reason of its own, no line and no change.
- `use(state, weapon, rng) -> StringName`: R5 in its order for an ordinary signal, R8 for a Hunter. The states are kept in `state.recon_states`.
- `probe_block(state) -> Dictionary` and `spy_block(state) -> Dictionary`: R10, with exactly its keys, read from the signal on the scope and `state.recon_states`. Empty when the block is not shown. They make no roll and change nothing. The probe's values never hold the threat status or the traits.

The headings, values and suggestion of R10 are constants in this file. Clearing the states at the start of a turn (R11) belongs to the turn order. The descriptions under "Numbers" are tooltips and are left out.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- `tests/test_reconnaissance.gd` covers reconnaissance.md T1 to T5, T7 to T17, T20 to T23 and T25 to T28; T6 as far as resources, points, research progress and estimate; T19 with the failed-strike choice set pending directly in place of a strike; and T24 up to the point where the spy is accepted at detection 100 and the game is not over. Parts of these that need a turn or a strike are left out and named in the report.
- **A hive mind is immune to the Quantum Spy** (T17) and **reconnaissance is not a kill** (T1, T2, T16) each have their own test, with a comment saying that the second fails on the prototype's behaviour.
- T11 compares the values of both blocks with literals for all twelve cases, and also passes them with the readout of `Signals.readout` through `ReadoutFormat.signal_bbcode`, shows the result in a `RichTextLabel` with BBCode on, and finds the exact lines of R10 below the base readout.
- It covers archive.md T4, the reconnaissance part of T5, and T23 to T25 with `Archive.take_no_action` called alone; hunters.md T33; and research_and_upgrades.md T28.
- Tests compare `rng.state` with a second generator that makes the draws of R5 by hand, and find it unchanged by a use against a Hunter, by a refusal and by reading the blocks.
- A test finds that a refusal for each reason leaves `state.snapshot()` unchanged except for the one log line the spec allows, and that a new `GameState` on turn 0 refuses both weapons.
- No file outside the scope is changed.
