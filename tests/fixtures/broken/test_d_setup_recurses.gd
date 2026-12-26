extends RefCounted
## Meant to overflow the stack while it is being made.


func _init() -> void:
	_recurse()


func test_never_runs() -> String:
	return ""


func _recurse() -> void:
	_recurse()
