# Order 134: Write console_theme.md: the palette, the fonts, the detection bands and the one shared theme

- Type: spec
- Maker: analyst-1

- Type: spec
- Spec: hub/specs/console_theme.md (new)

## Goal
A new spec, `hub/specs/console_theme.md`, says what the console look is and how it is built in one place, so that a builder can write the palette and the theme, and later orders can put every screen in it.

Read first: `hub/decisions.md` ("The console look"), Stage 5 in `hub/roadmap.md`, `fonts/CREDITS.md`, the "Sizes" sections of `main_screen.md`, R4 of `title_screen.md`, R8 of `field_manual.md`, and `_apply_global_stylesheet` in `reference/darkforest.py`. Look at the scripts in `scripts/ui/` and the four scenes to see how they are styled today.

## Scope
Only `hub/specs/console_theme.md`. Two other orders of this plan revise `main_screen.md`, and `title_screen.md` with `field_manual.md`. Do not touch those. Until they are merged they still describe the old look.

## Settled for all three orders
- **Palette:** `scripts/ui/console_palette.gd`, class `ConsolePalette`. Constants: `BACKGROUND`, `PANEL`, `BORDER`, `TEXT`, `DIM_TEXT`, `DISABLED_TEXT`, `DISABLED_FILL`, `PRIMARY`, `PRIMARY_HOVER`, `CALM`, `AMBER`, `DANGER`, `SHADE`, with the values in `hub/decisions.md`; and `DETECTION_BAND_AMBER` (50) and `DETECTION_BAND_RED` (75).
- **Theme:** `scripts/ui/console_theme.gd`, class `ConsoleTheme`. The static function `shared()` returns the same `Theme` object every time. The root script of each screen sets it as the root's `theme`, also when the scene is loaded by itself. No scene file holds a color of the look.
- **Theme defaults:** font size 14; no default font is set, so Godot's own font stays the default and `get_theme_default_font()` in the scope and the spectrum is unchanged.
- **Type variations:**
  - `ScreenBackground` (Panel): Background, opaque. `ShadePanel` (Panel): Shade.
  - `DataLabel` (Label): console font, Text. `DetailLabel` (Label): console font, Dim text. `CaptionLabel` (Label): default font, Dim text.
  - `ConsoleText` (RichTextLabel): the readout and the log. Panel fill, Border, Text; normal font `fonts/JetBrainsMonoNL-Regular.woff2`, bold font `fonts/JetBrainsMonoNL-Bold.woff2`.
  - `PrimaryButton` (Button): Primary, and Primary hovered under the pointer. `DangerButton` (Button): an ordinary button with a Danger border, enabled or not.
  - `CalmBar`, `AmberBar`, `DangerBar` (ProgressBar): the fill in that color.
- **Plain types:** a PanelContainer has Panel fill and Border. A Label has the default font and Text. An ordinary Button has Panel fill, Border and Text; hovered its fill is Border, pressed its fill is Background; disabled it has Disabled fill and Disabled text. A plain ProgressBar, used for universe and internal stability, has a fill in Dim text.
- **A number inside a button label, a heading or a sentence keeps the font of that label.** So the price on an upgrade button is in the default font. A label that exists to show a value (`Turn: 1`, `Loyalty: 80%`, a cost) is wholly in the console font.
- **Detection bands** go by the detection shown, that is after its fraction is dropped and it is held to 0 to 100: below 50 `CalmBar`, from 50 `AmberBar`, from 75 `DangerBar`. The screen sets the variation on the bar.
- **Only the button `DimensionalCollapse` carries the danger accent.** The emergency collapse among the failed-strike choices does not.
- **Not part of the palette and unchanged:** the scope's and the spectrum's own colors, the colors inside the readout's text, the colors of the signal title, `#88ff88` and `#ff8888` for the ending's title, and the black shade at 0.6 over the title screen's scope.

## What the spec must say
- The palette table by constant name, value and use, and where each color appears on each of the three screens.
- Every type and variation above with its colors in every state, border widths, corner radius and inner margins. Focus must stay visible for keyboard players; choose its color from the palette.
- How the remaining built-in controls look: scroll bars, the volume slider, tooltips and separators, using palette colors only, or Godot's default where that is good enough. Say which.
- Which font is used where, and what happens to bold text in the readout.
- The inner margins of buttons and panels must not make the play screen larger than its limit: it needs up to 1263x707 of 1280x720 today, and the console font is wider than the default. Try the values in Godot in a temporary copy, and record the minimum size of `scenes/main_screen.tscn` with the theme on it. Give values that fit.
- How the theme is built and when each screen takes it. Confirm by a trial that the theme is there when a scene is loaded alone, and that a small theme on a container that holds only a font size of 12 still inherits the rest.
- That no rule in `scripts/sim/` reads the bands or the palette.
- Tests with numbers: the palette's values; `shared()` returns one object; the colors and fonts of each type and variation in each state; the three bands at 49, 50, 74, 75, and at 49.9; a search of every other `.gd` file under `scripts/` and every `.tscn` file under `scenes/` for the palette's values, as hex in any case and as `Color(...)` numbers, with samples that prove that the search finds them; that disabled text is plainly dimmer than enabled text, as a contrast figure; and that each screen's root has the shared theme.
- Which of these tests can pass as soon as the palette and the theme exist, and which only when the screens use them, so that the work can be split into code orders.
- A table from the Stage 5 acceptance lines to tests, naming `main_screen.md`, `title_screen.md` or `field_manual.md` for what belongs there.
- What only a person can judge.
- Open questions, each with its default: the fill of the two other meters, the fills of ordinary buttons, the price on upgrade buttons in the default font, and the emergency collapse without an accent.

## Done when
- `hub/specs/console_theme.md` exists and has all the parts above, in the manner of the other specs.
- All thirteen colors and both band numbers are there, equal to `hub/decisions.md`.
- Every name under "Settled" is used exactly as written.
- The measured minimum size of the play screen is given with the way it was measured, and it is at most 1280x720 with the frequency analyzer open and Special Projects shown.
- No screen effect, animation or change of a rule is specified.
- The report includes the output of the checks in the top-level README, and no other file is changed or left behind.
