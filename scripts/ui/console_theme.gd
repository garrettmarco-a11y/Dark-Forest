class_name ConsoleTheme
extends RefCounted
## The one theme of all screens, built in code (hub/specs/console_theme.md R2, R3).
## Never instantiated. What is not set here is Godot's default.

const REGULAR_FONT := "res://fonts/JetBrainsMonoNL-Regular.woff2"
const BOLD_FONT := "res://fonts/JetBrainsMonoNL-Bold.woff2"
## The lean of Godot's own italics. The console font has no italic file.
const LEAN := Transform2D(Vector2(1, 0.2), Vector2(0, 1), Vector2.ZERO)

## The only size in the theme. A size set for a type would win over the small themes
## inside the screens.
const FONT_SIZE := 14

const CORNER_RADIUS := 3
const BAR_CORNER_RADIUS := 4
const RING_CORNER_RADIUS := 5
const RING_WIDTH := 2

## Inner margins: left and right, then above and below. They include the border.
const NO_MARGIN := Vector2(0, 0)
const TEXT_MARGIN := Vector2(6, 3)
const BUTTON_MARGIN := Vector2(3, 4)
const METER_MARGIN := Vector2(1, 1)
const BAR_MARGIN := Vector2(4, 4)

static var _shared: Theme


## Always the same object. Nobody changes it.
static func shared() -> Theme:
	if _shared == null:
		_shared = _build()
	return _shared


static func _build() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = FONT_SIZE
	var regular: Font = load(REGULAR_FONT)
	var bold: Font = load(BOLD_FONT)
	var ring := _focus_ring()
	_add_panels(theme)
	_add_labels(theme, regular)
	_add_console_text(theme, regular, bold, ring)
	_add_buttons(theme, ring)
	_add_meters(theme)
	_add_scroll_bars(theme)
	_add_slider(theme)
	return theme


static func _add_panels(theme: Theme) -> void:
	theme.set_stylebox(&"panel", &"PanelContainer",
			_bordered(ConsolePalette.PANEL, CORNER_RADIUS, NO_MARGIN))
	theme.set_type_variation(&"ScreenBackground", &"Panel")
	theme.set_stylebox(&"panel", &"ScreenBackground",
			_box(ConsolePalette.BACKGROUND, 0, NO_MARGIN))
	theme.set_type_variation(&"ShadePanel", &"Panel")
	theme.set_stylebox(&"panel", &"ShadePanel", _box(ConsolePalette.SHADE, 0, NO_MARGIN))


static func _add_labels(theme: Theme, regular: Font) -> void:
	theme.set_color(&"font_color", &"Label", ConsolePalette.TEXT)
	theme.set_type_variation(&"DataLabel", &"Label")
	theme.set_font(&"font", &"DataLabel", regular)
	theme.set_color(&"font_color", &"DataLabel", ConsolePalette.TEXT)
	theme.set_type_variation(&"DetailLabel", &"Label")
	theme.set_font(&"font", &"DetailLabel", regular)
	theme.set_color(&"font_color", &"DetailLabel", ConsolePalette.DIM_TEXT)
	theme.set_type_variation(&"CaptionLabel", &"Label")
	theme.set_color(&"font_color", &"CaptionLabel", ConsolePalette.DIM_TEXT)


static func _add_console_text(theme: Theme, regular: Font, bold: Font, ring: StyleBox) -> void:
	var type := &"ConsoleText"
	theme.set_type_variation(type, &"RichTextLabel")
	theme.set_stylebox(&"normal", type,
			_bordered(ConsolePalette.PANEL, CORNER_RADIUS, TEXT_MARGIN))
	theme.set_stylebox(&"focus", type, ring)
	theme.set_color(&"default_color", type, ConsolePalette.TEXT)
	theme.set_font(&"normal_font", type, regular)
	theme.set_font(&"mono_font", type, regular)
	theme.set_font(&"bold_font", type, bold)
	theme.set_font(&"italics_font", type, _leaned(regular))
	theme.set_font(&"bold_italics_font", type, _leaned(bold))


static func _add_buttons(theme: Theme, ring: StyleBox) -> void:
	for item in [&"font_color", &"font_hover_color", &"font_pressed_color",
			&"font_hover_pressed_color", &"font_focus_color"]:
		theme.set_color(item, &"Button", ConsolePalette.TEXT)
	theme.set_color(&"font_disabled_color", &"Button", ConsolePalette.DISABLED_TEXT)
	theme.set_stylebox(&"focus", &"Button", ring)
	# The variations take the ring and the label from Button.
	theme.set_type_variation(&"PrimaryButton", &"Button")
	theme.set_type_variation(&"DangerButton", &"Button")
	_add_button_boxes(theme, &"Button", ConsolePalette.PANEL, ConsolePalette.BORDER,
			ConsolePalette.BACKGROUND, 1, ConsolePalette.BORDER)
	_add_button_boxes(theme, &"PrimaryButton", ConsolePalette.PRIMARY,
			ConsolePalette.PRIMARY_HOVER, ConsolePalette.PRIMARY, 1, ConsolePalette.BORDER)
	_add_button_boxes(theme, &"DangerButton", ConsolePalette.PANEL, ConsolePalette.BORDER,
			ConsolePalette.BACKGROUND, 2, ConsolePalette.DANGER)


static func _add_button_boxes(theme: Theme, type: StringName, normal: Color, hover: Color,
		pressed: Color, border_width: int, border_color: Color) -> void:
	var fills := {
		&"normal": normal,
		&"hover": hover,
		&"pressed": pressed,
		&"disabled": ConsolePalette.DISABLED_FILL,
	}
	for state: StringName in fills:
		theme.set_stylebox(state, type, _bordered(
				fills[state], CORNER_RADIUS, BUTTON_MARGIN, border_width, border_color))


static func _add_meters(theme: Theme) -> void:
	theme.set_stylebox(&"background", &"ProgressBar",
			_bordered(ConsolePalette.PANEL, CORNER_RADIUS, METER_MARGIN))
	var fills := {
		&"ProgressBar": ConsolePalette.DIM_TEXT,
		&"CalmBar": ConsolePalette.CALM,
		&"AmberBar": ConsolePalette.AMBER,
		&"DangerBar": ConsolePalette.DANGER,
	}
	for type: StringName in fills:
		if type != &"ProgressBar":
			theme.set_type_variation(type, &"ProgressBar")
		theme.set_stylebox(&"fill", type, _bordered(fills[type], CORNER_RADIUS, METER_MARGIN))


static func _add_scroll_bars(theme: Theme) -> void:
	# The margin across the bar gives it its width.
	var margins := {&"VScrollBar": Vector2(4, 0), &"HScrollBar": Vector2(0, 4)}
	for type: StringName in margins:
		theme.set_stylebox(&"scroll", type,
				_box(ConsolePalette.PANEL, BAR_CORNER_RADIUS, margins[type]))
		theme.set_stylebox(&"grabber", type,
				_box(ConsolePalette.DIM_TEXT, BAR_CORNER_RADIUS, BAR_MARGIN))
		for item in [&"grabber_highlight", &"grabber_pressed"]:
			theme.set_stylebox(item, type,
					_box(ConsolePalette.TEXT, BAR_CORNER_RADIUS, BAR_MARGIN))


static func _add_slider(theme: Theme) -> void:
	theme.set_stylebox(&"slider", &"HSlider",
			_bordered(ConsolePalette.PANEL, BAR_CORNER_RADIUS, BAR_MARGIN))
	theme.set_stylebox(&"grabber_area", &"HSlider",
			_box(ConsolePalette.BORDER, BAR_CORNER_RADIUS, BAR_MARGIN))
	theme.set_stylebox(&"grabber_area_highlight", &"HSlider",
			_box(ConsolePalette.TEXT, BAR_CORNER_RADIUS, BAR_MARGIN))


## Drawn over the box of a control's state. It lies outside the control's own border.
static func _focus_ring() -> StyleBoxFlat:
	var ring := StyleBoxFlat.new()
	ring.draw_center = false
	ring.border_color = ConsolePalette.TEXT
	ring.set_border_width_all(RING_WIDTH)
	ring.set_corner_radius_all(RING_CORNER_RADIUS)
	ring.set_expand_margin_all(RING_WIDTH)
	return ring


static func _leaned(font: Font) -> FontVariation:
	var leaned := FontVariation.new()
	leaned.base_font = font
	leaned.variation_transform = LEAN
	return leaned


static func _bordered(fill: Color, radius: int, margin: Vector2, width := 1,
		color := ConsolePalette.BORDER) -> StyleBoxFlat:
	var box := _box(fill, radius, margin)
	box.set_border_width_all(width)
	box.border_color = color
	return box


static func _box(fill: Color, radius: int, margin: Vector2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.set_corner_radius_all(radius)
	box.content_margin_left = margin.x
	box.content_margin_right = margin.x
	box.content_margin_top = margin.y
	box.content_margin_bottom = margin.y
	return box
