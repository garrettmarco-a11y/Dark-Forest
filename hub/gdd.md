# Game design: The Dark Forest

## Premise

The player operates a listening post that receives signals from deep space.
The job is to find the signals that come from young civilizations and decide
what to do about each one: log it and move on, gather intelligence, or destroy
the source. Spare the wrong world and it grows into a threat. Act too often or
too loudly and something greater notices the post, and that is the end.

The game takes its premise from the "dark forest" idea in Liu Cixin's novels:
in a universe where no one can know another's intentions, staying hidden and
striking first are the only safe policies. The game asks the player to live by
that logic and feel what it costs.

In feel it is a desk job with terrible stakes, in the manner of *Papers,
Please*: one signal at a time, incomplete readings, a decision, and consequences
that arrive later.

## Design principles

- **Tension through uncertainty.** The player never has complete information. Automated readings are estimates and are sometimes wrong.
- **Consequential decisions.** Every action is permanent. There is no undo.
- **Scarcity.** Resources, research and attention are limited, so every signal is a trade.
- **Risk against reward.** Aggression removes threats and pays salvage, and raises the chance of being found.
- **The story is what the player did.** No scripted plot; the log of a run is its narrative.

## Core loop

One turn is one signal.

1. A signal arrives: an ordinary source, or now and then an anomaly or a Hunter.
2. The player reads it: Doppler shift, origin class, modulation family, range, an automated technosignature estimate, and whether its signature is already in the archive.
3. The player may gather more: reconnaissance weapons, and (from Stage 2) the frequency analyzer.
4. The player decides: take no action, or strike.
5. Consequences land: threats removed or added, detection raised, resources spent or salvaged, stability shaken.
6. Between signals the player spends what they have on research, upgrades and internal security.

A run ends in victory when every latent threat in the sector is neutralized, or
through one of two rare event endings. It ends in defeat when the post is
detected, when resources run out, or when reality itself gives way.

## Systems

### Signals and civilizations (first playable)

Every ordinary signal has a Doppler phase, an origin class, a modulation
family, a distance, zero to two traits, and hidden truths: whether it is a
civilization at all, whether that civilization is a threat, and whether it is
powerful. Only a habitable planet producing complex, mathematical or broadcast
modulation is a civilization. The readout shows estimates of some of this and
hides the rest.

### The archive (first playable)

Each signature (phase, origin, modulation) the player has dealt with is
catalogued. Leaving an uncatalogued civilization alone risks it becoming a new
threat.

### Weapons (first playable)

- **Stealth Probe** and **Quantum Spy**: reconnaissance, and never detected. The probe tells whether a civilization is hostile. The spy tells that and its traits, and suppresses the target so that a strike on it goes unnoticed. What the signal is, the player reads for themselves.
- **Relativistic Strike**: the cheap, efficient kill.
- **Dimensional Collapse**: certain, costly, and it wounds the universe each time it is used.

Cost rises with distance. Effectiveness falls against powerful and advanced
targets and rises against fragile ones. A failed strike forces a choice: an
emergency Dimensional Collapse, or wait it out and accept the exposure.

### Detection (first playable)

A single 0 to 100 measure of how close the post is to being found. Actions
raise it, more so against powerful targets. At 100 the game is lost.

### Hunters (first playable)

Once detection is high, a Hunter may lock on. It takes over the scope for a
fixed number of turns and must be destroyed, decoyed or escaped before it
arrives.

### Research and upgrades (first playable)

Research is paid for with resources, the same resources that pay for strikes,
so every project is a strike the player cannot afford. A project takes several
turns, one at a time, and the upgrade belongs to the player when it finishes.
Each weapon has a small tree (cheaper, more effective, quieter), and there are
defensive technologies and special projects that events reveal.

### Internal security (first playable)

The post's own society has a stability rating that decays over time. Low
stability leaks detection. The player can buy scramblers, establish a secret
police, send retrieval teams for salvage, build decoys, and once per game use
an emergency teleport.

### Anomalies (first playable)

Rare signals with their own choices: a ghost signal from a dead system, a spy
probe near home, a tomb world in a subspace fold. Two of them can end the game
in an unusual victory.

### The scope and the frequency analyzer (Stage 2)

The modulation family is never printed. The player reads it. An animated trace
shows it by its shape and shows the Doppler shift by its colour. A spectrum
puzzle lets the player commit to an answer: match ten bands of peaks to one of
six classes. A right answer verifies the modulation and tells whether a
technosignature is present; a wrong one raises detection. Distant signals are
noisier and can be misread. These two instruments are the game's signature look
and feel, and the three sources of intelligence each tell a different thing:
the analyzer what it is, the probe whether it is hostile, the spy its traits.

### The title screen, the field manual and music (Stage 4)

The game opens on a title screen with the scope alive behind the title and
music playing. A field manual teaches the six trace shapes and what each
source of intelligence reveals. A run has its own music.

### The console look (Stage 5)

One dark console look across the title screen, the play screen and the field
manual: the prototype's blue-black palette, a monospace font for the readout,
the log and numbers, a detection meter that turns amber and then red, and an
ending that covers the screen with a short summary of the run.

### Worlds that remember (Stage 6)

A civilization the player leaves alone goes on a list of known worlds. Those
that were threats develop, return to the scope stronger, and in the end
broadcast loudly enough to raise detection every turn. Those that were
harmless stay quiet, and the player cannot tell which is which.

### The galactic map (Stage 7)

A full-screen chart centred on the listening post: range rings, eight sectors,
the worlds the player has spared and struck, the signal now on the scope and a
Hunter closing in. It shows what the game tracks and changes no rule.

### Later

Rules for sectors; civilizations that go quiet, die out or react to the
player; more defensive and signal technologies; limited diplomacy; crisis
events and a "Harvester" end-game; discoverable lore and several endings.

## What the game is not

- Not a war game. The player commands no fleets and sees no battles, only readings and reports.
- Not a game of perfect information. A reading that is always right is a design fault.
- Not real time. Nothing happens until the player decides.
