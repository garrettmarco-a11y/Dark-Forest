class_name PlayScreen
extends MainScreen
## The main screen with a running game (hub/specs/main_screen.md R1, R2, R11, R17, R18).
## Each press calls one method of Game and then redraws everything, also if the rules
## refused the action. Opening and closing the analyzer panel calls none. Main Menu only
## sends a signal and Field Manual only opens the manual, both without a redraw. Nothing
## is decided here.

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

## True from an opening or closing of the manual until the next press of a mouse button.
var _awaits_first_press := false

## Lies over Content, which is hidden while it is open.
@onready var field_manual: FieldManual = %FieldManual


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
	_connect_press(main_menu_button, main_menu_requested.emit)
	_connect_press(field_manual_button, _open_manual)
	field_manual.closed.connect(_on_manual_closed)

	_act(game.new_game)


## Drops the second half of a double click whose first half opened or closed the manual.
## The manual's Close lies where the Field Manual button is, so it would undo the first.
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


## Makes the whole screen match the state. May be repeated any number of times.
func redraw() -> void:
	StatusView.show_header(self, game.state)
	StatusView.show_meters(self, game.state)
	StatusView.show_security(self, game.state)
	StatusView.show_log(self, game.state)
	StatusView.show_game_over(self, game.state)
	scope.show_signal(game.state.current_signal, game.state.game_over)
	_signal_view.redraw(game.state)
	_analyzer_view.redraw(game.state)
	_action_view.redraw(game.state)
	_research_view.redraw(game.state)


## Content goes first: nothing in it may keep the focus or be pressed behind the manual.
func _open_manual() -> void:
	content.hide()
	_block_analyzer_buttons(true)
	field_manual.open()
	_awaits_first_press = true


func _on_manual_closed() -> void:
	_block_analyzer_buttons(false)
	content.show()
	field_manual_button.grab_focus()
	_awaits_first_press = true


## For `pressed` sent by code: AnalyzerView only asks whether these two are disabled, and
## opens or closes its panel before it tells this screen. All its other buttons end in _act.
func _block_analyzer_buttons(blocked: bool) -> void:
	open_analyzer.set_block_signals(blocked)
	close_analyzer.set_block_signals(blocked)


func _act(action: Callable) -> void:
	# The views only ask whether their buttons are disabled, not whether the manual is open.
	if not content.visible:
		return
	action.call()
	redraw()


func _connect_press(button: Button, on_press: Callable) -> void:
	button.pressed.connect(_press.bind(button, on_press))


func _press(button: Button, on_press: Callable) -> void:
	# The signal can also be emitted by code, on a button that is disabled or hidden. New
	# Game and Main Menu are never disabled, only hidden while a run goes on.
	if not button.disabled and button.is_visible_in_tree():
		on_press.call()
