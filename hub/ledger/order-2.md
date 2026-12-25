# Order 2: Spec: signals and civilizations

- Type: spec
- Maker: analyst-1

- Type: spec
- Writes: hub/specs/signals.md

## Goal
A builder can implement signal generation, the technosignature estimate and the base signal readout from this spec alone, matching reference/darkforest.py.

Read first: hub/decisions.md, then in reference/darkforest.py: `GameConstants`, the signal enums, `_CIV_*` and `_SOURCE_WEIGHTS`, `signal_fingerprint`, `assess_technosignature`, `Civilization` (all except `get_weapon_cost`), and `_format_signal_readout`.

Cover:
- Generation of an ordinary signal: every field, its range, its weights, and the order it is rolled in. Trait selection without repeats.
- What is a civilization, what is a threat (each score term, the stealthy multiplier, the strict `> 60` comparison, aggressive as an override), and what is powerful.
- How a Hunter's fields differ when generated. When a Hunter appears and what it does belong to hub/specs/hunters.md.
- The technosignature estimate: both weighted tables, the error step, and the fixed texts for a Hunter and an anomaly. Work out the resulting overall probabilities of low, moderate and elevated for a civilization and for a non-civilization, so a statistical test has targets.
- The base readout as plain values plus its exact words: Hunter banner, archive status, radial readout, origin class with confidence, modulation family, range estimate with its clamps, technosignature index, operator note.
- The prototype re-rolls the range error and the confidence on every screen refresh. Default for the spec: roll them once when the signal arrives, so that redrawing never uses the rules' random numbers. Say this differs from the prototype and list it under Open questions.
- The modulation family is named outright in the readout. hub/decisions.md keeps that oddity; keep it.

Owned elsewhere, refer to it by file name only: weapon cost and effectiveness (weapons.md), cataloguing (archive.md), intel blocks (reconnaissance.md), anomaly signals (anomalies.md), Hunter behaviour (hunters.md).

Conventions: rules return plain values, never markup. All chance goes through one injected RandomNumberGenerator. Internal ids are distinct from display names. Constants in `GameConstants` keep the prototype's names; propose UPPER_SNAKE_CASE names for numbers written inline in the prototype.

## Scope
hub/specs/signals.md only.

## Done when
- hub/specs/signals.md exists, and no other file is changed by the author.
- It has these sections: What the player sees and does; Rules; Numbers (name, value, prototype source); Edge cases; How to test; Differences from the prototype; Open questions.
- Every number and every player-facing string in it matches reference/darkforest.py, and each rule cites the function it came from.
- Every rule has at least one test described, with how the test fixes the outcome (setting fields directly, a fixed seed, or a statistical check with a stated tolerance).
- The threat rule has worked examples on both sides of the limit and one at exactly 60.
- The checks in the top-level README still pass.
