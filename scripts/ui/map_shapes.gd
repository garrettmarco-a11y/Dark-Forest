class_name MapShapes
extends RefCounted
## The shape and the color of each mark on the galactic map and of the shading of a warm
## sector, and the one function that draws them (hub/specs/galactic_map.md R7, R14). The
## chart and the legend both use it.
## Never instantiated.
##
## A mark is told by an entry of the map (R1). Read from it are only `kind`, `sharp`,
## `stage`, `bearing` and `turns_left`. A key that is left out counts as one that does
## not concern the kind. The shading is told by `kind`, `sector` and `count`.

## The listening post. No entry of the map has this kind: it is for the legend.
const POST := &"POST"
## The shading of a warm sector. No entry of the map has this kind either.
const WARM := &"WARM"

const LINE_WIDTH := 2.0

const QUIET_RADIUS := 7.0
const STRUCK_RADIUS := 4.0
## The stretched mark reaches this far to each side of the line between its two ends,
## and beyond them.
const BAR_RADIUS := 5.0
## A circle is drawn with this many corners.
const CIRCLE_STEPS := 32

const POST_SQUARE: PackedVector2Array = [
	Vector2(-5, -5), Vector2(5, -5), Vector2(5, 5), Vector2(-5, 5),
]
const TRIANGLE: PackedVector2Array = [Vector2(0, -9), Vector2(9, 7), Vector2(-9, 7)]
const DIAMOND: PackedVector2Array = [Vector2(0, -9), Vector2(9, 0), Vector2(0, 9), Vector2(-9, 0)]
const CROSS_FALLING: PackedVector2Array = [Vector2(-6, -6), Vector2(6, 6)]
const CROSS_RISING: PackedVector2Array = [Vector2(-6, 6), Vector2(6, -6)]
## x is towards the post and y across it.
const DART: PackedVector2Array = [Vector2(12, 0), Vector2(-10, 9), Vector2(-4, 0), Vector2(-10, -9)]

const COLORS: Dictionary[StringName, Color] = {
	POST: ConsolePalette.MAP_POST,
	Ids.QUIET: ConsolePalette.MAP_QUIET,
	Ids.DESTROYED: ConsolePalette.MAP_DESTROYED,
	Ids.STRUCK: ConsolePalette.MAP_STRUCK,
	Ids.SIGNAL: ConsolePalette.MAP_SIGNAL,
	Ids.HUNTER: ConsolePalette.MAP_HUNTER,
}
## A returned world, by its stage when last seen.
const STAGE_COLORS: Dictionary[StringName, Color] = {
	Ids.EMERGING: ConsolePalette.MAP_EMERGING,
	Ids.DEVELOPING: ConsolePalette.MAP_DEVELOPING,
	Ids.ADVANCED: ConsolePalette.MAP_ADVANCED,
}

const NUMBER_FONT_SIZE := 14
## From the middle of the dart to where the Hunter's number begins.
const NUMBER_OFFSET := 16.0
## The box behind the number is this much wider than the text at each side.
const NUMBER_BOX_MARGIN := 2.0


## The look of a mark:
##   "parts": Array[PackedVector2Array], points around (0, 0). Filled, a part is a
##       polygon. Otherwise it is a line, which ends where it began if it is an outline.
##   "filled": bool
##   "color": Color
## `length` is the distance in pixels between the two ends of a stretched mark, whose
## (0, 0) is halfway between them. For the shading it is the radius of the chart, whose
## centre is (0, 0). No other mark reads it.
## The result is the caller's own: changing it changes no shape.
static func look(entry: Dictionary, length := 0.0) -> Dictionary:
	var parts: Array[PackedVector2Array] = []
	var filled := true
	match entry["kind"]:
		POST:
			parts = [POST_SQUARE.duplicate()]
		Ids.QUIET:
			parts = [_closed(_arc(Vector2.ZERO, QUIET_RADIUS, 0.0, TAU, CIRCLE_STEPS))]
			filled = false
		Ids.RETURNED:
			parts = [TRIANGLE.duplicate()]
		Ids.DESTROYED:
			parts = [CROSS_FALLING.duplicate(), CROSS_RISING.duplicate()]
			filled = false
		Ids.STRUCK:
			parts = [_arc(Vector2.ZERO, STRUCK_RADIUS, 0.0, TAU, CIRCLE_STEPS)]
		Ids.SIGNAL:
			if entry.get("sharp", true):
				parts = [DIAMOND.duplicate()]
			else:
				parts = [_bar(_outward(entry), length)]
				filled = false
		Ids.HUNTER:
			parts = [_turned(DART, -_outward(entry))]
		WARM:
			parts = [MapChart.wedge(entry["sector"], Vector2.ZERO, length)]
	return {"parts": parts, "filled": filled, "color": _color(entry)}


## Draws a mark with its (0, 0) at a point of the canvas. To be called while the canvas
## draws itself. A Hunter has its number at the right of the dart or at the left.
static func draw_mark(canvas: CanvasItem, at: Vector2, entry: Dictionary, length := 0.0,
		number_at_right := true) -> void:
	var mark := look(entry, length)
	var place := Transform2D(0.0, at)
	for part: PackedVector2Array in mark["parts"]:
		if mark["filled"]:
			canvas.draw_colored_polygon(place * part, mark["color"])
		else:
			canvas.draw_polyline(place * part, mark["color"], LINE_WIDTH, true)
	if entry["kind"] == Ids.HUNTER:
		var box := number_box(entry, number_at_right)
		box.position += at
		canvas.draw_rect(box, ConsolePalette.BACKGROUND)
		var font := _number_font()
		var start := box.position + Vector2(NUMBER_BOX_MARGIN, font.get_ascent(NUMBER_FONT_SIZE))
		canvas.draw_string(font, start, _number_text(entry),
				HORIZONTAL_ALIGNMENT_LEFT, -1, NUMBER_FONT_SIZE, mark["color"])


## The box behind a Hunter's number, around the (0, 0) of its dart.
static func number_box(entry: Dictionary, at_right := true) -> Rect2:
	var text_size := _number_font().get_string_size(
			_number_text(entry), HORIZONTAL_ALIGNMENT_LEFT, -1, NUMBER_FONT_SIZE)
	var left := NUMBER_OFFSET if at_right else -NUMBER_OFFSET - text_size.x
	return Rect2(left, -text_size.y / 2, text_size.x, text_size.y).grow_individual(
			NUMBER_BOX_MARGIN, 0, NUMBER_BOX_MARGIN, 0)


## The rectangle around the points of a mark, and around the number of a Hunter.
static func bounds(entry: Dictionary, length := 0.0, number_at_right := true) -> Rect2:
	var parts: Array[PackedVector2Array] = look(entry, length)["parts"]
	var result := Rect2(parts[0][0], Vector2.ZERO)
	for part in parts:
		for point in part:
			result = result.expand(point)
	if entry["kind"] == Ids.HUNTER:
		result = result.merge(number_box(entry, number_at_right))
	return result


static func _color(entry: Dictionary) -> Color:
	if entry["kind"] == Ids.RETURNED:
		return STAGE_COLORS[entry["stage"]]
	if entry["kind"] == WARM:
		return _warm_color(entry["count"])
	return COLORS[entry["kind"]]


## Stronger for more live traces, up to the last of the opacities.
static func _warm_color(count: int) -> Color:
	var opacities := ConsolePalette.MAP_WARM_OPACITIES
	var color := ConsolePalette.MAP_WARM
	color.a = opacities[clampi(count, 1, opacities.size()) - 1]
	return color


## From the post towards the mark: 0 is at the top, and the bearing grows clockwise.
static func _outward(entry: Dictionary) -> Vector2:
	var angle := deg_to_rad(entry.get("bearing", 0))
	return Vector2(sin(angle), -cos(angle))


## The points with their x axis laid along a direction.
static func _turned(points: PackedVector2Array, direction: Vector2) -> PackedVector2Array:
	return Transform2D(direction, direction.orthogonal(), Vector2.ZERO) * points


## The outline around the line between the two ends.
static func _bar(direction: Vector2, length: float) -> PackedVector2Array:
	var end := Vector2(length / 2, 0)
	var half_circle := CIRCLE_STEPS / 2
	var points := _arc(end, BAR_RADIUS, -PI / 2, PI / 2, half_circle + 1)
	points.append_array(_arc(-end, BAR_RADIUS, PI / 2, PI * 3 / 2, half_circle + 1))
	return _turned(_closed(points), direction)


## This many points from one angle to the other. Of a full circle the last is left out,
## as it would be the first again.
static func _arc(middle: Vector2, radius: float, from: float, to: float,
		count: int) -> PackedVector2Array:
	var steps := count if is_equal_approx(to - from, TAU) else count - 1
	var points := PackedVector2Array()
	for i in count:
		points.append(middle + Vector2.from_angle(lerpf(from, to, float(i) / steps)) * radius)
	return points


static func _closed(points: PackedVector2Array) -> PackedVector2Array:
	var result := points.duplicate()
	result.append(points[0])
	return result


static func _number_text(entry: Dictionary) -> String:
	return str(entry.get("turns_left", 0))


## The console font.
static func _number_font() -> Font:
	return ConsoleTheme.shared().get_font(&"font", &"DataLabel")
