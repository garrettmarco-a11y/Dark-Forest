extends RefCounted
## Each method starting with "test_" returns "" to pass, or a message to fail.
## The numbers are those of hub/specs/console_theme.md, "How to test". T10 and T14 to
## T20 need the screens and are not here yet. Expected colors are literals copied from
## R1 and R1a, not read from ConsolePalette.

const REGULAR := "res://fonts/JetBrainsMonoNL-Regular.woff2"
const BOLD := "res://fonts/JetBrainsMonoNL-Bold.woff2"
const PALETTE_FILE := "res://scripts/ui/console_palette.gd"

const COLORS := {
	"BACKGROUND": [14, 14, 26, 1.0],
	"PANEL": [28, 28, 44, 1.0],
	"BORDER": [74, 74, 98, 1.0],
	"TEXT": [236, 236, 242, 1.0],
	"DIM_TEXT": [168, 168, 188, 1.0],
	"DISABLED_TEXT": [102, 102, 128, 1.0],
	"DISABLED_FILL": [42, 42, 56, 1.0],
	"PRIMARY": [13, 61, 110, 1.0],
	"PRIMARY_HOVER": [26, 110, 192, 1.0],
	"CALM": [76, 175, 122, 1.0],
	"AMBER": [224, 160, 48, 1.0],
	"DANGER": [208, 72, 72, 1.0],
	"SHADE": [8, 8, 18, 0.92],
	"MAP_SIGNAL": [92, 200, 232, 1.0],
	"MAP_HUNTER": [255, 92, 138, 1.0],
}
## The map's other names of palette colors, and the color each stands for. Not in COLORS,
## or T9 would look for their values a second time.
const MAP_NAMES := {
	"MAP_LINE": "BORDER",
	"MAP_RING_TEXT": "DIM_TEXT",
	"MAP_SECTOR_TEXT": "TEXT",
	"MAP_POST": "TEXT",
	"MAP_QUIET": "TEXT",
	"MAP_EMERGING": "CALM",
	"MAP_DEVELOPING": "AMBER",
	"MAP_ADVANCED": "DANGER",
	"MAP_DESTROYED": "DIM_TEXT",
	"MAP_STRUCK": "DISABLED_TEXT",
}
const BANDS := {"DETECTION_BAND_AMBER": 50, "DETECTION_BAND_RED": 75}

## Left, above, right, below.
const NO_MARGINS := [0, 0, 0, 0]
const BUTTON_MARGINS := [3, 4, 3, 4]
const BUTTON_FILLS := {
	"Button": {"normal": "PANEL", "hover": "BORDER", "pressed": "BACKGROUND",
		"disabled": "DISABLED_FILL"},
	"PrimaryButton": {"normal": "PRIMARY", "hover": "PRIMARY_HOVER", "pressed": "PRIMARY",
		"disabled": "DISABLED_FILL"},
	"DangerButton": {"normal": "PANEL", "hover": "BORDER", "pressed": "BACKGROUND",
		"disabled": "DISABLED_FILL"},
}
const LABEL_COLORS := {
	"font_color": "TEXT", "font_hover_color": "TEXT", "font_pressed_color": "TEXT",
	"font_hover_pressed_color": "TEXT", "font_focus_color": "TEXT",
	"font_disabled_color": "DISABLED_TEXT",
}

const MIN_SCENES := 5
const MIN_SCRIPTS := 20


# --- Palette and theme ---

func test_t1_palette() -> String:
	var constants: Dictionary = (load(PALETTE_FILE) as Script).get_script_constant_map()
	var problems: Array[String] = []
	for name: String in COLORS:
		if not constants.get(name) is Color:
			problems.append("%s is not a color" % name)
		else:
			_check_color(problems, name, constants[name], name)
	for name: String in MAP_NAMES:
		if not constants.get(name) is Color:
			problems.append("%s is not a color" % name)
		else:
			_check_color(problems, name, constants[name], MAP_NAMES[name])
	for name: String in BANDS:
		_check(problems, name, constants.get(name), BANDS[name])
	for name in constants:
		if not (COLORS.has(name) or MAP_NAMES.has(name) or BANDS.has(name)):
			problems.append("there is another constant, %s" % name)
	return "; ".join(problems)


func test_t2_one_theme() -> String:
	var theme: Variant = ConsoleTheme.shared()
	if not theme is Theme:
		return "shared() gives no Theme"
	var problems: Array[String] = []
	_check(problems, "the second call gives the same object",
			is_same(theme, ConsoleTheme.shared()), true)
	_check(problems, "default font size", theme.default_font_size, 14)
	_check(problems, "has a default font", theme.has_default_font(), false)
	_check(problems, "types with a font size", theme.get_font_size_type_list().size(), 0)
	return "; ".join(problems)


func test_t3_panels() -> String:
	var problems: Array[String] = []
	var frame := _frame()
	_check_box(problems, _add(frame, PanelContainer.new()), "panel", "PANEL", 1, "BORDER", 3,
			NO_MARGINS)
	_check_box(problems, _add(frame, Panel.new(), "ScreenBackground"), "panel", "BACKGROUND",
			0, "", 0, NO_MARGINS)
	_check_box(problems, _add(frame, Panel.new(), "ShadePanel"), "panel", "SHADE", 0, "", 0,
			NO_MARGINS)
	for variation in ["ScreenBackground", "ShadePanel"]:
		_check_base(problems, variation, "Panel")
	frame.free()
	return "; ".join(problems)


func test_t4_labels() -> String:
	var problems: Array[String] = []
	var plain := _default_font(Label.new())
	var regular: Font = load(REGULAR)
	var frame := _frame()
	_check_label(problems, _add(frame, Label.new()), plain, "TEXT")
	_check_label(problems, _add(frame, Label.new(), "DataLabel"), regular, "TEXT")
	_check_label(problems, _add(frame, Label.new(), "DetailLabel"), regular, "DIM_TEXT")
	_check_label(problems, _add(frame, Label.new(), "CaptionLabel"), plain, "DIM_TEXT")
	for variation in ["DataLabel", "DetailLabel", "CaptionLabel"]:
		_check_base(problems, variation, "Label")
	frame.free()
	return "; ".join(problems)


func test_t5_console_text() -> String:
	var problems: Array[String] = []
	var regular: Font = load(REGULAR)
	var bold: Font = load(BOLD)
	var frame := _frame()
	var text := _add(frame, RichTextLabel.new(), "ConsoleText")
	_check_base(problems, "ConsoleText", "RichTextLabel")
	_check_box(problems, text, "normal", "PANEL", 1, "BORDER", 3, [6, 3, 6, 3])
	_check_ring(problems, text)
	_check_color(problems, "default_color", text.get_theme_color("default_color"), "TEXT")
	_check_same(problems, "normal_font", text.get_theme_font("normal_font"), regular)
	_check_same(problems, "mono_font", text.get_theme_font("mono_font"), regular)
	_check_same(problems, "bold_font", text.get_theme_font("bold_font"), bold)
	var leaned := {"italics_font": regular, "bold_italics_font": bold}
	for item: String in leaned:
		var font := text.get_theme_font(item) as FontVariation
		if font == null:
			problems.append("%s is no FontVariation" % item)
			continue
		_check_same(problems, "%s, its base" % item, font.base_font, leaned[item])
		_check(problems, "%s, its lean" % item, font.variation_transform,
				Transform2D(Vector2(1, 0.2), Vector2(0, 1), Vector2.ZERO))
	frame.free()
	return "; ".join(problems)


func test_t6_buttons() -> String:
	var problems: Array[String] = []
	var plain := _default_font(Button.new())
	var frame := _frame()
	var sizes := {}
	for type: String in BUTTON_FILLS:
		var button := _add_button(frame, type)
		button.text = "Dimensional Collapse"
		_check_button(problems, button, plain)
		sizes[type] = button.get_minimum_size()
	for variation in ["PrimaryButton", "DangerButton"]:
		_check_base(problems, variation, "Button")
	_check(problems, "minimum size of a DangerButton", sizes["DangerButton"], sizes["Button"])
	frame.free()
	return "; ".join(problems)


func test_t7_meters_scroll_bars_and_slider() -> String:
	var problems: Array[String] = []
	var frame := _frame()
	var fills := {"": "DIM_TEXT", "CalmBar": "CALM", "AmberBar": "AMBER", "DangerBar": "DANGER"}
	for variation: String in fills:
		var bar := _add(frame, ProgressBar.new(), variation)
		_check_box(problems, bar, "background", "PANEL", 1, "BORDER", 3, [1, 1, 1, 1])
		_check_box(problems, bar, "fill", fills[variation], 1, "BORDER", 3, [1, 1, 1, 1])
		if variation != "":
			_check_base(problems, variation, "ProgressBar")
	var scroll_bars := {VScrollBar.new(): [4, 0, 4, 0], HScrollBar.new(): [0, 4, 0, 4]}
	for bar: ScrollBar in scroll_bars:
		_add(frame, bar)
		_check_box(problems, bar, "scroll", "PANEL", 0, "", 4, scroll_bars[bar])
		_check_box(problems, bar, "grabber", "DIM_TEXT", 0, "", 4, [4, 4, 4, 4])
		_check_box(problems, bar, "grabber_highlight", "TEXT", 0, "", 4, [4, 4, 4, 4])
		_check_box(problems, bar, "grabber_pressed", "TEXT", 0, "", 4, [4, 4, 4, 4])
		if bar is VScrollBar:
			_check(problems, "width of a VScrollBar", bar.get_minimum_size().x, 8.0)
		else:
			_check(problems, "height of an HScrollBar", bar.get_minimum_size().y, 8.0)
	var slider := _add(frame, HSlider.new())
	_check_box(problems, slider, "slider", "PANEL", 1, "BORDER", 4, [4, 4, 4, 4])
	_check_box(problems, slider, "grabber_area", "BORDER", 0, "", 4, [4, 4, 4, 4])
	_check_box(problems, slider, "grabber_area_highlight", "TEXT", 0, "", 4, [4, 4, 4, 4])
	frame.free()
	return "; ".join(problems)


# --- One place ---

func test_t8_search_finds_every_spelling() -> String:
	var samples := {
		'Color("#0e0e1a")': ["BACKGROUND"],
		'"#0E0E1A"': ["BACKGROUND"],
		"Color('0e0e1a')": ["BACKGROUND"],
		"[color=#0e0e1aff]": ["BACKGROUND"],
		"Color.hex(0x0e0e1aff)": ["BACKGROUND"],
		"Color(0.05490196, 0.05490196, 0.101960786, 1)": ["BACKGROUND"],
		"Color(0.055, 0.055, 0.102)": ["BACKGROUND"],
		"Color(14 / 255.0, 14/255.0, 26 / 255.0)": ["BACKGROUND"],
		"Color8(14, 14, 26)": ["BACKGROUND"],
		"Color8( 14,14,26 , 128)": ["BACKGROUND"],
		"#080812": ["SHADE"],
		"Color(0.03137255, 0.03137255, 0.07058824, 0.92)": ["SHADE"],
		"Color(0, 0, 0, 0.6)": [],
		"#0e0e1b": [],
		"Color8(8, 8, 14)": [],
		"uid://b0e0e1a": [],
		"Color(name, 0.5, 1)": [],
		"BACKGROUND": [],
		'Color("#5cc8e8")': ["MAP_SIGNAL"],
		"Color8(255, 92, 138)": ["MAP_HUNTER"],
	}
	var problems: Array[String] = []
	for sample: String in samples:
		_check(problems, sample, _palette_colors_in(sample), samples[sample])
	return "; ".join(problems)


func test_t9_palette_values_stand_in_one_file() -> String:
	var scripts := _files_in("res://scripts", ".gd")
	var scenes := _files_in("res://scenes", ".tscn")
	if scripts.size() < MIN_SCRIPTS or scenes.size() < MIN_SCENES:
		return "found only %d scripts and %d scenes" % [scripts.size(), scenes.size()]
	var problems: Array[String] = []
	if not PALETTE_FILE in scripts:
		problems.append("%s was not searched" % PALETTE_FILE)
	for path in scripts + scenes:
		var text := FileAccess.get_file_as_string(path)
		if text == "":
			problems.append("%s is empty or cannot be read" % path)
		var found := _palette_colors_in(text)
		found.sort()
		var expected: Array = COLORS.keys() if path == PALETTE_FILE else []
		expected.sort()
		_check(problems, path, found, expected)
	return "; ".join(problems)


func test_t11_no_rule_knows_the_look() -> String:
	var problems: Array[String] = []
	for folder in ["res://scripts/sim", "res://scripts/audio"]:
		var paths := _files_in(folder, ".gd")
		if paths.is_empty():
			problems.append("no scripts found in %s" % folder)
		for path in paths:
			var text := FileAccess.get_file_as_string(path)
			if text == "":
				problems.append("%s is empty or cannot be read" % path)
			for word in ["ConsolePalette", "ConsoleTheme", "DETECTION_BAND"]:
				if text.contains(word):
					problems.append("%s names %s" % [path, word])
	return "; ".join(problems)


func test_t12_contrast_of_button_labels() -> String:
	var problems: Array[String] = []
	var frame := _frame()
	for type in ["Button", "PrimaryButton"]:
		var button := _add_button(frame, type)
		var enabled := _contrast(button.get_theme_color("font_color"),
				(button.get_theme_stylebox("normal") as StyleBoxFlat).bg_color)
		var disabled := _contrast(button.get_theme_color("font_disabled_color"),
				(button.get_theme_stylebox("disabled") as StyleBoxFlat).bg_color)
		if enabled < 7.0:
			problems.append("%s enabled: %.2f is below 7" % [type, enabled])
		if disabled < 2.0 or disabled > 3.0:
			problems.append("%s disabled: %.2f is not from 2 to 3" % [type, disabled])
		if type == "Button" and enabled < 4.0 * disabled:
			problems.append("enabled %.2f is not 4 times disabled %.2f" % [enabled, disabled])
	frame.free()
	return "; ".join(problems)


func test_t13_small_theme_changes_only_the_size() -> String:
	var problems: Array[String] = []
	var plain := _default_font(Button.new())
	var frame := _frame()
	var small := VBoxContainer.new()
	small.theme = Theme.new()
	small.theme.default_font_size = 12
	frame.add_child(small)
	var button := _add_button(small, "Button")
	var danger := _add_button(small, "DangerButton")
	var data := _add(small, Label.new(), "DataLabel")
	for node: Control in [button, danger, data]:
		_check(problems, "%s, font size" % _name_of(node), node.get_theme_font_size("font_size"), 12)
	_check_button(problems, button, plain)
	_check_button(problems, danger, plain)
	_check_label(problems, data, load(REGULAR), "TEXT")
	frame.free()
	return "; ".join(problems)


# --- The search ---

## Returns the names of the palette colors written as values in the text, one for each
## time. Alpha is ignored.
func _palette_colors_in(text: String) -> Array:
	var found := []
	var hex := RegEx.create_from_string(
			"(?<![0-9A-Za-z])(?:#|0[xX])?([0-9A-Fa-f]{6})(?:[0-9A-Fa-f]{2})?(?![0-9A-Za-z])")
	for hit in hex.search_all(text):
		var value := hit.get_string(1).hex_to_int()
		_append_name(found, [value >> 16, (value >> 8) & 0xff, value & 0xff])
	var call_start := RegEx.create_from_string("\\bColor(8?)\\s*\\(")
	for hit in call_start.search_all(text):
		var arguments := _arguments_from(text, hit.get_end())
		if arguments.size() < 3:
			continue
		var channels := []
		for argument in arguments.slice(0, 3):
			var number: Variant = _number(argument)
			if number == null:
				break
			channels.append(float(number) if hit.get_string(1) == "8" else roundf(number * 255.0))
		if channels.size() == 3:
			_append_name(found, channels)
	return found


func _append_name(found: Array, channels: Array) -> void:
	for name: String in COLORS:
		var color: Array = COLORS[name]
		if channels[0] == color[0] and channels[1] == color[1] and channels[2] == color[2]:
			found.append(name)


## Splits the arguments of a call at its own commas. The text is read from just after
## the opening bracket up to the closing one.
func _arguments_from(text: String, start: int) -> PackedStringArray:
	var arguments := PackedStringArray()
	var depth := 0
	var from := start
	for i in range(start, text.length()):
		var letter := text[i]
		if letter == "(":
			depth += 1
		elif letter == ")" and depth > 0:
			depth -= 1
		elif letter == ")":
			arguments.append(text.substr(from, i - from))
			return arguments
		elif letter == "," and depth == 0:
			arguments.append(text.substr(from, i - from))
			from = i + 1
	return PackedStringArray()


## The value of a number or of plain arithmetic, or null for anything else.
func _number(text: String) -> Variant:
	var plain := RegEx.create_from_string("^(?:0[xX][0-9A-Fa-f]+|[0-9.eE+\\-*/()\\s])+$")
	if plain.search(text) == null:
		return null
	var expression := Expression.new()
	if expression.parse(text.strip_edges()) != OK:
		return null
	var value: Variant = expression.execute([], null, false)
	if expression.has_execute_failed() or not (value is int or value is float):
		return null
	return value


func _files_in(folder: String, ending: String) -> Array[String]:
	var result: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(ending):
			result.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		result.append_array(_files_in(folder.path_join(inner), ending))
	return result


# --- Reading a look ---

## A Control in the tree with the shared theme. The test frees it, and with it its nodes.
func _frame() -> Control:
	var frame := Control.new()
	frame.theme = ConsoleTheme.shared()
	(Engine.get_main_loop() as SceneTree).root.add_child(frame)
	return frame


func _add(parent: Control, node: Control, variation := "") -> Control:
	node.theme_type_variation = variation
	parent.add_child(node)
	return node


func _add_button(parent: Control, type: String) -> Button:
	return _add(parent, Button.new(), "" if type == "Button" else type)


## The font such a node has in the tree without any theme. Frees the node.
func _default_font(node: Control) -> Font:
	(Engine.get_main_loop() as SceneTree).root.add_child(node)
	var font := node.get_theme_font("font")
	node.free()
	return font


func _name_of(node: Control) -> String:
	return node.get_class() if node.theme_type_variation == &"" else str(node.theme_type_variation)


func _check(problems: Array[String], what: String, got: Variant, expected: Variant) -> void:
	if got != expected:
		problems.append("%s: %s, not %s" % [what, got, expected])


func _check_same(problems: Array[String], what: String, got: Object, expected: Object) -> void:
	if expected == null or not is_same(got, expected):
		problems.append("%s: %s, not %s" % [what, got, expected])


func _check_color(problems: Array[String], what: String, got: Color, name: String) -> void:
	var rgba: Array = COLORS[name]
	var expected := Color(rgba[0] / 255.0, rgba[1] / 255.0, rgba[2] / 255.0, rgba[3])
	for i in 4:
		if absf(got[i] - expected[i]) > 0.001:
			problems.append("%s: %s, not %s %s" % [what, got, name, expected])
			return


func _check_base(problems: Array[String], variation: String, base: String) -> void:
	_check(problems, "base of %s" % variation,
			str(ConsoleTheme.shared().get_type_variation_base(variation)), base)


## The margins are left, above, right, below. Without a border its color is not read.
func _check_box(problems: Array[String], node: Control, item: String, fill: String,
		border: int, border_color: String, radius: int, margins: Array) -> void:
	var what := "%s, %s" % [_name_of(node), item]
	var box := node.get_theme_stylebox(item) as StyleBoxFlat
	if box == null:
		problems.append("%s is no StyleBoxFlat" % what)
		return
	_check(problems, what + ", draws its fill", box.draw_center, true)
	_check_color(problems, what + ", fill", box.bg_color, fill)
	_check(problems, what + ", shadow", box.shadow_size, 0)
	_check_edges(problems, what, box, border, radius, 0.0)
	if border > 0:
		_check_color(problems, what + ", border color", box.border_color, border_color)
	for side in 4:
		_check(problems, "%s, margin of side %d" % [what, side],
				box.get_content_margin(side), float(margins[side]))


func _check_ring(problems: Array[String], node: Control) -> void:
	var what := "%s, focus" % _name_of(node)
	var ring := node.get_theme_stylebox("focus") as StyleBoxFlat
	if ring == null:
		problems.append("%s is no StyleBoxFlat" % what)
		return
	_check(problems, what + ", draws its fill", ring.draw_center, false)
	_check_color(problems, what + ", border color", ring.border_color, "TEXT")
	_check(problems, what + ", shadow", ring.shadow_size, 0)
	_check_edges(problems, what, ring, 2, 5, 2.0)


func _check_edges(problems: Array[String], what: String, box: StyleBoxFlat, border: int,
		radius: int, expand: float) -> void:
	for i in 4:
		_check(problems, "%s, border of side %d" % [what, i], box.get_border_width(i), border)
		_check(problems, "%s, radius of corner %d" % [what, i], box.get_corner_radius(i), radius)
		_check(problems, "%s, reach of side %d" % [what, i], box.get_expand_margin(i), expand)


func _check_label(problems: Array[String], label: Control, font: Font, color: String) -> void:
	_check_same(problems, "%s, font" % _name_of(label), label.get_theme_font("font"), font)
	_check_color(problems, "%s, color" % _name_of(label), label.get_theme_color("font_color"), color)


func _check_button(problems: Array[String], button: Button, font: Font) -> void:
	var type := _name_of(button)
	var danger := type == "DangerButton"
	for state: String in BUTTON_FILLS[type]:
		_check_box(problems, button, state, BUTTON_FILLS[type][state], 2 if danger else 1,
				"DANGER" if danger else "BORDER", 3, BUTTON_MARGINS)
	_check_ring(problems, button)
	for item: String in LABEL_COLORS:
		_check_color(problems, "%s, %s" % [type, item], button.get_theme_color(item),
				LABEL_COLORS[item])
	_check_same(problems, "%s, font" % type, button.get_theme_font("font"), font)


## The WCAG contrast ratio of two opaque colors.
func _contrast(one: Color, other: Color) -> float:
	var first := one.srgb_to_linear().get_luminance()
	var second := other.srgb_to_linear().get_luminance()
	return (maxf(first, second) + 0.05) / (minf(first, second) + 0.05)
