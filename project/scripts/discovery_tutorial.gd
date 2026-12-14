extends "res://scripts/wave_journey.gd"
## A separate practice journey. Each lesson starts from its own fixed seed.

enum Lesson { DISCOVERY, PRECISION, CREATION, INFINITY }

const CREATION_GOAL: int = 3
const INFINITY_SECONDS: float = 12.0
const LESSON_NAMES: Array[String] = ["Discovery", "Precision", "Creation", "Infinity"]
const LESSON_INSTRUCTIONS: Array[String] = [
	"Tap when the two waves align.",
	"Capture an Excellent or Perfect.",
	"Make three captures.",
	"Capture before time runs out. You have three hearts.",
]
const _LESSON_SEEDS: Array[int] = [1314, 5278, 8694, 12019]

var lesson: Lesson
var lesson_passed: bool


func start_lesson(selected: Lesson) -> void:
	lesson = selected
	lesson_passed = false
	begin(_LESSON_SEEDS[lesson])


func shows_alignment_cue(ratio: float) -> bool:
	if lesson == Lesson.PRECISION:
		return ratio <= 2.0 * (1.0 - EXCELLENT_PRECISION)
	return super.shows_alignment_cue(ratio)


func tap() -> void:
	var previous_hits: int = hits
	super.tap()
	if hits == previous_hits:
		return
	match lesson:
		Lesson.PRECISION:
			lesson_passed = captures[-1].precision >= EXCELLENT_PRECISION
		Lesson.CREATION:
			lesson_passed = hits >= CREATION_GOAL
		_:
			lesson_passed = true


func _begin_round(previous_count: int) -> void:
	if lesson_passed:
		phase = Phase.FINISHED
		return
	super._begin_round(previous_count)


func _generate_round(previous_count: int) -> WaveRound:
	var generated: WaveRound = WaveRound.new()
	var infinity: bool = lesson == Lesson.INFINITY
	var tolerance: int = 120 if lesson == Lesson.DISCOVERY else PRESET_TOLERANCES[Preset.CLASSIC]
	generated.generate(hits, tolerance, previous_count, _rng, 3 if infinity else 2,
		INFINITY_SECONDS if infinity else 0.0)
	return generated


func _lose_life(reason: Event) -> void:
	super._lose_life(reason)
	if lesson != Lesson.INFINITY:
		lives += 1
