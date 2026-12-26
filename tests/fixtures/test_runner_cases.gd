extends RefCounted
## Checks the runner itself. Methods with "fails" in their name are meant to fail.
## Run with: godot --headless -s tests/run_tests.gd -- --dir=res://tests/fixtures


func test_fails_on_null_call() -> String:
	var nothing = null
	nothing.missing_method()
	return ""


func test_passes_after_a_crash() -> String:
	return ""


func test_fails_on_null_call_after_a_frame() -> String:
	var nothing = null
	await (Engine.get_main_loop() as SceneTree).process_frame
	nothing.missing_method()
	return ""


func test_fails_when_an_awaited_function_crashes() -> String:
	await _crash_after_a_frame()
	return ""


func test_fails_when_a_called_function_crashes() -> String:
	_crash()
	return ""


func test_fails_with_a_message() -> String:
	return "the message"


func test_fails_without_a_string():
	return 7


func test_passes_after_a_frame() -> String:
	await (Engine.get_main_loop() as SceneTree).process_frame
	return ""


func test_passes_with_push_error() -> String:
	push_error("only a pushed error")
	return ""


func _crash() -> void:
	var nothing = null
	nothing.missing_method()


func _crash_after_a_frame() -> void:
	await (Engine.get_main_loop() as SceneTree).process_frame
	var nothing = null
	nothing.missing_method()
