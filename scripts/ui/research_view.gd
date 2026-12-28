class_name ResearchView
extends RefCounted
## The research panel of the main screen: the status row and one button for each
## upgrade (hub/specs/main_screen.md R9). It shows what the rules return and hands
## a press to the caller. It never changes the game and works out no condition.
## The caller keeps the view for as long as the screen: the buttons do not hold it.

## The height of a label of two lines. It holds with one line too, so that no button, and
## with it the scope, changes its size with the state of an upgrade.
const BUTTON_HEIGHT := 42

var _screen: MainScreen
var _on_queue: Callable
var _buttons := {}  ## Keyed by upgrade, [group_id, upgrade_id].


## Makes the buttons. Called once for a screen that is in the scene tree. The
## callable takes the upgrade that was pressed.
func setup(screen: MainScreen, on_queue: Callable) -> void:
	_screen = screen
	_on_queue = on_queue
	for data: Dictionary in Balance.UPGRADE_TREE:
		var upgrade := [data["group"], data["id"]]
		var button := Button.new()
		button.name = "%s_%s" % upgrade
		button.disabled = true
		button.custom_minimum_size.y = BUTTON_HEIGHT
		button.pressed.connect(_press.bind(upgrade))
		_buttons[upgrade] = button
		screen.upgrade_container(data["group"]).add_child(button)


## Makes the panel match the state. May be repeated any number of times.
func redraw(state: GameState) -> void:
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
		button.text = _label(Research.upgrade_values(state, upgrade), upgrade_state)
		# Not refused means AVAILABLE, and that the game is not over.
		button.disabled = Research.queue_refusal(state, upgrade) != &""
		button.visible = upgrade_state != Research.HIDDEN
		if button.visible:
			shown_categories[data["category"]] = true
	for category in categories:
		categories[category].visible = shown_categories.has(category)


func _press(upgrade: Array) -> void:
	# The signal can also be emitted by code, on a button that is disabled or hidden.
	var button: Button = _buttons[upgrade]
	if button.disabled or not button.is_visible_in_tree():
		return
	# A copy, so that the caller cannot change the button's own.
	_on_queue.call(upgrade.duplicate())


## The name and price, and under them the state if there is something to say.
static func _label(values: Dictionary, upgrade_state: StringName) -> String:
	if upgrade_state == Research.HIDDEN:
		return ""
	var first_line := "%s · %d res" % [values["name"], values["price"]]
	var state_text := _state_text(values, upgrade_state)
	return first_line if state_text.is_empty() else first_line + "\n" + state_text


## Empty for an upgrade that can be queued or is only too dear.
static func _state_text(values: Dictionary, upgrade_state: StringName) -> String:
	match upgrade_state:
		Research.OWNED:
			return "Owned"
		Research.IN_PROGRESS:
			var turns: int = values["turns_left"]
			return "In progress: %d %s left" % [turns, "turn" if turns == 1 else "turns"]
		Research.QUEUED:
			return "Queued"
		Research.NEEDS_PREREQUISITE:
			return "Needs %s" % values["prerequisite_name"]
	return ""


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
