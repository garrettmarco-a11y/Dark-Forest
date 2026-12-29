extends RefCounted
## The maths of the galactic map's chart: T18 to T22 and T26 of hub/specs/galactic_map.md
## (R5, R6, R9). Numbers are literals copied from the spec, entries are written by hand.

## The chart at 1280x720 (R12).
const CENTRE := Vector2(466, 310)
const RADIUS := 282.0

const SECTORS: Array[StringName] = [&"N", &"NE", &"E", &"SE", &"S", &"SW", &"W", &"NW"]
const LINES: Array[float] = [22.5, 67.5, 112.5, 157.5, 202.5, 247.5, 292.5, 337.5]

## The table of R6: low, high, and the ends in pixels from the centre.
const STRETCHED := [
	[59, 69, 166.4, 194.6],
	[1, -2, 2.8, 22.8],
	[1, 6, 2.8, 22.8],
	[95, 105, 262.0, 282.0],
	[103, 113, 262.0, 282.0],
]


## An entry with the twelve keys of R1.
func _entry(kind: StringName, bearing: int, distance: float) -> Dictionary:
	return {
		"kind": kind, "bearing": bearing, "sector": &"E", "distance": distance, "sharp": true,
		"low": 0, "high": 0, "stage": &"", "turn": 0, "turns_left": 0, "designation": "",
		"world": {},
	}


func _stretched(bearing: int, low: int, high: int) -> Dictionary:
	var entry := _entry(&"SIGNAL", bearing, 0)
	entry.merge({"sharp": false, "low": low, "high": high}, true)
	return entry


## Returns "" if the two places are at most the tolerance apart.
func _near(what: String, place: Vector2, expected: Vector2, tolerance := 0.001) -> String:
	if place.distance_to(expected) <= tolerance:
		return ""
	return "%s is at %s, not %s; " % [what, place, expected]


func _finds(what: String, entries: Array[Dictionary], pointer: Vector2, expected: int) -> String:
	var found := MapChart.mark_at(entries, pointer, CENTRE, RADIUS)
	return "" if found == expected else "%s: found %d, not %d; " % [what, found, expected]


# --- The chart (R5) ---

func test_t18_point_at_the_compass_points() -> String:
	var problems := ""
	for row in [
		[0, 50, Vector2(400, 200)], [90, 50, Vector2(500, 300)],
		[180, 50, Vector2(400, 400)], [270, 50, Vector2(300, 300)],
		[0, 100, Vector2(400, 100)], [90, 100, Vector2(600, 300)],
		[180, 100, Vector2(400, 500)], [270, 100, Vector2(200, 300)],
	]:
		problems += _near("%d degrees, %d ly" % [row[0], row[1]],
				MapChart.point(row[0], row[1], Vector2(400, 300), 200), row[2])
	return problems


func test_t19_point_between_at_the_centre_and_beyond_the_rim() -> String:
	var problems := ""
	for row in [
		[45, 100, Vector2(541.421, 158.579)], [0, 0, Vector2(400, 300)],
		[0, 108, Vector2(400, 100)], [0, 150, Vector2(400, 100)],
	]:
		problems += _near("%d degrees, %d ly" % [row[0], row[1]],
				MapChart.point(row[0], row[1], Vector2(400, 300), 200), row[2])
	return problems


func test_point_takes_fractions() -> String:
	# 200 x 0.265 = 53; sin and cos of 22.5 degrees are 0.382683 and 0.923880.
	return _near("90 degrees, 26.5 ly",
			MapChart.point(90, 26.5, Vector2(400, 300), 200), Vector2(453, 300)) \
			+ _near("22.5 degrees, 100 ly",
			MapChart.point(22.5, 100, Vector2(400, 300), 200), Vector2(476.5367, 115.2241))


func test_t20_rings_lines_and_names() -> String:
	if MapChart.RING_DISTANCES != ([25, 50, 75, 100] as Array[int]):
		return "the rings are at %s" % [MapChart.RING_DISTANCES]
	var lines := MapChart.line_bearings()
	if lines != LINES:
		return "the lines are at %s" % [lines]
	var bearings := MapChart.sector_bearings()
	if bearings.keys() != SECTORS or bearings.keys() != Ids.SECTORS:
		return "the names are %s" % [bearings.keys()]
	if bearings.values() != [0, 45, 90, 135, 180, 225, 270, 315]:
		return "the names are at %s" % [bearings.values()]
	for i in 8:
		var bearing: float = bearings[SECTORS[i]]
		# The line before north is the last one, at 337.5 degrees.
		var before := lines[i - 1] if i > 0 else lines[7] - 360.0
		if bearing - before != 22.5 or lines[i] - bearing != 22.5:
			return "%s is not halfway between two lines" % SECTORS[i]
	return ""


func test_t21_centre_and_radius_of_a_canvas() -> String:
	for row in [
		[Vector2(932, 620), Vector2(466, 310), 282.0],
		[Vector2(1572, 980), Vector2(786, 490), 462.0],
		[Vector2(40, 40), Vector2(20, 20), 0.0],
	]:
		var centre := MapChart.centre_of(row[0])
		var radius := MapChart.radius_of(row[0])
		if centre != row[1] or radius != row[2]:
			return "for %s they are %s and %s" % [row[0], centre, radius]
	return ""


func test_sector_names_are_14_outside_the_rim() -> String:
	var places := MapChart.sector_name_places(CENTRE, RADIUS)
	if places.keys() != SECTORS:
		return "the names are %s" % [places.keys()]
	# 282 + 14 = 296, and 296 x 0.707107 = 209.3036.
	var offsets := [
		Vector2(0, -296), Vector2(209.3036, -209.3036), Vector2(296, 0), Vector2(209.3036, 209.3036),
		Vector2(0, 296), Vector2(-209.3036, 209.3036), Vector2(-296, 0), Vector2(-209.3036, -209.3036),
	]
	var problems := ""
	for i in 8:
		problems += _near(SECTORS[i], places[SECTORS[i]], CENTRE + offsets[i])
	return problems


func test_distances_are_on_their_rings_at_the_first_line() -> String:
	var places := MapChart.distance_label_places(Vector2(400, 300), 200)
	if places.keys() != ["25 ly", "50 ly", "75 ly", "100 ly"]:
		return "the distances are %s" % [places.keys()]
	# 200 x sin and cos of 22.5 degrees, by quarters.
	var problems := ""
	for i in 4:
		var share := (i + 1) / 4.0
		problems += _near(places.keys()[i], places.values()[i],
				Vector2(400 + 76.5367 * share, 300 - 184.7759 * share))
	return problems


# --- The stretched mark (R6) ---

func test_t22_ends_of_the_stretched_mark() -> String:
	var problems := ""
	for row in STRETCHED:
		var ends := MapChart.stretched_ends(_stretched(90, row[0], row[1]), CENTRE, RADIUS)
		var what := "%d to %d" % [row[0], row[1]]
		if ends.size() != 2:
			return "%s has %d ends" % [what, ends.size()]
		problems += _near(what + ", near end", ends[0], CENTRE + Vector2(row[2], 0), 0.1)
		problems += _near(what + ", far end", ends[1], CENTRE + Vector2(row[3], 0), 0.1)
	return problems


## Every range the readout can print, at several bearings: at least 20 long, inside the
## circle, on the bearing and with the near end first.
func test_t22_stretched_mark_is_never_short() -> String:
	for bearing in [0, 37, 90, 200, 315]:
		var outward := (MapChart.point(bearing, 100, CENTRE, RADIUS) - CENTRE) / RADIUS
		for reading in range(-7, 109):
			var low := maxi(reading - 5, 1)
			var high := mini(reading + 5, 120)
			var ends := MapChart.stretched_ends(_stretched(bearing, low, high), CENTRE, RADIUS)
			var what := "%d to %d at %d degrees: %s" % [low, high, bearing, ends]
			var near := (ends[0] - CENTRE).dot(outward)
			var far := (ends[1] - CENTRE).dot(outward)
			if far - near < 20 - 0.001:
				return "too short, " + what
			if near < 0 or far > RADIUS + 0.001:
				return "outside, " + what
			var problem := _near(what, ends[0], CENTRE + outward * near) \
					+ _near(what, ends[1], CENTRE + outward * far)
			if problem != "":
				return "not on the bearing, " + problem
	return ""


# --- The mark under the pointer (R9) ---

func test_t26_reach_of_a_mark() -> String:
	var entries: Array[Dictionary] = [_entry(&"QUIET", 90, 50)]
	# 282 / 2 = 141 to the right of the centre.
	var mark := Vector2(607, 310)
	var problems := _finds("on it", entries, mark, 0)
	for side: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		problems += _finds("11.9 beside it", entries, mark + side * 11.9, 0)
		problems += _finds("12 beside it", entries, mark + side * 12, 0)
		problems += _finds("12.1 beside it", entries, mark + side * 12.1, -1)
	return problems


func test_t26_nearest_mark_is_found() -> String:
	# At 141 and 151 pixels from the centre.
	var quiet := _entry(&"QUIET", 90, 50)
	var returned := _entry(&"RETURNED", 90, 15100 / 282.0)
	var pointer := Vector2(610, 310)
	return _finds("the first is nearer", [quiet, returned], pointer, 0) \
			+ _finds("the second is nearer", [returned, quiet], pointer, 1)


func test_t26_later_of_two_equally_near_is_found() -> String:
	var quiet := _entry(&"QUIET", 90, 50)
	var returned := _entry(&"RETURNED", 90, 50)
	var problems := _finds("on one point", [quiet, returned], Vector2(607, 310), 1) \
			+ _finds("beside one point", [quiet, returned], Vector2(610, 310), 1)
	# On opposite sides of the pointer, where the places are rounded differently.
	for bearing in 180:
		var pair: Array[Dictionary] = [_entry(&"QUIET", bearing, 4), _entry(&"RETURNED", bearing + 180, 4)]
		problems += _finds("both sides, %d degrees" % bearing, pair, CENTRE, 1)
	return problems


func test_t26_sharp_mark_before_the_stretched_one() -> String:
	# The middle of 59 to 69 is 64: 282 x 0.64 = 180.48. The far end is at 194.58.
	var quiet := _entry(&"QUIET", 90, 64)
	var bar := _stretched(90, 59, 69)
	var middle := Vector2(646.48, 310)
	return _finds("on the world", [quiet, bar], middle, 0) \
			+ _finds("on the end of the bar", [quiet, bar], Vector2(660.58, 310), 1) \
			+ _finds("on the bar beside the world", [quiet, bar], middle + Vector2(5, 0), 0) \
			+ _finds("the bar first in the list", [bar, quiet], middle, 1)


func test_reach_of_the_stretched_mark() -> String:
	var bar: Array[Dictionary] = [_stretched(90, 59, 69)]
	# Its ends are 166.38 and 194.58 to the right of the centre.
	return _finds("above its middle", bar, Vector2(646.48, 298.1), 0) \
			+ _finds("too far above", bar, Vector2(646.48, 297.9), -1) \
			+ _finds("beyond the far end", bar, Vector2(672.48, 310), 0) \
			+ _finds("too far beyond", bar, Vector2(672.68, 310), -1) \
			+ _finds("before the near end", bar, Vector2(620.48, 310), 0) \
			+ _finds("too far before", bar, Vector2(620.28, 310), -1)


func test_mark_beyond_the_rim_is_found_at_the_rim() -> String:
	var entries: Array[Dictionary] = [_entry(&"STRUCK", 90, 150)]
	# The rim is at 466 + 282 = 748; without the limit the mark would be at 889.
	return _finds("on the rim", entries, Vector2(748, 310), 0) \
			+ _finds("beyond the rim", entries, Vector2(889, 310), -1)


func test_no_entries_give_no_mark() -> String:
	return _finds("no entries", [], CENTRE, -1)
