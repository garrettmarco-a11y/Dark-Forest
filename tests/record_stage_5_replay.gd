extends SceneTree
## Writes tests/fixtures/stage_5_replay.jsonl, the recording that T73 compares with.
## Usage: godot --headless -s tests/record_stage_5_replay.gd
##
## THE RECORDING IS NEVER MADE AGAIN TO GET A FAILING TEST TO PASS. It was made once, from
## the Stage 5 rules at commit c6e3af9, in a copy of that commit outside the repository
## (hub/specs/turn_and_endings.md R9, "The Stage 5 replay"). If T73 fails, the rules have
## changed for a game in which nothing is spared, and the rules are what must be put right.

const Replay := preload("res://tests/stage_5_replay.gd")
const RECORDING := "res://tests/fixtures/stage_5_replay.jsonl"


func _initialize() -> void:
	var error := _record()
	if error != "":
		printerr("ERROR: %s. The recording was not written." % error)
	quit(0 if error == "" else 1)


## Returns "", or why nothing was written.
func _record() -> String:
	if "known_worlds" in GameState.new():
		return "GameState has a field known_worlds, so these are not the Stage 5 rules"
	var replay := Replay.new()
	var lines := replay.play()
	if replay.problem != "":
		return replay.problem
	var file := FileAccess.open(RECORDING, FileAccess.WRITE)
	if file == null:
		return "cannot open %s: %s" % [RECORDING, error_string(FileAccess.get_open_error())]
	file.store_string("\n".join(lines) + "\n")
	file.close()
	print("%d lines written to %s" % [lines.size(), RECORDING])
	return ""
