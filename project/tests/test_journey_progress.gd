extends SceneTree

const JourneyScene = preload("res://scenes/journey.tscn")
const Catalog = preload("res://scripts/constellation_catalog.gd")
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
	await _frame("constellation")
	screen._journal._tabs[1].pressed.emit()
	await _frame("records")
	screen._journal._tabs[2].pressed.emit()
	await _frame("awards")
	screen._journal._tabs[3].pressed.emit()
	var date: String = Daily.FIRST_DAY
	var today: String = Daily.today()
	screen._progress.daily.erase(date)
	screen._journal.open(screen._progress, true)
	_check_daily_cards(screen._journal._content, today, 0)
	await _frame("daily")

	screen._difficulty.select(WaveJourney.Preset.EXPERT)
	screen._journal._start_daily()
	_set_daily_date(screen, date)
	_check(screen.journey.preset == WaveJourney.Preset.EXPERT and screen._mission_panel.is_visible_in_tree(),
		"Daily launches regular gameplay with the selected difficulty and objective")
	await _frame("mission-hud")
	var current_round: RefCounted = screen.journey.round_data
	var target: int = Daily.mission_for(date, 0)[3]
	_capture(screen.journey, target - 1, screen)
	_timeout(screen)
	_check(screen._mission_value == 19, "a lost heart does not reset the total Excellent captures")
	_capture(screen.journey, 1, screen)
	_check(screen._progress.missions_completed(date) == 1, "first objective clears during gameplay")
	_check(screen.get_node("%DailyObjectiveTitle").text.ends_with(Daily.mission_for(date, 1)[0]), "next objective replaces the cleared one")
	_check(screen.get_node("%DailyCelebration").is_visible_in_tree()
		and screen.get_node("%DailyCelebrationLine").text.begins_with(Daily.mission_for(date, 0)[0]),
		"daily completion shows the guide while the next objective is active")
	await _frame("daily-guide-celebration")

	_check(current_round != screen.journey.round_data and screen.journey.hits == target and screen.journey.lives == 2,
		"objective advance keeps the run active")
	_capture(screen.journey, 4, screen)
	_timeout(screen)
	_check(screen._mission_value == 0, "a lost heart resets the five-capture streak")
	_capture(screen.journey, 5, screen)
	_check(screen._progress.missions_completed(date) == 2 and screen._mission_value == 0,
		"activating Unbroken Sky does not count earlier score")
	_capture(screen.journey, 1, screen)
	_check(screen._mission_value == 0, "Unbroken Sky cannot progress in a run that lost a heart")
	screen.journey.advance(120.0)
	screen._refresh()
	var first_score: int = screen.journey.score
	screen._activate_card()
	_set_daily_date(screen, date)
	_capture(screen.journey, 3, screen)
	_check(screen._mission_value == screen.journey.score, "new full-heart run counts score for Unbroken Sky")
	_timeout(screen)
	_check(screen._mission_value == 0, "Unbroken Sky loses its score progress after a timeout")
	screen.journey.advance(120.0)
	screen._refresh()
	screen._activate_card()
	_set_daily_date(screen, date)
	for index in range(100):
		_capture(screen.journey, 1, screen)
		if screen._progress.missions_completed(date) == 3:
			break
	_check(screen.journey.score >= 10000 and screen.journey.lives == 3
		and screen._progress.missions_completed(date) == 3, "10,000 points at full hearts clears Unbroken Sky")
	_check(not screen._mission_panel.is_visible_in_tree(), "objective clears from HUD when all goals finish")

	_check(screen.get_node("%DailyCelebrationLine").text.contains("All three goals"),
		"last task shows the full daily completion line")
	screen.get_node("%DailyCelebrationTimer").stop()
	screen.get_node("%DailyCelebrationTimer").timeout.emit()
	_check(not screen.get_node("%DailyCelebration").visible, "daily dialogue dismisses automatically")

	screen.journey.advance(120.0)
	screen._refresh()
	_check(screen._difficulty_field.visible and screen._progress.records["Expert"]["captures"] > 1,
		"mission progress counts toward regular records")
	_check(screen._progress.daily[date]["score"] == maxi(first_score, screen.journey.score), "daily best stores the regular run score")
	screen._daily_date = "2001-01-01"
	screen._activate_card()
	_check(screen._daily_date == today and not screen._journal.visible, "retry uses today's objectives within regular play")
	var persisted: Progress = Progress.new()
	persisted.path = screen._progress.path
	persisted.load_from_disk()
	_check(persisted.missions_completed(date) == 3 and persisted.records["Expert"]["captures"] > 1,
		"completed daily goals and regular records reload")

	if today != date:
		screen._progress.daily[today] = screen._progress.daily[date].duplicate()
	screen._journal.open(screen._progress, true)
	_check_daily_cards(screen._journal._content, today, 3)
	await _frame("daily-completed")

	var goal_progress: Progress = Progress.new()
	goal_progress.path = directory + "-goal.cfg"
	goal_progress.metrics = {"captures": 10, "combo": 3, "perfect": 1, "score": 1000}
	screen._journal.open(goal_progress)
	var goal_card: Node = screen._journal._content.get_child(1)
	_check((goal_card.get_child(0).get_child(3) as Label).text == "Best streak: 3 of 5",
		"Records identifies 3 of 5 as the player's best streak")
	await _frame("records-next-goal")
	var goal_run: WaveJourney = WaveJourney.new()
	goal_run.begin(1314)
	_capture(goal_run, 2)
	goal_run.advance(120.0)
	goal_progress.finish_run(goal_run, "Nebula", "Celestial Drift", false, [])
	_check(goal_progress.metrics["combo"] == 3, "shorter finished streaks do not add to the goal")
	goal_run.begin(1314)
	_capture(goal_run, 5)
	goal_run.advance(120.0)
	goal_progress.finish_run(goal_run, "Nebula", "Celestial Drift", false, [])
	goal_progress.load_from_disk()
	_check(goal_progress.metrics["combo"] == 5 and Achievements.next_goal(goal_progress.metrics)[2] != 5,
		"five qualifying captures in a row persist and advance the goal")
	_check(Progress.star_points_for_score(4280) == 35 and Progress.star_points_for_score(20000) == 100,
		"score exchange uses the approved increment and cap")
	_check(persisted.star_points >= 3 * Progress.DAILY_STAR_POINTS + Progress.DAILY_SWEEP_BONUS,
		"earned daily and score progress survives reload")
	var library: Dictionary = {}
	var challenge_types: Dictionary = {}
	for index in range(Daily.LIBRARY_SIZE):
		var entry: Array = Daily.library_entry(index)
		library[str(entry)] = true
		challenge_types[entry[2]] = int(challenge_types.get(entry[2], 0)) + 1
	_check(challenge_types.size() == 20 and challenge_types.values().all(func(count: int) -> bool: return count == 10),
		"twenty challenge types have ten variants each")
	_check(library.size() == 200 and Daily.mission_for(date, 0)[3] == 20
		and Daily.mission_for("2026-12-16", 0)[3] == 50,
		"200 distinct challenges rotate by date, including 20 in one run and 50 across runs")
	for index in range(25):
		goal_progress.note_daily_capture("2026-12-16", 50)
	goal_progress.load_from_disk()
	_check(goal_progress.daily_capture_progress("2026-12-16") == 25, "daily aggregate persists across reload")
	for index in range(25):
		goal_progress.note_daily_capture("2026-12-16", 50)
	_check(goal_progress.missions_completed("2026-12-16") == 1
		and goal_progress.daily_capture_progress("2026-12-16") == 0, "aggregate completion advances one task")
	goal_progress.star_points = 0
	goal_progress.complete_mission(date)
	goal_progress.complete_mission(date)
	goal_progress.complete_mission(date)
	goal_progress.complete_mission(date)
	_check(goal_progress.star_points == 270, "each daily clear earns 60, plus one 90-point sweep bonus")
	goal_progress.toggle_constellation_reward(Catalog.Shape.SWAN)
	_check(not goal_progress.constellation_equipped(Catalog.Shape.SWAN), "locked background cannot be equipped")
	goal_progress.star_points = Catalog.points_before_shape(Catalog.Shape.MOTH) - 1
	goal_run.score = 4280
	goal_progress.finish_run(goal_run, "Nebula", "Celestial Drift", false, [])
	_check(goal_progress.star_points == Catalog.points_before_shape(Catalog.Shape.MOTH) + 34,
		"finishing the Swan rolls extra points into the Moth")
	goal_progress.toggle_constellation_reward(Catalog.Shape.SWAN)
	goal_progress.load_from_disk()
	_check(goal_progress.constellation_equipped(Catalog.Shape.SWAN),
		"the first reward remains equippable after progress carries into the next constellation")
	var legacy_save: ConfigFile = ConfigFile.new()
	_check(legacy_save.load(goal_progress.path) == OK, "read constellation save fixture")
	legacy_save.erase_section_key("journey", "constellation_background")
	legacy_save.erase_section_key("journey", "constellation_curve")
	legacy_save.set_value("journey", "star_points", 1500)
	legacy_save.set_value("journey", "moonlit_archive", true)
	_check(legacy_save.save(goal_progress.path) == OK, "write legacy Swan equip flag")
	goal_progress.load_from_disk()
	_check(goal_progress.constellation_equipped(Catalog.Shape.SWAN)
		and goal_progress.star_points == Catalog.points_before_shape(Catalog.Shape.MOTH),
		"legacy equipped Moonlit Archive retains all five Swan stars")
	_check(Catalog.migrate_swan_points(650) == 750 and Catalog.completed_stars(750) == 2,
		"old Swan progress preserves lit stars and progress toward the next one")
	_check(Catalog.cost(0) == 300 and Catalog.cost(1) == 400
		and Catalog.star_count(Catalog.Shape.CROWN) == 10
		and Catalog.points_before_shape(Catalog.Shape.COUNT) == Catalog.TOTAL,
		"constellation lengths and star costs climb across the atlas")

	goal_progress.star_points = Catalog.TOTAL
	for index in [Catalog.Shape.MOTH, Catalog.Shape.FOX, Catalog.Shape.LYRE, Catalog.Shape.LEVIATHAN, Catalog.Shape.CROWN]:
		goal_progress.toggle_constellation_reward(index)
	goal_progress.load_from_disk()
	_check(goal_progress.constellation_background == Catalog.Shape.LEVIATHAN
		and not goal_progress.constellation_equipped(Catalog.Shape.FOX)
		and goal_progress.constellation_equipped(Catalog.Shape.MOTH)
		and goal_progress.constellation_equipped(Catalog.Shape.LYRE)
		and goal_progress.constellation_equipped(Catalog.Shape.CROWN),
		"one gallery sky and independent trail, music and frame choices survive reload")
	screen._gallery.set_constellation_rewards(goal_progress.constellation_background, true)
	_check(screen._gallery.get_node("DeepSpace").texture.resource_path.ends_with("aurora_deep.png")
		and screen._gallery._art.get_parent().get_theme_stylebox("panel").texture.resource_path.ends_with("regal_universe_frame.svg"),
		"Aurora Deep and the Regal Frame apply in the gallery")
	screen._symphony.begin(1314, true)
	_check(screen._symphony.NAMES[screen._symphony.soundscape] == Catalog.REWARDS[Catalog.Shape.LYRE],
		"equipped Lyre selects its ambient soundscape")
	screen._cosmos.mothdust = true
	screen._cosmos.reduced_motion = false
	screen._cosmos.bloom(1, true, false, screen._colors)
	_check(not screen._cosmos._particles.is_empty() and screen._cosmos._particles[0].trail,
		"Mothdust adds a trail on a Perfect capture")
	for index in range(Catalog.Shape.COUNT):
		goal_progress.star_points = Catalog.points_before_star(Catalog.first_star(index) + 2) + 170
		screen._journal.open(goal_progress, false, true)
		_check(screen._journal._constellation_index == index, "atlas opens to the active constellation")
		await _frame("atlas-" + Catalog.NAMES[index].to_lower())
	DirAccess.remove_absolute(goal_progress.path)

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


func _check_daily_cards(content: VBoxContainer, date: String, complete: int) -> void:
	var cards: Array[Node] = content.get_children().filter(func(child: Node) -> bool:
		return child is PanelContainer)
	_check(cards.size() == Daily.TASKS_PER_DAY + 1, "daily summary and three separate cards")
	if cards.size() != Daily.TASKS_PER_DAY + 1:
		return
	for index: int in range(Daily.TASKS_PER_DAY):
		var card: Node = cards[index + 1]
		var body: Node = card.get_child(0)
		var status: String = "Complete" if index < complete else ("In progress" if index == complete else "Upcoming")
		_check((body.get_child(0) as Label).text == status
			and (body.get_child(1) as Label).text == Daily.mission_for(date, index)[0]
			and card.find_children("*", "TextureRect", true, false).is_empty(),
			"daily card shows individual title and status without artwork")


func _set_daily_date(screen: Control, date: String) -> void:
	screen._daily_date = date
	screen._mission_value = screen._progress.daily_capture_progress(date)
	screen._refresh_mission()


func _timeout(screen: Control) -> void:
	var journey: WaveJourney = screen.journey
	journey.advance(journey.round_data.deadline - journey.age)
	screen.call("_refresh")
	journey.advance(journey.cooldown_left)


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
