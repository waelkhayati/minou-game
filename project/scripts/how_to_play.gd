extends Control

const ScrollHint = preload("res://scripts/scroll_hint.gd")

const NavigationIcons = preload("res://scripts/menu_button.gd")

signal back_requested
signal tutorial_requested

const WaveRound = preload("res://scripts/wave_round.gd")
const WaveJourney = preload("res://scripts/wave_journey.gd")
const DEMO_SECONDS: float = 2.4
const OUTLINE_SEGMENTS: int = 96
const WAVE_COLORS: Array[Color] = [Color("#60a5fa"), Color("#c084fc")]
const ALIGNED_COLOR: Color = Color("#5eead4")

var _round: WaveRound = WaveRound.new()
var _demo_elapsed: float

@onready var _waiting_wave: Control = %WaitingWave
@onready var _aligned_wave: Control = %AlignedWave
@onready var _waiting_caption: Label = %WaitingCaption
@onready var _play_demo: Button = %PlayDemo
@onready var _replay_tutorial: Button = %ReplayTutorial
@onready var _scroll: ScrollContainer = %GuideScroll
@onready var _back: Button = %GuideBack


func _ready() -> void:
	ScrollHint.attach(_scroll)
	NavigationIcons.set_action(_back, "Back")
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 1314
	_round.generate(0, WaveJourney.PRESET_TOLERANCES[WaveJourney.Preset.CLASSIC], 0, rng)
	_waiting_wave.draw.connect(_draw_waiting_wave)
	_aligned_wave.draw.connect(func() -> void: _draw_waves(_aligned_wave, _round.meetings[0], true))
	_play_demo.pressed.connect(_start_demo)
	_replay_tutorial.pressed.connect(func() -> void: tutorial_requested.emit())
	_back.pressed.connect(func() -> void: back_requested.emit())
	set_process(false)


func configure(great_precision: float, first_combo: int) -> void:
	%GradesBody.text = ("Precision rises as you tap closer to full overlap. Perfect starts at %d%%, "
		+ "Excellent at %d%%, and Great at %d%%. Other successful captures are Good.") % [
			roundi(WaveJourney.PERFECT_PRECISION * 100.0),
			roundi(WaveJourney.EXCELLENT_PRECISION * 100.0),
			roundi(great_precision * 100.0)]
	%ScoreBody.text = ("More precise captures and harder rounds earn more points. Every capture in a row adds %d%% "
		+ "to the score multiplier, up to ×%.0f. A miss or timeout resets that bonus.") % [
			roundi(WaveJourney.STREAK_SCORE_STEP * 100.0),
			1.0 + WaveJourney.MAX_SCORED_STREAK * WaveJourney.STREAK_SCORE_STEP]
	%ComboBody.text = ("Get %d Excellent or Perfect captures in a row to see Combo ×%d. Great and Good still score "
		+ "points and end the visible combo. Highest combo keeps your best for that journey.") % [first_combo, first_combo]


func open(reduced_motion: bool) -> void:
	_reset_demo()
	set_reduced_motion(reduced_motion)
	show()
	_scroll.set_deferred("scroll_vertical", 0)


func set_reduced_motion(enabled: bool) -> void:
	_play_demo.visible = not enabled
	if enabled:
		_reset_demo()


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready() and not visible:
		_reset_demo()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		back_requested.emit()


func _reset_demo() -> void:
	set_process(false)
	_demo_elapsed = 0.0
	_waiting_caption.text = "Waves apart"
	_play_demo.text = "Play demo"
	_waiting_wave.queue_redraw()


func _start_demo() -> void:
	_reset_demo()
	_play_demo.text = "Restart demo"
	set_process(true)


func _process(delta: float) -> void:
	_demo_elapsed = minf(DEMO_SECONDS, _demo_elapsed + delta)
	var age: float = _round.meetings[0] * (_demo_elapsed / DEMO_SECONDS)
	if _demo_elapsed >= DEMO_SECONDS:
		_waiting_caption.text = "Perfect"
		_play_demo.text = "Replay demo"
		set_process(false)
	else:
		_waiting_caption.text = "Tap now" if _round.capture_ratio(age) <= 1.0 else "Waves approaching"
	_waiting_wave.queue_redraw()


func _draw_waiting_wave() -> void:
	var age: float = _round.meetings[0] * (_demo_elapsed / DEMO_SECONDS)
	_draw_waves(_waiting_wave, age, _round.capture_ratio(age) <= 1.0)


func _draw_waves(view: Control, age: float, aligned: bool) -> void:
	var center: Vector2 = view.size * 0.5
	var radius: float = minf(view.size.x, view.size.y) * 0.33
	var motion: float = _round.motion_at(age)
	for index in _round.waves.size():
		var points: PackedVector2Array = PackedVector2Array()
		points.resize(OUTLINE_SEGMENTS + 1)
		for segment in points.size():
			var angle: float = TAU * float(segment) / OUTLINE_SEGMENTS
			var edge: float = _round.radius_at(_round.waves[index], angle, motion)
			points[segment] = center + Vector2.from_angle(angle) * radius * edge
		view.draw_polyline(points, ALIGNED_COLOR if aligned else WAVE_COLORS[index], 2.0, true)
