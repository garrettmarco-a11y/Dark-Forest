extends SceneTree
## Writes tests/fixtures/play_replay.jsonl, the recording that T73 compares with
## (hub/specs/turn_and_endings.md R9, "The replay").
## Usage: godot --headless -s tests/record_play_replay.gd
##
## THE RECORDING IS NEVER MADE AGAIN TO GET A FAILING TEST TO PASS. If T73 fails, the rules
## of play have changed, and the rules are what must be put right. Only an order that says
## the owner's roadmap changes a rule of play may delete the recording and make a new one.

const Replay := preload("res://tests/play_replay.gd")
const RECORDING := "res://tests/fixtures/play_replay.jsonl"


func _initialize() -> void:
	var error := _record()
	if error != "":
		printerr("ERROR: %s. The recording was not written." % error)
	quit(0 if error == "" else 1)


## Returns "", or why nothing was written.
func _record() -> String:
	if not "sector_traces" in GameState.new():
		return "GameState has no field sector_traces, so these are not the rules to record"
	if FileAccess.file_exists(RECORDING):
		return "%s is there already" % RECORDING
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
