class_name PlayScreen
extends MainScreen
## The main screen with a running game (hub/specs/main_screen.md R1, R2, R11, R17).
## Each press calls one method of Game and then redraws everything, also if the rules
## refused the action. Opening and closing the analyzer panel calls none, and Main Menu only
## sends a signal, without a redraw. Nothing is decided here.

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

	_act(game.new_game)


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


func _act(action: Callable) -> void:
	action.call()
	redraw()


func _connect_press(button: Button, on_press: Callable) -> void:
	button.pressed.connect(_press.bind(button, on_press))


func _press(button: Button, on_press: Callable) -> void:
	# The signal can also be emitted by code, on a button that is disabled or hidden. New
	# Game and Main Menu are never disabled, only hidden while a run goes on.
	if not button.disabled and button.is_visible_in_tree():
		on_press.call()
