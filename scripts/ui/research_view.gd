class_name ResearchView
extends RefCounted
## The research panel of the main screen: the status row and one button for each
## upgrade (hub/specs/main_screen.md R9). It shows what the rules return and hands
## a press to the caller. It never changes the game and works out no condition.
## The caller keeps the view for as long as the screen: the buttons do not hold it.

var _screen: MainScreen
var _on_queue: Callable
var _on_buy: Callable

## Both are keyed by upgrade, [group_id, upgrade_id].
var _buttons := {}
var _states := {}  ## As they were at the last redraw.


## Makes the buttons. Called once for a screen that is in the scene tree. Each
## callable takes the upgrade that was pressed.
func setup(screen: MainScreen, on_queue: Callable, on_buy: Callable) -> void:
	_screen = screen
	_on_queue = on_queue
	_on_buy = on_buy
	for data: Dictionary in Balance.UPGRADE_TREE:
		var upgrade := [data["group"], data["id"]]
		var button := Button.new()
		button.name = "%s_%s" % upgrade
		button.disabled = true
		button.pressed.connect(_press.bind(upgrade))
		_buttons[upgrade] = button
		screen.upgrade_container(data["group"]).add_child(button)


## Makes the panel match the state. May be repeated any number of times.
func redraw(state: GameState) -> void:
	_screen.rp_label.text = "Research Points (RP): %.1f" % state.research_points
	_screen.current_label.text = _current_text(state)
	_screen.queue_label.text = _queue_text(state)

	var categories := {
		&"WEAPONS": _screen.weapons,
		&"DEFENSIVE": _screen.defensive,
		&"SPECIAL": _screen.special_projects,
	}
	var shown_categories := {}
	for data: Dictionary in Balance.UPGRADE_TREE:
		var upgrade := [data["group"], data["id"]]
		var upgrade_state := Research.upgrade_state(state, upgrade)
		var button: Button = _buttons[upgrade]
		_states[upgrade] = upgrade_state
		button.text = _label(data, upgrade_state)
		button.disabled = not _is_allowed(state, upgrade, upgrade_state)
		button.visible = upgrade_state != Research.HIDDEN
		if button.visible:
			shown_categories[data["category"]] = true
	for category in categories:
		categories[category].visible = shown_categories.has(category)


func _press(upgrade: Array) -> void:
	# The signal can also be emitted by code, on a button that is disabled.
	if _buttons[upgrade].disabled:
		return
	# A copy, so that the caller cannot change the button's own.
	match _states.get(upgrade, &""):
		Research.READY_TO_BUY:
			_on_buy.call(upgrade.duplicate())
		Research.AVAILABLE:
			_on_queue.call(upgrade.duplicate())


static func _is_allowed(state: GameState, upgrade: Array, upgrade_state: StringName) -> bool:
	match upgrade_state:
		Research.READY_TO_BUY:
			return Research.buy_refusal(state, upgrade) == &""
		Research.AVAILABLE:
			return Research.queue_refusal(state, upgrade) == &""
	return false


static func _label(data: Dictionary, upgrade_state: StringName) -> String:
	match upgrade_state:
		Research.HIDDEN:
			return ""
		Research.BOUGHT:
			return "✓ %s" % data["name"]
		Research.READY_TO_BUY:
			return "%s · %d UP" % [data["name"], data["upgrade_cost"]]
		Research.UNLOCKED_NEEDS_PREREQUISITE:
			return "%s (←%s)" % [data["name"], _name_of([data["group"], data["prerequisite"]])]
		Research.IN_RESEARCH:
			return "%s …" % data["name"]
	return "%s · %d RP" % [data["name"], data["research_cost"]]


static func _current_text(state: GameState) -> String:
	var current := Research.current_research(state)
	if current.is_empty():
		return "Idle"
	return "Researching: %s (%d/%d)" % [
			_name_of(current), Research.research_progress(state), Research.research_turns()]


static func _queue_text(state: GameState) -> String:
	var names := PackedStringArray()
	for upgrade: Array in Research.research_queue(state):
		names.append(_name_of(upgrade))
	return "Queue: %s" % ("—" if names.is_empty() else ", ".join(names))


static func _name_of(upgrade: Array) -> String:
	return Research.upgrade_data(upgrade)["name"]
