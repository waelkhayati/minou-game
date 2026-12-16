extends RefCounted
## Sprint 2 play loop. The caller supplies elapsed active time.

const WaveRound = preload("res://scripts/wave_round.gd")
const MILESTONES: Array[int] = [3, 5, 10, 15, 20]
const EXCELLENT_PRECISION: float = 0.90
const PERFECT_PRECISION: float = 0.97
const STREAK_SCORE_STEP: float = 0.05
const MAX_SCORED_STREAK: int = 20
const LOSS_COOLDOWN_SECONDS: float = 0.8
const STARTING_LIVES: int = 3
const REGULAR_PACE: float = 1.20

enum Phase { ACTIVE, COOLDOWN, FINISHED }
enum Event { NONE, CAPTURE, PERFECT, MILESTONE, MISS, TIMEOUT }
enum Preset { CLASSIC, EXPERT, MASTER }

const PRESET_NAMES: Array[String] = ["Classic", "Expert", "Master"]
const PRESET_TOLERANCES: Array[int] = [100, 75, 55]


class Capture:
	var lobes: int
	var angle: float
	var amplitude: float
	var precision: float
	var color_index: int


var seed: int
var preset: Preset
var round_data: WaveRound
var phase: Phase
var event: Event
var lives: int
var hits: int
var streak: int
var excellent_streak: int
var best_excellent_streak: int
var best_streak: int
var perfect_count: int
var perfect_streak: int
var best_perfect_streak: int
var best_perfect_wave_count: int
var best_last_life_streak: int
var has_last_moment_capture: bool
var captures_before_loss: int
var precision_sum: float
var score: int
var age: float
var cooldown_left: float
var captures: Array[Capture]

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func begin(journey_seed: int, selected_preset: Preset = Preset.CLASSIC) -> void:
	seed = journey_seed
	preset = selected_preset
	_rng.seed = seed
	hits = 0
	streak = 0
	excellent_streak = 0
	best_excellent_streak = 0
	best_streak = 0
	perfect_count = 0
	perfect_streak = 0
	best_perfect_streak = 0
	best_perfect_wave_count = 0
	best_last_life_streak = 0
	has_last_moment_capture = false
	captures_before_loss = 0
	precision_sum = 0.0
	score = 0
	lives = STARTING_LIVES
	captures.clear()
	_begin_round(0)


func shows_alignment_cue(ratio: float) -> bool:
	match preset:
		Preset.CLASSIC:
			return ratio <= 1.0
		Preset.EXPERT:
			return ratio <= 0.06
		_:
			return false


func advance(seconds: float) -> void:
	assert(seconds >= 0.0)
	while seconds > 0.0 and phase != Phase.FINISHED:
		if phase == Phase.ACTIVE:
			var time_left: float = round_data.deadline - age
			if seconds < time_left:
				age += seconds
				return
			age = round_data.deadline
			seconds -= time_left
			_lose_life(Event.TIMEOUT)
		else:
			if seconds < cooldown_left:
				cooldown_left -= seconds
				return
			seconds -= cooldown_left
			cooldown_left = 0.0
			if lives == 0:
				phase = Phase.FINISHED
			else:
				_begin_round(round_data.waves.size())


func tap() -> void:
	if phase != Phase.ACTIVE:
		return
	var ratio: float = round_data.capture_ratio(age)
	if ratio > 1.0:
		_lose_life(Event.MISS)
		return

	var precision: float = clampf(1.0 - 0.5 * ratio, 0.5, 1.0)
	hits += 1
	streak += 1
	excellent_streak = excellent_streak + 1 if precision >= EXCELLENT_PRECISION else 0
	best_excellent_streak = maxi(best_excellent_streak, excellent_streak)
	best_streak = maxi(best_streak, streak)
	precision_sum += precision
	score += maxi(1, roundi(100.0 * pow(precision, 3.0) * round_data.difficulty
		* (1.0 + mini(streak, MAX_SCORED_STREAK) * STREAK_SCORE_STEP)))
	var capture: Capture = Capture.new()
	capture.lobes = round_data.target
	capture.angle = round_data.theta
	capture.amplitude = round_data.amplitude
	capture.precision = precision
	capture.color_index = (hits - 1) % 10
	captures.append(capture)

	var perfect: bool = precision >= PERFECT_PRECISION
	perfect_streak = perfect_streak + 1 if perfect else 0
	best_perfect_streak = maxi(best_perfect_streak, perfect_streak)
	if perfect:
		perfect_count += 1
		best_perfect_wave_count = maxi(best_perfect_wave_count, round_data.waves.size())
	if lives == 1:
		best_last_life_streak = maxi(best_last_life_streak, streak)
	if lives == STARTING_LIVES:
		captures_before_loss += 1
	has_last_moment_capture = has_last_moment_capture or round_data.deadline - age <= 0.5
	var milestone: bool = streak in MILESTONES
	event = Event.MILESTONE if milestone else (Event.PERFECT if perfect else Event.CAPTURE)
	phase = Phase.COOLDOWN
	cooldown_left = 1.15 if milestone else 0.65


func _begin_round(previous_count: int) -> void:
	round_data = _generate_round(previous_count)
	age = 0.0
	cooldown_left = 0.0
	phase = Phase.ACTIVE
	event = Event.NONE


func _generate_round(previous_count: int) -> WaveRound:
	var generated: WaveRound = WaveRound.new()
	generated.generate(hits, PRESET_TOLERANCES[preset], previous_count, _rng)
	generated.apply_pace(REGULAR_PACE)
	return generated


func _lose_life(reason: Event) -> void:
	lives -= 1
	perfect_streak = 0
	streak = 0
	excellent_streak = 0
	phase = Phase.COOLDOWN
	event = reason
	cooldown_left = LOSS_COOLDOWN_SECONDS
