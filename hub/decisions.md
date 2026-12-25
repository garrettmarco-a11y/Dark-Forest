# Decisions and open questions

The owner's word on anything a spec could get wrong. This file overrides every
spec and, where it says so, the prototype in `reference/`.

## Working decisions

- **Engine:** Godot 4.8, GDScript.
- **The Python prototype is the authority for Stage 1** (owner, 2026-12-25). The copy in `reference/` is the PyQt6 game as of August 2026. Stage 1 rebuilds its rules exactly, apart from the corrections below. Changes of design wait for a later stage.
- **The Python game is no longer developed** (owner, 2026-12-25). From Stage 1 on, the Godot game is where the design moves forward.
- **Music stays out of the repository until Stage 3** (owner, 2026-12-25).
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
- **Cost, effectiveness and detection are as in the prototype:** the resources are spent, the roll is made against effectiveness, and detection rises by the prototype's rules for that weapon.
- **On success, intel is added to the readout** and stays there for as long as that signal is on the scope. A Stealth Probe reveals the true origin class, the true modulation family, and whether a technosignature is present. A Quantum Spy reveals all of that plus the threat profile (hostile indicators or none) and the traits. If both have been used, both blocks are shown. If only the probe has been used, the readout suggests the Quantum Spy for the threat profile.
- **On failure, nothing is learned** and that weapon is spent for this signal. If the target is a threat, detection rises by 20 as for any failed action in the prototype. There is no emergency-collapse choice; that follows a failed strike only.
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
- **For Stage 2:** a right answer on the frequency analyzer takes one turn off the project in progress, in place of research points.

## Oddities kept for now

Things in the prototype that look unintended. Stage 1 rebuilds them as they are;
the owner decides after playing (Stage 4).

- The text readout names the modulation family outright, which gives away the answer to the frequency analyzer.
- A decoy "saves" the player only when a strike on the Hunter succeeds, and the Hunter then stays.
- Stability decays every turn until the secret police are bought, and no longer decays by itself afterwards.
- The "resources exhausted" ending needs resources below zero, and every purchase is refused when it cannot be afforded, so ordinary play appears unable to reach it.
- The Quantum Spy is described as suppressing technology, and nothing in the rules does that.

## Not yet decided

The planner plans nothing listed here.

- Whether a run should have difficulty levels or a different number of starting threats.
- Saving and loading.
- Everything under "Later" in `hub/gdd.md`.
