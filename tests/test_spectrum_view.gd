extends RefCounted
## Tests of scripts/ui/spectrum_view.gd against hub/specs/main_screen.md (R16, T44).
## The numbers and colours are written out here on purpose.

const PANEL_SIZE := Vector2(377, 104)
const LEVELS := [0.05, 0.08, 0.3, 0.5, 0.51, 0.75, 0.76, 0.9, 1.0, 0.2]

const LOW := "64b4ff"  # 100, 180, 255
const MIDDLE := "8cc8ff"  # 140, 200, 255
const HIGH := "ffdc78"  # 255, 220, 120


## T44. Its last part, that the ten levels on the connected screen are the `bands` the
## rules return, is left for the order that puts the view in the analyzer panel.
func test_t44_layout_at_377x104() -> String:
	var heights := [6, 6, 24, 40, 40, 60, 60, 72, 80, 16]
	var colors := [LOW, LOW, LOW, LOW, MIDDLE, MIDDLE, HIGH, HIGH, HIGH, LOW]
	var bars := SpectrumView.layout(PANEL_SIZE, LEVELS)
	if bars.size() != 10:
		return "%d bars instead of 10" % bars.size()
	for i in 10:
		var rect: Rect2 = bars[i]["rect"]
		if absf(rect.size.y - heights[i]) > 1:
			return "bar %d is %s high, not %d" % [i, rect.size.y, heights[i]]
		if rect.size.x != 29:
			return "bar %d is %s wide, not 29" % [i, rect.size.x]
		if rect.position.x != 12 + i * 35:
			return "bar %d starts at %s" % [i, rect.position.x]
		if rect.end.y != 86:
			return "bar %d stands at %s, not on the base line at 86" % [i, rect.end.y]
		var color: Color = bars[i]["color"]
		if color.to_html(false) != colors[i]:
			return "bar %d has the colour %s, not %s" % [i, color.to_html(false), colors[i]]
	if bars[9]["rect"].end.x != 356:
		return "the last bar ends at %s, not 356" % bars[9]["rect"].end.x
	return ""


func test_t44_no_bars_for_an_empty_array() -> String:
	var bars := SpectrumView.layout(PANEL_SIZE, [])
	return "" if bars.is_empty() else "%d bars for an empty array" % bars.size()


func test_bars_fit_the_smallest_and_a_large_size() -> String:
	for size: Vector2 in [Vector2(200, 60), Vector2(682, 464)]:
		var bars := SpectrumView.layout(size, LEVELS)
		if bars.size() != 10:
			return "%s: %d bars instead of 10" % [size, bars.size()]
		var free_from := 0.0
		for i in 10:
			var rect: Rect2 = bars[i]["rect"]
			if rect.size.x < 8:
				return "%s: bar %d is only %s wide" % [size, i, rect.size.x]
			if rect.size.y < 1:
				return "%s: bar %d cannot be seen" % [size, i]
			if rect.position.x < free_from:
				return "%s: bar %d overlaps the one before" % [size, i]
			free_from = rect.end.x
			if not Rect2(Vector2.ZERO, size).encloses(rect):
				return "%s: bar %d is outside: %s" % [size, i, rect]
			if rect.end.y != size.y - 18:
				return "%s: bar %d is not on the base line: %s" % [size, i, rect]
	return ""


func test_levels_are_held_for_the_height() -> String:
	var bars := SpectrumView.layout(PANEL_SIZE, [-1.0, 0.0, 0.08, 1.0, 1.5, 20.0])
	var heights := bars.map(func(bar: Dictionary) -> float: return bar["rect"].size.y)
	if heights != [6.0, 6.0, 6.0, 80.0, 80.0, 80.0]:
		return "the heights are %s" % [heights]
	return ""


func test_the_view_keeps_a_copy() -> String:
	var view := SpectrumView.new()
	var given := LEVELS.duplicate()
	view.set_levels(given)
	given[0] = 1.0
	given.clear()
	var after_given := view.get_levels()
	view.get_levels().clear()
	var after_read := view.get_levels()
	view.set_levels([])
	var emptied := view.get_levels()
	view.free()
	if after_given != LEVELS:
		return "changing the given array changed the view: %s" % [after_given]
	if after_read != LEVELS:
		return "changing the array that was read changed the view: %s" % [after_read]
	if not emptied.is_empty():
		return "an empty array left %s" % [emptied]
	return ""


func test_the_view_clips_and_ignores_the_mouse() -> String:
	var view := SpectrumView.new()
	var clips := view.clip_contents
	var filter := view.mouse_filter
	var tooltip := view.tooltip_text
	view.free()
	if not clips:
		return "clipping is off"
	if filter != Control.MOUSE_FILTER_IGNORE:
		return "it takes mouse input"
	return "" if tooltip == "" else "it has the tooltip %s" % tooltip


## A script error while drawing is reported by the runner.
func test_the_view_draws_in_the_tree() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var view := SpectrumView.new()
	view.size = PANEL_SIZE
	var draws := [0]
	view.draw.connect(func() -> void: draws[0] += 1)
	tree.root.add_child(view)
	var problem := ""
	# null: never given any.
	for levels in [null, LEVELS, []]:
		draws[0] = 0
		if levels != null:
			view.set_levels(levels)
		for i in 2:
			await tree.process_frame
		if draws[0] == 0:
			problem = "it did not draw with the levels %s" % [levels]
			break
	view.queue_free()
	return problem
