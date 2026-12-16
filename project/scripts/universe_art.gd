extends Control
## Draws the version 1 universe at preview or export resolution.

const CosmosPalette = preload("res://scripts/cosmos_palette.gd")
const SEGMENTS: int = 220

@export var corner_radius: float = 0.0

var _galaxy: ColorRect
var _palette: int
var _record: Dictionary = {}
var include_signature: bool
var include_stats: bool


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_galaxy = ColorRect.new()
	_galaxy.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_galaxy.show_behind_parent = true
	add_child(_galaxy)
	_galaxy.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_resize_art)
	_update_galaxy()


func set_record(record: Dictionary) -> void:
	_record = record
	_palette = maxi(0, CosmosPalette.NAMES.find(_record.get("palette", "")))
	if is_node_ready():
		_update_galaxy()
	queue_redraw()


func _update_galaxy() -> void:
	_galaxy.visible = not _record.is_empty()
	_galaxy.material = CosmosPalette.galaxy_material(_palette)
	(_galaxy.material as ShaderMaterial).set_shader_parameter("corner_radius", corner_radius)
	_resize_art()


func _resize_art() -> void:
	(_galaxy.material as ShaderMaterial).set_shader_parameter("viewport_size", size.max(Vector2.ONE))
	queue_redraw()


func _draw() -> void:
	if _record.is_empty() or size.x < 1.0 or size.y < 1.0:
		return

	var colors: Array[Color] = CosmosPalette.wave_colors(_palette)
	var center: Vector2 = size * 0.5
	var unit: float = minf(size.x, size.y) / 365.0
	var radius: float = minf(size.x, size.y) * 0.36
	_draw_stars(unit)

	var history: Array = _record.get("capture_history", [])
	var depth: int = mini(24, history.size())
	for index in range(depth):
		var fraction: float = float(index) / maxi(1, depth - 1)
		var capture: Dictionary = history[roundi(fraction * (history.size() - 1))]
		var ring_radius: float = radius * (0.07 + 0.93 * fraction)
		var layers: int = 1 + floori(float(capture["precision"]) * 2.0)
		var color: Color = colors[int(capture["color_index"]) % colors.size()]
		for layer in range(layers):
			var points: PackedVector2Array
			points.resize(SEGMENTS + 1)
			var phase: float = float(capture["angle"]) + layer * 0.055
			for segment in range(SEGMENTS + 1):
				var angle: float = TAU * segment / SEGMENTS
				var offset: float = angle - phase
				var shape: float = 1.0 + float(capture["amplitude"]) * cos(int(capture["lobes"]) * offset) + 0.025 * cos(offset)
				points[segment] = center + Vector2.from_angle(angle) * ring_radius * (1.0 + layer * 0.025) * shape
			var width: float = (0.75 if depth > 14 else 1.2) * unit
			draw_polyline(points, Color(color, 0.08), width * 3.6, true)
			draw_polyline(points, Color(color, 0.48 + layer * 0.18), maxf(0.5, width), true)

	for dash in range(72):
		var angle: float = TAU * dash / 72.0
		draw_arc(center, radius * 1.24, angle, angle + TAU / 144.0, 3,
			Color(CosmosPalette.ACCENTS[_palette], 0.32), maxf(0.5, unit), true)

	if include_signature:
		_draw_caption("M I N O U", size.y - 13.0 * unit, unit)
	if include_stats:
		var stats: String = "%s   ·   %s points   ·   %s captures" % [
			_record["difficulty"], _record["score"], _record["capture_count"]]
		var margin: float = 13.0 * unit if not include_signature else 29.0 * unit
		_draw_caption(stats, size.y - margin, unit)


func _draw_stars(unit: float) -> void:
	var state: int = 1 + posmod(int(_record.get("seed", 0)) - 1, 2147483646)
	for index in range(mini(180, 35 + int(_record.get("best_streak", 0)) * 5)):
		state = state * 16807 % 2147483647
		var x: float = float(state) / 2147483647.0
		state = state * 16807 % 2147483647
		var y: float = float(state) / 2147483647.0
		state = state * 16807 % 2147483647
		var light: float = float(state) / 2147483647.0
		var inset: Vector2 = Vector2.ONE * corner_radius
		var point: Vector2 = inset + Vector2(x, y) * (size - 2.0 * inset).max(Vector2.ZERO)
		var color: Color = Color(0.72, 0.82, 1.0, 0.18 + light * 0.60)
		if light > 0.94:
			draw_circle(point, unit * 2.6, Color(color, 0.10), true, -1.0, true)
		draw_circle(point, maxf(0.45, (0.35 + light * 0.75) * unit), color, true, -1.0, true)


func _draw_caption(caption: String, baseline: float, unit: float) -> void:
	var font: Font = ThemeDB.fallback_font
	var font_size: int = maxi(12, roundi(unit * 11.0))
	draw_string(font, Vector2(0.0, baseline), caption, HORIZONTAL_ALIGNMENT_CENTER, size.x,
		font_size, Color("#e6efff"))
