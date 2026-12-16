extends SceneTree

const JourneyScene = preload("res://scenes/journey.tscn")
const DisplayFont = preload("res://brand/NotoSerif-Regular.ttf")

var failures: int


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var screen: Control = JourneyScene.instantiate() as Control
	root.add_child(screen)
	await process_frame

	var haptics: CheckButton = screen.get_node("%Haptics") as CheckButton
	var symphony: Node = screen.get("_symphony")
	_check(symphony.get("_playing"), "ambient music starts before gameplay")
	var hint: RichTextLabel = screen.get_node("%SetupHint") as RichTextLabel
	var identity: Control = screen.get_node("%Identity") as Control
	var guide: Control = screen.get_node("%HowToPlay") as Control
	var guide_button: Button = screen.get_node("%GuideButton") as Button
	var guide_back: Button = guide.get_node("%GuideBack") as Button
	var begin_button: Button = identity.get_node("%Begin") as Button
	var haptics_supported: bool = bool(screen.get("_supports_haptics"))
	var difficulty: HBoxContainer = screen.get_node("%DifficultyField") as HBoxContainer
	var hearts: Control = screen.get_node("%Hearts") as Control
	var settings_button: Button = screen.get_node("%SettingsButton") as Button
	var home_button: Button = screen.get_node("%ReturnHome") as Button
	var action_button: Button = screen.get_node("%Action") as Button
	var difficulty_picker: OptionButton = screen.get_node("%Difficulty") as OptionButton
	var combo: Label = screen.get_node("%Combo") as Label
	var combo_feedback: Label = screen.get_node("%ComboFeedback") as Label
	var grade_feedback: Label = screen.get_node("%Feedback") as Label

	_check(begin_button.get_theme_font("font") == DisplayFont
		and difficulty_picker.get_theme_font("font") == DisplayFont
		and haptics.get_theme_font("font") == DisplayFont,
		"button, option-button, and check-button labels use the bundled serif font")
	_check(combo.get_theme_font("font") == DisplayFont
		and combo_feedback.get_theme_font("font") == DisplayFont
		and grade_feedback.get_theme_font("font") == DisplayFont,
		"combo and grade feedback use the bundled serif font")
	_check(combo.get_theme_color("font_color") == Color(1.0, 0.914, 0.77, 1.0)
		and combo_feedback.get_theme_color("font_color") == Color(1.0, 0.914, 0.77, 1.0),
		"combo labels use warm gold lettering")
	_check(combo.get_theme_constant("outline_size") > 0
		and combo_feedback.get_theme_constant("shadow_offset_y") > 0,
		"combo labels use dark relief")
	_check(not haptics.is_visible_in_tree(),
		"preference controls stay hidden on initial screen")
	_check(screen.get_node_or_null("%HapticsPrompt") == null, "haptics only uses the Settings switch")

	identity.call("show_menu", false)
	var home_guide: Button = identity.get_node("%HowToPlay") as Button
	var home_settings: Button = identity.get_node("%Settings") as Button
	_check(home_guide.is_visible_in_tree() and home_guide.get_parent() == home_settings.get_parent()
		and home_guide.get_parent().get_index() == begin_button.get_index() + 2, "home guide shares the secondary row with Settings")
	home_guide.pressed.emit()
	_check(guide.visible and not identity.visible, "How to play opens from the home screen")
	guide_back.pressed.emit()
	_check(identity.visible and not guide.visible, "guide Back restores the home screen")

	begin_button.pressed.emit()
	_check(not haptics.is_visible_in_tree(), "haptics control stays hidden in journey setup")
	var first_hint: String = hint.get_parsed_text()
	_check(hint.is_visible_in_tree() and first_hint.contains("Tap when the waves align")
		and not first_hint.contains("Combo"), "setup shows one tip on the first opening")
	_check(guide_button.get_parent() == settings_button.get_parent()
		and guide_button.get_parent() == home_button.get_parent()
		and guide_button.get_parent().get_index() == action_button.get_index() + 1, "setup groups secondary controls below the primary action")
	guide_button.pressed.emit()
	_check(guide.visible and not hint.is_visible_in_tree(), "setup opens the standalone guide")
	_check(guide.get_node("%GradesBody").text.contains("Excellent at 90%")
		and guide.get_node("%ScoreBody").text.contains("up to ×2")
		and guide.get_node("%ComboBody").text.contains("Combo ×2"), "guide explains the mechanics")
	guide.get_node("%PlayDemo").pressed.emit()
	guide.call("_process", 2.4)
	_check(guide.get_node("%WaitingCaption").text == "Perfect", "the demo reaches alignment")
	guide_back.pressed.emit()
	_check(hint.is_visible_in_tree() and hint.get_parsed_text() == first_hint,
		"returning from the guide keeps the current tip")
	_check(settings_button.is_visible_in_tree(), "journey setup provides a Settings entry")
	settings_button.emit_signal("pressed")
	_check(haptics.is_visible_in_tree() == haptics_supported,
		"supported preference controls are shown in Settings")
	_check(not hint.is_visible_in_tree(), "the rotating hint stays in journey setup")
	_check(screen.get_node_or_null("%ContextualHints") == null and screen.get_node_or_null("%ReducedMotion") == null,
		"Settings has no hint or reduced motion control")
	screen.get_node("%CloseSettings").pressed.emit()
	_check(hint.is_visible_in_tree() and hint.get_parsed_text() == first_hint and not haptics.is_visible_in_tree(),
		"Settings X returns to setup without advancing the hint")
	for expected in ["Perfect starts at 97%", "adds 5%, up to ×2", "Combo ×2", "Tap when the waves align"]:
		home_button.pressed.emit()
		begin_button.pressed.emit()
		_check(hint.get_parsed_text().contains(expected), "a fresh setup opening advances the hint")

	difficulty_picker.select(0)
	screen.call("_activate_card")
	_check(not difficulty.is_visible_in_tree(), "difficulty is absent from the live gameplay HUD")
	_check(hearts.is_visible_in_tree(), "life hearts are visible during gameplay")
	screen.call("_update_combo_display", true, 0.2, Color("#fb7185"), 1.0)
	_check(combo_feedback.visible and combo_feedback.modulate == Color.WHITE,
		"combo feedback keeps its gold font instead of inheriting the grade tint")

	screen.set("_last_tick", Time.get_ticks_usec())
	screen.call("_pause")
	_check(symphony.get("_playing"), "pause retains the ambient score")
	_check(action_button.text == "Resume" and action_button.icon == null, "Resume is text-only")
	action_button.pressed.emit()
	_check(not screen.get_node("%Card").visible and not screen.get("_paused"), "Resume returns to the active run")
	screen.call("_pause")
	_check(settings_button.is_visible_in_tree() and home_button.is_visible_in_tree(),
		"pause menu provides Settings and Return home")
	_check(home_button.accessibility_name == "Return home" and home_button.icon != null, "pause home icon is labeled")
	_check(not haptics.is_visible_in_tree(), "haptics control stays hidden in pause menu")
	settings_button.emit_signal("pressed")
	_check(haptics.is_visible_in_tree() == haptics_supported,
		"Settings opens from pause")
	action_button.emit_signal("pressed")
	_check(home_button.is_visible_in_tree() and home_button.accessibility_name == "Return home",
		"Settings Back restores the pause menu")
	home_button.emit_signal("pressed")
	_check(screen.get_node("%Identity").is_visible_in_tree()
		and not screen.get_node("%Card").is_visible_in_tree(), "pause Return home opens the identity menu")

	_check(symphony.get("_playing"), "returning home retains the ambient score")
	symphony.call("finish", true)
	_check(symphony.get("_playing"), "the result cadence plays over continuing ambient music")
	screen.call("_show_result_card")
	_check(settings_button.is_visible_in_tree() and home_button.is_visible_in_tree(),
		"result screen provides Settings and Return home")
	_check(not haptics.is_visible_in_tree(), "haptics control stays hidden on results")
	settings_button.emit_signal("pressed")
	action_button.emit_signal("pressed")
	_check(screen.get_node("%Title").text == "Journey complete", "Settings X restores results")

	screen.queue_free()
	await process_frame
	if failures == 0:
		print("PASS: UI settings visibility, pause navigation, result navigation and gameplay HUD")
	call_deferred("quit", 0 if failures == 0 else 1)


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", message)
