class_name ConsolePalette
extends RefCounted
## The colors of the console look (hub/specs/console_theme.md R1) and the detection
## bands (R5). The values stand here and in no other script or scene. No rule of the
## game reads them. Never instantiated.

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

## The detection shown from which the meter is amber, and from which it is red.
const DETECTION_BAND_AMBER := 50
const DETECTION_BAND_RED := 75
