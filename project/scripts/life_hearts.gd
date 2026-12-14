extends Control

const WaveJourney = preload("res://scripts/wave_journey.gd")
const LOSS_SECONDS: float = 0.44
const SPACING: float = 30.0
const LIVING: Color = Color("#fb8ca7")
const EMPTY: Color = Color("#8e6e65")
const GOLD: Color = Color("#efc68a")
const OUTLINE: PackedVector2Array = [
	Vector2(0, -4.5), Vector2(-4, -8.5), Vector2(-8, -8.5), Vector2(-11, -4.5),
	Vector2(-9, 0.5), Vector2(0, 8.5), Vector2(9, 0.5), Vector2(11, -4.5),
	Vector2(8, -8.5), Vector2(4, -8.5), Vector2(0, -4.5),
]
const LEFT_FACET: PackedVector2Array = [
	Vector2(-10, -4.5), Vector2(-7.8, -7.8), Vector2(-4, -7.8), Vector2(-0.5, -4.2),
	Vector2(-4.2, 0.0), Vector2(-8.2, 0.0),
]
const LOWER_FACET: PackedVector2Array = [
	Vector2(9.8, -4.4), Vector2(8.2, 0.0), Vector2(0.0, 7.7), Vector2(3.1, -0.5),
]
const INNER_FACET: PackedVector2Array = [
	Vector2(-4.2, 0.0), Vector2(-0.5, -4.2), Vector2(3.1, -0.5), Vector2(0.0, 7.7),
]

var _lives: int = WaveJourney.STARTING_LIVES
var _loss_progress: float = 1.0


func update_lives(lives: int, loss_elapsed: float) -> void:
	var progress: float = clampf(loss_elapsed / LOSS_SECONDS, 0.0, 1.0)
	if lives == _lives and is_equal_approx(progress, _loss_progress):
		return
	if lives != _lives:
		accessibility_name = "1 life remaining" if lives == 1 else "%d lives remaining" % lives
	_lives = lives
	_loss_progress = progress
	queue_redraw()


func _draw() -> void:
	for index in range(WaveJourney.STARTING_LIVES):
		var center: Vector2 = Vector2(SPACING * (index + 0.5), size.y * 0.5)
		var alive: bool = index < _lives
		_draw_heart(center, 1.0, LIVING if alive else EMPTY, alive)
		if index == _lives and _loss_progress < 1.0:
			_draw_loss(center)


func _draw_heart(center: Vector2, heart_scale: float, color: Color, filled: bool) -> void:
	draw_set_transform(center, 0.0, Vector2.ONE * heart_scale)
	if filled:
		draw_colored_polygon(OUTLINE, Color(0.60, 0.22, 0.41, color.a))
		draw_colored_polygon(LEFT_FACET, Color(color, color.a))
		draw_colored_polygon(LOWER_FACET, Color(0.36, 0.12, 0.32, color.a))
		draw_colored_polygon(INNER_FACET, Color(0.91, 0.38, 0.58, color.a))
		draw_polyline(OUTLINE, Color(GOLD, color.a), 1.25, true)
	else:
		draw_colored_polygon(OUTLINE, Color("#160f20"))
		draw_polyline(OUTLINE, color, 1.1, true)
		draw_line(Vector2(-4, 0), Vector2(4, 0), Color(color, 0.62), 1.0, true)
	draw_set_transform(Vector2.ZERO)


func _draw_loss(center: Vector2) -> void:
	var pulse: float = smoothstep(0.0, 0.22, _loss_progress)
	var collapse: float = smoothstep(0.22, 0.84, _loss_progress)
	var heart_scale: float = lerpf(1.0 + 0.26 * pulse, 0.50, collapse)
	_draw_heart(center + Vector2(0.0, 4.0 * collapse), heart_scale,
		Color(LIVING, 1.0 - collapse), true)

	var dispersal: float = smoothstep(0.18, 1.0, _loss_progress)
	var spark_color: Color = Color(LIVING, 0.68 * pulse * (1.0 - dispersal))
	for index in range(4):
		var direction: Vector2 = Vector2.from_angle(TAU * index / 4.0 + PI * 0.25)
		draw_circle(center + direction * (8.0 + 10.0 * dispersal), 1.4, spark_color, true, -1.0, true)
