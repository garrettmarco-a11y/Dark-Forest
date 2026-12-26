# Order 3: Spec: the archive and taking no action

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/archive.md

## Goal
A builder can implement the signature archive and the 'Do Nothing' action from this spec alone, matching reference/darkforest.py.

Read first: hub/decisions.md, then in reference/darkforest.py: `GameConstants`, `signal_fingerprint`, the `WeaponType.NONE` branch of `use_weapon`, the line in `use_weapon` that catalogues a signature after a weapon is used, `_format_signal_readout`, and the catalogue label in `_update_ui`.

Cover:
- What a signature is (phase, origin, modulation), when it is added to the archive, and that the archive is emptied by New Game.
- Which actions catalogue: taking no action, any strike whether it succeeds or fails, and reconnaissance (hub/decisions.md). Refused actions do not. In the prototype anomaly choices do not either; confirm this from `handle_event_choice`.
- Taking no action, in exact order: the log line, whether the signature was uncatalogued before the action, the escalation roll for a threat, the second roll for a civilization, cataloguing, the extra line when a Hunter is active, and the move to the next turn.
- The second roll is an `elif` on the combined condition, so a threat that is an uncatalogued civilization and escapes the first roll still faces the second. State the combined probability, and give a table of the chance of a new threat for: natural source, harmless civilization, and threat, each catalogued and uncatalogued.
- Taking no action against a Hunter still makes the rolls. State what follows when the Hunter is not a civilization.
- Taking no action is free and is refused while a failed-strike choice is pending or the game is over.
- Because reconnaissance catalogues, taking no action after it no longer faces the uncatalogued roll. State this consequence plainly.
- The catalogue count and the count of confirmed strikes that the player sees.

Owned elsewhere, refer to it by file name only: signal generation and the readout (signals.md), strikes and the failed-strike choice (weapons.md), reconnaissance (reconnaissance.md), Hunters (hunters.md), what happens in the next turn (turn_and_endings.md).

Conventions: rules return plain values, never markup, with the prototype's words. All chance goes through one injected RandomNumberGenerator. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for inline numbers.

## Scope
hub/specs/archive.md only.

## Done when
- hub/specs/archive.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- Every number and every player-facing string in it matches reference/darkforest.py, and each rule cites the function it came from.
- The probability table is present and its combined figures follow from INACTION_THREAT_CHANCE and SPARE_CIV_THREAT_CHANCE.
- Every rule has at least one test described, with how the test fixes the outcome of each roll.
- The checks in the top-level README still pass.
