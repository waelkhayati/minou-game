extends RefCounted
## V0.13 CPU round generation and alignment model. All times are active seconds.

const ANGLE_SAMPLES: int = 96
const MIN_WINDOW_ERROR: float = 0.00001
const MAX_CAPTURE_FREQUENCY_SPREAD: float = 0.20


class Wave:
	var rotation: float
	var frequency: float
	var amplitude: float
	var radial: float
	var harmonic: float
	var harmonic_frequency: int
	var harmonic_phase: float


var level: int
var intensity: float
var relief: bool
var morph: bool
var radial: bool
var compound: bool
var theta: float
var target: int
var amplitude: float
var deadline: float
var span: float
var window_duration: float
var difficulty: float
var meetings: PackedFloat64Array
var windows: PackedFloat64Array
var waves: Array[Wave]


func generate(hits: int, tolerance: int, previous_count: int, rng: RandomNumberGenerator,
		fixed_count: int = 0, fixed_deadline: float = 0.0) -> void:
	assert(hits >= 0)
	assert(tolerance >= 40 and tolerance <= 120 and tolerance % 5 == 0)
	level = 1 + floori(hits / 4.0)
	var max_waves: int = mini(10, 2 + floori(hits / 3.0))
	intensity = clampf((level - 1) / 18.0, 0.0, 1.0)
	relief = level >= 3 and _uniform(rng) < 0.18
	var count_range: int = mini(3, max_waves - 1) if relief else max_waves - 1
	var count: int = 2 + floori(_uniform(rng) * count_range)
	if not relief and max_waves > 2 and count == previous_count and _uniform(rng) < 0.70:
		# Draw from the range with the previous count removed.
		count = 2 + floori(_uniform(rng) * (max_waves - 2))
		if count >= previous_count:
			count += 1
	if fixed_count > 0:
		count = fixed_count
	var motion_scale: float = _range(rng, 0.8, 1.2) * (1.0 + intensity * 0.85)
	if relief:
		motion_scale *= 0.72
	_generate_meetings(rng)
	if fixed_deadline > 0.0:
		deadline = fixed_deadline
		while meetings.size() > 1 and meetings[-1] > deadline - 0.65:
			meetings.resize(meetings.size() - 1)
		span = maxf(meetings[0], deadline - meetings[-1])
		for index in range(1, meetings.size()):
			span = maxf(span, (meetings[index] - meetings[index - 1]) / PI)
	theta = _range(rng, 0.0, TAU)
	target = 3 + floori(_uniform(rng) * 5.0)
	amplitude = _range(rng, 0.12, 0.19)
	morph = hits >= 2 and _uniform(rng) < minf(0.96, 0.45 + hits * 0.045)
	radial = hits >= 8 and _uniform(rng) < 0.55
	compound = hits >= 12 and _uniform(rng) < 0.55

	waves.clear()
	for index in range(count):
		var direction: float = -1.0 if index % 2 == 0 else 1.0
		var wave: Wave = Wave.new()
		wave.rotation = direction * _range(rng, 0.16, 0.54) * motion_scale
		if morph:
			var frequency_limit: float = (target - 1) / span
			var amplitude_limit: float = amplitude * 0.8 / span
			wave.frequency = clampf(direction * _range(rng, 0.17, 0.55) * motion_scale,
				-frequency_limit, frequency_limit)
			wave.amplitude = clampf(direction * _range(rng, 0.006, 0.018) * motion_scale,
				-amplitude_limit, amplitude_limit)
		if radial:
			var radial_limit: float = 0.4 / span
			wave.radial = clampf(direction * _range(rng, 0.025, 0.055) * motion_scale,
				-radial_limit, radial_limit)
		if compound:
			wave.harmonic = direction * _range(rng, 0.012, 0.035) * motion_scale
		wave.harmonic_frequency = target + 2 + index % 3
		wave.harmonic_phase = _range(rng, 0.0, TAU)
		waves.append(wave)

	var relief_bonus: float = 0.14 if relief else 0.0
	window_duration = clampf(_range(rng, 0.46, 0.72) - intensity * 0.30 + relief_bonus,
		0.19, 0.85) * tolerance / 100.0
	windows.resize(meetings.size())
	for index in range(meetings.size()):
		var half_window: float = window_duration * 0.5
		var left_error: float = alignment_error(meetings[index] - half_window)
		var right_error: float = alignment_error(meetings[index] + half_window)
		windows[index] = maxf(MIN_WINDOW_ERROR, minf(left_error, right_error))
	var feature_weight: float = 1.0 + (count - 2) * 0.11
	feature_weight += 0.35 if morph else 0.0
	feature_weight += 0.25 if radial else 0.0
	feature_weight += 0.30 if compound else 0.0
	difficulty = feature_weight * pow(0.55 / window_duration, 0.7) * (1.0 + intensity * 0.3)


func apply_pace(pace: float) -> void:
	assert(pace > 0.0)
	deadline /= pace
	span /= pace
	window_duration /= pace
	for index in range(meetings.size()):
		meetings[index] /= pace
	# Motion is measured in round seconds. Keep each wave's shape and scoring
	# window identical at the corresponding point in the faster timeline.
	for wave in waves:
		wave.rotation *= pace
		wave.frequency *= pace
		wave.amplitude *= pace
		wave.radial *= pace
		wave.harmonic *= pace


func motion_at(age: float) -> float:
	var last_index: int = meetings.size() - 1
	if age <= meetings[0]:
		return age - meetings[0]
	if age >= meetings[last_index]:
		var direction: float = 1.0 if meetings.size() % 2 == 1 else -1.0
		return direction * (age - meetings[last_index])
	for index in range(last_index):
		if age < meetings[index + 1]:
			var gap: float = meetings[index + 1] - meetings[index]
			var progress: float = (age - meetings[index]) / gap
			var direction: float = 1.0 if index % 2 == 0 else -1.0
			return direction * gap / PI * sin(PI * progress)
	return 0.0


func radius_at(wave: Wave, angle: float, motion: float) -> float:
	var z: float = angle - theta - wave.rotation * motion
	var frequency: float = _effective_frequency(wave, motion)
	var lower: int = floori(frequency)
	var blend: float = frequency - lower
	var lobes: float = (1.0 - blend) * cos(lower * z) + blend * cos((lower + 1) * z)
	var base: float = 1.0 + (amplitude + wave.amplitude * motion) * lobes + 0.035 * cos(z)
	base += wave.harmonic * motion * cos(wave.harmonic_frequency * z + wave.harmonic_phase)
	return base * (1.0 + wave.radial * motion)


func alignment_error(age: float) -> float:
	var motion: float = motion_at(age)
	var sum_squared: float = 0.0
	for index in range(ANGLE_SAMPLES):
		var angle: float = TAU * index / ANGLE_SAMPLES
		var smallest: float = INF
		var largest: float = -INF
		for wave in waves:
			var radius: float = radius_at(wave, angle, motion)
			smallest = minf(smallest, radius)
			largest = maxf(largest, radius)
		var spread: float = largest - smallest
		sum_squared += spread * spread
	return sqrt(sum_squared / ANGLE_SAMPLES)


func nearest_meeting_index(age: float) -> int:
	for index in range(meetings.size() - 1):
		var midpoint: float = meetings[index] + (meetings[index + 1] - meetings[index]) * 0.5
		if age <= midpoint:
			return index
	return meetings.size() - 1


func alignment_ratio(age: float) -> float:
	return alignment_error(age) / windows[nearest_meeting_index(age)]


func capture_ratio(age: float) -> float:
	## Keep the RMS ratio for scoring. Reject wider frequency spreads before testing the RMS window.
	var motion: float = motion_at(age)
	var lowest: float = INF
	var highest: float = -INF
	for wave in waves:
		var frequency: float = _effective_frequency(wave, motion)
		lowest = minf(lowest, frequency)
		highest = maxf(highest, frequency)
	if highest > lowest + MAX_CAPTURE_FREQUENCY_SPREAD:
		return INF
	return alignment_ratio(age)


func _effective_frequency(wave: Wave, motion: float) -> float:
	return maxf(1.0, target + wave.frequency * motion)


func _generate_meetings(rng: RandomNumberGenerator) -> void:
	var choices: Array[int]
	if level <= 2:
		choices = [4, 4, 5]
	elif level <= 5:
		choices = [3, 4]
	elif level <= 9:
		choices = [2, 3]
	elif level <= 14:
		choices = [1, 2, 2, 3]
	else:
		choices = [1, 1, 2]
	var count: int = choices[floori(_uniform(rng) * choices.size())]
	if relief and level >= 6:
		count = mini(count + 1, 4)
	meetings.resize(count)
	if count == 1:
		deadline = _range(rng, 4.1, 7.9)
		meetings[0] = clampf(deadline * _range(rng, 0.25, 0.82), 1.1, deadline - 0.65)
		span = maxf(meetings[0], deadline - meetings[0])
		return

	meetings[0] = _range(rng, 1.6 - intensity * 0.4, 2.3 + intensity * 0.65)
	span = meetings[0]
	for index in range(1, count):
		var gap: float = _range(rng, 2.15 - intensity * 0.45, 2.9 + intensity * 0.5)
		meetings[index] = meetings[index - 1] + gap
		span = maxf(span, gap / PI)
	deadline = meetings[count - 1] + _range(rng, 0.85, 1.7 + intensity * 1.4)
	span = maxf(span, deadline - meetings[count - 1])


func _uniform(rng: RandomNumberGenerator) -> float:
	# The count formulas require a uniform draw strictly below one.
	return rng.randi() / 4294967296.0


func _range(rng: RandomNumberGenerator, lower: float, upper: float) -> float:
	return lower + _uniform(rng) * (upper - lower)
