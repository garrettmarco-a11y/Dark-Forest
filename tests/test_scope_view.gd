extends RefCounted
## Tests of scripts/ui/scope_view.gd, and of the code of both scope files: T11 to T19, T21 to
## T23 and T26 to T28 of hub/specs/scope.md, whose numbers these are. The scope stands alone in a window here;
## no test uses the main screen.
## T20 is about the layout scene and is in test_main_screen_layout.gd.

const TYPES: Array[StringName] = [
	&"NATURAL", &"SIMPLE", &"COMPLEX", &"MATHEMATICAL", &"BROADCAST", &"REPEATING_ECHO",
]
const TYPE_NAMES: Array[String] = [
	"Natural phenomena", "Simple repeating pattern", "Complex modulation",
	"Mathematical sequences", "Directed broadcast", "Repeating Echo",
]
const PHASES: Array[StringName] = [&"BLUE_SHIFT", &"RED_SHIFT", &"NEUTRAL", &"ANOMALOUS"]
const LONGEST_LABEL := "◀◀ BLUE SHIFT · APPROACHING"
const HUNTER_LABEL := "◀◀ HOSTILE TRACK"
const STANDBY_TEXTS: Array[String] = ["— STANDBY —", "NEAR", "FAR", "Awaiting signal…"]
const SEED_LIMIT := 5000
## Enough for a Hunter to come, and not enough to end the run.
const HUNTER_DETECTION := 60.0

const SOURCES: Array[String] = ["res://scripts/ui/scope_trace.gd", "res://scripts/ui/scope_view.gd"]
## Good enough for these two files, which have no string of several lines and no
## escaped quote.
const STRING_OR_COMMENT := "\"[^\"\\n]*\"|#[^\\n]*"
const FORBIDDEN := "(?<!\\w)(?:randf|randi|randf_range|randi_range|randfn|rand_weighted" \
		+ "|rand_from_seed|randomize|seed|set_seed|pick_random|shuffle|hash)\\s*\\(" \
		+ "|RandomNumberGenerator|FastNoiseLite|get_instance_id"


# --- Helpers ---

## A scope of 375x157 in the window, which moves only when a test calls advance().
func _open() -> ScopeView:
	var view := ScopeView.new()
	view.size = Vector2(375, 157)
	(Engine.get_main_loop() as SceneTree).root.add_child(view)
	# Only now: Godot starts _process when a node enters the tree.
	view.set_process(false)
	return view


func _signal(phase := &"NEUTRAL", type := &"COMPLEX", distance := 42) -> SignalData:
	var result := SignalData.new()
	result.phase = phase
	result.signal_type = type
	result.source = &"HABITABLE_PLANET"
	result.distance = distance
	result.range_error = 3
	return result


func _hunter(phase := &"NEUTRAL", type := &"COMPLEX") -> SignalData:
	var result := _signal(phase, type)
	result.is_hunter = true
	return result


## The height of a signal's trace, with its own seed and factors.
func _height(target: SignalData, position: float, time: float) -> float:
	var factors := ScopeTrace.variation_for(target)
	return ScopeTrace.height(target.signal_type, target.phase, ScopeTrace.seed_for(target),
			position, time, factors["frequency"], factors["amplitude"], factors["shift"])


func _run(view: ScopeView, seconds: float, frames_per_second := 60) -> void:
	for i in roundi(seconds * frames_per_second):
		view.advance(1.0 / frames_per_second)


func _rng(seed_value: int) -> RandomNumberGenerator:
	var result := RandomNumberGenerator.new()
	result.seed = seed_value
	return result


## A game on turn 1 with an ordinary signal, or null.
func _ordinary_game() -> Game:
	for candidate in SEED_LIMIT:
		var game := Game.new(_rng(candidate))
		game.new_game()
		if game.state.active_event == null and not game.state.game_over:
			return game
	return null


func _show(view: ScopeView, game: Game) -> void:
	view.show_signal(game.state.current_signal, game.state.game_over)


## Everything about the scope that a player can see.
func _looks(view: ScopeView) -> Array:
	return [view.texts(), view.trace_points(), view.marker(), view.scroll_value()]


## Returns "" or what is shown although the scope should be on standby.
func _standby_problem(view: ScopeView) -> String:
	if view.texts() != STANDBY_TEXTS:
		return "the texts are %s" % [view.texts()]
	if not view.trace_points().is_empty():
		return "there is a trace"
	return "" if view.marker().is_empty() else "there is a marker"


# --- T11: the layout ---

func test_t11_everything_fits() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var font := tree.root.get_theme_default_font()
	for width in [300, 640, 1280]:
		for height in range(100, 401):
			for distance in [1, 50, 100]:
				var places := ScopeView.layout(Vector2(width, height), distance)
				var where := "%dx%d, distance %d: " % [width, height, distance]
				var trace: Rect2 = places["trace_area"]
				var marker := Rect2(places["marker_center"], Vector2.ZERO).grow(5)
				var parts := {
					"label": places["label_box"], "trace": trace, "marker": marker,
					"rail texts": places["rail_text_box"],
				}
				var names := parts.keys()
				for i in names.size():
					if not Rect2(0, 0, width, height).encloses(parts[names[i]]):
						return where + "the %s is not inside" % names[i]
					for j in range(i + 1, names.size()):
						if parts[names[i]].intersects(parts[names[j]]):
							return where + "%s and %s overlap" % [names[i], names[j]]
				var reach: float = places["trace_reach"] + 2
				if places["trace_middle"] - reach < trace.position.y \
						or places["trace_middle"] + reach > trace.end.y:
					return where + "the trace leaves its area"
				if places["label_box"].size.y < font.get_height(12) \
						or places["rail_text_box"].size.y < font.get_height(11):
					return where + "a text is higher than its box"
	return ""


func test_t11_fixed_places() -> String:
	# Height, bottom of the trace area, middle, reach.
	for row in [[100, 68, 46, 19.8], [130, 98, 61, 33.3], [160, 128, 76, 46.8], [300, 268, 146, 109.8]]:
		var places := ScopeView.layout(Vector2(640, row[0]), 50)
		if places["trace_area"] != Rect2(0, 24, 640, row[1] - 24) \
				or not is_equal_approx(places["trace_middle"], row[2]) \
				or not is_equal_approx(places["trace_reach"], row[3]):
			return "height %d: %s" % [row[0], places]
		if places["label_box"] != Rect2(8, 4, 624, 18) \
				or places["rail_start"] != Vector2(24, row[0] - 24) \
				or places["rail_end"] != Vector2(616, row[0] - 24) \
				or places["rail_text_box"] != Rect2(24, row[0] - 17, 592, 16) \
				or not places["marker_center"].is_equal_approx(Vector2(320, row[0] - 24)):
			return "height %d: %s" % [row[0], places]
	return ""


func test_t11_texts_fit_at_the_smallest_width() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var font := tree.root.get_theme_default_font()
	var places := ScopeView.layout(Vector2(300, 100), 100)
	var width := func(text: String, font_size: int) -> float:
		return font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	if width.call(LONGEST_LABEL, 12) > places["label_box"].size.x:
		return "the longest label does not fit"
	# The middle text leaves the same room on both sides.
	var side: float = (places["rail_text_box"].size.x - width.call("~100 ly", 11)) / 2
	if maxf(width.call("NEAR", 11), width.call("FAR", 11)) >= side:
		return "the texts under the rail touch"
	return ""


# --- R10: the points of the trace ---

func test_r10_trace_points() -> String:
	var view := _open()
	var problem := ""
	view.show_signal(_signal(&"RED_SHIFT", &"NATURAL"), false)
	_run(view, 1)
	# Width, step.
	for case in [[300, 2], [375, 2], [640, 2], [1280, 3], [1601, 4]]:
		view.size = Vector2(case[0], 160)
		var points := view.trace_points()
		if points[0].x != 0 or points[-1].x != case[0] or points.size() != ceili(1.0 * case[0] / case[1]) + 1:
			problem = "width %d: %d points from %s to %s" % [case[0], points.size(), points[0], points[-1]]
		for i in points.size():
			var x := minf(i * case[1], case[0])
			# Seed 9341: 41 + 800 + 8500. The shares of R15 are 17, 81 and 11. A positive
			# height goes up.
			var y := 76 - 46.8 * ScopeTrace.height(
					&"NATURAL", &"RED_SHIFT", 9341, x / case[0], view.scroll_value(),
					0.75 + 0.5 * 17 / 99, 0.7 + 0.3 * 81 / 99, 0.11)
			if problem == "" and not points[i].is_equal_approx(Vector2(x, y)):
				problem = "width %d: point %d is %s, not %s" % [case[0], i, points[i], Vector2(x, y)]
	view.free()
	return problem


# --- T12 to T15: movement ---

func test_t12_same_speed_at_any_frame_rate() -> String:
	var speeds := {
		&"BLUE_SHIFT": 0.969697, &"RED_SHIFT": -0.848485, &"NEUTRAL": 0.545455, &"ANOMALOUS": 0.666667,
	}
	for phase: StringName in speeds:
		for is_hunter in [false, true]:
			var speed: float = speeds[phase] * (1.35 if is_hunter else 1.0)
			for frames_per_second in [30, 60, 144]:
				var view := _open()
				view.show_signal(_hunter(phase) if is_hunter else _signal(phase), false)
				_run(view, 3, frames_per_second)
				var value := view.scroll_value()
				view.free()
				if value * signf(speed) < 2.967 * absf(speed) - 0.0001 \
						or value * signf(speed) > 3 * absf(speed) + 0.0001:
					return "%s, Hunter %s, %d frames a second: %f after 3 seconds" % [
							phase, is_hunter, frames_per_second, value]
	return ""


## R6: at most one step a frame, and none before 0.033 seconds have passed.
func test_t12_steps() -> String:
	var view := _open()
	view.show_signal(_signal(&"BLUE_SHIFT"), false)
	view.advance(0.02)
	var early := view.scroll_value()
	view.advance(0.02)
	var after_two := view.scroll_value()
	view.advance(2.0)
	var after_pause := view.scroll_value()
	view.free()
	if early != 0.0:
		return "it moved after 0.02 seconds"
	if absf(after_two - 0.04 * 0.969697) > 0.0001:
		return "after 0.04 seconds it is at %f" % after_two
	return "" if absf(after_pause - 2.04 * 0.969697) < 0.0001 else "after a pause it is at %f" % after_pause


func test_t13_same_signal_again_then_another() -> String:
	var view := _open()
	var first := _signal(&"BLUE_SHIFT", &"NATURAL")
	view.show_signal(first, false)
	_run(view, 1)
	var before := _looks(view)
	view.show_signal(first, false)
	var again := _looks(view)
	var second := _signal(&"RED_SHIFT", &"NATURAL", 80)
	view.show_signal(second, false)
	var after := _looks(view)
	var places := ScopeView.layout(view.size, 80)
	var expected_start: float = places["trace_middle"] - places["trace_reach"] * _height(
			second, 0.0, view.scroll_value())
	view.free()
	if before[3] == 0.0:
		return "it did not move in the first second"
	if again != before:
		return "the same signal again changed what is seen"
	if after[3] != before[3]:
		return "the new signal moved the scroll value from %f to %f" % [before[3], after[3]]
	if after[0] != (["RED SHIFT · RECEEDING ▶▶", "NEAR", "FAR", "~80 ly"] as Array[String]):
		return "the new signal's texts are %s" % [after[0]]
	if after[2]["color"] != Color8(90, 210, 120):
		return "the marker is still the old signal's"
	return "" if is_equal_approx(after[1][0].y, expected_start) else "the trace is not the new signal's"


func test_t14_when_it_moves() -> String:
	var game := _ordinary_game()
	if game == null:
		return "no seed found"
	var view := _open()
	var problems := []
	var moved := func() -> bool:
		_show(view, game)
		var before := view.scroll_value()
		_run(view, 1)
		return view.scroll_value() != before

	if not moved.call():
		problems.append("it stands still with an ordinary signal")
	game.state.failure_choice_pending = true
	game.state.failed_weapon = &"RELATIVISTIC_STRIKE"
	if not moved.call():
		problems.append("it stands still while a failed-strike choice waits")
	game.state.failure_choice_pending = false

	var shown := _looks(view)
	Endings.finish(game.state, &"DETECTED")
	if moved.call():
		problems.append("it moves after the game is over")
	if _looks(view) != shown:
		problems.append("the last signal is not shown any more after the game is over")

	# New Game on the same generator, until turn 1 has an ordinary signal.
	game.new_game()
	while game.state.active_event != null:
		game.new_game()
	if not moved.call():
		problems.append("it stands still after New Game")

	Anomalies.arrive(game.state, Anomalies.create(&"SPY_PROBE", _rng(1)))
	if moved.call():
		problems.append("it moves on standby")
	view.show_signal(_signal(), false)
	view.hide()
	var hidden_at := view.scroll_value()
	_run(view, 1)
	if view.scroll_value() != hidden_at:
		problems.append("it moves while hidden")
	view.free()
	return "; ".join(problems)


## R6 and R12: about 30 redraws a second, none on standby. Waits for real frames, in
## which the view also draws, so an error in its drawing fails this test.
func test_t14_when_it_redraws() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var view := _open()
	var draws := [0]
	view.draw.connect(func(): draws[0] += 1)
	var problems := []
	# What is done, and the redraws that follow.
	for case in [
		["being opened", func(): pass, 1],
		["a frame on standby", view.advance.bind(1.0), 0],
		["a new signal", view.show_signal.bind(_signal(), false), 1],
		["a short frame", view.advance.bind(0.02), 0],
		["a step", view.advance.bind(0.02), 1],
		["the end of the game", view.show_signal.bind(_signal(), true), 1],
		["a frame after the game", view.advance.bind(1.0), 0],
	]:
		draws[0] = 0
		case[1].call()
		await tree.process_frame
		await tree.process_frame
		if draws[0] != case[2]:
			problems.append("%d redraws after %s, not %d" % [draws[0], case[0], case[2]])
	view.free()
	return "; ".join(problems)


## _process does what advance() does, and showing a signal does not start it again.
func test_t14_process() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var view := _open()
	view.show_signal(_signal(), false)
	await tree.process_frame
	await tree.process_frame
	var stopped := view.scroll_value() == 0.0 and not view.is_processing()
	view._process(0.5)
	var value := view.scroll_value()
	view.free()
	if not stopped:
		return "showing a signal started a stopped scope"
	return "" if absf(value - 0.5 * 0.545455) < 0.0001 else "_process(0.5) moved it to %f" % value


func test_t15_the_game_is_untouched() -> String:
	var game := _ordinary_game()
	if game == null:
		return "no seed found"
	var state := game.state
	var before := state.snapshot()
	var rng_state := game.rng.state
	var log_size := state.log_entries.size()
	var target: SignalData = state.current_signal
	var seed_value := ScopeTrace.seed_for(target)
	ScopeTrace.height(target.signal_type, target.phase, seed_value, 0.3, 1.0)
	ScopeTrace.variation_for(target)
	_height(target, 0.3, 1.0)
	ScopeTrace.example_signal(target.signal_type, target.phase)
	ScopeTrace.noise(0.3, seed_value, 1.0)
	ScopeTrace.theme(target.phase, target.is_hunter)
	ScopeTrace.theme_for(target)
	ScopeTrace.is_standby(target)
	ScopeTrace.marker_color(target.distance)
	ScopeTrace.marker_fraction(target.distance)
	var view := _open()
	for i in 100:
		_show(view, game)
		view.advance(1.0 / 60)
		view.texts()
		view.trace_points()
		view.marker()
	var moved := view.scroll_value() != 0.0
	view.free()
	if not moved:
		return "the scope did not move"
	if state.snapshot() != before:
		return "the snapshot changed"
	if game.rng.state != rng_state:
		return "the generator was used"
	return "" if state.log_entries.size() == log_size else "there is a new log line"


# --- T16: the source files ---

func _forbidden_calls(text: String) -> Array:
	var code := RegEx.create_from_string(STRING_OR_COMMENT).sub(text, "\"\"", true)
	return RegEx.create_from_string(FORBIDDEN).search_all(code).map(
			func(found): return found.get_string())


func test_t16_no_chance_in_the_source() -> String:
	for path in SOURCES:
		var text := FileAccess.get_file_as_string(path)
		if text == "":
			return "cannot read %s" % path
		var found := _forbidden_calls(text)
		if not found.is_empty():
			return "%s has %s" % [path, found]
	# The factors of R15 are worked out in a file that was read.
	if not FileAccess.get_file_as_string(SOURCES[0]).contains("\nstatic func variation_for("):
		return "variation_for is not in %s" % SOURCES[0]
	return ""


func test_t16_check_finds_what_it_should() -> String:
	for text in [
		"var a := randf()", "rng.randi_range(1, 2)", "seed(7)", "var a = list.pick_random()",
		"list.shuffle ()", "RandomNumberGenerator.new()", "var a := hash(b)", "a.get_instance_id()",
		"var a := \"#\" + str(randi())",
	]:
		if _forbidden_calls(text).is_empty():
			return "it does not find '%s'" % text
	for text in ["# randf()", "var a := \"randf()\"", "seed_for(target)", "var seed_value := 1"]:
		if not _forbidden_calls(text).is_empty():
			return "it finds something in '%s'" % text
	return ""


# --- T17 and T18: a Hunter in play ---

## A game whose turn 2 brought a Hunter, with an anomaly or without. Null if no seed
## up to the limit does.
func _game_with_hunter(with_anomaly: bool, first_seed := 0) -> Array:
	for candidate in range(first_seed, SEED_LIMIT):
		var game := Game.new(_rng(candidate))
		game.new_game()
		if game.state.active_event != null:
			continue
		game.state.detection = HUNTER_DETECTION
		game.take_no_action()
		if game.state.hunter_active and not game.state.game_over \
				and (game.state.active_event != null) == with_anomaly:
			return [game, candidate]
	return []


func test_t17_hunter_on_an_anomalys_turn() -> String:
	var first_seed := 0
	while true:
		var found := _game_with_hunter(true, first_seed)
		if found.is_empty():
			return "no seed found"
		first_seed = found[1] + 1
		var game: Game = found[0]
		var view := _open()
		_show(view, game)
		var texts := view.texts()
		var points := view.trace_points()
		var hunter := game.state.current_signal
		var seed_value := ScopeTrace.seed_for(hunter)
		game.choose_anomaly(&"IGNORE")
		_show(view, game)
		var next_texts := view.texts()
		var next_points := view.trace_points()
		view.free()
		if texts[0] != HUNTER_LABEL or points.is_empty():
			return "the Hunter is not shown while the anomaly waits: %s" % [texts]
		# Ignoring the spy probe can end the run. Then another seed is tried.
		if game.state.game_over:
			continue
		if game.state.turn != 3 or game.state.current_signal != hunter:
			return "the next turn does not have the same Hunter"
		if ScopeTrace.seed_for(game.state.current_signal) != seed_value:
			return "the Hunter's seed changed"
		if next_texts != texts or next_points != points:
			return "the Hunter looks different on the next turn"
		return ""
	return ""


func test_t18_hunter_stays_the_same() -> String:
	var found := _game_with_hunter(false)
	if found.is_empty():
		return "no seed found"
	var game: Game = found[0]
	var view := _open()
	var first := []
	var turns := 0
	var problem := ""
	while problem == "":
		var state := game.state
		_show(view, game)
		var target: SignalData = state.current_signal
		var seed_value := ScopeTrace.seed_for(target)
		# The position and time of case A of T1.
		var now := [seed_value, ScopeTrace.variation_for(target), ScopeTrace.theme_for(target),
				_looks(view), _height(target, 0.2, 0.0)]
		turns += 1
		if first.is_empty():
			first = now
		if now != first or view.texts()[0] != HUNTER_LABEL:
			problem = "turn %d of the Hunter differs from its first" % turns
		elif state.hunter_turns_remaining == 1:
			break
		else:
			# So that nothing but the countdown can end the run.
			state.internal_stability = 80
			game.take_no_action()
			if state.game_over or not state.hunter_active:
				problem = "the run ended after %d turns of the Hunter" % turns
	view.free()
	if problem == "" and turns != 10:
		problem = "the Hunter was there for %d turns, not 10" % turns
	return problem


# --- T19: nothing names the modulation ---

func test_t19_nothing_names_the_modulation() -> String:
	var view := _open()
	var problem := ""
	for make: Callable in [_signal, _hunter]:
		for phase in PHASES:
			var first := []
			for type in TYPES:
				var target: SignalData = make.call(phase, type)
				view.show_signal(target, false)
				var texts: Array = view.texts() + [view.tooltip_text, view.accessibility_name,
						view.accessibility_description]
				for text: String in texts:
					for word in TYPE_NAMES + TYPES.map(func(id): return String(id)):
						if text.to_lower().contains(word.to_lower()):
							problem = "%s: '%s' names it" % [type, text]
				var seen := [texts, view._text_items(), ScopeTrace.theme_for(target), view.marker(),
						ScopeView.layout(view.size, target.distance)]
				if first.is_empty():
					first = seen
				if seen != first:
					problem = "%s, %s differs in more than the trace" % [phase, type]
	view.free()
	return problem


# --- Standby, and the rest of the view ---

func test_never_given_a_signal_is_standby() -> String:
	var view := _open()
	var problem := _standby_problem(view)
	_run(view, 1)
	if problem == "":
		problem = _standby_problem(view)
	if problem == "" and view.scroll_value() != 0.0:
		problem = "it moves"
	view.free()
	return problem


## R8: no signal and an anomaly look the same, also after a signal was there.
func test_back_to_standby() -> String:
	var view := _open()
	var problem := ""
	for next: SignalData in [
		null, Anomalies.create(&"GHOST_SIGNAL", _rng(1)), Anomalies.create(&"SPY_PROBE", _rng(1)),
		Anomalies.create(&"TOMB_WORLD", _rng(1)),
	]:
		view.show_signal(_signal(), false)
		if view.trace_points().is_empty() or view.marker().is_empty() or view.texts()[3] != "~42 ly":
			problem = "the signal is not shown"
		view.show_signal(next, false)
		if problem == "":
			problem = _standby_problem(view)
	view.free()
	return problem


func test_only_to_be_looked_at() -> String:
	var view := _open()
	var problem := ""
	if view.mouse_filter != Control.MOUSE_FILTER_IGNORE or view.focus_mode != Control.FOCUS_NONE:
		problem = "it takes input"
	elif view.tooltip_text != "":
		problem = "it has a tooltip"
	elif not view.clip_contents:
		problem = "it can draw outside its rectangle"
	elif view.get_combined_minimum_size() != Vector2(300, 100):
		problem = "its smallest size is %s" % view.get_combined_minimum_size()
	view.free()
	return problem


# --- T21 to T23, T26 and T27: the trace alone ---

func _open_trace_only() -> ScopeView:
	var view := _open()
	view.trace_only = true
	return view


## Returns "" or how the trace differs from the shape of this signal at the present
## scroll value, for a middle and a reach.
func _trace_problem(view: ScopeView, target: SignalData, middle: float, reach: float) -> String:
	var points := view.trace_points()
	if points.is_empty():
		return "there is no trace"
	for point in points:
		var expected := _height(target, point.x / view.size.x, view.scroll_value())
		var value := (middle - point.y) / reach
		if absf(value - expected) > 0.0001:
			return "at x = %s the height is %f, not %f" % [point.x, value, expected]
	return ""


func test_t21_trace_only_layout() -> String:
	for width in [300, 640, 1280]:
		for height in range(100, 401) + [720, 1080]:
			var first := {}
			for distance in [1, 50, 100]:
				var places := ScopeView.layout(Vector2(width, height), distance, true)
				var where := "%dx%d, distance %d: " % [width, height, distance]
				if places.size() != 3 or not places.has_all(["trace_area", "trace_middle", "trace_reach"]):
					return where + "the places are %s" % [places.keys()]
				if places["trace_area"] != Rect2(0, 0, width, height):
					return where + "the trace area is %s" % places["trace_area"]
				var reach: float = places["trace_reach"] + 2
				if places["trace_middle"] - reach < 0 or places["trace_middle"] + reach > height:
					return where + "the trace leaves the view"
				if first.is_empty():
					first = places
				if places != first:
					return where + "the distance changes the places"
	return ""


func test_t21_trace_only_fixed_places() -> String:
	# Height, middle, reach.
	for row in [[100, 50, 45], [130, 65, 58.5], [160, 80, 72], [300, 150, 135], [720, 360, 324]]:
		var places := ScopeView.layout(Vector2(640, row[0]), 50, true)
		if not is_equal_approx(places["trace_middle"], row[1]) \
				or not is_equal_approx(places["trace_reach"], row[2]):
			return "height %d: %s" % [row[0], places]
	return ""


func test_t22_trace_only_has_no_text() -> String:
	var with_trace: Array[SignalData] = []
	for type in TYPES:
		for phase in PHASES:
			with_trace.append(_signal(phase, type))
		with_trace.append(_hunter(&"NEUTRAL", type))
	var without_trace: Array[SignalData] = [null]
	for type: StringName in [&"GHOST_SIGNAL", &"SPY_PROBE", &"TOMB_WORLD"]:
		without_trace.append(Anomalies.create(type, _rng(1)))
	var view := _open_trace_only()
	var problem := ""
	for target: SignalData in with_trace + without_trace:
		for game_over in [false, true]:
			view.show_signal(target, game_over)
			var what := "%s, game over %s: " % [target.to_dict() if target != null else {}, game_over]
			if not view.texts().is_empty():
				problem = what + "the texts are %s" % [view.texts()]
			elif not view.marker().is_empty():
				problem = what + "there is a marker"
			elif view.tooltip_text != "" or view.accessibility_name != "":
				problem = what + "it has a tooltip or an accessible name"
			elif view.trace_points().is_empty() != without_trace.has(target):
				problem = what + "%d trace points" % view.trace_points().size()
	view.free()
	return problem


func test_t23_same_trace_with_and_without_text() -> String:
	var targets: Array[SignalData] = [_hunter()]
	for type in TYPES:
		targets.append(_signal(&"NEUTRAL", type))
		targets.append(_signal(&"RED_SHIFT", type))
	for target in targets:
		var ordinary := _open()
		var alone := _open_trace_only()
		for view: ScopeView in [ordinary, alone]:
			view.size = Vector2(640, 160)
			view.show_signal(target, false)
			_run(view, 1)
		var xs := Array(ordinary.trace_points()).map(func(point): return point.x)
		var problem := ""
		if ordinary.scroll_value() == 0.0 or ordinary.scroll_value() != alone.scroll_value():
			problem = "scroll values %f and %f" % [ordinary.scroll_value(), alone.scroll_value()]
		elif xs != Array(alone.trace_points()).map(func(point): return point.x):
			problem = "the points are not at the same x"
		else:
			problem = _trace_problem(ordinary, target, 76, 46.8)
			if problem == "":
				problem = _trace_problem(alone, target, 80, 72)
		ordinary.free()
		alone.free()
		if problem != "":
			return "%s, %s, Hunter %s: %s" % [
					target.signal_type, target.phase, target.is_hunter, problem]
	return ""


## R13: the signal alone decides whether its trace is varied, not trace_only.
func test_r13_trace_only_does_not_decide_the_variation() -> String:
	var real := _signal(&"NEUTRAL", &"SIMPLE", 50)
	real.source = &"NEUTRON_STAR"
	var example := ScopeTrace.example_signal(&"SIMPLE", &"NEUTRAL")
	var view := _open()
	view.size = Vector2(640, 160)
	var problem := ""
	# Whether the trace is alone, its middle and its reach.
	for case in [[false, 76, 46.8], [true, 80, 72]]:
		view.trace_only = case[0]
		# The highest point: 0.85, and for the real signal 0.85 * 0.969697.
		for pair in [[example, 0.85], [real, 0.824242]]:
			view.show_signal(pair[0], false)
			var highest := 0.0
			for point in view.trace_points():
				highest = maxf(highest, (case[1] - point.y) / case[2])
			if absf(highest - pair[1]) > 0.0001:
				problem = "trace_only %s: the pulses are %f high, not %f" % [case[0], highest, pair[1]]
	view.free()
	return problem


func test_t26_trace_only_movement() -> String:
	var view := _open_trace_only()
	view.size = Vector2(640, 160)
	var problems := []
	var natural := ScopeTrace.example_signal(&"NATURAL", &"NEUTRAL")
	var simple := ScopeTrace.example_signal(&"SIMPLE", &"NEUTRAL")
	view.show_signal(natural, false)
	_run(view, 1)
	var first := view.scroll_value()
	if first < 0.967 * 0.545455 - 0.0001 or first > 0.545455 + 0.0001:
		problems.append("after a second it is at %f" % first)

	view.show_signal(simple, false)
	if view.scroll_value() != first:
		problems.append("the second signal moved the scroll value")
	var problem := _trace_problem(view, simple, 80, 72)
	if problem != "":
		problems.append("the second signal is not there at once: " + problem)
	_run(view, 1)
	var second := view.scroll_value()
	if second - first < 0.967 * 0.545455 - 0.0001 or second - first > 1.033 * 0.545455 + 0.0001:
		problems.append("it went from %f to %f in the next second" % [first, second])

	view.show_signal(simple, true)
	_run(view, 1)
	if view.scroll_value() != second:
		problems.append("it moves after the game is over")
	view.show_signal(null, false)
	_run(view, 1)
	if view.scroll_value() != second:
		problems.append("it moves on standby")
	view.show_signal(simple, false)
	view.hide()
	_run(view, 1)
	if view.scroll_value() != second:
		problems.append("it moves while hidden")
	view.free()
	return "; ".join(problems)


## R13: the signal, the scroll value and the waiting time stay.
func test_t26_trace_only_set_while_shown() -> String:
	var view := _open_trace_only()
	view.show_signal(ScopeTrace.example_signal(&"NATURAL", &"NEUTRAL"), false)
	view.advance(1.0)
	view.advance(0.02)
	var before := _looks(view)
	view.trace_only = false
	var ordinary := _looks(view)
	view.trace_only = true
	var after := _looks(view)
	view.advance(0.02)
	var moved: float = view.scroll_value() - before[3]
	view.free()
	if ordinary[0] != (["— NEUTRAL DOPPLER —", "NEAR", "FAR", "~50 ly"] as Array[String]) \
			or ordinary[2].is_empty() or ordinary[1].size() != before[1].size():
		return "with false it is not the ordinary scope: %s" % [ordinary[0]]
	if ordinary[3] != before[3]:
		return "setting it moved the scroll value"
	if after != before:
		return "with true again it looks different"
	return "" if absf(moved - 0.04 * 0.545455) < 0.0001 else "the waiting time was lost: it moved %f" % moved


## Waits for real frames, so an error in the drawing of the trace alone fails this test.
func test_t26_trace_only_redraws() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	var view := _open()
	var draws := [0]
	view.draw.connect(func(): draws[0] += 1)
	var problems := []
	await tree.process_frame
	await tree.process_frame
	# What is done, and the redraws that follow.
	for case in [
		["true on standby", view.set.bind("trace_only", true), 1],
		["a frame on standby", view.advance.bind(1.0), 0],
		["a signal", view.show_signal.bind(_signal(), false), 1],
		["a step", view.advance.bind(0.04), 1],
		["false", view.set.bind("trace_only", false), 1],
		["true", view.set.bind("trace_only", true), 1],
		["a Hunter", view.show_signal.bind(_hunter(), false), 1],
	]:
		draws[0] = 0
		case[1].call()
		await tree.process_frame
		await tree.process_frame
		if draws[0] != case[2]:
			problems.append("%d redraws after %s, not %d" % [draws[0], case[0], case[2]])
	view.free()
	return "; ".join(problems)


func test_t27_examples_leave_the_game_untouched() -> String:
	var game := _ordinary_game()
	if game == null:
		return "no seed found"
	var state := game.state
	var before := state.snapshot()
	var rng_state := game.rng.state
	var log_size := state.log_entries.size()
	var view := _open_trace_only()
	var still := []
	for type in TYPES:
		var start := view.scroll_value()
		view.show_signal(ScopeTrace.example_signal(type, &"NEUTRAL"), false)
		for i in 100:
			view.advance(1.0 / 60)
			view.texts()
			view.trace_points()
			view.marker()
		if view.scroll_value() == start:
			still.append(type)
	view.free()
	if not still.is_empty():
		return "the scope did not move with %s" % [still]
	if state.snapshot() != before:
		return "the snapshot changed"
	if game.rng.state != rng_state:
		return "the generator was used"
	return "" if state.log_entries.size() == log_size else "there is a new log line"


# --- T28: the ordinary scope is as before ---

func test_t28_a_new_scope_is_the_ordinary_one() -> String:
	var view := ScopeView.new()
	var is_trace_only := view.trace_only
	view.free()
	if is_trace_only:
		return "trace_only is true"
	view = _open()
	var problem := _standby_problem(view)
	view.show_signal(_signal(), false)
	if view.texts() != (["— NEUTRAL DOPPLER —", "NEAR", "FAR", "~42 ly"] as Array[String]):
		problem = "the texts are %s" % [view.texts()]
	elif view.marker().is_empty():
		problem = "there is no marker"
	for trace_only in [false, true]:
		view.trace_only = trace_only
		if view.get_combined_minimum_size() != Vector2(300, 100):
			problem = "with trace_only %s its smallest size is %s" % [
					trace_only, view.get_combined_minimum_size()]
	view.free()
	return problem


func test_t28_layout_without_the_third_argument() -> String:
	for area: Vector2 in [Vector2(300, 100), Vector2(640, 160), Vector2(1280, 400)]:
		for distance in [1, 42, 100]:
			if ScopeView.layout(area, distance) != ScopeView.layout(area, distance, false):
				return "%s, distance %d: false changes the places" % [area, distance]
	var places := ScopeView.layout(Vector2(640, 160), 50)
	var expected := {
		"label_box": Rect2(8, 4, 624, 18), "trace_area": Rect2(0, 24, 640, 104),
		"trace_middle": 76.0, "trace_reach": 46.8, "rail_start": Vector2(24, 136),
		"rail_end": Vector2(616, 136), "rail_text_box": Rect2(24, 143, 592, 16),
		"marker_center": Vector2(320, 136),
	}
	if places.size() != expected.size() or not places.has_all(expected.keys()):
		return "the places are %s" % [places.keys()]
	for key: String in expected:
		var same: bool = is_equal_approx(places[key], expected[key]) if expected[key] is float \
				else places[key].is_equal_approx(expected[key])
		if not same:
			return "%s is %s, not %s" % [key, places[key], expected[key]]
	return ""
