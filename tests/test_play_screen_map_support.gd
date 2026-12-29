extends RefCounted
## What the tests of the galactic map on the play screen share (hub/specs/main_screen.md
## R18a, "Real input"). Holds no tests. The rules that hold for the manual too are tested by
## the tests of the manual, told to open the map.

const Helpers := preload("res://tests/helpers.gd")
const PlayTests := preload("res://tests/test_play_screen.gd")
const ManualTests := preload("res://tests/test_play_screen_manual.gd")
const PanelTests := preload("res://tests/test_turn_report_panel.gd")
const Fixture := PlayTests.Fixture

const SIZES: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]

var _play := PlayTests.new()
var _panel := PanelTests.new()
var _behind_map := ManualTests.new()
var _root: Window = (Engine.get_main_loop() as SceneTree).root


func _init() -> void:
	_behind_map.opener = "MapButton"
	_behind_map.opened = "GalacticMap"


func _frames(count := 2) -> void:
	for i in count:
		await _root.get_tree().process_frame


## Gives the body, which may wait, a counting screen with a plain signal, whose scope and
## report are stopped, in a root window of 1280x720. Sets the window's size back.
func _on_plain(body: Callable) -> String:
	return await _panel._on_plain(body)


## The body gets each situation of T34 in turn, and its name, in a root window of 1280x720.
func _in_each_situation(body: Callable, with_endings := false) -> String:
	var old_size := _root.size
	_root.size = SIZES[0]
	var problem := await _behind_map._in_each_situation(body, with_endings)
	_root.size = old_size
	return problem


func _close_button(f: Fixture) -> Button:
	return f.screen.galactic_map.get_node("%Close")


## "" if the map is open and Content hidden, or the reverse, and the manual is closed.
func _check_open(f: Fixture, open: bool) -> String:
	return _behind_map._check_open(f, open)


## Everything that T63 and T111 note, by what it is.
func _noted(f: Fixture) -> Dictionary:
	return _behind_map._noted(f)


func _compare(before: Dictionary, after: Dictionary) -> String:
	return _behind_map._compare(before, after)


## Clicks with the left button on the middle of a control.
func _click(control: Control, double := false) -> void:
	await _behind_map._click(_panel._middle(control), double)


## Sends one event of a key, and returns whether it was marked as handled. `held` is a
## property such as "ctrl_pressed", or "".
func _send(code: Key, pressed: bool, echo := false, held := "") -> bool:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	event.echo = echo
	if held != "":
		event.set(held, true)
	_root.push_input(event)
	return _root.is_input_handled()


## Presses a key and lets it go. Returns whether the press was marked as handled.
func _key(code: Key, held := "") -> bool:
	var handled := _send(code, true, false, held)
	_send(code, false, false, held)
	return handled
