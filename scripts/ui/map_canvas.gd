class_name MapCanvas
extends Control
## The chart of the galactic map (hub/specs/galactic_map.md R5, R7, R9): draws the rings,
## the lines, the texts, the listening post and over them the marks, and finds the mark
## under the pointer. Every place comes from MapChart and is worked out when it is needed,
## so a new size makes nothing wrong. A click does nothing here.

## Sent at each move of the pointer over the chart, with the entry of the mark under it,
## or an empty dictionary where there is none. Empty also when the pointer leaves.
signal pointed(entry: Dictionary)

const GRID_WIDTH := 1.0
const SECTOR_NAME_FONT_SIZE := 14
const DISTANCE_FONT_SIZE := 12
## The box behind a distance is this much wider than the text at each side.
const DISTANCE_BOX_MARGIN := 2.0

## The marks from the bottom to the top. Only read here.
var _entries: Array[Dictionary] = []


func _ready() -> void:
	mouse_exited.connect(func() -> void: pointed.emit({}))


func show_entries(entries: Array[Dictionary]) -> void:
	_entries = entries
	queue_redraw()


## The box of a text that has its middle at a point.
static func text_box(text: String, middle: Vector2, font_size: int) -> Rect2:
	var text_size := _font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	return Rect2(middle - text_size / 2, text_size)


## Whether a Hunter at this place has its number at the right: towards the middle of the
## chart, and at the right on the centre's height line too.
static func number_at_right(place: Vector2, centre: Vector2) -> bool:
	return place.x <= centre.x


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var found := MapChart.mark_at(_entries, event.position,
				MapChart.centre_of(size), MapChart.radius_of(size))
		pointed.emit({} if found == -1 else _entries[found])


# --- Drawing ---

## Godot calls this again by itself after each change of size.
func _draw() -> void:
	var centre := MapChart.centre_of(size)
	var radius := MapChart.radius_of(size)
	_draw_rings(centre, radius)
	_draw_sector_lines(centre, radius)
	_draw_sector_names(centre, radius)
	_draw_distances(centre, radius)
	_draw_post(centre)
	for entry in _entries:
		_draw_mark(entry, centre, radius)


func _draw_rings(centre: Vector2, radius: float) -> void:
	for distance in MapChart.RING_DISTANCES:
		var ring := centre.distance_to(MapChart.point(0, distance, centre, radius))
		draw_circle(centre, ring, ConsolePalette.MAP_LINE, false, GRID_WIDTH, true)


func _draw_sector_lines(centre: Vector2, radius: float) -> void:
	for bearing in MapChart.line_bearings():
		draw_line(centre, MapChart.point(bearing, MapChart.RIM_DISTANCE, centre, radius),
				ConsolePalette.MAP_LINE, GRID_WIDTH, true)


func _draw_sector_names(centre: Vector2, radius: float) -> void:
	var places := MapChart.sector_name_places(centre, radius)
	for sector in places:
		_draw_text(sector, places[sector], SECTOR_NAME_FONT_SIZE, ConsolePalette.MAP_SECTOR_TEXT)


func _draw_distances(centre: Vector2, radius: float) -> void:
	var places := MapChart.distance_label_places(centre, radius)
	for text in places:
		var box := text_box(text, places[text], DISTANCE_FONT_SIZE)
		draw_rect(box.grow_individual(DISTANCE_BOX_MARGIN, 0, DISTANCE_BOX_MARGIN, 0),
				ConsolePalette.BACKGROUND)
		_draw_text(text, places[text], DISTANCE_FONT_SIZE, ConsolePalette.MAP_RING_TEXT)


func _draw_post(centre: Vector2) -> void:
	MapShapes.draw_mark(self, centre, {"kind": MapShapes.POST})


func _draw_mark(entry: Dictionary, centre: Vector2, radius: float) -> void:
	if entry["sharp"]:
		var place := MapChart.point(entry["bearing"], entry["distance"], centre, radius)
		MapShapes.draw_mark(self, place, entry, 0.0, number_at_right(place, centre))
	else:
		var ends := MapChart.stretched_ends(entry, centre, radius)
		MapShapes.draw_mark(self, (ends[0] + ends[1]) / 2, entry, ends[0].distance_to(ends[1]))


func _draw_text(text: String, middle: Vector2, font_size: int, color: Color) -> void:
	var start := text_box(text, middle, font_size).position
	start.y += _font().get_ascent(font_size)
	draw_string(_font(), start, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## The console font.
static func _font() -> Font:
	return ConsoleTheme.shared().get_font(&"font", &"DataLabel")
