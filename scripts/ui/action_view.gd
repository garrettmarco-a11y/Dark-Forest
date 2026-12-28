class_name ActionView
extends RefCounted
## The operations panel of the main screen: the five actions, or the choices that
## replace them after a failed strike or during an anomaly (hub/specs/main_screen.md
## R5 to R7, R12). It shows what the rules return and hands a press to the caller.
## It never changes the game and works out no cost or condition.
## The caller keeps the view for as long as the screen: the buttons do not hold it.

const _FAILURE_CHOICE_NODES := {
	Ids.EMERGENCY_COLLAPSE: "EmergencyCollapse",
	Ids.WAIT_IT_OUT: "WaitItOut",
}

## As the scene gives the detail labels of the actions.
const _DETAIL_FONT_SIZE := 12

var _screen: MainScreen
var _on_failure_choice: Callable
var _on_anomaly_choice: Callable
var _weapon_buttons: Dictionary[StringName, Button] = {}


## Called once for a screen that is in the scene tree. `on_no_action` takes nothing,
## the others the id of the weapon or choice that was pressed.
func setup(screen: MainScreen, on_no_action: Callable, on_weapon: Callable,
		on_failure_choice: Callable, on_anomaly_choice: Callable) -> void:
	_screen = screen
	_on_failure_choice = on_failure_choice
	_on_anomaly_choice = on_anomaly_choice
	_weapon_buttons = {
		Ids.QUANTUM_SPY: screen.quantum_spy,
		Ids.STEALTH_PROBE: screen.stealth_probe,
		Ids.RELATIVISTIC_STRIKE: screen.relativistic_strike,
		Ids.DIMENSIONAL_COLLAPSE: screen.dimensional_collapse,
	}
	_connect_press(screen.do_nothing, on_no_action)
	for weapon in _weapon_buttons:
		_connect_press(_weapon_buttons[weapon], on_weapon.bind(weapon))


## Makes the panel match the state. May be repeated any number of times.
func redraw(state: GameState) -> void:
	_remove_choices()
	# Also while they are hidden, so that they are disabled then.
	_show_actions(state)
	if not state.game_over:
		if state.failure_choice_pending:
			_add_failure_choices(state)
		else:
			_add_anomaly_choices(state)
	var has_choices := _screen.choice_buttons.get_child_count() > 0
	_screen.choice_buttons.visible = has_choices
	_screen.action_buttons.visible = not has_choices


func _show_actions(state: GameState) -> void:
	_screen.do_nothing.disabled = Archive.no_action_refusal(state) != &""
	_screen.detail_label(_screen.do_nothing).text = "" if state.game_over else "No cost"
	for weapon in _weapon_buttons:
		var button := _weapon_buttons[weapon]
		button.disabled = not _can_press_weapon(state, weapon)
		var detail := ""
		if not state.game_over and state.current_signal != null:
			detail = _detail(WeaponMath.cost(state, weapon, state.current_signal),
					WeaponMath.effectiveness(state, weapon, state.current_signal))
		_screen.detail_label(button).text = detail


func _add_failure_choices(state: GameState) -> void:
	for choice in Ids.FAILURE_CHOICES:
		var detail := ""
		if choice == Ids.EMERGENCY_COLLAPSE and state.current_signal != null:
			detail = _detail(
					WeaponMath.cost(state, Ids.DIMENSIONAL_COLLAPSE, state.current_signal),
					WeaponMath.emergency_effectiveness(state, state.current_signal))
		_add_choice(_FAILURE_CHOICE_NODES[choice], Ids.FAILURE_CHOICE_LABELS[choice], detail,
				Strikes.failure_choice_refusal(state, choice) == &"",
				_on_failure_choice.bind(choice))


func _add_anomaly_choices(state: GameState) -> void:
	for choice: StringName in Anomalies.offered_choices(state):
		# The node has the same name as the label.
		var label := Ids.ANOMALY_CHOICE_LABELS[choice]
		_add_choice(label, label, "", Anomalies.choice_refusal(state, choice) == &"",
				_on_anomaly_choice.bind(choice))


## One choice, laid out as the scene lays out an action: the detail under the button.
func _add_choice(node_name: String, label: String, detail: String, enabled: bool,
		on_press: Callable) -> void:
	var column := VBoxContainer.new()
	column.name = node_name + "Column"
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var button := Button.new()
	button.name = node_name
	button.text = label
	button.disabled = not enabled
	_connect_press(button, on_press)
	column.add_child(button)

	var detail_label := Label.new()
	detail_label.name = node_name + "Detail"
	detail_label.theme_type_variation = &"DetailLabel"
	detail_label.add_theme_font_size_override(&"font_size", _DETAIL_FONT_SIZE)
	detail_label.text = detail
	detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(detail_label)

	_screen.choice_buttons.add_child(column)


## Out of the tree at once, so that the names are free for the new buttons, but freed
## later: a button cannot be freed inside its own `pressed` signal.
func _remove_choices() -> void:
	for column in _screen.choice_buttons.get_children():
		_screen.choice_buttons.remove_child(column)
		column.queue_free()


func _connect_press(button: Button, on_press: Callable) -> void:
	button.pressed.connect(_press.bind(button, on_press))


func _press(button: Button, on_press: Callable) -> void:
	# The signal can also be emitted by code, on a button that is disabled or hidden.
	if not button.disabled and button.is_visible_in_tree():
		on_press.call()


## A weapon that would only be ineffective can be pressed: the rules log why (R5).
static func _can_press_weapon(state: GameState, weapon: StringName) -> bool:
	if Reconnaissance.WEAPONS.has(weapon):
		return Reconnaissance.use_refusal(state, weapon) in [&"", Reconnaissance.INEFFECTIVE]
	return Strikes.strike_refusal(state, weapon) in [&"", Strikes.INEFFECTIVE]


static func _detail(cost: float, effectiveness: int) -> String:
	return "Cost: %s res\nEffectiveness: %d%%" % [NumberFormat.text(cost), effectiveness]
