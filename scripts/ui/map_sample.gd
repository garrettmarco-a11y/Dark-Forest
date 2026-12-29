class_name MapSample
extends Control
## One mark of the galactic map, for the legend (hub/specs/galactic_map.md R10). It is
## drawn by the function that draws the marks on the chart.

const SAMPLE_SIZE := Vector2(48, 24)

var _entry := {}
var _length := 0.0


func _init() -> void:
	custom_minimum_size = SAMPLE_SIZE
	size = SAMPLE_SIZE
	# So that it keeps its size beside a text of several lines.
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Takes what MapShapes.look() takes. The number of a Hunter is at the right.
func show_mark(entry: Dictionary, length := 0.0) -> void:
	_entry = entry.duplicate()
	_length = length
	queue_redraw()


## Where the mark's (0, 0) is, so that all of it, with the number, is in the middle.
func mark_position() -> Vector2:
	return (size / 2 - MapShapes.bounds(_entry, _length).get_center()).round()


func _draw() -> void:
	if not _entry.is_empty():
		MapShapes.draw_mark(self, mark_position(), _entry, _length)
