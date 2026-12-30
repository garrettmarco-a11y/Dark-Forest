extends RefCounted
## The marks of the galactic map, the shading of a warm sector and the legend's sample:
## T23, T24, T25 and T41 of hub/specs/galactic_map.md (R7, R10, R14).
## Each method starting with "test_" returns "" to pass, or a message to fail.
## The entries are written by hand. Sizes and colors are copied from the spec.

const NEW_SCRIPTS: Array[String] = [
	"res://scripts/ui/map_shapes.gd", "res://scripts/ui/map_sample.gd",
	"res://scripts/ui/galactic_map.gd",
]
## A color made from numbers or a text, or one of Godot's named colors.
const COLOR_VALUE := "(?<!\\w)Color8?\\s*[(.]|#[0-9a-fA-F]{3,8}(?![0-9a-zA-Z])"

## In the chart a stretched mark is given its length by the caller. This is the legend's.
const LENGTH := 28.0


## Collects every error of the engine too, which the runner does not count.
class ErrorLog extends Logger:
	var errors: Array[String] = []
	var _mutex := Mutex.new()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String,
			_editor_notify: bool, error_type: int, _traces: Array[ScriptBacktrace]) -> void:
		if error_type == ERROR_TYPE_WARNING:
			return
		_mutex.lock()
		errors.append("%s %s (%s:%d)" % [code, rationale, file, line])
		_mutex.unlock()


## An entry with the twelve keys of R1, those not given with the value of its last column.
func _entry(kind: StringName, given := {}) -> Dictionary:
	var entry := {
		"kind": kind, "bearing": 0, "sector": &"N", "distance": 0, "sharp": true,
		"low": 0, "high": 0, "stage": &"", "turn": 0, "turns_left": 0, "designation": "",
		"world": {},
	}
	entry.merge(given, true)
	return entry


## The six kinds, SIGNAL in both forms, for bearing 0.
func _marks() -> Dictionary:
	return {
		"QUIET": _entry(&"QUIET", {"distance": 50}),
		"RETURNED": _entry(&"RETURNED", {"distance": 50, "stage": &"DEVELOPING"}),
		"DESTROYED": _entry(&"DESTROYED", {"distance": 50}),
		"STRUCK": _entry(&"STRUCK", {"distance": 50, "turn": 3}),
		"SIGNAL, verified": _entry(&"SIGNAL", {"distance": 50}),
		"SIGNAL, not verified": _entry(&"SIGNAL", {"sharp": false, "low": 45, "high": 55}),
		"HUNTER": _entry(&"HUNTER", {"distance": 50.0, "turns_left": 10}),
	}


## What the shading of a sector is drawn from.
func _warm(sector: StringName, count: int) -> Dictionary:
	return {"kind": &"WARM", "sector": sector, "count": count}


## The eleven samples of R10 by the name of their row: the entry and the length.
func _samples() -> Dictionary:
	return {
		"LegendPost": [_entry(MapShapes.POST), 0.0],
		"LegendQuiet": [_entry(&"QUIET"), 0.0],
		"LegendEmerging": [_entry(&"RETURNED", {"stage": &"EMERGING"}), 0.0],
		"LegendDeveloping": [_entry(&"RETURNED", {"stage": &"DEVELOPING"}), 0.0],
		"LegendAdvanced": [_entry(&"RETURNED", {"stage": &"ADVANCED"}), 0.0],
		"LegendDestroyed": [_entry(&"DESTROYED"), 0.0],
		"LegendStruck": [_entry(&"STRUCK"), 0.0],
		"LegendStretched": [_entry(&"SIGNAL", {"sharp": false, "bearing": 90}), LENGTH],
		"LegendSharp": [_entry(&"SIGNAL"), 0.0],
		"LegendHunter": [_entry(&"HUNTER", {"turns_left": Balance.HUNTER_DURATION_TURNS}), 0.0],
		"LegendWarm": [_warm(&"E", 4), LENGTH],
	}


## The rectangle around the points of a look.
func _extent(look: Dictionary) -> Rect2:
	var result := Rect2(look["parts"][0][0], Vector2.ZERO)
	for part: PackedVector2Array in look["parts"]:
		for point in part:
			result = result.expand(point)
	return result


## True if both have the same points, in any order, and the same filling.
func _same_shape(one: Dictionary, other: Dictionary) -> bool:
	return one["filled"] == other["filled"] and _points(one) == _points(other)


## Every point once, rounded to hundredths, in a fixed order.
func _points(look: Dictionary) -> Array:
	var points := {}
	for part: PackedVector2Array in look["parts"]:
		for point in part:
			points[Vector2i((point * 100).round())] = true
	var result := points.keys()
	result.sort()
	return result


## The WCAG contrast ratio of two opaque colors.
func _contrast(one: Color, other: Color) -> float:
	var first := one.srgb_to_linear().get_luminance()
	var second := other.srgb_to_linear().get_luminance()
	return (maxf(first, second) + 0.05) / (minf(first, second) + 0.05)


# --- T23 ---

func test_t23_no_two_marks_have_the_same_shape() -> String:
	var marks := _marks()
	marks["the post"] = _entry(MapShapes.POST)
	marks["the shading"] = _warm(&"E", 4)
	var names := marks.keys()
	for i in names.size():
		for j in i:
			if _same_shape(MapShapes.look(marks[names[i]], LENGTH),
					MapShapes.look(marks[names[j]], LENGTH)):
				return "%s and %s have the same shape" % [names[j], names[i]]
	return ""


func test_t23_struck_has_the_smallest_extent() -> String:
	var marks := _marks()
	var struck := _extent(MapShapes.look(marks["STRUCK"])).size
	for name: String in marks:
		# Without a length the stretched mark is as short as it can be.
		var other := _extent(MapShapes.look(marks[name])).size
		if name != "STRUCK" and (struck.x >= other.x or struck.y >= other.y):
			return "STRUCK is %s, %s is %s" % [struck, name, other]
	return ""


func test_t23_the_stages_have_one_shape_and_three_colors() -> String:
	var colors := {}
	var first := MapShapes.look(_entry(&"RETURNED", {"stage": &"EMERGING"}))
	for stage in [&"EMERGING", &"DEVELOPING", &"ADVANCED"]:
		var look := MapShapes.look(_entry(&"RETURNED", {"stage": stage}))
		if look["parts"] != first["parts"] or look["filled"] != first["filled"]:
			return "%s has another shape" % stage
		colors[look["color"]] = true
	return "" if colors.size() == 3 else "there are %d colors" % colors.size()


## The sizes and the filling of R7, and where the shape lies around (0, 0).
func test_t23_sizes_and_filling() -> String:
	var expected := {
		"QUIET": [false, Rect2(-7, -7, 14, 14)],
		"RETURNED": [true, Rect2(-9, -9, 18, 16)],
		"DESTROYED": [false, Rect2(-6, -6, 12, 12)],
		"STRUCK": [true, Rect2(-4, -4, 8, 8)],
		"SIGNAL, verified": [true, Rect2(-9, -9, 18, 18)],
		"SIGNAL, not verified": [false, Rect2(-5, -19, 10, 38)],
		# At bearing 0 the post is below it.
		"HUNTER": [true, Rect2(-9, -10, 18, 22)],
	}
	var marks := _marks()
	for name: String in expected:
		var look := MapShapes.look(marks[name], LENGTH)
		if look["filled"] != expected[name][0]:
			return "%s, filled is %s" % [name, look["filled"]]
		if not _extent(look).is_equal_approx(expected[name][1]):
			return "%s covers %s, expected %s" % [name, _extent(look), expected[name][1]]
	return ""


func test_t23_points_of_the_shapes() -> String:
	var marks := _marks()
	var expected := {
		"RETURNED": [[Vector2(0, -9), Vector2(9, 7), Vector2(-9, 7)]],
		"SIGNAL, verified": [[Vector2(0, -9), Vector2(9, 0), Vector2(0, 9), Vector2(-9, 0)]],
		"DESTROYED": [[Vector2(-6, -6), Vector2(6, 6)], [Vector2(-6, 6), Vector2(6, -6)]],
	}
	for name: String in expected:
		var parts: Array = MapShapes.look(marks[name])["parts"]
		if parts.map(func(part: PackedVector2Array) -> Array: return Array(part)) != expected[name]:
			return "%s has %s" % [name, parts]
	for case in [["QUIET", 7.0], ["STRUCK", 4.0]]:
		for point: Vector2 in MapShapes.look(marks[case[0]])["parts"][0]:
			if not is_equal_approx(point.length(), case[1]):
				return "%s has a point %f from its middle" % [case[0], point.length()]
	return ""


## Every point is 5 pixels from the line between the ends, whatever the bearing.
func test_t23_the_stretched_mark_lies_along_its_bearing() -> String:
	for bearing in [0, 90, 200]:
		for length: float in [20.0, LENGTH, 47.0]:
			var look := MapShapes.look(_entry(&"SIGNAL", {"sharp": false, "bearing": bearing}), length)
			var end := Vector2(0, -length / 2).rotated(deg_to_rad(bearing))
			var points: PackedVector2Array = look["parts"][0]
			if not points[0].is_equal_approx(points[-1]):
				return "at %d the outline is open" % bearing
			var reach := 0.0
			for point in points:
				var nearest := Geometry2D.get_closest_point_to_segment(point, -end, end)
				if absf(point.distance_to(nearest) - 5.0) > 0.001:
					return "at %d, length %s, %s is not 5 from the line" % [bearing, length, point]
				reach = maxf(reach, point.dot(end.normalized()))
			if absf(reach - (length / 2 + 5.0)) > 0.001:
				return "at %d, length %s, it reaches %f from its middle" % [bearing, length, reach]
	return ""


func test_t23_a_changed_look_changes_no_shape() -> String:
	var marks := _marks()
	marks["the post"] = _entry(MapShapes.POST)
	for name: String in marks:
		var before := MapShapes.look(marks[name]).duplicate(true)
		for part: PackedVector2Array in MapShapes.look(marks[name])["parts"]:
			part[0] = Vector2(100, 100)
		if MapShapes.look(marks[name]) != before:
			return "%s has changed" % name
	return ""


# --- T24 ---

func test_t24_colors_are_the_constants_of_r7() -> String:
	var strongest := ConsolePalette.MAP_WARM
	strongest.a = 0.28
	var expected := {
		"LegendPost": ConsolePalette.MAP_POST,
		"LegendQuiet": ConsolePalette.MAP_QUIET,
		"LegendEmerging": ConsolePalette.MAP_EMERGING,
		"LegendDeveloping": ConsolePalette.MAP_DEVELOPING,
		"LegendAdvanced": ConsolePalette.MAP_ADVANCED,
		"LegendDestroyed": ConsolePalette.MAP_DESTROYED,
		"LegendStruck": ConsolePalette.MAP_STRUCK,
		"LegendStretched": ConsolePalette.MAP_SIGNAL,
		"LegendSharp": ConsolePalette.MAP_SIGNAL,
		"LegendHunter": ConsolePalette.MAP_HUNTER,
		"LegendWarm": strongest,
	}
	var samples := _samples()
	for name: String in expected:
		var color: Color = MapShapes.look(samples[name][0])["color"]
		if color != expected[name]:
			return "%s is %s, expected %s" % [name, color, expected[name]]
	return ""


## Also against the figures of console_theme.md R1a.
func test_t24_struck_has_the_lowest_contrast() -> String:
	var figures := {
		"LegendPost": 16.3, "LegendQuiet": 16.3, "LegendEmerging": 7.0, "LegendDeveloping": 8.4,
		"LegendAdvanced": 4.3, "LegendDestroyed": 8.2, "LegendStruck": 3.4,
		"LegendStretched": 9.9, "LegendSharp": 9.9, "LegendHunter": 6.5,
	}
	var samples := _samples()
	var struck := _contrast(MapShapes.look(samples["LegendStruck"][0])["color"], ConsolePalette.BACKGROUND)
	for name: String in figures:
		var contrast := _contrast(MapShapes.look(samples[name][0])["color"], ConsolePalette.BACKGROUND)
		if absf(contrast - figures[name]) > 0.051:
			return "%s has the contrast %.2f, expected %.1f" % [name, contrast, figures[name]]
		if name != "LegendStruck" and contrast <= struck:
			return "%s has %.2f, STRUCK has %.2f" % [name, contrast, struck]
	return ""


func test_t24_the_new_scripts_have_no_color_value_and_no_random_call() -> String:
	var sources = load("res://tests/test_sources.gd").new()
	for bad in ["Color(1, 0, 0)", "Color8(1, 2, 3)", "Color.WHITE", "\"#5cc8e8\"", "\"#fff\""]:
		if sources._matches(COLOR_VALUE, bad).is_empty():
			return "the search does not find %s" % bad
	for path in NEW_SCRIPTS:
		var text := FileAccess.get_file_as_string(path)
		if text == "":
			return "%s cannot be read" % path
		var found: Array = sources._matches(COLOR_VALUE, text)
		found.append_array(sources._randomness_in_sim(text, path))
		found.append_array(sources._random_calls_in_ui(text))
		if not found.is_empty():
			return "%s, %s" % [path, "; ".join(found)]
	return ""


# --- T25 ---

func test_t25_the_dart_points_at_the_centre() -> String:
	# From the mark to the centre: down, left, and for 200 degrees a little right and up.
	var to_centre := {
		0: Vector2(0, 1), 90: Vector2(-1, 0), 200: Vector2(0.342020, -0.939693),
	}
	for bearing: int in to_centre:
		var forward: Vector2 = to_centre[bearing]
		# The dart is the same on both sides, so R7 leaves open which side is first.
		var across := Vector2(forward.y, -forward.x)
		var look := MapShapes.look(_entry(&"HUNTER", {"bearing": bearing, "turns_left": 5}))
		var points: PackedVector2Array = look["parts"][0]
		var expected := [
			forward * 12, forward * -10 + across * 9, forward * -4, forward * -10 - across * 9,
		]
		if points.size() != 4:
			return "the dart has %d points" % points.size()
		for i in 4:
			if points[i].distance_to(expected[i]) > 0.001:
				return "at %d point %d is %s, expected %s" % [bearing, i, points[i], expected[i]]
	return ""


# --- T41 ---

func test_t41_the_shading_is_the_wedge_in_the_strength_of_the_count() -> String:
	if MapShapes.WARM != &"WARM":
		return "the kind is %s" % MapShapes.WARM
	var opacities := {1: 0.10, 2: 0.16, 3: 0.22, 4: 0.28, 5: 0.28, 12: 0.28}
	var wedge := MapChart.wedge(&"NE", Vector2(400, 300), 200)
	for count: int in opacities:
		var look := MapShapes.look(_warm(&"NE", count), 200)
		if look["parts"].size() != 1 or not look["filled"]:
			return "for %d it has %d parts, filled is %s" % [count, look["parts"].size(), look["filled"]]
		var points: PackedVector2Array = look["parts"][0]
		if points.size() != wedge.size():
			return "for %d it has %d points" % [count, points.size()]
		for i in points.size():
			if points[i].distance_to(wedge[i] - Vector2(400, 300)) > 0.001:
				return "for %d point %d is %s" % [count, i, points[i]]
		var expected := ConsolePalette.MAP_WARM
		expected.a = opacities[count]
		if look["color"] != expected:
			return "for %d the color is %s, expected %s" % [count, look["color"], expected]
	return ""


# --- The Hunter's number (R7) ---

func test_number_begins_16_beside_the_dart_on_either_side() -> String:
	var font := ConsoleTheme.shared().get_font("font", "DataLabel")
	for turns in [1, 10]:
		var hunter := _entry(&"HUNTER", {"turns_left": turns})
		var text := font.get_string_size(str(turns), HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
		var right := MapShapes.number_box(hunter, true)
		var left := MapShapes.number_box(hunter, false)
		# 2 wider than the text at each side.
		if not right.is_equal_approx(Rect2(14, -text.y / 2, text.x + 4, text.y)):
			return "%d at the right is in %s" % [turns, right]
		if not left.is_equal_approx(Rect2(-18 - text.x, -text.y / 2, text.x + 4, text.y)):
			return "%d at the left is in %s" % [turns, left]
	return ""


# --- The sample (R10) ---

## The errors of Godot itself count here, as for a polygon that cannot be filled.
func test_r10_each_sample_is_48_by_24_and_draws() -> String:
	var tree: SceneTree = Engine.get_main_loop()
	var log := ErrorLog.new()
	var problem := ""
	var samples := _samples()
	OS.add_logger(log)
	for name: String in samples:
		var row := HBoxContainer.new()
		row.size = Vector2(300, 90)
		var sample := MapSample.new()
		sample.show_mark(samples[name][0], samples[name][1])
		var draws := [0]
		sample.draw.connect(func() -> void: draws[0] += 1)
		row.add_child(sample)
		tree.root.add_child(row)
		await tree.process_frame
		await tree.process_frame
		if sample.size != Vector2(48, 24):
			problem = "%s is %s" % [name, sample.size]
		elif draws[0] == 0:
			problem = "%s was not drawn" % name
		row.free()
		if problem != "":
			break
	OS.remove_logger(log)
	if problem == "" and not log.errors.is_empty():
		problem = "; ".join(log.errors)
	return problem


## Nothing sticks out of the sample, the lines and the Hunter's number included.
func test_r10_each_mark_fits_in_its_sample() -> String:
	var samples := _samples()
	for name: String in samples:
		var entry: Dictionary = samples[name][0]
		var sample := MapSample.new()
		sample.show_mark(entry, samples[name][1])
		var covered := MapShapes.bounds(entry, samples[name][1])
		covered.position += sample.mark_position()
		if not MapShapes.look(entry)["filled"]:
			covered = covered.grow(1)
		sample.free()
		if not Rect2(0, 0, 48, 24).encloses(covered):
			return "%s covers %s" % [name, covered]
	return ""


## What is drawn cannot be read back without a screen, so this reads the script.
func test_r10_the_sample_takes_shape_and_color_from_map_shapes() -> String:
	var sources = load("res://tests/test_sources.gd").new()
	var code: String = sources._code_only(FileAccess.get_file_as_string("res://scripts/ui/map_sample.gd"))
	if sources._matches("\\bMapShapes\\.draw_mark\\(self,", code).size() != 1:
		return "it does not draw through MapShapes.draw_mark()"
	var own: Array = sources._matches("(?<!\\w)(?<!\\.)draw_\\w+|\\bConsolePalette\\b", code)
	return "" if own.is_empty() else "it draws by itself: %s" % "; ".join(own)
