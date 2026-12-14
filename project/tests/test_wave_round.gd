extends SceneTree

const WaveRound = preload("res://scripts/wave_round.gd")
const EPSILON: float = 0.000000000001

var failures: int = 0


func _initialize() -> void:
	_check_motion_and_radius()
	_check_capture_frequency_limit()
	_check_reproducibility()
	_check_generation_bounds_and_alignment()
	if failures == 0:
		print("PASS: V0.13 wave equations, exact alignment, seeded replay, parameter bounds and capture frequency limit")
	quit(0 if failures == 0 else 1)


func _check_motion_and_radius() -> void:
	var round_data: WaveRound = WaveRound.new()
	round_data.meetings = PackedFloat64Array([2.0, 5.0, 9.0])
	_check(round_data.motion_at(0.0) == -2.0, "motion before first meeting")
	_check(absf(round_data.motion_at(3.5) - 3.0 / PI) < EPSILON, "positive first gap")
	_check(absf(round_data.motion_at(7.0) + 4.0 / PI) < EPSILON, "negative second gap")
	_check(round_data.motion_at(10.0) == 1.0, "odd-count tail")
	round_data.meetings = PackedFloat64Array([2.0, 5.0])
	_check(round_data.motion_at(6.0) == -1.0, "even-count tail")
	_check(round_data.nearest_meeting_index(3.5) == 0, "nearest meeting tie uses earlier window")
	_check(round_data.nearest_meeting_index(3.5001) == 1, "nearest meeting after midpoint")

	round_data.theta = 0.0
	round_data.target = 3
	round_data.amplitude = 0.15
	var wave: WaveRound.Wave = WaveRound.Wave.new()
	wave.frequency = 0.5
	wave.amplitude = 0.01
	wave.radial = 0.1
	wave.harmonic = 0.02
	wave.harmonic_frequency = 5
	wave.harmonic_phase = PI * 0.5
	var expected_radius: float = (1.0 + 0.16 * 0.5 - 0.02) * 1.1
	_check(absf(round_data.radius_at(wave, PI * 0.5, 1.0) - expected_radius) < EPSILON,
		"fractional frequency, amplitude, radial and harmonic terms")


func _check_capture_frequency_limit() -> void:
	var round_data: WaveRound = WaveRound.new()
	round_data.meetings = PackedFloat64Array([1.0])
	round_data.windows = PackedFloat64Array([1.0])
	round_data.target = 3
	round_data.amplitude = 0.15
	var first: WaveRound.Wave = WaveRound.Wave.new()
	var second: WaveRound.Wave = WaveRound.Wave.new()
	round_data.waves = [first, second]
	for spread in [0.0, 0.19, 0.20]:
		second.frequency = -spread
		_check(round_data.capture_ratio(0.0) == round_data.alignment_ratio(0.0),
			"an in-limit frequency spread preserves the RMS ratio")
	second.frequency = -0.201
	_check(round_data.alignment_ratio(0.0) <= 1.0, "fixture lies inside the unmodified RMS window")
	_check(is_inf(round_data.capture_ratio(0.0)), "a spread above 0.20 rejects the capture")
	_check(round_data.capture_ratio(1.0) == 0.0, "the exact meeting remains a perfect capture")


func _check_reproducibility() -> void:
	var first_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var replay_rng: RandomNumberGenerator = RandomNumberGenerator.new()
	first_rng.seed = 13014
	replay_rng.seed = 13014
	var first: WaveRound = WaveRound.new()
	var replay: WaveRound = WaveRound.new()
	var previous: int = 0
	for hits in [0, 2, 8, 12, 24, 56, 96]:
		first.generate(hits, 75, previous, first_rng)
		replay.generate(hits, 75, previous, replay_rng)
		_check(_round_values(first) == _round_values(replay), "seeded round at %d hits" % hits)
		_check(first_rng.state == replay_rng.state, "seed replay RNG state")
		previous = first.waves.size()
	replay_rng.seed = 13015
	replay.generate(96, 75, previous, replay_rng)
	_check(_round_values(first) != _round_values(replay), "different seed varies the round")


func _check_generation_bounds_and_alignment() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	var round_data: WaveRound = WaveRound.new()
	var saw_single: bool = false
	var saw_relief: bool = false
	var saw_all_modifiers: bool = false
	for seed in range(32):
		rng.seed = seed
		for hits in [0, 2, 7, 8, 12, 20, 36, 56, 72, 150]:
			var tolerance: int = 40 if seed % 2 == 0 else 120
			round_data.generate(hits, tolerance, 3, rng)
			saw_single = saw_single or round_data.meetings.size() == 1
			saw_relief = saw_relief or round_data.relief
			saw_all_modifiers = saw_all_modifiers or (
				round_data.morph and round_data.radial and round_data.compound)
			_check_bounds(round_data, hits, tolerance)
			for meeting in round_data.meetings:
				_check(round_data.motion_at(meeting) == 0.0, "zero motion at generated meeting")
				_check(round_data.alignment_ratio(meeting) == 0.0, "exact alignment at generated meeting")
	_check(saw_single and saw_relief and saw_all_modifiers,
		"test seeds cover single meetings, relief and all modifiers together")


func _check_bounds(round_data: WaveRound, hits: int, tolerance: int) -> void:
	var maximum: int = mini(10, 2 + floori(hits / 3.0))
	if round_data.relief:
		maximum = mini(4, maximum)
	_check(round_data.waves.size() >= 2 and round_data.waves.size() <= maximum, "wave count bounds")
	_check(round_data.target >= 3 and round_data.target <= 7, "target frequency bounds")
	_check(round_data.amplitude >= 0.12 and round_data.amplitude <= 0.19, "initial amplitude bounds")
	_check(round_data.meetings[0] >= 1.1 and round_data.deadline > round_data.meetings[-1],
		"meetings fit round deadline")
	if round_data.meetings.size() == 1:
		_check(round_data.deadline >= 4.1 and round_data.deadline <= 7.9, "single-meeting deadline")
		_check(round_data.deadline - round_data.meetings[0] >= 0.65 - EPSILON, "single-meeting tail")
	for index in range(1, round_data.meetings.size()):
		var gap: float = round_data.meetings[index] - round_data.meetings[index - 1]
		var lower: float = 2.15 - round_data.intensity * 0.45
		var upper: float = 2.9 + round_data.intensity * 0.5
		_check(gap >= lower - EPSILON and gap <= upper + EPSILON, "meeting spacing bounds")
	_check(round_data.window_duration >= 0.19 * tolerance / 100.0 - EPSILON
		and round_data.window_duration <= 0.85 * tolerance / 100.0 + EPSILON, "time window bounds")
	for window in round_data.windows:
		_check(window >= WaveRound.MIN_WINDOW_ERROR and is_finite(window), "error window floor")
	for wave in round_data.waves:
		_check(absf(wave.frequency) * round_data.span <= round_data.target - 1 + EPSILON,
			"frequency bound across span")
		_check(absf(wave.amplitude) * round_data.span <= round_data.amplitude * 0.8 + EPSILON,
			"amplitude bound across span")
		_check(absf(wave.radial) * round_data.span <= 0.4 + EPSILON, "radial bound across span")
		_check(hits >= 2 or wave.frequency == 0.0, "morph unlock threshold")
		_check(hits >= 8 or wave.radial == 0.0, "radial unlock threshold")
		_check(hits >= 12 or wave.harmonic == 0.0, "harmonic unlock threshold")
	_check(round_data.alignment_error(0.0) > 0.0, "waves visibly separate before alignment")


func _round_values(round_data: WaveRound) -> Array:
	var values: Array = [round_data.level, round_data.intensity, round_data.relief, round_data.morph,
		round_data.radial, round_data.compound, round_data.theta, round_data.target,
		round_data.amplitude, round_data.deadline, round_data.span, round_data.window_duration,
		round_data.difficulty, round_data.meetings, round_data.windows]
	for wave in round_data.waves:
		values.append([wave.rotation, wave.frequency, wave.amplitude, wave.radial, wave.harmonic,
			wave.harmonic_frequency, wave.harmonic_phase])
	return values


func _check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		printerr("FAIL: ", message)
