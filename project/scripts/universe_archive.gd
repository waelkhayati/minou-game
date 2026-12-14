extends RefCounted
## Local archive of the source data needed to reproduce each universe.

const WaveJourney = preload("res://scripts/wave_journey.gd")
const DIRECTORY: String = "user://universes"
const FORMAT_VERSION: int = 1

const RENDERER_VERSION: int = 1
const DESCRIPTORS: String = "Amber Ancient Astral Aurora Celestial Cobalt Distant Dreaming Echoing Emerald Evensong Golden Indigo Infinite Ivory Luminous Midnight Quiet Sapphire Silken Silver Still Velvet Violet"
const FORMS: String = "Arc Bloom Chorus Cloud Crown Dawn Drift Eclipse Ember Flame Garden Halo Horizon Light Mist Moon Nebula Orbit Petal Prism Ray Ring Star Veil"
const PLACES: String = "Abyss Aerie Archipelago Atlas Basin Bend Citadel Expanse Field Fold Gate Haven Isles Lagoon Meridian Mirror Reach Reef Sea Shore Sky Spire Vale Verge"

var directory: String = DIRECTORY
var last_saved: Dictionary = {}


func save_finished(journey: WaveJourney, palette: String, soundscape: String) -> Error:
	last_saved = {}
	if journey.phase != WaveJourney.Phase.FINISHED or journey.captures.is_empty():
		return ERR_INVALID_PARAMETER

	var captured_waves: Array[Dictionary] = []
	for capture in journey.captures:
		captured_waves.append({
			"lobes": capture.lobes,
			"angle": capture.angle,
			"amplitude": capture.amplitude,
			"precision": capture.precision,
			"color_index": capture.color_index,
		})

	var id: String = Crypto.new().generate_random_bytes(16).hex_encode()
	if id.length() != 32:
		return ERR_CANT_CREATE
	var universe: Dictionary = {
		"id": id,
		"name": suggested_name(journey.seed),
		"favorite": false,
		"renderer_version": RENDERER_VERSION,
		"finished_at_utc": int(Time.get_unix_time_from_system()),
		"seed": journey.seed,
		"difficulty": WaveJourney.PRESET_NAMES[journey.preset],
		"palette": palette,
		"soundscape": soundscape,
		"score": journey.score,
		"precision": journey.precision_sum / captured_waves.size(),
		"capture_count": captured_waves.size(),
		"best_streak": journey.best_streak,
		"best_combo": journey.best_excellent_streak,
		"capture_history": captured_waves,
	}

	var status: Error = _write(universe)
	if status == OK:
		last_saved = universe
	return status


func list_records() -> Array[Dictionary]:
	var records: Array[Dictionary] = []
	if not DirAccess.dir_exists_absolute(directory):
		return records
	for file in DirAccess.get_files_at(directory):
		if file.get_extension() != "cfg":
			continue
		var record: Dictionary = load_record(file.get_basename())
		if not record.is_empty():
			records.append(record)
	return records


func load_record(id: String) -> Dictionary:
	if not _valid_id(id):
		return {}
	var config: ConfigFile = ConfigFile.new()
	if config.load(directory.path_join(id + ".cfg")) != OK:
		return {}
	if config.get_value("universe", "version", 0) != FORMAT_VERSION:
		return {}
	var value: Variant = config.get_value("universe", "record", {})
	if not value is Dictionary or value.get("id") != id:
		return {}
	var captures: Variant = value.get("capture_history")
	if not captures is Array or captures.is_empty():
		return {}
	if value.get("renderer_version", RENDERER_VERSION) != RENDERER_VERSION:
		return {}
	for key in ["palette", "difficulty", "soundscape"]:
		if not value.get(key) is String:
			return {}
	for key in ["seed", "score", "capture_count", "best_combo", "best_streak", "finished_at_utc"]:
		if not value.get(key) is int:
			return {}
	if not value.get("precision") is float:
		return {}
	for capture in captures:
		if not capture is Dictionary:
			return {}
		if not capture.get("lobes") is int or not capture.get("color_index") is int:
			return {}
		for key in ["angle", "amplitude", "precision"]:
			if not capture.get(key) is float or not is_finite(capture[key]):
				return {}
	return value


func update_details(record: Dictionary, title: String, favorite: bool) -> Error:
	var updated: Dictionary = record.duplicate()
	updated["name"] = title.strip_edges().left(60)
	updated["favorite"] = favorite
	if updated["name"].is_empty():
		return ERR_INVALID_PARAMETER
	var status: Error = _write(updated)
	if status == OK:
		record.merge(updated, true)
	return status


func delete_record(record: Dictionary) -> Error:
	var id: String = record.get("id", "")
	if not _valid_id(id):
		return ERR_INVALID_PARAMETER
	return DirAccess.remove_absolute(directory.path_join(id + ".cfg"))


static func suggested_name(seed: int) -> String:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed
	var descriptors: PackedStringArray = DESCRIPTORS.split(" ")
	var forms: PackedStringArray = FORMS.split(" ")
	var places: PackedStringArray = PLACES.split(" ")
	return "%s %s %s" % [
		descriptors[rng.randi_range(0, descriptors.size() - 1)],
		forms[rng.randi_range(0, forms.size() - 1)],
		places[rng.randi_range(0, places.size() - 1)],
	]


static func title_for(record: Dictionary) -> String:
	return record.get("name", suggested_name(int(record.get("seed", 0))))


func _valid_id(id: String) -> bool:
	return id.length() == 32 and id.is_valid_hex_number()


func _write(universe: Dictionary) -> Error:
	var id: String = universe.get("id", "")
	if not _valid_id(id):
		return ERR_INVALID_PARAMETER
	var status: Error = DirAccess.make_dir_recursive_absolute(directory)
	if status != OK:
		return status
	var path: String = directory.path_join(id + ".cfg")
	var staged_path: String = path + ".tmp"
	var config: ConfigFile = ConfigFile.new()
	config.set_value("universe", "version", FORMAT_VERSION)
	config.set_value("universe", "record", universe)
	status = config.save(staged_path)
	if status == OK:
		status = DirAccess.rename_absolute(staged_path, path)
	if status != OK and FileAccess.file_exists(staged_path):
		DirAccess.remove_absolute(staged_path)
	return status
