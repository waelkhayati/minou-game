extends SceneTree

const JourneyScene = preload("res://scenes/journey.tscn")

var _failures: int


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var screen = JourneyScene.instantiate()
	screen._universe_archive.directory = "user://universe-test-" + Crypto.new().generate_random_bytes(8).hex_encode()
	var directory: String = screen._universe_archive.directory
	root.add_child(screen)
	screen.set_process(false)
	screen._restore_journey_setup()

	screen._activate_card()
	screen.journey.advance(120.0)
	screen._refresh()
	_check(not DirAccess.dir_exists_absolute(directory), "zero-capture journey leaves no archive")

	screen._activate_card()
	var seed: int = screen.journey.seed
	screen.journey.advance(screen.journey.round_data.meetings[0])
	screen.journey.tap()
	screen.journey.advance(120.0)
	screen._refresh()

	var files: PackedStringArray = DirAccess.get_files_at(directory)
	_check(files.size() == 1, "completed journey archives once")
	if files.size() == 1:
		var config: ConfigFile = ConfigFile.new()
		var path: String = directory.path_join(files[0])
		_check(config.load(path) == OK, "archive reopens from disk")
		_check(config.get_value("universe", "version", 0) == 1, "archive format is versioned")
		var record: Dictionary = config.get_value("universe", "record", {})
		_check(record.get("seed") == seed and record.get("capture_count") == 1, "seed and capture count survive reload")
		var captures: Array = record.get("capture_history", [])
		_check(captures.size() == 1 and is_equal_approx(captures[0].precision, 1.0), "exact capture survives reload")
		screen._open_settings()
		screen._close_settings()
		screen._refresh()
		_check(DirAccess.get_files_at(directory) == files, "returning to results does not duplicate artwork")
		DirAccess.remove_absolute(path)
		DirAccess.remove_absolute(directory)
	screen.free()
	if _failures == 0:
		print("PASS: completed journey archive, empty results and repeat result views")
	quit(_failures)


func _check(condition: bool, label: String) -> void:
	if not condition:
		printerr("FAIL: ", label)
		_failures += 1
