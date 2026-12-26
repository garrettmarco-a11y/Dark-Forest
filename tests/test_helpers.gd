extends RefCounted
## Tests of helpers.gd, and of the runner by running it on tests/fixtures.

const Helpers := preload("res://tests/helpers.gd")


## What the runner did with tests/fixtures. It takes seconds, so it is run only once.
var _fixtures_run := {}


class ReadyProbe extends VBoxContainer:
	var ready_ran := false

	func _ready() -> void:
		ready_ran = true


func test_seed_for_randf() -> String:
	var found := Helpers.seed_for([{"randf": [0.9, 0.91]}])
	if found < 0:
		return "no seed found"
	var rng := RandomNumberGenerator.new()
	for candidate in found + 1:
		rng.seed = candidate
		var value := rng.randf()
		if (value >= 0.9 and value < 0.91) != (candidate == found):
			return "seed %d gave %s, but the seed found is %d" % [candidate, value, found]
	return ""


func test_seed_for_randf_excludes_the_upper_end() -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = 0
	var first := rng.randf()
	if Helpers.seed_for([{"randf": [first, 1.0]}]) != 0:
		return "the lower end is not included"
	if Helpers.seed_for([{"randf": [0.0, first]}]) == 0:
		return "the upper end is included"
	return ""


func test_seed_for_randi_includes_both_ends() -> String:
	for wanted in [1, 57, 100]:
		var found := Helpers.seed_for([{"randi": [1, 100], "in": [wanted, wanted]}])
		if found < 0:
			return "no seed found for %d" % wanted
		var rng := RandomNumberGenerator.new()
		for candidate in found + 1:
			rng.seed = candidate
			var number := rng.randi_range(1, 100)
			if (number == wanted) != (candidate == found):
				return "seed %d gave %d, but the seed found for %d is %d" % [candidate, number, wanted, found]
	return ""


func test_seed_for_weighted() -> String:
	var weights := [70.0, 25.0, 5.0]
	for index in 3:
		var found := Helpers.seed_for([{"weighted": weights, "is": index}])
		if found < 0:
			return "no seed found for index %d" % index
		var rng := RandomNumberGenerator.new()
		for candidate in found + 1:
			rng.seed = candidate
			var drawn := rng.rand_weighted(PackedFloat32Array(weights))
			if (drawn == index) != (candidate == found):
				return "seed %d gave %d, but the seed found for %d is %d" % [candidate, drawn, index, found]
	return ""


func test_rng_for_mixed_draws_in_order() -> String:
	var draws := [
		{"randf": [0.0, 0.3]},
		{"randi": [1, 100], "in": [91, 100]},
		{"weighted": [1.0, 3.0], "is": 0},
	]
	var rng := Helpers.rng_for(draws)
	if rng == null:
		return "no generator"
	var fresh := RandomNumberGenerator.new()
	fresh.seed = Helpers.seed_for(draws)
	if rng.seed != fresh.seed or rng.state != fresh.state:
		return "the generator is not fresh"
	var value := rng.randf()
	var number := rng.randi_range(1, 100)
	var index := rng.rand_weighted(PackedFloat32Array([1.0, 3.0]))
	if value >= 0.3 or number < 91 or index != 0:
		return "drew %s, %d, %d" % [value, number, index]
	return ""


func test_impossible_draws_have_no_seed() -> String:
	var impossible := [{"randf": [2.0, 3.0]}]
	if Helpers.seed_for(impossible) != -1:
		return "seed_for gave %d, not -1" % Helpers.seed_for(impossible)
	return "" if Helpers.rng_for(impossible) == null else "rng_for gave a generator"


func test_press() -> String:
	var button := Button.new()
	var presses := [0]
	button.pressed.connect(func() -> void: presses[0] += 1)
	_root().add_child(button)

	var enabled := Helpers.press(button)
	var after_enabled: int = presses[0]
	button.disabled = true
	var disabled := Helpers.press(button)
	button.disabled = false
	button.hide()
	var hidden := Helpers.press(button)
	var after_all: int = presses[0]
	button.free()

	if enabled != "" or after_enabled != 1:
		return "enabled: message '%s', %d presses" % [enabled, after_enabled]
	if disabled == "" or hidden == "" or after_all != 1:
		return "disabled: '%s', hidden: '%s', %d presses" % [disabled, hidden, after_all]
	return "" if Helpers.press(null) != "" else "a null button gave no message"


func test_share_ok() -> String:
	# Each case is [count, total, target, expected].
	for case in [
		[500, 1000, 0.5, true], [515, 1000, 0.5, true], [485, 1000, 0.5, true],
		[516, 1000, 0.5, false], [484, 1000, 0.5, false], [0, 0, 0.0, false],
	]:
		if Helpers.share_ok(case[0], case[1], case[2]) != case[3]:
			return "%d of %d against %s: expected %s" % case
	return "" if Helpers.share_ok(550, 1000, 0.5, 0.06) else "the tolerance is not used"


func test_scene_is_ready_and_laid_out() -> String:
	var holder := Control.new()
	holder.size = Vector2(300, 200)
	var box := ReadyProbe.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	var child := Control.new()
	child.custom_minimum_size = Vector2(0, 40)
	box.add_child(child)
	holder.add_child(box)
	_root().add_child(holder)
	await _tree().process_frame
	await _tree().process_frame

	var ready_ran := box.ready_ran
	var child_size := child.size
	holder.free()
	if not ready_ran:
		return "_ready did not run"
	return "" if child_size == Vector2(300, 40) else "the child's size is %s" % child_size


func test_runner_on_the_fixtures() -> String:
	var run := _run_fixtures()
	var text: String = run["text"]
	if run["exit_code"] != 1:
		return "exit code %d: %s" % [run["exit_code"], text]
	var file := "test_runner_cases.gd"
	for method in ["passes_after_a_crash", "passes_after_a_frame", "passes_with_push_error"]:
		if not text.contains("pass %s.test_%s" % [file, method]):
			return "%s did not pass: %s" % [method, text]
	for method in [
		"on_null_call", "on_null_call_after_a_frame", "when_an_awaited_function_crashes",
		"when_a_called_function_crashes",
	]:
		var line := _line_with(text, "FAIL %s.test_fails_%s:" % [file, method])
		for part in ["script error", "missing_method", "res://tests/fixtures/%s:" % file]:
			if not line.contains(part):
				return "%s: no '%s' in '%s'" % [method, part, line]
	if not text.contains("FAIL %s.test_fails_with_a_message: the message" % file):
		return "the returned message is not reported: %s" % text
	return "" if text.contains("10 passed, 12 failed") else "wrong totals: %s" % text


func test_runner_reports_endless_recursion() -> String:
	var text: String = _run_fixtures()["text"]
	var file := "test_recursion_cases.gd"
	for method in [
		"itself", "each_other", "after_a_frame", "in_a_thread", "because_of_state",
		"long_after_deep_recursion",
	]:
		var line := _line_with(text, "FAIL %s.test_fails_on_recursion_%s:" % [file, method])
		for part in ["script error", "Stack overflow", "res://tests/fixtures/%s:" % file]:
			if not line.contains(part):
				return "%s: no '%s' in '%s'" % [method, part, line]
	for method in [
		"without_waiting", "waiting", "deep_recursion", "deep_recursion_waiting",
		"deep_recursion_repeated", "deep_recursion_repeated_waiting",
	]:
		if not text.contains("pass %s.test_passes_%s\n" % [file, method]):
			return "%s did not pass" % method
	return ""


func test_runner_goes_on_after_a_broken_script() -> String:
	var run := _run_runner("res://tests/fixtures/broken")
	var text: String = run["text"]
	if run["exit_code"] != 1:
		return "exit code %d: %s" % [run["exit_code"], text]
	for part in [
		"FAIL test_a_does_not_load.gd: script did not load",
		"FAIL test_b_setup_crashes.gd: could not be set up",
		"pass test_c_runs_afterwards.gd.test_passes",
		"FAIL test_d_setup_recurses.gd: could not be set up: Stack overflow",
		"1 passed, 3 failed",
	]:
		if not text.contains(part):
			return "no '%s' in: %s" % [part, text]
	return ""


func _run_fixtures() -> Dictionary:
	if _fixtures_run.is_empty():
		_fixtures_run = _run_runner("res://tests/fixtures")
	return _fixtures_run


func _run_runner(folder: String) -> Dictionary:
	var output := []
	var exit_code := OS.execute(OS.get_executable_path(), [
		"--headless", "--path", ProjectSettings.globalize_path("res://"),
		"-s", "res://tests/run_tests.gd", "--", "--dir=" + folder,
	], output, true)
	return {"exit_code": exit_code, "text": "".join(output).replace("\r", "")}


func _line_with(text: String, part: String) -> String:
	for line in text.split("\n"):
		if line.contains(part):
			return line
	return ""


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


func _root() -> Window:
	return _tree().root
