class_name MusicSettings
extends RefCounted
## Reads and writes the volume of the music in a settings file
## (hub/specs/music.md R8, R9). Keeps nothing between calls.

const SECTION := "music"
const KEY := "volume"


## Returns the volume in percent, or the default if the file holds no usable one.
static func read_volume(path: String) -> int:
	var config := ConfigFile.new()
	if config.load(path) != OK or not config.has_section_key(SECTION, KEY):
		return Balance.DEFAULT_MUSIC_VOLUME
	var value: Variant = config.get_value(SECTION, KEY)
	if value is int:
		return clampi(value, Balance.MUSIC_VOLUME_MIN, Balance.MUSIC_VOLUME_MAX)
	if value is float and not is_nan(value):
		# Clamped first: an infinite number cannot be rounded.
		return roundi(clampf(value, Balance.MUSIC_VOLUME_MIN, Balance.MUSIC_VOLUME_MAX))
	return Balance.DEFAULT_MUSIC_VOLUME


## Keeps everything else in the file, except comments. Returns whether it was written.
static func write_volume(path: String, percent: int) -> bool:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		# A failed load may leave a part of the file behind.
		config = ConfigFile.new()
	config.set_value(SECTION, KEY, percent)
	return config.save(path) == OK
