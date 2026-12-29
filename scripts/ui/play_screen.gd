class_name PlayScreen
extends MainScreen
## The main screen with a running game (hub/specs/main_screen.md R1, R2, R11, R17 to R18a).
## Each press calls one method of Game and then redraws everything, also if the rules
## refused the action. Opening and closing the analyzer panel calls none. Main Menu only
## sends a signal, Field Manual only opens the manual, and Map and the key M only open the
## map, all without a redraw.
## All of these but the analyzer panel first close the turn report. After an action that
## ended the turn a new one is shown (hub/specs/turn_report.md R1 and R7), never by a
## redraw. Nothing is decided here.

## The player pressed Main Menu after an ending. Sent once for each press.
signal main_menu_requested

## May be set before the screen enters the tree. It is then used as it is. Otherwise
## the screen makes one and randomizes it once.
var generator: RandomNumberGenerator
## The same object for as long as the screen exists. Null until it enters the tree.
var game: Game

# Kept here because the buttons do not hold their views.
var _signal_view := SignalView.new()
var _analyzer_view := AnalyzerView.new()
var _action_view := ActionView.new()
var _research_view := ResearchView.new()

## True from an opening or closing of the manual or the map until the next press of a mouse button.
var _awaits_first_press := false

# Each lies over Content, which is hidden while it is open. So only one can be.
@onready var field_manual: FieldManual = %FieldManual
@onready var galactic_map: GalacticMap = %GalacticMap


func _ready() -> void:
	get_window().min_size = Vector2i(Balance.MIN_WINDOW_WIDTH, Balance.MIN_WINDOW_HEIGHT)
	if generator == null:
		generator = RandomNumberGenerator.new()
		generator.randomize()
	game = Game.new(generator)

	_signal_view.setup(self)
	_analyzer_view.setup(self, redraw,
			func(answer: StringName): _act(game.submit_analyzer_answer.bind(answer)))
	_action_view.setup(self,
			func(): _act(game.take_no_action),
			func(weapon: StringName): _act(game.use_weapon.bind(weapon)),
			func(choice: StringName): _act(game.choose_after_failure.bind(choice)),
			func(choice: StringName): _act(game.choose_anomaly.bind(choice)))
	_research_view.setup(self,
			func(upgrade: Array): _act(game.queue_research.bind(upgrade)))
	_connect_press(scramblers, _act.bind(game.upgrade_scramblers))
	_connect_press(secret_police, _act.bind(game.establish_secret_police))
	_connect_press(retrieval_team, _act.bind(game.deploy_retrieval_team))
	_connect_press(build_decoy, _act.bind(game.build_decoy))
	_connect_press(emergency_teleport, _act.bind(game.emergency_teleport))
	_connect_press(new_game_button, _act.bind(game.new_game))
	_connect_press(main_menu_button, _request_main_menu)
	_connect_press(field_manual_button, _open_manual)
	field_manual.closed.connect(_show_content.bind(field_manual_button))
	_connect_press(map_button, _open_map)
	galactic_map.closed.connect(_show_content.bind(map_button))

	_act(game.new_game)


## Drops the second half of a double click whose first half opened or closed the manual or
## the map. The Close of both lies where the Field Manual button is, so it would undo the
## first, or open the manual after the map.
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


## M does what a press on the Map button does. The open map gets the key before this and
## marks it as handled, so the press that closes it never comes here.
func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or key.keycode != KEY_M:
		return
	if key.ctrl_pressed or key.alt_pressed or key.meta_pressed:
		return
	_press(map_button, _open_map)
	if galactic_map.visible:
		get_viewport().set_input_as_handled()


## Makes the whole screen match the state. May be repeated any number of times.
func redraw() -> void:
	StatusView.show_header(self, game.state)
	StatusView.show_meters(self, game.state)
	StatusView.show_security(self, game.state)
	StatusView.show_log(self, game.state)
	StatusView.show_known_worlds(self, game.state)
	StatusView.show_game_over(self, game.state)
	scope.show_signal(game.state.current_signal, game.state.game_over)
	_signal_view.redraw(game.state)
	_analyzer_view.redraw(game.state)
	_action_view.redraw(game.state)
	_research_view.redraw(game.state)


func _open_manual() -> void:
	_open_over_content(field_manual.open)


func _open_map() -> void:
	_open_over_content(galactic_map.open.bind(game.state))


## Content goes first: nothing in it may keep the focus or be pressed behind what is opened.
func _open_over_content(open: Callable) -> void:
	turn_report.close()
	content.hide()
	open.call()
	_awaits_first_press = true


## After the manual or the map was closed. The focus goes to the button that opens it.
func _show_content(opener: Button) -> void:
	content.show()
	opener.grab_focus()
	_awaits_first_press = true


func _request_main_menu() -> void:
	turn_report.close()
	main_menu_requested.emit()


func _act(action: Callable) -> void:
	turn_report.close()
	action.call()
	redraw()
	var facts := game.turn_facts
	if facts != null:
		turn_report.show_report(TurnReportFormat.outcome(facts), TurnReportFormat.changes(facts))


func _connect_press(button: Button, on_press: Callable) -> void:
	button.pressed.connect(_press.bind(button, on_press))


func _press(button: Button, on_press: Callable) -> void:
	# The signal can also be emitted by code, on a button that is disabled or hidden. New
	# Game and Main Menu are never disabled, only hidden while a run goes on.
	if not button.disabled and button.is_visible_in_tree():
		on_press.call()
