extends SceneTree

const Screen = preload("res://scripts/journey_screen.gd")
const Scene = preload("res://scenes/journey.tscn")
const Tutorial = preload("res://scripts/discovery_tutorial.gd")
const Journey = preload("res://scripts/wave_journey.gd")
const Preferences = preload("res://scripts/discovery_preferences.gd")
const IdentityMenu = preload("res://scripts/identity_menu.gd")

var _failures: int


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var path: String = "user://test-discovery-%d.cfg" % Time.get_ticks_usec()
	var legacy: ConfigFile = ConfigFile.new()
	legacy.set_value("settings", "version", 1)
	legacy.set_value("settings", "contextual_hints", false)
	legacy.set_value("settings", "reduced_motion", true)
	_check(legacy.save(path) == OK, "write existing settings fixture")
	var screen: Screen = _open_screen(path)
	_check(screen._cosmos.reduced_motion == IdentityMenu.system_reduces_motion(),
		"motion follows the device even with an old saved motion preference")
	var normal_journey: Journey = screen.journey
	screen._identity._process(4.0)
	_check(screen._title.text == "Arrival", "first launch opens Arrival")
	_check(screen.get_node("%TutorialGuide").is_visible_in_tree()
		and screen._detail.text.contains("I'm Minou!"), "Arrival has guide narration")
	screen._action.pressed.emit()
	_check(screen._detail.text.contains("Watch the two waves") and not screen._started,
		"Next advances dialogue without starting the lesson")
	_check(not screen._haptics.is_visible_in_tree(), "first launch leaves haptics to Settings")
	await _capture_frame("arrival")
	screen._home.pressed.emit()
	_check(screen._card_view == Screen.CardView.JOURNEY_SETUP and screen.journey == normal_journey,
		"skip opens normal difficulty setup")
	_check(screen._setup_hint.is_visible_in_tree() and screen._setup_hint.get_parsed_text().contains("You have three lives."),
		"the setup hint appears despite a prior opt-out")
	await _capture_frame("setup")
	var saved: Preferences = Preferences.new()
	saved.load_from(path)
	_check(saved.tutorial_seen and not saved.first_light, "skip persists without First Light")

	screen._supports_haptics = true
	screen._settings_button.pressed.emit()
	_check(screen._music_volume.value == 55.0 and screen._sound_volume.value == 65.0
		and screen._effects_level.selected == 0, "baseline settings")
	_check(screen.get_node_or_null("%ReplayIntro") == null, "Settings has no intro replay button")
	_check(screen.get_node_or_null("%About") == null and screen.get_node("%CloseSettings").visible
		and not screen._action.visible,
		"Settings has a close control and no About button")
	_check(screen._haptics is CheckButton and screen._haptics.flat
		and screen._haptics.has_theme_icon_override("checked")
		and screen._haptics.has_theme_icon_override("unchecked")
		and screen._haptics.is_visible_in_tree(), "Settings shows one themed haptics switch")
	await process_frame
	var haptics_label: Label = screen.get_node("%HapticsLabel") as Label
	var music_label: Label = screen._settings_options.get_node("Music/Label") as Label
	var label_x: float = haptics_label.global_position.x
	screen._haptics.set_pressed_no_signal(true)
	await process_frame
	_check(is_equal_approx(label_x, music_label.global_position.x)
		and is_equal_approx(label_x, haptics_label.global_position.x),
		"the Haptics label aligns with Music and stays in place when toggled")
	screen._haptics.set_pressed_no_signal(false)
	await _capture_frame("settings")
	screen._supports_haptics = false
	screen._music_volume.value = 27.0
	screen._sound_volume.value = 0.0
	var music_bus: int = AudioServer.get_bus_index(&"Minou Music")
	var sound_bus: int = AudioServer.get_bus_index(&"Minou Effects")
	_check(is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(music_bus)), 0.27)
		and AudioServer.is_bus_mute(sound_bus), "sliders apply separate music gain and sound mute")
	screen._effects_level.select(2)
	screen._effects_level.item_selected.emit(2)
	screen._cosmos.bloom(1, false, false, screen._colors)
	_check(screen._cosmos._particles.size() == 5, "Minimal uses a quarter of the usual capture particles")
	screen.get_node("%CloseSettings").pressed.emit()
	screen._identity.journey_requested.emit()
	var replay_return_hint: String = screen._setup_hint.get_parsed_text()
	screen._guide_button.pressed.emit()
	await _capture_frame("how-to-play")
	var replay_tutorial: Button = screen._guide.get_node("%ReplayTutorial") as Button
	_check(not replay_tutorial.flat
		and replay_tutorial.size_flags_horizontal == Control.SIZE_EXPAND_FILL,
		"How to play has a full-width replay tutorial button")
	replay_tutorial.pressed.emit()
	_check(not screen._guide.visible and screen._tutorial != null,
		"replay tutorial starts from How to play")
	_play_dialogue(screen, 3)
	_check(screen.journey.round_data.waves.size() == 2 and not screen._cosmos.timer_visible
		and not screen._hearts.visible, "Discovery has two waves and no life or timer HUD")
	_check(not screen.get_node("%TutorialGuide").is_visible_in_tree(), "guide hides during play")
	var baseline: Journey = Journey.new()
	baseline.begin(screen.journey.seed)
	_check(is_equal_approx(screen.journey.round_data.window_duration, baseline.round_data.window_duration * Journey.REGULAR_PACE * 1.20),
		"Discovery uses a wider window")
	screen.journey.advance(screen.journey.round_data.deadline)
	_check(screen.journey.lives == Journey.STARTING_LIVES, "early lesson timeout does not spend a life")
	_next_round(screen)
	_capture_exact(screen)
	_next_round(screen)
	_check(screen._title.text == "Precision", "Discovery capture leads to Precision")
	_check(screen.get_node("%TutorialGuide").is_visible_in_tree()
		and screen._detail.text.contains("I still get a little giddy"), "Precision has guide narration")
	_play_dialogue(screen, 3)
	_tap_great(screen)
	_next_round(screen)
	_check(screen._tutorial.lesson == Tutorial.Lesson.PRECISION and not screen._card.visible,
		"Great capture alone does not pass Precision")
	_capture_exact(screen)
	_next_round(screen)
	_check(screen._title.text == "Creation", "Perfect capture passes Precision")
	_check(screen.get_node("%TutorialGuide").is_visible_in_tree()
		and screen._detail.text.contains("Every capture leaves one"), "Creation has guide narration")
	_play_dialogue(screen, 3)
	_capture_exact(screen)
	_next_round(screen)
	screen.journey.advance(screen.journey.round_data.deadline)
	_next_round(screen)
	_check(screen.journey.hits == 1 and screen.journey.streak == 0,
		"Creation keeps captured progress across a failed attempt")
	for index in range(2):
		_capture_exact(screen)
		_next_round(screen)
	_check(screen._title.text == "Infinity", "three total captures pass Creation")
	_check(screen.get_node("%TutorialGuide").is_visible_in_tree()
		and screen._detail.text.contains("One more wave"), "Infinity has guide narration")
	await _capture_frame("infinity-intro")
	_play_dialogue(screen, 3)
	_check(screen.journey.round_data.waves.size() == 3 and screen.journey.round_data.deadline == 12.0
		and screen._cosmos.timer_visible and screen._hearts.visible, "Infinity uses three waves and a 12-second timer")
	await _capture_frame("infinity")
	for remaining in [2, 1, 0]:
		screen.journey.advance(12.0)
		_check(screen.journey.lives == remaining, "Infinity timeout spends a life")
		_next_round(screen)
	_check(screen._title.text == "Try Infinity again", "losing all lives offers a retry")
	_check(screen.get_node("%TutorialGuide").is_visible_in_tree()
		and screen._detail.text.contains("Take a breath"), "Try Infinity again has guide narration")
	_play_dialogue(screen, 2)
	_check(screen.journey.lives == 3, "Infinity retry refills lives")
	_capture_exact(screen)
	_next_round(screen)
	saved.load_from(path)
	_check(screen._title.text == "First Light" and saved.first_light, "completion earns First Light")
	_check(screen.get_node("%TutorialGuide").is_visible_in_tree()
		and screen._detail.text.contains("Four lessons"), "First Light has guide narration")
	await _capture_frame("first-light")
	_play_dialogue(screen, 2)
	_check(screen._guide.visible and screen.journey == normal_journey
		and screen.journey.hits == 0, "replay restores the original journey and returns to How to play")
	screen._guide.back_requested.emit()
	_check(screen._setup_hint.is_visible_in_tree()
		and screen._setup_hint.get_parsed_text() == replay_return_hint,
		"the active setup returns after the replay tutorial")
	screen.queue_free()
	await process_frame

	screen = _open_screen(path)
	screen._identity._process(4.0)
	_check(screen._identity.menu_ready and screen._tutorial == null,
		"returning launch reaches home without repeating onboarding")
	_check(screen._preferences.first_light and screen._music_volume.value == 27.0
		and screen._sound_volume.value == 0.0 and screen._effects_level.selected == 2,
		"completion and local settings reload after scene restart")
	var updated: ConfigFile = ConfigFile.new()
	_check(updated.load(path) == OK and not updated.has_section_key("settings", "contextual_hints")
		and not updated.has_section_key("settings", "reduced_motion"), "save omits both removed settings")
	screen.queue_free()
	await process_frame
	DirAccess.remove_absolute(path)
	if _failures == 0:
		print("PASS: Discovery stages, skip, retry, replay, First Light, audio controls, effects and local settings")
	quit(0 if _failures == 0 else 1)


func _play_dialogue(screen: Screen, expected_lines: int) -> void:
	_check(screen._dialogue_lines.size() == expected_lines, "Minou has the expected dialogue beats")
	for index in range(expected_lines):
		_check(screen._card.visible and screen._dialogue_line == index, "Minou speaks before play resumes")
		screen._action.pressed.emit()


func _open_screen(path: String) -> Screen:
	var screen: Screen = Scene.instantiate()
	screen._preferences_path = path
	root.add_child(screen)
	screen.set_process(false)
	screen._identity.set_process(false)
	return screen


func _capture_exact(screen: Screen) -> void:
	screen.journey.advance(screen.journey.round_data.meetings[0])
	screen.journey.tap()
	screen._refresh()


func _next_round(screen: Screen) -> void:
	screen.journey.advance(screen.journey.cooldown_left)
	screen._refresh()


func _tap_great(screen: Screen) -> void:
	var round_data := screen.journey.round_data
	for sample in range(1, 80):
		var age: float = round_data.meetings[0] - round_data.window_duration * sample / 160.0
		var ratio: float = round_data.capture_ratio(age)
		if ratio > 0.20 and ratio <= 0.50:
			screen.journey.advance(age)
			screen.journey.tap()
			screen._refresh()
			return
	_check(false, "precision fixture has a Great candidate")


func _capture_frame(name: String) -> void:
	var directory: String = OS.get_environment("MINOU_DISCOVERY_FRAMES")
	if directory.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var result: Error = root.get_texture().get_image().save_png(directory.path_join(name + ".png"))
	_check(result == OK, "saved %s frame" % name)


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures += 1
		printerr("FAIL: ", message)
