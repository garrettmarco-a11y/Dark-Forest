# The frequency analyzer

The spectrum of the signal on the scope, the answers the player can give, what a
right and a wrong answer do, when the analyzer is closed, and the values its
panel shows.

`hub/decisions.md`, "The scope and the frequency analyzer", is the authority.
Profiles and words come from `reference/decipher_minigame.py`, and the flow from
`reference/darkforest.py`; "Source" lines name the function. Where the two
differ, the decision wins (see "Differences from the prototype").

Owned by other specs, and only referred to here:

- `scope.md`: the trace, its themes, and all drawing inside the scope.
- `signals.md`: the signal's fields, and the base readout with its `Modulation family` line.
- `reconnaissance.md`: the Stealth Probe, the Quantum Spy and their intel blocks.
- `research_and_upgrades.md`: taking a turn off a project, and what finishing one does.
- `turn_and_endings.md`: the state, New Game, the turn, the ending check.
- `main_screen.md`: where the button and the panel sit, and when they are shown.

## What the player sees and does

The readout says `Modulation family: unresolved`. For an ordinary signal the
player can open the frequency analyzer. It shows:

- ten bars, from low to high frequency: the signal's spectrum;
- how many attempts are left, 2 on a new signal;
- six answers: `Natural noise`, `Simple pulse`, `Complex beat`, `Stepped math`, `Broadcast`, `Echo decay`;
- a way to close it.

The player compares the peaks with what the scope shows and picks an answer.

**Right:** the readout names the modulation, and gains this block until the next
signal:

```
── DECIPHERED INTELLIGENCE ──
Verified modulation: Mathematical sequences
Technosignature: CONFIRMED — artificial origin
```

The research project in progress also moves one turn forward, and may finish on
the spot. The log for that signal, with Precision one turn from its end:

```
Turn 6: Decipher success. Pattern matches Mathematical sequences.
Turn 6: Verified technosignature — artificial origin confirmed.
Turn 6: Research complete: Precision.
```

**Wrong:** detection rises by 10 and an attempt is gone. After the first mistake
the bars change to a fresh reading of the same signal. After the second the
analyzer is closed for this signal:

```
Turn 6: Decipher mismatch — spectrogram does not fit that class. +10 detection.
Turn 6: Decipher mismatch — spectrogram does not fit that class. +10 detection.
Turn 6: Analyzer exhausted on this signature.
```

Using it costs no resources and does not end the turn. The nearer the signal, the
cleaner the bars.

## Rules

### R1. Conventions

- "The signal" is the one on the scope, `current_signal`. An "ordinary signal" is neither an anomaly (`is_event`) nor a Hunter (`is_hunter`).
- Rules return plain values and plain text, never markup. (`hub/decisions.md`)
- Code compares ids, never display names or button labels.
- All arithmetic in R4, R5 and the first three steps of R6 is on integers.
- **Nothing here uses the game's generator.** No rule in this spec takes it, reads it or advances it. The spectrum has a generator of its own (R6).
- The rules live in `scripts/sim/analyzer.gd`. Function names below are suggestions; field names, ids, texts and orders are not.

### R2. State

| Field | Type | Start |
|---|---|---|
| `analyzer_attempts_left` | int | `DECIPHER_ATTEMPTS_PER_SIGNAL` (2) |
| `analyzer_verified` | bool | false |

- Both go back to "Start" at New Game and in step 2 of every turn (`turn_and_endings.md` R4), however the turn came about. So each new turn opens the analyzer again for an ordinary signal.
- Only a submitted answer (R8, R9) changes them otherwise.
- **Whether the panel is open is interface state**, not game state. Opening or closing it calls no action, changes nothing in the game and logs nothing.
- The attempt number is `DECIPHER_ATTEMPTS_PER_SIGNAL` − `analyzer_attempts_left` + 1: 1 on a new signal, 2 after one wrong answer. It is worked out, not stored.

(Source: `decipher_attempts_remaining`, `decipher_solved` in `GameState.__init__` and `next_turn`.)

### R3. Profiles and answers

(Source: `_PROFILES`, `_GUESS_OPTIONS`.)

The answers, in this order, which is also the order they are returned and shown
in. An answer's id is a signal type id.

| # | Id | Button label | Display name (`signals.md`, `anomalies.md`) |
|---|---|---|---|
| 1 | `NATURAL` | Natural noise | Natural phenomena |
| 2 | `SIMPLE` | Simple pulse | Simple repeating pattern |
| 3 | `COMPLEX` | Complex beat | Complex modulation |
| 4 | `MATHEMATICAL` | Stepped math | Mathematical sequences |
| 5 | `BROADCAST` | Broadcast | Directed broadcast |
| 6 | `REPEATING_ECHO` | Echo decay | Repeating Echo |

The label is on the button. The log and the verified block use the display name.

The profiles. Band 1 is the lowest frequency, band 10 the highest:

| Id | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| `NATURAL` | 45 | 62 | 38 | 71 | 55 | 48 | 66 | 42 | 58 | 50 |
| `SIMPLE` | 88 | 18 | 22 | 20 | 85 | 15 | 18 | 22 | 82 | 20 |
| `COMPLEX` | 35 | 72 | 40 | 68 | 45 | 70 | 38 | 65 | 42 | 36 |
| `MATHEMATICAL` | 15 | 78 | 12 | 80 | 14 | 82 | 16 | 79 | 13 | 18 |
| `BROADCAST` | 28 | 38 | 55 | 62 | 92 | 60 | 54 | 40 | 30 | 25 |
| `REPEATING_ECHO` | 90 | 48 | 28 | 18 | 12 | 8 | 6 | 5 | 5 | 5 |

No ordinary signal is `REPEATING_ECHO`, so `Echo decay` is always a wrong answer
(Open question 1).

### R4. Noise

(`hub/decisions.md`; the prototype uses 12 at every distance.)

A = 12 + (`distance` × 3) ÷ 10, the division rounded down. In GDScript:
`12 + distance * 3 / 10` on ints.

| Distance | 1 | 3 | 4 | 10 | 50 | 99 | 100 |
|---|---|---|---|---|---|---|---|
| A | **12** | 12 | 13 | 15 | 27 | 41 | **42** |

It uses the true `distance`, not the estimated range.

### R5. The seed

The seed is a whole number made from seven fields of the signal and the attempt
number (1 or 2). Each field is first turned into an index that starts at 0:

| Field | Index | Values |
|---|---|---|
| `phase` | `BLUE_SHIFT` 0, `RED_SHIFT` 1, `NEUTRAL` 2 | 3 |
| `source` | `HABITABLE_PLANET` 0, `GAS_GIANT` 1, `NEUTRON_STAR` 2, `ROGUE_PLANET` 3, `BINARY_SYSTEM` 4 | 5 |
| `signal_type` | `NATURAL` 0, `SIMPLE` 1, `COMPLEX` 2, `MATHEMATICAL` 3, `BROADCAST` 4 | 5 |
| `distance` | `distance` − 1 | 100 |
| `threat_level` | `threat_level` − 1 | 100 |
| `range_error` | `range_error` + 8 | 17 |
| `confidence` | `HIGH` 0, `MODERATE` 1 | 2 |
| attempt number | attempt − 1 | 2 |

Then, in this order:

```
seed = phase
seed = seed * 5   + source
seed = seed * 5   + signal_type
seed = seed * 100 + distance index
seed = seed * 100 + threat_level index
seed = seed * 17  + range_error index
seed = seed * 2   + confidence
seed = seed * 2   + attempt index
```

The same as one sum: phase × 17,000,000 + source × 3,400,000 + signal type ×
680,000 + distance × 6,800 + threat level × 68 + range error × 4 + confidence × 2
+ attempt, all as indices.

- The smallest seed is 0 and the largest 50,999,999. Two different sets of these values never give the same seed, and the two attempts on one signal have neighbouring seeds.
- **`hash` is never used**, on the signal, its signature or anything else. (`hub/decisions.md`, "The analyzer's seed does not use Python's `hash`".)
- The first three indices are the positions in the tables of `signals.md` R3 (`Ids.PHASES`, `Ids.SOURCES`, `Ids.SIGNAL_TYPES`). Reordering those lists would change every spectrum.
- Traits, `is_powerful` and the turn number are left out.
- The seed is defined for ordinary signals only. No spectrum is made for a Hunter or an anomaly.
- The seed is never given to the interface or logged, since the modulation can be read from it.

### R6. The spectrum

(Source: `generate_spectrum`, with the noise and the generator changed by
`hub/decisions.md`.)

From the signal and the attempt number:

1. Make a new `RandomNumberGenerator` and set its `seed` to the seed of R5. Do not set its `state`, and do not call `randomize()`.
2. In band order 1 to 10, make one call each of `randi_range(-A, A)`, with A from R4. No other call is made on this generator.
3. Each band's value is the profile's value plus its draw, held between 5 (`SPECTRUM_BAND_MIN`) and 100 (`SPECTRUM_BAND_MAX`).
4. Divide each of the ten by the largest of the ten, as floating-point numbers.

The result is ten floats in band order, each above 0 and at most 1, and at least
one of them exactly 1.0. The largest value in step 4 is that of step 3, not of
the profile. It is never 0, because of the 5.

- **It is worked out when asked for**, and need not be stored. Asking again gives the same ten values. Asking changes nothing: not the state, not the log, not the game's generator.
- **The second attempt is a fresh draw** around the same profile with the same A, because its seed differs.
- The same signal gives the same spectrum in every run.

**Worked example.** Blue shift, habitable planet, `MATHEMATICAL`, distance 42,
`threat_level` 57, `range_error` 3, `confidence` moderate.

- A = 12 + 126 ÷ 10 = 12 + 12 = **24**.
- Seed for attempt 1: 0 + 0 + 3 × 680,000 + 41 × 6,800 + 56 × 68 + 11 × 4 + 1 × 2 + 0 = 2,040,000 + 278,800 + 3,808 + 44 + 2 = **2322654**. For attempt 2: **2322655**.

The draws are from Godot 4.8 (`4.8.stable.official.6b1d9928d`).

| Band | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| Profile | 15 | 78 | 12 | 80 | 14 | 82 | 16 | 79 | 13 | 18 |
| **Attempt 1:** draw | 14 | 20 | 4 | 14 | 4 | 13 | −14 | −5 | 22 | −15 |
| held | 29 | **98** | 16 | 94 | 18 | 95 | 5 (from 2) | 74 | 35 | 5 (from 3) |
| result, ÷ 98 | 0.2959 | 1.0000 | 0.1633 | 0.9592 | 0.1837 | 0.9694 | 0.0510 | 0.7551 | 0.3571 | 0.0510 |
| **Attempt 2:** draw | −6 | 12 | 15 | 17 | 8 | −19 | 6 | −6 | 17 | 3 |
| held | 9 | 90 | 27 | **97** | 22 | 63 | 22 | 73 | 30 | 21 |
| result, ÷ 97 | 0.0928 | 0.9278 | 0.2784 | 1.0000 | 0.2268 | 0.6495 | 0.2268 | 0.7526 | 0.3093 | 0.2165 |

**A second one, with the largest seed and the most noise:** neutral, binary
system, `BROADCAST`, distance 100, `threat_level` 100, `range_error` 8,
`confidence` moderate. A = 42.

| | Seed | Draws, bands 1 to 10 | Held |
|---|---|---|---|
| Attempt 1 | 50999998 | −7, −15, 21, −30, 1, −39, −16, −29, 30, 40 | 21, 23, 76, 32, **93**, 21, 38, 11, 60, 65 |
| Attempt 2 | 50999999 | 33, −19, 10, −22, −32, −28, 40, −31, −20, 39 | 61, 19, 65, 40, 60, 32, **94**, 9, 10, 64 |

**Neighbouring seeds** were checked in Godot 4.8, since the seeds of similar
signals are close together. How the pairs were made, so that the figures can be
repeated:

- For each of the eight parts of the seed, at A = 12 and at A = 42, one generator with seed 55 draws 300,000 sets of the eight indices, in the order of the table, one `randi_range` each. The part under test is drawn from all its values but the last. The second seed of the pair has that part one higher. The whole is repeated with seed 56.
- A control does the same with two unrelated sets, eight draws for the first and then eight for the second.
- Each seed gives ten draws as in R6, and each band of the first is compared with the same band of the second.

What came out, as the worst band of any run:

| | Eight parts, A = 12 | Eight parts, A = 42 | Control |
|---|---|---|---|
| Correlation, either sign | 0.005 | 0.007 | 0.006 |
| Chi-square over all pairs of values, standard deviations too high | 2.9 | 6.9 | 1.8 |
| Values in groups of five: a pair of groups more or less often than expected, at most | 3.3% | 15.2% | 3.3% at A = 12, 12.6% at A = 42 |

- **No draws are visibly related**, neither those of similar signals nor those of the two attempts.
- At A = 42 there is a faint statistical dependence, strongest one step of `threat_level` apart (6.3 and 6.9 in the two runs), then `range_error` (5.7 and 3.5), the attempt (4.3 and 2.3) and `confidence` (4.2 and 4.0). It is hardly above the control in the last row, and no player can see it, so the formula stays plain.
- In 306,000 signals (102,000 at each of distance 1, 50 and 100) the two attempts never gave the same spectrum.

### R7. When it is closed

(Source: `_can_decipher`; `hub/decisions.md`, "Where it is closed".)

Submitting an answer is refused for the first of these that holds:

| # | Refusal id | When |
|---|---|---|
| 1 | `GAME_OVER` | the game is over, or no game has been started |
| 2 | `NO_SIGNAL` | there is no signal on the scope |
| 3 | `CHOICE_PENDING` | a failed-strike choice is pending |
| 4 | `ANOMALY_WAITING` | the signal is an anomaly, or an anomaly's choice is waiting (`active_event`) |
| 5 | `HUNTER` | the signal is a Hunter |
| 6 | `ALREADY_VERIFIED` | `analyzer_verified` is true |
| 7 | `NO_ATTEMPTS_LEFT` | `analyzer_attempts_left` is 0 or less |
| 8 | `UNKNOWN_ANSWER` | the answer is not one of the six ids of R3 |

- **A refusal logs nothing and changes nothing**, and returns `PLAYER_ACTS`.
- "Closed" means one of the first seven. The eighth is about the answer, not the analyzer.
- **A Hunter that arrives on an anomaly's turn** (`hunters.md` R4) is the signal on the scope while the anomaly's choice still waits. The refusal is `ANOMALY_WAITING`. On the Hunter's later turns it is `HUNTER`.
- It does not matter what has been done to the signal before, reconnaissance included.

### R8. A right answer

(Source: `_on_decipher_guess`, `_build_decipher_intel`; the reward is changed by
`hub/decisions.md`.)

The answer is right when its id equals the signal's `signal_type`. In this order:

1. `analyzer_verified` becomes true.
2. Log `Decipher success. Pattern matches {display name}.`
3. If `is_civilization` is true, log `Verified technosignature — artificial origin confirmed.` Otherwise nothing is logged about it.
4. **One turn comes off the research project in progress**, by the rule in `research_and_upgrades.md`: the same as one research step (R7 there). Its progress rises by 1. If that makes 3, the upgrade is owned from that moment, the next project in the queue starts with progress 0, and the lines of a finished project follow here: `Research complete: {name}.`, and for Decode Ghost Signal its Nemesis line and one more threat. With nothing in progress, nothing happens and nothing is logged.
5. Return `PLAYER_ACTS`.

Nothing else changes. In particular: no resources, no change of
`analyzer_attempts_left` or of detection, no catalogued signature, **no ending
check**, no new turn, no roll.

From step 1 on, the base readout gives the signal type's display name as its
modulation family (`signals.md`), and the verified block of R11 is shown. Both
last until step 2 of the next turn.

**An upgrade can therefore become owned in the middle of a turn.** Its effects
apply at once, also against the signal on the scope. It cannot happen while a
failed-strike choice is pending, because the analyzer is closed then (R7).

### R9. A wrong answer

(Source: `_on_decipher_guess`.)

Any other of the six ids. In this order:

1. `analyzer_attempts_left` falls by 1.
2. Detection rises by `DECIPHER_FAIL_DETECTION` (10), to at most 100. **No upgrade reduces it**: not a weapon's detection multiplier, not Improved Cloaking.
3. Log `Decipher mismatch — spectrogram does not fit that class. +10 detection.` The text is the same when the limit of 100 cut the rise.
4. If no attempts are left, log `Analyzer exhausted on this signature.`
5. Make the ending check of `turn_and_endings.md` R6, directly.
6. Return `GAME_OVER` if the game is over now, otherwise `PLAYER_ACTS`.

So **a wrong answer at detection 90 or more ends the game as Detected in the same
call**, on this turn's number, and the ending's log line comes last. At 89.9 it
does not.

Nothing else changes: no resources, no research, no catalogued signature, no new
turn, no roll. Nothing says what the right answer was. A detection that reaches
55 brings no Hunter now; the next turn rolls for one as usual.

The check looks at all three conditions, but in play only Detected can come of it:
the others would have ended the game before the player could act.

### R10. What the rules return for the interface

One read-only call gives what the panel needs (suggested: `Analyzer.view(state)`):

| Key | Value |
|---|---|
| `is_open` | bool: none of the first seven refusals holds |
| `refusal` | the first of those seven that holds, or `&""` |
| `attempts_left` | `analyzer_attempts_left` |
| `bands` | the ten floats of R6 for the present attempt; an empty array when closed |
| `answers` | six entries of `id` and `label`, in the order of R3; always all six |

- **It never contains the true modulation**, the seed, the attempt's draws, or which answer is right. The interface shows the bars and submits an id. It does not read `signal_type`, and does not work out a spectrum itself.
- Calling it makes no roll on the game's generator, logs nothing and changes nothing.
- The panel's words around these values, and the colours of the bars, belong to `main_screen.md`. No colour may depend on the modulation, on the answer buttons either (`hub/decisions.md`).

### R11. The verified block

(Source: `_format_signal_readout`, shortened by `hub/decisions.md`.)

A read-only call (suggested: `Analyzer.verified_block(state)`) gives an empty
dictionary until `analyzer_verified` is true. It is also empty with no signal, a
Hunter or an anomaly on the scope. Otherwise:

| Key | Value |
|---|---|
| `heading` | `── DECIPHERED INTELLIGENCE ──` |
| `modulation` | the signal type's display name |
| `is_civilization` | bool |
| `technosignature` | `CONFIRMED — artificial origin` if it is a civilization, else `NOT DETECTED — natural` |

Shown as three lines, after the base readout and before the probe and spy blocks:

1. `{heading}`
2. `Verified modulation: {modulation}`
3. `Technosignature: {technosignature}`

It has no origin, threat profile or traits. The technosignature here is the
truth. The base readout's `Technosignature index (automated)` stays as it was and
may disagree.

The prototype's look, for the interface only: heading bold `#88ffcc`; labels
bold; technosignature lime when confirmed, `#888` when not.

### R12. The one action

There is one action: submit an answer, a signal type id (suggested on the game:
`submit_analyzer_answer(answer)`). It makes the checks of R7, then does R8 or R9.
It returns `PLAYER_ACTS` or `GAME_OVER`, never `NEXT_TURN` or `CHOICE_PENDING`,
and **never starts a turn**.

Why the analyzer would refuse can be asked without acting (R10), and gives the
same reason as trying.

### R13. The reader for the accuracy test

Test code, not a game rule. It stands in for a player who reads the bars
perfectly but does not use the scope.

**The reader** gets ten band values. It divides each of the six profiles of R3 by
that profile's own largest value (71, 88, 72, 82, 92, 90), adds up the squared
differences to the ten values for each, and answers the profile with the smallest
sum. If two are exactly equal, the earlier in R3's order wins.

**The signals.** For each of the distances 1, 50 and 100:

1. Make a `RandomNumberGenerator` with seed 55, the same for each distance.
2. 2,000 times: generate an ordinary signal with it (`signals.md` R4), then set its `distance` to the distance under test. No other field is worked out again.
3. Take the spectrum for attempt 1 and let the reader answer. It is right if the answer is the signal's `signal_type`.

The test prints the three shares. **It asserts only** that the share at distance 1
is at least 99%, and that the share at distance 100 is below the share at
distance 1.

**Measured** with a throwaway script in Godot 4.8, for orientation only:

| Distance | A | This test: seed 55, 2,000 signals | 100,000 signals, seed 56 |
|---|---|---|---|
| 1 | 12 | 2,000 right, **100.0%** | 100.0% |
| 50 | 27 | 1,852 right, **92.6%** | 92.5% |
| 100 | 42 | 1,528 right, **76.4%** | 77.1% |

On a second attempt, over the same 2,000 signals: 100.0%, 92.5% and 78.5%.

What gets confused at distance 100, in the 100,000 signals:

| Truth | Read right | Most often read as |
|---|---|---|
| `COMPLEX` | 48% | `MATHEMATICAL` 22%, `BROADCAST` 22%, `NATURAL` 8% |
| `NATURAL` | 53% | `BROADCAST` 29%, `COMPLEX` 14% |
| `BROADCAST` | 92% | `NATURAL` 4%, `COMPLEX` 3% |
| `MATHEMATICAL` | 94% | `COMPLEX` 4% |
| `SIMPLE` | 98% | `BROADCAST` 1% |

`hub/decisions.md` quotes about 99% at A = 20, 91% at 30 and 82% at 40. This
reader measures 98.3%, 89.5% and 79.3% there. See Open question 2.

## Numbers

All belong in `scripts/sim/balance.gd`. The first two are there already.

| Name | Value | Source |
|---|---|---|
| `DECIPHER_ATTEMPTS_PER_SIGNAL` | 2 | `GameConstants` |
| `DECIPHER_FAIL_DETECTION` | 10 | `GameConstants` |
| `SPECTRUM_PROFILES` | the table in R3 | `_PROFILES` |
| `SPECTRUM_NOISE_BASE` | 12 | `generate_spectrum`; `hub/decisions.md` |
| `SPECTRUM_NOISE_DISTANCE_FACTOR` | 3 | `hub/decisions.md` |
| `SPECTRUM_NOISE_DISTANCE_DIVISOR` | 10 | `hub/decisions.md` |
| `SPECTRUM_BAND_MIN` | 5 | `generate_spectrum` |
| `SPECTRUM_BAND_MAX` | 100 | `generate_spectrum` |

The prototype's reward constant is not carried over. It belongs to the
prototype's research economy, which is gone (`hub/decisions.md`, "One resource").

The multipliers in R5 are the sizes of the fields' ranges. Where `balance.gd` has
the range (distance, threat level, `RANGE_ERROR_MAX`), use it.

Log lines:

| When | Text | Prototype's look, for the interface |
|---|---|---|
| Right | `Decipher success. Pattern matches {display name}.` | lime, `Decipher success.` bold |
| Right, a civilization | `Verified technosignature — artificial origin confirmed.` | cyan |
| Wrong | `Decipher mismatch — spectrogram does not fit that class. +10 detection.` | red |
| Wrong, no attempts left | `Analyzer exhausted on this signature.` | orange |

"—" is an em dash (U+2014). The heading has two "─" (U+2500) at each end. The 10
in the log line is `DECIPHER_FAIL_DETECTION`.

**An existing test must be adjusted.** `test_r9_sim_uses_only_the_injected_generator`
in `tests/test_sources.gd` forbids `RandomNumberGenerator.new()` and setting a
`seed` anywhere in `scripts/sim/`. The builder allows exactly these two, each
once, in `analyzer.gd` only. Every other pattern stays forbidden there, and
everything stays forbidden in every other file.

## Edge cases

1. **The project's last turn.** With progress 2, a right answer finishes it at once. The next in the queue starts with progress 0 and gains nothing from this answer.
2. **A project queued on this very turn**, with nothing else in progress, gains from a right answer: progress 0 becomes 1, and it finishes one turn earlier than it would have. So queueing first and answering afterwards is worth a turn; the other way round is worth nothing.
3. **Decode Ghost Signal finishing by a right answer.** The log has the success line, the technosignature line if there is one, `Research complete: Decode Ghost Signal.`, then the Nemesis line. Threats remaining rise by 1. No ending check is made.
4. **An upgrade finishing this way** changes the cost or effectiveness of the next action on the same signal, or what a strike on it adds to detection.
5. **The same signature twice.** Two signals with the same phase, source and modulation have different spectra unless their distance, threat level, range error and confidence are the same as well. The archive does not matter: a catalogued signature is not verified in advance, and its modulation is `unresolved` again.
6. **Before and after the probe or the spy.** Neither opens, closes or changes the analyzer, and it does not change them. A failed probe leaves both attempts. If all three have succeeded, the verified block comes first, then the probe's, then the spy's, which may end with a suppression line (`reconnaissance.md` R10). An answer, right or wrong, does not end the suppression.
7. **Closed and opened again.** The attempts left and the ten bands are the same as before, since neither depends on the panel. After one wrong answer, reopening shows the second spectrum, not the first.
8. **Detection already at 100.** Ordinary play cannot bring this about with the analyzer open. Reconnaissance never raises detection, a wrong answer makes the ending check itself, a missed strike leaves a choice pending, which closes the analyzer, and every other rise is followed by an ending check before the player acts again. The rule is kept for a state set directly: the analyzer is still open, a right answer leaves the game going until the next turn's check, and a wrong one ends it now.
9. **The second wrong answer also ends the game.** The log has the mismatch, then `Analyzer exhausted on this signature.`, then the ending's line.
10. **After an ending** the refusal is `GAME_OVER`, whatever else holds. The readout stays as it was: a signal that was verified stays verified, and one that was not stays `unresolved`.
11. **A failed strike after a right answer.** The verified block stays while the choice is pending. After a wrong answer, a pending choice closes the analyzer with the attempt still left; the choice then ends the turn or the game.
12. **An emergency teleport with a failed-strike choice pending.** This only happens after a missed strike on a Hunter, because the teleport is refused without an active one (`internal_security.md`). It brings a new signal, and both fields are set to "Start" as on every turn; in play they were there already, since the analyzer is closed on a Hunter. On the new signal the analyzer is still closed (`CHOICE_PENDING`), since the choice is still pending.
13. **The same answer twice.** Giving the wrong answer again is allowed and costs the second attempt. The rules do not remember which answers were tried.
14. **A Hunter on several turns** is `HUNTER` on each of them, although the fields are reset every turn.

## How to test

Requirements this puts on the build: the signal, both fields of R2, detection and
the research state can be set directly; the noise, the seed, the ten draws and
the spectrum of a given signal and attempt can each be asked for without a
running game; the step that adds draws to a profile and holds the values can be
called with given draws.

Unless stated otherwise the state is: turn 6, detection 20, resources 500, nothing
in progress, no upgrade owned, attempts 2, not verified. The signals:

- **M**: the worked example of R6 (blue shift, habitable planet, `MATHEMATICAL`, distance 42, threat level 57, range error 3, moderate), `is_civilization` true, no traits.
- **G**: as M, but a gas giant and `NATURAL`, `is_civilization` false.

A right answer to M is `MATHEMATICAL`; "wrong" is `SIMPLE`. **No test of an answer
needs a seed**, since no rule here uses chance. "Untouched" means that a snapshot
of the state, the log included, and the game's `rng.state` are the same before and
after.

| Test | Rule | How the outcome is fixed | Expect |
|---|---|---|---|
| T1 | R3, Numbers | None needed | The six profiles, six ids, labels and their order equal the tables; the constants equal the table |
| T2 | R4 | Distances 1, 3, 4, 10, 50, 99, 100 | 12, 12, 13, 15, 27, 41, 42 |
| T3 | R5 | M, and the second worked example, both attempts; and the signal with every index 0, attempt 1 | 2322654, 2322655; 50999998, 50999999; 0 |
| T4 | R5 | From M, change each of the seven fields in turn by one index | The seed changes by 17,000,000, 3,400,000, 680,000, 6,800, 68, 4, 2. Changing traits or `is_powerful` does not change it. |
| T5 | R6 | M, attempts 1 and 2 | The ten draws in the table exactly; the ten results as held ÷ 98 and held ÷ 97, within 0.000001 |
| T6 | R6 | The second worked example, both attempts | Its draws exactly; results as held ÷ 93 and held ÷ 94 |
| T7 | R6 | 2,000 signals from a generator with seed 55, both attempts of each | Always ten values, each above 0 and at most 1, the largest exactly 1.0; every draw from −A to A |
| T8 | R6 | The profile `BROADCAST` with a draw of 42 in band 5, and `NATURAL` with −42 in band 3, given to the step that holds the values | 100, not 134; 5, not −4 |
| T9 | R6 | The signals of T7 | The first and the second spectrum differ for every signal |
| T10 | R6, R10 | M. Ask for the view 100 times | All the same; untouched |
| T11 | R6 | Two games with different `rng` seeds, both with M | The same spectrum in both |
| T12 | R1 | Two games with the same `rng` seed: in one, on each turn with an ordinary signal, ask for the view and give a right answer; in the other do not. No research in either. Take no action (or Ignore) for 20 turns or until an ending. | `rng.state`, signal, detection and resources equal after every turn |
| T13 | R8, R11 | M, right | Returns `PLAYER_ACTS`. Verified true, attempts 2, the first two log lines of "What the player sees" and no other. The block equals the example. Everything else and `rng.state` unchanged: turn, resources, detection, archive, research. |
| T14 | R8, R11 | G, answer `NATURAL` | One log line, `Decipher success. Pattern matches Natural phenomena.`; block with `is_civilization` false and `NOT DETECTED — natural` |
| T15 | R8, R11 | M with each of the five ordinary modulations, right | The base readout's modulation family is `unresolved` before and the display name after; the same name in the log and in the block |
| T16 | R8 | M, Relativistic Precision in progress with progress 0, 1; right | Progress 1, 2; not owned; no research line |
| T17 | R8 | M, Precision with progress 2, Relativistic Logistics in the queue; right | Precision owned; Logistics in progress with progress 0; the three log lines of "What the player sees", in that order; the strike's effectiveness on M now includes Precision's 12; turn still 6 |
| T18 | R8 | M, Decode Ghost Signal revealed, in progress with progress 2, threats 3; right | Four lines in the order of edge case 3; threats 4 |
| T19 | R8, edge case 8 | M, detection 100 (set directly; play cannot reach it); right. Then take no action. | `PLAYER_ACTS`, not over, detection 100; then the next turn's check ends the game as Detected |
| T20 | R9 | M, wrong | Returns `PLAYER_ACTS`. Attempts 1, detection 30, the mismatch line only, not verified, no block, readout `unresolved`; the view shows the second spectrum. Archive, resources, research, turn and `rng.state` unchanged. |
| T21 | R9 | M, wrong twice | Attempts 0, detection 40, the three lines of "What the player sees"; the view is closed with `NO_ATTEMPTS_LEFT` |
| T22 | R9 | M, wrong once, then right | Verified; detection 30; attempts 1 |
| T23 | R9 | M, all sixteen upgrades owned; wrong | Detection rises by exactly 10 |
| T24 | R9 | M, detection 89.9, 90 and 95; wrong | From 89.9: 99.9 and not over. From 90 and from 95: detection exactly 100, `GAME_OVER`, ending `DETECTED`, turn still 6, the mismatch line and then the ending's line |
| T25 | R9 | M, attempts 1, detection 90; wrong | Mismatch, exhausted, ending line, in this order |
| T26 | R9 | M, Precision with progress 2; wrong | Progress still 2 |
| T27 | R7 | One state for each: game over; before the first New Game; no signal (set, with turn 6); failed-strike choice pending; each of the three anomalies; a Hunter; verified; attempts 0 | `GAME_OVER`, `GAME_OVER`, `NO_SIGNAL`, `CHOICE_PENDING`, `ANOMALY_WAITING` three times, `HUNTER`, `ALREADY_VERIFIED`, `NO_ATTEMPTS_LEFT`. A right and a wrong answer both return `PLAYER_ACTS` and leave everything untouched. The view gives the same id, `is_open` false and no bands. |
| T28 | R7 | M; answer `ANOMALOUS`, `Broadcast` and `&""` | `UNKNOWN_ANSWER`; untouched; the view is still open |
| T29 | R7 | Start with every condition of the table true that can be together, then remove the first that holds, again and again | The ids come in the order of the table |
| T30 | R7 | A Hunter on the scope with an anomaly's choice waiting; then the anomaly's Ignore, with the Hunter still active | `ANOMALY_WAITING`; on the next turn `HUNTER` |
| T31 | R2 | After a right answer, and in a fresh game after two wrong ones at detection 0, end the turn; any seed that brings an ordinary signal. Repeat with New Game in place of ending the turn, and with the emergency teleport in place of it: after the answers, set an active Hunter and Emergency Teleport owned; no choice pending. | Attempts 2, not verified, no block, readout `unresolved`, the analyzer open |
| T32 | R2, edge case 12 | M, attempts 1, a failed-strike choice pending, an active Hunter, Emergency Teleport owned; teleport; any seed that brings an ordinary signal | The teleport returns `NEXT_TURN`; turn 7; attempts 2; the choice still pending; `CHOICE_PENDING` |
| T33 | R3 | M with each of the five ordinary modulations; answer `REPEATING_ECHO` | Wrong every time |
| T34 | R10 | M with each of the five ordinary modulations, not verified; collect all texts of the view, the base readout, the block and the log | No signal type's display name in any. The view has only the keys of R10, and `answers` is the same for all five. |
| T35 | Edge case 6 | M; the probe and the spy both succeeded (states set); right | The probe and spy blocks are the same as before, the suppression line at the end of the spy's included, as M is not a hive mind; both states unchanged. In a fresh game, answer first and then use the probe: it is accepted, and the verified block stays. |
| T36 | Edge case 5 | M and a copy with threat level 58 | The same signature, different spectra. With the signature in the archive the readout is still `unresolved`. |
| T37 | R12 | M; a right answer, a wrong one, and each refusal, all through the game object | The turn number never changes |
| T38 | R13 | Seed 55 for each distance | Prints the three shares; at distance 1 at least 99%, at distance 100 below that |
| T39 | Numbers | The source check, on `scripts/sim/` and on small samples | One `RandomNumberGenerator.new()` and one seed set are accepted in `analyzer.gd`; a second of either, `randomize()` or `randf()` there is found; so is any of them in another file. No file in `scripts/sim/` calls `hash`. |
| T40 | R1 | Collect all texts from the tests above | None contains `<` or `[` |

T27 to T32 set states directly. "No signal" on a turn above 0 cannot be reached in
play. Nor can an answered ordinary signal together with an active Hunter, which
T31 and T32 need: without `hunter_active` the teleport is refused (`NO_HUNTER`)
and no turn starts. The Hunter's signal is set as `hunter_signal`, with M still on
the scope. The 500 resources pay for the teleport.

The interface tests, that opening and closing the panel changes nothing and that
reopening keeps attempts and bars, are in `main_screen.md`; T10 covers the part of
the rules.

The Stage 2 acceptance lines of `hub/roadmap.md` that concern this spec:

| Acceptance | Tests |
|---|---|
| The readout does not name the modulation until verified | T15, T34 |
| The same spectrum each time; differs between attempts; none of the game's draws | T5, T6, T9, T10, T11, T12 |
| Noise at distance 1 and distance 100 | T2 |
| A right answer | T13 to T19, T31 |
| A wrong answer, Detected, closed after the second | T20 to T26 |
| Closed on an anomaly, a Hunter, a pending choice, after the game; no new turn; reset by each signal | T27 to T32, T37 |
| The reader | T38 |

## Differences from the prototype

From `hub/decisions.md`, "The scope and the frequency analyzer", unless another
source is given.

1. **The reward is a turn of research.** This replaces the part the prototype's research economy had in a right answer, and the log line names no amount. (Also "One resource".)
2. **The verified block has two facts.** The prototype adds the origin, and for a civilization the threat profile and the traits.
3. **Noise grows with distance.** The prototype draws from −12 to 12 at every distance.
4. **The seed is arithmetic on the signal's own values.** The prototype uses `abs(hash(signature))` plus the attempts used, which differs from run to run in Python, and is the same for every signal with that signature within a run. ("The analyzer's seed does not use Python's `hash`".)
5. **The refusals are rules.** In the prototype `_can_decipher` hides the button, and `_on_decipher_guess` checks only for a signal and the end of the game. (`hub/decisions.md`, "Rules and interface are separate".)
6. **Opening logs nothing.** The prototype logs "Frequency analyzer online. Match peaks to modulation class." on each opening.
7. **The interface is not given the modulation.** The prototype's panel holds the right answer and checks the guess itself (`DecipherPanel.setup_puzzle`, `check_guess`).
8. **Answer buttons are not coloured by modulation** (`_COLORS` is not used).
9. **Ids and plain values** instead of enum names, display strings and HTML. (`hub/decisions.md`, "Rules never return markup" and "Display names and internal ids are distinct".)
10. **Random sequences need not match Python's.** (`hub/decisions.md`, "Randomness is injected".) The analyzer's own generator is the one exception to that rule's single generator, by the later decision.

## Open questions

Each has a default, which is what this spec says and what gets built.

1. **`Echo decay` is never the right answer**, since only the ghost signal has it and the analyzer is closed on anomalies. A player who notices has five answers, not six. Default: keep six answers, as the roadmap asks.
2. **The measured confusion is not the one the decision describes.** The decision says that natural noise and complex beat are the pair that gets confused, and quotes slightly higher shares. With the reader this spec prescribes, at distance 100, natural noise is more often taken for a broadcast, and complex beat for stepped math or a broadcast. Most mistakes about natural noise still take it for a modulation that civilizations use. A reader that compares the values before they are divided by the largest comes out at 99.3%, 93.6% and 84.6% for A = 20, 30 and 40, but the player never sees those values. Default: keep the noise formula and the profiles, and let the owner judge by playing.
3. **Should queueing a project just before a right answer count (edge case 2)?** Default: yes. It is the project in progress, and a special case would need explaining.
4. **Should a right answer with nothing in progress give something?** Default: no, as the decision says. The interface could tell the player before answering; that is for `main_screen.md`.
5. **Should an answer already tried be refused?** Default: no. The prototype allows it, and the bars do change between attempts.
6. **Should the analyzer be open at detection 90 or more without a warning?** Default: yes. A mistake then loses the game, and the prototype's panel says beside the attempts that a wrong match raises detection.
7. **Should the spectrum differ between runs for exactly the same signal?** Default: no. There are 25.5 million different signals for the seed, so no player will meet one twice knowingly.
