extends RefCounted
## Tests of scenes/title_screen.tscn and scripts/ui/title_screen.gd: the title screen by
## itself (hub/specs/title_screen.md, whose T-numbers these are). What App makes of its
## signals is in test_app.gd. Names and texts are written out here on purpose.

const Support := preload("res://tests/test_app_support.gd")
const Helpers := preload("res://tests/helpers.gd")
const VERSION_SETTING := "application/config/version"

const SHAPES: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST", &"REPEATING_ECHO",
]

const TEXTS := {
	"TitleLabel": "THE DARK FOREST",
	"TaglineLabel": "Deep-space monitoring station · Classify signals · Choose silence or strike",
	"BeginMonitoring": "Begin Monitoring",
	"FieldManualButton": "Field Manual",
	"Quit": "Quit",
	"VolumeCaption": "Music volume",
	"VolumeValue": "55%",
	"CreditLabel": "Music by DSTechnician · Pixabay",
}

## The controls that may not overlap.
const PARTS := ["TitleLabel", "TaglineLabel", "BeginMonitoring", "FieldManualButton", "Quit",
	"VolumeCaption", "VolumeSlider", "VolumeValue", "CreditLabel", "VersionLabel"]
const BUTTONS := ["BeginMonitoring", "FieldManualButton", "Quit"]


## A title screen without App, that moves only when a test moves it.
class TitleStage extends Support.Stage:
	var title: TitleScreen
	## What it sent: "begin", "quit", or a volume with the text shown at that moment.
	var sent: Array = []

	## Without a volume none is set.
	func _init(volume := -1, size := Vector2(1280, 720)) -> void:
		super(size)
		title = load("res://scenes/title_screen.tscn").instantiate()
		if volume != -1:
			title.initial_volume = volume
		title.begin_requested.connect(func() -> void: sent.append("begin"))
		title.quit_requested.connect(func() -> void: sent.append("quit"))
		title.volume_changed.connect(func(percent: int) -> void:
			sent.append([percent, find("VolumeValue").text]))
		holder.add_child(title)
		title.set_process(false)
		title.scope.set_process(false)

	func find(wanted: String) -> Control:
		return title.find_child(wanted, true, false)

	## A scope as large as the title's that shows this shape and never moved.
	func reference_trace(shape: StringName) -> PackedVector2Array:
		var scope := ScopeView.new()
		scope.trace_only = true
		scope.size = title.scope.size
		scope.show_signal(ScopeTrace.example_signal(shape, &"NEUTRAL"), false)
		var result := scope.trace_points()
		scope.free()
		return result


## Gives the body a title screen, and clears up after it.
func _on_title(body: Callable, volume := -1) -> String:
	var stage := TitleStage.new(volume)
	var result: Variant = await body.call(stage)
	stage.close()
	return result if result is String else "the test was aborted"


# --- What it shows ---

func test_t3_texts() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		for wanted in TEXTS:
			if stage.find(wanted).text != TEXTS[wanted]:
				return "%s says '%s'" % [wanted, stage.find(wanted).text]
		var version: String = "v" + ProjectSettings.get_setting(VERSION_SETTING)
		if stage.find("VersionLabel").text != version:
			return "the version is '%s'" % stage.find("VersionLabel").text
		# R3: there are no other texts and no tooltips. The manual's own are in field_manual.md.
		for node: Control in stage.find("Content").find_children("*", "Control", true, false):
			if node.tooltip_text != "":
				return "%s has a tooltip" % node.name
			if "text" in node and not TEXTS.has(String(node.name)) and node.name != &"VersionLabel":
				return "%s has a text too" % node.name
		return "")


func test_t4_the_version_is_the_projects() -> String:
	var real: String = ProjectSettings.get_setting(VERSION_SETTING)
	# Edge case 10 is the one without a version.
	for case in [["9.8.7", "v9.8.7"], [null, "v"]]:
		ProjectSettings.set_setting(VERSION_SETTING, case[0])
		var stage := TitleStage.new()
		var text: String = stage.find("VersionLabel").text
		stage.close()
		ProjectSettings.set_setting(VERSION_SETTING, real)
		if text != case[1]:
			return "with the version %s it says '%s'" % [case[0], text]
	var sources: Object = load("res://tests/test_sources.gd").new()
	var paths: Array = sources._files_in("res://scripts", ".gd") + sources._files_in("res://scenes", ".tscn")
	if not paths.has("res://scripts/ui/title_screen.gd") or not paths.has("res://scenes/title_screen.tscn"):
		return "the search does not look at the title screen"
	for path in paths:
		if FileAccess.get_file_as_string(path).contains(real):
			return "%s contains the version" % path
	return ""


func test_t5_nothing_names_the_modulation() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		var forbidden := ["natural", "simple", "complex", "math", "broadcast", "echo", "noise",
			"pulse", "beat"]
		for shown_name: String in Ids.SIGNAL_TYPE_NAMES.values():
			forbidden.append(_plain(shown_name))
		for shape in SHAPES:
			if stage.title.shown_type() != shape:
				return "the shape is %s, not %s" % [stage.title.shown_type(), shape]
			if not stage.title.scope.texts().is_empty():
				return "the scope draws %s" % [stage.title.scope.texts()]
			for property in ["tooltip_text", "accessibility_name", "accessibility_description"]:
				if not property in stage.title:
					return "a Control has no %s to collect" % property
			var collected := _words_of(stage.title)
			if not collected.has("thedarkforest") or not collected.has("volumeslider"):
				return "the check does not collect the texts and names"
			for words in collected:
				for word in forbidden:
					if words.contains(word):
						return "at %s '%s' contains '%s'" % [shape, words, word]
			stage.title.advance_cycle(8.0)
		return "")


func _plain(text: String) -> String:
	return text.to_lower().replace(" ", "").replace("_", "")


## Everything a player or a screen reader could find on the visible nodes, and their names.
func _words_of(title: TitleScreen) -> Array[String]:
	var result: Array[String] = []
	for node: Node in [title] + title.find_children("*", "", true, false):
		if node is CanvasItem and not node.is_visible_in_tree():
			continue
		result.append(_plain(node.name))
		for property in ["text", "tooltip_text", "accessibility_name", "accessibility_description"]:
			if property in node:
				result.append(_plain(str(node.get(property))))
	return result


func test_t6_everything_fits() -> String:
	for size in [Vector2(1280, 720), Vector2(1920, 1080), Vector2(2560, 1440)]:
		var places := []
		for volume in [0, 100]:
			var stage := TitleStage.new(volume, size)
			await stage.frames(2)
			var problem := _check_layout(stage, size)
			places.append(BUTTONS.map(func(wanted): return stage.find(wanted).get_global_rect()))
			stage.close()
			if problem != "":
				return "%s at %d: %s" % [size, volume, problem]
		if places[0] != places[1]:
			return "%s: the buttons are at %s for 0 and at %s for 100" % [size, places[0], places[1]]
	return ""


func _check_layout(stage: TitleStage, size: Vector2) -> String:
	var window := Rect2(Vector2.ZERO, size)
	for wanted in PARTS + ["Content", "Scope", "Shade", "Layout", "VolumeRow", "FieldManual"]:
		if stage.find(wanted) == null:
			return "there is no %s" % wanted
	for node: Control in stage.title.find_children("*", "Control", true, false):
		if node.is_visible_in_tree() and not window.encloses(node.get_global_rect()):
			return "%s is at %s" % [node.name, node.get_global_rect()]
	for i in PARTS.size():
		for j in i:
			if stage.find(PARTS[i]).get_global_rect().intersects(stage.find(PARTS[j]).get_global_rect()):
				return "%s and %s overlap" % [PARTS[j], PARTS[i]]
	for wanted in ["Scope", "Shade"]:
		if stage.find(wanted).get_global_rect() != window:
			return "%s is at %s" % [wanted, stage.find(wanted).get_global_rect()]
	var needed := stage.find("Layout").get_combined_minimum_size()
	if needed.x > 1280 or needed.y > 720:
		return "Layout needs %s" % needed
	return ""


## The sizes in R4.
func test_t6_sizes() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		await stage.frames(2)
		var font_sizes := {"TitleLabel": 48, "TaglineLabel": 16, "VolumeCaption": 16,
			"VolumeValue": 16, "BeginMonitoring": 18, "FieldManualButton": 18, "Quit": 18,
			"CreditLabel": 14, "VersionLabel": 14}
		for wanted in font_sizes:
			if stage.find(wanted).get_theme_font_size("font_size") != font_sizes[wanted]:
				return "the font size of %s is wrong" % wanted
		for wanted in BUTTONS:
			if stage.find(wanted).size.x < 280 or stage.find(wanted).size.y < 48:
				return "%s is %s" % [wanted, stage.find(wanted).size]
		if stage.find("VolumeSlider").size.x != 280 or stage.find("VolumeValue").size.x < 48:
			return "the slider or its value has the wrong width"
		return "")


func test_t7_scope_and_shade() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		var scope := stage.find("Scope") as ScopeView
		var shade := stage.find("Shade") as ColorRect
		if scope == null or not scope.trace_only:
			return "Scope is no ScopeView with trace_only"
		if shade == null or not shade.color.is_equal_approx(Color(0, 0, 0, 0.6)):
			return "Shade has the wrong color"
		var order := stage.find("Content").get_children().map(func(node): return String(node.name))
		if order != ["Scope", "Shade", "Layout"]:
			return "the order is %s" % [order]
		if scope.mouse_filter != Control.MOUSE_FILTER_IGNORE \
				or shade.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			return "Scope or Shade catches the mouse"
		return "")


# --- The cycle ---

func test_t8_each_shape_for_eight_seconds() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		var traces := SHAPES.map(func(shape): return stage.reference_trace(shape))
		for i in traces.size():
			if traces[i].is_empty() or traces.find(traces[i]) != i:
				return "the reference traces do not tell the shapes apart"
		for i in 7:
			var expected := SHAPES[i % 6]
			for step in [7.875, 0.125]:
				if stage.title.shown_type() != expected:
					return "shape %d is %s, not %s" % [i + 1, stage.title.shown_type(), expected]
				if stage.title.scope.trace_points() != traces[i % 6]:
					return "the scope does not draw %s" % expected
				stage.title.advance_cycle(step)
		return "" if stage.title.shown_type() == &"SIMPLE" else "it ends with %s" % stage.title.shown_type())


func test_t9_steps_of_any_length() -> String:
	# Each on a new title screen: seconds, and the shape after them.
	for case in [
		[[8.0, &"SIMPLE"]],
		[[20.0, &"COMPLEX"], [3.875, &"COMPLEX"], [0.125, &"MATHEMATICAL"]],
		[[48.0, &"NATURAL"]],
		[[4800008.0, &"SIMPLE"]],
		[[0.0, &"NATURAL"], [-5.0, &"NATURAL"], [7.875, &"NATURAL"], [0.125, &"SIMPLE"]],
	]:
		var problem: String = await _on_title(func(stage: TitleStage) -> String:
			for step in case:
				stage.title.advance_cycle(step[0])
				if stage.title.shown_type() != step[1]:
					return "after %s of %s it is %s" % [step[0], case, stage.title.shown_type()]
				if stage.title.scope.trace_points() != stage.reference_trace(step[1]):
					return "after %s of %s the scope draws another shape" % [step[0], case]
			return "")
		if problem != "":
			return problem
	return ""


func test_t10_the_scroll_goes_on_at_a_change() -> String:
	var traces := []
	for i in 2:
		var problem: String = await _on_title(func(stage: TitleStage) -> String:
			for step in 8:
				stage.title.scope.advance(0.125)
			var scroll := stage.title.scope.scroll_value()
			stage.title.advance_cycle(8.0)
			traces.append(stage.title.scope.trace_points())
			if scroll <= 0.0 or stage.title.scope.scroll_value() != scroll:
				return "the scroll was %s and is %s" % [scroll, stage.title.scope.scroll_value()]
			return "")
		if problem != "":
			return problem
	return "" if traces[0] == traces[1] and not traces[0].is_empty() else "the two traces differ"


func test_t11_the_code_uses_no_chance_and_no_music() -> String:
	var chance := "\\b(rand\\w*|pick_random|shuffle|seed|set_seed)\\b"
	var title_code := Support.code_of("res://scripts/ui/title_screen.gd")
	var app_code := Support.code_of("res://scripts/ui/app.gd")
	if not title_code.contains("func advance_cycle") or not app_code.contains("play_gameplay"):
		return "the code cannot be read"
	if Support.matches(chance + "|\\b(RandomNumberGenerator|play_title|play_gameplay|set_volume"
			+ "|ConfigFile|FileAccess)\\b", title_code) != 0:
		return "title_screen.gd uses something it may not"
	return "" if Support.matches(chance, app_code) == 0 else "app.gd seeds or uses chance"


# --- The slider ---

func test_t12_the_first_volume_is_not_sent() -> String:
	for case in [[0, "0%"], [37, "37%"], [100, "100%"]]:
		var problem: String = await _on_title(func(stage: TitleStage) -> String:
			var slider := stage.find("VolumeSlider") as HSlider
			if slider.min_value != 0.0 or slider.max_value != 100.0 or slider.step != 1.0:
				return "the slider has the wrong range or step"
			if slider.value != case[0] or stage.find("VolumeValue").text != case[1]:
				return "it shows %s and '%s'" % [slider.value, stage.find("VolumeValue").text]
			await stage.frames(1)
			return "" if stage.sent.is_empty() else "it sent %s" % [stage.sent], case[0])
		if problem != "":
			return "%d: %s" % [case[0], problem]
	return ""


func test_t13_each_change_is_sent_once() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		for value in [56, 56, 0, 100, 150]:
			stage.find("VolumeSlider").value = value
		return "" if stage.sent == [[56, "56%"], [0, "0%"], [100, "100%"]] \
				else "it sent %s" % [stage.sent])


# --- Keyboard ---

func test_t15_focus_and_keys() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		await stage.prepare_input()
		# A key, and where the focus is after it. The first is where it starts.
		var order := [
			[KEY_NONE, "BeginMonitoring"],
			[KEY_TAB, "FieldManualButton"], [KEY_TAB, "Quit"], [KEY_TAB, "VolumeSlider"],
			[KEY_TAB, "BeginMonitoring"],
			# R9: Up and down do not go round.
			[KEY_UP, "BeginMonitoring"], [KEY_DOWN, "FieldManualButton"], [KEY_DOWN, "Quit"],
			[KEY_DOWN, "VolumeSlider"], [KEY_DOWN, "VolumeSlider"], [KEY_UP, "Quit"],
			[KEY_ESCAPE, "Quit"], [KEY_DOWN, "VolumeSlider"],
		]
		for i in order.size():
			if order[i][0] != KEY_NONE:
				stage.key(order[i][0])
			if stage.focus_name() != order[i][1]:
				return "after key %d the focus is on '%s', not %s" % [i, stage.focus_name(), order[i][1]]
		if not stage.sent.is_empty():
			return "moving the focus sent %s" % [stage.sent]
		for code in [KEY_RIGHT, KEY_LEFT, KEY_LEFT, KEY_HOME, KEY_END]:
			stage.key(code)
		var expected := [[56, "56%"], [55, "55%"], [54, "54%"], [0, "0%"], [100, "100%"]]
		return "" if stage.sent == expected else "the keys sent %s" % [stage.sent])


# --- By themselves ---

func test_t25_the_title_screen_by_itself() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		var manual := stage.find("FieldManual") as FieldManual
		for wanted in BUTTONS:
			var problem := Helpers.press(stage.find(wanted))
			if problem != "":
				return problem
			if manual.visible != (wanted == "FieldManualButton"):
				return "after %s the manual is %s" % [wanted, "open" if manual.visible else "closed"]
			manual.close()
		if stage.sent != ["begin", "quit"]:
			return "it sent %s" % [stage.sent]
		if stage.title.get_parent() != stage.holder or not stage.title.content.is_visible_in_tree():
			return "the title screen is gone"
		# R5: once it has been taken out, or is hidden, nothing is sent.
		stage.title.hide()
		for wanted in BUTTONS:
			stage.find(wanted).pressed.emit()
		return "" if stage.sent.size() == 2 and not manual.visible \
				else "a hidden button did something")


func test_t25_the_play_screen_by_itself() -> String:
	var stage := Support.Stage.new()
	var play: PlayScreen = load("res://scenes/play.tscn").instantiate()
	var sent := []
	play.main_menu_requested.connect(func() -> void: sent.append(true))
	stage.holder.add_child(play)
	var problem := "" if play.turn_label.text == "Turn: 1" else "no run was started"
	if problem == "":
		problem = stage.end_run(play)
	if problem == "":
		problem = Helpers.press(play.main_menu_button)
	if problem == "" and (sent.size() != 1 or not play.game_over.is_visible_in_tree()):
		problem = "it was sent %d times, or the message is gone" % sent.size()
	stage.close()
	return problem


# --- The look ---

## The font of a Label in the tree without any theme.
func _default_font() -> Font:
	var label := Label.new()
	(Engine.get_main_loop() as SceneTree).root.add_child(label)
	var font := label.get_theme_font("font")
	label.free()
	return font


# T26 is in test_console_title_and_manual.gd for the title screen by itself, and in
# test_app.gd for App.

func test_t27_background() -> String:
	for size in [Vector2(1280, 720), Vector2(1920, 1080), Vector2(2560, 1440)]:
		var stage := TitleStage.new(-1, size)
		await stage.frames(2)
		var problem := _background_problem(stage.title, size)
		stage.close()
		if problem != "":
			return "at %s: %s" % [size, problem]
	return ""


func _background_problem(title: TitleScreen, size: Vector2) -> String:
	# By its path: the manual has a Background too.
	var background := title.get_node_or_null("Background") as Panel
	if background == null or background.theme_type_variation != &"ScreenBackground":
		return "Background is no Panel with the variation ScreenBackground"
	if background.get_index() != 0 or title.content.get_index() != 1:
		return "Background is child %d and Content child %d" % [
				background.get_index(), title.content.get_index()]
	if background.get_global_rect() != Rect2(Vector2.ZERO, size):
		return "it is at %s" % background.get_global_rect()
	if background.mouse_filter != Control.MOUSE_FILTER_IGNORE:
		return "it catches the mouse"
	var box := background.get_theme_stylebox("panel") as StyleBoxFlat
	if box == null or not box.draw_center:
		return "it is not filled"
	if box.bg_color != ConsolePalette.BACKGROUND or box.bg_color.a != 1.0:
		return "its color is %s" % box.bg_color
	return ""


func test_t28_one_primary_button() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		var variations := {}
		for button in stage.title.find_children("*", "BaseButton", true, false):
			variations[String(button.name)] = button.theme_type_variation
		if variations != {"BeginMonitoring": &"PrimaryButton", "FieldManualButton": &"",
				"Quit": &"", "Close": &""}:
			return "the buttons are %s" % variations
		var font := _default_font()
		for wanted in BUTTONS:
			var box := stage.find(wanted).get_theme_stylebox("normal") as StyleBoxFlat
			var expected := ConsolePalette.PRIMARY if wanted == "BeginMonitoring" \
					else ConsolePalette.PANEL
			if box == null or box.bg_color != expected:
				return "%s has the wrong box" % wanted
			if not is_same(stage.find(wanted).get_theme_font("font"), font):
				return "%s is not in the default font" % wanted
		return "")


func test_t29_labels() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		var console: Font = load("res://fonts/JetBrainsMonoNL-Regular.woff2")
		var plain := _default_font()
		var labels := stage.find("Content").find_children("*", "Label", true, false)
		if labels.size() != 6:
			return "there are %d labels" % labels.size()
		for label: Label in labels:
			var data := label.name in [&"VolumeValue", &"VersionLabel"]
			if label.theme_type_variation != (&"DataLabel" if data else &""):
				return "%s has the variation '%s'" % [label.name, label.theme_type_variation]
			if not is_same(label.get_theme_font("font"), console if data else plain):
				return "%s has the wrong font" % label.name
			if label.get_theme_color("font_color") != ConsolePalette.TEXT:
				return "%s has the color %s" % [label.name, label.get_theme_color("font_color")]
		return "")


func test_t30_contrast_over_the_trace() -> String:
	return await _on_title(func(stage: TitleStage) -> String:
		var trace: Color = ScopeTrace.theme(Ids.NEUTRAL, false)["trace_color"]
		var behind := trace.blend((stage.find("Shade") as ColorRect).color)
		var labels := stage.find("Content").find_children("*", "Label", true, false)
		if labels.size() != 6:
			return "there are %d labels" % labels.size()
		var ratios := {}
		for label: Label in labels:
			ratios[String(label.name)] = snappedf(
					_contrast(label.get_theme_color("font_color"), behind), 0.01)
		print("  title screen, contrast over the shaded trace: %s" % ratios)
		for wanted in ratios:
			if ratios[wanted] < 4.5:
				return "%s has only %s to 1" % [wanted, ratios[wanted]]
		return "")


## The WCAG contrast ratio of two opaque colors.
func _contrast(one: Color, other: Color) -> float:
	var first := one.srgb_to_linear().get_luminance()
	var second := other.srgb_to_linear().get_luminance()
	return (maxf(first, second) + 0.05) / (minf(first, second) + 0.05)
