class_name AnalyzerView
extends RefCounted
## The frequency analyzer on the main screen: its button and its panel, which takes the
## place of the readout (hub/specs/main_screen.md R15). It shows what the rules return
## and hands an answer to the caller. It never changes the game, and does not know which
## answer is right.
## The caller keeps the view for as long as the screen: the buttons do not hold it.

var _screen: MainScreen
var _on_change: Callable
var _on_answer: Callable
var _answer_buttons: Array[Button] = []
## Whether the player has the panel open. Only a press opens it.
var _open := false

## What was on the scope at the last redraw, to notice a new signal. Both are needed: a
## new run can have the same turn number, and a Hunter stays the same object for several
## turns. Holding the object keeps a new one from passing for it.
var _turn := -1
var _signal: SignalData


## Called once for a screen that is in the scene tree. `on_change` takes nothing and is
## called when the panel was opened or closed by hand: it redraws the screen.
## `on_answer` takes the id of the answer that was pressed.
func setup(screen: MainScreen, on_change: Callable, on_answer: Callable) -> void:
	_screen = screen
	_on_change = on_change
	_on_answer = on_answer
	_connect_press(screen.open_analyzer, _set_open.bind(true))
	_connect_press(screen.close_analyzer, _set_open.bind(false))
	for id in Analyzer.ANSWER_LABELS:
		var button := screen.answer_button(id)
		_answer_buttons.append(button)
		_connect_press(button, _on_answer.bind(id))


## Makes the button and the panel match the state, and closes the panel on a new signal
## or when the rules take no answer. May be repeated any number of times.
func redraw(state: GameState) -> void:
	var view := Analyzer.view(state)
	var is_new := state.turn != _turn or state.current_signal != _signal
	_turn = state.turn
	_signal = state.current_signal
	if is_new or not view["is_open"]:
		_open = false

	_screen.open_analyzer.visible = view["is_open"]
	_screen.open_analyzer.disabled = _open or not view["is_open"]
	_screen.analyzer_panel.visible = _open
	_screen.readout.visible = not _open
	# Also while they are hidden, so that they are disabled then.
	_screen.close_analyzer.disabled = not _open
	for button in _answer_buttons:
		button.disabled = not _open
	_screen.attempts_label.text = "Attempts remaining: %d · Wrong match raises detection" \
			% view["attempts_left"]
	_screen.spectrum.set_levels(view["bands"])


func _set_open(open: bool) -> void:
	_open = open
	_on_change.call()


func _connect_press(button: Button, on_press: Callable) -> void:
	button.pressed.connect(_press.bind(button, on_press))


func _press(button: Button, on_press: Callable) -> void:
	# The signal can also be emitted by code, on a button that is disabled or hidden. Behind
	# the open manual the buttons are hidden, but not all of them are disabled.
	if not button.disabled and button.is_visible_in_tree():
		on_press.call()
