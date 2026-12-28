class_name StatusView
extends RefCounted
## Shows the state of a run in the header, the meters, the internal security panel,
## the event log, the list of known worlds and the game-over message
## (hub/specs/main_screen.md R3, R8, R10, R11, R19).
## Each function can be called alone and any number of times. None changes the state,
## and none keeps anything between calls.

const VICTORY_COLOR := Color("#88ff88")
const DEFEAT_COLOR := Color("#ff8888")


static func show_header(screen: MainScreen, state: GameState) -> void:
	screen.turn_label.text = _turn_text(state)
	screen.resources_label.text = _resources_text(state)
	screen.threats_label.text = "Latent threats: %d" % state.threats_remaining
	screen.archive_label.text = "Catalogued: %d · Confirmed strikes: %d" % [
			Archive.catalogued_count(state), state.confirmed_strikes]
	screen.field_manual_button.disabled = state.game_over


static func show_meters(screen: MainScreen, state: GameState) -> void:
	var detection := _show_meter(
			screen.detection_bar, screen.detection_value, "%d%%", state.detection)
	screen.detection_bar.theme_type_variation = _detection_band(detection)
	_show_meter(screen.universe_bar, screen.universe_value, "Stability: %d%%", state.universe_stability)
	_show_meter(screen.internal_bar, screen.internal_value, "Loyalty: %d%%", state.internal_stability)


static func show_security(screen: MainScreen, state: GameState) -> void:
	_show_security_button(screen, screen.scramblers, true,
			Balance.SCRAMBLER_COST, InternalSecurity.scrambler_refusal(state))
	_show_security_button(screen, screen.secret_police, true,
			Balance.SECRET_POLICE_COST, InternalSecurity.secret_police_refusal(state))
	_show_security_button(screen, screen.retrieval_team, true,
			Balance.RETRIEVAL_TEAM_COST, InternalSecurity.retrieval_refusal(state))
	_show_security_button(screen, screen.build_decoy,
			state.owned_upgrades.has(InternalSecurity.ADVANCED_DECOYS),
			Balance.DECOY_COST, InternalSecurity.decoy_refusal(state))
	# Not read from the refusal, which after an ending is GAME_OVER whatever else holds.
	_show_security_button(screen, screen.emergency_teleport,
			state.owned_upgrades.has(InternalSecurity.EMERGENCY_TELEPORT)
					and not state.teleport_used and state.hunter_active,
			Balance.EMERGENCY_TELEPORT_COST, InternalSecurity.teleport_refusal(state))

	screen.scrambler_status.text = "Signal Scrambler Level: %d / %d" % [
			state.scrambler_level, Balance.MAX_SCRAMBLER_LEVEL]
	screen.police_status.text = "Secret Police: %s" % (
			"Active" if state.secret_police_active else "Inactive")
	screen.retrieval_status.text = "Retrieval Teams: %d" % state.retrieval_teams
	screen.decoy_status.text = "Decoys Available: %d" % state.decoys


## Scrolls to the end only if the text has changed, wherever the player had scrolled.
static func show_log(screen: MainScreen, state: GameState) -> void:
	var lines := PackedStringArray()
	for entry: Dictionary in state.log_entries:
		lines.append("Turn %d: %s" % [entry["turn"], entry["message"]])
	var text := "\n".join(lines)
	var log_text := screen.log_text
	if log_text.text == text:
		return
	log_text.text = text
	log_text.scroll_to_line(maxi(log_text.get_line_count() - 1, 0))
	# Keeps it at the end if the layout, still to come, changes the size of the log.
	# It ends by itself when the player scrolls up.
	log_text.scroll_following = true


## Two lines for each world. Scrolls to the end only if a world was added, which is seen
## from the text still shown, and otherwise leaves the position alone.
static func show_known_worlds(screen: MainScreen, state: GameState) -> void:
	var lines := PackedStringArray()
	for entry: Dictionary in KnownWorlds.panel_entries(state):
		lines.append("%s · logged turn %d" % [entry["designation"], entry["first_turn"]])
		lines.append("  " + _world_status_text(entry))
	var text := "No known worlds." if lines.is_empty() else "\n".join(lines)
	var list := screen.known_worlds_text
	if list.text == text:
		return
	var added := text.count("\n") > list.text.count("\n")
	# With following on, a new text would jump to the end.
	list.scroll_following = false
	list.text = text
	if added:
		list.scroll_to_line(maxi(list.get_line_count() - 1, 0))
		list.scroll_following = true


## Also keeps the keyboard out of Content while the message is shown. The shade keeps
## out only the mouse.
static func show_game_over(screen: MainScreen, state: GameState) -> void:
	screen.game_over.visible = state.game_over
	screen.content.focus_behavior_recursive = (
			Control.FOCUS_BEHAVIOR_DISABLED if state.game_over
			else Control.FOCUS_BEHAVIOR_INHERITED)
	screen.game_over_title.text = state.ending_title
	screen.game_over_title.add_theme_color_override(&"font_color",
			VICTORY_COLOR if state.ending_victory else DEFEAT_COLOR)
	screen.game_over_text.text = state.ending_body
	screen.summary_turn.text = _turn_text(state)
	screen.summary_detection.text = "Detection Level: %d%%" % _shown_percent(state.detection)
	screen.summary_internal.text = "Internal Stability: %d%%" % _shown_percent(state.internal_stability)
	screen.summary_resources.text = _resources_text(state)


static func _world_status_text(entry: Dictionary) -> String:
	match entry["status"]:
		Ids.RETURNED:
			return "Returned turn %d, %s" % [entry["status_turn"], entry["stage_name"]]
		Ids.DESTROYED:
			return "Destroyed turn %d" % entry["status_turn"]
		_:
			return "Quiet since turn %d" % entry["status_turn"]


static func _turn_text(state: GameState) -> String:
	return "Turn: %d" % state.turn


static func _resources_text(state: GameState) -> String:
	return "Resources: %.1f" % state.resources


## Drops the fraction, so that 100% is shown only at 100, and holds it at 0 to 100.
static func _shown_percent(value: float) -> int:
	return clampi(floori(value), 0, 100)


## Returns the number that is shown.
static func _show_meter(bar: ProgressBar, label: Label, form: String, value: float) -> int:
	var shown := _shown_percent(value)
	bar.value = shown
	label.text = form % shown
	return shown


## The look of the detection meter for the number it shows (R3). For the eye only.
static func _detection_band(shown: int) -> StringName:
	if shown >= ConsolePalette.DETECTION_BAND_RED:
		return &"DangerBar"
	if shown >= ConsolePalette.DETECTION_BAND_AMBER:
		return &"AmberBar"
	return &"CalmBar"


static func _show_security_button(screen: MainScreen, button: Button, shown: bool,
		cost: int, refusal: StringName) -> void:
	var detail := screen.detail_label(button)
	button.visible = shown
	button.disabled = refusal != &""
	detail.visible = shown
	detail.text = "%d resources" % cost
