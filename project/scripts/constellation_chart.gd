extends Control

const Catalog = preload("res://scripts/constellation_catalog.gd")
const SWAN: Texture2D = preload("res://brand/swan_constellation.png")
const ATLAS: Texture2D = preload("res://brand/constellation_atlas.png")
const STARS: Array = [
	[Vector2(0.22, 0.26), Vector2(0.86, 0.29), Vector2(0.51, 0.55), Vector2(0.24, 0.73), Vector2(0.75, 0.84)],
	[Vector2(0.14, 0.31), Vector2(0.86, 0.31), Vector2(0.53, 0.39), Vector2(0.29, 0.69), Vector2(0.74, 0.69)],
	[Vector2(0.53, 0.22), Vector2(0.30, 0.40), Vector2(0.64, 0.50), Vector2(0.78, 0.71), Vector2(0.33, 0.79)],
	[Vector2(0.28, 0.19), Vector2(0.71, 0.19), Vector2(0.50, 0.76), Vector2(0.23, 0.57), Vector2(0.77, 0.57)],
	[Vector2(0.16, 0.85), Vector2(0.29, 0.52), Vector2(0.53, 0.43), Vector2(0.84, 0.16), Vector2(0.60, 0.69)],
	[Vector2(0.12, 0.45), Vector2(0.26, 0.38), Vector2(0.50, 0.30), Vector2(0.75, 0.38), Vector2(0.89, 0.45)],
]
const LINKS: Array = [
	[0, 2, 1, 2, 3, 2, 4], [0, 2, 1, 2, 4, 2, 3], [0, 1, 4, 3, 2, 0],
	[0, 3, 2, 4, 1, 0], [0, 1, 2, 3, 2, 4], [0, 1, 2, 3, 4],
]
const EXTRA_STARS: Array = [
	[],
	[Vector2(0.53, 0.18)],
	[Vector2(0.54, 0.70), Vector2(0.30, 0.61)],
	[Vector2(0.41, 0.29), Vector2(0.59, 0.29), Vector2(0.52, 0.50)],
	[Vector2(0.39, 0.47), Vector2(0.69, 0.29), Vector2(0.43, 0.66), Vector2(0.78, 0.47)],
	[Vector2(0.20, 0.50), Vector2(0.37, 0.43), Vector2(0.50, 0.55), Vector2(0.63, 0.43), Vector2(0.82, 0.50)],
]
const GOLD: Color = Color("#f8ce83")
const LILAC: Color = Color("#d6a6ff")

var _lit: int
var _shape: int
var _art: Texture2D = SWAN


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y = 188.0
	resized.connect(queue_redraw)


static func artwork(shape: int) -> Texture2D:
	if shape == Catalog.Shape.SWAN:
		return SWAN
	var cell: Vector2 = ATLAS.get_size() / Vector2(3.0, 2.0)
	var index: int = shape - 1
	var tile: AtlasTexture = AtlasTexture.new()
	tile.atlas = ATLAS
	tile.region = Rect2(Vector2(index % 3, floori(index / 3.0)) * cell + Vector2.ONE, cell - Vector2(2.0, 2.0))
	tile.filter_clip = true
	return tile


func show_stars(shape: int, lit: int) -> void:
	_shape = shape
	_art = artwork(shape)
	_lit = lit
	queue_redraw()


func _draw() -> void:
	var factor: float = minf(size.x / _art.get_width(), size.y / _art.get_height())
	var canvas: Vector2 = _art.get_size() * factor
	var origin: Vector2 = (size - canvas) * 0.5
	draw_texture_rect(_art, Rect2(origin, canvas), false, Color(0.87, 0.87, 1.0))
	var coordinates: Array = STARS[_shape] + EXTRA_STARS[_shape]
	var links: Array = LINKS[_shape]
	for index in range(links.size() - 1):
		draw_line(origin + coordinates[links[index]] * canvas,
			origin + coordinates[links[index + 1]] * canvas, Color(GOLD, 0.75), 1.0, true)
	for star: Vector2 in EXTRA_STARS[_shape]:
		var nearest: Vector2 = STARS[_shape][0]
		for candidate: Vector2 in STARS[_shape]:
			if star.distance_squared_to(candidate) < star.distance_squared_to(nearest):
				nearest = candidate
		draw_line(origin + star * canvas, origin + nearest * canvas, Color(GOLD, 0.68), 1.0, true)
	for index in range(coordinates.size()):
		var point: Vector2 = origin + coordinates[index] * canvas
		var color: Color = GOLD if index < _lit else (LILAC if index == _lit else Color("#848ba9"))
		var shining: bool = index <= _lit
		if shining:
			draw_circle(point, 12.0, Color(color, 0.12), true, -1.0, true)
			draw_circle(point, 7.0, Color(color, 0.28), true, -1.0, true)
			draw_line(point - Vector2(0.0, 8.0), point + Vector2(0.0, 8.0), color, 1.0, true)
			draw_line(point - Vector2(8.0, 0.0), point + Vector2(8.0, 0.0), color, 1.0, true)
		draw_circle(point, 3.3, color, true, -1.0, true)
		draw_circle(point, 1.15, Color("#ffefd1"), true, -1.0, true)
