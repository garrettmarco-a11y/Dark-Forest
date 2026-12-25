# Order 14: Ids, display names, ending words and the signal object

- Type: code
- Maker: builder-1

- Type: code
- Spec: hub/specs/signals.md (R2, R3, R6, R10), with ids and names from hub/specs/weapons.md R2, hub/specs/anomalies.md R3 to R5, hub/specs/reconnaissance.md R3 and hub/specs/turn_and_endings.md R6

## Goal
Every id the rules compare has one definition, every display name is looked up from its id, and there is one plain object for whatever is on the scope: an ordinary signal, a Hunter or an anomaly. Generating signals, the threat score, the estimate and the readout come in a later order, because they need the balance numbers.

## Scope
Create only these files (and the `.uid` files Godot makes for them, which are committed):
- `scripts/sim/ids.gd`
- `scripts/sim/signal_data.gd`
- `tests/test_ids.gd`
- `tests/test_signal_data.gd`

Other orders are being built side by side and create `scripts/sim/balance.gd`, `scripts/sim/game_state.gd`, `scripts/ui/`, and change `tests/run_tests.gd`. Do not create, change or refer to those files; this order must pass its checks without them. If a rule needs a balance number, it is not part of this order.

## Shared convention for ids
An id is a `StringName` spelled exactly as in the specs, for example `&"STEALTH_PROBE"`. No id is an enum integer or a plain `String`. "None" is `&""`.

## What to build

**`ids.gd`** (`class_name Ids`, constants and lookups only):
- A named constant for each id in these sets, and for each set an ordered array of its ids in the order of its spec's table:
  - phases, sources, signal types and traits (signals.md R3). The anomaly-only ids `ANOMALOUS`, `EMPTY_SPACE`, `NEAR_SYSTEM`, `SUBSPACE_ANOMALY` and `REPEATING_ECHO` have constants and names too, but are not in the ordered arrays that ordinary generation will use;
  - confidence: `HIGH`, `MODERATE`;
  - estimates: `LOW`, `MODERATE`, `ELEVATED`, `HUNTER`, `EVENT` (signals.md R11);
  - the four weapons and the two failed-strike choices (weapons.md R2);
  - the three anomaly types and the anomaly choices `INVESTIGATE`, `IGNORE`, `ATTACK`, `CONTACT`, `DESTROY` (anomalies.md R3, R6);
  - reconnaissance states: `UNUSED`, `FAILED`, `SUCCEEDED`;
  - what comes after an action: `PLAYER_ACTS`, `CHOICE_PENDING`, `NEXT_TURN`, `GAME_OVER` (weapons.md R13);
  - the six endings (turn_and_endings.md R6).
- Where one word is an id in two sets, such as `MODERATE`, prefix the constant's name with its set (`CONFIDENCE_MODERATE`, `ESTIMATE_MODERATE`); the id's value stays as in the spec.
- The display text of each id that has one, looked up by id: signals.md R3 and R11, the button label and the name in messages of each weapon as two separate lookups, the choice labels, and the names of the anomalies.
- For each anomaly choice its button label, and for each anomaly type the choices it offers, in the order of main_screen.md R7.
- For each ending its title, body, log line and whether it is a victory, word for word from turn_and_endings.md R6.
- For each anomaly type the three parts of its readout (source text, type text, paragraph), with both stages of the Ghost Signal, word for word from anomalies.md R5.
- Upgrade ids and names are not here; they belong to the upgrade tree in the balance order.

**`signal_data.gd`** (`class_name SignalData`, `extends RefCounted`):
- Every field of signals.md R2 under its name there, each of which can be set directly, plus `anomaly_type` (`&""` unless it is an anomaly) and `stage` (0).
- `static func is_civilization_for(source, signal_type) -> bool`: the rule of R6.
- `signature() -> Array`: `[phase, source, signal_type]` (R10), usable as a dictionary key that compares by value.
- `has_trait(id) -> bool`.
- `to_dict() -> Dictionary`: every field as plain values, with the traits copied, so that two signals can be compared and later changes do not alter the result.
- Nothing in it uses chance, and reading it changes nothing.

No text contains markup. Punctuation is exact: "—" is U+2014 and "..." is three full stops.

## Done when
- `godot --headless --import` and `godot --headless -s tests/run_tests.gd` pass, with the output in the report.
- Tests compare every display name, weapon name, choice label, ending text and anomaly readout with literals written in the test (signals.md T3, weapons.md T1).
- A test checks that every id is a `StringName`, that no ordered set holds a repeat, and that the ordinary sets hold 3 phases, 5 sources, 5 signal types and 5 traits with no anomaly-only id.
- Tests cover signals.md T9 (all 25 pairs of source and signal type, exactly 3 of them civilizations) and T16 (the signature).
- A test puts a signature in a dictionary and finds it with the signature of a second signal object that has the same three ids but another distance and other traits.
- A test checks that `to_dict()` holds every field and that changing the signal's traits afterwards does not change it.
- A test checks that no text contains `<` or `[`.
- No file outside the scope is changed.
