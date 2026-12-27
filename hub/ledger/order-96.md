# Order 96: Write field_manual.md: the six shapes, the Doppler themes, the analyzer and the three sources of intelligence

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
`hub/specs/field_manual.md` exists and gives the field manual's every word, its layout and its behaviour, so that a player who reads it can use the scope and the analyzer.

Read first: `hub/decisions.md` ("The title screen, the field manual and music", "The scope and the frequency analyzer", "Reconnaissance and the intel readout"), Stage 4 in `hub/roadmap.md`, `hub/specs/scope.md`, `hub/specs/analyzer.md`, `hub/specs/reconnaissance.md`, `hub/specs/signals.md` (what is a civilization), `scripts/sim/balance.gd`, `scripts/sim/ids.gd`, `scripts/sim/analyzer.gd` and `scripts/ui/scope_trace.gd`.

## Scope
Only `hub/specs/field_manual.md` (new). Other orders of this plan write `title_screen.md` and `music.md` and revise `scope.md` and `main_screen.md` at the same time. Rely on the settled list below for what they contain.

## Settled for all orders of this plan
- **The manual** is `scenes/field_manual.tscn`, script `scripts/ui/field_manual.gd`, `class_name FieldManual`. It has `open()`, `close()` and the signal `closed`. It fills the window, has an opaque background, and has one `Close` button that is always in view. It starts hidden. `open()` starts at the top and gives `Close` the focus.
- **Who holds it:** the title screen and the play screen each hold their own instance. While it is open that screen hides its own content, so nothing behind it can be pressed by mouse or keyboard; on `closed` it shows it again. Closing therefore returns to where the manual was opened from.
- **It knows nothing of the run.** It is given no game, no state and no generator. Opening, reading and closing it starts no turn, makes no random draw and writes no log line. It does not touch the music.
- **Each shape is drawn by the real scope:** a `ScopeView` with `trace_only` set to true (`scope.md`), which draws the wash, the grid, the trace and the border and no text. It is given `ScopeTrace.example_signal(signal_type, phase)` with the phase `NEUTRAL`, and it moves. A `ScopeView` is at least 300×100.
- **Order of the shapes:** `NATURAL`, `SIMPLE`, `COMPLEX`, `MATHEMATICAL`, `BROADCAST`, `REPEATING_ECHO`.
- **The name of a shape** is the label of its answer button, read from `Analyzer.ANSWER_LABELS`, because that is the word the player must pick. The verified block of the readout uses other display names; list that as an open question with this default.
- **The four Doppler themes:** `BLUE_SHIFT`, `RED_SHIFT`, `NEUTRAL`, `ANOMALOUS`. The colours are read from `ScopeTrace.theme()`, not typed again.
- **Every number is read from `scripts/sim/balance.gd`** when the text is made. No number of the rules is typed in the scene or the script. If a sentence would need a number that has no constant there, write the sentence without the number.

## What the spec covers
- **Every text, word for word,** with a placeholder and the constant's name wherever a number goes, and the resulting sentence with today's numbers.
  - For each shape: its name and one line on what it suggests. The lines must be true to `signals.md`: only a habitable planet with complex, mathematical or broadcast modulation is a civilization, so the shape alone proves nothing. Say honestly what a `REPEATING_ECHO` is, since ordinary signals never have it.
  - For each Doppler phase: its colour and what it means. `ANOMALOUS` does not occur on ordinary signals and an anomaly shows standby; word it so that it does not mislead.
  - The analyzer: it is free, the number of attempts (`DECIPHER_ATTEMPTS_PER_SIGNAL`), what a wrong answer does (`DECIPHER_FAIL_DETECTION`), what a right answer does, and that distant signals are noisier.
  - What each source reveals. The analyzer: the modulation, and whether a technosignature is present. The Stealth Probe: the threat profile. The Quantum Spy: the threat profile and the traits. Do not say that the spy suppresses technology.
- **The layout:** a tree with node names for tests, sizes at 1280×720 and larger, and what scrolls. At 1280×720 all six shapes should be in view together if they fit, so that they can be compared. Use Godot's default theme.
- **When its scopes move:** only while the manual is open.
- **Edge cases,** at least: `open()` while open and `close()` while closed; opening it a second time; opening it during a failed-strike choice, an anomaly, a Hunter, and with the analyzer panel open.
- **Numbered tests** with exact results: each modulation and each Doppler phase appears exactly once; each scope has the right signal type; every number shown equals its constant, and a check that the numbers are not typed again; `state.snapshot()`, the log and `rng.state` are the same before and after opening, 100 frames, and closing, in each of the situations above.
- Checks for a person, and open questions with defaults.

## Done when
- Every acceptance line of Stage 4 about the field manual has a rule and a numbered test, shown in a table.
- A builder needs to invent no sentence.
- Each statement about the rules agrees with the spec that owns it, and the report names the rule each one was checked against.
- The spec does not contradict `hub/decisions.md`, `hub/roadmap.md` or the settled list.
- The checks in the top-level README pass, with their output in the report, and no other file is changed.
