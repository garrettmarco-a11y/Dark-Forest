extends SceneTree
## Minimal headless test runner.
## Usage: godot --headless -s tests/run_tests.gd
## Runs every tests/test_*.gd, calls each method named test_*, and exits
## with code 1 if any test fails or no tests are found. A test may use await.
## A script error during a test fails it; push_error and engine errors do not.
##
## To run another folder (subfolders are never searched):
## godot --headless -s tests/run_tests.gd -- --dir=res://tests/fixtures

const DEFAULT_DIR := "res://tests"
const DIR_ARGUMENT := "--dir="

## How long a test may go on after a script error. A coroutine that waits for
## one that was aborted may never resume, so the wait must end.
const FRAMES_AFTER_ERROR := 60


## Collects script errors. Godot may call it from any thread.
class ScriptErrorLog extends Logger:
	var _mutex := Mutex.new()
	var _errors: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if error_type != ERROR_TYPE_SCRIPT:
			return
		var text := code if rationale.is_empty() else rationale
		_mutex.lock()
		_errors.append("%s (%s:%d)" % [text, file, line])
		_mutex.unlock()

	func count() -> int:
		_mutex.lock()
		var result := _errors.size()
		_mutex.unlock()
		return result

	func since(start: int) -> Array[String]:
		_mutex.lock()
		var result := _errors.slice(start)
		_mutex.unlock()
		return result


var _script_errors := ScriptErrorLog.new()


func _initialize() -> void:
	# The root enters the scene tree only after the first frame.
	await process_frame
	OS.add_logger(_script_errors)
	var exit_code := await _run_folder(_folder_to_run())
	OS.remove_logger(_script_errors)
	quit(exit_code)


func _folder_to_run() -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(DIR_ARGUMENT):
			return argument.trim_prefix(DIR_ARGUMENT)
	return DEFAULT_DIR


func _run_folder(folder: String) -> int:
	var passed := 0
	var failed := 0
	var dir := DirAccess.open(folder)
	if dir == null:
		printerr("cannot open %s" % folder)
		return 1
	var files := Array(dir.get_files())
	files.sort()
	for file in files:
		if not (file.begins_with("test_") and file.ends_with(".gd")):
			continue
		var script = load(folder.path_join(file))
		if script == null or not script.can_instantiate():
			printerr("FAIL %s: script did not load" % file)
			failed += 1
			continue
		var errors_before := _script_errors.count()
		var instance = _instantiate(script)
		var setup_errors := _script_errors.since(errors_before)
		if instance == null or not setup_errors.is_empty():
			printerr("FAIL %s: could not be set up: %s" % [file, "; ".join(setup_errors)])
			failed += 1
			continue
		for method in script.get_script_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			var problem := await _run_test(instance, method_name)
			if problem == "":
				passed += 1
				print("pass %s.%s" % [file, method_name])
			else:
				failed += 1
				printerr("FAIL %s.%s: %s" % [file, method_name, problem])
	print("%d passed, %d failed" % [passed, failed])
	return 1 if failed > 0 or passed == 0 else 0


## On its own, so that a script error here does not stop the run.
func _instantiate(script) -> Variant:
	return script.new()


## Returns "" if the test passed, or what went wrong.
func _run_test(instance, method_name: String) -> String:
	var errors_before := _script_errors.count()
	var outcome := {"done": false, "result": null}
	_call_test(instance, method_name, outcome)
	var frames_left := FRAMES_AFTER_ERROR
	while not outcome["done"] and frames_left > 0:
		await process_frame
		if _script_errors.count() > errors_before:
			frames_left -= 1
	var errors := _script_errors.since(errors_before)
	if not errors.is_empty():
		return "script error: %s" % "; ".join(errors)
	var result = outcome["result"]
	if result is String:
		return result
	return "returned %s, not a String" % str(result)


## Not awaited by its caller: it may never finish if the test is aborted.
func _call_test(instance, method_name: String, outcome: Dictionary) -> void:
	outcome["result"] = await instance.call(method_name)
	outcome["done"] = true
