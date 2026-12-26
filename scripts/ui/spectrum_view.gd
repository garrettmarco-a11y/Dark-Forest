class_name SpectrumView
extends Control
## The analyzer's spectrum: ten bars from low to high frequency (hub/specs/main_screen.md
## R16). It is given the levels and draws them. It knows nothing else about the game.

const MARGIN := 12.0
const BAR_GAP := 6.0
const BAR_COUNT := 10
const MIN_BAR_WIDTH := 8.0
## The lowest band is still seen as a bar.
const MIN_LEVEL := 0.08
const MAX_LEVEL := 1.0
## From the bottom edge up to the base line, and what the tallest bar leaves free in all.
const BASE_LINE_OFFSET := 18.0
const BAR_HEIGHT_MARGIN := 24.0
const BASE_LINE_THICKNESS := 1.0

## A bar has the colour of the first of these its level is above, or else the low one.
const HIGH_ABOVE := 0.75
const MIDDLE_ABOVE := 0.5
const HIGH_COLOR := Color(255 / 255.0, 220 / 255.0, 120 / 255.0)
const MIDDLE_COLOR := Color(140 / 255.0, 200 / 255.0, 255 / 255.0)
const LOW_COLOR := Color(100 / 255.0, 180 / 255.0, 255 / 255.0)

const BACKGROUND_COLOR := Color(8 / 255.0, 8 / 255.0, 14 / 255.0)
const BASE_LINE_COLOR := Color(60 / 255.0, 62 / 255.0, 80 / 255.0)

const LEFT_TEXT := "low Hz"
const RIGHT_TEXT := "high Hz"
const TEXT_COLOR := Color(120 / 255.0, 122 / 255.0, 140 / 255.0)
const TEXT_SIZE := 11
## From the bottom edge up to the base of the letters.
const TEXT_OFFSET := 5.0

var _levels: Array = []


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Takes ten levels from low to high frequency, or an empty array for no bars.
func set_levels(levels: Array) -> void:
	_levels = levels.duplicate()
	queue_redraw()


## A copy of the levels as they were given.
func get_levels() -> Array:
	return _levels.duplicate()


## Returns one {"rect": Rect2, "color": Color} for each level, in the same order.
static func layout(size: Vector2, bands: Array) -> Array[Dictionary]:
	var free_width := size.x - 2 * MARGIN - (BAR_COUNT - 1) * BAR_GAP
	var width := maxf(MIN_BAR_WIDTH, floorf(free_width / BAR_COUNT))
	var full_height := maxf(0.0, size.y - BAR_HEIGHT_MARGIN)
	var base_y := size.y - BASE_LINE_OFFSET
	var bars: Array[Dictionary] = []
	for i in bands.size():
		var level: float = bands[i]
		var height := floorf(full_height * clampf(level, MIN_LEVEL, MAX_LEVEL))
		bars.append({
			"rect": Rect2(MARGIN + i * (width + BAR_GAP), base_y - height, width, height),
			"color": _bar_color(level),
		})
	return bars


static func _bar_color(level: float) -> Color:
	if level > HIGH_ABOVE:
		return HIGH_COLOR
	if level > MIDDLE_ABOVE:
		return MIDDLE_COLOR
	return LOW_COLOR


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), BACKGROUND_COLOR)
	draw_rect(Rect2(MARGIN, size.y - BASE_LINE_OFFSET, size.x - 2 * MARGIN, BASE_LINE_THICKNESS),
			BASE_LINE_COLOR)
	for bar in layout(size, _levels):
		draw_rect(bar["rect"], bar["color"])

	var font := get_theme_default_font()
	var text_y := size.y - TEXT_OFFSET
	var right_width := font.get_string_size(
			RIGHT_TEXT, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x
	draw_string(font, Vector2(MARGIN, text_y), LEFT_TEXT,
			HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, TEXT_COLOR)
	draw_string(font, Vector2(size.x - MARGIN - right_width, text_y), RIGHT_TEXT,
			HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, TEXT_COLOR)
