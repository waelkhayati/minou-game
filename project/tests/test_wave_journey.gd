extends SceneTree

const WaveRound = preload("res://scripts/wave_round.gd")
const WaveJourney = preload("res://scripts/wave_journey.gd")

var failures: int = 0


func _initialize() -> void:
	_check_regular_pace()
	var journey: WaveJourney = WaveJourney.new()
	journey.begin(1314)
	_check(journey.lives == 3 and journey.phase == WaveJourney.Phase.ACTIVE, "starts with three lives")
	journey.advance(journey.round_data.meetings[0] + journey.round_data.window_duration)
	_check(journey.lives == 3, "passing a meeting alone does not cost a life")

	journey.begin(1314)
	for combo in range(1, 4):
		var previously_scored: int = journey.score
		var points: int = roundi(100.0 * journey.round_data.difficulty * (1.0 + combo * 0.05))
		journey.advance(journey.round_data.meetings[0])
		journey.tap()
		_check(journey.score == previously_scored + points, "perfect score equation")
		_check(journey.hits == combo and journey.streak == combo, "capture and combo increments")
		_check(journey.perfect_count == combo and journey.precision_sum == float(combo), "perfect precision")
		journey.tap()
		_check(journey.hits == combo and journey.lives == 3, "cooldown rejects extra taps")
		_check(journey.cooldown_left == (1.15 if combo == 3 else 0.65), "capture cooldown duration")
		journey.advance(journey.cooldown_left)

	_check(journey.round_data.alignment_ratio(0.0) > 1.0, "fixture reliably starts outside the window")
	journey.tap()
	_check(journey.event == WaveJourney.Event.MISS and journey.lives == 2 and journey.streak == 0,
		"wrong tap loses one life and resets combo")
	_check(journey.best_streak == 3 and journey.captures.size() == 3, "miss preserves best combo and art")
	journey.advance(0.8)
	for remaining_lives in [1, 0]:
		journey.advance(journey.round_data.deadline)
		_check(journey.event == WaveJourney.Event.TIMEOUT and journey.lives == remaining_lives,
			"deadline loses one life")
		journey.advance(0.8)
	_check(journey.phase == WaveJourney.Phase.FINISHED, "journey ends after last failed round")
	_check_phone_seed_frequency_rejection()
	_check_presets()
	_check_excellent_streak()
	if failures == 0:
		print("PASS: captures, score, combo, lives, timeout, phone-seed regression, presets and Excellent combo")
	quit(0 if failures == 0 else 1)


func _check_regular_pace() -> void:
	for preset: WaveJourney.Preset in [WaveJourney.Preset.CLASSIC, WaveJourney.Preset.EXPERT, WaveJourney.Preset.MASTER]:
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = 1314
		var baseline: WaveRound = WaveRound.new()
		baseline.generate(0, WaveJourney.PRESET_TOLERANCES[preset], 0, rng)
		var journey: WaveJourney = WaveJourney.new()
		journey.begin(1314, preset)
		var faster: WaveRound = journey.round_data
		_check(is_equal_approx(faster.deadline * 1.20, baseline.deadline)
			and is_equal_approx(faster.window_duration * 1.20, baseline.window_duration),
			"regular deadlines and windows run at 120 percent pace in every preset")
		for index in range(baseline.meetings.size()):
			_check(is_equal_approx(faster.meetings[index] * 1.20, baseline.meetings[index])
				and is_zero_approx(faster.capture_ratio(faster.meetings[index])),
				"accelerated meetings still align exactly")
		var sample_time: float = baseline.meetings[0] - baseline.window_duration * 0.2
		_check(is_equal_approx(faster.capture_ratio(sample_time / 1.20), baseline.capture_ratio(sample_time))
			and faster.difficulty == baseline.difficulty, "time scaling preserves capture accuracy and score weighting")


func _check_phone_seed_frequency_rejection() -> void:
	var journey: WaveJourney = WaveJourney.new()
	journey.begin(1636985583)
	for capture_index in range(2):
		journey.advance(journey.round_data.meetings[0])
		journey.tap()
		journey.advance(journey.cooldown_left)
	_check(journey.hits == 2 and journey.age == 0.0, "phone seed reaches the opening of round three")
	_check(journey.round_data.alignment_ratio(journey.age) <= 1.0, "phone seed previously accepted")
	var score_before: int = journey.score
	journey.tap()
	_check(journey.event == WaveJourney.Event.MISS and journey.lives == 2 and journey.hits == 2
		and journey.score == score_before, "phone-seed frequency mismatch is a miss without points")


func _check_presets() -> void:
	var journey: WaveJourney = WaveJourney.new()
	journey.begin(1314)
	var classic_window: float = journey.round_data.window_duration
	var meeting_times: PackedFloat64Array = journey.round_data.meetings
	_check(journey.shows_alignment_cue(1.0) and not journey.shows_alignment_cue(1.01),
		"Classic cue covers the full valid range")

	journey.begin(1314, WaveJourney.Preset.EXPERT)
	_check(is_equal_approx(journey.round_data.window_duration, classic_window * 0.75),
		"Expert has 75 percent timing tolerance")
	_check(journey.round_data.meetings == meeting_times, "tolerance does not change meeting times")
	_check(journey.shows_alignment_cue(0.06) and not journey.shows_alignment_cue(0.061),
		"Expert cue covers the perfect range only")
	journey.advance(journey.round_data.meetings[0] - journey.round_data.window_duration * 0.25)
	var ratio: float = journey.round_data.capture_ratio(journey.age)
	_check(ratio > 0.06 and ratio <= 1.0, "Expert fixture is valid without a cue")
	journey.tap()
	_check(journey.event == WaveJourney.Event.CAPTURE and journey.hits == 1,
		"Expert accepts valid taps outside the perfect range")
	journey.advance(journey.cooldown_left)
	_check(journey.preset == WaveJourney.Preset.EXPERT, "Expert stays selected between rounds")

	journey.begin(1314, WaveJourney.Preset.MASTER)
	_check(is_equal_approx(journey.round_data.window_duration, classic_window * 0.55),
		"Master has 55 percent timing tolerance")
	_check(not journey.shows_alignment_cue(0.0), "Master has no pre-tap cue at exact alignment")
	journey.advance(journey.round_data.meetings[0])
	journey.tap()
	_check(journey.event == WaveJourney.Event.PERFECT, "Master still scores exact alignment as perfect")
	journey.advance(journey.cooldown_left)
	journey.advance(journey.round_data.deadline)
	_check(journey.event == WaveJourney.Event.TIMEOUT and journey.lives == 2, "Master timer stays on")


func _check_excellent_streak() -> void:
	var journey: WaveJourney = WaveJourney.new()
	journey.begin(1314)
	for capture_index in range(2):
		journey.advance(journey.round_data.meetings[0])
		journey.tap()
		_check(journey.excellent_streak == capture_index + 1, "excellent or better extends visible combo")
		journey.advance(journey.cooldown_left)

	var age: float = journey.round_data.meetings[0] - journey.round_data.window_duration * 0.18
	var ratio: float = journey.round_data.capture_ratio(age)
	_check(ratio > 0.2 and ratio <= 0.5, "fixture is a Great capture below Excellent")
	journey.advance(age)
	journey.tap()
	_check(journey.excellent_streak == 0 and journey.streak == 3
		and journey.event == WaveJourney.Event.MILESTONE, "Great capture breaks only the visible combo")
	_check(journey.best_excellent_streak == 2, "lower grade preserves the run's highest combo")
	journey.advance(journey.cooldown_left)
	journey.advance(journey.round_data.meetings[0])
	journey.tap()
	_check(journey.excellent_streak == 1 and journey.streak == 4, "visible combo restarts independently")
	journey.advance(journey.cooldown_left)
	journey.advance(journey.round_data.deadline)
	_check(journey.excellent_streak == 0 and journey.streak == 0, "timeout clears both combo counters")
	_check(journey.best_excellent_streak == 2, "timeout preserves the run's highest combo")
	journey.begin(1314)
	_check(journey.best_excellent_streak == 0, "new journey clears its highest combo")


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", message)
