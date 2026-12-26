extends RefCounted
## Shared helpers for the tests. Knows nothing about the game's scripts.

## Seeds from 0 up to, but not including, this one are tried.
const SEED_LIMIT := 100000


## Returns the first seed whose first draws, made in order, all fit, or -1.
## Each entry describes one draw:
##   {"randf": [low, high]}                   low <= randf() < high
##   {"randi": [from, to], "in": [low, high]} low <= randi_range(from, to) <= high
##   {"weighted": weights, "is": index}       rand_weighted(weights) == index
static func seed_for(draws: Array) -> int:
	for draw in draws:
		if not (draw.has("randf") or draw.has("randi") or draw.has("weighted")):
			push_error("seed_for: unknown kind of draw: %s" % draw)
			return -1
	var rng := RandomNumberGenerator.new()
	for candidate in SEED_LIMIT:
		rng.seed = candidate
		var fits := true
		for draw in draws:
			if not _draw_fits(rng, draw):
				fits = false
				break
		if fits:
			return candidate
	return -1


## Returns a fresh generator that will make the given draws, or null if no seed fits.
static func rng_for(draws: Array) -> RandomNumberGenerator:
	var found := seed_for(draws)
	if found == -1:
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = found
	return rng


## Presses a button as a player could. Returns "" or why it cannot be pressed.
static func press(button: BaseButton) -> String:
	if button == null:
		return "cannot press: the button is null"
	if not button.is_visible_in_tree():
		return "cannot press %s: it is not visible in the tree" % button.name
	if button.disabled:
		return "cannot press %s: it is disabled" % button.name
	button.pressed.emit()
	return ""


## True if count out of total is within the tolerance of the target share.
static func share_ok(count: int, total: int, target: float, tolerance := 0.015) -> bool:
	if total <= 0:
		return false
	# The small extra lets a share exactly at the limit pass despite rounding.
	return absf(float(count) / total - target) <= tolerance + 1e-9


static func _draw_fits(rng: RandomNumberGenerator, draw: Dictionary) -> bool:
	if draw.has("randf"):
		var value := rng.randf()
		return value >= draw["randf"][0] and value < draw["randf"][1]
	if draw.has("randi"):
		var number := rng.randi_range(draw["randi"][0], draw["randi"][1])
		return number >= draw["in"][0] and number <= draw["in"][1]
	return rng.rand_weighted(PackedFloat32Array(draw["weighted"])) == draw["is"]
