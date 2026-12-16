extends Control

const Catalog = preload("res://scripts/constellation_catalog.gd")
const GOLD: Color = Color("#edc37c")
const LILAC: Color = Color("#c596ff")

var _previous: int
var _first_star: int
var _after_last_star: int
var _completion_text: String
var _display: float
var _tween: Tween
var _track_style: StyleBoxFlat = _style(Color("#100b25"), GOLD)
var _gold_style: StyleBoxFlat = _style(GOLD)
var _lilac_style: StyleBoxFlat = _style(LILAC)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 34.0
	resized.connect(queue_redraw)


func show_points(previous: int, current: int, animate: bool = false, shape: int = -1) -> void:
	_first_star = Catalog.first_star(shape) if shape >= 0 else 0
	_after_last_star = Catalog.first_star(shape + 1) if shape >= 0 else Catalog.ATLAS_STARS
	_completion_text = "%s complete" % Catalog.NAMES[shape] if shape >= 0 else "Atlas complete"
	if _tween != null:
		_tween.kill()
	_previous = previous
	accessibility_name = _caption(current)
	_set_display(float(previous if animate else current))
	if animate and current > previous:
		_tween = create_tween()
		_tween.tween_method(_set_display, float(previous), float(current), 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _set_display(value: float) -> void:
	_display = value
	queue_redraw()


func _draw() -> void:
	if size.x < 12.0:
		return
	var inner_width: float = size.x - 6.0
	var total: int = roundi(_display)
	var star: int = _display_star(total)
	var target: int = Catalog.cost(star)
	var fill_width: float = inner_width * float(_within_star(total, star)) / target
	var old_width: float = 0.0
	if star == _display_star(_previous):
		old_width = inner_width * float(_within_star(_previous, star)) / target
	old_width = minf(old_width, fill_width)
	draw_style_box(_track_style, Rect2(0.0, 0.0, size.x, 13.0))
	if fill_width > 0.0:
		draw_style_box(_gold_style if old_width >= fill_width else _lilac_style, Rect2(3.0, 3.0, fill_width, 7.0))
	if old_width > 0.0 and old_width < fill_width:
		draw_style_box(_gold_style, Rect2(3.0, 3.0, old_width, 7.0))
	draw_string(get_theme_default_font(), Vector2(0.0, 30.0), _caption(total),
		HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color("#ffebcb"))


func _display_star(points: int) -> int:
	return clampi(Catalog.completed_stars(points), _first_star, _after_last_star - 1)


func _within_star(points: int, star: int) -> int:
	return clampi(points - Catalog.points_before_star(star), 0, Catalog.cost(star))


func _caption(total: int) -> String:
	if total >= Catalog.points_before_star(_after_last_star):
		return _completion_text
	var star: int = _display_star(total)
	return "%d / %d to next star" % [_within_star(total, star), Catalog.cost(star)]


static func _style(fill: Color, border: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1 if border.a > 0.0 else 0)
	style.set_corner_radius_all(6)
	return style
