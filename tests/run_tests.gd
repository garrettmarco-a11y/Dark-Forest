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

## The runner uses these on itself to look for a stack overflow, see
## _describe_overflow. The run ends after the given test, file.method (or "file." for
## the loading of a file). The frames are the most that a test may wait, for that test
## and for those that were cut off in the first Godot: name:frames/name:frames,
## the last for any other test. No quotes, which do not survive on a Windows command
## line, and "/" is in no file name.
const UNTIL_ARGUMENT := "--until="
const FRAMES_ARGUMENT := "--frames="
const ANY_TEST := "any"

## Printed around that test, to find its part of the output.
const REPLAY_START := "=== replay start ==="
const REPLAY_END := "=== replay end ==="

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
		var result := not _errors.is_empty()
		_mutex.unlock()
		return result

	func underflows() -> int:
		_mutex.lock()
		var result := _underflows
		_mutex.unlock()
		return result

	## An overflow leaves at least this many underflows. Fewer mean that no call was
	## aborted. As many can also come from several calls that were deep, not endless.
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

## The tests that did not end after a script error, with the frames they were given.
var _cut_off := {}


func _initialize() -> void:
	# The root enters the scene tree only after the first frame.
	await process_frame
	OS.add_logger(_script_errors)
	var exit_code := await _run_folder(_argument(DIR_ARGUMENT, DEFAULT_DIR), _argument(UNTIL_ARGUMENT, ""))
	OS.remove_logger(_script_errors)
	quit(exit_code)


func _argument(prefix: String, default: String) -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(prefix):
			return argument.trim_prefix(prefix)
	return default


## Runs every test in the folder, or those up to the one named by until.
func _run_folder(folder: String, until: String) -> int:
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
		_script_errors.take()
		if until == file + ".":
			printerr(REPLAY_START)
		var script = load(folder.path_join(file))
		if script == null or not script.can_instantiate():
			printerr("FAIL %s: script did not load" % file)
			failed += 1
			continue
		var instance = _instantiate(script)
		var setup_errors := await _collect_errors(folder, file + ".", 0)
		if until == file + ".":
			printerr(REPLAY_END)
			return 0
		if instance == null or not setup_errors.is_empty():
			printerr("FAIL %s: could not be set up: %s" % [file, "; ".join(setup_errors)])
			failed += 1
			continue
		for method in script.get_script_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			var test_name := "%s.%s" % [file, method_name]
			if until != "":
				if until == test_name:
					printerr(REPLAY_START)
				await _replay_test(instance, method_name, test_name)
				if until == test_name:
					printerr(REPLAY_END)
					return 0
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
	var frames := 0
	var frames_after_error := 0
	var next_check := FRAMES_AFTER_ERROR
	while not outcome["done"]:
		await process_frame
		frames += 1
		if not _script_errors.has_error() \
				and _script_errors.underflows() < ScriptErrorLog.overflow_size():
			continue
		frames_after_error += 1
		if frames_after_error < next_check:
			continue
		if _script_errors.has_error() or _describe_overflow(
				folder, test_name, _script_errors.underflows(), frames) != "":
			_cut_off[test_name] = frames
			break
		# The calls were only deep up to now, so the test may go on waiting. Each check
		# takes longer than the last, so they become rarer.
		next_check = frames_after_error * 2
	# A test that ended may need more frames in the second Godot. One that was cut off
	# must not get further there than it did here.
	var limit := frames + FRAMES_AFTER_ERROR if outcome["done"] else frames
	var errors := await _collect_errors(folder, test_name, limit)
	if not errors.is_empty():
		return "script error: %s" % "; ".join(errors)
	var result = outcome["result"]
	if result is String:
		return result
	return "returned %s, not a String" % str(result)


## Runs a test in the second Godot, where only its output counts. It waits as long as
## it did in the first one: cut off sooner, it would go on during the next test.
func _replay_test(instance, method_name: String, test_name: String) -> void:
	var outcome := {"done": false, "result": null}
	_call_test(instance, method_name, outcome)
	var limit := INF
	for entry in _argument(FRAMES_ARGUMENT, "").split("/", false):
		var parts := entry.rsplit(":", true, 1)
		if parts[0] == test_name or parts[0] == ANY_TEST:
			limit = parts[1].to_float()
			break
	var frames := 0
	while not outcome["done"] and frames < limit:
		await process_frame
		frames += 1
	# For calls the test deferred, as in _collect_errors.
	await process_frame


## Not awaited by its caller: it may never finish if the test is aborted.
func _call_test(instance, method_name: String, outcome: Dictionary) -> void:
	outcome["result"] = await instance.call(method_name)
	outcome["done"] = true


## Returns the script errors since they were last taken, stack overflows included.
## The test may wait for the given number of frames if it has to be run again.
func _collect_errors(folder: String, test_name: String, frames: int) -> Array[String]:
	# After an overflow the runner's own functions report an underflow too when they
	# return or wait. By waiting here those are not blamed on the next test. It also
	# catches errors in calls the test deferred.
	await process_frame
	var taken := _script_errors.take()
	var errors: Array[String] = taken["errors"]
	if taken["underflows"] > 0:
		var overflow := _describe_overflow(folder, test_name, taken["underflows"], frames)
		if overflow != "":
			errors.append(overflow)
	return errors


## Returns "" if the calls were only deep, not endless. The text and place of an
## overflow are only in Godot's own output, so the tests are run again in a second
## Godot whose output can be read. The tests before this one are run too, because it
## may depend on what they left behind.
func _describe_overflow(folder: String, test_name: String, underflows: int, frames: int) -> String:
	# In the second Godot only the output counts, not what is said here.
	if _argument(UNTIL_ARGUMENT, "") == "":
		var limits := PackedStringArray()
		for name in _cut_off:
			if name != test_name:
				limits.append("%s:%d" % [name, _cut_off[name]])
		limits.append("%s:%d" % [test_name, frames])
		# So that the second Godot ends even if an earlier test goes another way there.
		limits.append("%s:%d" % [ANY_TEST, Engine.get_process_frames() + FRAMES_AFTER_ERROR])
		var output := []
		OS.execute(OS.get_executable_path(), [
			"--headless", "--path", ProjectSettings.globalize_path("res://"),
			"-s", "res://tests/run_tests.gd", "--",
			DIR_ARGUMENT + folder, UNTIL_ARGUMENT + test_name, FRAMES_ARGUMENT + "/".join(limits),
		], output, true)
		var text: String = "".join(output)
		var start := text.find(REPLAY_START)
		var end := text.find(REPLAY_END, maxi(start, 0))
		if start >= 0:
			var pattern := RegEx.create_from_string(
					"SCRIPT ERROR: (%s[^\\r\\n]*)\\s+at: ([^\\r\\n]*)\\((.+:\\d+)\\)" % OVERFLOW_TEXT)
			for found in pattern.search_all(text.substr(start, end - start if end >= 0 else -1)):
				# Each overflow also stops the logger. Godot reports that separately, and
				# possibly late, during another test.
				if not found.get_string(2).begins_with("ScriptErrorLog."):
					return "%s (%s)" % [found.get_string(1), found.get_string(3)]
			if end >= 0:
				return ""
	# The second Godot did not get to the end, or this is the second Godot.
	if underflows < ScriptErrorLog.overflow_size():
		return ""
	return "%s, place unknown" % OVERFLOW_TEXT
