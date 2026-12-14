extends Control
## A small decorative divider shared by menu and HUD surfaces.

const GOLD: Color = Color("#dfbd83")


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(57.0, size.x * 0.45)
	for side: float in [-1.0, 1.0]:
		var direction: Vector2 = Vector2(side, 0.0)
		draw_line(center + direction * 8.0, center + direction * radius, Color(GOLD, 0.36), 1.0, true)
		draw_circle(center + direction * (radius + 3.0), 1.15, Color(GOLD, 0.70), true, -1.0, true)
	var diamond: PackedVector2Array = [
		center + Vector2(0.0, -3.5), center + Vector2(3.5, 0.0),
		center + Vector2(0.0, 3.5), center + Vector2(-3.5, 0.0),
	]
	draw_colored_polygon(diamond, Color(GOLD, 0.88))
