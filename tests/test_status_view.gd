extends RefCounted
## Each method starting with "test_" returns "" to pass, or a message to fail.
## Texts, costs and colours are literals copied from hub/specs/. The state is set
## directly: no test starts a turn or needs a generator.

const Helpers := preload("res://tests/helpers.gd")
const SCENE := "res://scenes/main_screen.tscn"
const SOURCE := "res://scripts/ui/status_view.gd"

const DECOYS_UPGRADE := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT_UPGRADE := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

const SECURITY_BUTTONS := ["Scramblers", "SecretPolice", "RetrievalTeam", "BuildDecoy", "EmergencyTeleport"]

## turn_and_endings.md R6: title, text, last log line, victory.
const ENDINGS := {
	&"MISSION_COMPLETE": ["Mission Complete",
		"All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now.",
		"VICTORY! All imminent threats neutralized.", true],
	&"DETECTED": ["Detected",
		"A superior civilization has fixed your coordinates. There is no second chance in the dark.",
		"DISASTER! A powerful civilization has detected you!", false],
	&"UNIVERSE_COLLAPSE": ["Universe Collapse",
		"Too many dimensional wounds. Reality unraveled — everyone loses.",
		"UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone.", false],
	&"FIRST_CONTACT": ["First Contact",
		"The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion.",
		"FIRST CONTACT! The probe responds with a message of peace.", true],
	&"NEW_PATH": ["A New Path",
		"The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here.",
		"A NEW PATH... Your teams retrieve the data core.", true],
}


## Puts the screen in the tree inside a 1280x720 Control, runs the check with it and
## a state on turn 1, and frees both.
func _with_screen(check: Callable) -> String:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	var screen: MainScreen = load(SCENE).instantiate()
	frame.add_child(screen)
	_tree().root.add_child(frame)
	await _frames()
	var result: String = await check.call(screen, _turn_1())
	frame.free()
	return result


func _tree() -> SceneTree:
	return Engine.get_main_loop()


func _frames() -> void:
	await _tree().process_frame
	await _tree().process_frame


func _turn_1() -> GameState:
	var state := GameState.new()
	state.turn = 1
	state.resources = 857.0
	return state


func _show_all(screen: MainScreen, state: GameState) -> void:
	StatusView.show_header(screen, state)
	StatusView.show_meters(screen, state)
	StatusView.show_security(screen, state)
	StatusView.show_log(screen, state)
	StatusView.show_known_worlds(screen, state)
	StatusView.show_game_over(screen, state)


func _hunter(state: GameState) -> void:
	state.hunter_active = true
	state.hunter_signal = SignalData.new()
	state.hunter_signal.is_hunter = true
	state.hunter_turns_remaining = 10


## One known world, which has returned.
func _add_world(state: GameState) -> void:
	var world := KnownWorld.new()
	world.number = 1
	world.first_turn = 6
	world.last_seen_turn = 8
	state.known_worlds.append(world)


## Compares the texts of nodes, by unique name or a path below one.
func _check_texts(screen: MainScreen, expected: Dictionary) -> String:
	for path in expected:
		var text: String = screen.get_node("%" + path).text
		if text != expected[path]:
			return "%s is '%s', expected '%s'" % [path, text, expected[path]]
	return ""


func _check_bars(screen: MainScreen, expected: Array) -> String:
	var values := [screen.detection_bar.value, screen.universe_bar.value, screen.internal_bar.value]
	return "" if values == expected else "bars at %s, expected %s" % [values, expected]


## The shown security buttons. Each detail label must be shown just like its button, and
## the decoys like theirs.
func _check_shown(screen: MainScreen, expected: Array) -> String:
	var shown := []
	for name in SECURITY_BUTTONS:
		var button: Button = screen.get_node("%" + name)
		if button.is_visible_in_tree():
			shown.append(name)
		if screen.get_node("%" + name + "Detail").is_visible_in_tree() != button.is_visible_in_tree():
			return "%sDetail is not shown and hidden with its button" % name
	for node: Control in [screen.decoy_row, screen.decoy_status]:
		if node.is_visible_in_tree() != screen.build_decoy.is_visible_in_tree():
			return "%s is not shown and hidden with BuildDecoy" % node.name
	if screen.decoy_row.visible != screen.build_decoy.visible:
		return "an empty DecoyRow is left in the grid"
	return "" if shown == expected else "shown: %s, expected %s" % [shown, expected]


func _check_enabled(screen: MainScreen, expected: Array) -> String:
	var enabled := SECURITY_BUTTONS.filter(func(name): return not screen.get_node("%" + name).disabled)
	return "" if enabled == expected else "enabled: %s, expected %s" % [enabled, expected]


func _all_nodes(from: Node) -> Array[Node]:
	var nodes: Array[Node] = [from]
	for child in from.get_children():
		nodes.append_array(_all_nodes(child))
	return nodes


## What the player sees of every node: text, visibility, enabled state, bar value.
func _picture(screen: MainScreen) -> Dictionary:
	var result := {}
	for node in _all_nodes(screen):
		if node is CanvasItem:
			result[screen.get_path_to(node)] = [
				node.visible, node.get("text"), node.get("disabled"),
				node.value if node is ProgressBar else null,
			]
	return result


func _at_end(area: RichTextLabel) -> bool:
	var bar := area.get_v_scroll_bar()
	return bar.value + bar.page >= bar.max_value


func _first_problem(problems: Array) -> String:
	for problem: String in problems:
		if problem != "":
			return problem
	return ""


# --- Header and meters ---

func test_t4_header_and_meters_on_turn_1() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		# Spoil the texts and bars of the scene, so that each has to be set here.
		for label: Label in [screen.turn_label, screen.resources_label,
				screen.threats_label, screen.archive_label,
				screen.detection_value, screen.universe_value, screen.internal_value]:
			label.text = "?"
		for bar: ProgressBar in [screen.detection_bar, screen.universe_bar, screen.internal_bar]:
			bar.value = 7
		StatusView.show_header(screen, state)
		StatusView.show_meters(screen, state)
		return _first_problem([
			_check_texts(screen, {
				"TurnLabel": "Turn: 1",
				"ResourcesLabel": "Resources: 857 (+7)",
				"ThreatsLabel": "Latent threats: 10",
				"ArchiveLabel": "Catalogued: 0 · Confirmed strikes: 0",
				"DetectionMeter/ValueLabel": "0%",
				"UniverseMeter/ValueLabel": "100%",
				"InternalMeter/ValueLabel": "80%",
			}),
			_check_bars(screen, [0.0, 100.0, 80.0]),
		]))


func test_t5_header_and_meters_later() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		state.turn = 37
		state.resources = 123.44
		state.threats_remaining = 11
		state.detection = 99.95
		state.universe_stability = -3
		state.internal_stability = 41
		state.archive = {["a"]: true, ["b"]: true, ["c"]: true}
		state.confirmed_strikes = 2
		StatusView.show_header(screen, state)
		StatusView.show_meters(screen, state)
		return _first_problem([
			_check_texts(screen, {
				"TurnLabel": "Turn: 37",
				"ResourcesLabel": "Resources: 123.4 (+7)",
				"ThreatsLabel": "Latent threats: 11",
				"ArchiveLabel": "Catalogued: 3 · Confirmed strikes: 2",
				"DetectionMeter/ValueLabel": "99%",
				"UniverseMeter/ValueLabel": "0%",
				"InternalMeter/ValueLabel": "41%",
			}),
			_check_bars(screen, [99.0, 0.0, 41.0]),
		]))


## main_screen.md R18: off after an ending, but still shown.
func test_field_manual_button_is_off_after_an_ending() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		var button := screen.field_manual_button
		for ended in [false, true, false]:
			if ended:
				Endings.finish(state, &"DETECTED")
			else:
				state.reset()
			StatusView.show_header(screen, state)
			if button.disabled != ended or not button.is_visible_in_tree():
				return "ended: %s, but disabled: %s, shown: %s" % [
						ended, button.disabled, button.is_visible_in_tree()]
		return "")


func test_meters_are_held_at_0_to_100() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		var texts := ["DetectionMeter/ValueLabel", "UniverseMeter/ValueLabel", "InternalMeter/ValueLabel"]
		for case in [[100, "100%"], [140, "100%"], [-5, "0%"]]:
			state.detection = case[0]
			state.universe_stability = case[0]
			state.internal_stability = case[0]
			StatusView.show_meters(screen, state)
			var held := clampf(case[0], 0.0, 100.0)
			var problem := _first_problem([
				_check_texts(screen, {
					texts[0]: case[1], texts[1]: case[1], texts[2]: case[1],
				}),
				_check_bars(screen, [held, held, held]),
			])
			if problem != "":
				return "at %d: %s" % [case[0], problem]
		return "")


# --- Internal security ---

func test_t23_security_buttons_shown() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		var first_three := ["Scramblers", "SecretPolice", "RetrievalTeam"]
		for name in SECURITY_BUTTONS:
			screen.get_node("%" + name + "Detail").text = "?"
		screen.decoy_status.text = "?"
		StatusView.show_security(screen, state)
		var problems := [
			_check_shown(screen, first_three),
			_check_texts(screen, {
				"Scramblers": "Upgrade Scramblers", "ScramblersDetail": "75 res · level 0 / 3",
				"SecretPolice": "Secret Police", "SecretPoliceDetail": "150 res · inactive",
				"RetrievalTeam": "Retrieval Team", "RetrievalTeamDetail": "50 res · 1 team",
				"BuildDecoy": "Build Decoy", "BuildDecoyDetail": "100 res",
				"EmergencyTeleport": "Emergency Teleport", "EmergencyTeleportDetail": "250 res",
				"DecoyStatus": "Decoys: 0",
			}),
		]
		state.owned_upgrades[DECOYS_UPGRADE] = true
		StatusView.show_security(screen, state)
		problems.append(_check_shown(screen, first_three + ["BuildDecoy"]))
		state.owned_upgrades[TELEPORT_UPGRADE] = true
		StatusView.show_security(screen, state)
		problems.append(_check_shown(screen, first_three + ["BuildDecoy"]))
		_hunter(state)
		StatusView.show_security(screen, state)
		problems.append(_check_shown(screen, SECURITY_BUTTONS))
		problems.append(_check_enabled(screen, SECURITY_BUTTONS))
		state.teleport_used = true
		StatusView.show_security(screen, state)
		problems.append(_check_shown(screen, first_three + ["BuildDecoy"]))
		# A Hunter alone does not show the teleport.
		state.teleport_used = false
		state.owned_upgrades.erase(TELEPORT_UPGRADE)
		StatusView.show_security(screen, state)
		problems.append(_check_shown(screen, first_three + ["BuildDecoy"]))
		return _first_problem(problems))


## What the player has stands beside the button that adds to it.
func test_t107_details_say_what_the_player_has() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		for ended: bool in [false, true]:
			state.reset()
			state.turn = 1
			if ended:
				Endings.finish(state, &"DETECTED")
			var problem := await _check_t107(screen, state)
			if problem != "":
				return "after an ending: %s: %s" % [ended, problem]
		return "")


func _check_t107(screen: MainScreen, state: GameState) -> String:
	for teams: Array in [[0, "50 res · 0 teams"], [1, "50 res · 1 team"], [2, "50 res · 2 teams"]]:
		state.retrieval_teams = teams[0]
		StatusView.show_security(screen, state)
		if screen.get_node("%RetrievalTeamDetail").text != teams[1]:
			return "with %d teams it says '%s'" % [teams[0], screen.get_node("%RetrievalTeamDetail").text]
	for level in 4:
		state.scrambler_level = level
		StatusView.show_security(screen, state)
		var problem := _check_texts(screen, {"ScramblersDetail": "75 res · level %d / 3" % level})
		if problem != "":
			return problem
	for police: Array in [[false, "150 res · inactive"], [true, "150 res · active"]]:
		state.secret_police_active = police[0]
		StatusView.show_security(screen, state)
		var problem := _check_texts(screen, {"SecretPoliceDetail": police[1]})
		if problem != "":
			return problem
	if screen.detail_label(screen.build_decoy).is_visible_in_tree() or screen.decoy_status.is_visible_in_tree():
		return "the decoys are shown before the upgrade is owned"

	# The teleport without BuildDecoy: no empty cell may move it to the other column.
	state.owned_upgrades[TELEPORT_UPGRADE] = true
	_hunter(state)
	for decoys: int in [-1, 0, 3]:
		if decoys >= 0:
			state.owned_upgrades[DECOYS_UPGRADE] = true
			state.decoys = decoys
		StatusView.show_security(screen, state)
		await _frames()
		var teleport := screen.emergency_teleport.get_global_rect()
		if not screen.emergency_teleport.is_visible_in_tree() \
				or teleport.position.x != screen.scramblers.get_global_rect().position.x:
			return "with %d decoys the teleport is at %s" % [decoys, teleport]
		if decoys < 0:
			continue
		var problem := _check_texts(screen,
				{"BuildDecoyDetail": "100 res", "DecoyStatus": "Decoys: %d" % decoys})
		if problem != "":
			return problem
		var cost: Rect2 = screen.detail_label(screen.build_decoy).get_global_rect()
		var status := screen.decoy_status.get_global_rect()
		if not screen.detail_label(screen.build_decoy).is_visible_in_tree() or not screen.decoy_status.is_visible_in_tree() \
				or status.position.x < cost.end.x or status.position.y != cost.position.y \
				or screen.decoy_status.get_line_count() != 1:
			return "the decoys at %s are not to the right of the cost at %s" % [status, cost]
	return ""


func test_t24_security_buttons_enabled_by_resources() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
		_hunter(state)
		var costs := {
			"Scramblers": 75, "SecretPolice": 150, "RetrievalTeam": 50,
			"BuildDecoy": 100, "EmergencyTeleport": 250,
		}
		for resources in [49, 50, 74, 75, 99, 100, 149, 150, 249, 250]:
			state.resources = resources
			StatusView.show_security(screen, state)
			var problem := _check_enabled(screen,
					SECURITY_BUTTONS.filter(func(name): return resources >= costs[name]))
			if problem != "":
				return "with %d resources: %s" % [resources, problem]
		state.scrambler_level = 3
		StatusView.show_security(screen, state)
		return _check_enabled(screen, SECURITY_BUTTONS.slice(1)))


## Each case: the button, the reason its query must give, and what brings it about.
func test_enabled_matches_the_query_for_each_reason() -> String:
	return await _with_screen(func(screen: MainScreen, _unused: GameState) -> String:
		var queries := {
			"Scramblers": InternalSecurity.scrambler_refusal,
			"SecretPolice": InternalSecurity.secret_police_refusal,
			"RetrievalTeam": InternalSecurity.retrieval_refusal,
			"BuildDecoy": InternalSecurity.decoy_refusal,
			"EmergencyTeleport": InternalSecurity.teleport_refusal,
		}
		var cases := [
			["Scramblers", &"MAXIMUM_LEVEL", func(s: GameState): s.scrambler_level = 3],
			["SecretPolice", &"ALREADY_ACTIVE", func(s: GameState): s.secret_police_active = true],
			["BuildDecoy", &"NOT_OWNED", func(s: GameState): s.owned_upgrades.erase(DECOYS_UPGRADE)],
			["EmergencyTeleport", &"NOT_OWNED", func(s: GameState): s.owned_upgrades.erase(TELEPORT_UPGRADE)],
			["EmergencyTeleport", &"ALREADY_USED", func(s: GameState): s.teleport_used = true],
			["EmergencyTeleport", &"NO_HUNTER", func(s: GameState): s.hunter_active = false],
		]
		for name in SECURITY_BUTTONS:
			cases.append([name, &"", func(_s: GameState): pass])
			cases.append([name, &"NOT_ENOUGH_RESOURCES", func(s: GameState): s.resources = 0.0])
			cases.append([name, &"GAME_OVER", func(s: GameState): Endings.finish(s, &"DETECTED")])
		for case in cases:
			var state := _turn_1()
			state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
			_hunter(state)
			case[2].call(state)
			var reason: StringName = queries[case[0]].call(state)
			if reason != case[1]:
				return "the query of %s gives '%s', expected '%s'" % [case[0], reason, case[1]]
			# Start from the wrong state, so that it must be set.
			screen.get_node("%" + case[0]).disabled = case[1] == &""
			StatusView.show_security(screen, state)
			for name in SECURITY_BUTTONS:
				if screen.get_node("%" + name).disabled != (queries[name].call(state) != &""):
					return "%s does not match its query in case %s %s" % [name, case[0], case[1]]
		return "")


func test_security_works_while_a_choice_is_waiting() -> String:
	return await _with_screen(func(screen: MainScreen, _unused: GameState) -> String:
		var first_three := ["Scramblers", "SecretPolice", "RetrievalTeam"]
		var failed_strike := _turn_1()
		failed_strike.current_signal = SignalData.new()
		failed_strike.failure_choice_pending = true
		failed_strike.failed_weapon = &"RELATIVISTIC_STRIKE"
		var anomaly := _turn_1()
		anomaly.current_signal = SignalData.new()
		anomaly.current_signal.is_event = true
		anomaly.current_signal.anomaly_type = &"TOMB_WORLD"
		anomaly.active_event = anomaly.current_signal
		for state: GameState in [failed_strike, anomaly]:
			StatusView.show_security(screen, state)
			var problems := [_check_shown(screen, first_three), _check_enabled(screen, first_three)]
			for name in first_three:
				problems.append(Helpers.press(screen.get_node("%" + name)))
			var problem := _first_problem(problems)
			if problem != "":
				return "%s: %s" % ["failed strike" if state == failed_strike else "anomaly", problem]
		return "")


func test_teleport_stays_shown_after_an_ending_with_a_hunter() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
		_hunter(state)
		Endings.finish(state, &"DETECTED")
		StatusView.show_security(screen, state)
		return _first_problem([_check_shown(screen, SECURITY_BUTTONS), _check_enabled(screen, [])]))


# --- Log ---

func test_t31_log() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		var expected := PackedStringArray()
		for i in 60:
			state.turn = i + 1
			var message := "Entry %d" % i if i != 30 else "[b]bold[/b] and [lb]"
			state.add_log(message)
			expected.append_array(["Turn %d" % (i + 1), message])
		if expected.size() != 120:
			return "%d lines are expected, not 120" % expected.size()
		var log_text := screen.log_text
		var bar := log_text.get_v_scroll_bar()
		StatusView.show_log(screen, state)
		await _frames()
		if log_text.get_parsed_text() != "\n".join(expected):
			return "the log shows '%s'" % log_text.get_parsed_text()
		if bar.max_value <= bar.page:
			return "60 entries do not fill the log, so scrolling is not tested"
		if not _at_end(log_text):
			return "not at its end after the first redraw"

		bar.value = 0
		await _frames()
		StatusView.show_log(screen, state)
		await _frames()
		if bar.value != 0:
			return "a redraw without new entries moved the log to %s" % bar.value

		state.add_log("One more")
		StatusView.show_log(screen, state)
		await _frames()
		# The 121st line, with no second heading.
		expected.append("One more")
		if log_text.get_parsed_text() != "\n".join(expected):
			return "after a new entry the log shows '%s'" % log_text.get_parsed_text()
		if not _at_end(log_text):
			return "not at its end after a new entry"
		return "")


## Long entries wrap, and the first ones that do not fit bring the scroll bar, which
## makes the lines narrower.
func test_log_stays_at_its_end_as_wrapped_entries_come() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		var bar := screen.log_text.get_v_scroll_bar()
		for i in 40:
			state.add_log("A long entry that needs several lines in the narrow log. ".repeat(1 + i % 4))
			StatusView.show_log(screen, state)
			await _frames()
			if not _at_end(screen.log_text):
				return "not at its end after entry %d" % (i + 1)
			# As a player who reads back in the log before each action.
			bar.value = bar.max_value * (i % 3) / 4.0
			await _tree().process_frame
		return "" if bar.max_value > bar.page else "the entries do not fill the log")


## The layout may change the size of the log after the call: when the screen is new, or
## when the buttons that appear in the same redraw make the panels below it higher.
func test_log_is_at_its_end_when_the_layout_follows() -> String:
	var frame := Control.new()
	frame.size = Vector2(1280, 720)
	var screen: MainScreen = load(SCENE).instantiate()
	frame.add_child(screen)
	_tree().root.add_child(frame)
	var state := _turn_1()
	for i in 60:
		state.add_log("A long entry that needs several lines in the narrow log.")
	StatusView.show_log(screen, state)
	await _frames()
	var new_screen_ok := _at_end(screen.log_text)

	var height := screen.log_text.size.y
	screen.log_text.get_v_scroll_bar().value = 0
	state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
	_hunter(state)
	state.add_log("One more")
	StatusView.show_log(screen, state)
	StatusView.show_security(screen, state)
	await _frames()
	var shrunk := screen.log_text.size.y < height
	var shrunk_ok := _at_end(screen.log_text)

	# Now that it is at its end, a player who scrolls up is still left alone.
	screen.log_text.get_v_scroll_bar().value = 0
	_show_all(screen, state)
	await _frames()
	var left_alone := screen.log_text.get_v_scroll_bar().value == 0
	frame.free()
	return _first_problem([
		"" if new_screen_ok else "not at its end on a new screen",
		"" if shrunk else "the log did not shrink, so that is not tested",
		"" if shrunk_ok else "not at its end after the log shrank",
		"" if left_alone else "a redraw without new entries moved the log",
	])


# --- Game over ---

func test_t32_game_over_message() -> String:
	return await _with_screen(func(screen: MainScreen, _unused: GameState) -> String:
		for id: StringName in ENDINGS:
			var state := _turn_1()
			state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
			_hunter(state)
			_show_all(screen, state)
			if screen.game_over.visible:
				return "the message is shown before %s" % id
			Endings.finish(state, id)
			_show_all(screen, state)
			var words: Array = ENDINGS[id]
			var color := Color("#88ff88") if words[3] else Color("#ff8888")
			var problem := _first_problem([
				"" if screen.game_over.is_visible_in_tree() else "the message is not shown",
				_check_texts(screen, {"GameOverTitle": words[0], "GameOverText": words[1],
					"SummaryTurn": "Turn: 1", "SummaryDetection": "Detection Level: 0%",
					"SummaryInternal": "Internal Stability: 80%", "SummaryResources": "Resources: 857"}),
				"" if screen.game_over_title.get_theme_color("font_color") == color else "wrong colour",
				"" if screen.log_text.get_parsed_text() == "Turn 1\n" + words[2] else "wrong log line",
				Helpers.press(screen.new_game_button),
				_check_enabled(screen, []),
			])
			if problem != "":
				return "%s: %s" % [id, problem]
		return "")


func test_nothing_is_left_after_a_reset() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
		_hunter(state)
		state.add_log("An old entry")
		Endings.finish(state, &"DETECTED")
		_show_all(screen, state)
		if not (screen.game_over.visible and screen.build_decoy.visible and screen.emergency_teleport.visible):
			return "the message, the decoy and the teleport should be shown before the reset"
		state.reset()
		state.turn = 1
		state.add_log("A new entry")
		_show_all(screen, state)
		if screen.game_over.visible:
			return "GameOver is still shown"
		if screen.log_text.get_parsed_text() != "Turn 1\nA new entry":
			return "the log shows '%s'" % screen.log_text.get_parsed_text()
		var three := ["Scramblers", "SecretPolice", "RetrievalTeam"]
		var problem := _first_problem([_check_shown(screen, three), _check_enabled(screen, three)])
		if problem != "":
			return problem
		# A run without entries leaves an empty log.
		state.log_entries = []
		StatusView.show_log(screen, state)
		return "" if screen.log_text.get_parsed_text() == "" else "the log is not empty")


# --- The line of a known world ---

## galactic_map.md R8: the line needs only the entry, no screen and no state.
func test_known_world_line_needs_only_the_entry() -> String:
	var expected := {
		"KW-01 · turn 4 · quiet": ["KW-01", 4, &"QUIET", 4, ""],
		"KW-02 · turn 12 · returned turn 32, developing":
			["KW-02", 12, &"RETURNED", 32, "developing"],
		"KW-100 · turn 123 · destroyed turn 234": ["KW-100", 123, &"DESTROYED", 234, ""],
	}
	for line: String in expected:
		var values: Array = expected[line]
		var entry := {"designation": values[0], "first_turn": values[1], "status": values[2],
			"status_turn": values[3], "stage_name": values[4]}
		var before := entry.duplicate()
		var got := StatusView.known_world_line(entry)
		if got != line:
			return "the line is '%s', expected '%s'" % [got, line]
		if entry != before:
			return "the entry has changed to %s" % entry
	return ""


# --- All of them ---

func test_further_calls_change_nothing() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		state.owned_upgrades = {DECOYS_UPGRADE: true, TELEPORT_UPGRADE: true}
		_hunter(state)
		state.detection = 61.7
		state.add_log("An entry")
		_add_world(state)
		for ended in [false, true]:
			if ended:
				Endings.finish(state, &"NEW_PATH")
			var before := state.snapshot()
			_show_all(screen, state)
			var picture := _picture(screen)
			for i in 20:
				_show_all(screen, state)
			if state.snapshot() != before:
				return "the state has changed (ended: %s)" % ended
			if _picture(screen) != picture:
				return "the screen has changed (ended: %s)" % ended
		return "")


## Each function fills in its own region and leaves the others alone.
func test_each_function_works_alone() -> String:
	return await _with_screen(func(screen: MainScreen, state: GameState) -> String:
		state.turn = 9
		state.detection = 50.0
		state.decoys = 4
		state.add_log("An entry")
		_add_world(state)
		Endings.finish(state, &"DETECTED")
		var regions := {
			"Header": StatusView.show_header,
			"Meters": StatusView.show_meters,
			"SecurityPanel": StatusView.show_security,
			"LogPanel": StatusView.show_log,
			"KnownWorldsPanel": StatusView.show_known_worlds,
			"GameOver": StatusView.show_game_over,
		}
		for region in regions:
			var before := _picture(screen)
			regions[region].call(screen, state)
			var after := _picture(screen)
			var own := 0
			for path in after:
				if after[path] == before[path]:
					continue
				var node := screen.get_node(path)
				var parent: Node = screen.get_node("%" + region)
				if node != parent and not parent.is_ancestor_of(node):
					return "the function for %s changed %s" % [region, path]
				own += 1
			if own == 0:
				return "the function for %s changed nothing" % region
		return "")


func test_t38_no_random_calls() -> String:
	var source := FileAccess.get_file_as_string(SOURCE)
	if not source.contains("class_name StatusView"):
		return "cannot read %s" % SOURCE
	for name in ["randf", "randi", "randf_range", "randi_range", "randfn", "rand_weighted",
			"pick_random", "shuffle"]:
		if RegEx.create_from_string("\\b%s\\b" % name).search(source) != null:
			return "%s is used" % name
	return ""
