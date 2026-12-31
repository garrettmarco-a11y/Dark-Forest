extends RefCounted
## Tests of the field manual's keyboard, mouse and layout: T12 to T16, T28, T32 and
## T42 of hub/specs/field_manual.md, whose numbers these are. T12 to T14, T28, T32 and T42
## send real input through the root window.

const ManualTests := preload("res://tests/test_field_manual.gd")
const Fixture := ManualTests.Fixture

const SMALLEST := Vector2(1280, 720)
const SIZES: Array[Vector2] = [SMALLEST, Vector2(1920, 1080), Vector2(2560, 1440)]

## Every name in the tree of R8, but for the shapes and phases.
const NAMES := ["Background", "ManualLayout", "ManualTitleRow", "ManualTitle", "Close",
	"Scroll", "Page", "ShapesHeading", "ShapesIntro", "Shapes", "PhasesHeading", "PhasesIntro",
	"AnalyzerHeading", "AnalyzerUse", "AnalyzerAttempts", "AnalyzerWrong", "AnalyzerRight",
	"AnalyzerNoise", "AnalyzerClosed", "SourcesHeading", "SourcesIntro", "SourceAnalyzer",
	"SourceProbe", "SourceSpy", "SourcesNote", "ThreatsHeading", "ThreatsSigns",
	"ThreatsHarmless", "ThreatsCertain", "ThreatsNoAction", "ThreatsStrike",
	"WorldsHeading", "WorldsListed", "WorldsThreats",
	"WorldsChances", "WorldsStages", "WorldsReturn", "MapHeading", "MapOpening", "MapSpace",
	"MapWorlds", "MapSignal", "MapLimits", "TracesHeading", "TracesLeft", "TracesCost",
	"TracesNone", "TracesSeen"]
const IN_A_SHAPE := ["ShapeScope", "ShapeName", "ShapeLine"]
const IN_A_PHASE := ["PhaseSample", "PhaseSample/PhaseLabel", "PhaseMeaning"]
const IN_A_SOURCE := ["SourceName", "SourceReveals"]
const ONE_LINE := ["ManualTitle", "Close", "PhaseLabel", "ShapeName", "SourceName"]

var _root: Window = (Engine.get_main_loop() as SceneTree).root


# --- Helpers ---

## Gives the body a manual, not yet opened, in a root window of the smallest size, and
## sets the size back.
func _with_input(body: Callable) -> String:
	var old_size := _root.size
	_root.size = Vector2i(SMALLEST)
	var fixture := Fixture.new()
	var problem: String = await body.call(fixture)
	fixture.free_all()
	_root.size = old_size
	return problem


func _key(code: Key, echo := false) -> void:
	for pressed in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		event.echo = echo and pressed
		_root.push_input(event)


func _mouse(button: MouseButton, place: Vector2) -> void:
	for pressed in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = button
		event.position = place
		event.global_position = place
		event.pressed = pressed
		_root.push_input(event)


func _end(f: Fixture) -> int:
	var bar := f.scroll().get_v_scroll_bar()
	return int(bar.max_value - bar.page)


func _whole_inside(outer: Control, inner: Control) -> bool:
	return outer.get_global_rect().encloses(inner.get_global_rect())


# --- Input ---

func test_t12_keys_scroll_and_close_keeps_the_focus() -> String:
	return await _with_input(func(f: Fixture) -> String:
		f.manual.open()
		await ManualTests.frames()
		var end := _end(f)
		if end <= 80:
			return "the page scrolls by %d only" % end
		var page_step := mini(int(f.scroll().size.y) - 40, end)
		# Each key, whether it is held, and where the page is afterwards.
		for step in [
			[KEY_TAB, false, 0], [KEY_LEFT, false, 0], [KEY_RIGHT, false, 0], [KEY_ESCAPE, false, 0],
			[KEY_M, false, 0], [KEY_DOWN, false, 40], [KEY_DOWN, false, 80], [KEY_UP, false, 40],
			[KEY_END, false, end], [KEY_DOWN, false, end], [KEY_HOME, false, 0], [KEY_PAGEDOWN, false, page_step],
			# Beyond the spec's list.
			[KEY_PAGEUP, false, 0], [KEY_UP, false, 0], [KEY_DOWN, true, 40],
		]:
			_key(step[0], step[1])
			await ManualTests.frames(1)
			var key := OS.get_keycode_string(step[0])
			if not f.manual.visible or not f.close_button().has_focus():
				return "after %s it is open: %s, Close has the focus: %s" % [
						key, f.manual.visible, f.close_button().has_focus()]
			if f.scroll().scroll_vertical != step[2]:
				return "after %s it is at %d, not %d" % [key, f.scroll().scroll_vertical, step[2]]
		return "")


func test_t13_enter_and_space_close() -> String:
	return await _with_input(func(f: Fixture) -> String:
		for key in [KEY_ENTER, KEY_SPACE]:
			f.manual.open()
			await ManualTests.frames()
			_key(key)
			await ManualTests.frames()
			if f.manual.visible:
				return "%s does not close it" % OS.get_keycode_string(key)
		var place := f.scroll().scroll_vertical
		_key(KEY_DOWN)
		_key(KEY_ENTER)
		await ManualTests.frames()
		if f.closings != 2 or f.manual.visible or f.scroll().scroll_vertical != place:
			return "closed was sent %d times, it is open: %s, at %d" % [
					f.closings, f.manual.visible, f.scroll().scroll_vertical]
		return "")


func test_t14_nothing_behind_gets_the_mouse() -> String:
	return await _with_input(func(f: Fixture) -> String:
		var behind := Button.new()
		behind.size = SMALLEST
		var presses := [0]
		behind.pressed.connect(func(): presses[0] += 1)
		f.window.add_child(behind)
		f.window.move_child(behind, 0)
		f.manual.open()
		await ManualTests.frames()
		_mouse(MOUSE_BUTTON_LEFT, Vector2(600, 200))
		_mouse(MOUSE_BUTTON_LEFT, Vector2(4, 4))
		await ManualTests.frames()
		if presses[0] != 0:
			return "the button behind was pressed"
		_mouse(MOUSE_BUTTON_WHEEL_DOWN, Vector2(600, 200))
		await ManualTests.frames()
		var place := f.scroll().scroll_vertical
		if place <= 0:
			return "the wheel does not move the page"
		# Over a color sample, which is not a text or a scope but looks like part of the page.
		f.scroll().scroll_vertical = 300
		await ManualTests.frames()
		var sample: Control = f.find("Phase_BLUE_SHIFT").get_node("PhaseSample")
		_mouse(MOUSE_BUTTON_WHEEL_DOWN, sample.get_global_rect().get_center())
		await ManualTests.frames()
		if f.scroll().scroll_vertical <= 300:
			return "the wheel does not move the page over a sample"
		# The clicks do reach the button when nothing is in front of it.
		f.manual.close()
		_mouse(MOUSE_BUTTON_LEFT, Vector2(600, 200))
		_mouse(MOUSE_BUTTON_LEFT, Vector2(4, 4))
		return "" if presses[0] == 2 else "with the manual closed it was pressed %d times" % presses[0])


func test_t28_the_section_on_the_map_can_be_reached() -> String:
	return await _with_input(func(f: Fixture) -> String:
		f.manual.open()
		await ManualTests.frames()
		_key(KEY_END)
		await ManualTests.frames()
		var seen := _map_nodes_in_view(f)
		if seen != ManualTests.MAP_KEYS:
			return "after End only %s are in view" % [seen]
		_key(KEY_HOME)
		await ManualTests.frames()
		if f.scroll().scroll_vertical != 0:
			return "after Home it is at %d" % f.scroll().scroll_vertical
		seen = _map_nodes_in_view(f)
		if not seen.is_empty():
			return "at the top %s are in view" % [seen]
		var before := -1
		while f.scroll().scroll_vertical != before:
			before = f.scroll().scroll_vertical
			_key(KEY_PAGEDOWN)
			await ManualTests.frames()
			for key in _map_nodes_in_view(f):
				if key not in seen:
					seen.append(key)
		for key in ManualTests.MAP_KEYS:
			if key not in seen:
				return "%s is never whole in view on the way down" % key
		return "")


## Those of the section on the map that lie whole inside Scroll, from top to bottom.
func _map_nodes_in_view(f: Fixture) -> Array:
	return ManualTests.MAP_KEYS.filter(
			func(key): return _whole_inside(f.scroll(), f.find(key)))


func test_t32_the_section_on_traces_can_be_reached() -> String:
	return await _with_input(func(f: Fixture) -> String:
		f.manual.open()
		await ManualTests.frames()
		_key(KEY_END)
		await ManualTests.frames()
		var missing := _traces_nodes_not_in_view(f)
		if not missing.is_empty():
			return "after End %s are not in view" % [missing]
		_key(KEY_HOME)
		await ManualTests.frames()
		missing = _traces_nodes_not_in_view(f)
		if f.scroll().scroll_vertical != 0 or missing != ManualTests.TRACES_KEYS:
			return "after Home it is at %d, and %s are out of view" % [
					f.scroll().scroll_vertical, missing]
		var before := -1
		while f.scroll().scroll_vertical != before:
			before = f.scroll().scroll_vertical
			_key(KEY_PAGEDOWN)
			await ManualTests.frames()
			var hidden := _traces_nodes_not_in_view(f)
			missing = missing.filter(func(key): return key in hidden)
		return "" if missing.is_empty() else "%s are never whole in view on the way down" % [missing])


## Those of the section on traces that do not lie whole inside Scroll, from top to bottom.
func _traces_nodes_not_in_view(f: Fixture) -> Array:
	return ManualTests.TRACES_KEYS.filter(
			func(key): return not _whole_inside(f.scroll(), f.find(key)))


func test_t42_the_section_on_threats_can_be_reached() -> String:
	return await _with_input(func(f: Fixture) -> String:
		f.manual.open()
		await ManualTests.frames()
		var missing := ManualTests.THREATS_KEYS.duplicate()
		var before := -1
		while f.scroll().scroll_vertical != before:
			before = f.scroll().scroll_vertical
			_key(KEY_PAGEDOWN)
			await ManualTests.frames()
			missing = missing.filter(
					func(key): return not _whole_inside(f.scroll(), f.find(key)))
		if before <= 0:
			return "Page Down does not move the page"
		return "" if missing.is_empty() else "%s are never whole in view on the way down" % [missing])


# --- Layout ---

func test_t15_layout_at_three_sizes() -> String:
	for size in SIZES:
		var f := Fixture.new(size)
		f.manual.open()
		await ManualTests.frames()
		_print_measures(f, size)
		var problem := _layout_problem(f, size)
		f.free_all()
		if problem != "":
			return "at %s: %s" % [size, problem]
	return ""


func _print_measures(f: Fixture, size: Vector2) -> void:
	var ends := ["Shape_COMPLEX", "Shape_REPEATING_ECHO"].map(
			func(wanted): return f.find(wanted).get_global_rect().end.y)
	var traces := f.find("TracesSeen").get_global_rect().end.y - f.find("TracesHeading").global_position.y
	print("  field manual at %s: Scroll %s from y %d, ShapeScope %s, rows end at %s, page %d, scrolls by %d, traces %d, least size %s" % [
			size, f.scroll().size, f.scroll().global_position.y, f.scope(&"NATURAL").size, ends,
			f.find("Page").size.y, _end(f), traces, f.find("ManualLayout").get_combined_minimum_size()])


func _layout_problem(f: Fixture, size: Vector2) -> String:
	var wanted := NAMES.duplicate()
	for id in ManualTests.SHAPES:
		wanted.append_array(IN_A_SHAPE.map(func(part): return "Shape_%s/%s" % [id, part]))
	for id in ManualTests.PHASES:
		wanted.append_array(IN_A_PHASE.map(func(part): return "Phase_%s/%s" % [id, part]))
	for id in ["SourceAnalyzer", "SourceProbe", "SourceSpy"]:
		wanted.append_array(IN_A_SOURCE.map(func(part): return "%s/%s" % [id, part]))
	for path: String in wanted:
		var node: Node = f.find(path.get_slice("/", 0))
		if node == null or not node.has_node("./" + path.substr(path.find("/") + 1)) \
				and path.contains("/"):
			return "there is no %s" % path

	var background: Panel = f.manual.get_node("Background")
	for part: Control in [f.manual, background]:
		if part.get_global_rect() != Rect2(Vector2.ZERO, size):
			return "%s is at %s" % [part.name, part.get_global_rect()]
	var box := background.get_theme_stylebox("panel") as StyleBoxFlat
	if box == null or box.bg_color != ConsolePalette.BACKGROUND or box.bg_color.a != 1.0 \
			or not box.draw_center:
		return "the background is drawn with %s" % [box if box == null else box.bg_color]
	var least := (f.find("ManualLayout") as Control).get_combined_minimum_size()
	if least.x > SMALLEST.x or least.y > SMALLEST.y:
		return "ManualLayout needs %s" % least

	var left := f.scroll().get_global_rect().position.x
	var bar := f.scroll().get_v_scroll_bar()
	if not bar.is_visible_in_tree():
		return "the scroll bar is not shown"
	for node: Control in f.find("Page").find_children("*", "Control", true, false):
		var place := node.get_global_rect()
		if place.position.x < left or place.end.x > bar.global_position.x:
			return "%s is at %s, the bar at %s" % [node.name, place, bar.global_position.x]

	var parts: Array[Control] = []
	for node: Control in f.manual.find_children("*", "Control", true, false):
		if node is Label or node is Button or node is ScopeView or node.name == &"PhaseSample":
			parts.append(node)
	for i in parts.size():
		if parts[i].size.y < parts[i].get_combined_minimum_size().y:
			return "%s is too low for its text" % parts[i].name
		if String(parts[i].name) in ONE_LINE and parts[i] is Label \
				and (parts[i] as Label).get_line_count() != 1:
			return "%s is on several lines" % parts[i].name
		for j in range(i + 1, parts.size()):
			if parts[i].get_global_rect().intersects(parts[j].get_global_rect()) \
					and parts[j].get_parent() != parts[i]:
				return "%s and %s overlap" % [f.manual.get_path_to(parts[i]), f.manual.get_path_to(parts[j])]

	for id in ManualTests.SHAPES:
		var area := f.scope(id).size
		if area.y != 150 or area.x < 300 or absf(area.x - f.scope(&"NATURAL").size.x) > 1:
			return "the scope of %s is %s" % [id, area]
	for id in ManualTests.PHASES:
		var sample: Control = f.find("Phase_" + id).get_node("PhaseSample")
		if sample.size != Vector2(300, 32) or sample.position.y != 0:
			return "the sample of %s is %s at %s" % [id, sample.size, sample.position]
		if sample.get_node("PhaseLabel").get_rect() != Rect2(Vector2.ZERO, sample.size):
			return "the label of %s does not fill its sample" % id
	return _font_problem(f)


func _font_problem(f: Fixture) -> String:
	for node in f.text_nodes():
		var expected := 14
		if node.name == &"ManualTitle":
			expected = 20
		elif String(node.name).ends_with("Heading"):
			expected = 18
		elif node.name in [&"ShapeName", &"SourceName"]:
			expected = 16
		if node.get_theme_font_size("font_size") != expected:
			return "%s has the font size %d" % [node.name, node.get_theme_font_size("font_size")]
	return ""


func test_t16_what_is_in_view() -> String:
	var f := Fixture.new()
	f.manual.open()
	await ManualTests.frames()
	var problem := ""
	for shape in f.shapes():
		if not _whole_inside(f.scroll(), shape):
			problem = "%s is not in view" % shape.name
	var place := f.close_button().get_global_rect()
	if not _whole_inside(f.window, f.close_button()):
		problem = "Close is not inside the window"
	f.scroll().scroll_vertical = _end(f)
	await ManualTests.frames()
	if problem == "" and not _whole_inside(f.scroll(), f.find("TracesSeen")):
		problem = "TracesSeen is not in view at the end"
	if problem == "" and f.close_button().get_global_rect() != place:
		problem = "Close moved"
	f.free_all()
	return problem
