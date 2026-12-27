# Order 140: Make console_theme.md agree with the specs of the three screens

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/console_theme.md, and named parts of hub/specs/main_screen.md

## Goal
`console_theme.md` and the specs of the three screens say the same about every node, and the sizes of the play screen are measured with the final margins. A builder can then put the screens in the theme and pass the tests of all four specs.

The specs were written side by side and differ. `console_theme.md` says itself that a screen's own spec wins for its own nodes, so in each case below `console_theme.md` is what changes.

Read first: `console_theme.md` in full; "The look of each part", "Sizes", R3, R11 and T3, T11, T58, T73 to T78 of `main_screen.md`; R4 of `title_screen.md`; R8 of `field_manual.md`.

## Scope
- `hub/specs/console_theme.md`, except R1, R2, R3, R5 and tests T1 to T9 and T11 to T13. Another order of this plan is building those now. If one of them turns out to be wrong, say so in the report and do not change it.
- `hub/specs/main_screen.md`: only the section "Sizes" and tests T3, T11, T58 and T73, and only where the measurement below shows that a statement is wrong. A third order is building the overlay from this file, so change nothing about the overlay.
- No other file.

## What to correct in `console_theme.md`
- **`AttemptsLabel` is a `DataLabel`**, in the console font. Correct R4, the sentence under its table, T16 and what T18 expects.
- **Sub-headings and group titles of the play screen:** `Actions`, `Defense Status`, `Quantum`, `Stealth`, `Relativistic`, `Dimensional`, `Core Systems` and `Unique Signals` are `CaptionLabel`, as `main_screen.md` says. The other headings are plain.
- **Font size 12** on every detail label, those of the actions and the choices included, and on the four defense status lines. `ScramblerStatus` has two lines. Correct R4, R6 and Open question 5.
- **The title screen:** it has a `Background` with `ScreenBackground`; `VersionLabel` is a `DataLabel`; `TaglineLabel`, `VolumeCaption` and `CreditLabel` are plain labels. Correct R4, the table of where each color appears, the notes on contrast that this touches, and the points for a person.
- **Existing tests that must follow:** `main_screen.md`, `title_screen.md` and `field_manual.md` have the full lists. Refer to them in place of the shorter list that disagrees.
- **Splitting the work:** the overlay is built before the play screen takes the theme. Its shade already carries the name `ShadePanel`. Say what is then left for the play screen order: the shade's color, `GameOverPanel` without its own style box, and New Game as a primary button.
- Compare the remaining nodes of all three screens with R4, one by one, and correct any other difference in the same way.

## What to measure
Build a trial in a temporary copy, with the theme exactly as R3 of `console_theme.md` gives it (3 at the sides of a button's text, 4 above and below, and 6 and 3 inside the text areas) and the looks and sizes of `main_screen.md`.
- Record the minimum size of the play screen in the four cases of R6. It must be at most 1280x720.
- `main_screen.md` was measured without a margin inside the text areas. Check what it says about the lines of the readout that are visible, the suppression line, the spy's block, and the three blocks together with Special Projects hidden. Correct what is no longer true, and say what the player sees.
- Check that T3, T11, T58 and T73 of `main_screen.md` can pass with these margins. If one cannot, correct the text and the test together, by the smallest change.
- Say that the figures are orientation and that the tests check the fit.

## Done when
- For every node named in R4 of `console_theme.md`, the type or variation, the font and the font size equal those in the spec of its screen. The report has the comparison as a table, one row for each difference that was found, with what was changed.
- T16 and T18 of `console_theme.md` and T75 and T76 of `main_screen.md` can all pass on the same screen, and so can T18 and T26 to T30 of `title_screen.md`, and T18 and T20 to T22 of `field_manual.md`.
- R6 has the new measurements, with the way they were made, and the screen fits in 1280x720 with the analyzer open and Special Projects shown.
- R1, R2, R3, R5 and tests T1 to T9 and T11 to T13 of `console_theme.md` are unchanged.
- No test number is reused for another test.
- No color, font, screen effect or rule of the simulation is new.
- The report lists every rule and test number changed, by file, and includes the output of the checks in the top-level README. No other file is changed or left behind.
