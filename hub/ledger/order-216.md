# Order 216: Revise field_manual.md: TracesSeen must be true for a Hunter

- Type: spec
- Maker: analyst-1

# Order: Revise field_manual.md: TracesSeen must be true for a Hunter

- Type: spec
- Spec: hub/specs/field_manual.md

## Goal
The text `TracesSeen` in `field_manual.md` R7c is true for every signal, so that the manual can be built from it as it stands.

## The fault
The verifier of order 212 found it. `TracesSeen` says that when the sector of the signal has live traces, the sector line of the readout tells how many. `main_screen.md` R4 keeps a Hunter's line at `Sector: {sector}` even in a sector with live traces. A player who leaves a trace and then meets a Hunter from the same sector would find no count where the manual promises one.

Read first: `field_manual.md` R3, R7c, R8, "What each statement rests on", "Edge cases" and "How to test"; `main_screen.md` R4, "Live traces in the sector line"; `weapons.md` R17.

## What the spec must say
- New words for `TracesSeen` that except a Hunter. A suggestion: `When the sector of the signal has live traces, the sector line of the readout tells how many, and what a hit would add for them, except for a Hunter.` The sentences on the map stay, since the map shades the sector whatever is on the scope. Better words are welcome if they are as short and as true.
- Check the new words against every kind of signal: an ordinary one, a returning world, a suppressed target (its count stays and the amount is `+0`), a Hunter, and an anomaly, which has no sector line.
- Bring into line every other place in the file that quotes the text or rests on it: the notes under R7c, "What each statement rests on", the tests, the edge cases and the open questions, where they are touched.
- The measured figures of R8. Measure again, in a temporary trial with the texts of R7c and the new `TracesSeen`, the height of `Page`, how far it scrolls, the height of the section on traces and the lines of its four texts, at 1280x720, 1920x1080 and 2560x1440. Correct the figures that change, and also say what is in view after End and after Page Down.
- The counts of entries, labels and number keys do not change, because no text is added or taken away.
- No digit and no number word comes into the text.

## Scope
- `hub/specs/field_manual.md`

No other file. The manual itself is built by a later code order, after the trace rule, the map's shading and the readout's line.

## Done when
- `TracesSeen` agrees with `main_screen.md` R4 for each of the five kinds of signal named above. The report goes through them one by one.
- The old words stand nowhere in the file as the present text.
- Every place that gives the height of the page or of the section on traces agrees with the new measurement. The report gives the figures and how they were measured. Nothing of the trial is committed.
- The counts in R7c, R8 and "How to test" are the same as before and agree with one another.
- No spec text asks a code or tool order to change a file under `hub/`.
- Only `hub/specs/field_manual.md` is changed, and the checks in the top-level README pass.
