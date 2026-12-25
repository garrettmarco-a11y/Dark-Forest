# Order 5: Spec: reconnaissance and the intel readout

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/reconnaissance.md

## Goal
A builder can implement the Stealth Probe and the Quantum Spy as intelligence-only actions, with their intel readout, from this spec alone.

The authority is the section 'Reconnaissance and the intel readout' in hub/decisions.md. It replaces the prototype's behaviour, where a successful probe or spy counts as a kill. Read reference/darkforest.py only for cost, effectiveness, detection and wording: `use_weapon`, `_compute_weapon_cost`, `_log_weapon_intel`, `_build_decipher_intel`, `_format_signal_readout`.

Cover:
- Every bullet of that decision as a numbered rule.
- The exact order of one use: refusals (game over, failed-strike choice pending, anomaly on the scope, already used on this signal, resources, zero effectiveness), paying, the detection roll, cataloguing, the hit roll, the result. A refused use costs nothing and does not count as the one use.
- Success: the prototype's detection increase for that weapon applies, and intel is recorded. Failure: nothing is learned, the use is gone, detection rises by 20 if the target is a threat, and there is no emergency choice. In the prototype the rolled detection increase applies only on success; keep that.
- What each weapon reveals, and the intel blocks as plain values plus exact words. Reuse the prototype's phrases (for example 'HOSTILE indicators', 'no hostile indicators', 'none observed') where they exist. Mark any new wording as new.
- What the spy's block shows when the target is not a civilization; the prototype omits the threat profile and traits in that case, while the decision lists them for the spy. Choose the simplest reading that does not contradict the decision and list it under Open questions.
- The four display cases: neither used, probe only (suggest the Quantum Spy), spy only, both.
- When intel and the per-signal uses are cleared.
- The turn does not advance: no income, research progress, Hunter countdown or stability decay.
- What does not change: threats remaining, salvage, confirmed-strike count, internal stability.
- Hive mind and Quantum Spy: refused at 0% effectiveness. weapons.md owns the effectiveness formula, including the effect of upgrades.
- Hunter: the decision says reconnaissance does nothing to it beyond its cost. Default: resources are spent, with no intel and no detection change, and the turn does not advance. State whether the once-per-signal limit resets on the Hunter's next turn, take the simplest option, and list both under Open questions.
- Detection reaching 100 through reconnaissance: default is that the ending is found at the next normal ending check, as after a successful action in the prototype. List it under Open questions.

Owned elsewhere, refer to it by file name only: cost, effectiveness and detection formulas (weapons.md), the base readout (signals.md), the archive (archive.md), Hunters (hunters.md), anomalies (anomalies.md).

Conventions: rules return plain values, never markup. All chance goes through one injected RandomNumberGenerator.

## Scope
hub/specs/reconnaissance.md only.

## Done when
- hub/specs/reconnaissance.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, source); Edge cases; How to test; Differences from the prototype; Open questions.
- Each bullet of the decision maps to at least one rule and at least one described test, and the spec contradicts none of them.
- At least one described test would fail on the prototype's behaviour: a successful probe on a hostile civilization leaves threats remaining unchanged and the same signal on the scope.
- The exact text of the intel blocks is given for all four display cases, for a hostile civilization, a harmless civilization and a natural source.
- The checks in the top-level README still pass.
