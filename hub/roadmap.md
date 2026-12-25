# Roadmap

The planner works on the earliest stage that is not finished, and only that one.
A stage is finished when every acceptance line is covered by a merged order in
`hub/ledger/`. The owner opens each stage by writing it here.

## Stage 1: the rules, rebuilt in Godot (finished 2026-12-25)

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

## Stage 1b: one resource (current)

**Goal:** resources are the only currency. Research points and upgrade points
are gone, research is paid for in resources, and a finished project is owned
without a second purchase. The rules are in `hub/decisions.md`, "One resource".
From this stage on, the merged specs and `hub/decisions.md` are the authority;
`reference/` is no longer followed where they differ.

Order of work:

1. **Specs first.** Revise `research_and_upgrades.md` to the new rules. Then revise every other spec that mentions research points or upgrade points (at least `turn_and_endings.md`, `weapons.md`, `main_screen.md`, `anomalies.md`), including their tests and their lists of numbers. No spec may still describe either currency when this step is done.
2. **The rules.** Remove both currencies from the state, the income and the salvage; one price per upgrade; pay on queueing; own on finishing. Numbers in `scripts/sim/balance.gd`.
3. **The screen.** The header loses the two fields. Each research button shows its price in resources and its state. The "Buy" step is gone.
4. **The layout scene.** `scenes/main_screen.tscn` run by itself must not look like a game in progress: no sample numbers in the header or the weapon details.
5. **The balance check** plays two policies and prints both blocks.

Acceptance:

- No file under `scripts/` or `scenes/`, and no spec, mentions research points or upgrade points, under any name. A test checks the scripts and scenes.
- An upgrade's price in resources equals what its upgrade point cost was (70 to 600, and 50 for Decode Ghost Signal), read from one table, with a test.
- Queueing an upgrade takes its price from resources at once and is refused, with a log line, when resources are short. Nothing is ever refunded.
- A project takes `RESEARCH_COMPLETION_TURNS` turns, one project at a time, in the order queued. When it finishes the upgrade is owned and its effects apply from that moment, with no further action by the player.
- An upgrade cannot be queued until its prerequisite is owned. Being queued or in progress is not enough.
- Decode Ghost Signal adds its threat when the project finishes.
- Starting resources, income per turn and salvage are unchanged. A kill grants resources only.
- Each research button shows one of six states: available, cannot afford, needs prerequisite, queued, in progress (with turns left), owned.
- The balance check prints two blocks of 200 games: the fixed policy as before, and the "sensible" policy described in `hub/decisions.md`. It still asserts only that every game ends.
- Every earlier test that does not concern the two removed currencies still passes.

Out of scope for Stage 1b: any other change to numbers, the oddities listed in
`hub/decisions.md`, the scope, the analyzer, presentation.

## Later stages

- **Stage 2: the scope and the frequency analyzer.** The animated trace and the spectrum puzzle, with the analyzer's rules (two attempts a signal, detection for a wrong guess; verified intel for a right one, and one turn off the research project in progress). The owner playtests this stage before anything builds on it.
- **Stage 3: presentation.** Title screen, music, console styling, game-over overlay.
- **Stage 4: first changes after the playtest.** Whatever the owner's playtest of Stages 1 to 3 turns up, including the oddities listed in `hub/decisions.md`.
- **After that:** the galactic map; civilizations that develop and react; more technologies; diplomacy; crisis events; lore and endings.
