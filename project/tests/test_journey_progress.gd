extends SceneTree

const JourneyScene = preload("res://scenes/journey.tscn")
const Progress = preload("res://scripts/journey_progress.gd")
const Achievements = preload("res://scripts/journey_achievements.gd")
const Daily = preload("res://scripts/daily_resonance.gd")
const WaveJourney = preload("res://scripts/wave_journey.gd")

var failures: int


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	root.size = Vector2i(450, 1000)
	var screen = JourneyScene.instantiate()
	var suffix: String = Crypto.new().generate_random_bytes(8).hex_encode()
	var directory: String = "user://journey-test-" + suffix
	screen._progress.path = directory + ".cfg"
	screen._universe_archive.directory = directory
	root.add_child(screen)
	screen.set_process(false)

	screen._restore_journey_setup()
	screen._activate_card()
	_capture(screen.journey, 1, screen)
	_check(screen._achievement_toast.is_visible_in_tree(), "first capture shows the live achievement notification")
	_check(screen._mission_panel.is_visible_in_tree(), "daily mission and achievement can coexist")
	_check(screen.get_node("%AchievementName").text == "First Resonance", "achievement notification names the award")
	var live_save: Progress = Progress.new()
	live_save.path = screen._progress.path
	live_save.load_from_disk()
	_check(live_save.unlocked_achievements().has("First Resonance") and live_save.records.is_empty(),
		"live achievement survives reload before the run ends")
	_check(screen._progress.award_capture(screen.journey).is_empty(), "repeated evaluation does not notify again")
	_check(not Achievements.unlocked({"combo": 9}).has("Harmonic Chain")
		and Achievements.unlocked({"combo": 10}).has("Harmonic Chain")
		and Achievements.unlocked({"combo": 20}).has("Stellar Continuum"), "advanced combo achievements use progressive thresholds")
	await _frame("achievement-toast")
	_capture(screen.journey, 2, screen)
	screen.journey.advance(120.0)
	screen._refresh()
	_check(screen._progress.records["Classic"]["combo"] == 3, "Classic combo record")
	_check(Achievements.unlocked(screen._progress.metrics).has("Ignition"), "three-capture achievement")
	_check(Achievements.rank_for(3) == "Seeker" and Achievements.rank_for(30) == "Infinite", "rank thresholds")
	_check(screen._result_progress.visible, "results surface achievement and rank")
	await _frame("results")

	screen._difficulty.select(WaveJourney.Preset.EXPERT)
	screen._activate_card()
	_capture(screen.journey, 1)
	screen.journey.advance(120.0)
	screen._refresh()
	_check(screen._progress.records["Expert"]["combo"] == 1, "Expert record stays separate")
	_check(screen._progress.records["Classic"]["combo"] == 3, "Expert leaves the Classic best intact")

	# Upgrade from a pre-progression gallery and reopen the journal twice.
	var migrated: Progress = Progress.new()
	migrated.path = directory + "-migration.cfg"
	migrated.import_archive(screen._universe_archive.list_records(), true)
	_check(migrated.metrics["captures"] == 4 and migrated.metrics["tutorial"] == 1, "archive and First Light migrate")
	var reloaded: Progress = Progress.new()
	reloaded.path = migrated.path
	reloaded.load_from_disk()
	reloaded.import_archive(screen._universe_archive.list_records(), true)
	_check(reloaded.metrics["created"] == 2 and reloaded.metrics["runs"] == 2, "migration is idempotent")

	screen._return_to_menu()
	screen._identity.get_node("%MyJourney").pressed.emit()
	_check(screen._journal.visible, "journal opens from home")
	await _frame("records")
	screen._journal._tabs[1].pressed.emit()
	await _frame("awards")
	screen._journal._tabs[2].pressed.emit()
	await _frame("daily")
	var date: String = Daily.today()
	_check(Daily.mission_for("2026-12-11", 0) != Daily.mission_for("2026-12-12", 0), "first goal rotates")
	screen._progress.daily.erase(date)
	screen._difficulty.select(WaveJourney.Preset.EXPERT)
	screen._journal._start_daily()
	_check(screen.journey.preset == WaveJourney.Preset.EXPERT and screen._mission_panel.is_visible_in_tree(),
		"Daily launches regular gameplay with the selected difficulty and objective")
	await _frame("mission-hud")
	var current_round: RefCounted = screen.journey.round_data
	var target: int = Daily.mission_for(date, 0)[3]
	_capture(screen.journey, target, screen)
	_check(screen._progress.missions_completed(date) == 1, "first objective clears during gameplay")
	_check(screen.get_node("%DailyObjectiveTitle").text.ends_with(Daily.mission_for(date, 1)[0]), "next objective replaces the cleared one")
	_check(current_round != screen.journey.round_data and screen.journey.hits == target and screen.journey.lives == 3,
		"objective advance keeps the run active")
	for index in range(1, Daily.MISSIONS.size()):
		_capture(screen.journey, Daily.mission_for(date, index)[3], screen)
	_check(not screen._mission_panel.is_visible_in_tree(), "objective clears from HUD when all goals finish")

	screen.journey.advance(120.0)
	screen._refresh()
	_check(screen._difficulty_field.visible and screen._progress.records["Expert"]["captures"] > 1,
		"mission progress counts toward regular records")
	_check(screen._progress.daily[date]["score"] == screen.journey.score, "daily best stores the regular run score")
	screen._daily_date = "2001-01-01"
	screen._activate_card()
	_check(screen._daily_date == date and not screen._journal.visible, "retry uses today's objectives within regular play")
	var persisted: Progress = Progress.new()
	persisted.path = screen._progress.path
	persisted.load_from_disk()
	_check(persisted.missions_completed(date) == 3 and persisted.records["Expert"]["captures"] > 1,
		"completed daily goals and regular records reload")

	for file: String in DirAccess.get_files_at(directory):
		DirAccess.remove_absolute(directory.path_join(file))
	DirAccess.remove_absolute(directory)
	DirAccess.remove_absolute(migrated.path)
	DirAccess.remove_absolute(screen._progress.path)
	screen.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: journal, achievements, rank, migration, regular records and daily objectives")
	quit(failures)


func _capture(journey: WaveJourney, count: int, screen: Control = null) -> void:
	for index in range(count):
		journey.advance(journey.round_data.meetings[0])
		journey.tap()
		if screen != null:
			screen.call("_refresh")
		journey.advance(journey.cooldown_left)


func _frame(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://.godot/sprint-8/" + name + ".png")


func _check(condition: bool, label: String) -> void:
	if not condition:
		printerr("FAIL: ", label)
		failures += 1
