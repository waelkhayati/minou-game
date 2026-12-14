extends RefCounted
## Local player preferences. Android haptics retain their existing preference file.

const PATH: String = "user://discovery-v1.cfg"
const EFFECTS_LABELS: Array[String] = ["Immersive", "Balanced", "Minimal"]
const EFFECTS_LEVELS: Array[float] = [1.0, 0.6, 0.25]

var music: int = 55
var sound_effects: int = 65
var effects: int = 0
var tutorial_seen: bool = false
var first_light: bool = false


func load_from(path: String = PATH) -> void:
	var config: ConfigFile = ConfigFile.new()
	if config.load(path) != OK or config.get_value("settings", "version", 0) != 1:
		return
	music = _read_int(config, "music", music, 100)
	sound_effects = _read_int(config, "sound_effects", sound_effects, 100)
	effects = _read_int(config, "effects", effects, EFFECTS_LEVELS.size() - 1)
	tutorial_seen = _read_bool(config, "tutorial_seen", tutorial_seen)
	first_light = _read_bool(config, "first_light", first_light)


func save_to(path: String = PATH) -> Error:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("settings", "version", 1)
	config.set_value("settings", "music", music)
	config.set_value("settings", "sound_effects", sound_effects)
	config.set_value("settings", "effects", effects)
	config.set_value("settings", "tutorial_seen", tutorial_seen)
	config.set_value("settings", "first_light", first_light)
	var staged_path: String = path + ".tmp"
	var result: Error = config.save(staged_path)
	if result != OK:
		return result
	return DirAccess.rename_absolute(staged_path, path)


func _read_int(config: ConfigFile, key: String, fallback: int, maximum: int) -> int:
	var value: Variant = config.get_value("settings", key, fallback)
	return clampi(int(value), 0, maximum) if typeof(value) == TYPE_INT else fallback


func _read_bool(config: ConfigFile, key: String, fallback: bool) -> bool:
	var value: Variant = config.get_value("settings", key, fallback)
	return bool(value) if typeof(value) == TYPE_BOOL else fallback
