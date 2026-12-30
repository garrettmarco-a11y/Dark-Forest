extends RefCounted
## What the tests of the galactic map's view share. It has no tests of its own. The entries
## are written by hand, and places are worked out here and not with MapChart.

const SCENE := "res://scenes/galactic_map.tscn"

const SMALL := Vector2(1280, 720)
const LARGE := Vector2(1920, 1080)
## The chart's radius in windows of these sizes (T21).
const RADIUS := {SMALL: 282.0, LARGE: 462.0}

const BUTTONS: Array[MouseButton] = [
	MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE, MOUSE_BUTTON_WHEEL_UP,
	MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT,
	MOUSE_BUTTON_XBUTTON1, MOUSE_BUTTON_XBUTTON2,
]


## The chart, which also notes each step of its drawings. What is drawn cannot be read back
## without a screen.
class SpyCanvas extends MapCanvas:
	## For each drawing its steps: the name, then what the step was given.
	var drawings: Array[Array] = []

	func _draw() -> void:
		drawings.append([])
		super()

	func _draw_warm_sector(warm: Dictionary, centre: Vector2, radius: float) -> void:
		drawings[-1].append(["warm", centre, radius, warm])
		super(warm, centre, radius)

	func _draw_rings(centre: Vector2, radius: float) -> void:
		drawings[-1].append(["rings", centre, radius])
		super(centre, radius)

	func _draw_sector_lines(centre: Vector2, radius: float) -> void:
		drawings[-1].append(["lines", centre, radius])
		super(centre, radius)

	func _draw_sector_names(centre: Vector2, radius: float) -> void:
		drawings[-1].append(["names", centre, radius])
		super(centre, radius)

	func _draw_distances(centre: Vector2, radius: float) -> void:
		drawings[-1].append(["distances", centre, radius])
		super(centre, radius)

	func _draw_post(centre: Vector2) -> void:
		drawings[-1].append(["post", centre])
		super(centre)

	func _draw_mark(entry: Dictionary, centre: Vector2, radius: float) -> void:
		drawings[-1].append(["mark", centre, radius, entry])
		super(entry, centre, radius)


## The map, not opened yet, over a button that fills the root window. The root has the given
## size until free_all().
class Fixture:
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var window := Control.new()
	## A button behind the map, which any mouse button presses.
	var behind := Button.new()
	var presses := 0
	## Mouse events that came to the button behind.
	var mouse_events := 0
	var map: GalacticMap
	var chart: SpyCanvas
	## For each time `closed` was sent: whether the map was visible, and whether the event
	## that closed it was marked as handled.
	var closings: Array[Dictionary] = []
	var _old_size: Vector2i

	func _init(size := SMALL) -> void:
		_old_size = root.size
		root.size = Vector2i(size)
		window.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		behind.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		behind.focus_mode = Control.FOCUS_NONE
		behind.button_mask = MOUSE_BUTTON_MASK_LEFT | MOUSE_BUTTON_MASK_RIGHT | MOUSE_BUTTON_MASK_MIDDLE
		behind.pressed.connect(func() -> void: presses += 1)
		behind.gui_input.connect(func(event: InputEvent) -> void:
			mouse_events += int(event is InputEventMouse))
		window.add_child(behind)
		map = load(SCENE).instantiate()
		map.get_node("%Chart").set_script(SpyCanvas)
		chart = map.get_node("%Chart")
		map.closed.connect(func() -> void:
			closings.append({"visible": map.visible, "handled": root.is_input_handled()}))
		window.add_child(map)
		root.add_child(window)

	func free_all() -> void:
		window.free()
		root.size = _old_size

	func find(wanted: String) -> Control:
		return map.find_child(wanted, true, false)

	func close_button() -> Button:
		return find("Close")

	## The rings in the last drawing of the chart, as [centre, radius], or
	## nothing if there was no drawing or an empty one.
	func drawn_rings() -> Array:
		for step in last_steps("rings"):
			return step.slice(1)
		return []

	## The steps with this name in the last drawing of the chart.
	func last_steps(name: String) -> Array:
		if chart.drawings.is_empty():
			return []
		return chart.drawings[-1].filter(func(step: Array) -> bool: return step[0] == name)

	func line() -> String:
		return (find("HoverLine") as Label).text

	## The place of a mark in the window, for the stretched one halfway between its ends.
	func place_of(entry: Dictionary) -> Vector2:
		var distance: float = entry["distance"] if entry["sharp"] else (entry["low"] + entry["high"]) / 2.0
		var angle := deg_to_rad(entry["bearing"])
		return chart.get_global_rect().get_center() + Vector2(sin(angle), -cos(angle)) \
				* RADIUS[Vector2(root.size)] * minf(distance, 100.0) / 100.0

	func move_to(place: Vector2) -> void:
		var event := InputEventMouseMotion.new()
		event.position = place
		event.global_position = place
		root.push_input(event)

	func click(button: MouseButton, place: Vector2) -> void:
		for pressed in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = button
			if button <= MOUSE_BUTTON_MIDDLE:
				event.button_mask = (1 << (button - 1)) if pressed else 0
			event.position = place
			event.global_position = place
			event.pressed = pressed
			root.push_input(event)

	## Presses a key and lets it go. Returns whether the press was handled. `held` is a
	## property such as "ctrl_pressed", or "".
	func key(code: Key, echo := false, held := "") -> bool:
		var handled := false
		for pressed in [true, false]:
			var event := InputEventKey.new()
			event.keycode = code
			event.physical_keycode = code
			event.pressed = pressed
			event.echo = echo and pressed
			if held != "":
				event.set(held, true)
			root.push_input(event)
			if pressed:
				handled = root.is_input_handled()
		return handled


static func frames(count := 3) -> void:
	for i in count:
		await (Engine.get_main_loop() as SceneTree).process_frame


## An entry with the twelve keys of R1, those not given with the value of its last column.
static func entry(kind: StringName, sector: StringName, given: Dictionary) -> Dictionary:
	var result := {
		"kind": kind, "bearing": 0, "sector": sector, "distance": 0, "sharp": true,
		"low": 0, "high": 0, "stage": &"", "turn": 0, "turns_left": 0, "designation": "",
		"world": {},
	}
	result.merge(given, true)
	return result


static func world(designation: String, status: StringName, turn: int, stage_name := "") -> Dictionary:
	return {
		"designation": designation, "first_turn": 4, "status": status, "status_turn": turn,
		"stage_name": stage_name,
	}


## All six kinds in the order of R2, far apart on the chart. The signal is verified or not.
static func entries(verified := false) -> Array[Dictionary]:
	var signal_entry := entry(&"SIGNAL", &"E", {"bearing": 90, "distance": 64}) if verified \
			else entry(&"SIGNAL", &"E", {"bearing": 90, "sharp": false, "low": 59, "high": 69})
	return [
		entry(&"STRUCK", &"S", {"bearing": 200, "distance": 65, "turn": 3}),
		# Beyond the rim, so it is drawn on it.
		entry(&"STRUCK", &"NW", {"bearing": 315, "distance": 104, "turn": 6}),
		entry(&"DESTROYED", &"W", {"bearing": 270, "distance": 30,
			"world": world("KW-03", &"DESTROYED", 40)}),
		entry(&"QUIET", &"S", {"bearing": 170, "distance": 53, "world": world("KW-01", &"QUIET", 4)}),
		entry(&"QUIET", &"N", {"bearing": 0, "distance": 80, "world": world("KW-05", &"QUIET", 4)}),
		entry(&"RETURNED", &"NE", {"bearing": 45, "distance": 46, "stage": &"DEVELOPING",
			"world": world("KW-02", &"RETURNED", 32, "developing")}),
		entry(&"RETURNED", &"SE", {"bearing": 130, "distance": 90, "stage": &"ADVANCED",
			"world": world("KW-04", &"RETURNED", 33, "advanced")}),
		signal_entry,
		entry(&"HUNTER", &"W", {"bearing": 280, "distance": 72.5, "turns_left": 7}),
	]


## Every text in and below a node by its name, hidden ones and empty ones too.
static func texts(top: Node) -> Array[String]:
	var result: Array[String] = []
	for node in [top] + top.find_children("*", "", true, false):
		if "text" in node and node.text != "":
			result.append(node.text)
	return result
