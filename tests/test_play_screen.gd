extends RefCounted
## Tests of scenes/play.tscn and scripts/ui/play_screen.gd: the main screen with a
## running game (hub/specs/main_screen.md, whose T-numbers these are). Buttons are
## pressed as a player could. Names and texts are written out here on purpose.

const Helpers := preload("res://tests/helpers.gd")
const SEED_LIMIT := 1000

const PRECISION := [&"RELATIVISTIC_STRIKE", &"PRECISION"]
const ADVANCED_DECOYS := [&"CORE_SYSTEMS", &"ADVANCED_DECOYS"]
const TELEPORT := [&"CORE_SYSTEMS", &"EMERGENCY_TELEPORT"]

const TURN_1_TEXTS := {
	"TurnLabel": "Turn: 1",
	"ResourcesLabel": "Resources: 857 (+7)",
	"ThreatsLabel": "Latent threats: 10",
	"ArchiveLabel": "Catalogued: 0 · Confirmed strikes: 0",
	"DetectionMeter/ValueLabel": "0%",
	"UniverseMeter/ValueLabel": "100%",
	"InternalMeter/ValueLabel": "80%",
}

## What the labels say in the layout scene by itself (R13). No player sees these.
const STAND_INS := {
	"TurnLabel": "Turn: —",
	"ResourcesLabel": "Resources: —",
	"ThreatsLabel": "Latent threats: —",
	"ArchiveLabel": "Catalogued: — · Confirmed strikes: —",
	"DetectionMeter/ValueLabel": "—",
	"UniverseMeter/ValueLabel": "—",
	"InternalMeter/ValueLabel": "—",
	"SignalTitle": "Signal: —",
	"AttemptsLabel": "Attempts remaining: — · Wrong match raises detection",
	"DoNothingDetail": "—",
	"QuantumSpyDetail": "Cost: —\nEffectiveness: —",
	"StealthProbeDetail": "Cost: —\nEffectiveness: —",
	"RelativisticStrikeDetail": "Cost: —\nEffectiveness: —",
	"DimensionalCollapseDetail": "Cost: —\nEffectiveness: —",
	"ScramblersDetail": "— res · level —",
	"SecretPoliceDetail": "— res · —",
	"RetrievalTeamDetail": "— res · — teams",
	"BuildDecoyDetail": "— res",
	"EmergencyTeleportDetail": "— res",
	"DecoyStatus": "Decoys: —",
	"CurrentLabel": "Researching: —",
	"QueueLabel": "Queue: …",
}

## The policy of T37: the first of these that can be pressed.
const POLICY := ["RelativisticStrike", "WaitItOut", "Ignore", "DoNothing"]

# Rolls that a press makes against the plain signal, for Helpers.seed_for.
const ANY_CHANCE := {"randf": [0.0, 1.1]}
const HIT := {"randi": [1, 100], "in": [1, 50]}
const STRIKE_MISS := {"randi": [1, 100], "in": [91, 100]}
const DAMAGE_10 := {"randi": [5, 15], "in": [10, 10]}
const RETRIEVAL_FINDS := {"randf": [0.0, 0.6]}
const RETRIEVAL_33 := {"randi": [20, 80], "in": [33, 33]}


## Counts its redraws.
class CountingScreen extends PlayScreen:
	var redraws := 0

	func redraw() -> void:
		redraws += 1
		super()


## The play scene inside a plain 1280x720 Control, with its scope stopped.
class Fixture:
	var window := Control.new()
	var screen: PlayScreen
	var state: GameState
	var _root: Window = (Engine.get_main_loop() as SceneTree).root
	var _old_min_size := _root.min_size

	## Without a generator the screen makes its own.
	func _init(rng: RandomNumberGenerator, counting := false) -> void:
		_root.min_size = Vector2i.ZERO
		window.size = Vector2(1280, 720)
		var node: Node = load("res://scenes/play.tscn").instantiate()
		if counting:
			node.set_script(CountingScreen)
		screen = node
		screen.generator = rng
		window.add_child(screen)
		_root.add_child(window)
		screen.scope.set_process(false)
		state = screen.game.state

	func close() -> void:
		window.free()
		_root.min_size = _old_min_size

	func find(wanted: String) -> Node:
		if wanted.contains("/"):
			return screen.get_node("%" + wanted)
		return screen.find_child(wanted, true, false)

	func text(wanted: String) -> String:
		return find(wanted).text

	func log_lines() -> PackedStringArray:
		return screen.log_text.text.split("\n")

	## The lines of the log under the heading of this turn, up to the next heading or the
	## end. Empty if the heading is not there exactly once.
	func log_under(turn: int) -> PackedStringArray:
		var lines := log_lines()
		var heading := "Turn %d" % turn
		if lines.count(heading) != 1:
			return PackedStringArray()
		var start := lines.find(heading) + 1
		var end := start
		while end < lines.size() and not _is_heading(lines[end]):
			end += 1
		return lines.slice(start, end)

	## Whether the log ends with these lines, under the heading of this turn.
	func log_ends_with(turn: int, messages: Array) -> bool:
		var headings := Array(log_lines()).filter(_is_heading)
		return not headings.is_empty() and headings[-1] == "Turn %d" % turn \
				and log_under(turn).slice(-messages.size()) == PackedStringArray(messages)

	func _is_heading(line: String) -> bool:
		return line.begins_with("Turn ") and line.trim_prefix("Turn ").is_valid_int()

	func press(wanted: String) -> String:
		var button := find(wanted) as Button
		return "there is no button %s" % wanted if button == null else Helpers.press(button)

	## Presses several in turn, up to the first that cannot be pressed.
	func press_all(wanted: Array) -> String:
		for button_name in wanted:
			var problem := press(button_name)
			if problem != "":
				return problem
		return ""

	func can_press(wanted: String) -> bool:
		var button := find(wanted) as Button
		return button != null and button.is_visible_in_tree() and not button.disabled

	## Hidden ones too, but not the manual's and the map's own.
	func buttons() -> Array:
		return screen.content.find_children("*", "BaseButton", true, false) \
				+ screen.game_over.find_children("*", "BaseButton", true, false)

	func shown() -> Array:
		return _names(buttons().filter(func(b): return b.is_visible_in_tree()))

	func enabled() -> Array:
		return _names(buttons().filter(func(b): return b.is_visible_in_tree() and not b.disabled))

	func shown_in(region: String) -> Array:
		return _names(find(region).find_children("*", "BaseButton", true, false).filter(
				func(b): return b.is_visible_in_tree()))

	func _names(nodes: Array) -> Array:
		return nodes.map(func(node): return String(node.name))

	## Every text on the screen but the log's, with whether its node is shown.
	func texts_without_log() -> Array:
		var result := []
		for node in screen.find_children("*", "Control", true, false):
			if (node is Label or node is Button or node is RichTextLabel) and node != screen.log_text:
				result.append([String(node.name), node.text, node.is_visible_in_tree()])
		return result

	## Compares texts by node name. Returns "" or the first that differs.
	func compare_texts(expected: Dictionary) -> String:
		for wanted in expected:
			if text(wanted) != expected[wanted]:
				return "%s says '%s', not '%s'" % [wanted, text(wanted), expected[wanted]]
		return ""


# --- Helpers ---

## Opens the screen, gives it to the body, which returns "" or a problem, and frees it.
func _on_screen(rng: RandomNumberGenerator, body: Callable, counting := false) -> String:
	var fixture := Fixture.new(rng, counting)
	var problem: String = body.call(fixture)
	fixture.close()
	return problem


func _rng(seed_value: int) -> RandomNumberGenerator:
	var result := RandomNumberGenerator.new()
	result.seed = seed_value
	return result


## The first seed with which the first turns are all ordinary signals, when the player
## only takes no action.
func _ordinary_seed(turns := 1) -> int:
	for candidate in SEED_LIMIT:
		var game := Game.new(_rng(candidate))
		game.new_game()
		while game.state.active_event == null and not game.state.game_over:
			if game.state.turn == turns:
				return candidate
			game.take_no_action()
	return -1


## Distance 50, not powerful, no traits, a civilization but no threat. 850 resources.
func _put_plain_signal(state: GameState) -> void:
	var target := SignalData.new()
	target.phase = &"NEUTRAL"
	target.source = &"HABITABLE_PLANET"
	target.signal_type = &"COMPLEX"
	target.confidence = &"HIGH"
	target.distance = 50
	target.is_civilization = true
	state.current_signal = target
	state.current_estimate = &"MODERATE"
	state.active_event = null
	state.resources = 850.0


func _put_hunter(state: GameState) -> void:
	_put_plain_signal(state)
	state.current_signal.is_hunter = true
	state.current_signal.is_threat = true
	state.current_estimate = &"HUNTER"
	state.hunter_active = true
	state.hunter_signal = state.current_signal
	state.hunter_turns_remaining = 10


func _put_anomaly(state: GameState, type: StringName) -> void:
	state.resources = 850.0
	state.current_estimate = &"EVENT"
	Anomalies.arrive(state, Anomalies.create(type, _rng(1)))


func _put_failed_strike(state: GameState) -> void:
	_put_plain_signal(state)
	state.failure_choice_pending = true
	state.failed_weapon = &"RELATIVISTIC_STRIKE"


func _own_everything(state: GameState) -> void:
	for data in Balance.UPGRADE_TREE:
		var upgrade := [data["group"], data["id"]]
		state.owned_upgrades[upgrade] = true
		state.revealed_upgrades[upgrade] = true


## Makes the next turn end the run, as Detected.
func _end_by_press(fixture: Fixture) -> String:
	_put_plain_signal(fixture.state)
	fixture.state.detection = 100.0
	fixture.screen.redraw()
	var problem := fixture.press("DoNothing")
	if problem == "" and not fixture.screen.game_over.is_visible_in_tree():
		return "no game-over message at detection 100"
	return problem


func _mode(state: GameState) -> String:
	if state.game_over:
		return "game over"
	if state.failure_choice_pending:
		return "failed-strike choice"
	if state.active_event != null:
		return "anomaly"
	return "Hunter" if state.hunter_active else "ordinary signal"


func _where(state: GameState) -> String:
	return "turn %d, mode %s" % [state.turn, _mode(state)]


## Presses by the policy of T37. Puts the name of the button in `pressed`.
func _press_policy(fixture: Fixture, pressed: Array) -> String:
	for wanted in POLICY:
		if fixture.can_press(wanted):
			pressed.append(wanted)
			return fixture.press(wanted)
	return "none of %s can be pressed" % [POLICY]


## The action of Game that belongs to a button of the policy.
func _act_policy(game: Game, wanted: String) -> void:
	match wanted:
		"RelativisticStrike":
			game.use_weapon(&"RELATIVISTIC_STRIKE")
		"WaitItOut":
			game.choose_after_failure(&"WAIT_IT_OUT")
		"Ignore":
			game.choose_anomaly(&"IGNORE")
		"DoNothing":
			game.take_no_action()


## Compares the whole run and its generator with those of a game without a scene.
func _compare(fixture: Fixture, other: Game) -> String:
	var ours := fixture.state.snapshot()
	var theirs := other.state.snapshot()
	for field in theirs:
		if ours[field] != theirs[field]:
			return "%s is %s, but %s without a scene" % [field, ours[field], theirs[field]]
	if fixture.screen.game.rng.state != other.rng.state:
		return "the generator is not where it is without a scene"
	return ""


# --- Start ---

func test_t1_play_scene_starts_a_run() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var screen := fixture.screen
		if screen.scene_file_path != "res://scenes/play.tscn" or screen.name != &"MainScreen":
			return "the scene is %s with the root %s" % [screen.scene_file_path, screen.name]
		if screen.turn_label.text != "Turn: 1":
			return "it starts with '%s'" % screen.turn_label.text
		if screen.readout.get_parsed_text() == "":
			return "the readout is empty"
		if screen.game_over.visible:
			return "the game-over message is shown"
		# Nothing was pressed: the run is where New Game alone leaves it.
		var other := Game.new(_rng(1))
		other.new_game()
		return _compare(fixture, other))


func test_t4_texts_of_turn_1() -> String:
	return _on_screen(_rng(_ordinary_seed()), func(fixture: Fixture) -> String:
		if _mode(fixture.state) != "ordinary signal":
			return "the first signal is not ordinary"
		return fixture.compare_texts(TURN_1_TEXTS))


func test_t40_first_redraw_replaces_every_stand_in() -> String:
	if STAND_INS.size() != 22:
		return "%d stand-ins are known, not 22" % STAND_INS.size()
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var left := []
		for wanted in STAND_INS:
			if fixture.text(wanted) == STAND_INS[wanted]:
				left.append(wanted)
		if not left.is_empty():
			return "still with their stand-ins: %s" % [left]
		var manual := fixture.screen.get_node_or_null("FieldManual") as FieldManual
		if manual == null or manual.visible:
			return "FieldManual is missing or shown"
		var map := fixture.screen.get_node_or_null("GalacticMap") as GalacticMap
		return "" if map != null and not map.visible else "GalacticMap is missing or shown")


func test_given_generator_is_not_seeded() -> String:
	# Moved on from its seed, so that seeding it again would show.
	var rng := _rng(7)
	var twin := _rng(7)
	for i in 5:
		rng.randf()
		twin.randf()
	return _on_screen(rng, func(fixture: Fixture) -> String:
		var screen := fixture.screen
		var game := screen.game
		if screen.generator != rng or game.rng != rng:
			return "another generator is used"
		var other := Game.new(twin)
		other.new_game()
		var problem := _compare(fixture, other)
		if problem != "":
			return "at the start: " + problem

		problem = _end_by_press(fixture)
		if problem != "":
			return problem
		_put_plain_signal(other.state)
		other.state.detection = 100.0
		other.take_no_action()
		problem = fixture.press("NewGameButton")
		if problem != "":
			return problem
		other.new_game()
		if screen.game != game or game.rng != rng or rng.seed != twin.seed:
			return "New Game changed the game object, the generator or its seed"
		problem = _compare(fixture, other)
		return "" if problem == "" else "after New Game: " + problem)


func test_own_generator_is_randomized_once() -> String:
	var first := Fixture.new(null)
	var second := Fixture.new(null)
	var problem := ""
	if first.screen.generator == null or first.screen.generator != first.screen.game.rng:
		problem = "the screen made no generator, or the game does not use it"
	elif first.screen.generator.seed == second.screen.generator.seed \
			or first.screen.generator.state == second.screen.generator.state:
		problem = "two screens started with the same generator state"
	else:
		var own_seed := first.screen.generator.seed
		problem = _end_by_press(first)
		if problem == "":
			problem = first.press("NewGameButton")
		if problem == "" and first.screen.generator.seed != own_seed:
			problem = "New Game randomized the generator again"
	first.close()
	second.close()
	return problem


# --- The window ---

func test_window_settings() -> String:
	var expected := {
		"display/window/size/viewport_width": 1280,
		"display/window/size/viewport_height": 720,
		"display/window/size/window_width_override": 0,
		"display/window/size/window_height_override": 0,
		"display/window/size/resizable": true,
		"display/window/stretch/mode": "disabled",
		"display/window/stretch/scale": 1.0,
	}
	for setting in expected:
		var value = ProjectSettings.get_setting(setting)
		if value != expected[setting]:
			return "%s is %s, not %s" % [setting, value, expected[setting]]
	return ""


func test_smallest_window_size() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		# The fixture set it to zero before the screen started.
		var smallest := fixture.screen.get_window().min_size
		return "" if smallest == Vector2i(1280, 720) else "it is %s" % smallest)


## Twelve known worlds with the longest designations and turns, as in T87.
func _put_full_list(state: GameState) -> void:
	for i in 12:
		var world := KnownWorld.new()
		world.number = 89 + i
		world.first_turn = 112 + i
		world.last_seen_turn = 223 + i
		world.seen_stage = &"DEVELOPING"
		state.known_worlds.append(world)


## Gives each upgrade button the widest of the labels it can have.
func _widest_upgrade_labels(fixture: Fixture) -> void:
	for data in Balance.UPGRADE_TREE:
		var button: Button = fixture.find("%s_%s" % [data["group"], data["id"]])
		var states := ["Owned", "In progress: 3 turns left", "Queued", ""]
		if data["prerequisite"] != &"BASIC":
			states.append("Needs %s" % Research.upgrade_data([data["group"], data["prerequisite"]])["name"])
		var widest := ""
		var width := 0.0
		for state in states:
			button.text = "%s · %d res" % [data["name"], data["price"]]
			if state != "":
				button.text += "\n" + state
			if button.get_minimum_size().x > width:
				width = button.get_minimum_size().x
				widest = button.text
		button.text = widest


## "" if everything shown is on the screen and no two regions overlap.
func _check_layout(fixture: Fixture) -> String:
	var screen := fixture.screen
	var least := screen.get_combined_minimum_size()
	if least.x > 1280 or least.y > 720:
		return "the screen needs %s" % least
	if screen.size != fixture.window.size:
		return "the screen is %s" % screen.size
	# A hair wider, for rounding.
	var whole := screen.get_global_rect().grow(0.01)
	for node: Control in screen.find_children("*", "Control", true, false):
		if node.is_visible_in_tree() and not whole.encloses(node.get_global_rect()):
			return "%s is at %s, outside the screen" % [node.name, node.get_global_rect()]
	var regions := ["Header", "Meters", "SignalPanel", "ActionsPanel", "LogPanel",
			"KnownWorldsPanel", "SecurityPanel", "ResearchPanel"].map(fixture.find)
	for i in regions.size():
		for j in i:
			if regions[i].get_global_rect().grow(-0.01).intersects(regions[j].get_global_rect()):
				return "%s and %s overlap" % [regions[j].name, regions[i].name]
	return _check_signal_body(fixture)


## The scope under the title, and beside it the readout or the analyzer panel.
func _check_signal_body(fixture: Fixture) -> String:
	var scope := fixture.screen.scope.get_global_rect()
	if scope.size.x < 300 or scope.size.y < 100:
		return "the scope is %s" % scope.size
	var title_row: Rect2 = fixture.find("TitleRow").get_global_rect()
	if scope.position.x != title_row.position.x or scope.position.y < title_row.end.y \
			or scope.position.y > title_row.end.y + 4:
		return "the scope at %s is not directly under the title row at %s" % [scope, title_row]
	var panel := fixture.screen.analyzer_panel
	var beside: Control = panel if panel.visible else fixture.screen.readout
	if not beside.is_visible_in_tree() or beside.get_global_rect().intersects(scope):
		return "%s is hidden or overlaps the scope" % beside.name
	if panel.visible:
		var whole := panel.get_global_rect().grow(0.01)
		for node: Control in panel.find_children("*", "Control", true, false):
			if not whole.encloses(node.get_global_rect()):
				return "%s is outside the analyzer panel" % node.name
	return ""


## The panel is as wide with the police active as without, and at every scrambler level.
## The special projects stand beside the defensive ones.
func _check_bottom(fixture: Fixture) -> String:
	var panel: Control = fixture.find("SecurityPanel")
	var widths := {}
	for active: bool in [false, true]:
		for level in Balance.MAX_SCRAMBLER_LEVEL + 1:
			fixture.state.secret_police_active = active
			fixture.state.scrambler_level = level
			# Not a whole redraw, which would take away the widest labels of the upgrades.
			StatusView.show_security(fixture.screen, fixture.state)
			for frame in 3:
				await fixture.window.get_tree().process_frame
			widths[panel.size.x] = true
	if widths.size() != 1:
		return "SecurityPanel is %s wide, by the police and the scramblers" % [widths.keys()]
	var defensive := fixture.screen.defensive.get_global_rect()
	var special := fixture.screen.special_projects.get_global_rect()
	if special.position.y != defensive.position.y or special.position.x < defensive.end.x:
		return "SpecialProjects at %s is not to the right of Defensive at %s" % [special, defensive]
	return ""


func test_t3_everything_fits() -> String:
	var problem := ""
	for size in [Vector2(1280, 720), Vector2(1920, 1080)]:
		for case in ["Hunter", "failed-strike choice", "game over", "ordinary signal",
				"ordinary signal, panel open"]:
			var mode: String = case.get_slice(",", 0)
			var fixture := Fixture.new(_rng(1))
			fixture.window.size = size
			if mode == "ordinary signal":
				_put_plain_signal(fixture.state)
			else:
				_put_hunter(fixture.state)
			fixture.state.owned_upgrades[ADVANCED_DECOYS] = true
			fixture.state.owned_upgrades[TELEPORT] = true
			Research.reveal_ghost_project(fixture.state)
			_put_full_list(fixture.state)
			fixture.state.decoys = 99
			fixture.state.retrieval_teams = 12
			if mode == "failed-strike choice":
				fixture.state.failure_choice_pending = true
				fixture.state.failed_weapon = &"RELATIVISTIC_STRIKE"
			elif mode == "game over":
				Endings.finish(fixture.state, &"FIRST_CONTACT")
			fixture.screen.redraw()
			if case.ends_with("open"):
				problem = fixture.press("OpenAnalyzer")
			_widest_upgrade_labels(fixture)
			for frame in 3:
				await fixture.window.get_tree().process_frame
			# The teleport is shown only with a Hunter.
			var security := 4 if mode == "ordinary signal" else 5
			if _mode(fixture.state) != mode or fixture.shown_in("UpgradeTrees").size() != 16 \
					or fixture.shown_in("SecurityActions").size() != security \
					or fixture.text("KnownWorldsText").count("\n") != 11 \
					or fixture.screen.analyzer_panel.visible != case.ends_with("open"):
				problem = "not everything is shown"
			# _check_layout takes in whatever is visible.
			elif ["GameOverShade", "GameOverPanel", "SummaryResources", "MainMenuButton"].any(
					func(part): return fixture.find(part).is_visible_in_tree() != (mode == "game over")):
				problem = "the overlay is shown: %s" % (mode != "game over")
			elif problem == "":
				problem = _check_layout(fixture)
			if problem == "":
				problem = await _check_bottom(fixture)
			fixture.close()
			if problem != "":
				return "%s, %s: %s" % [size, case, problem]
	return ""


# --- One press ---

## Presses the button once on a counting screen, and calls the action on a game without
## a scene in the same state. Both must end up the same, after one redraw, and the
## screen must show the texts, and the log line under the heading of its turn.
func _check_press(button: String, set_up: Callable, draws: Array, action: Callable,
		texts: Dictionary, log_line := "", log_turn := 1) -> String:
	var press_seed := Helpers.seed_for(draws)
	if press_seed == -1:
		return "%s: no seed fits" % button
	var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var other := Game.new(_rng(1))
		other.new_game()
		for game: Game in [fixture.screen.game, other]:
			set_up.call(game)
			game.rng.seed = press_seed
		fixture.screen.redraw()
		var before := fixture.state.snapshot()
		var redraws: int = fixture.screen.redraws
		var found := fixture.press(button)
		if found != "":
			return found
		if fixture.screen.redraws != redraws + 1:
			return "it redrew %d times" % (fixture.screen.redraws - redraws)
		if fixture.state.snapshot() == before:
			return "it did nothing"
		action.call(other)
		found = _compare(fixture, other)
		if found != "":
			return found
		if log_line != "" and not fixture.log_under(log_turn).has(log_line):
			return "the log does not show '%s' under turn %d" % [log_line, log_turn]
		return fixture.compare_texts(texts), true)
	return "" if problem == "" else "%s: %s" % [button, problem]


func _first_problem(problems: Array) -> String:
	for problem in problems:
		if problem != "":
			return problem
	return ""


func test_press_actions() -> String:
	var plain := func(game: Game): _put_plain_signal(game.state)
	return _first_problem([
		_check_press("DoNothing", plain, [ANY_CHANCE],
				func(game: Game): game.take_no_action(),
				{"TurnLabel": "Turn: 2", "ArchiveLabel": "Catalogued: 1 · Confirmed strikes: 0"},
				"No action taken."),
		_check_press("QuantumSpy", plain, [HIT],
				func(game: Game): game.use_weapon(&"QUANTUM_SPY"),
				{"TurnLabel": "Turn: 1", "ResourcesLabel": "Resources: 748 (+7)",
					"DetectionMeter/ValueLabel": "0%"},
				"Intel confirm: Threat profile: no hostile indicators"),
		_check_press("StealthProbe", plain, [HIT],
				func(game: Game): game.use_weapon(&"STEALTH_PROBE"),
				{"TurnLabel": "Turn: 1", "ResourcesLabel": "Resources: 790 (+7)",
					"DetectionMeter/ValueLabel": "0%"},
				"Intel confirm: Threat profile: no hostile indicators"),
		_check_press("RelativisticStrike", plain, [ANY_CHANCE, HIT],
				func(game: Game): game.use_weapon(&"RELATIVISTIC_STRIKE"),
				{"TurnLabel": "Turn: 2", "ArchiveLabel": "Catalogued: 1 · Confirmed strikes: 1",
					"UniverseMeter/ValueLabel": "100%"}),
		_check_press("DimensionalCollapse", plain, [DAMAGE_10, ANY_CHANCE, HIT],
				func(game: Game): game.use_weapon(&"DIMENSIONAL_COLLAPSE"),
				{"TurnLabel": "Turn: 2", "ArchiveLabel": "Catalogued: 1 · Confirmed strikes: 1",
					"UniverseMeter/ValueLabel": "90%"},
				"Universe stability decreased by 10"),
	])


func test_press_reconnaissance_shows_intel() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		_put_plain_signal(fixture.state)
		fixture.screen.redraw()
		for weapon in [["StealthProbe", "STEALTH PROBE INTEL", [HIT]],
				["QuantumSpy", "QUANTUM SPY INTEL", [HIT]]]:
			fixture.screen.generator.seed = Helpers.seed_for(weapon[2])
			var problem := fixture.press(weapon[0])
			if problem != "":
				return problem
			if not fixture.screen.readout.get_parsed_text().contains(weapon[1]):
				return "the readout has no %s" % weapon[1]
			if fixture.can_press(weapon[0]):
				return "%s can be pressed again" % weapon[0]
		return "")


func test_t15_reconnaissance_by_presses() -> String:
	const NO_PROBE := ["DoNothing", "QuantumSpy", "RelativisticStrike", "DimensionalCollapse"]
	const NEITHER := ["DoNothing", "RelativisticStrike", "DimensionalCollapse"]
	for hit in [[1, 60], [61, 100]]:
		var ordinary := 0
		for next_seed in range(1, 11):
			var problem := ""
			var fixture := Fixture.new(_rng(1))
			_put_plain_signal(fixture.state)
			fixture.state.detection = 25.0
			fixture.screen.redraw()
			var in_panel := func() -> Array: return fixture.shown_in("ActionsPanel").filter(fixture.can_press)
			fixture.screen.generator.seed = Helpers.seed_for([{"randi": [1, 100], "in": hit}])
			problem = fixture.press("StealthProbe")
			if problem == "":
				problem = fixture.compare_texts({"ResourcesLabel": "Resources: 790 (+7)",
					"TurnLabel": "Turn: 1", "DetectionMeter/ValueLabel": "25%"})
			# No choice button is shown either.
			if problem == "" and fixture.shown_in("ActionsPanel") != ACTIONS:
				problem = "%s are shown" % [fixture.shown_in("ActionsPanel")]
			if problem == "" and in_panel.call() != NO_PROBE:
				problem = "%s are enabled after the probe" % [in_panel.call()]
			if problem == "":
				problem = fixture.press("QuantumSpy")
			if problem == "":
				problem = fixture.compare_texts({"ResourcesLabel": "Resources: 688 (+7)",
					"TurnLabel": "Turn: 1", "DetectionMeter/ValueLabel": "25%"})
			if problem == "" and in_panel.call() != NEITHER:
				problem = "%s are enabled after the spy" % [in_panel.call()]
			if problem == "":
				fixture.screen.generator.seed = next_seed
				problem = fixture.press("DoNothing")
			if problem == "" and _mode(fixture.state) == "ordinary signal":
				ordinary += 1
				# The Dimensional Collapse may cost too much there.
				if not (fixture.can_press("StealthProbe") and fixture.can_press("QuantumSpy")):
					problem = "%s are enabled on the next signal" % [in_panel.call()]
			fixture.close()
			if problem != "":
				return "hit roll %s, seed %d: %s" % [hit, next_seed, problem]
		if ordinary == 0:
			return "no ordinary signal followed"
	return ""


func test_press_choices() -> String:
	var failed := func(game: Game): _put_failed_strike(game.state)
	return _first_problem([
		_check_press("EmergencyCollapse", failed, [DAMAGE_10, ANY_CHANCE, HIT],
				func(game: Game): game.choose_after_failure(&"EMERGENCY_COLLAPSE"),
				{"TurnLabel": "Turn: 2", "UniverseMeter/ValueLabel": "90%"},
				"EMERGENCY AUTHORIZATION — dimensional collapse initiated."),
		_check_press("WaitItOut", failed, [ANY_CHANCE],
				func(game: Game): game.choose_after_failure(&"WAIT_IT_OUT"),
				{"TurnLabel": "Turn: 2", "DetectionMeter/ValueLabel": "12%"},
				"You hold fire. The signal remains on scope — unresolved."),
		_check_press("Investigate", func(game: Game): _put_anomaly(game.state, &"GHOST_SIGNAL"),
				[{"randi": [100, 250], "in": [120, 120]}],
				func(game: Game): game.choose_anomaly(&"INVESTIGATE"),
				{"TurnLabel": "Turn: 2", "ResourcesLabel": "Resources: 977 (+7)",
					"UNIQUE_SIGNALS_DECODE_GHOST_SIGNAL": "Decode Ghost Signal · 50 res"},
				"Probe reveals a destroyed system. Recovered 120 resources from debris."),
		_check_press("Attack", func(game: Game): _put_anomaly(game.state, &"SPY_PROBE"), [],
				func(game: Game): game.choose_anomaly(&"ATTACK"),
				{"TurnLabel": "Turn: 2", "DetectionMeter/ValueLabel": "15%"},
				"You destroy the probe. The energy signature will increase your detection level."),
		_check_press("Destroy", func(game: Game): _put_anomaly(game.state, &"TOMB_WORLD"),
				[{"randf": [0.25, 1.1]}],
				func(game: Game): game.choose_anomaly(&"DESTROY"),
				{"TurnLabel": "Turn: 2"},
				"You destroy the tomb world. The resulting subspace shockwave is... concerning."),
	])


func test_press_research() -> String:
	return _first_problem([
		_check_press("RELATIVISTIC_STRIKE_PRECISION", func(_game: Game): pass, [],
				func(game: Game): game.queue_research(PRECISION),
				{"ResourcesLabel": "Resources: 777 (+7)",
					"CurrentLabel": "Researching: Precision (0/3)",
					"RELATIVISTIC_STRIKE_PRECISION": "Precision · 80 res\nIn progress: 3 turns left"},
				"Queued research: Precision"),
		# The turn on which it finishes makes it owned, and the strike 12 better.
		_check_press("DoNothing",
				func(game: Game):
					_put_hunter(game.state)
					game.state.current_signal.is_powerful = true
					game.state.current_research = PRECISION.duplicate()
					game.state.research_progress = 2,
				[], func(game: Game): game.take_no_action(),
				{"TurnLabel": "Turn: 2", "CurrentLabel": "Idle",
					"RELATIVISTIC_STRIKE_PRECISION": "Precision · 80 res\nOwned",
					"RelativisticStrikeDetail": "Cost: 80 res\nEffectiveness: 72%"},
				"Research complete: Precision.", 2),
	])


func test_press_security_and_new_game() -> String:
	var owned := func(game: Game):
		_put_hunter(game.state)
		game.state.owned_upgrades[ADVANCED_DECOYS] = true
		game.state.owned_upgrades[TELEPORT] = true
	return _first_problem([
		_check_press("Scramblers", owned, [], func(game: Game): game.upgrade_scramblers(),
				{"ResourcesLabel": "Resources: 775 (+7)", "ScramblersDetail": "75 res · level 1 / 3"}),
		_check_press("SecretPolice", owned, [], func(game: Game): game.establish_secret_police(),
				{"ResourcesLabel": "Resources: 700 (+7)", "SecretPoliceDetail": "150 res · active"}),
		_check_press("RetrievalTeam", owned, [RETRIEVAL_FINDS, RETRIEVAL_33],
				func(game: Game): game.deploy_retrieval_team(),
				{"ResourcesLabel": "Resources: 833 (+7)"}),
		_check_press("BuildDecoy", owned, [], func(game: Game): game.build_decoy(),
				{"ResourcesLabel": "Resources: 750 (+7)", "DecoyStatus": "Decoys: 1"}),
		_check_press("EmergencyTeleport", owned, [], func(game: Game): game.emergency_teleport(),
				{"TurnLabel": "Turn: 2", "ResourcesLabel": "Resources: 607 (+7)"}),
		_check_press("NewGameButton",
				func(game: Game):
					game.state.detection = 100.0
					_put_plain_signal(game.state)
					game.take_no_action(),
				[], func(game: Game): game.new_game(), TURN_1_TEXTS),
	])


# --- What a press may and may not change ---

## Edge case 13: one payment is felt in every region.
func test_press_disables_what_cannot_be_paid_for() -> String:
	# Each run of presses, with the buttons that each press leaves.
	var runs := [
		[["SecretPolice", ["MapButton", "FieldManualButton", "OpenAnalyzer", "DoNothing"]]],
		[["RELATIVISTIC_STRIKE_PRECISION",
				["MapButton", "FieldManualButton", "OpenAnalyzer", "DoNothing", "StealthProbe", "RetrievalTeam",
					"RELATIVISTIC_STRIKE_LOGISTICS"]],
			["RELATIVISTIC_STRIKE_LOGISTICS", ["MapButton", "FieldManualButton", "OpenAnalyzer", "DoNothing"]]],
	]
	for steps in runs:
		var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
			var state := fixture.state
			_put_plain_signal(state)
			state.owned_upgrades[ADVANCED_DECOYS] = true
			state.resources = 150.0
			fixture.screen.redraw()
			var affordable := ["MapButton", "FieldManualButton", "OpenAnalyzer", "DoNothing", "QuantumSpy",
				"StealthProbe", "RelativisticStrike",
				"Scramblers", "SecretPolice", "RetrievalTeam", "BuildDecoy",
				"QUANTUM_SPY_LOGISTICS", "QUANTUM_SPY_ADVANCED", "STEALTH_PROBE_LOGISTICS",
				"STEALTH_PROBE_CLOAKED", "RELATIVISTIC_STRIKE_LOGISTICS", "RELATIVISTIC_STRIKE_PRECISION",
				"DIMENSIONAL_COLLAPSE_LOGISTICS"]
			if fixture.enabled() != affordable:
				return "before the presses %s can be pressed" % [fixture.enabled()]
			for step in steps:
				var found := fixture.press(step[0])
				if found != "":
					return found
				if fixture.enabled() != step[1]:
					return "after %s, %s can be pressed" % [step[0], fixture.enabled()]
			return "")
		if problem != "":
			return problem
	return ""


## Edge cases 13 and 15.
func test_t42_one_press_pays_once() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var state := fixture.state
		_put_plain_signal(state)
		state.resources = 150.0
		fixture.screen.redraw()
		var seven := ["QuantumSpy", "StealthProbe", "RelativisticStrike", "Scramblers", "SecretPolice",
			"RetrievalTeam", "STEALTH_PROBE_LOGISTICS"]
		for wanted in seven:
			if not fixture.can_press(wanted):
				return "%s cannot be pressed at first" % wanted
		var problem := fixture.press("RELATIVISTIC_STRIKE_PRECISION")
		if problem == "":
			problem = fixture.compare_texts({
				"ResourcesLabel": "Resources: 70 (+7)", "TurnLabel": "Turn: 1",
				"STEALTH_PROBE_LOGISTICS": "Logistics · 85 res",
				"RELATIVISTIC_STRIKE_LOGISTICS": "Logistics · 70 res",
			})
		if problem != "":
			return problem
		if not fixture.log_ends_with(1, ["Queued research: Precision"]):
			return "the log shows %s" % [fixture.log_lines()]
		if seven.filter(fixture.can_press) != ["StealthProbe", "RetrievalTeam"]:
			return "%s can be pressed afterwards" % [seven.filter(fixture.can_press)]
		if not fixture.can_press("RELATIVISTIC_STRIKE_LOGISTICS"):
			return "Relativistic Logistics cannot be pressed afterwards"
		var before := state.snapshot()
		var texts := fixture.texts_without_log()
		var log_lines := fixture.log_lines()
		fixture.find("RELATIVISTIC_STRIKE_PRECISION").pressed.emit()
		if state.snapshot() != before or fixture.texts_without_log() != texts \
				or fixture.log_lines() != log_lines:
			return "the second press changed something"
		return "")


## Edge case 12, and T16.
func test_t16_press_on_ineffective_weapon_only_logs() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var state := fixture.state
		_put_plain_signal(state)
		state.current_signal.traits.append(&"HIVE_MIND")
		fixture.screen.redraw()
		if not fixture.text("QuantumSpyDetail").ends_with("Effectiveness: 0%"):
			return "the detail says '%s'" % fixture.text("QuantumSpyDetail")
		var before := state.snapshot()
		var generator_state := fixture.screen.generator.state
		var texts := fixture.texts_without_log()
		var enabled := fixture.enabled()
		var lines := fixture.log_lines()

		var problem := fixture.press("QuantumSpy")
		if problem != "":
			return problem
		lines.append("Quantum spy device is ineffective against this target's traits.")
		if fixture.log_lines() != lines or fixture.log_under(1) != lines.slice(1):
			return "the log shows %s" % [fixture.log_lines()]
		var after := state.snapshot()
		before.erase("log_entries")
		after.erase("log_entries")
		if after != before or fixture.screen.generator.state != generator_state:
			return "the run or the generator changed"
		if fixture.texts_without_log() != texts or fixture.enabled() != enabled:
			return "the screen changed outside the log"
		return "")


## `pressed` emitted by code on a disabled button. The rules would log a refusal.
func test_disabled_buttons_do_nothing() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var state := fixture.state
		_put_hunter(state)
		state.resources = 0.0
		state.owned_upgrades[ADVANCED_DECOYS] = true
		state.owned_upgrades[TELEPORT] = true
		fixture.screen.redraw()
		var before := state.snapshot()
		var generator_state := fixture.screen.generator.state
		var redraws: int = fixture.screen.redraws
		for wanted in ["Scramblers", "SecretPolice", "RetrievalTeam", "BuildDecoy",
				"EmergencyTeleport", "QuantumSpy", "RelativisticStrike", "QUANTUM_SPY_ADVANCED"]:
			if fixture.can_press(wanted):
				return "%s is enabled" % wanted
			fixture.find(wanted).pressed.emit()
			if state.snapshot() != before or fixture.screen.generator.state != generator_state:
				return "%s changed the run" % wanted
			if fixture.screen.redraws != redraws:
				return "%s redrew the screen" % wanted
		return "", true)


# --- Choices ---

func test_t19_both_failed_strike_choices() -> String:
	var expected := {
		"WaitItOut": "You hold fire. The signal remains on scope — unresolved.",
		"EmergencyCollapse": "EMERGENCY AUTHORIZATION — dimensional collapse initiated.",
	}
	for choice in expected:
		var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
			_put_plain_signal(fixture.state)
			fixture.screen.redraw()
			fixture.screen.generator.seed = Helpers.seed_for([ANY_CHANCE, STRIKE_MISS])
			var found := fixture.press("RelativisticStrike")
			if found != "":
				return found
			if fixture.shown_in("ActionsPanel") != ["EmergencyCollapse", "WaitItOut"]:
				return "after the miss %s are shown" % [fixture.shown_in("ActionsPanel")]
			if fixture.text("TurnLabel") != "Turn: 1":
				return "the miss ended the turn"
			found = fixture.press(choice)
			if found != "":
				return found
			if not fixture.log_under(1).has(expected[choice]):
				return "the log does not show the choice"
			# Far from every ending, so the run goes on.
			if fixture.text("TurnLabel") != "Turn: 2" or fixture.screen.game_over.visible:
				return "it did not lead to turn 2: %s" % _where(fixture.state)
			for old in expected:
				if fixture.find(old) != null:
					return "%s is still there" % old
			return "")
		if problem != "":
			return "%s: %s" % [choice, problem]
	return ""


# --- Internal security ---

## The turn that the teleport starts takes 0 or 1 from the 80 it leaves.
func test_t25_security_buttons() -> String:
	var seen := {}
	for teleport_seed in range(1, 21):
		var problem := _press_security_buttons(teleport_seed, seen)
		if problem != "":
			return "seed %d: %s" % [teleport_seed, problem]
	for stability in ["80%", "79%"]:
		if not seen.has(stability):
			return "never seen after the teleport: %s" % stability
	return "" if seen.size() == 2 else "after the teleport: %s" % [seen.keys()]


## Presses each button once, the teleport with the given seed, and adds the internal
## stability shown after it to seen.
func _press_security_buttons(teleport_seed: int, seen: Dictionary) -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var state := fixture.state
		_put_hunter(state)
		state.resources = 2000.0
		state.owned_upgrades[ADVANCED_DECOYS] = true
		state.owned_upgrades[TELEPORT] = true
		fixture.screen.redraw()
		# Button, texts, log line. All of them stand under turn 1, the teleport's too.
		var steps := [
			["Scramblers", {"ScramblersDetail": "75 res · level 1 / 3",
				"ResourcesLabel": "Resources: 1925 (+7)", "TurnLabel": "Turn: 1"},
				"Signal scramblers upgraded."],
			["SecretPolice", {"SecretPoliceDetail": "150 res · active",
				"InternalMeter/ValueLabel": "100%",
				"ResourcesLabel": "Resources: 1775 (+7)", "TurnLabel": "Turn: 1"},
				"Secret police established. Internal stability increased."],
			["RetrievalTeam", {"RetrievalTeamDetail": "50 res · 1 team",
				"ResourcesLabel": "Resources: 1758 (+7)", "TurnLabel": "Turn: 1"},
				"Retrieval team recovered materials worth 33 resources!"],
			["BuildDecoy", {"DecoyStatus": "Decoys: 1",
				"ResourcesLabel": "Resources: 1658 (+7)", "TurnLabel": "Turn: 1"},
				"Constructed one high-energy decoy."],
			# The new turn brings 7 resources.
			["EmergencyTeleport", {"DecoyStatus": "Decoys: 1",
				"ResourcesLabel": "Resources: 1415 (+7)", "TurnLabel": "Turn: 2"},
				"Emergency Teleport Activated! The Hunter has lost your trail, but the massive energy expenditure has destabilized your society."],
		]
		for step in steps:
			fixture.screen.generator.seed = teleport_seed if step[0] == "EmergencyTeleport" \
					else Helpers.seed_for([RETRIEVAL_FINDS, RETRIEVAL_33])
			var problem := fixture.press(step[0])
			if problem == "":
				problem = fixture.compare_texts(step[1])
			if problem != "":
				return "%s: %s" % [step[0], problem]
			if not fixture.log_under(1).has(step[2]):
				return "%s: the log does not show its line" % step[0]
		if fixture.screen.emergency_teleport.visible:
			return "the used teleport is still shown"
		seen[fixture.text("InternalMeter/ValueLabel")] = true
		return "")


func test_t26_retrieval_team_while_a_choice_waits() -> String:
	var modes := {
		"anomaly": [func(state: GameState): _put_anomaly(state, &"SPY_PROBE"),
			["Attack", "Ignore", "Contact"]],
		"failed-strike choice": [_put_failed_strike, ["EmergencyCollapse", "WaitItOut"]],
	}
	for mode in modes:
		var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
			modes[mode][0].call(fixture.state)
			fixture.screen.redraw()
			fixture.screen.generator.seed = Helpers.seed_for([RETRIEVAL_FINDS, RETRIEVAL_33])
			var found := fixture.press("RetrievalTeam")
			if found != "":
				return found
			if not fixture.log_under(1).has(
					"Retrieval team recovered materials worth 33 resources!"):
				return "the log does not show the team"
			if fixture.shown_in("ActionsPanel") != modes[mode][1]:
				return "%s are shown" % [fixture.shown_in("ActionsPanel")]
			for choice in modes[mode][1]:
				if not fixture.can_press(choice):
					return "%s cannot be pressed" % choice
			return fixture.compare_texts(
					{"ResourcesLabel": "Resources: 833 (+7)", "TurnLabel": "Turn: 1"}))
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


# --- Research ---

func test_t29_research_over_turns() -> String:
	return _on_screen(_rng(_ordinary_seed(4)), func(fixture: Fixture) -> String:
		var state := fixture.state
		state.resources = 370.0
		fixture.screen.redraw()
		# Each press and what the screen says after it.
		var steps := [
			["RELATIVISTIC_STRIKE_PRECISION", {"ResourcesLabel": "Resources: 290 (+7)"}],
			["RELATIVISTIC_STRIKE_LOGISTICS", {
				"ResourcesLabel": "Resources: 220 (+7)",
				"CurrentLabel": "Researching: Precision (0/3)", "QueueLabel": "Queue: Logistics",
				"RELATIVISTIC_STRIKE_PRECISION": "Precision · 80 res\nIn progress: 3 turns left",
				"RELATIVISTIC_STRIKE_LOGISTICS": "Logistics · 70 res\nQueued",
				"RELATIVISTIC_STRIKE_SILENT": "Silent · 200 res\nNeeds Precision"}],
			["DoNothing", {
				"CurrentLabel": "Researching: Precision (1/3)",
				"RELATIVISTIC_STRIKE_PRECISION": "Precision · 80 res\nIn progress: 2 turns left"}],
			["DoNothing", {
				"CurrentLabel": "Researching: Precision (2/3)",
				"RELATIVISTIC_STRIKE_PRECISION": "Precision · 80 res\nIn progress: 1 turn left"}],
			["DoNothing", {
				"TurnLabel": "Turn: 4", "ResourcesLabel": "Resources: 241 (+7)",
				"CurrentLabel": "Researching: Logistics (0/3)", "QueueLabel": "Queue: —",
				"RELATIVISTIC_STRIKE_PRECISION": "Precision · 80 res\nOwned"}],
		]
		for i in steps.size():
			var problem := fixture.press(steps[i][0])
			if problem == "":
				problem = fixture.compare_texts(steps[i][1])
			if problem != "":
				return "press %d: %s" % [i + 1, problem]
			if i == 1:
				for wanted in ["PRECISION", "LOGISTICS", "SILENT"]:
					if fixture.can_press("RELATIVISTIC_STRIKE_" + wanted):
						return "%s can be pressed after both are queued" % wanted

		for resources: float in [199.0, 200.0]:
			state.resources = resources
			fixture.screen.redraw()
			var problem := fixture.compare_texts({"RELATIVISTIC_STRIKE_SILENT": "Silent · 200 res"})
			if problem != "":
				return problem
			if fixture.can_press("RELATIVISTIC_STRIKE_SILENT") != (resources == 200.0):
				return "with %s resources Silent is wrongly enabled or disabled" % resources
		var problem := fixture.press("RELATIVISTIC_STRIKE_SILENT")
		if problem != "":
			return problem
		return fixture.compare_texts({"ResourcesLabel": "Resources: 0 (+7)", "QueueLabel": "Queue: Silent",
				"RELATIVISTIC_STRIKE_SILENT": "Silent · 200 res\nQueued"}))


## The ghost signal is investigated by a press, and New Game follows an ending.
func test_t30_ghost_project_and_new_game() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var special := fixture.screen.special_projects
		if special.is_visible_in_tree():
			return "Special Projects is shown at first"
		_put_anomaly(fixture.state, &"GHOST_SIGNAL")
		fixture.screen.redraw()
		var problem := fixture.press("Investigate")
		if problem == "":
			problem = fixture.compare_texts(
					{"UNIQUE_SIGNALS_DECODE_GHOST_SIGNAL": "Decode Ghost Signal · 50 res"})
		if problem != "":
			return problem
		if not special.is_visible_in_tree() or not fixture.can_press("UNIQUE_SIGNALS_DECODE_GHOST_SIGNAL"):
			return "the ghost project is not shown, or cannot be pressed"
		problem = _end_by_press(fixture)
		if problem == "":
			problem = fixture.press("NewGameButton")
		if problem != "":
			return problem
		return "Special Projects is still shown" if special.is_visible_in_tree() else "")


# --- Game over ---

func test_only_new_game_and_main_menu_after_an_ending() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		# Everything could be paid for, and a Hunter keeps the teleport on the screen.
		var state := fixture.state
		_put_hunter(state)
		state.owned_upgrades[ADVANCED_DECOYS] = true
		state.owned_upgrades[TELEPORT] = true
		state.resources = 5000.0
		state.detection = 100.0
		fixture.screen.redraw()
		var problem := fixture.press("DoNothing")
		if problem == "":
			problem = fixture.compare_texts({"GameOverTitle": "Detected"})
		if problem != "":
			return problem
		if fixture.enabled() != ["NewGameButton", "MainMenuButton"]:
			return "%s can be pressed" % [fixture.enabled()]
		for wanted in ["DoNothing", "EmergencyTeleport", "RELATIVISTIC_STRIKE_PRECISION"]:
			if not fixture.shown().has(wanted):
				return "%s is not shown" % wanted
		return "")


func test_t33_new_game_after_an_ending() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		_own_everything(fixture.state)
		var problem := _end_by_press(fixture)
		if problem != "":
			return problem
		if not fixture.screen.special_projects.is_visible_in_tree():
			return "Special Projects is not shown before New Game"
		var first_seed := _ordinary_seed()
		fixture.screen.generator.seed = first_seed
		problem = fixture.press("NewGameButton")
		if problem == "":
			problem = fixture.compare_texts(TURN_1_TEXTS)
		if problem != "":
			return problem
		if fixture.screen.game_over.visible or fixture.screen.main_menu_button.is_visible_in_tree():
			return "the message or Main Menu is still shown"
		if not fixture.can_press("FieldManualButton"):
			return "Field Manual cannot be pressed again"
		if fixture.log_lines() != PackedStringArray(["Turn 1", "Income: +7 res."]):
			return "the log shows %s" % [fixture.log_lines()]
		if fixture.shown_in("UpgradeTrees").size() != 15:
			return "%d upgrades are shown" % fixture.shown_in("UpgradeTrees").size()
		for wanted in fixture.shown_in("UpgradeTrees"):
			if fixture.text(wanted).contains("Owned"):
				return "%s says '%s'" % [wanted, fixture.text(wanted)]
		if fixture.shown_in("SecurityActions") != ["Scramblers", "SecretPolice", "RetrievalTeam"]:
			return "the security buttons are %s" % [fixture.shown_in("SecurityActions")]
		var other := Game.new(_rng(first_seed))
		other.new_game()
		return _compare(fixture, other))


## Title, text and log line of each ending (turn_and_endings.md R6).
const ENDINGS := {
	&"MISSION_COMPLETE": ["Mission Complete",
		"All catalogued latent threats in this sector have been neutralized. The forest is quiet — for now.",
		"VICTORY! All imminent threats neutralized."],
	&"DETECTED": ["Detected",
		"A superior civilization has fixed your coordinates. There is no second chance in the dark.",
		"DISASTER! A powerful civilization has detected you!"],
	&"UNIVERSE_COLLAPSE": ["Universe Collapse",
		"Too many dimensional wounds. Reality unraveled — everyone loses.",
		"UNIVERSE COLLAPSE TRIGGERED! Your actions have doomed everyone."],
	&"FIRST_CONTACT": ["First Contact",
		"The probe answered with peace. A coalition offers protection — your civilization survives by choosing hope over the chain of suspicion.",
		"FIRST CONTACT! The probe responds with a message of peace."],
	&"NEW_PATH": ["A New Path",
		"The tomb world's data core is yours. A fallen empire's knowledge redirects your civilization — the old mission ends here.",
		"A NEW PATH... Your teams retrieve the data core."],
}


## Each ending by a press, with the panel open before it where the signal allows that.
func test_t32_each_ending() -> String:
	# The state before the press, the button, and the action of Game it stands for.
	var cases := {
		&"MISSION_COMPLETE": [func(state: GameState):
			_put_plain_signal(state)
			state.current_signal.is_threat = true
			state.threats_remaining = 1, "RelativisticStrike",
			func(game: Game): game.use_weapon(&"RELATIVISTIC_STRIKE")],
		&"DETECTED": [func(state: GameState):
			_put_plain_signal(state)
			state.detection = 90.0, "SIMPLE",
			func(game: Game): game.submit_analyzer_answer(&"SIMPLE")],
		&"UNIVERSE_COLLAPSE": [func(state: GameState):
			_put_plain_signal(state)
			state.universe_stability = 5, "DimensionalCollapse",
			func(game: Game): game.use_weapon(&"DIMENSIONAL_COLLAPSE")],
		&"FIRST_CONTACT": [func(state: GameState): _put_anomaly(state, &"SPY_PROBE"), "Contact",
			func(game: Game): game.choose_anomaly(&"CONTACT")],
		&"NEW_PATH": [func(state: GameState): _put_anomaly(state, &"TOMB_WORLD"), "Investigate",
			func(game: Game): game.choose_anomaly(&"INVESTIGATE")],
	}
	for ending: StringName in ENDINGS:
		var problem := _on_screen(_rng(1), _reach_ending.bind(ending, cases[ending]))
		if problem != "":
			return "%s: %s" % [ending, problem]
	return ""


func _reach_ending(fixture: Fixture, ending: StringName, case: Array) -> String:
	var press_seed := -1
	for candidate in SEED_LIMIT:
		var trial := Game.new(_rng(1))
		trial.new_game()
		case[0].call(trial.state)
		trial.rng.seed = candidate
		case[2].call(trial)
		if trial.state.ending == ending:
			press_seed = candidate
			break
	if press_seed == -1:
		return "no seed leads to it"
	case[0].call(fixture.state)
	fixture.screen.redraw()
	var ordinary := _mode(fixture.state) == "ordinary signal"
	if ordinary != fixture.can_press("OpenAnalyzer"):
		return "the analyzer can be opened: %s" % (not ordinary)
	var problem := fixture.press("OpenAnalyzer") if ordinary else ""
	if problem == "":
		fixture.screen.generator.seed = press_seed
		problem = fixture.press(case[1])
	if problem == "":
		problem = fixture.compare_texts(
				{"GameOverTitle": ENDINGS[ending][0], "GameOverText": ENDINGS[ending][1]})
	if problem != "":
		return problem
	if not fixture.screen.game_over.is_visible_in_tree():
		return "the message is not shown"
	# Hidden buttons too.
	var enabled := fixture.buttons().filter(func(b): return not b.disabled)
	if enabled != [fixture.screen.new_game_button, fixture.screen.main_menu_button] \
			or fixture.enabled() != ["NewGameButton", "MainMenuButton"]:
		return "enabled are %s" % [enabled]
	if fixture.screen.open_analyzer.visible or fixture.screen.analyzer_panel.visible \
			or not fixture.screen.readout.is_visible_in_tree():
		return "the analyzer is still there, or the readout is not back"
	if not fixture.log_ends_with(fixture.state.turn, [ENDINGS[ending][2]]):
		return "the log shows %s" % [fixture.log_lines()]
	return ""


# --- The Main Menu button ---

## T68, and edge case 32: with this screen by itself, a second press sends a second signal.
func test_t68_main_menu_only_sends_its_signal() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		# A lambda cannot change a number outside it.
		var sent := []
		fixture.screen.main_menu_requested.connect(func(): sent.append(true))
		var button := fixture.screen.main_menu_button
		button.pressed.emit()
		if not sent.is_empty():
			return "it was sent during the run"
		var problem := _end_by_press(fixture)
		if problem != "":
			return problem
		# While it is shown but off nothing is sent either.
		button.disabled = true
		button.pressed.emit()
		button.disabled = false
		if not sent.is_empty():
			return "the disabled button sent it"
		var before := _picture(fixture)
		var redraws: int = fixture.screen.redraws
		for count in [1, 2]:
			problem = fixture.press("MainMenuButton")
			if problem != "":
				return problem
			if sent.size() != count:
				return "after press %d it was sent %d times" % [count, sent.size()]
			if _picture(fixture) != before or fixture.screen.redraws != redraws:
				return "the press changed the run or the screen, or redrew it"
		if not fixture.screen.game_over.is_visible_in_tree() \
				or fixture.enabled() != ["NewGameButton", "MainMenuButton"]:
			return "the message is gone, or enabled are %s" % [fixture.enabled()]
		fixture.screen.generator.seed = _ordinary_seed()
		problem = fixture.press("NewGameButton")
		if problem == "":
			problem = fixture.compare_texts(TURN_1_TEXTS)
		if problem != "":
			return problem
		if fixture.screen.game_over.visible \
				or fixture.log_lines() != PackedStringArray(["Turn 1", "Income: +7 res."]):
			return "something of the old run is left"
		button.pressed.emit()
		return "" if sent.size() == 2 else "New Game or the hidden button sent it", true)


## T68 with nobody listening.
func test_t68_main_menu_without_a_listener() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var problem := _end_by_press(fixture)
		var before := _picture(fixture)
		if problem == "":
			problem = fixture.press("MainMenuButton")
		if problem != "":
			return problem
		return "" if _picture(fixture) == before else "the press changed something")


## T62, the part of the Main Menu button.
func test_t62_main_menu_is_shown_only_after_an_ending() -> String:
	var modes := _modes()
	for mode: String in modes:
		var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
			var found := _enter_mode(fixture, mode, modes[mode])
			if found != "":
				return found
			if fixture.text("MainMenuButton") != "Main Menu":
				return "it says '%s'" % fixture.text("MainMenuButton")
			var over := mode.begins_with("game over")
			if fixture.screen.main_menu_button.is_visible_in_tree() != over \
					or fixture.can_press("MainMenuButton") != over:
				return "it is shown or enabled: %s" % (not over)
			return "")
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


## T69, the places of the two buttons.
func test_t69_places_of_the_two_buttons() -> String:
	for size in [Vector2(1280, 720), Vector2(1920, 1080)]:
		var fixture := Fixture.new(_rng(1))
		fixture.window.size = size
		var problem := _end_by_press(fixture)
		for frame in 3:
			await fixture.window.get_tree().process_frame
		var panel: Rect2 = fixture.find("GameOverPanel").get_global_rect()
		var left := fixture.screen.new_game_button.get_global_rect()
		var right := fixture.screen.main_menu_button.get_global_rect()
		fixture.close()
		if problem == "":
			if not panel.encloses(left) or not panel.encloses(right):
				problem = "%s or %s is outside the panel at %s" % [left, right, panel]
			elif left.position.y != right.position.y or left.size.y != right.size.y:
				problem = "%s and %s are not in one row" % [left, right]
			elif right.position.x - left.end.x != 16.0:
				problem = "there are %s between them, not 16" % (right.position.x - left.end.x)
			# One pixel, as positions are whole numbers.
			elif absf(left.merge(right).get_center().x - panel.get_center().x) > 1.0:
				problem = "%s and %s are not centred in %s" % [left, right, panel]
		if problem != "":
			return "%s: %s" % [size, problem]
	return ""


## T69, the code: the screen knows neither the music nor the launch scene.
func test_t69_code_names_neither_music_nor_app() -> String:
	var names := RegEx.create_from_string("\\b(MusicPlayer|App)\\b")
	if names.search("App.show()") == null or names.search("Append") != null:
		return "the check does not work"
	# Neither file has a # inside a string.
	var comments := RegEx.create_from_string("#[^\\n]*")
	for path in ["res://scripts/ui/main_screen.gd", "res://scripts/ui/play_screen.gd"]:
		var source := FileAccess.get_file_as_string(path)
		if source == "":
			return "cannot read %s" % path
		var found := names.search(comments.sub(source, "", true))
		if found != null:
			return "%s names %s" % [path, found.get_string()]
	return ""


# --- All modes ---

const ACTIONS := ["DoNothing", "QuantumSpy", "StealthProbe", "RelativisticStrike", "DimensionalCollapse"]
const IN_THE_PANEL := ["CloseAnalyzer", "NATURAL", "SIMPLE", "COMPLEX", "MATHEMATICAL", "BROADCAST",
	"REPEATING_ECHO"]
const SECURITY := ["Scramblers", "SecretPolice", "RetrievalTeam", "BuildDecoy"]
## With Advanced Decoys and Emergency Teleport owned and nothing else.
const UPGRADES_AVAILABLE := [
	"QUANTUM_SPY_LOGISTICS", "QUANTUM_SPY_ADVANCED", "STEALTH_PROBE_LOGISTICS",
	"STEALTH_PROBE_CLOAKED", "RELATIVISTIC_STRIKE_LOGISTICS", "RELATIVISTIC_STRIKE_PRECISION",
	"DIMENSIONAL_COLLAPSE_LOGISTICS", "DIMENSIONAL_COLLAPSE_VOID", "CORE_SYSTEMS_IMPROVED_CLOAKING",
]
const UPGRADES_OFF := [
	"QUANTUM_SPY_SINGULARITY", "STEALTH_PROBE_PHANTOM", "RELATIVISTIC_STRIKE_SILENT",
	"DIMENSIONAL_COLLAPSE_OBLIVION", "CORE_SYSTEMS_ADVANCED_DECOYS", "CORE_SYSTEMS_EMERGENCY_TELEPORT",
]


## The columns of R12: how the mode is made, whether the panel is opened, the buttons
## that are enabled and those that are shown but off, without the upgrades, Map and
## Field Manual.
func _modes() -> Dictionary:
	var over := func(put: Callable) -> Callable: return func(state: GameState):
		put.call(state)
		Endings.finish(state, &"DETECTED")
	var ghost := _put_anomaly.bind(&"GHOST_SIGNAL")
	return {
		"ordinary signal": [_put_plain_signal, false, ["OpenAnalyzer"] + ACTIONS + SECURITY, []],
		"ordinary signal, panel open": [_put_plain_signal, true,
				IN_THE_PANEL + ACTIONS + SECURITY, ["OpenAnalyzer"]],
		"ordinary signal, verified": [func(state: GameState):
			_put_plain_signal(state)
			state.analyzer_verified = true, false, ACTIONS + SECURITY, []],
		"ordinary signal, no attempts left": [func(state: GameState):
			_put_plain_signal(state)
			state.analyzer_attempts_left = 0, false, ACTIONS + SECURITY, []],
		"Hunter": [_put_hunter, false, ACTIONS + SECURITY + ["EmergencyTeleport"], []],
		"anomaly, ghost signal": [ghost, false, ["Investigate", "Ignore"] + SECURITY, []],
		"anomaly, spy probe": [_put_anomaly.bind(&"SPY_PROBE"), false,
				["Attack", "Ignore", "Contact"] + SECURITY, []],
		"anomaly, tomb world": [_put_anomaly.bind(&"TOMB_WORLD"), false,
				["Destroy", "Ignore", "Investigate"] + SECURITY, []],
		"anomaly, with a Hunter": [func(state: GameState):
			_put_anomaly(state, &"GHOST_SIGNAL")
			var waiting := state.active_event
			_put_hunter(state)
			state.active_event = waiting, false,
			["Investigate", "Ignore"] + SECURITY + ["EmergencyTeleport"], []],
		"failed-strike choice": [_put_failed_strike, false,
				["EmergencyCollapse", "WaitItOut"] + SECURITY, []],
		"game over": [over.call(_put_plain_signal), false, ["NewGameButton", "MainMenuButton"],
				ACTIONS + SECURITY],
		"game over, with a Hunter": [over.call(_put_hunter), false, ["NewGameButton", "MainMenuButton"],
				ACTIONS + SECURITY + ["EmergencyTeleport"]],
	}


## Puts the run in one of the modes, with ample resources, and draws it.
func _enter_mode(fixture: Fixture, mode: String, case: Array) -> String:
	fixture.state.owned_upgrades[ADVANCED_DECOYS] = true
	fixture.state.owned_upgrades[TELEPORT] = true
	case[0].call(fixture.state)
	fixture.state.resources = 5000.0
	fixture.screen.redraw()
	if _mode(fixture.state) != mode.get_slice(",", 0):
		return "the mode is %s" % _mode(fixture.state)
	return fixture.press("OpenAnalyzer") if case[1] else ""


func _sorted(names: Array) -> Array:
	var result := names.duplicate()
	result.sort()
	return result


func test_t34_buttons_in_each_mode() -> String:
	var modes := _modes()
	for mode: String in modes:
		var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
			var found := _enter_mode(fixture, mode, modes[mode])
			if found != "":
				return found
			var enabled: Array = modes[mode][2].duplicate()
			if not mode.begins_with("game over"):
				enabled += UPGRADES_AVAILABLE + ["MapButton", "FieldManualButton"]
			var shown: Array = modes[mode][2] + modes[mode][3] + UPGRADES_AVAILABLE + UPGRADES_OFF \
					+ ["MapButton", "FieldManualButton"]
			if _sorted(fixture.shown()) != _sorted(shown):
				return "shown are %s, not %s" % [_sorted(fixture.shown()), _sorted(shown)]
			if _sorted(fixture.enabled()) != _sorted(enabled):
				return "enabled are %s, not %s" % [_sorted(fixture.enabled()), _sorted(enabled)]
			return "")
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


## `pressed` emitted by code on every button that is hidden or disabled, in each mode. The
## hidden New Game would throw the run away.
func test_hidden_and_disabled_buttons_do_nothing_in_each_mode() -> String:
	var modes := _modes()
	for mode: String in modes:
		var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
			var found := _enter_mode(fixture, mode, modes[mode])
			if found != "":
				return found
			var before := _picture(fixture)
			var redraws: int = fixture.screen.redraws
			var tried := 0
			for button: BaseButton in fixture.buttons():
				if button.is_visible_in_tree() and not button.disabled:
					continue
				tried += 1
				button.pressed.emit()
				if _picture(fixture) != before:
					return "%s changed the run or the screen" % button.name
				if fixture.screen.redraws != redraws:
					return "%s redrew the screen" % button.name
			return "no button was hidden or disabled" if tried == 0 else "", true)
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


func test_hidden_new_game_keeps_a_run_in_progress() -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var problem := fixture.press_all(["DoNothing", "DoNothing", "DoNothing"])
		if problem == "":
			problem = fixture.compare_texts({"TurnLabel": "Turn: 4"})
		if problem != "":
			return problem
		if fixture.state.game_over or fixture.screen.new_game_button.is_visible_in_tree():
			return "New Game is offered during the run"
		var before := _picture(fixture)
		fixture.screen.new_game_button.pressed.emit()
		return "" if _picture(fixture) == before else "the hidden New Game changed the run")


## Everything a redraw could change by mistake: the run, its generator, every text and bar.
func _picture(fixture: Fixture) -> Array:
	var screen := fixture.screen
	return [fixture.state.snapshot(), screen.generator.state, fixture.texts_without_log(),
		screen.log_text.text, screen.scope.texts(), screen.spectrum.get_levels(),
		[screen.detection_bar.value, screen.universe_bar.value, screen.internal_bar.value],
		fixture.enabled(), screen.analyzer_panel.visible]


func test_t35_redraws_change_nothing() -> String:
	var modes := _modes()
	for mode: String in modes:
		var problem := _on_screen(_rng(1), func(fixture: Fixture) -> String:
			var found := _enter_mode(fixture, mode, modes[mode])
			if found != "":
				return found
			var scope := fixture.screen.scope
			scope.advance(0.5)
			var value := scope.scroll_value()
			var before := _picture(fixture)
			for i in 20:
				fixture.screen.redraw()
			if _picture(fixture) != before:
				return "20 redraws changed something"
			if scope.scroll_value() != value:
				return "the redraws moved the scope"
			for i in 20:
				scope.advance(0.05)
				fixture.screen.redraw()
			if _picture(fixture) != before:
				return "the moving scope changed something"
			var moves := not (mode.begins_with("game over") \
					or mode.begins_with("anomaly") and mode != "anomaly, with a Hunter")
			return "" if (scope.scroll_value() != value) == moves else "the scope moves: %s" % (not moves))
		if problem != "":
			return "%s: %s" % [mode, problem]
	return ""


# --- Whole runs ---

# SPEC GAP: T36 names seed 42, whose first signal is a spy probe that ends the run when it
# is ignored, so that run is one press long and never has an analyzer to open. It is played
# as the spec says, and after it seed 1, whose run is longer and must open the panel.
func test_t36_same_run_with_and_without_the_screen() -> String:
	var problem := _same_run_with_and_without_the_screen(42, false)
	return problem if problem != "" else _same_run_with_and_without_the_screen(1, true)


func _same_run_with_and_without_the_screen(run_seed: int, must_open: bool) -> String:
	return _on_screen(_rng(run_seed), func(fixture: Fixture) -> String:
		var other := Game.new(_rng(run_seed))
		other.new_game()
		var pressed := []
		var opened := 0
		while pressed.size() < 30 and not fixture.state.game_over:
			var where := _where(fixture.state)
			var problem := _press_policy(fixture, pressed)
			if problem == "":
				for i in 5:
					fixture.screen.redraw()
				fixture.screen.scope.advance(0.05)
				if fixture.can_press("OpenAnalyzer"):
					problem = fixture.press_all(["OpenAnalyzer", "CloseAnalyzer"])
					opened += 1
			if problem == "":
				_act_policy(other, pressed.back())
				problem = _compare(fixture, other)
			if problem != "":
				return "press %d, %s: %s" % [pressed.size(), where, problem]
		if must_open and (opened == 0 or fixture.screen.scope.scroll_value() == 0.0):
			return "the analyzer was opened %d times, the scope is at %s" % [
					opened, fixture.screen.scope.scroll_value()]
		return "")


func test_t37_run_to_an_ending_and_again() -> String:
	var ends := []
	for with_panel: bool in [false, true]:
		var problem := _run_to_an_ending(with_panel, ends)
		if problem != "":
			return "opening the panel: %s: %s" % [with_panel, problem]
	return "" if ends[0] == ends[1] else "opening the panel changed the run"


## Puts the run's snapshot and its generator's state at the end in `ends`.
func _run_to_an_ending(with_panel: bool, ends: Array) -> String:
	return _on_screen(_rng(1), func(fixture: Fixture) -> String:
		var opened := false
		var pressed := []
		while not fixture.state.game_over:
			if pressed.size() >= 500:
				return "not over after 500 presses: %s" % _where(fixture.state)
			var where := _where(fixture.state)
			var problem := ""
			if with_panel and fixture.can_press("OpenAnalyzer"):
				problem = fixture.press("OpenAnalyzer")
				opened = true
			if problem == "":
				problem = _press_policy(fixture, pressed)
			if problem != "":
				return "%s: %s" % [where, problem]
		if not fixture.screen.game_over.is_visible_in_tree() or fixture.text("GameOverTitle") == "":
			return "no message at the end: %s" % _where(fixture.state)
		if fixture.enabled() != ["NewGameButton", "MainMenuButton"]:
			return "at the end enabled are %s" % [fixture.enabled()]
		if opened != with_panel or fixture.screen.analyzer_panel.visible:
			return "the panel was never opened, or is still open at the end"
		ends.append([fixture.state.snapshot(), fixture.screen.generator.state])
		var problem := fixture.press("NewGameButton")
		if problem != "":
			return "%s: %s" % [_where(fixture.state), problem]
		if fixture.screen.game_over.visible or fixture.text("TurnLabel") != "Turn: 1":
			return "after New Game: '%s', %s" % [fixture.text("TurnLabel"), _where(fixture.state)]
		if fixture.screen.analyzer_panel.visible:
			return "the panel is open after New Game"
		return "")
