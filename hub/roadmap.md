# Roadmap

The planner works on the earliest stage that is not finished, and only that one.
A stage is finished when every acceptance line is covered by a merged order in
`hub/ledger/`. The owner opens each stage by writing it here.

## Stage 1: the rules, rebuilt in Godot (current)

**Goal:** the Godot build plays a complete run by the rules of the Python
prototype in `reference/`, with the corrections in `hub/decisions.md`, on a
plain screen of text and buttons, and with the rules covered by headless tests.

Order of work:

1. **Specs first.** One spec per rule area, written from `reference/darkforest.py`:
   - signals and civilizations (generation, traits, what is a civilization, what is a threat, the technosignature estimate, the readout text);
   - the archive and taking no action;
   - weapons (cost, effectiveness, detection, strikes, salvage, the failed-strike choice);
   - reconnaissance and the intel readout (from `hub/decisions.md`, not from the prototype);
   - research and upgrades (the whole upgrade tree and its effects);
   - internal security (stability, scramblers, secret police, retrieval teams, decoys, teleport);
   - Hunters;
   - anomalies (ghost signal, spy probe, tomb world);
   - the turn (the order everything happens in) and the endings;
   - the main screen.
2. **The rules, with no interface.** Plain GDScript classes under `scripts/sim/`
   that extend `RefCounted` and never touch the scene tree. All numbers in
   `scripts/sim/balance.gd`.
3. **The interface.** One screen of Godot `Control` nodes: a header with
   resources, research points, upgrade points, detection, threats remaining,
   universe stability and internal stability; the signal readout; the action
   buttons with cost and effectiveness; the failure and anomaly choices;
   internal security; research; the event log; and a game-over message with a
   New Game button.
4. **Remove the placeholder** `Counter` script, its test and the placeholder scene.

Acceptance:

- A full run can be played by tests with no scene loaded, from the first signal to an ending.
- Each of the six endings has a test: all threats neutralized, detected, resources exhausted, universe collapse, first contact, a new path. Where ordinary play cannot reach an ending, the test sets the state directly and says so.
- All randomness goes through one `RandomNumberGenerator` passed into the rules, so a test can fix the seed.
- Every number in `GameConstants` and `Technology.UPGRADE_TREES` in the prototype has a named constant or data entry in the Godot build with the same value, and a test that reads it.
- Each rule area above has tests for its rules and its edge cases, including: a hive mind is immune to the Quantum Spy; a decoy absorbs a Hunter; a Hunter that is not dealt with in time ends the game; the emergency teleport works once.
- Each correction in `hub/decisions.md` has a test that would fail on the prototype's behaviour.
- A check plays 200 seeded games with a simple fixed policy and records how they end, so the owner can see the balance. It asserts only that every game ends.
- The game launches to a screen where the owner can read a signal, act on it, research and buy an upgrade, use internal security, and play to an ending and start again.

Out of scope for Stage 1: the animated scope, the frequency analyzer, the title
screen, music, the console styling, tooltips beyond cost and effectiveness, and
any rule the prototype does not have other than those in `hub/decisions.md`.

## Later stages

- **Stage 2: the scope and the frequency analyzer.** The animated trace and the spectrum puzzle, with the analyzer's rules (two attempts a signal, detection for a wrong guess, research points and verified intel for a right one). The owner playtests this stage before anything builds on it.
- **Stage 3: presentation.** Title screen, music, console styling, game-over overlay.
- **Stage 4: first changes after the playtest.** Whatever the owner's playtest of Stages 1 to 3 turns up, including the oddities listed in `hub/decisions.md`.
- **After that:** the galactic map; civilizations that develop and react; more technologies; diplomacy; crisis events; lore and endings.
