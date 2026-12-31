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
# The numbers of the rules to record. They are written here, since the constants of
# Balance are what is checked.
const THREAT_SCORE_LIMIT := 85
const INITIAL_THREATS := 8
const STRIKE_HARMLESS_THREAT_CHANCE := 0.5
## The generators that a harmless hit is tried with are seeded from 1 to this.
const HARMLESS_HIT_SEEDS := 20


func _initialize() -> void:
	var error := _record()
	if error != "":
		printerr("ERROR: %s. The recording was not written." % error)
	quit(0 if error == "" else 1)


## Returns "", or why nothing was written.
func _record() -> String:
	if not "sector_traces" in GameState.new():
		return "GameState has no field sector_traces, so these are not the rules to record"
	var difference := _difference_from_the_rules()
	if difference != "":
		return "%s, so these are not the rules to record" % difference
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


## Returns "" if this build has the rules to record, or the first that it does not have
## (R9, "How the recorder knows the rules of Stage 8 and Stage 8b").
func _difference_from_the_rules() -> String:
	if Balance.THREAT_SCORE_LIMIT != THREAT_SCORE_LIMIT:
		return "THREAT_SCORE_LIMIT is %d, not %d" % [Balance.THREAT_SCORE_LIMIT, THREAT_SCORE_LIMIT]
	if Balance.INITIAL_THREATS != INITIAL_THREATS:
		return "INITIAL_THREATS is %d, not %d" % [Balance.INITIAL_THREATS, INITIAL_THREATS]
	# No constant shows the third rule, so it is tried.
	var state := GameState.new()
	state.turn = 1
	state.current_signal = _harmless_civilization()
	var rng := RandomNumberGenerator.new()
	rng.seed = 1
	var rng_state := rng.state
	if Archive.take_no_action(state, rng) != Ids.NEXT_TURN:
		return "taking no action on a harmless civilization is refused"
	if rng.state != rng_state:
		return "taking no action on a harmless civilization makes a roll"
	var difference := _difference_in_constants()
	return difference if difference != "" else _difference_in_a_harmless_hit()


## The constants are looked up by name, so that this script loads on a build without them.
func _difference_in_constants() -> String:
	var constants: Dictionary = load("res://scripts/sim/balance.gd").get_script_constant_map()
	if not constants.has("STRIKE_HARMLESS_THREAT_CHANCE"):
		return "Balance has no STRIKE_HARMLESS_THREAT_CHANCE"
	if constants["STRIKE_HARMLESS_THREAT_CHANCE"] != STRIKE_HARMLESS_THREAT_CHANCE:
		return "STRIKE_HARMLESS_THREAT_CHANCE is %s, not %s" % [
			constants["STRIKE_HARMLESS_THREAT_CHANCE"], STRIKE_HARMLESS_THREAT_CHANCE]
	if constants.has("STRIKE_HARMLESS_STABILITY_LOSS"):
		return "Balance has a STRIKE_HARMLESS_STABILITY_LOSS"
	return ""


## Strikes a harmless civilization that cannot be missed, beside a second generator that
## makes the rolls of such a hit.
func _difference_in_a_harmless_hit() -> String:
	var results := {}
	for seed_value in range(1, HARMLESS_HIT_SEEDS + 1):
		var state := GameState.new()
		state.turn = 1
		state.current_signal = _harmless_civilization()
		state.current_signal.traits.append(Ids.FRAGILE)
		var threats := state.threats_remaining
		var stability := state.internal_stability
		var rng := RandomNumberGenerator.new()
		rng.seed = seed_value
		if Strikes.strike(state, Ids.RELATIVISTIC_STRIKE, rng) != Ids.NEXT_TURN:
			return "a strike on a fragile harmless civilization does not hit (seed %d)" % seed_value

		var expected := RandomNumberGenerator.new()
		expected.seed = seed_value
		expected.randf()  # The detection.
		expected.randi_range(1, 100)  # The hit.
		expected.randi_range(28, 50)  # The salvage.
		var seen := expected.randf() < STRIKE_HARMLESS_THREAT_CHANCE
		if rng.state != expected.state:
			return "a hit on a harmless civilization makes other rolls (seed %d)" % seed_value
		if state.threats_remaining != threats + int(seen):
			return "a hit on a harmless civilization changes the threats by %d, not %d (seed %d)" % [
				state.threats_remaining - threats, int(seen), seed_value]
		if state.internal_stability != stability:
			return "a hit on a harmless civilization changes internal stability (seed %d)" % seed_value
		results[seen] = true
	if results.size() < 2:
		return "a hit on a harmless civilization has only one result in %d seeds" % HARMLESS_HIT_SEEDS
	return ""


## A signal that is not in the archive of a new state.
func _harmless_civilization() -> SignalData:
	var result := SignalData.new()
	result.phase = Ids.RED_SHIFT
	result.source = Ids.HABITABLE_PLANET
	result.signal_type = Ids.COMPLEX
	result.distance = 80
	result.is_civilization = true
	result.is_threat = false
	return result
