class_name ScopeView
extends Control
## The animated scope: a trace whose shape is the modulation, in the colours of the
## Doppler phase, over a rail with the signal's distance (hub/specs/scope.md R6 and R8 to
## R12). show_signal() gives it what to show and advance() moves it. It only looks at the
## signal, and never says which modulation it is. With trace_only it shows the trace
## alone, without any text (R13).

const MIN_HEIGHT := 100.0
const MIN_WIDTH := 300.0

# --- Places, in pixels (R9) ---

const LABEL_TOP := 4.0
const LABEL_BOTTOM := 22.0
const LABEL_MARGIN := 8.0
const TRACE_TOP := 24.0
const TRACE_BOTTOM_MARGIN := 32.0
## The share of the trace area's height that the trace reaches up, and down.
const TRACE_REACH := 0.45
const RAIL_BOTTOM_MARGIN := 24.0
const RAIL_SIDE_MARGIN := 24.0
const RAIL_TEXT_TOP_MARGIN := 17.0
const RAIL_TEXT_BOTTOM_MARGIN := 1.0
const LABEL_FONT_SIZE := 12
const RAIL_FONT_SIZE := 11
const STANDBY_FONT_SIZE := 14

# --- Drawing (R10, R11) ---

const GRID_SPACING := 40
const GRID_ROWS := 4
const TRACE_STEP_MIN := 2
const TRACE_POINTS_MAX := 400
const TRACE_WIDTH := 2.0
const GLOW_WIDTH := 4.0
const GLOW_ALPHA := 60.0 / 255.0
const MARKER_RADIUS := 5.0
const WASH_BOTTOM_COLOR := Color8(5, 5, 8)
const GRID_COLOR := Color8(35, 38, 52)
const BORDER_COLOR := Color8(58, 58, 80)
const RAIL_COLOR := Color8(60, 62, 78)
const RAIL_TEXT_COLOR := Color8(160, 162, 175)
const STANDBY_TEXT_COLOR := Color8(100, 100, 110)
const STANDBY_TEXT := "Awaiting signal…"
const NEAR_TEXT := "NEAR"
const FAR_TEXT := "FAR"

## Leaves out the label, the rail and every other text, and gives the trace the whole
## view (R13). May be set at any time; the signal and the scroll value stay.
var trace_only := false:
	set(value):
		trace_only = value
		queue_redraw()

var _signal: SignalData
var _game_over := false
## The time of the trace. Only advance() changes it.
var _scroll := 0.0
## Seconds since the trace last moved.
var _waited := 0.0


func _init() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _get_minimum_size() -> Vector2:
	return Vector2(MIN_WIDTH, MIN_HEIGHT)


func _process(delta: float) -> void:
	advance(delta)


## Shows this signal, or standby for null, from now on. The trace goes on from where it
## is. May be repeated any number of times.
func show_signal(signal_data: SignalData, game_over: bool) -> void:
	_signal = signal_data
	_game_over = game_over
	queue_redraw()


## Everything the scope does in a frame of this many seconds (R6, R12).
func advance(seconds: float) -> void:
	if _game_over or ScopeTrace.is_standby(_signal) or not is_visible_in_tree():
		return
	_waited += seconds
	if _waited < ScopeTrace.TICK_SECONDS:
		return
	_scroll += ScopeTrace.theme_for(_signal)["scroll_speed"] * _waited
	_waited = 0.0
	queue_redraw()


func scroll_value() -> float:
	return _scroll


## Every text the scope draws now. None with trace_only.
func texts() -> Array[String]:
	var result: Array[String] = []
	for item in _text_items():
		result.append(item["text"])
	return result


## The points the trace joins now, from left to right. None on standby.
func trace_points() -> PackedVector2Array:
	var result := PackedVector2Array()
	if ScopeTrace.is_standby(_signal):
		return result
	var places := layout(size, _signal.distance, trace_only)
	var seed_value := ScopeTrace.seed_for(_signal)
	var variation := ScopeTrace.variation_for(_signal)
	var step := maxi(TRACE_STEP_MIN, int(size.x / TRACE_POINTS_MAX))
	var xs: Array[float] = []
	for x in range(0, ceili(size.x), step):
		xs.append(x)
	xs.append(size.x)
	for x in xs:
		var value := ScopeTrace.height(
				_signal.signal_type, _signal.phase, seed_value, x / size.x, _scroll,
				variation["frequency"], variation["amplitude"], variation["shift"])
		result.append(Vector2(x, places["trace_middle"] - value * places["trace_reach"]))
	return result


## The center and color of the range marker now. Empty on standby and with
## trace_only.
func marker() -> Dictionary:
	if trace_only or ScopeTrace.is_standby(_signal):
		return {}
	return {
		"center": layout(size, _signal.distance)["marker_center"],
		"color": ScopeTrace.marker_color(_signal.distance),
	}


## Where everything stands on a scope of this size, for a signal at this distance (R9).
## For the trace alone (trace_only) there are only the places of the trace.
static func layout(area: Vector2, distance: int, only_trace := false) -> Dictionary:
	var trace_top := 0.0 if only_trace else TRACE_TOP
	var trace_bottom := area.y if only_trace else area.y - TRACE_BOTTOM_MARGIN
	var trace_height := trace_bottom - trace_top
	var result := {
		"trace_area": Rect2(0, trace_top, area.x, trace_height),
		"trace_middle": (trace_top + trace_bottom) / 2,
		"trace_reach": TRACE_REACH * trace_height,
	}
	if only_trace:
		return result
	var rail_y := area.y - RAIL_BOTTOM_MARGIN
	var rail_width := area.x - 2 * RAIL_SIDE_MARGIN
	result.merge({
		"label_box": Rect2(
				LABEL_MARGIN, LABEL_TOP, area.x - 2 * LABEL_MARGIN, LABEL_BOTTOM - LABEL_TOP),
		"rail_start": Vector2(RAIL_SIDE_MARGIN, rail_y),
		"rail_end": Vector2(RAIL_SIDE_MARGIN + rail_width, rail_y),
		"rail_text_box": Rect2(RAIL_SIDE_MARGIN, area.y - RAIL_TEXT_TOP_MARGIN,
				rail_width, RAIL_TEXT_TOP_MARGIN - RAIL_TEXT_BOTTOM_MARGIN),
		"marker_center": Vector2(
				RAIL_SIDE_MARGIN + ScopeTrace.marker_fraction(distance) * rail_width, rail_y),
	})
	return result


## In the order of R10, later parts over earlier ones.
func _draw() -> void:
	var look := ScopeTrace.theme_for(_signal)
	var places := layout(size, 0, trace_only)
	_draw_wash(look["wash"])
	_draw_grid(places["trace_area"])
	# The rail's texts too: nothing that follows reaches them.
	for item in _text_items():
		_draw_text(item)
	_draw_trace(look["trace_color"])
	if not trace_only:
		draw_line(places["rail_start"], places["rail_end"], RAIL_COLOR, 1.0)
	var spot := marker()
	if not spot.is_empty():
		draw_circle(spot["center"], MARKER_RADIUS, spot["color"], true, -1.0, true)
	# Half a pixel in, so that all of the line is inside.
	draw_rect(Rect2(Vector2(0.5, 0.5), size - Vector2.ONE), BORDER_COLOR, false, 1.0)


func _draw_wash(top: Color) -> void:
	draw_polygon(
			PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
			PackedColorArray([top, top, WASH_BOTTOM_COLOR, WASH_BOTTOM_COLOR]))


func _draw_grid(area: Rect2) -> void:
	for x in range(0, ceili(size.x), GRID_SPACING):
		draw_line(Vector2(x, area.position.y), Vector2(x, area.end.y), GRID_COLOR, 1.0)
	for row in GRID_ROWS + 1:
		var y := area.position.y + area.size.y * row / GRID_ROWS
		draw_line(Vector2(0, y), Vector2(size.x, y), GRID_COLOR, 1.0)


## Piece by piece: draw_polyline left gaps in the steep parts.
func _draw_trace(color: Color) -> void:
	var points := trace_points()
	for i in points.size() - 1:
		draw_line(points[i], points[i + 1], Color(color, GLOW_ALPHA), GLOW_WIDTH, true)
	for i in points.size() - 1:
		draw_line(points[i], points[i + 1], color, TRACE_WIDTH, true)


## What is written on the scope now: each text with its box, alignment, font size and
## color. Nothing with trace_only.
func _text_items() -> Array[Dictionary]:
	if trace_only:
		return []
	var look := ScopeTrace.theme_for(_signal)
	var places := layout(size, 0)
	var row: Rect2 = places["rail_text_box"]
	var result: Array[Dictionary] = [
		_text_item(look["label"], places["label_box"], HORIZONTAL_ALIGNMENT_CENTER,
				LABEL_FONT_SIZE, look["trace_color"]),
		_text_item(NEAR_TEXT, row, HORIZONTAL_ALIGNMENT_LEFT, RAIL_FONT_SIZE, RAIL_TEXT_COLOR),
		_text_item(FAR_TEXT, row, HORIZONTAL_ALIGNMENT_RIGHT, RAIL_FONT_SIZE, RAIL_TEXT_COLOR),
	]
	if ScopeTrace.is_standby(_signal):
		var area: Rect2 = places["trace_area"]
		var text_height := get_theme_default_font().get_height(STANDBY_FONT_SIZE)
		var box := Rect2(0, area.get_center().y - text_height / 2, area.size.x, text_height)
		result.append(_text_item(STANDBY_TEXT, box, HORIZONTAL_ALIGNMENT_CENTER,
				STANDBY_FONT_SIZE, STANDBY_TEXT_COLOR))
	else:
		result.append(_text_item("~%d ly" % _signal.distance, row, HORIZONTAL_ALIGNMENT_CENTER,
				RAIL_FONT_SIZE, look["trace_color"]))
	return result


static func _text_item(text: String, box: Rect2, alignment: HorizontalAlignment,
		font_size: int, color: Color) -> Dictionary:
	return {
		"text": text, "box": box, "alignment": alignment, "font_size": font_size, "color": color,
	}


func _draw_text(item: Dictionary) -> void:
	var font := get_theme_default_font()
	var box: Rect2 = item["box"]
	var baseline := box.position + Vector2(0, font.get_ascent(item["font_size"]))
	draw_string(font, baseline, item["text"], item["alignment"], box.size.x,
			item["font_size"], item["color"])
