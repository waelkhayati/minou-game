extends Control
## Visual-only simulation. Separate randomness keeps the seeded journey reproducible.

const BASE_RADIUS: float = 365.0 * 0.265
const STAR_LIMIT: int = 240
const BLOOM_SECONDS: float = 0.55
const TIMER_TICK_COUNT: int = 48
const TIMER_CURVE_SEGMENTS: int = 192
const TIMER_BRASS: Color = Color("#947552")
const TIMER_INLAY: Color = Color("#dcb888")
const TIMER_URGENT: Color = Color("#fb7185")


class Star:
	var direction: Vector2
	var speed: float
	var radius: float
	var size: float
	var alpha: float
	var hue: float


class Particle:
	var velocity: Vector2
	var trail: bool
	var color: Color
	var size: float


var mothdust: bool
var reduced_motion: bool
var accent: Color = Color("#5eead4")
var timer_visible: bool
var timer_left: float
var timer_deadline: float
var light_scale: float = 1.0
var effects_level: float = 1.0
var bloom_left: float
var enhanced: bool
var milestone: bool

var _streak: int
var _star_credit: float
var _stars: Array[Star]
var _particles: Array[Particle]
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func reset(seed: int) -> void:
	_rng.seed = seed ^ 0x4bc05916
	_stars.clear()
	_particles.clear()
	_star_credit = 0.0
	_streak = 0
	bloom_left = 0.0
	enhanced = false
	milestone = false
	# Let the opening field show the same stars the simulation would have spawned.
	for step in range(120):
		advance(1.0 / 30.0, 0)


func set_reduced_motion(enabled: bool) -> void:
	reduced_motion = enabled
	if enabled:
		_particles.clear()
		bloom_left = 0.0
	queue_redraw()


func bloom(streak: int, is_perfect: bool, is_milestone: bool, colors: Array[Color]) -> void:
	if reduced_motion:
		return
	enhanced = is_perfect or is_milestone
	milestone = is_milestone
	bloom_left = BLOOM_SECONDS
	_particles.clear()
	var particle_count: int = 65 if milestone else 18 + streak
	particle_count = roundi(particle_count * effects_level)
	for index in range(particle_count):
		var particle: Particle = Particle.new()
		particle.velocity = Vector2.from_angle(_rng.randf_range(0.0, TAU)) * _rng.randf_range(75.0, 205.0)
		particle.trail = mothdust and is_perfect
		if particle.trail:
			particle.color = Color("#d6afff").lerp(Color("#f8eaff"), float(index % 4) / 5.0)
		else:
			particle.color = colors[index % colors.size()] if milestone else accent
		particle.size = _rng.randf_range(0.65, 1.65)
		_particles.append(particle)


func advance(seconds: float, streak: int) -> void:
	_streak = streak
	if reduced_motion:
		return
	bloom_left = maxf(0.0, bloom_left - seconds)
	var bloom_strength: float = bloom_left / BLOOM_SECONDS
	var streak_speed: float = 0.5 + mini(streak, 30) * 0.085
	var view_radius: float = size.length() * 0.5
	for index in range(_stars.size() - 1, -1, -1):
		var star: Star = _stars[index]
		star.radius += seconds * star.speed * streak_speed * (1.0 + star.radius / 150.0)
		if star.radius > view_radius:
			_stars.remove_at(index)
	_star_credit += seconds * effects_level * (5.0 + mini(streak, 30) * 2.7 + 35.0 * bloom_strength)
	var spawned: int = floori(_star_credit)
	_star_credit -= spawned
	for index in range(mini(spawned, STAR_LIMIT - _stars.size())):
		var star: Star = Star.new()
		star.direction = Vector2.from_angle(_rng.randf_range(0.0, TAU))
		star.speed = _rng.randf_range(12.0, 37.0)
		star.size = _rng.randf_range(0.45, 1.35)
		star.alpha = _rng.randf_range(0.26, 0.65)
		star.hue = _rng.randf()
		_stars.append(star)


func _draw() -> void:
	var center: Vector2 = size * 0.5
	for star in _stars:
		var point: Vector2 = center + star.direction * star.radius
		var color: Color = Color("#e6efff")
		if _streak >= 20 and not reduced_motion:
			color = Color.from_hsv(star.hue, 0.58, 1.0)
		color.a = star.alpha * minf(1.0, star.radius / 24.0) * light_scale
		if _streak >= 10 and not reduced_motion:
			var tail: float = minf(star.radius, 2.0 + star.radius * 0.045)
			draw_line(point - star.direction * tail, point, Color(color, color.a * 0.48), 0.8, true)
		draw_circle(point, star.size, color, true, -1.0, true)

	if bloom_left > 0.0:
		var age: float = BLOOM_SECONDS - bloom_left
		for particle in _particles:
			var point: Vector2 = center + particle.velocity * (0.36 + age)
			var color: Color = Color(particle.color, bloom_left / BLOOM_SECONDS * 0.76)
			if particle.trail:
				draw_line(point - particle.velocity.normalized() * (4.0 + particle.size * 4.0),
					point, Color(color, color.a * 0.56), 1.3, true)
			draw_circle(point, particle.size, color, true, -1.0, true)

	if timer_visible:
		_draw_timer(center)


func _draw_timer(center: Vector2) -> void:
	var radius: float = BASE_RADIUS * 1.64
	var fraction: float = clampf(timer_left / maxf(timer_deadline, 0.001), 0.0, 1.0)
	var timer_color: Color = TIMER_INLAY.lerp(accent, 0.23) if timer_left > 1.0 else TIMER_URGENT
	draw_arc(center, radius, -PI * 0.5, TAU - PI * 0.5, TIMER_CURVE_SEGMENTS, TIMER_BRASS, 1.0, true)
	draw_arc(center, radius - 3.0, -PI * 0.5, TAU - PI * 0.5, TIMER_CURVE_SEGMENTS,
		Color(TIMER_BRASS, 0.49), 0.8, true)
	for tick in range(TIMER_TICK_COUNT):
		var direction: Vector2 = Vector2.from_angle(TAU * tick / TIMER_TICK_COUNT - PI * 0.5)
		var joint: Vector2 = center + direction * radius
		var major: bool = tick % 4 == 0
		var length_px: float = 3.0 if major else 1.65
		var width_px: float = 1.6 if major else 1.0
		draw_line(joint - direction * length_px, joint + direction * length_px,
			TIMER_INLAY if major else TIMER_BRASS, width_px, true)
		if tick % 12 == 0:
			var tangent: Vector2 = direction.orthogonal()
			var ornament: Vector2 = joint + direction * 5.5
			draw_colored_polygon(PackedVector2Array([
				ornament + direction * 2.8, ornament + tangent * 1.8,
				ornament - direction * 2.8, ornament - tangent * 1.8,
			]), Color(TIMER_INLAY, 0.70))
	if fraction > 0.0:
		draw_arc(center, radius - 3.0, -PI * 0.5, -PI * 0.5 + TAU * fraction,
			maxi(2, roundi(TIMER_CURVE_SEGMENTS * fraction)), timer_color, 1.65, true)
