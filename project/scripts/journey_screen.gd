extends Control

const NavigationIcons = preload("res://scripts/menu_button.gd")

const WaveJourney = preload("res://scripts/wave_journey.gd")
const CosmosPalette = preload("res://scripts/cosmos_palette.gd")
const CosmosField = preload("res://scripts/cosmos_field.gd")
const Symphony = preload("res://scripts/symphony.gd")
const AndroidHaptics = preload("res://scripts/android_haptics.gd")
const IdentityMenu = preload("res://scripts/identity_menu.gd")
const LifeHearts = preload("res://scripts/life_hearts.gd")
const DiscoveryPreferences = preload("res://scripts/discovery_preferences.gd")
const DiscoveryTutorial = preload("res://scripts/discovery_tutorial.gd")
const HowToPlay = preload("res://scripts/how_to_play.gd")
const UniverseArchive = preload("res://scripts/universe_archive.gd")
const UniverseGallery = preload("res://scripts/universe_gallery.gd")
const AchievementToast = preload("res://scripts/achievement_toast.gd")
const Constellations = preload("res://scripts/constellation_catalog.gd")
const JourneyProgress = preload("res://scripts/journey_progress.gd")
const JourneyJournal = preload("res://scripts/journey_journal.gd")
const DailyResonance = preload("res://scripts/daily_resonance.gd")

const TUTORIAL_DIALOGUE: Array[String] = [
	"Hi, I'm Minou! Welcome to my observatory. Pardon the stardust. It gets everywhere.\n\nWatch the two waves. See how they drift apart and curl back together?\n\nWhen they look like one wave, tap. That's your first capture!",
	"There it is! I still get a little giddy when the waves find each other.\n\nThe closer you tap to the moment they meet, the better your grade.\n\nTry for one Excellent or Perfect. You've got this!",
	"See that little ring you left behind? Every capture leaves one.\n\nCatch three waves and watch the rings build up. I never get tired of seeing what they turn into.\n\nMissed one? That's okay. The rings you've already made stay with you.",
	"One more wave has joined us. A little crowded, I know!\n\nYou'll have twelve seconds and three hearts. If you miss or run out of time, you lose a heart.\n\nWatch all three outlines. When they meet, tap once to finish the lesson.",
]
const TUTORIAL_POSES: Array[Vector2i] = [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1),
]
const FIRST_VISIBLE_COMBO: int = 2
const GREAT_PRECISION: float = 0.75

enum CardView { HOME, JOURNEY_SETUP, SETTINGS, PAUSED, RESULT, LESSON, TUTORIAL_COMPLETE }

var journey: WaveJourney = WaveJourney.new()
var _symphony: Symphony = Symphony.new()
var _universe_archive: UniverseArchive = UniverseArchive.new()
var _result_universe: Dictionary = {}
var _gallery_from_result: bool
var _progress: JourneyProgress = JourneyProgress.new()
var _daily_date: String
var _mission_value: int
var _mission_score_start: int
var _active_mission_title: String
var _run_star_start: int
var _earned_score_stars: int
var _earned_daily_stars: int
var _progress_message: String
var _live_earned: PackedStringArray
var _preferences: DiscoveryPreferences = DiscoveryPreferences.new()
var _preferences_path: String = DiscoveryPreferences.PATH
var _tutorial: DiscoveryTutorial
var _regular_journey: WaveJourney
var _next_lesson: DiscoveryTutorial.Lesson
var _tutorial_return_to_guide: bool
var _guide_return_view: CardView
var _seed_source: RandomNumberGenerator = RandomNumberGenerator.new()
var _palette_rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _palette: int
var _colors: Array[Color]
var _shown_round: RefCounted
var _heard_round: RefCounted
var _shown_captures: int = -1
var _started: bool
var _paused: bool
var _last_tick: int
var _visual_time: float
var _supports_haptics: bool
var _haptics_preference: AndroidHaptics.State = AndroidHaptics.State.UNSET
var _returning_from_haptics_settings: bool
var _card_view: CardView = CardView.HOME
var _settings_return_view: CardView = CardView.HOME
var _shown_best_combo: int
var _hint_index: int
var _journey_hints: Array[String]

var _dialogue_lines: PackedStringArray
var _dialogue_line: int
var _dialogue_action: String

@onready var _field: ColorRect = %Waves
@onready var _material: ShaderMaterial = _field.material as ShaderMaterial
@onready var _background: ColorRect = %Background
@onready var _sky: ShaderMaterial = _background.material as ShaderMaterial
@onready var _cosmos: CosmosField = %Cosmos
@onready var _score: Label = %Score
@onready var _lesson_title: Label = %LessonTitle
@onready var _lesson_goal: Label = %LessonGoal
@onready var _hearts: LifeHearts = %Hearts
@onready var _combo: Label = %Combo
@onready var _indicators: HBoxContainer = %Indicators
@onready var _combo_feedback: Label = %ComboFeedback
@onready var _timer: Label = %Timer
@onready var _tap_cue: Label = %TapCue
@onready var _feedback: Label = %Feedback
@onready var _pause_button: Button = %Pause
@onready var _card: CenterContainer = %Card
@onready var _header: VBoxContainer = $Header
@onready var _footer: VBoxContainer = $Footer
@onready var _title: Label = %Title
@onready var _detail: Label = %Detail
@onready var _setup_hint: RichTextLabel = %SetupHint
@onready var _difficulty: OptionButton = %Difficulty
@onready var _difficulty_field: HBoxContainer = %DifficultyField
@onready var _settings_options: VBoxContainer = %SettingsOptions
@onready var _music_volume: HSlider = %MusicVolume
@onready var _sound_volume: HSlider = %SoundVolume
@onready var _music_value: Label = %MusicValue
@onready var _sound_value: Label = %SoundValue
@onready var _effects_level: OptionButton = %EffectsLevel
@onready var _save_preferences_timer: Timer = %SavePreferences
@onready var _haptics_row: HBoxContainer = %HapticsRow
@onready var _haptics: CheckButton = %Haptics
@onready var _action: Button = %Action
@onready var _settings_button: Button = %SettingsButton
@onready var _guide_button: Button = %GuideButton
@onready var _home: Button = %ReturnHome
@onready var _identity: IdentityMenu = %Identity
@onready var _guide: HowToPlay = %HowToPlay
@onready var _gallery: UniverseGallery = %Gallery
@onready var _journal: JourneyJournal = %Journal
@onready var _achievement_toast: AchievementToast = %AchievementToast
@onready var _mission_panel: PanelContainer = %DailyObjective
@onready var _result_progress: Label = %ResultProgress
@onready var _result_preview: Button = %ResultUniverse


func _ready() -> void:
	NavigationIcons.set_action(_pause_button, "Pause")
	NavigationIcons.set_action(_settings_button, "Settings")
	add_child(_symphony)
	_configure_preferences()
	_configure_setup_hints()
	_guide.configure(GREAT_PRECISION, FIRST_VISIBLE_COMBO)
	_gallery.archive = _universe_archive
	_progress.load_from_disk()
	if _progress.needs_archive_import():
		_progress.import_archive(_universe_archive.list_records(), _preferences.first_light)
	if _preferences.first_light:
		_progress.earn("tutorial")
	_gallery.universe_named.connect(_progress.earn.bind("named"))
	_gallery.universe_exported.connect(_progress.earn.bind("exported"))
	_identity.journal_requested.connect(_open_journal)
	_journal.closed.connect(func() -> void: _identity.show_menu(_cosmos.reduced_motion))
	_journal.daily_requested.connect(_start_daily)
	_gallery.closed.connect(_close_gallery)
	_identity.gallery_requested.connect(_open_gallery)
	_result_preview.pressed.connect(_open_result_universe)
	_cosmos.set_reduced_motion(IdentityMenu.system_reduces_motion())
	NavigationIcons.set_action(%CloseSettings, "Close settings")
	%CloseSettings.pressed.connect(_close_settings)
	%DailyCelebrationTimer.timeout.connect(%DailyCelebration.hide)
	_card.visibility_changed.connect(_update_hud_visibility)
	%Panel.item_rect_changed.connect(_position_tutorial_guide)
	_header.resized.connect(_position_tap_cue)
	resized.connect(_position_tap_cue)
	_seed_source.randomize()
	journey.begin(_seed_source.randi())
	_apply_palette()
	_cosmos.reset(journey.seed)
	_background.resized.connect(_update_sky_size)
	_update_sky_size()
	_feedback.resized.connect(_center_feedback_pivot)
	_center_feedback_pivot()
	for preset_name in WaveJourney.PRESET_NAMES:
		_difficulty.add_item(preset_name)
	_pause_button.pressed.connect(_pause)
	_action.pressed.connect(_activate_card)
	_settings_button.pressed.connect(_open_settings)
	_guide_button.pressed.connect(_open_guide)
	_guide.back_requested.connect(_close_guide)
	_home.pressed.connect(_leave_card)
	_identity.journey_requested.connect(_show_journey_setup)
	_identity.guide_requested.connect(_open_guide)
	_identity.settings_requested.connect(_show_menu_settings)
	_supports_haptics = AndroidHaptics.supported()
	_haptics_row.hide()
	_haptics.toggled.connect(_toggle_haptics)
	if _supports_haptics:
		_haptics_preference = AndroidHaptics.load_preference()
		_sync_haptics()
	_card.hide()
	_update_hud_visibility()
	_symphony.begin(journey.seed, _progress.constellation_equipped(Constellations.Shape.LYRE))
	_identity.begin_intro(_cosmos.reduced_motion)
	_refresh()
	print("MINOU_MVP ready renderer=%s" % RenderingServer.get_current_rendering_method())


func _show_journey_setup() -> void:
	_setup_hint.text = _journey_hints[_hint_index]
	_hint_index = (_hint_index + 1) % _journey_hints.size()
	_restore_journey_setup()


func _restore_journey_setup() -> void:
	_result_preview.hide()
	_result_progress.hide()
	%ResultConstellation.hide()
	_card_view = CardView.JOURNEY_SETUP
	_identity.hide()
	_title.text = "Journey setup"
	_detail.hide()
	_setup_hint.show()
	_difficulty_field.show()
	_settings_options.hide()
	_haptics_row.hide()
	NavigationIcons.set_action(_action, "Begin journey")
	_guide_button.show()
	_settings_button.show()
	NavigationIcons.set_action(_home, "Back")
	_home.show()
	%CardNavigation.show()
	_card.show()


func _open_journal() -> void:
	_identity.hide()
	_card.hide()
	_journal.open(_progress, false, true)


func _start_daily() -> void:
	_card_view = CardView.JOURNEY_SETUP
	_activate_card()


func _open_gallery() -> void:
	_gallery_from_result = false
	_identity.hide()
	_card.hide()
	_gallery.set_constellation_rewards(_progress.constellation_background,
		_progress.constellation_equipped(Constellations.Shape.CROWN))
	_gallery.open()


func _open_result_universe() -> void:
	_gallery_from_result = true
	_card.hide()
	_gallery.set_constellation_rewards(_progress.constellation_background,
		_progress.constellation_equipped(Constellations.Shape.CROWN))
	_gallery.open_record(_result_universe)


func _close_gallery() -> void:
	if _gallery_from_result:
		_result_universe = _universe_archive.load_record(_result_universe.get("id", ""))
		_show_result_card()
	else:
		_identity.show_menu(_cosmos.reduced_motion)


func _open_guide() -> void:
	_guide_return_view = _card_view
	_identity.hide()
	_card.hide()
	_guide.open(_cosmos.reduced_motion)


func _close_guide() -> void:
	_guide.hide()
	if _card_view == CardView.JOURNEY_SETUP:
		_card.show()
	else:
		_identity.show_menu(_cosmos.reduced_motion)


func _show_menu_settings() -> void:
	_settings_return_view = CardView.HOME
	_show_settings()


func _open_settings() -> void:
	if _card_view == CardView.SETTINGS:
		return
	_settings_return_view = _card_view
	_show_settings()


func _show_settings() -> void:
	_card_view = CardView.SETTINGS
	_result_preview.hide()
	_result_progress.hide()
	%ResultConstellation.hide()
	_identity.hide()
	_title.text = "Settings"
	%CloseSettings.show()
	%SettingsTitleSpacer.show()
	%HapticsHint.hide()
	if _supports_haptics:
		_sync_haptics()
	_action.hide()
	_detail.hide()
	_setup_hint.hide()
	_guide_button.hide()
	_difficulty_field.hide()
	_settings_options.show()
	_haptics_row.visible = _supports_haptics
	_settings_button.hide()
	_home.hide()
	%CardNavigation.hide()
	_card.show()
	_update_hud_visibility()


func _close_settings() -> void:
	%CloseSettings.hide()
	%SettingsTitleSpacer.hide()
	_action.show()
	_flush_preferences()
	match _settings_return_view:
		CardView.JOURNEY_SETUP:
			_restore_journey_setup()
		CardView.PAUSED:
			_show_pause_card()
		CardView.RESULT:
			_show_result_card()
		_:
			_return_to_menu()
	_update_hud_visibility()


func _return_to_menu() -> void:
	%DailyCelebrationTimer.stop()
	%DailyCelebration.hide()
	_daily_date = ""
	_achievement_toast.clear()
	_mission_panel.hide()
	if _started:
		var next_seed: int = _seed_source.randi()
		_choose_next_palette(next_seed)
		journey.begin(next_seed, journey.preset)
		_cosmos.reset(next_seed)
		_visual_time = 0.0
	_started = false
	_paused = false
	_card_view = CardView.HOME
	_settings_return_view = CardView.HOME
	_card.hide()
	_identity.show_menu(_cosmos.reduced_motion)
	_refresh()


func _leave_card() -> void:
	if _tutorial != null:
		_exit_tutorial()
	else:
		_return_to_menu()


func _process(delta: float) -> void:
	var playing: bool = _started and not _paused and journey.phase != WaveJourney.Phase.FINISHED
	_symphony.advance(minf(delta, 0.05), journey.streak if playing else 0)
	if _started and not _paused and journey.phase != WaveJourney.Phase.FINISHED:
		_update_clock()
		_refresh()


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what == NOTIFICATION_APPLICATION_PAUSED:
		_flush_preferences()
		_pause()
		_symphony.suspend()
	elif what == NOTIFICATION_APPLICATION_RESUMED:
		_symphony.resume(0)
		_sync_system_motion.call_deferred()
		if _supports_haptics:
			_on_return_from_settings.call_deferred()


func _unhandled_input(input_event: InputEvent) -> void:
	if not _started or _paused or journey.phase != WaveJourney.Phase.ACTIVE:
		return
	if (input_event is InputEventMouseButton and input_event.button_index == MOUSE_BUTTON_LEFT
			and input_event.pressed):
		_update_clock()
		if journey.phase == WaveJourney.Phase.ACTIVE:
			journey.tap()
			print("MINOU_MVP tap event=%s hits=%d score=%d lives=%d" % [
				WaveJourney.Event.keys()[journey.event], journey.hits, journey.score, journey.lives,
			])
		_refresh()
		get_viewport().set_input_as_handled()


func _activate_card() -> void:
	if %TutorialGuide.visible and _dialogue_line + 1 < _dialogue_lines.size():
		_dialogue_line += 1
		_show_dialogue_line()
		return
	match _card_view:
		CardView.SETTINGS:
			_close_settings()
			return
		CardView.LESSON:
			_begin_lesson()
			return
		CardView.TUTORIAL_COMPLETE:
			_exit_tutorial()
			return
	if _paused:
		_paused = false
	else:
		var next_seed: int = _seed_source.randi() if _started else journey.seed
		var selected_preset: WaveJourney.Preset = _difficulty.selected as WaveJourney.Preset
		if _started:
			_choose_next_palette(next_seed)
		_daily_date = DailyResonance.today()
		_run_star_start = _progress.star_points
		_mission_value = _progress.daily_capture_progress(_daily_date)
		_mission_score_start = 0
		%DailyCelebrationTimer.stop()
		%DailyCelebration.hide()
		_live_earned.clear()
		_achievement_toast.clear()
		_refresh_mission()
		_result_universe = {}
		_result_preview.hide()
		_result_progress.hide()
		%ResultConstellation.hide()
		journey.begin(next_seed, selected_preset)
		_symphony.begin(next_seed, _progress.constellation_equipped(Constellations.Shape.LYRE))
		_cosmos.mothdust = _progress.constellation_equipped(Constellations.Shape.MOTH)
		_cosmos.reset(next_seed)
		_visual_time = 0.0
		print("MINOU_MVP %s seed=%d preset=%s palette=%s" % [
			"retry" if _started else "begin", journey.seed, WaveJourney.PRESET_NAMES[journey.preset],
			CosmosPalette.NAMES[_palette],
		])
		_started = true
	_last_tick = Time.get_ticks_usec()
	_card.hide()
	_update_hud_visibility()
	_refresh()


func _pause() -> void:
	if not _started or _paused or journey.phase == WaveJourney.Phase.FINISHED:
		return
	_update_clock()
	if journey.phase == WaveJourney.Phase.FINISHED:
		_refresh()
		return
	_paused = true
	_show_pause_card()
	_refresh()


func _show_pause_card() -> void:
	_card_view = CardView.PAUSED
	_identity.hide()
	_title.text = "Paused"
	_detail.hide()
	_setup_hint.hide()
	_guide_button.hide()
	_difficulty_field.hide()
	_settings_options.hide()
	_haptics_row.hide()
	NavigationIcons.set_action(_action, "Resume")
	_settings_button.show()
	NavigationIcons.set_action(_home, "Skip tutorial" if _tutorial != null else "Return home")
	_home.show()
	%CardNavigation.show()
	_card.show()


func _update_clock() -> void:
	var now: int = Time.get_ticks_usec()
	var elapsed: float = (now - _last_tick) / 1000000.0
	_last_tick = now
	journey.advance(elapsed)
	if not _cosmos.reduced_motion:
		_visual_time += elapsed
	_cosmos.advance(minf(elapsed, 0.05), journey.streak)


func _apply_palette() -> void:
	_colors = CosmosPalette.wave_colors(_palette)
	var shader_colors: PackedVector3Array
	for color in _colors:
		shader_colors.append(Vector3(color.r, color.g, color.b))
	_material.set_shader_parameter("wave_colors", shader_colors)
	_sky.set_shader_parameter("background", CosmosPalette.BACKGROUNDS[_palette])
	_sky.set_shader_parameter("tint", CosmosPalette.TINTS[_palette])
	_sky.set_shader_parameter("galaxy_index", _palette)


func _choose_next_palette(seed: int) -> void:
	_palette_rng.seed = seed ^ 0x18ace829
	_palette = CosmosPalette.next_index(_palette, _palette_rng)
	_apply_palette()


func _update_sky_size() -> void:
	_sky.set_shader_parameter("viewport_size", _background.size)


func _center_feedback_pivot() -> void:
	_feedback.pivot_offset = _feedback.size * 0.5


func _configure_setup_hints() -> void:
	var perfect: int = roundi(WaveJourney.PERFECT_PRECISION * 100.0)
	var excellent: int = roundi(WaveJourney.EXCELLENT_PRECISION * 100.0)
	var great: int = roundi(GREAT_PRECISION * 100.0)
	var score_step: int = roundi(WaveJourney.STREAK_SCORE_STEP * 100.0)
	var max_bonus: float = 1.0 + WaveJourney.MAX_SCORED_STREAK * WaveJourney.STREAK_SCORE_STEP
	_journey_hints = [
		"[b]Timing[/b]  Tap when the waves align. You have three lives.",
		"[b]Grades[/b]  Aim for full overlap. Perfect starts at %d%%, Excellent at %d%%, and Great at %d%%."
			% [perfect, excellent, great],
		"[b]Score[/b]  Better timing and harder rounds earn more. Each capture in a row adds %d%%, up to ×%.0f."
			% [score_step, max_bonus],
		"[b]Combo[/b]  Get %d Excellent or Perfect captures in a row for Combo ×%d. Highest combo shows your best."
			% [FIRST_VISIBLE_COMBO, FIRST_VISIBLE_COMBO],
	]


func _configure_preferences() -> void:
	_preferences.load_from(_preferences_path)
	_music_volume.set_value_no_signal(_preferences.music)
	_sound_volume.set_value_no_signal(_preferences.sound_effects)
	for label in DiscoveryPreferences.EFFECTS_LABELS:
		_effects_level.add_item(label)
	_effects_level.select(_preferences.effects)
	_apply_sound_levels()
	_apply_effects_level()
	_music_volume.value_changed.connect(func(value: float) -> void:
		_preferences.music = int(value)
		_apply_sound_levels()
		_save_preferences_timer.start())
	_sound_volume.value_changed.connect(func(value: float) -> void:
		_preferences.sound_effects = int(value)
		_apply_sound_levels()
		_save_preferences_timer.start())
	_effects_level.item_selected.connect(_set_effects_level)
	_save_preferences_timer.timeout.connect(_save_preferences)
	_identity.intro_completed.connect(_on_intro_completed)
	_guide.tutorial_requested.connect(_replay_tutorial_from_guide)


func _apply_sound_levels() -> void:
	_music_value.text = "%d%%" % _preferences.music
	_sound_value.text = "%d%%" % _preferences.sound_effects
	_symphony.set_volumes(_preferences.music * 0.01, _preferences.sound_effects * 0.01)


func _set_effects_level(index: int) -> void:
	_preferences.effects = index
	_apply_effects_level()
	_save_preferences_timer.start()
	_refresh()


func _apply_effects_level() -> void:
	_cosmos.effects_level = DiscoveryPreferences.EFFECTS_LEVELS[_preferences.effects]
	_material.set_shader_parameter("effects_level", _cosmos.effects_level)


func _update_hud_visibility() -> void:
	%SetupBackdrop.set_galaxy(5 if _card_view == CardView.SETTINGS else 0)
	%SetupBackdrop.visible = _card.visible and not %TutorialGuide.visible and (not _started or _card_view == CardView.SETTINGS or _card_view == CardView.RESULT)
	var show_hud: bool = _started and not _card.visible
	_header.visible = show_hud
	_footer.visible = show_hud
	%DailyCelebration.visible = show_hud and not %DailyCelebrationTimer.is_stopped()


func _on_intro_completed() -> void:
	if not _preferences.tutorial_seen:
		_open_tutorial()


func _replay_tutorial_from_guide() -> void:
	_guide.hide()
	_tutorial_return_to_guide = true
	_open_tutorial()


func _open_tutorial() -> void:
	_mission_panel.hide()
	_regular_journey = journey
	_tutorial = DiscoveryTutorial.new()
	_next_lesson = DiscoveryTutorial.Lesson.DISCOVERY
	_show_tutorial_card(CardView.LESSON, "Arrival", TUTORIAL_DIALOGUE[_next_lesson],
		"Begin tutorial", TUTORIAL_POSES[_next_lesson])


func _begin_lesson() -> void:
	_set_tutorial_dialogue_visible(false)
	_tutorial.start_lesson(_next_lesson)
	journey = _tutorial
	_cosmos.mothdust = false
	_cosmos.reset(journey.seed)
	_visual_time = 0.0
	_started = true
	_paused = false
	_last_tick = Time.get_ticks_usec()
	_card.hide()
	_refresh()
	print("MINOU_DISCOVERY lesson=%s waves=%d" % [
		DiscoveryTutorial.LESSON_NAMES[_next_lesson], journey.round_data.waves.size()])


func _show_tutorial_card(view: CardView, heading: String, dialogue: String, action: String,
		pose: Vector2i) -> void:
	_card_view = view
	_identity.hide()
	_title.text = heading
	var pose_texture: AtlasTexture = %GuidePose.texture as AtlasTexture
	var tile_size: Vector2 = pose_texture.atlas.get_size() * 0.5
	pose_texture.region = Rect2(Vector2(pose) * tile_size, tile_size)
	_set_tutorial_dialogue_visible(true)
	_dialogue_lines = dialogue.split("\n\n", false)
	_dialogue_line = 0
	_dialogue_action = action
	_show_dialogue_line()
	_detail.show()
	_setup_hint.hide()
	_guide_button.hide()
	_difficulty_field.hide()
	_settings_options.hide()
	_haptics_row.hide()
	_settings_button.hide()
	NavigationIcons.set_action(_home, "Skip tutorial")
	_home.visible = view != CardView.TUTORIAL_COMPLETE
	%CardNavigation.visible = _home.visible
	_card.show()


func _show_dialogue_line() -> void:
	_detail.text = _dialogue_lines[_dialogue_line]
	var final_line: bool = _dialogue_line == _dialogue_lines.size() - 1
	NavigationIcons.set_action(_action, _dialogue_action if final_line else "Next")


func _position_tutorial_guide() -> void:
	var panel: Control = %Panel
	var pose: TextureRect = %GuidePose
	# Extend the robe behind the panel so its cropped edge stays covered.
	pose.global_position = panel.global_position + Vector2(6.0, 20.0 - pose.size.y)


func _set_tutorial_dialogue_visible(show_dialogue: bool) -> void:
	%TutorialGuide.visible = show_dialogue
	%DialogueShade.visible = show_dialogue
	if show_dialogue:
		_position_tutorial_guide()
	%CardRule.visible = not show_dialogue
	_card.anchor_top = 0.61 if show_dialogue else 0.0
	_card.offset_bottom = -28.0 if show_dialogue else 0.0
	%Panel.custom_minimum_size.x = 337.0 if show_dialogue else 314.0
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if show_dialogue else HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 19 if show_dialogue else 27)
	_detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if show_dialogue else HORIZONTAL_ALIGNMENT_CENTER
	_detail.custom_minimum_size.y = 57.0 if show_dialogue else 0.0


func _end_lesson() -> void:
	if not _tutorial.lesson_passed:
		_show_tutorial_card(CardView.LESSON, "Try Infinity again",
			"Take a breath. Even stars need a second try.\n\nYou have three fresh hearts. Watch all three waves and tap when they meet.",
			"Try again", TUTORIAL_POSES[_next_lesson])
		return
	if _next_lesson == DiscoveryTutorial.Lesson.INFINITY:
		var earned_first_light: bool = not _preferences.first_light
		_preferences.first_light = true
		_progress.earn("tutorial")
		_preferences.tutorial_seen = true
		_save_preferences()
		var heading: String = "First Light" if earned_first_light else "Tutorial complete"
		var action: String = "Back to How to play" if _tutorial_return_to_guide else "Choose difficulty"
		_show_tutorial_card(CardView.TUTORIAL_COMPLETE, heading, "You did it! Four lessons, and look how far you came from that first little tap.\n\nNow go see what kind of universe you make. I have a feeling it?ll be lovely.",
			action, Vector2i(0, 0))
		print("MINOU_DISCOVERY completed first_light=%s" % earned_first_light)
		return
	_next_lesson = (_next_lesson + 1) as DiscoveryTutorial.Lesson
	_show_tutorial_card(CardView.LESSON, DiscoveryTutorial.LESSON_NAMES[_next_lesson],
		TUTORIAL_DIALOGUE[_next_lesson], "Continue", TUTORIAL_POSES[_next_lesson])


func _exit_tutorial() -> void:
	_set_tutorial_dialogue_visible(false)
	_save_preferences_timer.stop()
	_preferences.tutorial_seen = true
	_save_preferences()
	journey = _regular_journey
	_regular_journey = null
	_tutorial = null
	_started = false
	_paused = false
	_cosmos.reset(journey.seed)
	_visual_time = 0.0
	if _tutorial_return_to_guide:
		_tutorial_return_to_guide = false
		if _guide_return_view == CardView.JOURNEY_SETUP:
			_restore_journey_setup()
		else:
			_card_view = _guide_return_view
			_identity.show_menu(_cosmos.reduced_motion)
		_guide.open(_cosmos.reduced_motion)
	else:
		_show_journey_setup()
	_refresh()


func _flush_preferences() -> void:
	if not _save_preferences_timer.is_stopped():
		_save_preferences_timer.stop()
		_save_preferences()


func _save_preferences() -> void:
	var result: Error = _preferences.save_to(_preferences_path)
	if result != OK:
		push_warning("Could not save Minou settings (%s)." % error_string(result))


func _sync_system_motion() -> void:
	var enabled: bool = IdentityMenu.system_reduces_motion()
	if enabled == _cosmos.reduced_motion:
		return
	_cosmos.set_reduced_motion(enabled)
	_identity.set_reduced_motion(enabled)
	_guide.set_reduced_motion(enabled)
	_refresh()


func _toggle_haptics(enabled: bool) -> void:
	if enabled and AndroidHaptics.system_state() == AndroidHaptics.State.OFF:
		_haptics.set_pressed_no_signal(false)
		_returning_from_haptics_settings = AndroidHaptics.open_system_settings()
		%HapticsHint.show()
		return
	%HapticsHint.hide()
	_save_haptics(enabled)


func _on_return_from_settings() -> void:
	if _returning_from_haptics_settings:
		_returning_from_haptics_settings = false
		if AndroidHaptics.system_state() == AndroidHaptics.State.ON:
			%HapticsHint.hide()
			_save_haptics(true)
			return
	_sync_haptics()


func _save_haptics(enabled: bool) -> void:
	_haptics_preference = AndroidHaptics.State.ON if enabled else AndroidHaptics.State.OFF
	_sync_haptics()
	var result: Error = AndroidHaptics.save_preference(enabled)
	if result != OK:
		push_warning("Could not save the haptics preference (%s)." % error_string(result))
	if _symphony.haptics_enabled:
		Input.vibrate_handheld(12)
	print("MINOU_HAPTICS choice=%s active=%s" % [enabled, _symphony.haptics_enabled])


func _sync_haptics() -> void:
	var enabled: bool = (_haptics_preference == AndroidHaptics.State.ON
		and AndroidHaptics.system_state() != AndroidHaptics.State.OFF)
	_symphony.haptics_enabled = enabled
	_haptics.set_pressed_no_signal(enabled)


func _tier_accent() -> Color:
	for index in range(WaveJourney.MILESTONES.size() - 1, -1, -1):
		if journey.streak >= WaveJourney.MILESTONES[index]:
			return _colors[index]
	return CosmosPalette.ACCENTS[_palette]


func _refresh() -> void:
	var current_round := journey.round_data
	var accent: Color = _tier_accent()
	_cosmos.accent = accent
	var round_changed: bool = _shown_round != current_round
	if round_changed:
		_shown_round = current_round
		var waves: PackedVector4Array
		var harmonics: PackedVector2Array
		waves.resize(10)
		harmonics.resize(10)
		for index in range(current_round.waves.size()):
			var wave := current_round.waves[index]
			waves[index] = Vector4(wave.rotation, wave.frequency, wave.amplitude, wave.radial)
			harmonics[index] = Vector2(wave.harmonic, wave.harmonic_phase)
		_material.set_shader_parameter("wave_count", current_round.waves.size())
		_material.set_shader_parameter("waves", waves)
		_material.set_shader_parameter("harmonics", harmonics)
		_material.set_shader_parameter("target", float(current_round.target))
		_material.set_shader_parameter("phase", current_round.theta)
		_material.set_shader_parameter("amplitude", current_round.amplitude)
	if _shown_captures >= 0 and journey.captures.size() > _shown_captures:
		var latest := journey.captures[-1]
		var milestone: bool = journey.event == WaveJourney.Event.MILESTONE
		_cosmos.bloom(journey.streak, latest.precision >= WaveJourney.PERFECT_PRECISION, milestone, _colors)
	if round_changed or _shown_captures != journey.captures.size():
		_update_captures()

	var active: bool = journey.phase == WaveJourney.Phase.ACTIVE
	var practicing: bool = _tutorial != null and _started
	var show_timer: bool = _started and (not practicing or _tutorial.lesson == DiscoveryTutorial.Lesson.INFINITY)
	var capture_event: bool = journey.event in [
		WaveJourney.Event.CAPTURE, WaveJourney.Event.PERFECT, WaveJourney.Event.MILESTONE,
	]
	if _started and journey.event != WaveJourney.Event.NONE and _heard_round != current_round:
		_heard_round = current_round
		var precision: float = journey.captures[-1].precision if capture_event else 0.0
		_symphony.feedback(journey.event, precision)
		if capture_event and not practicing:
			var earned: PackedStringArray = _progress.award_capture(journey)
			if not earned.is_empty():
				_live_earned.append_array(earned)
				_achievement_toast.reduced_motion = _cosmos.reduced_motion
				_achievement_toast.enqueue(earned)
		if not practicing and not _daily_date.is_empty():
			_update_mission(capture_event, precision)
	var show_cue: bool = _started and (capture_event or (active
		and journey.preset != WaveJourney.Preset.MASTER
		and journey.shows_alignment_cue(current_round.capture_ratio(journey.age))))
	_material.set_shader_parameter("motion", current_round.motion_at(journey.age))
	_material.set_shader_parameter("drift_time", _visual_time)
	_sky.set_shader_parameter("galaxy_clock", _visual_time)
	_material.set_shader_parameter("cue", 1.0 if show_cue else 0.0)
	_material.set_shader_parameter("accent", accent)
	var bloom: float = _cosmos.bloom_left / CosmosField.BLOOM_SECONDS
	_material.set_shader_parameter("bloom", bloom)
	_material.set_shader_parameter("shockwaves", 3 if _cosmos.enhanced else 1)
	_sky.set_shader_parameter("intensity", 0.09 * (1.0 + mini(journey.streak, 25) * 0.025))
	_sky.set_shader_parameter("ascension", bloom * _cosmos.effects_level if _cosmos.milestone else 0.0)
	_sky.set_shader_parameter("ascension_color", accent)

	_score.text = str(journey.score)
	_score.visible = not practicing
	_lesson_title.visible = practicing
	_lesson_goal.visible = practicing and not _paused and journey.phase != WaveJourney.Phase.FINISHED
	if practicing:
		_lesson_title.text = DiscoveryTutorial.LESSON_NAMES[_tutorial.lesson]
		_lesson_goal.text = DiscoveryTutorial.LESSON_INSTRUCTIONS[_tutorial.lesson]
		if _tutorial.lesson == DiscoveryTutorial.Lesson.CREATION:
			_lesson_goal.text = "%d / %d captures" % [journey.hits, DiscoveryTutorial.CREATION_GOAL]
	var lost_life: bool = journey.event == WaveJourney.Event.MISS or journey.event == WaveJourney.Event.TIMEOUT
	var loss_elapsed: float = LifeHearts.LOSS_SECONDS
	if lost_life and not _cosmos.reduced_motion:
		loss_elapsed = WaveJourney.LOSS_COOLDOWN_SECONDS - journey.cooldown_left
	_hearts.visible = show_timer
	_hearts.update_lives(journey.lives, loss_elapsed)
	var time_left: float = maxf(0.0, current_round.deadline - journey.age)
	_cosmos.timer_visible = show_timer
	_cosmos.timer_left = time_left
	_cosmos.timer_deadline = current_round.deadline
	var fade_lighting: bool = show_timer and not _cosmos.reduced_motion
	var time_fraction: float = time_left / current_round.deadline if fade_lighting else 1.0
	# Let the fade become visible before the first alignment opportunity.
	var remaining_light: float = time_fraction * (0.65 + 0.35 * time_fraction)
	_cosmos.light_scale = lerpf(0.30, 1.0, remaining_light)
	_sky.set_shader_parameter("nebula_light", _cosmos.light_scale)
	_sky.set_shader_parameter("timer_vignette", 0.90 * (1.0 - remaining_light))
	_material.set_shader_parameter("light_scale", lerpf(0.82, 1.0, remaining_light))
	_material.set_shader_parameter("glow_scale", lerpf(0.20, 1.0, remaining_light))
	_timer.text = "%.1f s" % time_left if show_timer else ""
	_timer.modulate = Color("#fb7185") if show_timer and time_left <= 1.0 else Color.WHITE
	_pause_button.disabled = not _started or _paused or journey.phase == WaveJourney.Phase.FINISHED
	_update_feedback(show_cue, capture_event, bloom)
	if journey.phase == WaveJourney.Phase.FINISHED and not _card.visible and not _gallery.visible and not _journal.visible:
		if practicing:
			_end_lesson()
		else:
			_show_result()
	_cosmos.queue_redraw()


func _update_captures() -> void:
	_shown_captures = journey.captures.size()
	var count: int = mini(_shown_captures, 9)
	var values: PackedVector4Array
	var colors: PackedVector3Array
	values.resize(9)
	colors.resize(9)
	for index in range(count):
		var capture := journey.captures[_shown_captures - count + index]
		var radius: float = 0.08 + index * 0.68 / maxi(1, count - 1)
		values[index] = Vector4(capture.lobes, capture.angle, capture.amplitude, radius)
		var color: Color = _colors[capture.color_index]
		colors[index] = Vector3(color.r, color.g, color.b)
	_material.set_shader_parameter("captures", values)
	_material.set_shader_parameter("capture_colors", colors)
	_material.set_shader_parameter("capture_count", count)


func _update_feedback(show_cue: bool, capture_event: bool, bloom: float) -> void:
	var message: String = ""
	var show_feedback: bool = _started and not _paused and journey.phase != WaveJourney.Phase.FINISHED
	_tap_cue.text = "Tap now" if show_feedback and journey.phase == WaveJourney.Phase.ACTIVE and show_cue else ""
	_tap_cue.modulate = _cosmos.accent
	var feedback_color: Color = Color.WHITE
	var scale_factor: float = 1.0
	if show_feedback:
		if capture_event:
			var precision: float = journey.captures[-1].precision
			if precision >= WaveJourney.PERFECT_PRECISION:
				message = "Perfect"
			elif precision >= WaveJourney.EXCELLENT_PRECISION:
				message = "Excellent"
			else:
				message = "Great" if precision >= GREAT_PRECISION else "Good"
			feedback_color = _cosmos.accent
		elif journey.event == WaveJourney.Event.MISS:
			message = "Miss"
			feedback_color = Color("#fb7185")
		elif journey.event == WaveJourney.Event.TIMEOUT:
			var untimed_lesson: bool = _tutorial != null and _tutorial.lesson != DiscoveryTutorial.Lesson.INFINITY
			message = "Try again" if untimed_lesson else "Time’s up"
			feedback_color = Color("#fb7185")
		if not message.is_empty() and not _cosmos.reduced_motion:
			var exit_progress: float
			if capture_event:
				# Enter on the bloom clock, then expand again as the grade fades out.
				var progress: float = 1.0 - bloom
				scale_factor = lerpf(0.72, 1.18, smoothstep(0.0, 0.20, progress))
				scale_factor = lerpf(scale_factor, 1.0, smoothstep(0.20, 0.44, progress))
				exit_progress = smoothstep(0.44, 1.0, progress)
			else:
				var progress: float = 1.0 - journey.cooldown_left / WaveJourney.LOSS_COOLDOWN_SECONDS
				exit_progress = smoothstep(0.57, 1.0, progress)
			scale_factor += 0.30 * exit_progress
			feedback_color.a = 1.0 - exit_progress
	_feedback.text = message
	_feedback.scale = Vector2.ONE * scale_factor
	_feedback.modulate = feedback_color
	var show_combo: bool = (_tutorial == null and show_feedback and capture_event
		and journey.excellent_streak >= FIRST_VISIBLE_COMBO)
	_feedback.offset_top = -39.0 if show_combo else -27.0
	_feedback.offset_bottom = 15.0 if show_combo else 27.0
	_update_combo_display(show_combo, bloom, feedback_color, scale_factor)


func _update_combo_display(show_combo: bool, bloom: float, color: Color, grade_scale: float) -> void:
	if _tutorial != null:
		_combo.hide()
		_combo_feedback.hide()
		return
	var best: int = journey.best_excellent_streak
	_shown_best_combo = mini(_shown_best_combo, best)
	var new_best: bool = best >= FIRST_VISIBLE_COMBO and best > _shown_best_combo
	var progress: float = 1.0 - bloom
	var flight: float = smoothstep(0.44, 0.97, progress)
	if new_best and (_cosmos.reduced_motion or flight >= 1.0):
		_shown_best_combo = best
		new_best = false
	_combo.visible = _shown_best_combo >= FIRST_VISIBLE_COMBO
	_combo.text = "Highest combo ×%d" % _shown_best_combo

	_combo_feedback.visible = show_combo and color.a > 0.0 and (_cosmos.reduced_motion or progress < 0.97)
	if not _combo_feedback.visible:
		return
	_combo_feedback.text = "Combo ×%d" % journey.excellent_streak
	var center: Vector2 = _field.get_rect().get_center() + Vector2(0.0, 24.0)
	var scale_factor: float = grade_scale
	if new_best and show_combo and not _cosmos.reduced_motion:
		var label: String = "Highest combo ×%d" % best
		var font: Font = _combo.get_theme_font("font")
		var font_size: int = _combo.get_theme_font_size("font_size")
		var width: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		var row: Rect2 = _indicators.get_global_rect()
		var destination: Vector2 = Vector2(row.end.x - width * 0.5, row.get_center().y)
		center = center.lerp(get_global_transform().affine_inverse() * destination, flight)
		scale_factor = lerpf(grade_scale, 0.87, flight)
		color.a = lerpf(color.a, 1.0, flight)
	_combo_feedback.pivot_offset = _combo_feedback.size * 0.5
	_combo_feedback.position = center - _combo_feedback.pivot_offset
	_combo_feedback.scale = Vector2.ONE * scale_factor
	_combo_feedback.modulate = Color(1.0, 1.0, 1.0, color.a)


func _update_mission(captured: bool, precision: float) -> void:
	var completed: int = _progress.missions_completed(_daily_date)
	if completed >= DailyResonance.TASKS_PER_DAY:
		return
	var mission: Array = DailyResonance.mission_for(_daily_date, completed)
	var excellent: bool = captured and precision >= WaveJourney.EXCELLENT_PRECISION
	var perfect: bool = captured and precision >= WaveJourney.PERFECT_PRECISION
	var full_hearts: bool = journey.lives == WaveJourney.STARTING_LIVES
	var wave_count: int = journey.round_data.waves.size()
	match mission[2]:
		"daily_excellent":
			if excellent:
				_mission_value += 1
				_progress.note_daily_capture(_daily_date, int(mission[3]))
		"perfect":
			_mission_value += int(perfect)
		"excellent":
			_mission_value += int(excellent)
		"combo":
			_mission_value = _mission_value + 1 if excellent else 0
		"flawless_score":
			_mission_value = journey.score - _mission_score_start if full_hearts else 0
		"perfect_chain":
			_mission_value = _mission_value + 1 if perfect else 0
		"flawless_captures":
			_mission_value = _mission_value + int(captured) if full_hearts else 0
		"last_heart":
			_mission_value += int(captured and journey.lives == 1)
		"late":
			_mission_value += int(captured and journey.round_data.deadline - journey.age <= 1.0)
		"four_waves":
			_mission_value += int(captured and wave_count >= 4)
		"six_excellent":
			_mission_value += int(excellent and wave_count >= 6)
		"eight_perfect":
			_mission_value += int(perfect and wave_count >= 8)
		"expert":
			_mission_value += int(captured and journey.preset == WaveJourney.Preset.EXPERT)
		"master_excellent":
			_mission_value += int(excellent and journey.preset == WaveJourney.Preset.MASTER)
		"classic_perfect":
			_mission_value += int(perfect and journey.preset == WaveJourney.Preset.CLASSIC)
		"score":
			_mission_value = journey.score - _mission_score_start
		"great_chain":
			_mission_value = _mission_value + 1 if captured and precision >= GREAT_PRECISION else 0
		"two_perfect":
			_mission_value += int(perfect and wave_count == 2)
		"last_heart_chain":
			_mission_value = _mission_value + 1 if excellent and journey.lives == 1 else 0
		"early":
			_mission_value += int(captured and journey.age <= 3.0)
	if _mission_value >= int(mission[3]):
		if mission[2] != "daily_excellent":
			_progress.complete_mission(_daily_date)
		_mission_value = 0
		_mission_score_start = journey.score
		%DailyCelebrationLine.text = "%s! You did it." % mission[0]
		if completed + 1 == DailyResonance.TASKS_PER_DAY:
			%DailyCelebrationLine.text = "All three goals! You shine."
		%DailyCelebrationTimer.start()
		%DailyCelebration.show()
	_refresh_mission()


func _refresh_mission() -> void:
	var completed: int = _progress.missions_completed(_daily_date)
	_mission_panel.visible = completed < DailyResonance.TASKS_PER_DAY
	if _mission_panel.visible:
		var mission: Array = DailyResonance.mission_for(_daily_date, completed)
		%DailyObjectiveTitle.text = mission[0]
		if _active_mission_title != mission[0]:
			_active_mission_title = mission[0]
			var accent: Color = DailyResonance.ACCENTS[completed]
			var panel: StyleBoxTexture = _mission_panel.get_theme_stylebox("panel").duplicate() as StyleBoxTexture
			panel.modulate_color = Color.WHITE.lerp(accent, 0.22)
			_mission_panel.add_theme_stylebox_override("panel", panel)
			%DailyObjectiveTitle.add_theme_color_override("font_color", accent)
			%DailyObjectiveProgress.add_theme_color_override("font_color", accent)
		var needs_restart: bool = mission[2] in ["flawless_score", "flawless_captures"] and journey.lives < WaveJourney.STARTING_LIVES
		%DailyObjectiveHint.text = "Start a new journey to try with all three hearts." if needs_restart else mission[1]
		%DailyObjectiveProgress.text = "%d / %d" % [_mission_value, mission[3]]
	_position_tap_cue.call_deferred()


func _position_tap_cue() -> void:
	var top: float = -205.0
	if _mission_panel.visible:
		top = maxf(top, _header.position.y + _header.size.y + 6.0 - size.y * 0.5)
	_tap_cue.offset_top = top
	_tap_cue.offset_bottom = top + 28.0


func _show_result() -> void:
	_result_universe = {}
	if not journey.captures.is_empty():
		var result: Error = _universe_archive.save_finished(
			journey, CosmosPalette.NAMES[_palette], Symphony.NAMES[_symphony.soundscape])
		if result == OK:
			_result_universe = _universe_archive.last_saved
		else:
			push_warning("Could not archive the completed universe (%s)." % error_string(result))
	if not _daily_date.is_empty():
		_progress.note_daily_score(_daily_date, journey.score)
	var before_score: int = _progress.star_points
	_earned_daily_stars = maxi(0, before_score - _run_star_start)
	_progress_message = _progress.finish_run(journey, CosmosPalette.NAMES[_palette],
		Symphony.NAMES[_symphony.soundscape], not _result_universe.is_empty(), _live_earned)
	_earned_score_stars = _progress.star_points - before_score
	var completed: int = Constellations.completed_shapes(_progress.star_points)
	if completed > Constellations.completed_shapes(_run_star_start):
		_progress_message = "%s unlocked" % Constellations.REWARDS[completed - 1]
	_symphony.finish(journey.hits > 0)
	_show_result_card(true)
	print("MINOU_MVP result hits=%d score=%d lives=%d" % [journey.hits, journey.score, journey.lives])


func _show_result_card(animate: bool = false) -> void:
	_card_view = CardView.RESULT
	_identity.hide()
	_title.text = "Journey complete"
	_result_progress.text = _progress_message
	_result_progress.visible = not _progress_message.is_empty()
	_result_preview.visible = not _result_universe.is_empty()
	%ResultScore.text = str(journey.score)
	_detail.text = "Score %d" % journey.score
	_detail.visible = _result_universe.is_empty()
	%ResultConstellation.show()
	var rows: PackedStringArray = ["From your score  +%d" % _earned_score_stars]
	if Constellations.completed_stars(_progress.star_points) > Constellations.completed_stars(_run_star_start):
		rows.append("A new star lights up")
	if _earned_daily_stars > 0:
		rows.append("Daily Resonance  +%d" % _earned_daily_stars)
	%ResultStarBreakdown.text = "\n".join(rows)
	_setup_hint.hide()
	_guide_button.hide()
	NavigationIcons.set_action(_action, "Play again")
	_difficulty_field.show()
	_settings_options.hide()
	_haptics_row.hide()
	_settings_button.show()
	NavigationIcons.set_action(_home, "Return home")
	_home.show()
	%CardNavigation.show()
	_card.show()
	_update_hud_visibility()
	%ResultStarMeter.show_points(_run_star_start if animate else _progress.star_points,
		_progress.star_points, animate and not _cosmos.reduced_motion)
