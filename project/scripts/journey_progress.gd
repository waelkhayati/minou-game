extends RefCounted

const WaveJourney = preload("res://scripts/wave_journey.gd")
const Achievements = preload("res://scripts/journey_achievements.gd")
const DailyResonance = preload("res://scripts/daily_resonance.gd")
const PATH: String = "user://journey-v1.cfg"
const FORMAT_VERSION: int = 1
const CHART_LENGTH: int = 20

var path: String = PATH
var metrics: Dictionary = {}
var records: Dictionary = {}
var daily: Dictionary = {}
var _pairings: Dictionary = {}
var _live_awards: Dictionary = {}
var _archive_imported: bool
var _can_save: bool = true


func load_from_disk() -> void:
	var config: ConfigFile = ConfigFile.new()
	var status: Error = config.load(path)
	if status == ERR_FILE_NOT_FOUND:
		return
	if status != OK or config.get_value("journey", "version", 0) != FORMAT_VERSION:
		_can_save = false
		return
	metrics = _read_dictionary(config, "metrics")
	records = _read_dictionary(config, "records")
	daily = _read_dictionary(config, "daily")
	_pairings = _read_dictionary(config, "pairings")
	_live_awards = _read_dictionary(config, "live_awards")
	_archive_imported = config.get_value("journey", "archive_imported", false) == true


func save() -> Error:
	if not _can_save:
		return ERR_FILE_CORRUPT
	var config: ConfigFile = ConfigFile.new()
	config.set_value("journey", "version", FORMAT_VERSION)
	config.set_value("journey", "metrics", metrics)
	config.set_value("journey", "records", records)
	config.set_value("journey", "daily", daily)
	config.set_value("journey", "pairings", _pairings)
	config.set_value("journey", "live_awards", _live_awards)
	config.set_value("journey", "archive_imported", _archive_imported)
	var staged: String = path + ".tmp"
	var status: Error = config.save(staged)
	return DirAccess.rename_absolute(staged, path) if status == OK else status


func needs_archive_import() -> bool:
	return not _archive_imported and _can_save


func import_archive(universes: Array[Dictionary], first_light: bool) -> void:
	if _archive_imported:
		return
	_archive_imported = true
	universes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["finished_at_utc"] < b["finished_at_utc"])
	for universe: Dictionary in universes:
		var score: int = universe["score"]
		var hits: int = universe["capture_count"]
		_track_record(universe["difficulty"], score, hits, universe["best_combo"], universe["precision"])
		_observe_run(score, hits, universe["best_streak"], universe["best_combo"], universe["precision"])
		_observe_pair(universe["palette"], universe["soundscape"])
		metrics["created"] = int(metrics.get("created", 0)) + 1
		var perfect: int = 0
		var chain: int = 0
		for capture: Dictionary in universe["capture_history"]:
			if float(capture["precision"]) >= WaveJourney.PERFECT_PRECISION:
				perfect += 1
				# Old archives cannot establish which captures were adjacent rounds.
				chain = 1
		_maximum("perfect", perfect)
		_maximum("perfect_chain", chain)
		if universe["difficulty"] == "Expert":
			_maximum("expert_captures", hits)
		elif universe["difficulty"] == "Master":
			_maximum("master_captures", hits)
			_maximum("master_streak", universe["best_streak"])
		_maximum("level", 1 + int(hits / 4.0))
	if first_light:
		metrics["tutorial"] = 1
	_save_or_warn()


func unlocked_achievements() -> PackedStringArray:
	var unlocked: PackedStringArray = Achievements.unlocked(metrics)
	for award: String in _live_awards:
		if not unlocked.has(award):
			unlocked.append(award)
	return unlocked


func award_capture(journey: WaveJourney) -> PackedStringArray:
	var earned: PackedStringArray
	if journey.hits == 0:
		return earned
	var before: PackedStringArray = unlocked_achievements()
	var live_metrics: Dictionary = metrics.duplicate()
	var peaks: Dictionary = _run_peaks(journey)
	for key: String in peaks:
		live_metrics[key] = maxi(int(metrics.get(key, 0)), int(peaks[key]))
	live_metrics["captures"] = maxi(int(metrics.get("captures", 0)), 1)
	for award: String in Achievements.unlocked(live_metrics):
		if not before.has(award):
			_live_awards[award] = true
			earned.append(award)
	if not earned.is_empty():
		_save_or_warn()
	return earned


func _run_peaks(journey: WaveJourney) -> Dictionary:
	var peaks: Dictionary = {
		"score": journey.score,
		"combo": journey.best_excellent_streak,
		"streak": journey.best_streak,
		"perfect": journey.perfect_count,
		"perfect_chain": journey.best_perfect_streak,
		"perfect_waves": journey.best_perfect_wave_count,
		"last_life_chain": journey.best_last_life_streak,
		"last_moment": int(journey.has_last_moment_capture),
		"full_lives": journey.captures_before_loss,
		"level": 1 + int(journey.hits / 4.0),
	}
	if journey.preset == WaveJourney.Preset.EXPERT:
		peaks["expert_captures"] = journey.hits
	elif journey.preset == WaveJourney.Preset.MASTER:
		peaks["master_captures"] = journey.hits
		peaks["master_streak"] = journey.best_streak
	return peaks


func finish_run(journey: WaveJourney, palette: String, soundscape: String, collected: bool, live_earned: PackedStringArray) -> String:
	var before: PackedStringArray = unlocked_achievements()
	var goal: Array = Achievements.next_goal(metrics)
	var previous_progress: int = int(metrics.get(goal[1], 0)) if not goal.is_empty() else 0
	var preset: String = WaveJourney.PRESET_NAMES[journey.preset]
	var precision: float = journey.precision_sum / maxi(journey.hits, 1)
	var best: Dictionary = records.get(preset, {})
	var score_best: bool = journey.score > int(best.get("score", 0))
	var combo_best: bool = journey.best_excellent_streak >= 2 and journey.best_excellent_streak > int(best.get("combo", 0))
	_track_record(preset, journey.score, journey.hits, journey.best_excellent_streak, precision)
	_observe_run(journey.score, journey.hits, journey.best_streak, journey.best_excellent_streak, precision)
	_observe_pair(palette, soundscape)
	var peaks: Dictionary = _run_peaks(journey)
	for key: String in peaks:
		_maximum(key, peaks[key])
	if collected:
		metrics["created"] = int(metrics.get("created", 0)) + 1
	_save_or_warn()

	var newly_unlocked: PackedStringArray = live_earned.duplicate()
	for name: String in unlocked_achievements():
		if not name in before:
			newly_unlocked.append(name)
	if not newly_unlocked.is_empty():
		var suffix: String = " +%d more" % (newly_unlocked.size() - 1) if newly_unlocked.size() > 1 else ""
		var rank: String = Achievements.rank_for(unlocked_achievements().size())
		var promotion: String = "\n" + rank + " rank earned" if rank != Achievements.rank_for(before.size() - live_earned.size()) else ""
		return newly_unlocked[0] + " earned" + suffix + promotion
	if score_best:
		return "%s personal best · %d points" % [preset, journey.score]
	if combo_best:
		return "%s combo record · ×%d" % [preset, journey.best_excellent_streak]
	if not goal.is_empty():
		var value: int = int(metrics.get(goal[1], 0))
		if value >= int(goal[2]):
			return "Goal complete · " + String(goal[0])
		if value > previous_progress:
			return "Goal progress · %d / %d" % [value, goal[2]]
	return ""


func missions_completed(date: String) -> int:
	var entry: Dictionary = daily.get(date, {})
	# The earlier single-mission release stored one completion as a boolean.
	return clampi(int(entry.get("completed", int(entry.get("complete", false)))), 0, DailyResonance.MISSIONS.size())


func complete_mission(date: String) -> void:
	var entry: Dictionary = daily.get(date, {})
	entry["completed"] = mini(missions_completed(date) + 1, DailyResonance.MISSIONS.size())
	daily[date] = entry
	_save_or_warn()


func note_daily_score(date: String, score: int) -> void:
	var entry: Dictionary = daily.get(date, {})
	if score > int(entry.get("score", 0)):
		entry["score"] = score
		daily[date] = entry


func earn(metric: String) -> void:
	if int(metrics.get(metric, 0)) == 0:
		metrics[metric] = 1
		_save_or_warn()


func _track_record(preset: String, score: int, hits: int, combo: int, precision: float) -> void:
	var record: Dictionary = records.get(preset, {})
	record["score"] = maxi(score, int(record.get("score", 0)))
	record["captures"] = maxi(hits, int(record.get("captures", 0)))
	if hits > 0:
		record["precision"] = maxf(precision, float(record.get("precision", 0.0)))
	record["combo"] = maxi(combo, int(record.get("combo", 0)))
	var recent: Array = record.get("recent", [])
	if recent.size() >= CHART_LENGTH:
		recent.pop_front()
	recent.append(score)
	record["recent"] = recent
	records[preset] = record


func _observe_run(score: int, hits: int, streak: int, combo: int, precision: float) -> void:
	metrics["runs"] = int(metrics.get("runs", 0)) + 1
	metrics["captures"] = int(metrics.get("captures", 0)) + hits
	_maximum("score", score)
	_maximum("streak", streak)
	_maximum("combo", combo)
	if precision >= 0.95:
		_maximum("precision_captures", hits)


func _observe_pair(palette: String, soundscape: String) -> void:
	var sounds: Dictionary = _pairings.get(palette, {})
	sounds[soundscape] = true
	_pairings[palette] = sounds
	var unique_sounds: Dictionary = {}
	var combinations: int = 0
	for discovered: Dictionary in _pairings.values():
		unique_sounds.merge(discovered)
		combinations += discovered.size()
	metrics["palettes"] = _pairings.size()
	metrics["soundscapes"] = unique_sounds.size()
	metrics["pairings"] = combinations


func _maximum(metric: String, value: int) -> void:
	metrics[metric] = maxi(value, int(metrics.get(metric, 0)))


func _save_or_warn() -> void:
	var status: Error = save()
	if status != OK:
		push_warning("Could not save journey progress (%s)." % error_string(status))


func _read_dictionary(config: ConfigFile, key: String) -> Dictionary:
	var value: Variant = config.get_value("journey", key, {})
	return value if value is Dictionary else {}
