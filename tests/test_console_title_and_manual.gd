extends RefCounted
## The title screen and the field manual in the shared theme: the part of T10, T14, T18
## and T19 of hub/specs/console_theme.md that concerns these two screens and, for T10,
## App. T10 and T14 cover the galactic map by itself too. Of the play screen only
## the two views it holds are here. Names and sizes are written out on purpose.

const TITLE := "res://scenes/title_screen.tscn"
const MANUAL := "res://scenes/field_manual.tscn"
const PLAY := "res://scenes/play.tscn"
const APP := "res://scenes/app.tscn"
const MAP := "res://scenes/galactic_map.tscn"

## Each node of R4 that shows a text or takes a look: its class, variation and font size.
## The size is 0 where R4 gives none.
const TITLE_NODES := {
	"Background": ["Panel", &"ScreenBackground", 0],
	"%TitleLabel": ["Label", &"", 48],
	"%TaglineLabel": ["Label", &"", 16],
	"%VolumeCaption": ["Label", &"", 16],
	"%CreditLabel": ["Label", &"", 14],
	"%VolumeValue": ["Label", &"DataLabel", 16],
	"%VersionLabel": ["Label", &"DataLabel", 14],
	"%BeginMonitoring": ["Button", &"PrimaryButton", 18],
	"%FieldManualButton": ["Button", &"", 18],
	"%Quit": ["Button", &"", 18],
	"%VolumeSlider": ["HSlider", &"", 0],
}

var _root: Window = (Engine.get_main_loop() as SceneTree).root


## Puts the scene in a Control of 1280x720 in the tree. Free the Control afterwards.
func _show(screen: Control) -> Control:
	var holder := Control.new()
	holder.size = Vector2(1280, 720)
	holder.add_child(screen)
	_root.add_child(holder)
	return holder


func _count(pattern: String, text: String) -> int:
	return RegEx.create_from_string(pattern).search_all(text).size()


func test_t10_no_look_is_typed_in_the_scenes() -> String:
	for path in [TITLE, MANUAL, APP, MAP]:
		var text := FileAccess.get_file_as_string(path)
		if not text.contains("[node name="):
			return "%s cannot be read" % path
		var colors := _count("\\bColor8?\\s*\\(", text)
		if colors != (1 if path == TITLE else 0):
			return "%s has %d colors" % [path, colors]
		# As a sub-resource or from a file.
		if _count("type=\"(StyleBox\\w*|Theme|FontFile|FontVariation|SystemFont)\"", text) != 0:
			return "%s holds a theme, a style box or a font" % path
	var shade := "\\[node name=\"Shade\"[^\\[]*\\ncolor = Color\\(0, 0, 0, 0\\.6\\)\\n"
	return "" if _count(shade, FileAccess.get_file_as_string(TITLE)) == 1 \
			else "the one color of the title screen is not Shade's"


## Also T26 of title_screen.md, for the title screen by itself.
func test_t14_the_shared_theme_from_the_start() -> String:
	# The scene, and the paths in it whose theme is read. The root of the play screen
	# belongs to the play screen's own tests.
	for case in [[TITLE, [".", "FieldManual"]], [MANUAL, ["."]], [PLAY, ["FieldManual", "GalacticMap"]],
			[MAP, ["."]]]:
		var screen: Control = load(case[0]).instantiate()
		var themes := {}
		for path in case[1]:
			themes["%s before" % path] = screen.get_node(path).theme
		var holder := _show(screen)
		await _root.get_tree().process_frame
		for path in case[1]:
			themes["%s after" % path] = screen.get_node(path).theme
		holder.free()
		for moment in themes:
			if not is_same(themes[moment], ConsoleTheme.shared()):
				return "%s, %s it enters the tree: %s" % [case[0], moment, themes[moment]]
	return ""


func test_t18_variations_and_sizes_of_the_title_screen() -> String:
	var title: Control = load(TITLE).instantiate()
	var holder := _show(title)
	var problem := _title_problem(title)
	holder.free()
	return problem


func _title_problem(title: Control) -> String:
	for path in TITLE_NODES:
		var node: Control = title.get_node_or_null(path)
		if node == null:
			return "there is no %s" % path
		var problem := _node_problem(node, TITLE_NODES[path])
		if problem != "":
			return problem
	# Nothing else has a variation, so there is no CaptionLabel and one primary button.
	var varied := _varied(title.get_node("%Content"))
	varied.sort()
	return "" if varied == ["BeginMonitoring", "VersionLabel", "VolumeValue"] \
			else "these have a variation: %s" % [varied]


func test_t18_variations_and_sizes_of_the_manual() -> String:
	var manual: FieldManual = load(MANUAL).instantiate()
	var holder := _show(manual)
	manual.open()
	await _root.get_tree().process_frame
	var problem := _manual_problem(manual)
	holder.free()
	return problem


func _manual_problem(manual: FieldManual) -> String:
	var problem := _node_problem(manual.get_node("Background"), ["Panel", &"ScreenBackground", 0])
	if problem == "":
		problem = _node_problem(manual.get_node("%Close"), ["Button", &"", 14])
	if problem == "":
		problem = _node_problem((manual.get_node("%Scroll") as ScrollContainer).get_v_scroll_bar(),
				["VScrollBar", &"", 0])
	if problem != "":
		return problem
	var labels := manual.find_children("*", "Label", true, false)
	if labels.size() != 53:
		return "there are %d labels" % labels.size()
	for label: Label in labels:
		var size := 14
		if label.name == &"ManualTitle":
			size = 20
		elif String(label.name).ends_with("Heading"):
			size = 18
		elif label.name in [&"ShapeName", &"SourceName"]:
			size = 16
		problem = _node_problem(label, ["Label", &"", size])
		if problem != "":
			return problem
	var varied := _varied(manual)
	return "" if varied == ["Background"] else "these have a variation: %s" % [varied]


func _node_problem(node: Control, expected: Array) -> String:
	var got := [node.get_class(), node.theme_type_variation,
			node.get_theme_font_size("font_size") if expected[2] != 0 else 0]
	return "" if got == expected else "%s is %s, not %s" % [node.name, got, expected]


## The names of the nodes below this one that have a variation.
func _varied(top: Control) -> Array:
	return top.find_children("*", "Control", true, false).filter(
			func(node): return node.theme_type_variation != &"").map(
			func(node): return String(node.name))


func test_t19_the_scope_keeps_its_font() -> String:
	var plain := Control.new()
	_root.add_child(plain)
	var expected := plain.get_theme_default_font()
	plain.free()
	var title: TitleScreen = load(TITLE).instantiate()
	var holder := _show(title)
	var font := title.scope.get_theme_default_font()
	holder.free()
	return "" if expected != null and is_same(font, expected) else "the scope's font is %s" % font
