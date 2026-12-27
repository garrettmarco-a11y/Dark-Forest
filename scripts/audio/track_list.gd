class_name TrackList
extends RefCounted
## Reads the list of music tracks and says which track is next
## (hub/specs/music.md R2, R3). Plays nothing and keeps nothing.


## Returns {"title": String, "gameplay": Array}, the names as they stand in the list,
## or an empty dictionary if any part of the list is unreadable.
static func read(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	# JSON.parse_string would write an engine error for bad JSON.
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK or not json.data is Dictionary:
		return {}
	var title: Variant = json.data.get("title")
	var gameplay: Variant = json.data.get("gameplay")
	if not _is_name(title) or not gameplay is Array or gameplay.is_empty():
		return {}
	if not gameplay.all(_is_name):
		return {}
	return {"title": title, "gameplay": gameplay}


## Returns the place after the given one, the first after the last, or -1 for an empty
## list. It goes by the place because a file may be in the list more than once.
static func next_position(tracks: Array, position: int) -> int:
	if tracks.is_empty():
		return -1
	if position < -1 or position >= tracks.size() - 1:
		return 0
	return position + 1


static func _is_name(value: Variant) -> bool:
	return value is String and value != ""
