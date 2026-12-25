class_name StatusView
extends RefCounted
## Shows the state of a run in the header, the meters, the internal security panel,
## the event log and the game-over message (hub/specs/main_screen.md R3, R8, R10, R11).
## Each function can be called alone and any number of times. None changes the state,
## and none keeps anything between calls.

const VICTORY_COLOR := Color("#88ff88")
const DEFEAT_COLOR := Color("#ff8888")


static func show_header(screen: MainScreen, state: GameState) -> void:
	screen.turn_label.text = "Turn: %d" % state.turn
	screen.resources_label.text = "Resources: %.1f" % state.resources
	screen.research_points_label.text = "Research Points (RP): %.1f" % state.research_points
	screen.upgrade_points_label.text = "Upgrade Points: %.1f" % state.upgrade_points
	screen.threats_label.text = "Latent threats: %d" % state.threats_remaining
	screen.archive_label.text = "Catalogued: %d · Confirmed strikes: %d" % [
			Archive.catalogued_count(state), state.confirmed_strikes]


static func show_meters(screen: MainScreen, state: GameState) -> void:
	# Detection drops its fraction, so that 100% is shown only at 100.
	_show_meter(screen.detection_bar, screen.detection_value, "%d%%", floori(state.detection))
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
			state.bought_upgrades.has(InternalSecurity.ADVANCED_DECOYS),
			Balance.DECOY_COST, InternalSecurity.decoy_refusal(state))
	# Not read from the refusal, which after an ending is GAME_OVER whatever else holds.
	_show_security_button(screen, screen.emergency_teleport,
			state.bought_upgrades.has(InternalSecurity.EMERGENCY_TELEPORT)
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


static func show_game_over(screen: MainScreen, state: GameState) -> void:
	screen.game_over.visible = state.game_over
	screen.game_over_title.text = state.ending_title
	screen.game_over_title.add_theme_color_override(&"font_color",
			VICTORY_COLOR if state.ending_victory else DEFEAT_COLOR)
	screen.game_over_text.text = state.ending_body


static func _show_meter(bar: ProgressBar, label: Label, form: String, value: int) -> void:
	var shown := clampi(value, 0, 100)
	bar.value = shown
	label.text = form % shown


static func _show_security_button(screen: MainScreen, button: Button, shown: bool,
		cost: int, refusal: StringName) -> void:
	var detail := screen.detail_label(button)
	button.visible = shown
	button.disabled = refusal != &""
	detail.visible = shown
	detail.text = "%d resources" % cost
