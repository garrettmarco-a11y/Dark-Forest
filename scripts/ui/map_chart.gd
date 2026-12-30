class_name MapChart
extends RefCounted
## The maths of the galactic map's chart (hub/specs/galactic_map.md R5, R6, R9, R14): where a
## bearing and a distance lie, the rings, the lines and the names with their places, the
## ends of the stretched mark, the wedge of a sector, and the mark and the sector under
## the pointer. Nothing is shown or kept here and nothing given is changed. Bearings are
## in degrees, clockwise from the top; distances in light-years; places in pixels.
##
## An entry is a dictionary with the keys of R1.

# --- The chart (R5) ---

const RING_DISTANCES: Array[int] = [25, 50, 75, 100]
## The distance of the rim. What is further away is on the rim.
const RIM_DISTANCE := 100.0
## Between the rim and the nearest edge of the canvas, as room for the sector names.
const RIM_MARGIN := 28.0
## How far outside the rim the middle of a sector name is.
const NAME_OFFSET := 14.0
## The sector line on which the distances of the rings stand.
const DISTANCE_LABEL_BEARING := 22.5
const DISTANCE_LABEL_TEXT := "%d ly"

# --- The marks (R6, R9) ---

const STRETCH_MIN_LENGTH := 20.0
const HIT_RADIUS := 12.0
## Places are rounded, so lengths that differ by less than this count as equal.
const ROUNDING := 0.001

# --- The sectors (R14) ---

## The steps on the rim from one side of a wedge to the other.
const WEDGE_STEPS := 32
## A bearing less than this many degrees before a sector line counts as on it.
const LINE_ROUNDING := 0.001


# --- The chart (R5) ---

static func centre_of(canvas_size: Vector2) -> Vector2:
	return canvas_size / 2.0


static func radius_of(canvas_size: Vector2) -> float:
	return maxf(minf(canvas_size.x, canvas_size.y) / 2.0 - RIM_MARGIN, 0.0)


## The direction of a bearing on the screen, with length 1. y grows downward.
static func direction(bearing: float) -> Vector2:
	var angle := deg_to_rad(bearing)
	return Vector2(sin(angle), -cos(angle))


static func point(bearing: float, distance: float, centre: Vector2, radius: float) -> Vector2:
	return centre + direction(bearing) * _pixels(distance, radius)


## The bearings of the lines between the sectors, clockwise.
static func line_bearings() -> Array[float]:
	var result: Array[float] = []
	for i in Ids.SECTORS.size():
		result.append((i + 0.5) * Balance.SECTOR_DEGREES)
	return result


## The bearing of the middle of each sector, by its name, in the order of Ids.SECTORS.
static func sector_bearings() -> Dictionary[StringName, int]:
	var result: Dictionary[StringName, int] = {}
	for i in Ids.SECTORS.size():
		result[Ids.SECTORS[i]] = i * Balance.SECTOR_DEGREES
	return result


## The middle of each sector name.
static func sector_name_places(centre: Vector2, radius: float) -> Dictionary[StringName, Vector2]:
	var result: Dictionary[StringName, Vector2] = {}
	var bearings := sector_bearings()
	for sector in bearings:
		result[sector] = centre + direction(bearings[sector]) * (radius + NAME_OFFSET)
	return result


## The middle of each ring's distance, by its text, from the inner ring to the rim.
static func distance_label_places(centre: Vector2, radius: float) -> Dictionary[String, Vector2]:
	var result: Dictionary[String, Vector2] = {}
	for distance in RING_DISTANCES:
		result[DISTANCE_LABEL_TEXT % distance] = point(DISTANCE_LABEL_BEARING, distance, centre, radius)
	return result


# --- The marks (R6, R9) ---

## The near and the far end, in this order, of a SIGNAL that is not sharp.
static func stretched_ends(entry: Dictionary, centre: Vector2, radius: float) -> Array[Vector2]:
	var near := _pixels(entry["low"], radius)
	var far := _pixels(maxf(entry["low"], entry["high"]), radius)
	far = maxf(far, near + STRETCH_MIN_LENGTH)
	if far > radius:
		far = radius
		near = minf(near, radius - STRETCH_MIN_LENGTH)
	var outward := direction(entry["bearing"])
	return [centre + outward * near, centre + outward * far]


## The index of the entry whose mark the pointer finds, or -1. The nearest sharp mark
## goes before a stretched one, and of equally near ones the later, which is on top.
static func mark_at(entries: Array[Dictionary], pointer: Vector2, centre: Vector2, radius: float) -> int:
	var sharp := _nearest(entries, true, pointer, centre, radius)
	return sharp if sharp != -1 else _nearest(entries, false, pointer, centre, radius)


# --- The sectors (R14) ---

## The points of a sector's wedge: the centre, then those on the rim, clockwise from the
## sector line before the sector's middle to the one after it.
static func wedge(sector: StringName, centre: Vector2, radius: float) -> PackedVector2Array:
	var step := float(Balance.SECTOR_DEGREES) / WEDGE_STEPS
	var first := sector_bearings()[sector] - Balance.SECTOR_DEGREES / 2.0
	var points := PackedVector2Array([centre])
	for i in WEDGE_STEPS + 1:
		# Below 360, so that two neighbours work out the same points on their line.
		var bearing := fposmod(first + i * step, Balance.BEARING_DEGREES)
		points.append(point(bearing, RIM_DISTANCE, centre, radius))
	return points


## The sector under the pointer. On a sector line it is the next one clockwise. Empty
## outside the rim and exactly at the centre, where all sectors meet.
static func sector_at(pointer: Vector2, centre: Vector2, radius: float) -> StringName:
	var offset := pointer - centre
	if offset == Vector2.ZERO or offset.length() > radius + ROUNDING:
		return &""
	var bearing := fposmod(rad_to_deg(atan2(offset.x, -offset.y)), Balance.BEARING_DEGREES)
	var from_first_line := bearing + Balance.SECTOR_DEGREES / 2.0 + LINE_ROUNDING
	return Ids.SECTORS[int(from_first_line / Balance.SECTOR_DEGREES) % Ids.SECTORS.size()]


# --- Helpers ---

## The nearest mark within reach among the sharp or among the stretched ones, or -1.
static func _nearest(entries: Array[Dictionary], sharp: bool, pointer: Vector2,
		centre: Vector2, radius: float) -> int:
	var found := -1
	var shortest := HIT_RADIUS
	for i in entries.size():
		if entries[i]["sharp"] != sharp:
			continue
		var length := pointer.distance_to(_closest_place(entries[i], pointer, centre, radius))
		if length <= shortest + ROUNDING:
			found = i
			shortest = minf(shortest, length)
	return found


## The place of the mark that is closest to the pointer: its middle, or for a stretched
## one a point on the line between its ends.
static func _closest_place(entry: Dictionary, pointer: Vector2, centre: Vector2, radius: float) -> Vector2:
	if entry["sharp"]:
		return point(entry["bearing"], entry["distance"], centre, radius)
	var ends := stretched_ends(entry, centre, radius)
	return Geometry2D.get_closest_point_to_segment(pointer, ends[0], ends[1])


## How far from the centre a distance is on the chart.
static func _pixels(distance: float, radius: float) -> float:
	return radius * clampf(distance, 0.0, RIM_DISTANCE) / RIM_DISTANCE
