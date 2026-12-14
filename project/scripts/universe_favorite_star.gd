extends Control
## Draws the faceted gold-edged star used for universe favorites.

const GOLD: Color = Color("#dfbd83")

var favorite: bool


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func set_favorite(value: bool) -> void:
	if favorite == value:
		return
	favorite = value
	queue_redraw()


func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	var center: Vector2 = size * 0.5
	var scale_factor: float = minf(size.x, size.y) / 24.0
	var points: PackedVector2Array = _star_points(center, 9.5 * scale_factor, 4.1 * scale_factor)
	var shadow_points: PackedVector2Array = _star_points(
		center + Vector2(0.0, 1.2 * scale_factor), 9.5 * scale_factor, 4.1 * scale_factor)
	shadow_points.append(shadow_points[0])
	draw_polyline(shadow_points, Color("#29162a"), 3.2 * scale_factor, true)
	draw_colored_polygon(points, Color("#592940") if favorite else Color("#211827"))
	if favorite:
		for index in range(5):
			var outer: int = index * 2
			var inner: int = (outer + 1) % points.size()
			var next_outer: int = (outer + 2) % points.size()
			var facet_color: Color = [Color("#fb8ca7"), Color("#e85d89"), Color("#ca456f"),
				Color("#f59ab2"), Color("#d9577e")][index]
			draw_colored_polygon(PackedVector2Array([center, points[outer], points[inner]]), facet_color)
			draw_colored_polygon(PackedVector2Array([center, points[inner], points[next_outer]]),
				Color("#7c3152"))
		draw_colored_polygon(PackedVector2Array([
			center, points[0], points[1], points[2],
		]), Color("#ffd0d8", 0.70))
	var outline: PackedVector2Array = points.duplicate()
	outline.append(outline[0])
	draw_polyline(outline, GOLD, 1.25 * scale_factor, true)
	if not favorite:
		draw_line(center + Vector2(-2.2, 0.0) * scale_factor,
			center + Vector2(2.2, 0.0) * scale_factor, Color(GOLD, 0.65), scale_factor, true)


func _star_points(center: Vector2, outer_radius: float, inner_radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = []
	for index in range(10):
		var radius: float = outer_radius if index % 2 == 0 else inner_radius
		points.append(center + Vector2.from_angle(-PI * 0.5 + TAU * index / 10.0) * radius)
	return points
