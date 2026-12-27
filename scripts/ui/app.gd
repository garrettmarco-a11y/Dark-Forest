class_name App
extends Control
## The scene the game launches into: the music and exactly one screen, which is the
## title screen or a run (hub/specs/title_screen.md R1 and R2). It changes the screen
## when the present one asks for it, and calls the music with it.

const TITLE_SCENE: PackedScene = preload("res://scenes/title_screen.tscn")
const PLAY_SCENE: PackedScene = preload("res://scenes/play.tscn")

## These three may be set before App enters the tree.
## Without one, App makes one as it is for the shipped game.
var music: MusicPlayer
## Given to every play screen as it is. Without it each makes its own.
var generator: RandomNumberGenerator
## Takes nothing, and ends the game.
var quit_action: Callable = _quit_tree

## A TitleScreen or a PlayScreen.
var current_screen: Control

## What App listens to on the present screen: pairs of a Signal and a Callable.
var _connections: Array[Array] = []
## True from a change of screen until the next press of a mouse button.
var _awaits_first_press := false


func _ready() -> void:
	get_window().min_size = Vector2i(Balance.MIN_WINDOW_WIDTH, Balance.MIN_WINDOW_HEIGHT)
	if music == null:
		music = MusicPlayer.new()
	music.name = "Music"
	# Not in _enter_tree: only here is the player ready as soon as it is added.
	add_child(music)
	_show_title()


## Drops the second half of a double click whose first half changed the screen. It would
## press whatever the new screen has in that place.
func _input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not _awaits_first_press or click == null or not click.pressed:
		return
	# The four directions of the wheel, which are between these, count as buttons in Godot.
	# Turning it is no press.
	if click.button_index > MOUSE_BUTTON_MIDDLE and click.button_index < MOUSE_BUTTON_XBUTTON1:
		return
	_awaits_first_press = false
	if click.double_click:
		get_viewport().set_input_as_handled()


func _show_title() -> void:
	var title: TitleScreen = TITLE_SCENE.instantiate()
	title.initial_volume = music.volume()
	_change_screen(title, [
		[title.begin_requested, _start_run],
		[title.quit_requested, _quit_game],
		[title.volume_changed, music.set_volume],
	])
	music.play_title()


func _start_run() -> void:
	var play: PlayScreen = PLAY_SCENE.instantiate()
	play.generator = generator
	_change_screen(play, [[play.main_menu_requested, _show_title]])
	music.play_gameplay()


## Puts this screen in the place of the present one, if there is one, and listens to it
## alone.
func _change_screen(screen: Control, connections: Array[Array]) -> void:
	for connection in _connections:
		connection[0].disconnect(connection[1])
	if current_screen != null:
		remove_child(current_screen)
		# Not free(): this runs inside a signal of one of its buttons.
		current_screen.queue_free()
		_awaits_first_press = true
	_connections = connections
	for connection in _connections:
		connection[0].connect(connection[1])
	current_screen = screen
	add_child(screen)


func _quit_game() -> void:
	quit_action.call()


func _quit_tree() -> void:
	get_tree().quit()
