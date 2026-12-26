extends RefCounted
## Meant to stop on a script error while it is being made.


func _init() -> void:
	var nothing = null
	nothing.missing_method()


func test_never_runs() -> String:
	return ""
