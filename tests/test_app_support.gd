extends RefCounted
## What the tests of App and the title screen share: hub/specs/title_screen.md,
## "Setting up". Holds no tests. No player made here can be heard, and each has its
## settings file in FOLDER, which is emptied before and after.

const Helpers := preload("res://tests/helpers.gd")
const FOLDER := "user://app_test"
const SETTINGS_PATH := FOLDER + "/settings.cfg"
const SHIPPED_LIST := "res://audio/music/tracks.json"
const NO_LIST := FOLDER + "/no_such_list.json"


## Notes each call in `calls`, and then does what the original does.
class CountingPlayer extends MusicPlayer:
	var calls: Array[String] = []

	func play_title() -> void:
		calls.append("play_title")
		super()

	func play_gameplay() -> void:
		calls.append("play_gameplay")
		super()

	func set_volume(percent: int) -> void:
		calls.append("set_volume %d" % percent)
		super(percent)


## A plain Control in the tree's root, for a screen of this size.
class Stage:
	var holder := Control.new()
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var _old_min_size := root.min_size
	var _old_size := root.size

	func _init(size := Vector2(1280, 720)) -> void:
		root.min_size = Vector2i.ZERO
		holder.size = size
		root.add_child(holder)

	func close() -> void:
		holder.free()
		root.min_size = _old_min_size
		root.size = _old_size

	func frames(count: int) -> void:
		for i in count:
			await holder.get_tree().process_frame

	## Headless the window is 100x100, too small to be clicked in.
	func prepare_input() -> void:
		root.size = Vector2i(1280, 720)
		await frames(2)

	func focus() -> Control:
		return root.gui_get_focus_owner()

	## The name of the control with the focus, or "".
	func focus_name() -> String:
		return "" if focus() == null else String(focus().name)

	func key(code: Key) -> void:
		for pressed in [true, false]:
			var event := InputEventKey.new()
			event.keycode = code
			event.physical_keycode = code
			event.pressed = pressed
			root.push_input(event)

	func click(place: Vector2, double := false, button := MOUSE_BUTTON_LEFT) -> void:
		for pressed in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = button
			event.position = place
			event.global_position = place
			event.pressed = pressed
			event.double_click = double and pressed
			root.push_input(event)

	## Makes the next turn end the run, as Detected, whatever is on the screen.
	func end_run(play: PlayScreen) -> String:
		var state := play.game.state
		var target := SignalData.new()
		target.phase = &"NEUTRAL"
		target.source = &"HABITABLE_PLANET"
		target.signal_type = &"COMPLEX"
		target.confidence = &"HIGH"
		target.distance = 50
		target.is_civilization = true
		state.current_signal = target
		state.current_estimate = &"MODERATE"
		state.active_event = null
		state.detection = 100.0
		play.redraw()
		var problem := Helpers.press(play.do_nothing)
		if problem == "" and not play.game_over.is_visible_in_tree():
			return "no game-over message at detection 100"
		return problem


## App on a stage, with a silent player, a generator with seed 1 and a counted Quit.
class AppStage extends Stage:
	var app: App
	var music := CountingPlayer.new()
	var generator := RandomNumberGenerator.new()
	var quits: Array[bool] = []

	func _init(list_path := SHIPPED_LIST) -> void:
		super()
		_clear_folder()
		DirAccess.make_dir_recursive_absolute(FOLDER)
		music.track_list_path = list_path
		music.settings_path = SETTINGS_PATH
		music.output_step = func(_stream: AudioStream) -> void: pass
		generator.seed = 1
		app = load("res://scenes/app.tscn").instantiate()
		app.music = music
		app.generator = generator
		app.quit_action = func() -> void: quits.append(true)
		holder.add_child(app)

	func close() -> void:
		super()
		_clear_folder()

	## Null if another screen is shown.
	func title() -> TitleScreen:
		return app.current_screen as TitleScreen

	func play() -> PlayScreen:
		return app.current_screen as PlayScreen

	func button(wanted: String) -> Button:
		return app.current_screen.get_node("%" + wanted)

	func press(wanted: String) -> String:
		return Helpers.press(button(wanted))

	func middle_of(wanted: String) -> Vector2:
		return button(wanted).get_global_rect().get_center()

	## Presses these in turn. "end" ends the run.
	func go(steps: Array) -> String:
		for step: String in steps:
			var problem := end_run(play()) if step == "end" else press(step)
			if problem != "":
				return "%s: %s" % [step, problem]
		return ""

	## Returns "" if the play screen shows the run that new_game alone gives with seed 1.
	func check_first_run() -> String:
		if play() == null:
			return "the screen is %s" % app.current_screen
		if app.get_child_count() != 2:
			return "App has %d children" % app.get_child_count()
		var other_generator := RandomNumberGenerator.new()
		other_generator.seed = 1
		var other := Game.new(other_generator)
		other.new_game()
		if play().turn_label.text != "Turn: 1":
			return "it says '%s'" % play().turn_label.text
		if play().game.state.snapshot() != other.state.snapshot():
			return "the run is not the one New Game gives"
		return "" if generator.state == other_generator.state else "the generator has moved on"

	func _clear_folder() -> void:
		if not DirAccess.dir_exists_absolute(FOLDER):
			return
		for file_name in DirAccess.get_files_at(FOLDER):
			DirAccess.remove_absolute(FOLDER.path_join(file_name))
		DirAccess.remove_absolute(FOLDER)


## A script without its comments, and with its strings emptied.
static func code_of(path: String) -> String:
	return load("res://tests/test_sources.gd").new()._code_only(FileAccess.get_file_as_string(path))


static func matches(pattern: String, text: String) -> int:
	return RegEx.create_from_string(pattern).search_all(text).size()
