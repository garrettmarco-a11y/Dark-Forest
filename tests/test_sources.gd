extends RefCounted
## Reads the game's source files for calls and mentions the design forbids:
## hub/specs/main_screen.md T38, T41 (R14) and T57 (R1) and hub/specs/turn_and_endings.md R9,
## and that the ending taken out in Stage 3 (hub/decisions.md, "The oddities, settled") stays out.
## Each check takes a text, and the path it is from, and returns what it found, as "line 3: randf(" and so on.

const UI_FOLDER := "res://scripts/ui"
const SIM_FOLDER := "res://scripts/sim"
## The one file of the rules that may make a generator of its own.
const ANALYZER := "res://scripts/sim/analyzer.gd"
const SCRIPTS_FOLDER := "res://scripts"
const SCENES_FOLDER := "res://scenes"

## A string or a comment. Strings come first, so that a # in one starts no comment.
const STRING_OR_COMMENT := "(?s)\"\"\".*?\"\"\"|'''.*?'''" \
		+ "|\"[^\"\\\\]*(?:\\\\.[^\"\\\\]*)*\"|'[^'\\\\]*(?:\\\\.[^'\\\\]*)*'|#[^\\n]*"

## T38: no call by these names, on a generator or not.
const UI_CALLS := "(?<!\\w)(?:randf|randi|randf_range|randi_range|randfn|rand_weighted" \
		+ "|pick_random|shuffle)\\s*\\("

## R9. A call on the injected generator has a dot before it and is allowed, but for
## randomize and set_seed.
const SIM_CALLS := "(?<![\\w.])(?:randf|randi|randf_range|randi_range|randfn|seed|rand_from_seed)\\s*\\(" \
		+ "|(?<!\\w)(?:randomize|pick_random|shuffle|set_seed)\\s*\\(" \
		+ "|\\.\\s*seed\\s*(?:[-+*/%&|^]|\\*\\*|<<|>>)?=(?!=)" \
		+ "|(?<!\\w)RandomNumberGenerator\\s*\\.\\s*new\\s*\\("

## What is allowed in ANALYZER, each of them once.
const ANALYZER_CALLS: Array[String] = [
	"(?<!\\w)RandomNumberGenerator\\s*\\.\\s*new\\s*\\(",
	"\\.\\s*seed\\s*=(?!=)",
]

## T57: the only files of the interface that may mention a signal's modulation.
const SCOPE_FILES: Array[String] = [
	"res://scripts/ui/scope_trace.gd", "res://scripts/ui/scope_view.gd",
]
const MODULATION_FIELD := "signal_type"

const HASH_CALL := "(?<!\\w)hash\\s*\\("

const UI_MENTION := "scripts/ui"

## T41: the four patterns of R14, in its order. They must not become one that ignores
## case: "up" and "Up" are ordinary words.
const REMOVED_CURRENCIES: Array[String] = [
	"(?i:(?:research|upgrade)[ _-]?points?)(?![a-z])",
	"(?<![A-Za-z0-9])(?:RP|UP)(?![A-Za-z0-9])",
	"(?<![A-Za-z0-9])rp(?![A-Za-z0-9])|(?<![A-Z])Rp(?![a-z])",
	"(?<![A-Za-z0-9])[Uu]p_?(?i:point|bonus|cost|label)",
]

## The ending for resources below 0, by any of its names, in any case, its words apart,
## joined or run together.
const REMOVED_ENDING := "(?i)resources?[ _-]?exhausted|exhausted[ _-]?(?:your[ _-]?)?resources?"


# --- The checks ---

func _random_calls_in_ui(text: String, _path := "") -> Array[String]:
	return _matches(UI_CALLS, _code_only(text))


func _randomness_in_sim(text: String, path: String) -> Array[String]:
	var code := _code_only(text)
	var result := _matches(SIM_CALLS, code)
	if path == ANALYZER:
		for pattern in ANALYZER_CALLS:
			var allowed := _matches(pattern, code)
			if not allowed.is_empty():
				result.erase(allowed[0])
	return result


## In strings too, as in get("signal_type"), but not in comments.
func _modulation_mentions(text: String, path := "") -> Array[String]:
	return [] if SCOPE_FILES.has(path) else _matches(MODULATION_FIELD, _without_comments(text))


func _hash_calls(text: String, _path := "") -> Array[String]:
	return _matches(HASH_CALL, _code_only(text))


## A mention counts anywhere, also in a string, as in preload, or in a comment.
func _ui_mentions(text: String, _path := "") -> Array[String]:
	return _matches(UI_MENTION, text)


## Counts anywhere too: in code, texts, node names and comments.
func _removed_currencies(text: String, _path := "") -> Array[String]:
	var result: Array[String] = []
	for pattern in REMOVED_CURRENCIES:
		result.append_array(_matches(pattern, text))
	return result


## Counts anywhere, like the removed currencies.
func _removed_ending(text: String, _path := "") -> Array[String]:
	return _matches(REMOVED_ENDING, text)


## The text with its strings emptied and its comments removed, on the same lines.
func _code_only(text: String) -> String:
	return _strip(text, false)


func _without_comments(text: String) -> String:
	return _strip(text, true)


func _strip(text: String, keep_strings: bool) -> String:
	var result := ""
	var end := 0
	for found in RegEx.create_from_string(STRING_OR_COMMENT).search_all(text):
		result += text.substr(end, found.get_start() - end)
		if not found.get_string().begins_with("#"):
			if keep_strings:
				result += found.get_string()
				end = found.get_end()
				continue
			result += "\"\""
		result += "\n".repeat(found.get_string().count("\n"))
		end = found.get_end()
	return result + text.substr(end)


func _matches(pattern: String, text: String) -> Array[String]:
	var result: Array[String] = []
	for found in RegEx.create_from_string(pattern).search_all(text):
		result.append("line %d: %s" % [
			text.substr(0, found.get_start()).count("\n") + 1, found.get_string()])
	return result


# --- The files ---

## Every file with this ending in the folder and the folders in it.
func _files_in(folder: String, ending: String) -> Array[String]:
	var result: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.ends_with(ending):
			result.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		result.append_array(_files_in(folder.path_join(inner), ending))
	return result


func _check_folder(folder: String, check: Callable, ending := ".gd") -> String:
	var paths := _files_in(folder, ending)
	if paths.is_empty():
		return "no %s files found in %s" % [ending, folder]
	var problems: Array[String] = []
	for path in paths:
		var text := FileAccess.get_file_as_string(path)
		if text == "":
			problems.append("%s is empty or cannot be read" % path)
		for found in check.call(text, path):
			problems.append("%s, %s" % [path, found])
	return "; ".join(problems)


func test_t38_ui_makes_no_random_calls() -> String:
	return _check_folder(UI_FOLDER, _random_calls_in_ui)


func test_t38_sim_does_not_mention_the_ui() -> String:
	return _check_folder(SIM_FOLDER, _ui_mentions)


func test_t57_only_the_scope_reads_the_modulation() -> String:
	for path in SCOPE_FILES:
		if not FileAccess.file_exists(path):
			return "there is no %s" % path
	var problem := _try_check(_modulation_mentions, [
		"var a := target.signal_type", "var a = target.get(\"signal_type\")",
		"if target.signal_type == &\"COMPLEX\": return", "var a := \"#\" + target.signal_type",
	], ["# The signal_type is not read", "var a := 1  # not signal_type", "var signal_title := 1"])
	return problem if problem != "" else _check_folder(UI_FOLDER, _modulation_mentions)


# T59 of turn_and_endings.md and T39 of analyzer.md, for the real files.
func test_r9_sim_uses_only_the_injected_generator() -> String:
	return _check_folder(SIM_FOLDER, _randomness_in_sim)


# analyzer.md T39
func test_t39_sim_never_calls_hash() -> String:
	var problem := _try_check(_hash_calls, [
		"var a := hash(target)", "var a := target.hash()", "var a := hash (1)",
	], ["# hash(1)", "var a := \"hash(1)\"", "rehash(1)", "var hash := 1"])
	return problem if problem != "" else _check_folder(SIM_FOLDER, _hash_calls)


func test_t41_scripts_mention_no_removed_currency() -> String:
	return _check_folder(SCRIPTS_FOLDER, _removed_currencies)


func test_t41_scenes_mention_no_removed_currency() -> String:
	return _check_folder(SCENES_FOLDER, _removed_currencies, ".tscn")


func test_scripts_do_not_name_the_removed_ending() -> String:
	return _check_folder(SCRIPTS_FOLDER, _removed_ending)


func test_scenes_do_not_name_the_removed_ending() -> String:
	return _check_folder(SCENES_FOLDER, _removed_ending, ".tscn")


# --- The checks find what they should ---

## Puts each line into a small script of its own. Returns "" if the check finds
## something, on that line, in each of the bad ones and nothing in the good ones.
func _try_check(check: Callable, bad: Array, good: Array) -> String:
	var script := "extends RefCounted\n\n\nfunc _run(rng: RandomNumberGenerator) -> void:\n\t%s\n\tpass\n"
	for line in bad:
		var found: Array = check.call(script.replace("%s", line))
		if found.size() != 1 or not found[0].begins_with("line 5: "):
			return "in '%s' it found %s" % [line, found]
	for line in good:
		var found: Array = check.call(script.replace("%s", line))
		if not found.is_empty():
			return "in the harmless '%s' it found %s" % [line, found]
	return ""


func test_ui_random_check_finds_violations() -> String:
	return _try_check(_random_calls_in_ui, [
		"var a := randf()", "var a := randi() % 6", "var a := randf_range(0.0, 1.0)",
		"var a := randi_range(1, 6)", "var a := randfn(0.0, 1.0)", "var a := rng.rand_weighted(weights)",
		"var a = list.pick_random()", "list.shuffle()", "var a := rng.randf()", "var a := randf ()",
		"var a := \"#\" + str(randi())", "var a := '\\'#' + str(randi())",
	], [
		"# randf() is not used", "var a := 1  # not randi()", "label.text = \"shuffle()\"",
		"_reshuffle()", "var shuffle := true", "var a := \"\"\"\"randf()\" # \"\"\"",
	])


func test_ui_mention_check_finds_violations() -> String:
	return _try_check(_ui_mentions, [
		"var a := preload(\"res://scripts/ui/main.gd\")", "# See scripts/ui for the look",
	], ["var a := preload(\"res://scripts/sim/turn.gd\")", "var ui := 1"])


func test_sim_random_check_finds_violations() -> String:
	return _try_check(_randomness_in_sim.bind("res://scripts/sim/signals.gd"), [
		"var a := randf()", "var a := randi() % 6", "var a := randf_range(0.0, 1.0)",
		"var a := randi_range(1, 6)", "var a := randfn(0.0, 1.0)", "var a := rand_from_seed(1)",
		"seed(1)", "randomize()", "rng.randomize()", "var a = list.pick_random()", "list.shuffle()",
		"rng.seed = 7", "rng.seed += 1", "rng.set_seed(7)", "var a := RandomNumberGenerator.new()",
	], [
		"var a := rng.randf()", "var a := rng.randi_range(1, 6)", "var a := rng.randfn()",
		"var a := rng.rand_weighted(weights)", "if rng.seed == 7: return",
		"# randf(), list.shuffle(), rng.seed = 7", "var a := \"randomize()\"",
		"var a: RandomNumberGenerator = rng",
	])


# T59 of turn_and_endings.md
func test_t59_only_the_analyzer_is_exempt() -> String:
	var allowed := [
		"var own := RandomNumberGenerator.new()", "own.seed = 7", "own.seed=seed_value",
	]
	var found := [
		"own.seed += 1", "own.set_seed(7)", "own.randomize()", "randomize()", "seed(7)",
		"rand_from_seed(7)", "var a := randf()", "var a := randi() % 6",
		"var a := randf_range(0.0, 1.0)", "var a := randi_range(1, 6)", "var a := randfn(0.0, 1.0)",
		"var a = list.pick_random()", "list.shuffle()",
	]
	var harmless := [
		"var a := own.randi_range(-12, 12)", "if own.seed == 7: return", "# randomize()",
		"var a := \"own.seed = 7\"",
	]
	var problem := _try_check(_randomness_in_sim.bind(ANALYZER), found, allowed + harmless)
	if problem != "":
		return "%s: %s" % [ANALYZER, problem]
	for path in [
		"res://scripts/sim/signals.gd", "res://scripts/sim/analyzer_data.gd",
		"res://scripts/sim/my_analyzer.gd", "res://scripts/sim/old/analyzer.gd",
	]:
		problem = _try_check(_randomness_in_sim.bind(path), allowed + found, harmless)
		if problem != "":
			return "%s: %s" % [path, problem]
	return ""


# analyzer.md T39
func test_t39_analyzer_may_do_each_only_once() -> String:
	var make := "var a := RandomNumberGenerator.new()\n"
	var set_seed := "a.seed = 7\n"
	# A text, and what is found in it under the analyzer's path.
	for case in [
		[make + set_seed, []],
		[make + set_seed + make, ["line 3: RandomNumberGenerator.new("]],
		[make + set_seed + set_seed, ["line 3: .seed ="]],
		[make + set_seed + "randomize()\nvar b := randf()\n", ["line 3: randomize(", "line 4: randf("]],
	]:
		var result := _randomness_in_sim(case[0], ANALYZER)
		if result != case[1]:
			return "in '%s' it found %s, not %s" % [case[0], result, case[1]]
	return ""


## Bad samples for each pattern of REMOVED_CURRENCIES, in its order.
func test_t41_check_finds_each_pattern() -> String:
	var samples := [
		[
			"const START_RESEARCH_POINTS := 5", "var research_points := 0", "var upgradepoint := 1",
			"[node name=\"UpgradePointsLabel\" type=\"Label\" parent=\".\"]",
			"text = \"Research Points: 0\"", "# Costs one upgrade-point", "var a := researchPoint2",
		], [
			"const RP_PER_KILL := 5", "const BASE_UP := 1", "const KILL_UP_BONUS := 1",
			"[node name=\"UP\" type=\"Label\" parent=\".\"]", "text = \"RP: 0\"", "# Pays in UP.",
		], [
			"var rp := 0", "state.rp_income += 1", "var kill_rp := 2", "# No rp for this",
			"[node name=\"RpLabel\" type=\"Label\" parent=\".\"]", "var totalRp := 0", "var a := Rp2",
		], [
			"var up_cost := 1", "var uppoints := 0", "var _up_bonus := 1", "# See up_points",
			"[node name=\"UpLabel\" type=\"Label\" parent=\".\"]", "var upCost := 1",
		],
	]
	if samples.size() != REMOVED_CURRENCIES.size():
		return "there are samples for %d patterns, not %d" % [samples.size(), REMOVED_CURRENCIES.size()]
	for i in samples.size():
		var pattern := REMOVED_CURRENCIES[i]
		var problem := _try_check(func(text: String): return _matches(pattern, text), samples[i], [])
		if problem == "":
			problem = _try_check(_removed_currencies, samples[i], [])
		if problem != "":
			return "pattern %d: %s" % [i + 1, problem]
	return ""


func test_t41_check_allows_ordinary_words() -> String:
	return _try_check(_removed_currencies, [], [
		# Those R14 lists.
		"# The bar goes up", "up", "# This is set up once", "setup", "scrolled_up", "upgrade",
		"upgrade_state", "text = \"Upgrade Scramblers\"", "# The research pointer", "corpse",
		# Near misses of the conditions about what stands before and after.
		"Up", "GROUP", "SETUP_DONE", "UPGRADE_COST", "group_label", "Rpm", "HTTPRp", "sharp",
		"upgrade_label", "# research and points",
	])


## The samples are the only place in the tests that may still name the ending.
func test_removed_ending_check_finds_each_name() -> String:
	return _try_check(_removed_ending, [
		"\"title\": \"Resources Exhausted\",", "# RESOURCES EXHAUSTED", "# resources exhausted",
		"const RESOURCES_EXHAUSTED := &\"NONE\"", "finish(state, Ids.RESOURCES_EXHAUSTED)",
		"const EXHAUSTED_RESOURCES := 0.0  # Below, not at.", "var exhausted_resources := 0.0",
		"\"log_line\": \"GAME OVER! You have exhausted your resources.\",",
		"# Exhausted Your Resources", "var a := exhausted_your_resources",
		"[node name=\"ResourcesExhausted\" type=\"Label\" parent=\".\"]",
		"var resourcesExhausted := true", "var a := ExhaustedResources", "func exhaustedYourResources():",
		"# resources-exhausted", "# The Resource Exhausted ending",
	], [
		"const EXHAUSTED_MESSAGE := \"Analyzer exhausted on this signature.\"",
		"state.add_log(EXHAUSTED_MESSAGE)", "Analyzer exhausted on this signature.",
		"state.resources -= Balance.SCRAMBLER_COST", "const NOT_ENOUGH_RESOURCES := &\"NONE\"",
		"# Not enough resources to research this.", "if state.resources < 0.0: return",
		"text = \"Resources: 850\"", "# Resources pay for it. An exhausted analyzer is closed.",
	])


## With files of its own, in a folder that is deleted when this ends.
func test_t41_folder_check_reports_file_line_and_match() -> String:
	var dir := DirAccess.create_temp("test_sources")
	if dir == null:
		return "cannot make a temporary folder"
	var folder := dir.get_current_dir()
	var expected := "no .tscn files found in %s" % folder
	var result := _check_folder(folder, _removed_currencies, ".tscn")
	if result != expected:
		return "without files it says '%s', not '%s'" % [result, expected]
	dir.make_dir_recursive("a/b")
	var scene := folder.path_join("a/b/bad.tscn")
	var empty := folder.path_join("empty.tscn")
	_write(scene, "[gd_scene format=3]\n\n[node name=\"RpLabel\" type=\"Label\"]\n")
	_write(empty, "")
	_write(folder.path_join("other.gd"), "var rp := 0\n")
	expected = "%s is empty or cannot be read; %s, line 3: Rp" % [empty, scene]
	result = _check_folder(folder, _removed_currencies, ".tscn")
	DirAccess.remove_absolute(scene)
	DirAccess.remove_absolute(empty)
	return "" if result == expected else "it says '%s', not '%s'" % [result, expected]


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
