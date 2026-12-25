extends RefCounted
## Checks that the runner notices a stack overflow, which its logger never receives.
## Methods with "fails" in their name are meant to fail. The order matters: a test
## that passes, waiting or not, must not be blamed for the overflow before it.

## Deeper than Godot counts calls (1024), but not so deep that it aborts them (2048).
const DEEP := 1500


func test_fails_on_recursion_itself() -> String:
	return test_fails_on_recursion_itself()


func test_passes_without_waiting() -> String:
	return ""


func test_fails_on_recursion_each_other() -> String:
	_ping()
	return ""


func test_passes_waiting() -> String:
	await (Engine.get_main_loop() as SceneTree).process_frame
	return ""


func test_fails_on_recursion_after_a_frame() -> String:
	await (Engine.get_main_loop() as SceneTree).process_frame
	_ping()
	return ""


func test_fails_on_recursion_in_a_thread() -> String:
	var thread := Thread.new()
	thread.start(_ping)
	thread.wait_to_finish()
	return ""


func test_passes_deep_recursion() -> String:
	return "" if _count_down(DEEP) == 0 else "wrong result"


func test_passes_deep_recursion_waiting() -> String:
	var result := _count_down(DEEP)
	# Longer than the runner waits after an error.
	for frame in 70:
		await (Engine.get_main_loop() as SceneTree).process_frame
	return "" if result == 0 else "wrong result"


func _ping() -> void:
	_pong()


func _pong() -> void:
	_ping()


func _count_down(left: int) -> int:
	return 0 if left == 0 else _count_down(left - 1)
