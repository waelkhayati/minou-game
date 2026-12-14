extends Control
## Fixed-size score history for the selected difficulty.

var _scores: PackedInt32Array


func set_scores(scores: Array) -> void:
	_scores = PackedInt32Array(scores)
	custom_minimum_size.y = 68.0
	accessibility_name = "Recent scores: " + ", ".join(scores.map(func(score: int) -> String: return str(score)))
	resized.connect(queue_redraw)
	queue_redraw()


func _draw() -> void:
	if _scores.is_empty():
		return
	var extent: Rect2 = Rect2(Vector2(5.0, 8.0), size - Vector2(10.0, 16.0))
	var highest: float = maxf(1.0, _scores[0])
	for score: int in _scores:
		highest = maxf(highest, score)
	for row in range(3):
		var y: float = extent.position.y + extent.size.y * row * 0.5
		draw_line(Vector2(extent.position.x, y), Vector2(extent.end.x, y), Color("#304a69"), 1.0)
	var points: PackedVector2Array
	for index in range(_scores.size()):
		var x: float = extent.get_center().x if _scores.size() == 1 else extent.position.x + extent.size.x * index / (_scores.size() - 1)
		points.append(Vector2(x, extent.end.y - extent.size.y * _scores[index] / highest))
	if points.size() > 1:
		draw_polyline(points, Color("#83ddd7"), 2.0, true)
	for point: Vector2 in points:
		draw_circle(point, 2.8, Color("#c9fff5"), true, -1.0, true)
