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

## Runs a single test, given as file.method. The runner uses it on itself to find
## where a stack overflow happened, see _describe_overflow.
const ONLY_ARGUMENT := "--only="

## Godot aborts a call this deep with a stack overflow (MAX_CALL_DEPTH).
const MAX_CALL_DEPTH := 2048
const CALL_STACK_SETTING := "debug/settings/gdscript/max_call_stack"
const OVERFLOW_TEXT := "Stack overflow"

## How long a test may go on after a script error. A coroutine that waits for
## one that was aborted may never resume, so the wait must end.
const FRAMES_AFTER_ERROR := 60


## Collects script errors. Godot may call it from any thread.
##
## A stack overflow never arrives here: this logger is a script too, and cannot be
## called while the stack is full. It is known by what follows. Godot stops counting
## calls at CALL_STACK_SETTING but goes on to MAX_CALL_DEPTH, so on the way back it
## reports a "Stack underflow" for each call it did not count.
class ScriptErrorLog extends Logger:
	var _mutex := Mutex.new()
	var _errors: Array[String] = []
	var _underflows := 0

	func _log_error(function: String, file: String, line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		if function == "exit_function" and code.begins_with("Stack underflow"):
			_mutex.lock()
			_underflows += 1
			_mutex.unlock()
			return
		if error_type != ERROR_TYPE_SCRIPT:
			return
		var text := code if rationale.is_empty() else rationale
		_mutex.lock()
		_errors.append("%s (%s:%d)" % [text, file, line])
		_mutex.unlock()

	func has_error() -> bool:
		_mutex.lock()
		var result := not _errors.is_empty() or _underflows >= overflow_size()
		_mutex.unlock()
		return result

	## An overflow leaves at least this many underflows. Fewer mean that the calls
	## were deep but none was aborted.
	static func overflow_size() -> int:
		return MAX_CALL_DEPTH - int(ProjectSettings.get_setting(CALL_STACK_SETTING))

	## Returns what was collected since the last call, and forgets it.
	func take() -> Dictionary:
		_mutex.lock()
		var result := {"errors": _errors, "underflows": _underflows}
		_errors = []
		_underflows = 0
		_mutex.unlock()
		return result


var _script_errors := ScriptErrorLog.new()


func _initialize() -> void:
	# The root enters the scene tree only after the first frame.
	await process_frame
	OS.add_logger(_script_errors)
	var exit_code := await _run_folder(_argument(DIR_ARGUMENT, DEFAULT_DIR), _argument(ONLY_ARGUMENT, ""))
	OS.remove_logger(_script_errors)
	quit(exit_code)


func _argument(prefix: String, default: String) -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(prefix):
			return argument.trim_prefix(prefix)
	return default


## Runs every test in the folder, or only the one named file.method.
func _run_folder(folder: String, only: String) -> int:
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
		if only != "" and not only.begins_with(file + "."):
			continue
		_script_errors.take()
		var script = load(folder.path_join(file))
		if script == null or not script.can_instantiate():
			printerr("FAIL %s: script did not load" % file)
			failed += 1
			continue
		var instance = _instantiate(script)
		var setup_errors := await _collect_errors(folder, file + ".")
		if instance == null or not setup_errors.is_empty():
			printerr("FAIL %s: could not be set up: %s" % [file, "; ".join(setup_errors)])
			failed += 1
			continue
		for method in script.get_script_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			var test_name := "%s.%s" % [file, method_name]
			if only != "" and only != test_name:
				continue
			var problem := await _run_test(instance, method_name, folder, test_name)
			if problem == "":
				passed += 1
				print("pass %s" % test_name)
			else:
				failed += 1
				printerr("FAIL %s: %s" % [test_name, problem])
	print("%d passed, %d failed" % [passed, failed])
	return 1 if failed > 0 or passed == 0 else 0


## On its own, so that a script error here does not stop the run.
func _instantiate(script) -> Variant:
	return script.new()


## Returns "" if the test passed, or what went wrong.
func _run_test(instance, method_name: String, folder: String, test_name: String) -> String:
	_script_errors.take()
	var outcome := {"done": false, "result": null}
	_call_test(instance, method_name, outcome)
	var frames_left := FRAMES_AFTER_ERROR
	while not outcome["done"] and frames_left > 0:
		await process_frame
		if _script_errors.has_error():
			frames_left -= 1
	var errors := await _collect_errors(folder, test_name)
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


## Returns the script errors since they were last taken, stack overflows included.
func _collect_errors(folder: String, test_name: String) -> Array[String]:
	# After an overflow the runner's own functions report an underflow too when they
	# return or wait. By waiting here those are not blamed on the next test. It also
	# catches errors in calls the test deferred.
	await process_frame
	var taken := _script_errors.take()
	var errors: Array[String] = taken["errors"]
	if taken["underflows"] > 0:
		var overflow := _describe_overflow(folder, test_name, taken["underflows"])
		if overflow != "":
			errors.append(overflow)
	return errors


## Returns "" if the calls were only deep, not endless. The text and place of an
## overflow are only in Godot's own output, so the test is run again in a second
## Godot whose output can be read.
func _describe_overflow(folder: String, test_name: String, underflows: int) -> String:
	if _argument(ONLY_ARGUMENT, "") == "":
		var output := []
		OS.execute(OS.get_executable_path(), [
			"--headless", "--path", ProjectSettings.globalize_path("res://"),
			"-s", "res://tests/run_tests.gd", "--",
			DIR_ARGUMENT + folder, ONLY_ARGUMENT + test_name,
		], output, true)
		var pattern := RegEx.create_from_string(
				"SCRIPT ERROR: (%s[^\\r\\n]*)\\s+at: [^\\r\\n]*\\((.+:\\d+)\\)" % OVERFLOW_TEXT)
		var found := pattern.search("".join(output))
		if found != null:
			return "%s (%s)" % [found.get_string(1), found.get_string(2)]
	# It did not happen again, or this is the second Godot.
	if underflows < ScriptErrorLog.overflow_size():
		return ""
	return "%s, place unknown" % OVERFLOW_TEXT
