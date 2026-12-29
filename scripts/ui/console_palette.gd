class_name ConsolePalette
extends RefCounted
## The colors of the console look (hub/specs/console_theme.md R1), those of the galactic
## map (R1a) and the detection bands (R5). The values stand here and in no other script
## or scene. No rule of the game reads them. Never instantiated.

## Behind everything. An ordinary button while it is pressed.
const BACKGROUND := Color("#0e0e1a")
## Panels, the readout, the log, ordinary buttons, the empty part of a bar.
const PANEL := Color("#1c1c2c")
## Borders. An ordinary button under the pointer.
const BORDER := Color("#4a4a62")
## Running text, headings, button labels, values. The focus ring.
const TEXT := Color("#ececf2")
## Captions and details under buttons. The fill of the two stability meters.
const DIM_TEXT := Color("#a8a8bc")
const DISABLED_TEXT := Color("#666680")
const DISABLED_FILL := Color("#2a2a38")
## The button that starts a run.
const PRIMARY := Color("#0d3d6e")
const PRIMARY_HOVER := Color("#1a6ec0")
## The detection meter below, from the amber and from the red band.
const CALM := Color("#4caf7a")
const AMBER := Color("#e0a030")
## Also the border of Dimensional Collapse.
const DANGER := Color("#d04848")
## Behind the game-over panel.
const SHADE := Color("#080812", 0.92)

# --- The galactic map (R1a) ---
# Other names of the colors above, so that the map follows them, and two of its own.

## The rings and the sector lines.
const MAP_LINE := BORDER
## The distances on the rings.
const MAP_RING_TEXT := DIM_TEXT
const MAP_SECTOR_TEXT := TEXT
## The listening post.
const MAP_POST := TEXT
const MAP_QUIET := TEXT
## A returned world, by its stage when last seen.
const MAP_EMERGING := CALM
const MAP_DEVELOPING := AMBER
const MAP_ADVANCED := DANGER
const MAP_DESTROYED := DIM_TEXT
## A world struck on first contact. The dimmest mark.
const MAP_STRUCK := DISABLED_TEXT
## The signal on the scope.
const MAP_SIGNAL := Color("#5cc8e8")
## The Hunter and its number.
const MAP_HUNTER := Color("#ff5c8a")
## The shading of a warm sector, always with one of the opacities below.
const MAP_WARM := AMBER
## For 1, 2, 3 and 4 or more live traces.
const MAP_WARM_OPACITIES: Array[float] = [0.10, 0.16, 0.22, 0.28]

# --- The detection meter (R5) ---

## The detection shown from which the meter is amber, and from which it is red.
const DETECTION_BAND_AMBER := 50
const DETECTION_BAND_RED := 75
