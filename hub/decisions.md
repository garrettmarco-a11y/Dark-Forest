# Decisions and open questions

The owner's word on anything a spec could get wrong. This file overrides every
spec and, where it says so, the prototype in `reference/`.

## Working decisions

- **Engine:** Godot 4.8, GDScript.
- **The Python prototype is the authority for Stage 1** (owner, 2026-12-25). The copy in `reference/` is the PyQt6 game as of August 2026. Stage 1 rebuilds its rules exactly, apart from the corrections below. Changes of design wait for a later stage.
- **The Python game is no longer developed** (owner, 2026-12-25). From Stage 1 on, the Godot game is where the design moves forward.
- **Music stayed out of the repository until Stage 4** (owner, 2026-12-25), when it was added under `audio/music/`.
- **Development style:** a small complete playable loop first, then systems added in stages.
- **Rules and interface are separate.** Rules live in `scripts/sim/` as `RefCounted` classes and never need a scene. Interface code in `scripts/ui/` calls the rules and shows the result; it does not implement rules.
- **Randomness is injected.** One `RandomNumberGenerator` is passed into the rules, so a test can fix the seed. The Godot build need not reproduce Python's random sequences; it must reproduce the rules and their probabilities.
- **Balance numbers live in one script** (`scripts/sim/balance.gd`) as named constants, and the upgrade tree is data, so the owner can tune them after playing.
- **Rules never return markup.** The prototype builds HTML strings inside its rules. In Godot the rules return plain values and the interface formats them (BBCode in a `RichTextLabel`). The words of each message stay the same as the prototype's.
- **No timers in the rules.** The prototype waits one second before the next signal after an action. That pause, if kept, belongs to the interface.
- **Display names and internal ids are distinct** wherever behaviour depends on identity.
- **Dependencies:** no addons without a concrete need.

## Corrections to the prototype

Where the Godot build must differ from `reference/` in Stage 1.

- **Destroying a tomb world always moves the game on.** In `handle_event_choice`, the prototype calls `_advance_after_action()` only inside the one-in-four disaster branch, so three times in four the game stops responding. Correct behaviour: the disaster is still a one-in-four chance (internal stability falls by 50), and the next signal arrives either way.
- **An ending stops the game.** After the "First Contact" and "A New Path" endings the prototype still calls `_advance_after_action()`. Once any ending is reached, nothing further happens until New Game.
- **Special projects are per game.** The prototype reveals "Decode Ghost Signal" by changing a class-level table, so it stays revealed in the next game. In Godot, what is revealed belongs to the game in progress and is reset by New Game.
- **The analyzer's seed does not use Python's `hash`.** That matters in Stage 2; noted here so nobody copies it.

## Reconnaissance and the intel readout

Decided by the owner on 2026-12-25, from his notes on a later version of the
Python game that has been lost. This replaces the prototype's behaviour, in
which a successful probe or spy counts as a kill.

- **The Stealth Probe and the Quantum Spy gather intelligence and nothing else.** They never neutralize a target, never change the number of threats remaining, and grant no salvage.
- **Using one does not end the turn.** The same signal stays on the scope and the player may then use the other, strike, or take no action. Each of the two may be used once on a signal.
- **The Quantum Spy is half the price, silent, and it suppresses** (owner, 2026-12-26, for Stage 4b). Its base cost is 51, half the prototype's 102. Like the Stealth Probe it never raises detection, whether it succeeds or fails. Its roll against effectiveness is unchanged, and a hive mind is still immune to it.
- **Tech suppression is real.** After a successful Quantum Spy, a strike that succeeds against that signal adds no detection. This is what the weapon's description always promised and no rule did. It lasts until the next signal arrives and changes nothing else about a strike.
- **Reconnaissance never raises detection.** That now holds for both weapons, on success and on failure.
- **Why the spy.** Simulated over 600 games with the sensible policy, made to spy on every civilization it could afford: never spying won 38.8%; spying under the old rules won 26.7%. Silent at full price won 30.2%; with suppression as well, 32.3%; the same at half price, 36.8%, about level for a player who spies on everything, so spying with judgement is a gain. Also ignoring the "powerful" penalty added almost nothing (37.2%) and is left out. The spy is the only way to see "powerful" before striking; a strike on a powerful target hits 30 points less often and adds 30 detection.
- **Each source of intelligence answers one question.** The analyzer: is it a civilization? The Stealth Probe: is it hostile? The Quantum Spy: how dangerous is it to attack, and can it be done quietly?
- **The Stealth Probe is cheap and silent** (owner, 2026-12-26, after playing Stage 2). Its base cost is 30, half the prototype's 60. It never raises detection, whether it succeeds or fails and whatever the target. Its roll against effectiveness is unchanged. The Cloaked and Phantom upgrades keep their effectiveness bonuses and lose their detection reductions, which no longer do anything.
- **Why.** Simulated over 600 games with the sensible policy, made to probe every civilization it could afford: never probing won 46.5%; probing under the old rules won 23.2% at full price and 14.0% at half price, because every probe raised detection (30 against a powerful target, 20 for a failure against a threat) and a cheaper probe was simply used more. Half price and silent won 43.3%, about level for a player who probes everything, so probing with judgement is a gain. About four civilizations in five are hostile, so the probe's answer changes the decision only now and then. A bonus to a strike that follows a successful probe (45.3% with +25) is held in reserve until the owner has played this version.
- **On success, intel is added to the readout** and stays there for as long as that signal is on the scope. A Stealth Probe reveals the threat profile (hostile indicators or none). A Quantum Spy reveals the threat profile and the traits. Neither reveals the origin, the modulation or the technosignature. If both have been used, both blocks are shown. If only the probe has been used, the readout suggests the Quantum Spy for the traits. (Changed by the owner on 2026-12-26 for Stage 2; before that the probe revealed origin, modulation and technosignature, which the readout already showed.)
- **On failure, nothing is learned** and that weapon is spent for this signal. Neither weapon raises detection when it fails. There is no emergency-collapse choice; that follows a failed strike only.
- **Intel is cleared when the next signal arrives.**
- **Signatures are catalogued by reconnaissance** as by any other action.
- **Against anomalies and Hunters:** unchanged from the prototype. Anomalies cannot be targeted. A Hunter can be struck but reconnaissance does nothing to it beyond its cost.

## One resource

Decided by the owner on 2026-12-25 after the first playtest: having resources,
research points and upgrade points was confusing and redundant. This replaces
the prototype's research economy from Stage 1b on.

- **Resources are the only currency.** Research points and upgrade points do not exist: no starting amount, no income, no bonus for a kill, no field on the screen.
- **Each upgrade has one price in resources, equal to its former upgrade point cost.** Its former research point cost is dropped.
- **Paying starts the research.** The price is taken when the upgrade is queued. There are no refunds and no cancelling.
- **One project at a time, three turns each, in the order queued.** When a project finishes the upgrade is owned. There is no separate purchase.
- **A prerequisite must be owned** before the next upgrade in its line can be queued.
- **Resource income and salvage are unchanged.**
- **The balance check also plays a "sensible" policy**, so that each stage shows how a player who uses the systems fares. In addition to the fixed policy's rules, before acting on a signal it: establishes the secret police when it has 150 plus 200 in hand; raises the scramblers by a level when internal stability is below 80 and it has 75 plus 200 in hand; and queues the first upgrade it does not own or have queued from this list when it has the price plus 200 in hand: Relativistic Precision, Relativistic Logistics, Improved Cloaking, Relativistic Silent, Dimensional Logistics, Dimensional Void, Advanced Decoys.
- **Why these prices.** Simulated on the Stage 1 build over 400 games with that policy: with three currencies it won 36.5% of games and owned 2.4 upgrades; with one resource at these prices, 45.0% and 3.1 upgrades. Spending everything won 41.5% and keeping 400 in hand won 37.0%, so both too little and too much research cost games. At one and a half times these prices the three were 37.2%, 36.2% and 34.2%, which is too flat to be a decision. These figures are orientation, not targets.
- **The frequency analyzer** (Stage 2): a right answer takes one turn off the project in progress, in place of research points.

## The scope and the frequency analyzer

Decided by the owner on 2026-12-26 for Stage 2. In the prototype the analyzer
had no puzzle: the readout printed the modulation, the scope coloured its trace
by modulation, the spectrum was never ambiguous, and a right answer gave for
nothing everything a Quantum Spy gives.

- **The modulation is read, not told.** The readout shows `Modulation family: unresolved` until the analyzer has verified it. Nothing else in the readout, the log or a tooltip names the modulation of the signal on the scope before then.
- **The scope shows modulation by shape and Doppler by colour.** The six trace shapes are the prototype's (`_wave_y` in `reference/scope_widget.py`). The trace colour, the background wash, the label and the scroll come from the Doppler phase, with the prototype's four themes. A Hunter shows the prototype's red alert theme. An anomaly, or no signal, shows standby. The prototype's colours by modulation are not used, on the scope or on the analyzer's answer buttons.
- **Each source of intelligence tells a different thing.** The analyzer: the modulation, and whether a technosignature is present. The Stealth Probe: the threat profile. The Quantum Spy: the threat profile and the traits.
- **The analyzer is free, and a mistake is dangerous.** It costs no resources. Two attempts a signal. A wrong answer costs an attempt and raises detection by `DECIPHER_FAIL_DETECTION` (10). It does not end the turn.
- **A right answer** adds `Verified modulation` and `Technosignature` (confirmed, artificial origin; or not detected, natural) to the readout until the next signal, and takes one turn off the research project in progress. It gives no resources.
- **The spectrum** has ten bands. Each band is the modulation's profile value (the prototype's `_PROFILES`) plus a whole number drawn evenly from minus A to plus A, held between 5 and 100, and the ten are then divided by the largest. The second attempt shows a fresh draw.
- **Distant signals are noisier.** A = 12 + (distance × 3) ÷ 10, rounded down: 12 at distance 1, 42 at distance 100. The prototype used 12 everywhere. Tested with a reader that picks the nearest profile: 100% right at 12, about 99% at 20, 91% at 30, 82% at 40. Natural noise and complex beat are the pair that gets confused, which is the pair that separates a rock from a civilization.
- **The analyzer and the scope use none of the game's random draws.** Their seeds are worked out from the signal's own values (and the attempt number, for the spectrum) by plain arithmetic and feed a generator of their own. Adding them must not change the outcome of any seeded game or test.
- **Where it is closed:** on an anomaly, on a Hunter, while a failed-strike choice is pending, after the game is over, after a right answer, and after two wrong ones.
- **Only the owner can judge the look.** Tests cover the rules, the spectrum and the trace maths. How the scope and the analyzer look and feel is settled by the owner's playtest before the presentation stage builds on them.

## The title screen, the field manual and music

Decided by the owner on 2026-12-26 for Stage 4.

- **The title screen keeps the prototype's parts** (`TitleScreen` in `reference/darkforest.py`): the title, the tagline, Begin Monitoring, the music volume slider and the music credit. It adds a live scope behind the title, a Field Manual button, a Quit button and the version number.
- **The version is the project's own.** It is `config/version` in `project.godot`, shown as `v0.4.0`. Only the owner changes it; no order does. The first number stays 0 until release, the second is the stage, the third is for fixes.
- **The scope on the title screen is the real one** from Stage 2, showing each modulation in turn. It carries no label, so it teases the shapes without teaching them; the manual teaches.
- **The field manual exists because the modulation is now read, not told,** and nothing else in the game teaches the six shapes. It draws each shape with the real scope, so it can never disagree with the game. It can be opened from the title screen and during a run, and opening it never affects a run.
- **Music is in the repository,** under `audio/music/`, with `tracks.json` naming the title track and the order of the gameplay tracks, and `CREDITS.md`. It is by DSTechnician, from Pixabay, and the credit is to be kept wherever the game is distributed. The owner put these files there; the factory does not change them.
- **Which music plays** follows the prototype (`audio_manager.py`): the title track on the title screen, the gameplay tracks in turn during a run.
- **The volume is remembered** between launches, in `user://settings.cfg`. It starts at 55, the prototype's value.
- **Only the owner can judge the look and the sound.** Tests cover what is on each screen, what each button does and which track is chosen.

## The oddities, settled

Decided by the owner on 2026-12-26 for Stage 3. Each was something the prototype
did that looked unintended; Stages 1 and 2 kept them as they were.

- **A decoy saves the player when a Hunter arrives.** In the prototype a decoy was spent only when a strike on a Hunter succeeded, and the Hunter then stayed, so owning a decoy made a good strike worse. Now: when a Hunter's countdown runs out and the player has a decoy, the Hunter takes the decoy and leaves, and the game goes on. A successful strike destroys the Hunter and costs no decoy.
- **The Quantum Spy's "tech suppression"** was the fourth oddity. It is settled under "Reconnaissance and the intel readout" and built in Stage 4b.
- **The secret police slow the decay of stability; they do not stop it.** In the prototype stability fell by 1 to 3 a turn until the secret police were established and never again afterwards, so one purchase switched the system off. Now it goes on falling by 0 or 1 a turn. Simulated over 600 games with the sensible policy: it won 46.5% before and 40.7% after, and the turns on which low stability leaked detection rose from about 1 a game to about 9. The owner may tune the two numbers after playing.
- **There is no "Resources Exhausted" ending.** It needed resources below zero, and every purchase is refused when it cannot be afforded, so it could not happen. Being short of resources is its own punishment.
- **Hunters, measured:** with the sensible policy a Hunter appears in about half of all games and its arrival ends about 1 game in 70, because that policy strikes a Hunter at once. The decoy matters to a player who cannot afford the strike or keeps missing.

## The console look

Decided by the owner on 2026-12-27 for Stage 5.

- **One look, set in one place.** The title screen, the play screen and the field manual share one theme, so a later stage inherits it without restating it.
- **The palette is the prototype's blue-black** (`_apply_global_stylesheet` and the title screen in `reference/darkforest.py`), not a green or amber terminal. That leaves green, amber and red free to mean something.

  | Name | Value | Used for |
  |---|---|---|
  | Background | `#0e0e1a` | Behind everything |
  | Panel | `#1c1c2c` | Panels, the readout, the log |
  | Border | `#4a4a62` | Panel and button borders |
  | Text | `#ececf2` | Running text and labels |
  | Dim text | `#a8a8bc` | Captions, details under buttons |
  | Disabled text | `#666680` | A disabled button's label |
  | Disabled fill | `#2a2a38` | A disabled button |
  | Primary | `#0d3d6e` | Begin Monitoring, New Game |
  | Primary, hovered | `#1a6ec0` | The same, under the pointer |
  | Calm | `#4caf7a` | The detection meter below 50 |
  | Amber | `#e0a030` | The detection meter from 50 |
  | Danger | `#d04848` | The detection meter from 75; the accent on Dimensional Collapse |
  | Shade | `#080812` at 92% | Behind the game-over panel |

  The first nine and the shade are the prototype's. Calm, amber and danger are new, since the prototype's meter had one colour. The owner will adjust values after seeing them.
- **A monospace font for what is read as data:** the readout, the log and every number. Headings, buttons and running text keep the regular font, so the screen is easy to scan. The font is JetBrains Mono NL, in `fonts/` with its licence and `CREDITS.md`; the owner put it there and the factory does not change it.
- **The detection meter changes colour at 50 and at 75.** These are for the eye only. No rule reads them, so they are kept with the palette and not in `scripts/sim/balance.gd`.
- **Only Dimensional Collapse is marked as dangerous,** because it is the one action that harms the universe.
- **An ending covers the screen.** The game-over message was already a centred panel; it now sits on a shade that stops every click, with a larger title and a run summary of four values the game already tracks: turn, detection, stability, resources. No new counters are kept for it.
- **No screen effects yet:** no scanlines, glow or animation in this stage.
- **The version becomes `v0.5.0`.**
- **Only the owner can judge the look.** Tests cover that the theme is applied, which font and colour each part uses, the meter's bands and that the overlay blocks the screen.

## Worlds that remember

Decided by the owner on 2026-12-27 for Stage 6.

- **Why.** The premise says a spared world can grow into a threat. Until now a signal was gone once the player decided, so sparing cost nothing later.
- **Every spared civilization is listed. Only real threats come back.** A world that was never a threat stays quiet for the rest of the run, and the player is not told which those are. A world that was a threat develops in three stages and returns to the scope.
- **A grown world hurts through detection,** the rule the player already knows: an advanced world adds 1 detection every turn until it is dealt with.
- **A return is a second chance at a rising price.** A developing world costs a quarter more to strike. An advanced world is powerful, by the existing rule.
- **A return is honest information:** if a world came back, it was a threat.
- **Sparing a returning world does not repeat the escalation rolls.** The world itself is now the consequence.
- **Victory does not change** in this stage.
- **The numbers:** growth 0.10 a turn, return 0.20 a turn, 1 detection a turn for each advanced world, cost times 1.25 from developing.
- **Why harmless worlds never return.** In the first draft every spared world could return. Simulated over 400 seeded games, a player who spares distant, receding worlds fell from 43% wins to 16%, and to 27% at the gentlest numbers, while a player who strikes everything stayed at 36%. Sparing became simply wrong, which removes the game's dilemma. Most of the harm came from harmless worlds taking up turns.
- **What the simulation showed for the rule as decided** (same 400 games, same sparing player): 39% if a returning world is struck at once, 24% if the player waits until it is advanced, 16% if returns are ignored. Striking everything stays at 36%. An average game had 3 to 4 spared worlds and 2 to 4 returns. The sparing player is a stand-in for a careful human, not a measurement of one.
- **Worlds that go quiet or die out on their own** are wanted, and come later.
- **The version becomes `v0.6.0`.**

## After the Stage 6 playtest

The owner played Stage 6 on 2026-12-27. Decided for Stage 6b:

- **A returning world should bring something new.** The owner liked returns but did not want the same world back with the same reading. A world now returns once for each new stage it reaches. So that this still gives the player time to act, the chance is 0.50 a turn while a world is due.
- **An advanced world keeps returning** at 0.20 a turn, because it is broadcasting and would otherwise raise detection for the rest of the run with no way to reach it.
- **What the simulation showed** (400 seeded games on the Stage 6 build, a player who spares distant, receding worlds):

  | Rule | Strikes returns at once | Waits for advanced | Ignores returns |
  |---|---|---|---|
  | Stage 6 as built | 38% | 22% | 15% |
  | New stage only, 0.20 | 30% | 18% | 18% |
  | New stage 0.50, advanced again 0.20 (decided) | 35% | 18% | 12% |

  A player who strikes everything wins 37% under all three. At 0.20 the careful player loses the cheap early chance and sparing falls behind, which is why the chance was raised.
- **Only spared worlds are known worlds.** A world destroyed on first contact is not listed; the owner met this and agreed it is right.
- **The scope must not change size.** Its height followed the readout's text and jumped after an event.
- **A turn report** pops up after each action, because the log alone was easy to miss. It fades by itself and never needs dismissing.
- **Clicking the scope opens the analyzer.**
- **Income is shown beside the resource total.**
- **Waveforms vary within a family,** not only by colour. The shape was already the modulation family, the colour the Doppler phase and the noise the distance; every signal of a family was otherwise identical.
- **The screen says each thing once.** The owner reads the panels but found repeated information slow to get through. The list is in the roadmap.
- **The version becomes `v0.6.1`.**

## The galactic map

Decided by the owner on 2026-12-29 for Stage 7.

- **A map that only shows, first.** It changes no rule. Rules that use sectors come in a later stage, once the owner has seen whether the map is worth having.
- **The game knew only a signal's distance.** A bearing is added for each signal, from the signal's own data, so the game's random draws and the balance counts do not move.
- **A radial chart** centred on the listening post, with rings at 25, 50, 75 and 100 light-years and eight sectors named like a compass (N, NE, E and so on). Invented sector names are a hook for lore later.
- **A full-screen view on a button,** like the field manual. The Known Worlds panel stays on the play screen as the quick view; its space is too small for a readable map.
- **Worlds struck on first contact are on the map** as a dim mark, so the map is the record of the whole run. They are still not known worlds and are not in the panel's list.
- **Natural signals are not on the map.** They would outnumber everything else and carry no decision.
- **The current signal's marker shows the uncertainty of its reading** until a probe or the analyzer verifies it, so reconnaissance can be seen.
- **The map never tells the player more than the rest of the screen does.** A quiet world looks the same whether or not it is a threat.
- **Only the owner can judge how it reads.** Tests cover what is on the map and where.
- **The map's colours are approved** (owner, 2026-12-29), as `console_theme.md` R1a lists them. Two are new: the signal on the scope is `#5cc8e8`, a light cyan, and the Hunter is `#ff5c8a`, a pink-red set apart from the red of an advanced world. The rest reuse the palette. They are no longer proposals.
- **The version becomes `v0.7.0`.**

## Rules for sectors

Decided by the owner on 2026-12-29 for Stage 7b, after simulation on the Stage 7 build (400 seeded games for each row).

- **Triangulation is built.** A successful strike leaves a trace in its sector for 5 turns, and each live trace adds 10 detection to the next successful strike there. A strike on a suppressed target leaves no trace and pays none, which gives the Quantum Spy a job.

  | Player | Before | With triangulation |
  |---|---|---|
  | Strikes everything, ignores the rule | 37% | 28% |
  | Strikes everything, spies first in a warm sector | 37% | 33% |
  | Spares distant, receding worlds, ignores the rule | 35% | 32% |
  | The same, spies first in a warm sector | 35% | 31% |

  Longer or stronger traces (8 turns, or 20 detection) put every player in the twenties, so the numbers stay at 10 and 5. The game becomes a few points harder; that is accepted.
- **Hostile regions are held back.** The idea was two sectors a run where civilizations are likelier to be threats, to be worked out from the map. Six strengths were tried and none gave a player who read the map more than about one point, while most broke the balance.
- **Why they could not work: about four in five civilizations are threats** (81% in these games). There is no room to make a sector more hostile than that. Making the other sectors calmer lowers the number of threats on the scope, and the game is won by striking threats: at a 56% share the win rate fell from about 37% to 13%.
- **This is a finding about the whole game,** not about sectors. It is why sparing rarely pays in any simulation so far. The next stage after 7b looks at the threat share and the number of threats needed to win together, so that mercy is often right and knowing whom to spare is worth something. Hostile regions and a sector survey come back after that.
- **Alarmed neighbours** (a strike speeding up nearby threat worlds) was set aside: Stage 6 already made sparing costly.
- **Sector names stay as compass points** for now.
- **The version becomes `v0.7.1`.**

## Who is a threat

Decided by the owner on 2026-12-30 for Stage 8, after simulation on the Stage 7b build (400 seeded games for each figure, each setting patched into a copy of the built game).

- **Two things made mercy wrong, not one.** 81% of civilizations were threats: the score gives every civilization 40 for its habitable source and up to 49.5 for being near, so one within about 60 light-years passed the limit of 60 on distance alone. And leaving a harmless civilization alone still added a latent threat 45% of the time, against about 64% for a real threat.
- **About half of civilizations are threats.** `THREAT_SCORE_LIMIT` goes from 60 to 85 (a 48% share in these games). A civilization now needs a closing source, a broadcast or a very short range to be one, or the aggressive trait.
- **Sparing a harmless civilization costs nothing.** The second roll of taking no action is made only for a threat.
- **A game starts with 8 latent threats,** not 10. Fewer threats on the scope make a longer game; 8 keeps it near 53 turns (37 before).
- **Striking a harmless civilization still costs 5 stability.** At 10 the player who strikes everything fell from 12% to 7.5% and nothing else moved.

  | Setting | Strikes everything | Strikes by the visible clues | Knows the truth | Turns |
  |---|---|---|---|---|
  | Stage 7b | 27.5% | 38.8% | 43.2% | 37 |
  | Limit 85 only, by the neighbouring runs | under 4% | about 25% | about 35% | about 65 |
  | Limit 85, harmless spared free | 3.8% | 33.5% | 44.2% | 60 |
  | **The same, 8 starting threats** | **11.8%** | **44.8%** | **55.5%** | **53** |
  | Limit 90, harmless spared free, 7 starting threats | 10.0% | 45.0% | 59.5% | 56 |

- **What it buys.** Reading the signal wins nearly four times as often as striking everything, where it was 39% against 27.5%. Knowing the truth is worth 11 points more than the visible clues, up from 4: that is what a probe or a spy can now be worth.
- **The game's own balance check uses other players** than these, so its counts will move and are recorded, not tuned.
- **The field manual says what marks a threat in words.** No new clue and no new readout line in this stage.
- **The version becomes `v0.8.0`.**

## A strike that is seen

Decided by the owner on 2026-12-30 for Stage 8b, after playing no further than the numbers: "striking a harmless world should add threat as it reveals your location to other hostiles." Simulated on the Stage 8 build, 400 seeded games for each figure.

- **A confirmed strike on a harmless civilization adds a latent threat with a chance of 0.5,** and no longer costs stability. One consequence with one reason: the strike was seen.

  | Striking a harmless civilization | Strikes everything | Strikes most | Strikes by the visible clues | Knows the truth |
  |---|---|---|---|---|
  | Stage 8: 5 stability | 11.8% | 22.0% | 44.8% | 55.5% |
  | 0.5 chance of a threat, and 5 stability | 3.8% | 11.8% | 43.5% | 55.5% |
  | Always a threat, and 5 stability | 1.5% | 5.8% | 38.2% | 55.5% |
  | **0.5 chance of a threat, no stability loss** | **6.0%** | **20.0%** | **45.5%** | **55.5%** |
  | Always a threat, no stability loss | 1.8% | 8.5% | 40.8% | 55.5% |

- **Why not certain.** The player who reads the clues still strikes a harmless civilization about 0.7 times a game by honest misreading. A certain threat costs that player 4 to 7 points for mistakes only a probe or a spy could have prevented. The owner may still choose it after playing.
- **A suppressed strike is not seen** and adds nothing. This was not simulated: the simulated players do not spy.
- **Waiting it out after a failed strike keeps its risk,** also for a harmless civilization. It fits the same reasoning.
- **The balance check gets a careful policy.** Its sensible policy strikes everything that looks civilized, which under Stage 8 wins 26 of 200 and no longer stands for a sensible player. The two older policies stay for comparison.
- **The version becomes `v0.8.1`.**

## Not yet decided

The planner plans nothing listed here.

- Whether a run should have difficulty levels.
- Saving and loading.
- Everything under "Later" in `hub/gdd.md`.
