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

## Stage 1b: one resource (finished 2026-12-25)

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

## Stage 2: the scope and the frequency analyzer (finished 2026-12-26)

**Goal:** the modulation family becomes something the player reads from an
animated scope and commits to on a frequency analyzer, and the analyzer, the
Stealth Probe and the Quantum Spy each reveal a different thing. The rules are
in `hub/decisions.md`, "The scope and the frequency analyzer" and
"Reconnaissance and the intel readout". `reference/scope_widget.py` and
`reference/decipher_minigame.py` are the source for shapes, colours, profiles
and wording wherever the decisions do not say otherwise.

Order of work:

1. **Specs first.** A new `scope.md` (the trace and its themes) and a new `analyzer.md` (the spectrum, the guesses, the rewards). Then revise `signals.md` (the readout no longer names the modulation), `reconnaissance.md` (what each weapon reveals), `turn_and_endings.md` (the analyzer's state is reset each turn; a wrong guess can end the game), `research_and_upgrades.md` (a turn taken off the project in progress) and `main_screen.md` (where the scope, the analyzer button and the analyzer panel sit).
2. **The rules**, under `scripts/sim/`: the analyzer's state, spectrum, guesses and rewards; the changed readout; the changed intel.
3. **The trace maths**, as functions with no drawing in them, so that tests can call them: the trace height for a modulation, a Doppler phase, a seed, a position and a time; the theme (trace colour, wash, label, scroll speed) for a phase or a Hunter.
4. **The drawing and the screen:** the scope at the top of the Signal Analysis panel; the "Open Frequency Analyzer" button; the analyzer panel with ten bars, six answers, the attempts left and a close button.

Acceptance:

- The readout does not name the modulation family anywhere until the analyzer has verified it. It shows `Modulation family: unresolved` instead. A test checks every modulation.
- The scope's trace colour, wash and label depend on the Doppler phase only, or on the Hunter alert. No colour on the scope depends on the modulation. A test checks the theme for every phase and modulation.
- The trace height function gives the six shapes of the prototype. Tests fix a few values of each and show that the six differ from one another.
- The spectrum for a signal and an attempt is the same every time it is asked for, differs between the first and second attempt, and uses none of the game's own random draws: every seeded test from earlier stages still passes unchanged.
- Noise follows the decision's formula. A test reads its ends (distance 1 and distance 100).
- A right answer: the modulation and the technosignature are added to the readout and stay until the next signal; one turn comes off the research project in progress, which finishes at once if that was its last turn; nothing else changes. With no project in progress there is no research effect.
- A wrong answer: one attempt fewer, detection up by `DECIPHER_FAIL_DETECTION`, and the game ends as Detected if that reaches the limit. After the second wrong answer the analyzer is closed for that signal.
- The analyzer cannot be used on an anomaly or a Hunter, while a failed-strike choice is pending, or after the game is over. Using it never starts a new turn. Each new signal resets it.
- A successful Stealth Probe adds the threat profile to the readout. A successful Quantum Spy adds the threat profile and the traits. Neither adds the origin, the modulation or the technosignature. Their costs, odds, detection and once-per-signal rule are unchanged.
- A test plays the analyzer with a reader that picks the nearest profile, over 2,000 signals at each of distance 1, 50 and 100, and prints the share it gets right. It asserts only that the share at distance 1 is at least 99% and the share at distance 100 is below it.
- The game still launches into `scenes/play.tscn`, and the layout scene alone still shows no sample values.
- Both blocks of the balance check are still printed. Neither policy uses the analyzer.

**For the owner to judge by playing, not for a test:** whether the six shapes can be told apart at a glance; whether the scope reads well at the window's smallest size; whether far signals feel uncertain and not unfair; whether the analyzer is worth opening.

Out of scope for Stage 2: music, the title screen, console styling, any change to strikes, research prices or internal security, and the oddities listed in `hub/decisions.md`.

## Stage 2b: a quiet, cheap probe (finished 2026-12-26)

**Goal:** the Stealth Probe becomes worth using. It costs half as much and
never raises detection. The rule and the reasons are in `hub/decisions.md`,
"Reconnaissance and the intel readout".

Order of work:

1. **Specs.** Revise `reconnaissance.md` and `weapons.md`, and any other spec that states the probe's cost or its detection.
2. **The rules.** The new base cost; no detection from a Stealth Probe on success or on failure; the constants that only served the probe's detection removed; the probe's two upgrade tooltips corrected.
3. **The screen.** Nothing but the numbers it already shows.

Acceptance:

- `STEALTH_PROBE_BASE_COST` is 30, with a test. The cost still grows with distance and falls with Probe Logistics as before.
- A Stealth Probe never changes detection: not on a success, not on a failure against a threat, not against a powerful target, with or without upgrades. Tests cover each case.
- A Stealth Probe makes one random draw, for its hit. A test checks the draw count.
- The Quantum Spy's cost, odds and detection are unchanged, on success and on failure.
- The Cloaked and Phantom upgrades keep their effectiveness bonuses. Their tooltips no longer mention detection.
- Both blocks of the balance check are still printed, and neither count changes, since neither policy probes.

Out of scope for Stage 2b: any other number, a bonus to a strike that follows a probe, and the oddities listed in `hub/decisions.md`.

## Stage 3: the oddities (finished 2026-12-26)

**Goal:** three things the prototype did by accident are put right. The rules
are in `hub/decisions.md`, "The oddities, settled".

Order of work:

1. **Specs.** Revise `hunters.md` and `internal_security.md` (the decoy), `internal_security.md` (stability after the secret police), `turn_and_endings.md` and `main_screen.md` (five endings), and any other spec that mentions these.
2. **The rules**, with the numbers in `scripts/sim/balance.gd`.
3. **The screen:** only what follows from the rules (the game-over messages; the decoy's log lines).

Acceptance:

- **Decoy.** When a Hunter's countdown runs out and the player has a decoy, one decoy is spent, the Hunter is gone, detection does not change, the game goes on, and the log says so. With no decoy the game ends as Detected, as before.
- A successful strike on a Hunter destroys the Hunter whether or not the player has decoys, and spends none.
- A decoy still costs `DECOY_COST` and still needs Advanced Decoys.
- **Stability.** With the secret police established, internal stability falls each turn by a whole number drawn evenly from `SECRET_POLICE_DECAY_MIN` (0) to `SECRET_POLICE_DECAY_MAX` (1). Without them it falls as before. Establishing them still gives its one-time bonus.
- **Endings.** There are five: Mission Complete, Detected, Universe Collapse, First Contact, A New Path. "Resources Exhausted" is gone from the rules, the ids, the screen, the specs and the tests. A test checks that the scripts and scenes no longer name it.
- Resources can still never go below zero; the test that shows every purchase is refused when it cannot be afforded stays.
- The balance check still prints both blocks. The fixed policy's counts do not change. The sensible policy's may, because it establishes the secret police; the order that changes stability records the new counts in its ledger entry.
- Every earlier test that does not concern these three rules still passes.

Out of scope for Stage 3: the Quantum Spy (see "Not yet decided"), any other number, presentation.

## Stage 4: the title screen, the field manual and music (finished 2026-12-26)

**Goal:** the game opens on a title screen with the scope alive behind the
title and music playing, the player can read a field manual that teaches the
six trace shapes, and a run has music. The rules are in `hub/decisions.md`,
"The title screen, the field manual and music". No rule of the simulation
changes in this stage.

Order of work:

1. **Specs.** New `title_screen.md`, `field_manual.md` and `music.md`. Revise `main_screen.md` (a Field Manual button during a run; a Main Menu button on the game-over message) and `turn_and_endings.md` only if it names the launch scene.
2. **Music**, with no screen: which track plays when, the volume and where it is kept, as code that tests can call without sound.
3. **The title screen**, as the scene the game launches into.
4. **The field manual**, opened from the title screen and from a run.
5. **The game-over message's Main Menu button**, and music following the player between the title and a run.

Acceptance:

- The game launches into the title screen. `scenes/play.tscn` is reached from it by Begin Monitoring and still works when loaded by itself, as the tests do.
- The title screen shows, as text a test can read: the title `THE DARK FOREST`; the tagline `Deep-space monitoring station · Classify signals · Choose silence or strike`; buttons `Begin Monitoring`, `Field Manual` and `Quit`; a music volume slider from 0 to 100 with its value as a percentage; the credit `Music by DSTechnician · Pixabay`; and the version as `v` followed by the project's version.
- A scope is drawn behind or above the title. It shows each of the six modulations in turn for `TITLE_SCOPE_SECONDS` (8) each, in the stable-drift theme, with no label that names the modulation. A test steps its clock and checks the order.
- Begin Monitoring starts a new run. Quit asks the scene tree to quit. Field Manual opens the manual and closing it returns to where it was opened from.
- The field manual shows, for each of the six modulations, a small live scope drawing that shape, its name and one line on what it suggests; the four Doppler themes with their colours and meanings; how the analyzer works (two attempts, what a wrong and a right answer do); and what each of the analyzer, the Stealth Probe and the Quantum Spy reveals. Every number in it is read from `scripts/sim/balance.gd`, not typed again. A test checks that each modulation and each Doppler phase appears once.
- Opening or closing the manual during a run changes nothing in the run: no turn, no random draw, no log line. A test compares the state before and after.
- The game-over message has a Main Menu button beside New Game. It returns to the title screen.
- **Music.** The title track plays on the title screen and repeats. Begin Monitoring starts the gameplay tracks in the order of `audio/music/tracks.json`, each following the last and the list repeating. Returning to the title screen brings the title track back. New Game from the game-over message does not restart the music.
- The slider sets the music's loudness at once. 0 is silent. The value is kept in `user://settings.cfg` and is read back at the next launch; with no file it is `DEFAULT_MUSIC_VOLUME` (55).
- A missing or unreadable track or track list never stops the game: it is logged once and the game is silent.
- No test plays sound or waits for a track to end. The choice of the next track is a plain function that tests call.
- Both blocks of the balance check are printed and unchanged, since no rule changed.
- Nothing under `audio/` is changed by any order. The tracks, `tracks.json` and `CREDITS.md` were put there by the owner.

**For the owner to judge by playing:** how the title screen looks and whether the moving scope helps or distracts; whether the manual teaches the shapes well enough to use the analyzer; the music's loudness against silence and whether the change of track on Begin Monitoring is too abrupt.

Out of scope for Stage 4: console styling of the main screen, a styled game-over overlay, sound effects, options other than music volume, and any rule of the simulation.

## Stage 4b: a quiet spy that suppresses (finished 2026-12-27)

**Goal:** the Quantum Spy becomes worth its price and does what its
description says. The rule and the reasons are in `hub/decisions.md`,
"Reconnaissance and the intel readout".

Order of work:

1. **Specs.** Revise `reconnaissance.md` and `weapons.md`, then every spec that states the spy's cost, its detection or what its intel block shows, and `field_manual.md` for what the manual says of the spy.
2. **The rules.** The new base cost; no detection from a Quantum Spy; suppression; the two upgrade tooltips.
3. **The screen and the manual.** The spy's intel block gains its suppression line; the field manual's entry for the spy says what it now does.

Acceptance:

- `QUANTUM_SPY_BASE_COST` is 51, with a test. The cost still grows with distance and falls with its Logistics upgrade as before.
- A Quantum Spy never changes detection: not on a success, not on a failure against a threat, not against a powerful target, with or without upgrades. It makes one random draw, for its hit. Tests cover each case and the draw count.
- After a successful Quantum Spy the signal is **suppressed** until the next signal arrives. A strike that succeeds against a suppressed target adds no detection and makes no detection draw, whichever strike weapon it is and whether or not the target is powerful.
- Suppression changes nothing else: not a strike's cost or its chance to hit, not what a failed strike does, not the failed-strike choice, not a Dimensional Collapse's damage to the universe.
- A failed Quantum Spy suppresses nothing. A hive mind is still immune to the Quantum Spy and cannot be suppressed.
- The spy's intel block shows a line saying the target is suppressed and that strikes on this signal add no detection. The readout shows nothing of the kind before a successful spy.
- The Advanced and Singularity upgrades keep their effectiveness bonuses. Their tooltips no longer mention detection.
- The field manual says what the spy now reveals and does, with its numbers read from `scripts/sim/balance.gd`.
- Both blocks of the balance check are printed and unchanged, since neither policy spies.
- The Stealth Probe is unchanged.

Out of scope for Stage 4b: any other number, and anything that lets the player see "powerful" without a Quantum Spy.

## Stage 5: the console look and the game-over overlay (current)

**Goal:** every screen has one dark console look, set in one place, and an
ending covers the screen properly. The choices and the colours are in
`hub/decisions.md`, "The console look". No rule of the simulation changes in
this stage.

Order of work:

1. **Specs.** New `console_theme.md`: the palette by name, where each colour is used, the two fonts and where each is used, the detection meter's bands, and how the theme is built. Revise `main_screen.md` (the overlay and its run summary), `title_screen.md` and `field_manual.md` (they take the shared theme; the version example).
2. **The theme**, as one resource or one script that every screen loads, with the palette as named constants in one file.
3. **The play screen** in the theme: panels, buttons, meters, the readout and the log in the console font, the detection meter's bands, the accent on Dimensional Collapse.
4. **The title screen and the field manual** in the same theme.
5. **The game-over overlay**: the shade, the larger title, the run summary.

Acceptance:

- **One theme.** `scenes/title_screen.tscn`, `scenes/main_screen.tscn` (and so `scenes/play.tscn`) and `scenes/field_manual.tscn` all take the same theme, from one place. A test loads each scene and checks it.
- **One palette.** Every colour of the look is a named constant in one file under `scripts/ui/`, with the values in `hub/decisions.md`. No screen script and no scene states one of these colours again as a literal; a test searches for the hex values. The scope's own colours (Stage 2) and the victory and defeat title colours are not part of this and do not change.
- **The fonts.** The readout, the log, the meters' values, costs and every other number use `fonts/JetBrainsMonoNL-Regular.woff2`. Headings, button labels and running text keep Godot's default font. A test checks the font of the readout, the log and one number label, and of one heading and one button.
- **Panels and buttons.** The screen background, panels, borders, text, disabled buttons and primary buttons use the palette's colours for them. Begin Monitoring and New Game are primary buttons. A disabled button is plainly dimmer than an enabled one.
- **The detection meter has three bands** by the detection shown: calm below `DETECTION_BAND_AMBER` (50), amber from there, red from `DETECTION_BAND_RED` (75). The two numbers are constants beside the palette, not in `scripts/sim/balance.gd`, since they change no rule. A test sets detection to 49, 50, 74 and 75 and reads the meter's fill colour.
- **Dimensional Collapse carries the danger accent** on its button, enabled or not. No other action does.
- **The game-over overlay.** At an ending a shade covers the whole play screen in the palette's shade colour and takes every click, so nothing behind it can be pressed or hovered; a test presses an action button's position and checks that nothing happened. The panel sits centred on it. The ending's title is at least twice the body's size, in the victory or defeat colour as now. New Game and Main Menu work as before.
- **The run summary** is on the overlay under the ending's text, four lines read from the game's state: the turn reached, final detection, internal stability and resources, each formatted as the status bar formats it. A test ends a game and compares the lines with the state.
- Nothing is visible of the overlay during a run, and it takes no clicks then.
- The field manual still opens and closes without changing a run. Every test of Stages 1 to 4b still passes; where a test read a colour or a font that this stage changes, the spec is revised first.
- Both blocks of the balance check are printed and unchanged, since no rule changed.
- Nothing under `fonts/` or `audio/` is changed by any order. The owner put those files there. `config/version` is the owner's too.

**For the owner to judge by playing:** the palette as a whole and whether the text is easy to read; the console font in the readout and the log; the meter's bands; whether the overlay reads as an ending. Expect notes on colours and spacing after the first build; they come back as a short follow-up.

Out of scope for Stage 5: scanlines, glow or any other screen effect; animation; sound effects; a new layout of the play screen; any rule of the simulation.

## Later stages

- **After Stage 5:** the galactic map; civilizations that develop and react; more technologies; diplomacy; crisis events; lore and endings.
