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

## Stage 5: the console look and the game-over overlay (finished 2026-12-27)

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

## Stage 6: worlds that remember (finished 2026-12-27)

**Goal:** a civilization the player leaves alone is not forgotten. It goes on a
list of known worlds, and the ones that were threats develop, come back on the
scope and in the end give the post away. The rules, the numbers and the
simulation behind them are in `hub/decisions.md`, "Worlds that remember".

Order of work:

1. **Specs.** New `known_worlds.md`: the record, when a world is added, growth, broadcasting, returning, what a return changes for a strike, and what the player is shown. Revise `turn_and_endings.md` (the new steps of a turn and their order among the random draws), `archive.md` and `weapons.md` (taking no action on a return; the cost of a strike on a developing world; an advanced world is powerful), `signals.md` (a returning signal and its new reading), `main_screen.md` (the known-worlds panel and the readout lines) and `field_manual.md`.
2. **The rules**, with no screen: the list in the game's state, adding, growth, broadcasting, returning, and the changes to a strike and to taking no action.
3. **The screen.** The known-worlds panel, the readout's lines for a returning world, the log lines.
4. **The field manual's entry** for known worlds.

Acceptance:

- **The record.** The game's state holds the known worlds in the order they were added. Each has a designation (`KW-01`, `KW-02`, and so on), the signal as it was, the turn it was first logged, the turn it was last on the scope, a stage (emerging, developing or advanced) and whether it has been destroyed. A new game has none.
- **Adding.** A civilization that is still there when its turn ends becomes a known world: the player took no action, or waited after a failed strike. A Hunter and an anomaly never do. A world already on the list is not added twice.
- **Only a threat develops.** At the start of each turn, each known world that is a threat, is not destroyed and is not yet advanced moves up one stage with chance `KNOWN_WORLD_GROWTH_CHANCE` (0.10). A world that is not a threat never changes stage and never returns. Nothing shown to the player tells the two kinds apart while a world is quiet.
- **Broadcasting.** At the start of each turn, each advanced world that is not destroyed adds `KNOWN_WORLD_SHOUT_DETECTION` (1) to detection, before the ending check. One log line says how many worlds are broadcasting and how much detection rose; it does not say which.
- **Returning.** When the turn would bring an ordinary signal (no Hunter on the scope, no anomaly), and at least one known world is a threat and not destroyed, then with chance `KNOWN_WORLD_RETURN_CHANCE` (0.20) one of those worlds, chosen evenly, is the signal instead. It keeps its source, modulation, Doppler phase, distance and traits; its reading (range error, confidence, automated estimate) is rolled anew. Its last-seen turn is updated.
- **A strike on a returning world.** Any strike weapon costs `KNOWN_WORLD_DEVELOPING_COST_MULTIPLIER` (1.25) times its usual cost if the world is developing or advanced. An advanced world is powerful from then on, with everything the existing rules give a powerful target. A strike that succeeds marks the world destroyed and does everything a successful strike does now. A failed strike follows the existing rules.
- **Taking no action on a returning world** logs it and moves on. It makes neither of the two escalation rolls of `archive.md` again.
- Reconnaissance, the analyzer and suppression work on a returning world as on any civilization.
- **The readout** of a returning world says it is a known world, with its designation, the turn it was first logged and its stage. A new signal shows none of this.
- **The known-worlds panel** on the play screen lists every known world: designation, the turn first logged, and one of `Quiet since turn N`, `Returned turn N` with its stage, or `Destroyed turn N`. With none it says so. It is in the console theme and it never shows whether a quiet world is a threat.
- **The field manual** explains known worlds in a few lines, with its numbers read from `scripts/sim/balance.gd`.
- Victory and the other endings are unchanged: the game is still won when no threats remain, even if a known world is still broadcasting.
- **The order of random draws** in a turn is stated in `turn_and_endings.md`, and no draw is made for known worlds when the list has no living threat, so a game in which nothing is spared plays exactly as before. A test replays a seeded game with no sparing and compares it with Stage 5.
- **The balance check** prints both blocks. The counts may move, since a policy that spares now meets its worlds again. The order that builds the rules writes the new counts into the spec and its ledger entry for the owner; it does not tune numbers to restore the old ones.
- The four numbers are constants in `scripts/sim/balance.gd` with a test each.

**For the owner to judge by playing:** whether a return feels like a consequence or a chore; whether one detection a turn from an advanced world is felt; whether the panel is read at all; whether 20% is too often.

Out of scope for Stage 6: a map; worlds that go quiet or die on their own; worlds that react to probes or strikes; diplomacy; any change to victory.

## Stage 6b: after the playtest (finished 2026-12-28)

**Goal:** fix what the owner met while playing Stage 6, and make the play screen
quicker to read. The notes and the choices are in `hub/decisions.md`, "After the
Stage 6 playtest". One rule of the simulation changes: when a known world returns.

Order of work:

1. **Specs.** Revise `known_worlds.md` and `turn_and_endings.md` (the return rule and its draws; result rows marked `PENDING`), `main_screen.md` (the fixed scope, the panel, the turn report, the scope as a button, income, the tidied labels), `console_theme.md` if the turn report needs a style, the scope's spec (variation within a family), the specs whose log messages change, and `field_manual.md`.
2. **The return rule**, with its tests. Then a short spec order fills in the `PENDING` result rows from the printed blocks.
3. **The screen's faults:** the scope's fixed size; the known-worlds panel.
4. **The turn report.**
5. **Small additions:** the scope opens the analyzer; income beside resources; variation in the waveforms.
6. **The tidying** of labels, the log, the defence status and the research list.

Acceptance:

- **A known world returns only when there is something new to see.** A living threat is *due* when its stage differs from the stage it last showed on the scope. When the turn would bring an ordinary signal: if any world is due, one of them (chosen evenly) returns with chance `KNOWN_WORLD_RETURN_CHANCE` (0.50, was 0.20); if none is due but an advanced world is alive, one of those returns with chance `KNOWN_WORLD_ADVANCED_RETURN_CHANCE` (0.20), since it is broadcasting. Otherwise no draw is made. A world just added is not due until it develops. Everything else about a return is as in Stage 6.
- A game in which nothing is spared still plays exactly as in Stage 5; the replay test of order 153 still passes.
- **The balance check** prints both blocks. The spec's rows for this stage are marked `PENDING` and are filled in by a spec order after the rule is built, not by the code order. No number is tuned to restore old counts.
- **The scope keeps its size.** At 1280x720 and at 1920x1080 the scope's rectangle is the same for an ordinary signal, a Hunter, each anomaly with its full text, a returning world and after each of them. The readout scrolls inside its own box when its text is long. A test measures it.
- **The known-worlds panel** shows one line for each world, for example `KW-02 · turn 12 · returned turn 32, developing`, `KW-01 · turn 4 · quiet` and `KW-03 · turn 14 · destroyed turn 40`. The world that changed most recently is at the top. The panel shows at least eight lines without scrolling and scrolls beyond that. Only spared worlds are listed, as now: a world struck on first contact is not a known world.
- **The turn report.** After every action that ends a turn, a small panel appears over the play area with: the outcome of the action in one or two lines, and the change in resources, in detection and in latent threats over that turn, each shown only if it changed. It fades after `TURN_REPORT_SECONDS` (4) and closes at once on any click or key; that click or key also does what it would have done without the report, so a fast player is never slowed. It is not shown at an ending, where the overlay speaks. The event log stays as the history. Tests cover its lines for a hit, a miss, a spared signal, a probe and a turn with a broadcast, and that a click through it presses the button under it.
- **Clicking the scope opens the analyzer,** exactly as its button does, whenever that button is enabled. When it is not, a click does nothing. The pointer shows that the scope can be clicked.
- **Income is shown beside the total,** as `Resources: 892 (+7)`, where the second number is what the next turn will add.
- **Two signals of one family no longer look the same.** Each signal's trace has its own frequency, amplitude and phase, within limits the spec sets so that the six families stay distinct. They come from the signal's own data, not from the game's random draws, so a signal looks the same every time it is shown and the game plays the same. The reader test of the analyzer still passes at its present thresholds. The title screen's cycling scopes are unchanged.
- **One name for each thing, said once:**
  - The three meters show only the percentage under their heading. "Loyalty" is not used; the meter is Internal Stability everywhere, the log and the field manual included.
  - Whole numbers are shown without `.0`. Costs use `res` everywhere on the play screen.
  - The Defense Status block is removed. Each fact moves to the detail line of the button it belongs to (`75 res · level 0 / 3`, `150 res · inactive`, `50 res · 1 team`); decoys keep one line beside them.
  - A research item shows a state only when it is not simply available: `Needs ...`, `Queued`, `In progress`, `Owned`.
  - The log shows the turn once, as a heading over that turn's lines. `No action taken. Signal logged to archive.` becomes `No action taken.`
- Every test of earlier stages still passes; where a test read a label, a message or a size that this stage changes, the spec is revised first.
- The field manual says what is true after this stage.

**For the owner to judge by playing:** whether the turn report helps or gets in the way, and whether four seconds is right; whether the waveforms now feel varied and are still readable; whether the screen is quicker to read; whether returns feel right at the new rule.

Out of scope for Stage 6b: a new layout of the play screen; a map; any other rule of the simulation.

## Stage 7: the galactic map (finished 2026-12-29)

**Goal:** the player can see the run laid out in space: the listening post at the
centre, the worlds it has spared and struck around it, the signal now on the scope,
and a Hunter closing in. The map shows what the game already tracks. **No rule of
the simulation changes in this stage.** The choices are in `hub/decisions.md`,
"The galactic map".

Order of work:

1. **Specs.** New `galactic_map.md`: bearings and sectors, what is recorded, the chart, each kind of marker, what a marker may and may not show, the view and how it opens. Revise `signals.md` or `known_worlds.md` for the bearing and the record of struck worlds, `console_theme.md` for the map's colours, `main_screen.md` for the Map button, and `field_manual.md`.
2. **The data**, with no screen: a bearing for each signal, the sector it falls in, and the record of worlds struck on first contact.
3. **The chart**: turning a bearing and a distance into a point, the rings, the sector lines and labels, drawn by code.
4. **The markers** and the hover line.
5. **The view**: the Map button and key, opening and closing, the legend.
6. **The field manual's entry.**

Acceptance:

- **Every signal has a bearing,** a whole number of degrees from 0 to 359, with 0 at the top of the map and growing clockwise. It comes from the signal's own data and never from the game's random draws. A known world keeps one bearing for the whole run, however often it returns. The replay test of order 153 still passes, and both blocks of the balance check are printed and unchanged (5 and 79 of 200).
- **Eight sectors** of 45 degrees, named N, NE, E, SE, S, SW, W and NW, with N centred on 0. The readout of a signal names its sector on one line.
- **Worlds struck on first contact are recorded** in the game's state: a civilization destroyed by a strike without ever being a known world, with its bearing, the distance as it was read and the turn. A natural source that was struck is not recorded. This record is for the map only and no rule reads it.
- **The chart** is a circle with the listening post at its centre, rings at 25, 50, 75 and 100 light-years with their distances written on them, and eight sector lines with the sector names at the rim. A function turns a bearing and a distance into a point; a test checks it at the four compass points and at two distances.
- **The markers.** Each kind has its own shape, not only its own colour, and is named in a legend:
  - a known world that is quiet;
  - a known world that has returned, in a colour for its stage as last seen (emerging, developing, advanced);
  - a known world that is destroyed;
  - a world struck on first contact, dimmer and smaller than the others;
  - the signal now on the scope, when it is an ordinary signal or a returning world;
  - a Hunter, with the turns left on its countdown beside it. It starts at its distance and moves towards the centre by an equal step each turn of the countdown.
- **A marker never shows more than the player has been told.** A quiet world that is a threat and one that is not are drawn exactly alike; a test compares them. A world is placed at the distance as it was last read, not at its true distance.
- **The current signal shows how sure its reading is.** While its range is not verified, its marker is stretched along its bearing by the reading's range error on each side. Once a probe or the analyzer has verified it, it is a sharp mark. A natural signal and a civilization are drawn alike while unverified.
- Natural signals that were logged and left are not on the map.
- **Hovering a marker** shows one line for it: for a known world its line from the Known Worlds panel with its sector added; for a struck world `Struck turn N · sector · distance`; for the current signal its sector and range as the readout gives them. Nothing can be done to a world from the map.
- **The view** fills the window, in the console theme, and is opened by a `Map` button beside `Field Manual` on the play screen and by the M key, and closed by its own button, by M and by Escape. Opening and closing it changes nothing in the run and makes no random draw; a test compares the state and `rng.state` before and after, as for the field manual. It cannot be opened over the game-over overlay.
- The Known Worlds panel on the play screen stays as it is.
- The map's colours are named constants beside the palette, with their values in `hub/decisions.md` or, where new ones are needed, proposed in the spec for the owner.
- The field manual explains the map and its markers in a few lines.
- Every test of earlier stages still passes.

**For the owner to judge by playing:** whether the map is worth opening; whether the markers can be told apart at a glance; whether the stretched marker makes reconnaissance feel visible; whether eight sectors and four rings are the right grain; anything about colour and spacing.

Out of scope for Stage 7: any rule that reads a bearing or a sector; actions taken from the map; zooming or panning; invented sector names; natural signals on the map.

## Stage 7b: triangulation (finished 2026-12-30)

**Goal:** where the player strikes begins to matter. Two strikes into the same part
of the sky within a few turns are easier to trace back to the post, and the map
shows where the sky is still warm. The rule, its numbers and the simulation behind
it are in `hub/decisions.md`, "Rules for sectors".

Order of work:

1. **Specs.** Revise `weapons.md` (the trace and its detection), `turn_and_endings.md` (where the trace is kept, the facts of a turn, result rows marked `PENDING`), `reconnaissance.md` (a suppressed strike leaves no trace), `galactic_map.md` and `console_theme.md` (the warm sectors), `main_screen.md` and `turn_report.md` (the sector line of the readout, the line of the report), `field_manual.md`.
2. **The rule**, with its tests, and a new recording for the replay test. Then a short spec order fills in the `PENDING` result rows from the printed blocks.
3. **The map**: warm sectors.
4. **The play screen**: the readout's sector line and the turn report's line.
5. **The field manual's entry.**

Acceptance:

- **A trace.** A strike that succeeds against anything but a Hunter leaves a trace in the sector of its target, kept in the game's state with the turn it was made. A trace is *live* for `SECTOR_TRACE_TURNS` (5) turns: while the current turn minus its turn is less than 5. A new game has none. A miss leaves none.
- **The cost.** When a strike succeeds against anything but a Hunter, detection rises by `SECTOR_TRACE_DETECTION` (10) for each trace already live in that sector, on top of whatever the strike adds by the existing rules, and before the new trace is added. A first strike into a cold sector therefore costs nothing extra.
- **Every strike weapon counts alike,** the emergency collapse after a miss included.
- **A suppressed strike is silent here too.** A strike that succeeds against a suppressed target (`reconnaissance.md`) pays no trace detection and leaves no trace.
- The rule makes no random draw. The two numbers are constants in `scripts/sim/balance.gd`, with a test each.
- **The readout** names the sector as now and, when the sector has live traces, says how many and what a successful strike there would add, for example `Sector: NE · 2 live traces (+20 detection on a hit)`.
- **The turn report and the log** give the trace detection its own line when it is more than 0, apart from the strike's own detection.
- **The map shades each sector that has a live trace,** stronger for more traces, and the player can read from the map how many traces a sector has and in how many turns the next one fades. The legend names the shading. The shading uses the palette's amber, translucent; the spec proposes the strengths for the owner.
- **The replay test** (order 153) compared play with Stage 5. Detection now differs whenever two strikes share a sector, so the test gets a new recording made on this stage, by a tool order, and its name and comments say what it now guards: that later stages do not change play by accident.
- **The balance check** prints both blocks. The counts will move, since a policy that strikes everything now pays for it. The spec's rows for this stage are marked `PENDING` and are filled in by a spec order after the rule is built. No number is tuned to restore the old counts.
- The field manual explains traces in a few lines, with its numbers read from `scripts/sim/balance.gd`.
- Every other test of earlier stages still passes; where one read a detection that this rule changes, the spec is revised first.

**For the owner to judge by playing:** whether a warm sector changes what you do; whether the Quantum Spy now has a clear use; whether 10 detection and 5 turns are felt without being punishing; whether the shading reads at a glance.

Out of scope for Stage 7b: sectors that are more or less hostile; a survey of a sector; neighbours that react to a strike; invented sector names; any change to which civilizations are threats.

## Stage 8: who is a threat (finished 2026-12-30)

**Goal:** mercy is often right, and knowing whom to spare is worth something. About
half of all civilizations are threats instead of four in five, leaving a harmless one
alone costs nothing, and a game starts with fewer latent threats so that it does not
grow too long. The three numbers, the one rule and the simulation behind them are in
`hub/decisions.md`, "Who is a threat".

Order of work:

1. **Specs.** Revise `signals.md` (the limit, and its tables of shares), `archive.md` (the second roll of taking no action), `turn_and_endings.md` (the starting threats, the constants table, result rows marked `PENDING`), `field_manual.md` (what marks a threat).
2. **The rule and the numbers**, with their tests, and a new recording for the replay test. Then a short spec order fills in the `PENDING` result rows from the printed blocks.
3. **The field manual's entry.**

Acceptance:

- **The limit.** `THREAT_SCORE_LIMIT` is 85. Nothing else in the rule of `signals.md` R7 changes: an aggressive civilization is a threat whatever its score, a Hunter is always one, and the score is computed as before. A test checks, over a large fixed number of seeded signals, that the share of civilizations that are threats lies between 43% and 53%.
- **Sparing a harmless civilization costs nothing.** In taking no action, the roll of `SPARE_CIV_THREAT_CHANCE` is made only for a signal that is a threat (and, as before, a civilization that was uncatalogued, and whose first roll did not succeed). For a signal that is not a threat no roll is made at all, so the order of random draws changes; `turn_and_endings.md` states the new order. The log line of that roll is unchanged.
- **A game starts with 8 latent threats.** `INITIAL_THREATS` is 8.
- **Striking a harmless civilization costs what it did:** `STRIKE_HARMLESS_STABILITY_LOSS` stays 5.
- The three numbers are constants in `scripts/sim/balance.gd`, each with a test of its value. No other number of the rules changes.
- **Known worlds** follow from this without a change to their rules: a spared harmless civilization is still recorded and never develops. A test spares one and plays 50 turns on.
- **The field manual says what marks a threat,** in words and without the formula: a source that is closing, a broadcast, and a short range each make a civilization more likely to be one; a far, receding, quiet one is likely harmless; no reading is certain, and a probe or a spy can settle it. It also says that leaving a harmless civilization alone is safe and that leaving a threat alone is not. Any number it gives is read from `scripts/sim/balance.gd`.
- **The replay test** gets a new recording made on this stage, by a tool order, since both the signals' threats and the order of draws change.
- **The balance check** prints both blocks. The counts will move a good deal. The spec's rows for this stage are marked `PENDING` and are filled in by a spec order after the rule is built. No number is tuned to restore the old counts.
- Every other test of earlier stages still passes; where one relied on a signal being a threat at the old limit, or on the roll that is no longer made, the spec is revised first and the test follows it.

**For the owner to judge by playing:** whether you now hesitate before striking; whether the clues on the scope and the readout are enough to choose by; whether a probe or a spy is worth its price when you are unsure; whether a game of about 50 turns is the right length.

Out of scope for Stage 8: new clues or new readout lines; any change to the technosignature estimate; a larger penalty for striking the harmless; hostile regions; difficulty levels.

## Stage 8b: a strike that is seen (finished 2026-12-30)

**Goal:** striking a harmless civilization is dangerous for one plain reason: the
strike can be seen, and someone else may learn where you are. It may add a latent
threat, and it no longer costs stability. The balance check gains a player who reads
the clues, so that its counts say something under the rules of Stage 8. The rule,
the number and the simulation behind them are in `hub/decisions.md`, "A strike that
is seen".

Order of work:

1. **Specs.** Revise `weapons.md` (what a confirmed strike on a harmless civilization does), `turn_and_endings.md` (the order of random draws, the constants table, the third policy of the balance check, result rows marked `PENDING`), `field_manual.md` (the entry).
2. **The rule**, with its tests, the third policy, and a new recording for the replay test. Then a short spec order fills in the `PENDING` rows from the printed blocks.
3. **The field manual's entry.**

Acceptance:

- **A confirmed strike on a harmless civilization may add a latent threat.** When a strike destroys a civilization that is not a threat, one roll is made: with a chance of `STRIKE_HARMLESS_THREAT_CHANCE` (0.5) the latent threats rise by one. This holds for every weapon, and for an emergency collapse that succeeds. The roll comes after the salvage is paid; `turn_and_endings.md` states its place in the order of draws.
- **It no longer costs stability.** `STRIKE_HARMLESS_STABILITY_LOSS` and its log line are removed. A test checks that stability is unchanged by such a strike.
- **A suppressed strike is not seen.** A strike on a target that a Quantum Spy suppresses makes no such roll and adds no threat, as it adds no detection and leaves no trace.
- **The log says which happened.** The line about limited strategic value stays. When the roll adds a threat, a second line says that the strike was seen and that strategic risk has increased; the analyst words it in the voice of the other log lines. The turn report needs no new line: it already shows the change in latent threats.
- **Nothing else about a strike changes:** its cost, its chance to hit, its detection, its trace in the sector, the salvage, and everything about a strike on a threat or a Hunter.
- **Waiting it out after a failed strike is unchanged,** also for a harmless civilization: you fired, and it can add a latent threat.
- `STRIKE_HARMLESS_THREAT_CHANCE` is a constant in `scripts/sim/balance.gd` with a test of its value. Tests cover: the roll made and a threat added, the roll made and none added, no roll for a threat, no roll for a Hunter, no roll when suppressed, no roll when the strike misses.
- **The balance check has a third player, the careful policy.** It takes the sensible policy's three steps each turn. It strikes a Hunter and a known world that has returned. It strikes any other signal that looks civilized only when the threat score, worked out from what the readout shows without a probe or a spy (the source, the measured range, the shift, the shape of the signal; no traits), is above `THREAT_SCORE_LIMIT`; otherwise it takes no action. After a miss it does what the sensible policy does. It plays the same 200 seeds, and the test run prints a third block, "balance, careful policy", in the form of the other two. The fixed and the sensible policy are unchanged, so that their counts can still be compared with earlier stages.
- **The field manual** says, in the section on what marks a threat or beside it, that destroying a harmless civilization can add a latent threat because the strike may be seen, that a suppressed strike cannot, and that it costs no stability. Any number is read from `scripts/sim/balance.gd`.
- **The replay test** gets a new recording made on this stage, by a tool order.
- **The balance check** prints three blocks. The spec's rows for this stage are marked `PENDING` and filled in by a spec order after the rule is built. No number is tuned to the counts.
- Every other test of earlier stages still passes; where one relied on the stability loss, the spec is revised first and the test follows it.

**For the owner to judge by playing:** whether a wrong strike now feels like a mistake with a reason; whether half a chance is the right weight, or it should be certain; whether the log makes clear what happened.

Out of scope for Stage 8b: any change to who is a threat; new clues; a change to waiting it out; hostile regions; difficulty levels.

## Paused for playtesting (since 2026-12-30)

**No stage is current.** Version 0.8.1 is the playtest build: it is on `main`, and
`main` is exported for the browser (see "Web build and itch.io" in `README.md`).
The factory is not run for this game until the owner opens the next stage here.
If it is started all the same, the planner plans nothing: there is no stage to
plan for, and the faults a verifier reported wait for the next stage.

What the owner is judging by playing, from Stages 6b to 8b:

- **Triangulation:** whether a second strike in a warm sector feels like a real cost (+10 detection, 5 turns); whether the amber shading on the map is right at 10, 16, 22 and 28%.
- **The spy:** whether spying first is worth its price, now that it avoids the trace and hides a strike on a harmless civilization.
- **Who is a threat:** whether you hesitate before striking; whether the clues on the scope and the readout are enough to choose by; whether a probe or a spy is worth its price when you are unsure.
- **A strike that is seen:** whether a wrong strike feels like a mistake with a reason; whether half a chance is the right weight, or it should be certain; whether the log line makes clear what happened.
- **Length:** whether a game of about 50 turns is right.
- **The map:** whether a world read beyond 100 light-years should be pinned to the rim.

## Later stages

- **After that:** hostile regions and a sector survey; worlds that go quiet or die out, and that react to the player; more technologies; diplomacy; crisis events; lore and endings.
