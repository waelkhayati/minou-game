extends Control

const NavigationIcons = preload("res://scripts/menu_button.gd")
## Sapphire launch sequence and home screen. All motion here is cosmetic.

signal intro_completed
signal journey_requested
signal guide_requested
signal gallery_requested
signal journal_requested
signal settings_requested

const INTRO_END: float = 3.2
const STILL_INTRO_END: float = 0.4
const WORDMARK_CENTER: Vector2 = Vector2(232.0 / 360.0, 59.0 / 130.0)

var elapsed: float
var menu_ready: bool
var _reduced_motion: bool

@onready var _sky: ColorRect = %IdentitySky
@onready var _sky_material: ShaderMaterial = _sky.material as ShaderMaterial
@onready var _letters: TextureRect = %Letters
@onready var _static_o: TextureRect = %StaticO
@onready var _living_o: ColorRect = %LivingO
@onready var _living_material: ShaderMaterial = _living_o.material as ShaderMaterial
@onready var _tagline: Label = %Tagline
@onready var _rule: Control = %HomeRule
@onready var _actions: VBoxContainer = %MenuActions
@onready var _begin: Button = %Begin
@onready var _journal: Button = %MyJourney
@onready var _gallery: Button = %MyUniverses
@onready var _guide: Button = %HowToPlay
@onready var _settings: Button = %Settings


func _ready() -> void:
	NavigationIcons.set_action(_settings, "Settings")
	_begin.pressed.connect(func() -> void: journey_requested.emit())
	_journal.pressed.connect(func() -> void: journal_requested.emit())
	_gallery.pressed.connect(func() -> void: gallery_requested.emit())
	_guide.pressed.connect(func() -> void: guide_requested.emit())
	_settings.pressed.connect(func() -> void: settings_requested.emit())
	resized.connect(_render)


func begin_intro(reduced_motion: bool = false) -> void:
	_reduced_motion = reduced_motion
	elapsed = 0.0
	menu_ready = false
	show()
	_render()


func show_menu(reduced_motion: bool) -> void:
	_reduced_motion = reduced_motion
	elapsed = INTRO_END
	menu_ready = true
	show()
	_render()


func set_reduced_motion(enabled: bool) -> void:
	_reduced_motion = enabled
	if menu_ready:
		elapsed = maxf(elapsed, INTRO_END)
	_render()


func _process(delta: float) -> void:
	if not visible:
		return
	elapsed += delta
	var duration: float = STILL_INTRO_END if _reduced_motion else INTRO_END
	if not menu_ready and elapsed >= duration:
		menu_ready = true
		_render()
		print("MINOU_IDENTITY menu ready reduced_motion=%s" % _reduced_motion)
		intro_completed.emit()
	elif not _reduced_motion or not menu_ready:
		_render()


func _render() -> void:
	var wordmark_width: float = minf(310.0, size.x - 40.0)
	var wordmark_size: Vector2 = Vector2(wordmark_width, wordmark_width * 130.0 / 360.0)
	var menu_center: Vector2 = Vector2(size.x * 0.5, size.y * 0.365)
	var menu_alpha: float
	var letter_alpha: float
	var static_alpha: float
	var living_alpha: float
	var o_center: Vector2
	var o_size: float
	var stars: float
	var bloom: float
	var visual_clock: float
	var sync_progress: float
	if _reduced_motion:
		menu_alpha = smoothstep(0.0, STILL_INTRO_END, elapsed)
		letter_alpha = smoothstep(0.16, STILL_INTRO_END, elapsed)
		static_alpha = smoothstep(0.0, 0.20, elapsed)
		o_center = _wordmark_o_center(menu_center, wordmark_size)
		o_size = 88.0
		stars = 0.45 * menu_alpha
	else:
		menu_alpha = smoothstep(2.7, INTRO_END, elapsed)
		living_alpha = smoothstep(0.0, 0.4, elapsed)
		var returning: float = smoothstep(1.95, 2.78, elapsed)
		letter_alpha = smoothstep(2.46, 3.04, elapsed)
		o_center = (size * 0.5).lerp(_wordmark_o_center(menu_center, wordmark_size), returning)
		o_size = lerpf(174.0, 88.0, returning)
		sync_progress = smoothstep(0.82, 1.8, elapsed) * (1.0 - smoothstep(1.90, 2.55, elapsed))
		stars = smoothstep(1.8, 2.7, elapsed) * 0.8
		bloom = clampf((elapsed - 1.8) / 0.9, 0.0, 1.0)
		visual_clock = elapsed * 0.70

	_letters.position = menu_center - Vector2(wordmark_width * 0.5, wordmark_size.y * WORDMARK_CENTER.y)
	_letters.size = wordmark_size
	_letters.modulate.a = letter_alpha
	_place_o(_static_o, o_center, o_size, static_alpha)
	_place_o(_living_o, o_center, o_size, living_alpha)
	_living_material.set_shader_parameter("clock", visual_clock)
	_living_material.set_shader_parameter("sync_progress", sync_progress)
	_sky_material.set_shader_parameter("viewport_size", size)
	_sky_material.set_shader_parameter("stars", stars)
	_sky_material.set_shader_parameter("art_strength", menu_alpha * 0.87)
	_sky_material.set_shader_parameter("clock", visual_clock)
	_sky_material.set_shader_parameter("bloom_progress", bloom)
	var bloom_light: float = sin(PI * bloom) if elapsed >= 1.8 and not _reduced_motion else 0.0
	_sky_material.set_shader_parameter("bloom_light", bloom_light)

	_tagline.position = Vector2(20.0, menu_center.y + 54.0)
	_tagline.size.x = size.x - 40.0
	_tagline.modulate.a = menu_alpha
	_rule.position = Vector2((size.x - 132.0) * 0.5, _tagline.position.y + 33.0)
	_rule.size = Vector2(132.0, 8.0)
	_rule.modulate.a = menu_alpha
	var actions_width: float = minf(270.0, size.x - 48.0)
	_actions.position = Vector2((size.x - actions_width) * 0.5, size.y * 0.61)
	_actions.size.x = actions_width
	_actions.modulate.a = menu_alpha
	_begin.disabled = not menu_ready
	_guide.disabled = not menu_ready
	_gallery.disabled = not menu_ready
	_journal.disabled = not menu_ready
	_settings.disabled = not menu_ready


func _wordmark_o_center(mark_center: Vector2, mark_size: Vector2) -> Vector2:
	return mark_center + Vector2((WORDMARK_CENTER.x - 0.5) * mark_size.x, 0.0)


func _place_o(node: Control, center: Vector2, diameter: float, alpha: float) -> void:
	node.size = Vector2.ONE * diameter
	node.position = center - node.size * 0.5
	node.modulate.a = alpha
	node.visible = alpha > 0.0


static func system_reduces_motion() -> bool:
	if not Engine.has_singleton("AndroidRuntime"):
		return false
	var runtime: Object = Engine.get_singleton("AndroidRuntime")
	if runtime == null:
		return false
	var context: JavaObject = runtime.getApplicationContext()
	var settings: JavaClass = JavaClassWrapper.wrap("android.provider.Settings$Global")
	if context == null or settings == null:
		return false
	var scale: Variant = settings.getFloat(context.getContentResolver(), "animator_duration_scale", 1.0)
	return JavaClassWrapper.get_exception() == null and typeof(scale) == TYPE_FLOAT and float(scale) == 0.0
