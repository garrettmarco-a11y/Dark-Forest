extends RefCounted
## The layout and the look of the galactic map: T36 and T38 of hub/specs/galactic_map.md,
## whose numbers these are. T38 is also the map's part of T18 of hub/specs/console_theme.md.

const Support := preload("res://tests/test_galactic_map_support.gd")
const Fixture := Support.Fixture

const REGULAR := "res://fonts/JetBrainsMonoNL-Regular.woff2"
const SOURCES: Array[String] = [
	Support.SCENE, "res://scripts/ui/galactic_map.gd", "res://scripts/ui/map_canvas.gd",
	"res://scripts/ui/map_chart.gd", "res://scripts/ui/map_shapes.gd", "res://scripts/ui/map_sample.gd",
]

const ROWS: Array[String] = [
	"LegendPost", "LegendQuiet", "LegendEmerging", "LegendDeveloping", "LegendAdvanced",
	"LegendDestroyed", "LegendStruck", "LegendStretched", "LegendSharp", "LegendHunter",
	"LegendWarm",
]
## Each named node of R12 but the rows, and the named node it is in.
const PARENTS := {
	"Background": "GalacticMap", "MapLayout": "GalacticMap", "MapTitleRow": "MapLayout",
	"MapTitle": "MapTitleRow", "Close": "MapTitleRow", "MapBody": "MapLayout", "Chart": "MapBody",
	"LegendPanel": "MapBody", "Legend": "LegendPanel", "HoverLine": "MapLayout",
}
## The table of console_theme.md R4: class, variation and font size, 0 where there is none.
const LOOKS := {
	"Background": ["Panel", &"ScreenBackground", 0],
	"MapTitle": ["Label", &"", 20],
	"Close": ["Button", &"", 14],
	"LegendPanel": ["PanelContainer", &"", 0],
	"HoverLine": ["Label", &"DataLabel", 14],
	"Chart": ["Control", &"", 0],
}


# --- T36 ---

func test_t36_layout_at_two_sizes() -> String:
	for size: Vector2 in Support.RADIUS:
		var f := Fixture.new(size)
		f.map.open_with(Support.entries())
		await Support.frames()
		var problem := _tree_problem(f)
		if problem == "":
			problem = _places_problem(f, size)
		if problem == "":
			problem = _overlap_problem(f)
		if problem == "":
			problem = _chart_problem(f, size)
		print("  galactic map at %s: Chart %s, LegendPanel %s, HoverLine %s, least size %s" % [
				size, f.chart.get_global_rect(), f.find("LegendPanel").get_global_rect(),
				f.find("HoverLine").get_global_rect(), f.find("MapLayout").get_combined_minimum_size()])
		f.free_all()
		if problem != "":
			return "at %s: %s" % [size, problem]
	return ""


func _tree_problem(f: Fixture) -> String:
	var parents := PARENTS.duplicate()
	for row in ROWS:
		parents[row] = "Legend"
	for name: String in parents:
		var node := f.find(name)
		var parent: Control = f.map if parents[name] == "GalacticMap" else f.find(parents[name])
		if node == null or not parent.is_ancestor_of(node):
			return "there is no %s in %s" % [name, parents[name]]
	for row in ROWS:
		for part in ["LegendSample", "LegendText"]:
			if not f.find(row).has_node(part):
				return "there is no %s in %s" % [part, row]
	return ""


## The rules of R12.
func _places_problem(f: Fixture, size: Vector2) -> String:
	var whole := Rect2(Vector2.ZERO, size)
	for part: Control in [f.map, f.find("Background"), f.find("MapLayout")]:
		if part.get_global_rect() != whole:
			return "%s is at %s" % [part.name, part.get_global_rect()]
	var least := f.find("MapLayout").get_combined_minimum_size()
	if least.x > 1280 or least.y > 720:
		return "MapLayout needs %s" % least

	var inner := whole.grow(-16)
	var title := f.find("MapTitleRow").get_global_rect()
	var body := f.find("MapBody").get_global_rect()
	var chart := f.chart.get_global_rect()
	var panel := f.find("LegendPanel").get_global_rect()
	var line := f.find("HoverLine").get_global_rect()
	var close := f.close_button().get_global_rect()
	if title.position != inner.position or title.size.x != inner.size.x:
		return "MapTitleRow is at %s" % title
	if close.end.x != inner.end.x or close.size.x < 96 or close.size.y < 32:
		return "Close is at %s" % close
	if body.position != Vector2(16, title.end.y + 8) or body.size.x != inner.size.x:
		return "MapBody is at %s" % body
	if line.position != Vector2(16, body.end.y + 8) or line.end != inner.end or line.size.y < 20:
		return "HoverLine is at %s" % line
	if chart.position != body.position or chart.size.y != body.size.y \
			or chart.end.x != panel.position.x - 16 or chart.size.x < 400 or chart.size.y < 400:
		return "Chart is at %s" % chart
	if panel.position.y != body.position.y or panel.end.x != inner.end.x or panel.size.x != 300:
		return "LegendPanel is at %s" % panel
	if f.find("Legend").get_global_rect() != panel.grow(-12):
		return "Legend is at %s in %s" % [f.find("Legend").get_global_rect(), panel]

	var end := f.find("Legend").global_position.y - 8
	for name in ROWS:
		var row := f.find(name).get_global_rect()
		if row.position.y != end + 8:
			return "%s is at %s" % [name, row]
		end = row.end.y
		var sample: Control = f.find(name).get_node("LegendSample")
		var text: Label = f.find(name).get_node("LegendText")
		if sample.size != Vector2(48, 24) or text.global_position.x != sample.get_global_rect().end.x + 8:
			return "in %s the sample is at %s, the text at %s" % [
					name, sample.get_global_rect(), text.get_global_rect()]
	return "" if end == f.find("Legend").get_global_rect().end.y else "the last row ends at %s" % end


## Nothing visible lies outside the window or over another part.
func _overlap_problem(f: Fixture) -> String:
	var window := Rect2(Vector2.ZERO, Vector2(f.root.size))
	var parts: Array[Control] = []
	for node: Control in f.map.find_children("*", "Control", true, false):
		if not window.encloses(node.get_global_rect()):
			return "%s is at %s" % [node.name, node.get_global_rect()]
		if node is Label or node is Button or node is MapSample or node is MapCanvas \
				or node is PanelContainer:
			parts.append(node)
	if parts.size() != 27:
		return "%d parts are visible" % parts.size()
	for i in parts.size():
		var least := parts[i].get_combined_minimum_size()
		if parts[i].size.x < least.x or parts[i].size.y < least.y:
			return "%s is too small for its content" % parts[i].name
		for j in range(i + 1, parts.size()):
			if parts[i].get_global_rect().intersects(parts[j].get_global_rect()) \
					and not parts[i].is_ancestor_of(parts[j]):
				return "%s and %s overlap" % [f.map.get_path_to(parts[i]), f.map.get_path_to(parts[j])]
	return ""


## The circle, the names and the marks are inside Chart, with the radius of T21.
func _chart_problem(f: Fixture, size: Vector2) -> String:
	var area := Rect2(Vector2.ZERO, f.chart.size)
	var radius: float = Support.RADIUS[size]
	if f.drawn_rings() != [area.get_center(), radius]:
		return "the rings are drawn with %s in %s" % [f.drawn_rings(), area]
	var circle := Rect2(area.get_center(), Vector2.ZERO).grow(radius)
	if not area.encloses(circle):
		return "the circle is in %s, the chart is %s" % [circle, area.size]
	var font: Font = load(REGULAR)
	var places := MapChart.sector_name_places(area.get_center(), radius)
	if places.size() != 8:
		return "there are %d names" % places.size()
	for sector in places:
		var box := MapCanvas.text_box(sector, places[sector], MapCanvas.SECTOR_NAME_FONT_SIZE)
		if box.size != font.get_string_size(sector, HORIZONTAL_ALIGNMENT_LEFT, -1, 14) \
				or not box.get_center().is_equal_approx(places[sector]):
			return "%s is drawn in %s" % [sector, box]
		if not area.encloses(box):
			return "%s is in %s, the chart is %s" % [sector, box, area.size]
	return ""


## The longest line of R12 is on one line and changes no size.
func test_t36_the_hover_line_keeps_its_height() -> String:
	var f := Fixture.new()
	var entries: Array[Dictionary] = [Support.entry(&"RETURNED", &"NE", {
		"bearing": 45, "distance": 46, "stage": &"DEVELOPING", "world": {
			"designation": "KW-100", "first_turn": 112, "status": &"RETURNED", "status_turn": 132,
			"stage_name": "developing"}})]
	f.map.open_with(entries)
	await Support.frames()
	var line: Label = f.find("HoverLine")
	var before := line.get_global_rect()
	f.move_to(f.place_of(entries[0]))
	await Support.frames()
	var problem := ""
	if line.text != "KW-100 · turn 112 · returned turn 132, developing · NE":
		problem = "it says '%s'" % line.text
	elif line.get_global_rect() != before or line.get_line_count() != 1 \
			or line.get_combined_minimum_size().x > before.size.x:
		problem = "it is at %s with %d lines, before at %s" % [
				line.get_global_rect(), line.get_line_count(), before]
	f.free_all()
	return problem


# --- T38 ---

func test_t38_the_look_of_every_node() -> String:
	var map: GalacticMap = load(Support.SCENE).instantiate()
	var early := map.theme
	map.free()
	if not is_same(early, ConsoleTheme.shared()):
		return "before it enters the tree the theme is %s" % early
	var f := Fixture.new()
	f.map.open_with(Support.entries())
	await Support.frames()
	var problem := _look_problem(f)
	f.free_all()
	return problem


func _look_problem(f: Fixture) -> String:
	if not is_same(f.map.theme, ConsoleTheme.shared()):
		return "the theme is %s" % f.map.theme
	var looks := {}
	for name: String in LOOKS:
		looks[f.find(name)] = LOOKS[name]
	for row in ROWS:
		looks[f.find(row).get_node("LegendText")] = ["Label", &"", 14]
		looks[f.find(row).get_node("LegendSample")] = ["Control", &"", 0]
	var plain := Label.new()
	f.window.add_child(plain)
	var default_font := plain.get_theme_font("font")
	for node: Control in looks:
		var expected: Array = looks[node]
		var got := [node.get_class(), node.theme_type_variation,
				node.get_theme_font_size("font_size") if expected[2] != 0 else 0]
		if got != expected:
			return "%s is %s, not %s" % [f.map.get_path_to(node), got, expected]
		if expected[2] != 0:
			var font: Font = load(REGULAR) if node.name == &"HoverLine" else default_font
			if not is_same(node.get_theme_font("font"), font):
				return "%s has another font" % f.map.get_path_to(node)
	for node: Control in f.map.find_children("*", "Control", true, false):
		if node.theme_type_variation != &"" and not node.name in [&"Background", &"HoverLine"]:
			return "%s has a variation" % node.name
		if node.theme != null or node.tooltip_text != "":
			return "%s has a theme of its own or a tooltip" % node.name
		if node is Label:
			var wraps: bool = node.autowrap_mode != TextServer.AUTOWRAP_OFF
			if wraps != (node.name == &"LegendText"):
				return "%s, wrapping is %s" % [node.name, wraps]
	# Drawn text: in the console font, the names at 14 and the distances at 12.
	var sizes := [MapCanvas.SECTOR_NAME_FONT_SIZE, MapCanvas.DISTANCE_FONT_SIZE, MapShapes.NUMBER_FONT_SIZE]
	if sizes != [14, 12, 14]:
		return "drawn text has the sizes %s" % [sizes]
	return "" if is_same(MapCanvas._font(), load(REGULAR)) else "drawn text has another font"


## No color value and no random call, as test_map_shapes.gd checks for the earlier scripts.
func test_t38_no_color_value_and_no_random_call() -> String:
	var sources = load("res://tests/test_sources.gd").new()
	var color_value: String = load("res://tests/test_map_shapes.gd").COLOR_VALUE
	for path in SOURCES:
		var text := FileAccess.get_file_as_string(path)
		if text == "":
			return "%s cannot be read" % path
		var found: Array = sources._matches(color_value, text)
		found.append_array(sources._randomness_in_sim(text, path))
		found.append_array(sources._random_calls_in_ui(text))
		if not found.is_empty():
			return "%s, %s" % [path, "; ".join(found)]
	return ""
