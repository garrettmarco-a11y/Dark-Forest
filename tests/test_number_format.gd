extends RefCounted
## Tests of scripts/ui/number_format.gd and of the income in the header: T103 and T104 of
## hub/specs/main_screen.md. Numbers and texts are literals copied from the spec.

const PlayTests := preload("res://tests/test_play_screen.gd")
const Fixture := PlayTests.Fixture

const FOLDER := "res://scripts/ui"
const SEED_LIMIT := 1000

## Its helpers put signals on the scope.
var _play := PlayTests.new()


func test_t103_numbers() -> String:
	for case: Array in [[892.0, "892"], [123.44, "123.4"], [123.45001, "123.5"], [99.96, "100"],
			[65.6, "65.6"], [0.0, "0"], [-0.04, "0"], [7.0, "7"], [99999.0, "99999"], [1000.0, "1000"]]:
		if NumberFormat.text(case[0]) != case[1]:
			return "%s is written '%s', not '%s'" % [case[0], NumberFormat.text(case[0]), case[1]]
	return ""


func test_t103_nothing_else_formats_a_number() -> String:
	# LATER ORDER: action_view.gd writes the costs by itself until they have their new form.
	var allowed := ["number_format.gd", "action_view.gd"]
	var read := 0
	for file in DirAccess.get_files_at(FOLDER):
		if not file.ends_with(".gd"):
			continue
		var text := FileAccess.get_file_as_string(FOLDER.path_join(file))
		if text == "":
			return "cannot read %s" % file
		read += 1
		if text.contains("%.1f") and not file in allowed:
			return "%s contains %%.1f" % file
	return "" if read > 10 else "only %d files were read" % read


func test_t104_income() -> String:
	# The first seed after which an ordinary signal follows.
	var press_seed := -1
	for candidate in range(1, SEED_LIMIT + 1):
		var game := Game.new(_play._rng(1))
		game.new_game()
		_put(game.state)
		game.rng.seed = candidate
		game.take_no_action()
		if _play._mode(game.state) == "ordinary signal":
			press_seed = candidate
			break
	if press_seed == -1:
		return "no seed found"
	return _play._on_screen(_play._rng(1), func(f: Fixture) -> String:
		_put(f.state)
		f.screen.redraw()
		var problem := f.compare_texts({"ResourcesLabel": "Resources: 892 (+7)"})
		if problem != "":
			return problem
		var income := f.text("ResourcesLabel").get_slice("(+", 1).trim_suffix(")")
		if income != NumberFormat.text(Balance.RESOURCES_PER_TURN):
			return "the income is '%s'" % income
		f.screen.generator.seed = press_seed
		problem = f.press("DoNothing")
		if problem == "":
			problem = f.compare_texts({"TurnLabel": "Turn: 2", "ResourcesLabel": "Resources: 899 (+7)"})
		if problem != "":
			return problem
		Endings.finish(f.state, &"DETECTED")
		f.screen.redraw()
		return f.compare_texts(
				{"ResourcesLabel": "Resources: 899 (+7)", "SummaryResources": "Resources: 899"}))


func _put(state: GameState) -> void:
	_play._put_plain_signal(state)
	state.resources = 892.0
